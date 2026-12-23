--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local ModelInstall = require(Shared.ModelInstall)
local RigSource = require(Shared.RigSource)
local Rigs = require(Shared.data.Rigs)
local RigsCube = require(Shared.data.RigsCube)
local CubeAssets = require(Shared.data.CubeAssets)
local ModelAssets = require(Shared.data.ModelAssets)
local Species = require(Shared.data.Species)

local OLD_ID, CUBE_ID = 11, 22
local oldIds = { A = OLD_ID, B = OLD_ID }
local cubeIds = { A = CUBE_ID, B = 0 }
local oldRows = { A = { height = 1 }, B = { height = 2 } } :: any
local cubeRows = { A = { height = 3 }, B = { height = 4 } } :: any

describe("ModelInstall.ModelId (the cube switch)", function()
	it("flag off: every name keeps its old id", function()
		for name in pairs(oldIds) do
			local id, isCube = ModelInstall.ModelId(false, name, oldIds, cubeIds)
			expect(id).toEqual(OLD_ID)
			expect(isCube).toEqual(false)
		end
	end)
	it("flag on: the cube id where there is a positive one, else the old id", function()
		local idA, cubeA = ModelInstall.ModelId(true, "A", oldIds, cubeIds)
		expect(idA).toEqual(CUBE_ID)
		expect(cubeA).toEqual(true)
		local idB, cubeB = ModelInstall.ModelId(true, "B", oldIds, cubeIds)
		expect(idB).toEqual(OLD_ID)
		expect(cubeB).toEqual(false)
	end)
	it("a name the cube table lacks keeps the old id", function()
		local id, isCube = ModelInstall.ModelId(true, "C", { C = OLD_ID }, cubeIds)
		expect(id).toEqual(OLD_ID)
		expect(isCube).toEqual(false)
	end)
end)

describe("ModelInstall.FlattenPlan", function()
	it("moves only the parts below a wrapper", function()
		local plan = ModelInstall.FlattenPlan({ { name = "Body", depth = 2 }, { name = "earR", depth = 2 }, { name = "x", depth = 1 } })
		expect(#plan.move).toEqual(2)
		expect(plan.move[1]).toEqual(1)
		expect(plan.move[2]).toEqual(2)
		expect(#plan.duplicates).toEqual(0)
	end)
	it("reports a repeated name once", function()
		local plan = ModelInstall.FlattenPlan({ { name = "Body", depth = 2 }, { name = "Body", depth = 2 }, { name = "Body", depth = 2 } })
		expect(#plan.duplicates).toEqual(1)
		expect(plan.duplicates[1]).toEqual("Body")
	end)
end)

describe("RigSource.Pick", function()
	it("flag off: the old row for every species", function()
		expect(RigSource.Pick(false, "A", cubeIds, oldRows, cubeRows, true).height).toEqual(1)
		expect(RigSource.Pick(false, "B", cubeIds, oldRows, cubeRows, nil).height).toEqual(2)
	end)
	it("flag on: the cube row for a species with a cube id, the old one otherwise", function()
		expect(RigSource.Pick(true, "A", cubeIds, oldRows, cubeRows, nil).height).toEqual(3)
		expect(RigSource.Pick(true, "B", cubeIds, oldRows, cubeRows, nil).height).toEqual(2)
	end)
	it("flag on but the model on screen is an old one: the old row", function()
		expect(RigSource.Pick(true, "A", cubeIds, oldRows, cubeRows, false).height).toEqual(1)
	end)
	it("a species with no row anywhere has none", function()
		expect(RigSource.Pick(true, "Z", cubeIds, oldRows, cubeRows, true)).toEqual(nil)
	end)
end)

describe("the shipped data", function()
	it("the flag is on (B83), so Row is the cube row wherever there is one", function()
		for id, row in pairs(Rigs.Species) do
			expect(RigSource.Row(id, true)).toEqual(RigsCube.Species[id] or row)
		end
	end)
	local CUBE_NATIVE: { [string]: boolean } = { Kevin = true }
	it("every cube asset is a live species with a positive id and a cube rig row", function()
		local live = {}
		for _, def in ipairs(Species.List) do
			live[def.id] = true
		end
		for id, asset in pairs(CubeAssets.AssetIds) do
			expect(live[id]).toEqual(true)
			expect(asset > 0).toEqual(true)
			expect(RigsCube.Species[id] ~= nil).toEqual(true)
			-- the old model the flag-off path falls back to; a species born on the cube pipeline (Kevin) never had one
			expect(CUBE_NATIVE[id] == true or ModelAssets.AssetIds[id] ~= nil).toEqual(true)
		end
	end)
	it("the model Moop is keyed by its species id", function()
		expect(RigsCube.Species.Moop).toEqual(nil)
		expect(RigsCube.Species.Mossbop ~= nil).toEqual(true)
	end)
end)

describe("RigSource.PickCandidate (Round 13 development candidates)", function()
	local ids = { A = { two = 5, art = 6 }, B = { two = 0 } }
	local rigs = { two = { A = { height = 7 }, B = { height = 8 } }, art = { A = { height = 9 } } } :: any
	it("gives the candidate row for the current variant, only when enabled and in Studio", function()
		expect((RigSource.PickCandidate(true, true, "A", "art", ids, rigs, true) :: any).height).toEqual(9)
		expect((RigSource.PickCandidate(true, true, "A", "two", ids, rigs, nil) :: any).height).toEqual(7)
		expect(RigSource.PickCandidate(false, true, "A", "art", ids, rigs, true)).toEqual(nil)
		expect(RigSource.PickCandidate(true, false, "A", "art", ids, rigs, true)).toEqual(nil)
	end)
	it("gives nothing for a species without a positive id for that variant, an unknown species, or a model that is not a cube one", function()
		expect(RigSource.PickCandidate(true, true, "B", "two", ids, rigs, true)).toEqual(nil)
		expect(RigSource.PickCandidate(true, true, "B", "art", ids, rigs, true)).toEqual(nil)
		expect(RigSource.PickCandidate(true, true, "C", "art", ids, rigs, true)).toEqual(nil)
		expect(RigSource.PickCandidate(true, true, "A", "art", ids, rigs, false)).toEqual(nil)
	end)
	it("outside Studio the live rows are untouched", function()
		-- the headless run is not Studio, so Row answers what Pick answers
		local row = RigSource.Row("Frostfang", true)
		expect(row).toEqual(RigSource.Pick(true, "Frostfang", CubeAssets.AssetIds :: any, Rigs.Species :: any, RigsCube.Species :: any, true))
	end)
end)

return true
