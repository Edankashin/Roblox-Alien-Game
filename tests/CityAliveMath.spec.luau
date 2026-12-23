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

return {}
