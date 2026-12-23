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

return true
