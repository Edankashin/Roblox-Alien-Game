--!strict
-- Shared.CrewPlanMath: the Auto-assign pass is deterministic, seats the faster alien first, and the preview reports exactly the change
-- (and the Scrap/min) the pass makes. Shared.MaterialInfo reads the ship part and condition from data.
local Shared = game:GetService("ReplicatedStorage").Shared
local Plan = require(Shared.CrewPlanMath)
local Economy = require(Shared.Economy)
local Config = require(Shared.data.Config)
local Sizes = require(Shared.data.Sizes)
local Growth = require(Shared.data.Growth)
local MaterialInfo = require(Shared.MaterialInfo)

local function alien(uid: string, level: number, station: string?): any
	return { uid = uid, species = "Mossbop", level = level, overlay = "None", size = Sizes.Default, caughtAt = 0,
		workedSeconds = Growth.ById.Hatchling.workedSeconds, station = station }
end
local function profileOf(records: { any }, slots: number): any
	local aliens = {}
	for _, r in ipairs(records) do
		aliens[r.uid] = r
	end
	return { aliens = aliens, companions = {}, world = { current = 1, unlocked = { 1 } },
		stations = { Gather = { assigned = {}, slots = slots }, Build = { assigned = {}, slots = slots }, Spark = { assigned = {}, slots = slots } } }
end
local never = function(_: any): boolean return false end

describe("CrewPlanMath", function()
	it("seats the faster alien in the only slot", function()
		local p = profileOf({ alien("a", 1, "Gather"), alien("b", 3, nil) }, 1)
		local seats = Plan.Plan(p, never)
		expect(#seats).toEqual(1)
		expect(seats[1].uid).toEqual("b")
		expect(seats[1].job).toEqual("Gather")
	end)
	it("preview lists the swap and the income change from the same pass", function()
		local p = profileOf({ alien("a", 1, "Gather"), alien("b", 3, nil) }, 1)
		local preview = Plan.Preview(p, never)
		expect(#preview.changes).toEqual(2)
		local expected = (Economy.workSpeed(p.aliens.b) - Economy.workSpeed(p.aliens.a)) * Config.BaseScrapPerSecond * 60
		expect(preview.deltaPerMinute).toBeClose(expected, 0.0001)
	end)
	it("no changes when the crew already sits in the plan", function()
		local p = profileOf({ alien("a", 1, nil), alien("b", 3, "Gather") }, 1)
		expect(#Plan.Preview(p, never).changes).toEqual(0)
	end)
	it("off-crew aliens take no seat", function()
		local p = profileOf({ alien("a", 3, nil) }, 1)
		expect(#Plan.Plan(p, function(): boolean return true end)).toEqual(0)
	end)
end)

describe("MaterialInfo", function()
	it("names the ship part that consumes a material and its condition", function()
		local plate = MaterialInfo.Uses("WreckPlate")
		expect(plate[1].moduleName).toEqual("Hull Frame")
		local shard = MaterialInfo.Uses("StormShard")
		expect(shard[1].moduleName).toEqual("Nav Array")
		expect(MaterialInfo.ConditionKey("StormShard")).toEqual("Rain")
		expect(MaterialInfo.ConditionKey("WreckPlate")).toEqual("Any")
	end)
end)
return true
