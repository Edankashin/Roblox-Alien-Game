--!strict
-- The first five minutes as data (round 5 FTUE): the catch comes first, the trainee and the plates stand in open view near the
-- camp, and the first catch plus the plates still pay for the Hull Frame.
local Shared = game:GetService("ReplicatedStorage").Shared
local Tutorial = require(Shared.data.Tutorial)
local KeyMaterials = require(Shared.data.KeyMaterials)

local KEEP_CLEAR_RADIUS = 38 -- world1.json keepClear around the camp: no flora inside it
local TRAINEE_MAX_STUDS = 25
local HULL_FRAME_SCRAP = 60 -- data/Modules HullFrame.scrap

describe("Tutorial FTUE", function()
	it("opens with the first catch, then the plates, then the Hull Frame", function()
		expect(Tutorial.Steps[1].trigger.kind).toEqual("catchSpecies")
		expect(Tutorial.Steps[1].spawn ~= nil).toEqual(true)
		expect(Tutorial.Steps[2].trigger.kind).toEqual("collect")
		expect(Tutorial.Steps[3].trigger.moduleId).toEqual("HullFrame")
	end)

	it("puts the trainee in the first view, inside the open camp circle", function()
		local at = Tutorial.TraineeOffset
		local distance = math.sqrt(at.x * at.x + at.z * at.z)
		expect(distance <= TRAINEE_MAX_STUDS).toEqual(true)
		expect(at.z < 0).toEqual(true) -- ahead of the spawn camera (it faces -Z)
	end)

	it("keeps every plate inside the open camp circle", function()
		for _, point in ipairs(Tutorial.PlatePoints) do
			expect(math.sqrt(point.x * point.x + point.z * point.z) <= KEEP_CLEAR_RADIUS).toEqual(true)
		end
	end)

	it("has a point for every plate the step asks for, and the plates' tutorial Scrap covers the Hull Frame's 60", function()
		local first = Tutorial.Steps[2].trigger
		local count = first.count or 1
		expect(#Tutorial.PlatePoints >= count).toEqual(true)
		expect((KeyMaterials.WreckPlate.tutorialScrap or 0) * count >= HULL_FRAME_SCRAP).toEqual(true)
	end)
end)
return true
