--!strict
-- Per-world regression checks (Round 9, T-R9-REGRESS), run for every world that has ship modules, so a world added later is
-- checked without editing this file:
--   B86: the Warden catch pays the Quest key material the world's last module needs (it once paid WardenCore everywhere,
--        which left World 2's Frost Engine and World 3's Nexus Engine unfinishable).
--   B87 (every module has a camp slot) is tools/tests/test_world_regression.py: data/Camp builds Vector3s, which this runner lacks.
local Shared = game:GetService("ReplicatedStorage").Shared
local Modules = require(Shared.data.Modules)
local KeyMaterials = require(Shared.data.KeyMaterials)
local Worlds = require(Shared.data.Worlds)
local WardenCore = require(Shared.WardenCore)

local function worldsWithModules(): { number }
	local ids = {}
	for worldId in pairs(Modules.Worlds) do
		table.insert(ids, worldId)
	end
	table.sort(ids)
	return ids
end

describe("every world with ship modules", function()
	it("there is more than one, so the checks below are not vacuous", function()
		expect(#worldsWithModules() >= 3).toEqual(true)
	end)

	for _, worldId in ipairs(worldsWithModules()) do
		local defs = Modules.Worlds[worldId]

		it(("world %d: has a Warden, and the Warden pays a Quest Core of this world"):format(worldId), function()
			expect(Worlds[worldId] ~= nil and Worlds[worldId].warden ~= "").toEqual(true)
			local core = WardenCore.For(worldId)
			expect(core ~= nil).toEqual(true)
			expect(WardenCore.PaidIn(worldId)).toEqual(core :: string)
		end)

		it(("world %d: every Quest key material a module needs is the one the Warden pays"):format(worldId), function()
			local needsQuestCore = false
			for _, def in ipairs(defs) do
				local row = (KeyMaterials :: any)[def.keyMaterial]
				expect(row ~= nil).toEqual(true)
				if row and row.condition == "Quest" then
					needsQuestCore = true
					expect(def.keyMaterial).toEqual(WardenCore.PaidIn(worldId))
				end
			end
			expect(needsQuestCore).toEqual(true) -- each world's finale is the Warden's Core
		end)

	end
end)

describe("WardenCore", function()
	it("pays World 1's Core in a world with no Quest material written yet", function()
		expect(WardenCore.For(99)).toEqual(nil)
		expect(WardenCore.PaidIn(99)).toEqual("WardenCore")
	end)
end)

return true
