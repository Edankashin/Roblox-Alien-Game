--!strict
-- Shared.ModuleQueue: the free construction queue (Config.ModuleQueueSlots). Which modules take payment, when an order
-- starts, and that a long absence runs the chain at the right clock times. Module rows are the live World 1 table.
local Shared = game:GetService("ReplicatedStorage").Shared
local ModuleQueue = require(Shared.ModuleQueue)
local Economy = require(Shared.Economy)
local Config = require(Shared.data.Config)

local WORLD = Config.FirstWorldId
local defs = Economy.moduleDefs(WORLD)
local SPEED = 2 -- assembly speed used by every case (a crew twice the player's own)
local T0 = 1000000

local function speedOf(_job: string): number
	return SPEED
end

-- A profile with World 1's module states: the first `done` complete, then each entry of `rest` in order
-- ("assembling" = both gates paid and started at T0, "paid" = both gates paid and not started, "scrap" = Scrap only, "none").
local function profileWith(done: number, rest: { string }): any
	local world: { [string]: any } = {}
	for index, def in ipairs(defs) do
		local state: any = { scrapPaid = 0, keyPaid = 0, progress = 0, started = false, completedAt = nil, updatedAt = T0 }
		local kind = if index <= done then "done" else (rest[index - done] or "none")
		if kind == "done" then
			state.scrapPaid, state.keyPaid, state.progress, state.started, state.completedAt = def.scrap, def.keyCount, 1, true, T0
		elseif kind == "assembling" then
			state.scrapPaid, state.keyPaid, state.started = def.scrap, def.keyCount, true
		elseif kind == "paid" then
			state.scrapPaid, state.keyPaid = def.scrap, def.keyCount
		elseif kind == "scrap" then
			state.scrapPaid = def.scrap
		end
		world[def.id] = state
	end
	return { modules = { [tostring(WORLD)] = world }, world = { current = WORLD, unlocked = { WORLD }, outposts = {} } }
end

local function stateOf(profile: any, index: number): any
	return profile.modules[tostring(WORLD)][defs[index].id]
end

describe("ModuleQueue", function()
	it("the data allows one free order ahead (this spec's cases assume it)", function()
		expect(ModuleQueue.Slots()).toEqual(1)
		assert(#defs >= 4, "World 1 has at least four modules")
	end)

	it("only the active module takes payment until it is paid in full", function()
		for _, kind in ipairs({ "none", "scrap" }) do
			local profile = profileWith(1, { kind })
			expect(ModuleQueue.LastOpenIndex(profile, WORLD)).toEqual(2)
			local index, isActive = ModuleQueue.PayableIndex(profile, WORLD, defs[2].id)
			expect(index).toEqual(2)
			expect(isActive).toEqual(true)
			expect((ModuleQueue.PayableIndex(profile, WORLD, defs[3].id))).toEqual(nil)
		end
	end)

	it("while the active module assembles the next one opens, and only that one", function()
		local profile = profileWith(1, { "assembling" })
		expect(ModuleQueue.LastOpenIndex(profile, WORLD)).toEqual(3)
		local index, isActive = ModuleQueue.PayableIndex(profile, WORLD, defs[3].id)
		expect(index).toEqual(3)
		expect(isActive).toEqual(false)
		expect((ModuleQueue.PayableIndex(profile, WORLD, defs[4].id))).toEqual(nil)
		expect((ModuleQueue.PayableIndex(profile, WORLD, defs[1].id))).toEqual(nil) -- finished
		expect((ModuleQueue.PayableIndex(profile, WORLD, "NoSuchModule"))).toEqual(nil)
		expect(ModuleQueue.IsQueued(profile, WORLD, 3)).toEqual(false) -- open, not yet paid
	end)

	it("a paid order is queued and opens nothing further (one slot)", function()
		local profile = profileWith(1, { "assembling", "paid" })
		expect(ModuleQueue.IsQueued(profile, WORLD, 3)).toEqual(true)
		expect(ModuleQueue.IsQueued(profile, WORLD, 2)).toEqual(false) -- the active one is assembling, not queued
		expect(ModuleQueue.LastOpenIndex(profile, WORLD)).toEqual(3)
		expect((ModuleQueue.PayableIndex(profile, WORLD, defs[4].id))).toEqual(nil)
	end)

	it("the last module has nothing after it, and a whole ship takes nothing", function()
		local last = profileWith(#defs - 1, { "assembling" })
		expect(ModuleQueue.LastOpenIndex(last, WORLD)).toEqual(#defs)
		local whole = profileWith(#defs, {})
		expect(ModuleQueue.LastOpenIndex(whole, WORLD)).toEqual(nil)
		expect((ModuleQueue.PayableIndex(whole, WORLD, defs[#defs].id))).toEqual(nil)
	end)

	it("Settle writes progress and finishes nothing before the time is up", function()
		local profile = profileWith(1, { "assembling", "paid" })
		local half = defs[2].assemblySeconds / SPEED / 2
		local completed, started = ModuleQueue.Settle(profile, WORLD, T0 + half, speedOf)
		expect(#completed).toEqual(0)
		expect(#started).toEqual(0)
		expect(stateOf(profile, 2).progress).toBeClose(0.5, 1e-9)
		expect(stateOf(profile, 2).updatedAt).toEqual(T0 + half)
		expect(stateOf(profile, 3).started).toEqual(false)
	end)

	it("without an order Settle finishes the active module and starts nothing (the old rule)", function()
		local profile = profileWith(1, { "assembling", "scrap" })
		local completed, started = ModuleQueue.Settle(profile, WORLD, T0 + 10 * defs[2].assemblySeconds, speedOf)
		expect(#completed).toEqual(1)
		expect(completed[1]).toEqual(defs[2].id)
		expect(#started).toEqual(0)
		expect(stateOf(profile, 2).completedAt ~= nil).toEqual(true)
		expect(stateOf(profile, 3).started).toEqual(false)
		expect(stateOf(profile, 3).scrapPaid).toEqual(defs[3].scrap) -- what was paid stays paid
	end)

	it("an order starts at the finish time of the module before it, not at the moment the server looks", function()
		local profile = profileWith(1, { "assembling", "paid" })
		local first = defs[2].assemblySeconds / SPEED
		local extra = defs[3].assemblySeconds / SPEED / 4 -- a quarter of the order's own time has also passed
		local now = T0 + first + extra
		local completed, started = ModuleQueue.Settle(profile, WORLD, now, speedOf)
		expect(#completed).toEqual(1)
		expect(completed[1]).toEqual(defs[2].id)
		expect(#started).toEqual(1)
		expect(started[1]).toEqual(defs[3].id)
		local order = stateOf(profile, 3)
		expect(order.started).toEqual(true)
		expect(order.progress).toBeClose(0.25, 1e-9)
		expect(order.updatedAt).toEqual(now)
		expect(Economy.activeModuleIndex(profile, WORLD)).toEqual(3)
	end)

	it("a long absence finishes the module and its order, and stops at the first unpaid one", function()
		local profile = profileWith(1, { "assembling", "paid", "scrap" })
		local now = T0 + (defs[2].assemblySeconds + defs[3].assemblySeconds + defs[4].assemblySeconds) / SPEED + 1
		local completed, started = ModuleQueue.Settle(profile, WORLD, now, speedOf)
		expect(#completed).toEqual(2)
		expect(completed[1]).toEqual(defs[2].id)
		expect(completed[2]).toEqual(defs[3].id)
		expect(#started).toEqual(1)
		expect(stateOf(profile, 4).started).toEqual(false)
		expect(Economy.activeModuleIndex(profile, WORLD)).toEqual(4)
		-- settling again changes nothing
		local again, startedAgain = ModuleQueue.Settle(profile, WORLD, now + 1, speedOf)
		expect(#again).toEqual(0)
		expect(#startedAgain).toEqual(0)
	end)

	it("a paid module left active without a clock starts now (no order is ever stranded)", function()
		local profile = profileWith(2, { "paid" })
		local completed, started = ModuleQueue.Settle(profile, WORLD, T0 + 5, speedOf)
		expect(#completed).toEqual(0)
		expect(started[1]).toEqual(defs[3].id)
		expect(stateOf(profile, 3).started).toEqual(true)
		expect(stateOf(profile, 3).updatedAt).toEqual(T0 + 5)
		expect(stateOf(profile, 3).progress).toEqual(0)
	end)

	it("a crew that cannot work finishes nothing", function()
		local profile = profileWith(1, { "assembling", "paid" })
		local completed = ModuleQueue.Settle(profile, WORLD, T0 + 10 * defs[2].assemblySeconds, function(_job: string): number
			return 0
		end)
		expect(#completed).toEqual(0)
		expect(ModuleQueue.FinishTime(defs[2], stateOf(profile, 2), 0)).toEqual(math.huge)
	end)
end)

-- Cancelling a queued order (Round 12). `serverCancel` is what Economy's ModuleCancel does inside one profile update:
-- settle the queue at `now`, then cancel. Returns what the remote would answer.
local function serverCancel(profile: any, moduleId: string, now: number): (boolean, string?, any)
	ModuleQueue.Settle(profile, WORLD, now, speedOf)
	local refund, reason = ModuleQueue.Cancel(profile, WORLD, moduleId)
	return refund ~= nil, reason, refund
end

local function withWallet(profile: any): any
	profile.scrap = 100
	profile.inventory = { keyMaterials = { [defs[3].keyMaterial] = 2 } }
	return profile
end

describe("ModuleQueue cancel", function()
	local finishAt = T0 + defs[2].assemblySeconds / SPEED -- the active module's finish time (progress 0 at T0)

	it("refunds the recorded Scrap and key parts and unpays the order", function()
		local profile = withWallet(profileWith(1, { "assembling", "paid" }))
		local ok, _, refund = serverCancel(profile, defs[3].id, T0 + 1)
		expect(ok).toEqual(true)
		expect(refund.scrap).toEqual(defs[3].scrap)
		expect(refund.keyCount).toEqual(defs[3].keyCount)
		expect(profile.scrap).toEqual(100 + defs[3].scrap)
		expect(profile.inventory.keyMaterials[defs[3].keyMaterial]).toEqual(2 + defs[3].keyCount)
		expect(stateOf(profile, 3).scrapPaid).toEqual(0)
		expect(stateOf(profile, 3).keyPaid).toEqual(0)
		expect(ModuleQueue.IsQueued(profile, WORLD, 3)).toEqual(false)
	end)

	it("refunds what was recorded as paid, not the current price (a Round 11 entry has only these fields)", function()
		local profile = withWallet(profileWith(1, { "assembling", "paid" }))
		stateOf(profile, 3).scrapPaid = defs[3].scrap + 7 -- paid at a different price than the data says now
		local _, _, refund = serverCancel(profile, defs[3].id, T0 + 1)
		expect(refund.scrap).toEqual(defs[3].scrap + 7)
	end)

	it("a double cancel refunds once", function()
		local profile = withWallet(profileWith(1, { "assembling", "paid" }))
		expect((serverCancel(profile, defs[3].id, T0 + 1))).toEqual(true)
		local scrapAfter = profile.scrap
		local ok, reason = serverCancel(profile, defs[3].id, T0 + 1)
		expect(ok).toEqual(false)
		expect(reason).toEqual("NotQueued")
		expect(profile.scrap).toEqual(scrapAfter)
		expect(profile.inventory.keyMaterials[defs[3].keyMaterial]).toEqual(2 + defs[3].keyCount)
	end)

	it("cancel racing the automatic start: one tick before refunds, at the finish time and after start (never both, never neither)", function()
		-- one tick before the finish: still queued, the cancel wins
		local before = withWallet(profileWith(1, { "assembling", "paid" }))
		expect((serverCancel(before, defs[3].id, finishAt - 1))).toEqual(true)
		expect(stateOf(before, 3).started).toEqual(false)
		expect(before.scrap).toEqual(100 + defs[3].scrap)
		-- exactly the finish time and one tick after: the order has started, the cancel is refused, nothing is refunded
		for _, now in ipairs({ finishAt, finishAt + 1 }) do
			local profile = withWallet(profileWith(1, { "assembling", "paid" }))
			local ok, reason = serverCancel(profile, defs[3].id, now)
			expect(ok).toEqual(false)
			expect(reason).toEqual("AlreadyStarted")
			expect(stateOf(profile, 3).started).toEqual(true)
			expect(profile.scrap).toEqual(100)
			expect(stateOf(profile, 3).scrapPaid).toEqual(defs[3].scrap)
		end
	end)

	it("is refused for modules that are not queued: active, open, unpaid, unknown, finished", function()
		local profile = withWallet(profileWith(1, { "assembling", "none" }))
		for _, id in ipairs({ defs[1].id, defs[2].id, defs[3].id, defs[4].id, "NoSuchModule" }) do
			local ok = serverCancel(profile, id, T0 + 1)
			expect(ok).toEqual(false)
		end
		expect(profile.scrap).toEqual(100)
	end)

	it("an order with only its Scrap paid is cancellable and refunds exactly that", function()
		local profile = withWallet(profileWith(1, { "assembling", "scrap" }))
		expect(ModuleQueue.IsQueued(profile, WORLD, 3)).toEqual(false)
		expect(ModuleQueue.IsOrdered(profile, WORLD, 3)).toEqual(true)
		local ok, _, refund = serverCancel(profile, defs[3].id, T0 + 1)
		expect(ok).toEqual(true)
		expect(refund.scrap).toEqual(defs[3].scrap)
		expect(refund.keyCount).toEqual(0)
		expect(profile.scrap).toEqual(100 + defs[3].scrap)
		expect(profile.inventory.keyMaterials[defs[3].keyMaterial]).toEqual(2)
		expect(stateOf(profile, 3).scrapPaid).toEqual(0)
	end)

	it("Scrap plus some (not all) parts refunds both exactly, and parts alone refund the parts", function()
		local profile = withWallet(profileWith(1, { "assembling", "scrap" }))
		stateOf(profile, 3).keyPaid = 1
		expect(defs[3].keyCount > 1).toEqual(true)
		local preview = ModuleQueue.RefundPreview(profile, WORLD, defs[3].id)
		expect(preview ~= nil).toEqual(true)
		local ok, _, refund = serverCancel(profile, defs[3].id, T0 + 1)
		expect(ok).toEqual(true)
		expect(refund.scrap).toEqual((preview :: any).scrap)
		expect(refund.keyCount).toEqual(1)
		expect(profile.scrap).toEqual(100 + defs[3].scrap)
		expect(profile.inventory.keyMaterials[defs[3].keyMaterial]).toEqual(3)
		local parts = withWallet(profileWith(1, { "assembling", "none" }))
		stateOf(parts, 3).keyPaid = 2
		local ok2, _, refund2 = serverCancel(parts, defs[3].id, T0 + 1)
		expect(ok2).toEqual(true)
		expect(refund2.scrap).toEqual(0)
		expect(parts.inventory.keyMaterials[defs[3].keyMaterial]).toEqual(4)
	end)

	it("a Scrap-only order cancels once, and a cancel racing its start is refused (it only starts when fully paid)", function()
		local profile = withWallet(profileWith(1, { "assembling", "scrap" }))
		expect((serverCancel(profile, defs[3].id, T0 + 1))).toEqual(true)
		local scrapAfter = profile.scrap
		local ok, reason = serverCancel(profile, defs[3].id, T0 + 2)
		expect(ok).toEqual(false)
		expect(reason).toEqual("NotQueued")
		expect(profile.scrap).toEqual(scrapAfter)
		expect(ModuleQueue.RefundPreview(profile, WORLD, defs[3].id)).toEqual(nil)
		-- a fully paid order whose turn came at the finish time has started: refused, nothing refunded
		local racing = withWallet(profileWith(1, { "assembling", "paid" }))
		local ok2, reason2 = serverCancel(racing, defs[3].id, finishAt + 1)
		expect(ok2).toEqual(false)
		expect(reason2).toEqual("AlreadyStarted")
		expect(racing.scrap).toEqual(100)
	end)

	it("a Scrap-only order survives a rejoin and is still cancellable with the same refund", function()
		local profile = withWallet(profileWith(1, { "assembling", "scrap" }))
		-- rejoin before the active module finishes: the settle changes nothing for the order
		ModuleQueue.Settle(profile, WORLD, finishAt - 5, speedOf)
		expect(ModuleQueue.IsOrdered(profile, WORLD, 3)).toEqual(true)
		local ok, _, refund = serverCancel(profile, defs[3].id, finishAt - 4)
		expect(ok).toEqual(true)
		expect(refund.scrap).toEqual(defs[3].scrap)
	end)

	it("disconnect while queued, rejoin later: the offline settle starts it and a cancel after that is refused", function()
		local profile = withWallet(profileWith(1, { "assembling", "paid" }))
		-- the player leaves at T0 + 1; the next session's first settle is a long time later
		local completed, started = ModuleQueue.Settle(profile, WORLD, finishAt + 3600, speedOf)
		expect(completed[1]).toEqual(defs[2].id)
		expect(started[1]).toEqual(defs[3].id)
		local ok, reason = serverCancel(profile, defs[3].id, finishAt + 3601)
		expect(ok).toEqual(false)
		expect(reason).toEqual("AlreadyStarted")
		expect(profile.scrap).toEqual(100)
	end)

	it("disconnect right after a cancel: the refund is already in the profile when the call returns", function()
		local profile = withWallet(profileWith(1, { "assembling", "paid" }))
		serverCancel(profile, defs[3].id, T0 + 1)
		-- the profile is what gets saved; nothing else holds the refund
		expect(profile.scrap).toEqual(100 + defs[3].scrap)
		expect(profile.inventory.keyMaterials[defs[3].keyMaterial]).toEqual(2 + defs[3].keyCount)
		-- the rejoin settle does not start or re-pay the cancelled order
		local _, started = ModuleQueue.Settle(profile, WORLD, finishAt + 100, speedOf)
		expect(#started).toEqual(0)
		expect(stateOf(profile, 3).started).toEqual(false)
	end)

	it("key parts have no inventory cap, so a refund is never clamped or lost", function()
		local profile = withWallet(profileWith(1, { "assembling", "paid" }))
		profile.inventory.keyMaterials[defs[3].keyMaterial] = 1000000 -- far past anything a player could hold
		serverCancel(profile, defs[3].id, T0 + 1)
		expect(profile.inventory.keyMaterials[defs[3].keyMaterial]).toEqual(1000000 + defs[3].keyCount)
	end)

	it("the order can be paid again after a cancel", function()
		local profile = withWallet(profileWith(1, { "assembling", "paid" }))
		serverCancel(profile, defs[3].id, T0 + 1)
		local index, isActive = ModuleQueue.PayableIndex(profile, WORLD, defs[3].id)
		expect(index).toEqual(3)
		expect(isActive).toEqual(false)
	end)

	it("HeldHint tells the held-parts state for the Ship row", function()
		expect(ModuleQueue.HeldHint(0, 3, false)).toEqual("none")
		expect(ModuleQueue.HeldHint(2, 3, true)).toEqual("some")
		expect(ModuleQueue.HeldHint(3, 3, false)).toEqual("all_unpaid")
		expect(ModuleQueue.HeldHint(3, 3, true)).toEqual("all_paid")
	end)
end)

return true
