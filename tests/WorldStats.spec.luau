--!strict
-- Shared/WorldStats: per-world counters (string keys, whole numbers) and which figures a card may show.
local Shared = game:GetService("ReplicatedStorage").Shared
local WorldStats = require(Shared.WorldStats)

describe("WorldStats Add", function()
	it("creates a complete record on first use and adds to the right world only", function()
		local map: WorldStats.Map = {}
		WorldStats.Add(map, 1, "catches", 1)
		WorldStats.Add(map, 1, "catches", 1)
		WorldStats.Add(map, 1, "perfects", 1)
		WorldStats.Add(map, 2, "playSeconds", 10)
		expect(map["1"].catches).toEqual(2)
		expect(map["1"].perfects).toEqual(1)
		expect(map["1"].partial).toEqual(nil)
		expect(map["2"].playSeconds).toEqual(10)
		expect(map["2"].catches).toEqual(0)
	end)
	it("ignores bad amounts and keeps a partial flag", function()
		local map: WorldStats.Map = { ["3"] = { catches = 4, perfects = 0, playSeconds = 0, partial = true } }
		WorldStats.Add(map, 3, "catches", -5)
		WorldStats.Add(map, 3, "catches", 0 / 0)
		WorldStats.Add(map, 3, "catches", 1)
		expect(map["3"].catches).toEqual(5)
		expect(map["3"].partial).toEqual(true)
	end)
end)

describe("WorldStats Pick", function()
	local life = { catches = 50, perfects = 5, playSeconds = 999 }
	it("no map or no record is the lifetime totals", function()
		local scope, figures = WorldStats.Pick(nil, 1, life)
		expect(scope).toEqual("all")
		expect(figures.catches).toEqual(50)
		expect((WorldStats.Pick({}, 1, life))).toEqual("all")
	end)
	it("a complete record is the world's, even when it is all zero", function()
		local scope, figures = WorldStats.Pick({ ["1"] = { catches = 0, perfects = 0, playSeconds = 0 } }, 1, life)
		expect(scope).toEqual("world")
		expect(figures.catches).toEqual(0)
	end)
	it("a partial record is since once it has counted something, all while empty", function()
		expect((WorldStats.Pick({ ["1"] = { catches = 0, perfects = 0, playSeconds = 30, partial = true } }, 1, life))).toEqual("since")
		expect((WorldStats.Pick({ ["1"] = { catches = 0, perfects = 0, playSeconds = 0, partial = true } }, 1, life))).toEqual("all")
	end)
end)

return true
