--!strict
-- ReplicatedStorage.Shared.ModuleQueue: the free construction queue (Round 11). While a ship module assembles, the
-- next Config.ModuleQueueSlots modules can be ordered ahead: the player pays their Scrap and adds their key parts,
-- and each one starts by itself the moment the module before it finishes, also while the player is away (assembly
-- only ever reads the clock). It is free, the same for everyone, and never a product: nothing here can be bought.
-- Why: before it the next module took no payment until the active one finished (ModulePay answered NotActive), so
-- a short-session player held the Scrap with nothing to spend it on and the bench stood empty until the next visit
-- (docs/production/reviews/2026-12-22_economy_round11.md).
-- No new save field: an ordered module is a ModuleProgress whose two gates are paid and whose `started` is false,
-- sitting behind the active one. With ModuleQueueSlots = 0 nothing can be ordered ahead and the rules are the old ones.
-- Pure functions of the profile and the values passed in, so the client's Ship panel and the server agree and
-- tests/ModuleQueue.spec.luau runs them headless. Settle changes the module states it is given: the server's Economy
-- service is its only caller on a real profile (inside PlayerData.Update); the client never calls it.

local Types = require(script.Parent.types.Types)
local Config = require(script.Parent.data.Config)
local Modules = require(script.Parent.data.Modules)
local Economy = require(script.Parent.Economy)

local ModuleQueue = {}

-- How many modules past the active one can be ordered ahead (data/Config; never negative, whole).
function ModuleQueue.Slots(): number
	local slots = Config.ModuleQueueSlots
	if slots ~= slots then
		return 0
	end
	return math.max(0, math.floor(slots))
end

-- The last module index that takes Scrap and key parts now: the active module, then one more for each module before it
-- whose two gates are paid, up to Slots() past the active one. nil once the ship is whole.
function ModuleQueue.LastOpenIndex(profile: Types.Profile, worldId: number): number?
	local active = Economy.activeModuleIndex(profile, worldId)
	if not active then
		return nil
	end
	local defs = Economy.moduleDefs(worldId)
	local last = active
	while last < #defs and last - active < ModuleQueue.Slots() do
		local def = defs[last]
		if not Economy.gatesPaid(def, Economy.moduleState(profile, worldId, def.id)) then
			break
		end
		last += 1
	end
	return last
end

-- Where `moduleId` stands if it takes Scrap and key parts now: its index and whether it is the active module (the
-- only one a payment may start). nil when it is finished, locked or not one of this world's modules.
function ModuleQueue.PayableIndex(profile: Types.Profile, worldId: number, moduleId: string): (number?, boolean)
	local active = Economy.activeModuleIndex(profile, worldId)
	local last = ModuleQueue.LastOpenIndex(profile, worldId)
	if not active or not last then
		return nil, false
	end
	local defs = Economy.moduleDefs(worldId)
	for index = active, last do
		if defs[index].id == moduleId then
			return index, index == active
		end
	end
	return nil, false
end

-- Whether the module at `index` is ordered ahead: behind the active one, both gates paid, waiting for its turn.
function ModuleQueue.IsQueued(profile: Types.Profile, worldId: number, index: number): boolean
	local active = Economy.activeModuleIndex(profile, worldId)
	local def = Economy.moduleDefs(worldId)[index]
	if not active or not def or index <= active then
		return false
	end
	local state = Economy.moduleState(profile, worldId, def.id)
	return state ~= nil and not state.started and state.completedAt == nil and Economy.gatesPaid(def, state)
end

-- Cancelling an order (Round 12, widened in Round 14 to a part-paid order, see IsOrdered). Only a module that is ordered ahead (paid in any amount,
-- not started, behind the active one) can be cancelled;
-- once its clock has started, or it is finished, or it was never paid, the answer is a refusal. The refund is what the
-- entry itself records as paid: ModuleProgress.scrapPaid and keyPaid are written at payment time, so a price change in
-- the data after the order (World 3 costs, a rebalance) cannot change what comes back, and no new save field or migration
-- is needed. Saves written by Round 11 hold exactly these two fields, so they refund the same way.
-- Reasons: NotQueued (not an order: unknown module, unpaid, active, or finished) and AlreadyStarted (its clock is running).
export type Refund = { scrap: number, keyMaterial: string, keyCount: number }

-- Whether the module at `index` has been ordered ahead in any amount (Round 14): behind the active one, not started, not finished,
-- with any Scrap or key part paid. IsQueued is the fully paid case; this also covers an order with only its Scrap (or only some
-- parts) paid, which holds the player's resources just the same and must be cancellable with an exact refund.
function ModuleQueue.IsOrdered(profile: Types.Profile, worldId: number, index: number): boolean
	local active = Economy.activeModuleIndex(profile, worldId)
	local def = Economy.moduleDefs(worldId)[index]
	if not active or not def or index <= active then
		return false
	end
	local state = Economy.moduleState(profile, worldId, def.id)
	return state ~= nil and not state.started and state.completedAt == nil and (state.scrapPaid > 0 or state.keyPaid > 0)
end

function ModuleQueue.CanCancel(profile: Types.Profile, worldId: number, moduleId: string): (boolean, string?)
	local defs = Economy.moduleDefs(worldId)
	for index, def in ipairs(defs) do
		if def.id == moduleId then
			local state = Economy.moduleState(profile, worldId, def.id)
			if state and (state.started or state.completedAt ~= nil) then
				return false, "AlreadyStarted"
			end
			if ModuleQueue.IsOrdered(profile, worldId, index) then
				return true, nil
			end
			return false, "NotQueued"
		end
	end
	return false, "NotQueued"
end

-- What cancelling `moduleId` would give back right now, for the confirmation text; nil when it cannot be cancelled. Cancel
-- returns exactly this, so the number on the confirmation is the number that comes back.
function ModuleQueue.RefundPreview(profile: Types.Profile, worldId: number, moduleId: string): Refund?
	if not (ModuleQueue.CanCancel(profile, worldId, moduleId)) then
		return nil
	end
	local def = Economy.moduleDef(worldId, moduleId) :: Modules.ModuleDef
	local state = Economy.moduleState(profile, worldId, moduleId) :: Types.ModuleProgress
	return { scrap = math.max(0, state.scrapPaid), keyMaterial = def.keyMaterial, keyCount = math.max(0, state.keyPaid) }
end

-- Cancels the order for `moduleId` and gives back everything recorded as paid, into the profile, in one step: the module
-- goes back to unpaid (so a second call finds nothing queued and refunds nothing) and the Scrap and key parts are added to
-- the profile. Key parts have no cap in the inventory (Materials, Outposts and Catching only ever add), so nothing is
-- clamped or lost. The caller settles first (Settle) inside the same profile update. Returns the refund, or nil and a reason.
function ModuleQueue.Cancel(profile: Types.Profile, worldId: number, moduleId: string): (Refund?, string?)
	local ok, reason = ModuleQueue.CanCancel(profile, worldId, moduleId)
	if not ok then
		return nil, reason
	end
	local state = Economy.moduleState(profile, worldId, moduleId) :: Types.ModuleProgress
	local refund = ModuleQueue.RefundPreview(profile, worldId, moduleId) :: Refund
	state.scrapPaid = 0
	state.keyPaid = 0
	state.started = false
	state.progress = 0
	profile.scrap += refund.scrap
	if refund.keyCount > 0 then
		profile.inventory.keyMaterials[refund.keyMaterial] = (profile.inventory.keyMaterials[refund.keyMaterial] or 0) + refund.keyCount
	end
	return refund, nil
end

-- The clock time a started module finishes at `speed`, from its last progress write; math.huge when it cannot progress.
function ModuleQueue.FinishTime(def: Modules.ModuleDef, state: Types.ModuleProgress, speed: number): number
	if speed <= 0 then
		return math.huge
	end
	return state.updatedAt + (1 - math.clamp(state.progress, 0, 1)) * def.assemblySeconds / speed
end

-- Brings this world's assembly up to `now`. The active module's progress is written (as before); when it finished, it
-- is completed and the next module, if its gates are already paid, starts at the finish time of the one before it, and
-- so on down the chain. A module that is active with both gates paid and no clock (an order left behind when the slots
-- were turned off) starts at `now`, so no order can be stranded. `speedOf(job)` is the assembly speed for a module of
-- that job. Returns the ids that finished and the ids that started in this call, in build order.
function ModuleQueue.Settle(profile: Types.Profile, worldId: number, now: number, speedOf: (job: string) -> number): ({ string }, { string })
	local completed: { string } = {}
	local started: { string } = {}
	local defs = Economy.moduleDefs(worldId)
	local index = Economy.activeModuleIndex(profile, worldId)
	local startAt = now -- when the module under the cursor may start if it is already paid
	while index do
		local def = defs[index]
		local state = if def then Economy.moduleState(profile, worldId, def.id) else nil
		if not def or not state then
			break
		end
		if not state.started then
			if not Economy.gatesPaid(def, state) then
				break
			end
			state.started = true
			state.progress = 0
			state.updatedAt = startAt
			table.insert(started, def.id)
		end
		local speed = speedOf(def.job)
		local progress = Economy.progressAt(def, state, speed, now)
		if progress < 1 then
			state.progress = progress
			state.updatedAt = now
			break
		end
		startAt = math.min(now, ModuleQueue.FinishTime(def, state, speed))
		state.progress = 1
		state.completedAt = now
		state.updatedAt = now
		table.insert(completed, def.id)
		index += 1
	end
	return completed, started
end

-- Round 15 (Flags.FieldHud): what the row's status line says about parts the player already carries. `held` is the material in
-- the inventory, `missing` the parts still to add, `scrapPaid` whether the Scrap gate is paid. Returns "none" (carries none),
-- "some" (carries fewer than needed), "all_unpaid" (carries enough, Scrap not paid) or "all_paid" (carries enough, tap Add).
function ModuleQueue.HeldHint(held: number, missing: number, scrapPaid: boolean): string
	if missing <= 0 or held <= 0 then
		return "none"
	elseif held < missing then
		return "some"
	end
	return if scrapPaid then "all_paid" else "all_unpaid"
end

return ModuleQueue
