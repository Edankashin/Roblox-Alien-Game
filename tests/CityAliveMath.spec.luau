--!strict
-- Shared/CityAliveMath and data/CityAlive: stage from progress, the element table, and the forced stage.
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.CityAliveMath)
local Data = require(Shared.data.CityAlive)

local function stage(modules: number, notes: number, repairs: number, crew: boolean, gridLit: boolean?): number
	local lit = gridLit == true
	return Math.StageFor(Math.Score({ modules = modules, notes = notes, repairs = repairs, crew = crew, gridLit = lit }, Data.Score), Data.Stages, not lit)
end

describe("CityAliveMath stages", function()
	it("a fresh arrival sees the dark city", function()
		expect(stage(0, 0, 0, false)).toEqual(0)
	end)
	it("the first repair with a crew lights the streets", function()
		expect(stage(0, 0, 1, true)).toEqual(1)
	end)
	it("one module alone lights the streets", function()
		expect(stage(1, 0, 0, false)).toEqual(1)
	end)
	it("never goes down as progress grows", function()
		local last = 0
		for modules = 0, 6 do
			for notes = 0, 5 do
				local now = stage(modules, notes, 3, true)
				expect(now >= last or notes == 0).toEqual(true)
				if notes > 0 then
					last = now
				end
			end
			last = 0
		end
		expect(stage(2, 2, 3, true) >= stage(1, 2, 3, true)).toEqual(true)
		expect(stage(2, 3, 3, true) >= stage(2, 2, 3, true)).toEqual(true)
	end)
	it("the finished world is fully alive", function()
		expect(stage(6, 5, 3, true, true)).toEqual(#Data.Stages)
	end)
	it("Light Up Neon Nexus lights the whole city, and nothing else does", function()
		expect(stage(5, 0, 0, false, true)).toEqual(#Data.Stages)
		expect(stage(4, 5, 3, true, false) < #Data.Stages).toEqual(true)
		expect(stage(4, 5, 3, true, false)).toEqual(#Data.Stages - 1)
	end)
	it("the grid module is a real World 3 module and the points fit the top stage", function()
		local Modules = require(Shared.data.Modules)
		local found = false
		for _, def in ipairs(Modules.Worlds[Data.WorldId]) do
			found = found or def.id == Data.Score.GridModule
		end
		expect(found).toEqual(true)
		expect(Data.Score.GridPoints + 5 * Data.Score.PerModule >= Data.Stages[#Data.Stages].minScore).toEqual(true)
	end)
	it("repairs are capped so they cannot reach the top alone", function()
		expect(stage(0, 0, 1000, true) < #Data.Stages).toEqual(true)
	end)
	it("bad inputs count as zero", function()
		expect(stage(-4, -1, -2, false)).toEqual(0)
	end)
	it("stage minimums rise", function()
		local last = 0
		for _, row in ipairs(Data.Stages) do
			expect(row.minScore > last).toEqual(true)
			last = row.minScore
		end
	end)
end)

describe("CityAliveMath notes and forcing", function()
	it("steps done from the saved index", function()
		expect(Math.NotesDone(nil, 5)).toEqual(0)
		expect(Math.NotesDone(1, 5)).toEqual(0)
		expect(Math.NotesDone(3, 5)).toEqual(2)
		expect(Math.NotesDone(6, 5)).toEqual(5)
		expect(Math.NotesDone(99, 5)).toEqual(5)
	end)
	it("a valid forced stage wins, an invalid one is ignored", function()
		expect(Math.Effective(1, 4, 4)).toEqual(4)
		expect(Math.Effective(3, 0, 4)).toEqual(0)
		expect(Math.Effective(2, -1, 4)).toEqual(2)
		expect(Math.Effective(2, 9, 4)).toEqual(2)
		expect(Math.Effective(2, nil, 4)).toEqual(2)
		expect(Math.Effective(2, 1.5, 4)).toEqual(2)
	end)
	it("an awake element stays awake in later stages", function()
		expect(Math.IsAwake(2, 1)).toEqual(false)
		expect(Math.IsAwake(2, 2)).toEqual(true)
		expect(Math.IsAwake(2, 4)).toEqual(true)
	end)
end)

describe("data/CityAlive", function()
	it("every element wakes at a real stage and ids are unique", function()
		local seen: { [string]: boolean } = {}
		for _, element in ipairs(Data.Elements) do
			expect(element.wake >= 1 and element.wake <= #Data.Stages).toEqual(true)
			expect(seen[element.id]).toEqual(nil)
			seen[element.id] = true
		end
	end)
	it("stays lightweight", function()
		local lights = 0
		for _, element in ipairs(Data.Elements) do
			if element.kind == "Lamp" or element.kind == "Beacon" then
				lights += 1
			end
		end
		expect(lights <= 8).toEqual(true)
		expect(#Data.Elements <= 40).toEqual(true)
	end)
	it("every stage wakes something", function()
		for index = 1, #Data.Stages do
			local woke = false
			for _, element in ipairs(Data.Elements) do
				woke = woke or element.wake == index
			end
			expect(woke).toEqual(true)
		end
	end)
end)

describe("CityAliveMath blackout", function()
	local Look = Data.BlackoutLook
	local function share(ids: { string }, launched: boolean?): number
		local done: { [string]: boolean } = {}
		for _, id in ipairs(ids) do
			done[id] = true
		end
		return Math.RestoredShare(done, Look.Shares, Data.Score.GridModule, launched)
	end
	it("the hash is stable and in range", function()
		expect(Math.Hash(12.5, 3, -40, 1)).toEqual(Math.Hash(12.5, 3, -40, 1))
		for i = 1, 200 do
			local h = Math.Hash(i * 3.3, i % 7, -i * 1.7, 1)
			expect(h >= 0 and h < 1).toEqual(true)
		end
	end)
	it("shares grow with modules and stay below 1 until the grid", function()
		expect(share({})).toEqual(0)
		expect(share({ "CircuitHull" }) > 0).toEqual(true)
		expect(share({ "CircuitHull", "PlasmaThrusters" }) > share({ "CircuitHull" })).toEqual(true)
		expect(share({ "CircuitHull", "PlasmaThrusters", "HoloPod", "LinkArray", "NexusEngine" }) < 1).toEqual(true)
	end)
	it("the grid module or a launch restores everything", function()
		expect(share({ "CityGrid" })).toEqual(1)
		expect(share({}, true)).toEqual(1)
	end)
	it("a fully restored share lights every rank, and share 0 lights none", function()
		for i = 0, 20 do
			expect(Math.IsLit(i / 20, 1)).toEqual(true)
			expect(Math.IsLit(i / 20, 0)).toEqual(false)
		end
	end)
	it("a part lit at one share stays lit at a larger share", function()
		for i = 1, 100 do
			local rank = Math.Rank(i * 2.1, 5, -i * 1.3, Look.DistanceWeight, Look.MaxDistance)
			for _, a in ipairs({ 0.1, 0.3, 0.6 }) do
				if Math.IsLit(rank, a) then
					expect(Math.IsLit(rank, a + 0.2)).toEqual(true)
				end
			end
		end
	end)
	it("the emergency fraction is roughly the data's and independent of progress", function()
		local n, hit = 2000, 0
		for i = 1, n do
			if Math.IsEmergency(i * 1.7, i % 11, i * -2.3, Look.Emergency) then
				hit += 1
			end
		end
		expect(math.abs(hit / n - Look.Emergency) < 0.05).toEqual(true)
	end)
	it("the sweep goes outward from the camp", function()
		expect(Math.SweepDelay(0, 3)).toEqual(0)
		expect(Math.SweepDelay(1, 3)).toEqual(3)
		expect(Math.SweepDelay(0.5, 3) < Math.SweepDelay(0.8, 3)).toEqual(true)
	end)
	it("module shares name real World 3 modules and leave room for the grid", function()
		local total = 0
		for id, value in pairs(Look.Shares) do
			total += value
			local found = false
			for _, module in ipairs(require(Shared.data.Modules).Worlds[3]) do
				found = found or module.id == id
			end
			expect(found).toEqual(true)
		end
		expect(total + Look.Emergency < 0.9).toEqual(true)
	end)
end)

describe("CityAliveMath route and steps (T-R14-NEON)", function()
	local Route = Data.BlackoutLook.Route
	it("distance to a segment clamps at its ends", function()
		expect(Math.SegmentDistance(0, 5, { x = 0, z = 0 }, { x = 10, z = 0 })).toEqual(5)
		expect(Math.SegmentDistance(-3, 4, { x = 0, z = 0 }, { x = 10, z = 0 })).toEqual(5)
		expect(Math.SegmentDistance(13, 4, { x = 0, z = 0 }, { x = 10, z = 0 })).toEqual(5)
	end)
	it("the route keeps the spawn, ship, stations and shrine bright and the far city out", function()
		for _, p in ipairs({ { 0, 0 }, { 0, -20 }, { -17, 6 }, { 17, 6 }, { 0, 19 }, { -8, 27 }, { 0, 56 } }) do
			expect(Math.NearRoute(p[1], p[2], Route.Lines, Route.Width)).toEqual(true)
		end
		expect(Math.NearRoute(-60, -30, Route.Lines, Route.Width)).toEqual(false)
		expect(Math.NearRoute(80, 80, Route.Lines, Route.Width)).toEqual(false)
	end)
	it("a forced step finishes the first N modules and cues only the new ones", function()
		local ids = { "A", "B", "C" }
		local two = Math.DoneForStep(ids, 2)
		expect(two.A and two.B and two.C == nil).toEqual(true)
		expect(Math.DoneForStep(ids, 9).C).toEqual(true)
		expect(Math.DoneForStep(ids, -1).A).toEqual(nil)
		local fresh = Math.NewlyDone(ids, Math.DoneForStep(ids, 1), Math.DoneForStep(ids, 3))
		expect(#fresh).toEqual(2)
		expect(fresh[1]).toEqual("B")
		expect(#Math.NewlyDone(ids, two, two)).toEqual(0)
	end)
	it("every World 3 module has a cue line", function()
		for _, module in ipairs(require(Shared.data.Modules).Worlds[3]) do
			expect(Data.BlackoutLook.Cues.Keys[module.id] ~= nil).toEqual(true)
		end
	end)
end)

return {}
