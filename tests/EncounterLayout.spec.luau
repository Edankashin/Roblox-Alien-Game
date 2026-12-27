--!strict
-- Round 19C: the first encounter's framing (Shared/CinematicMath.EncounterSolve, data/CrashArrival.Round19C.Encounter) and the end state every
-- way out of the crash arrival shares (CinematicMath.EndState).
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.CinematicMath)
local Data = require(Shared.data.CrashArrival)
local CrashSite = require(Shared.data.CrashSite)

local cfg = Data.Round19C.Encounter
local nominal: Math.EncounterPoints = cfg.Nominal

describe("first encounter framing", function()
	for _, screen in ipairs(cfg.Screens) do
		it("keeps avatar, Moop, wreck, plate, prompt and objective apart on " .. screen.name, function()
			local placement, pose, dir, problem = Math.EncounterSolve(nominal, cfg, screen.aspect)
			expect(problem == nil).toEqual(true)
			local boxes = Math.EncounterBoxes(nominal, pose, cfg, screen.aspect)
			expect(#Math.EncounterProblems(boxes, cfg)).toEqual(0)
			for _, pair in ipairs(cfg.NoOverlap) do
				local a, b = boxes[pair[1]], boxes[pair[2]]
				expect(a ~= nil and b ~= nil).toEqual(true)
				expect(Math.BoxesOverlap(a :: Math.Box, b :: Math.Box, 0)).toEqual(false)
			end
			local moop, wreck, plate = boxes.moop :: Math.Box, boxes.wreck :: Math.Box, boxes.plate :: Math.Box
			expect((moop.u0 + moop.u1) / 2 < 0.5).toEqual(true) -- Moop left of centre
			expect((wreck.u0 + wreck.u1) / 2 > 0.5).toEqual(true) -- the wreck right of it
			expect(plate.u0 >= cfg.Safe.u0 and plate.u1 <= cfg.Safe.u1).toEqual(true) -- the plate in view
			expect(math.abs(dir.x * dir.x + dir.z * dir.z - 1) < 1e-6).toEqual(true)
			expect(placement.behind > 0).toEqual(true)
		end)
		it("shows Moop at least a sixth of the frame tall in the hold shot on " .. screen.name, function()
			local moopCfg = Data.Round19C.Moop
			expect(moopCfg.FrameFraction >= 1 / 6).toEqual(true)
			local distance = Math.DistanceForFraction(moopCfg.Height, moopCfg.FrameFraction, Data.Round19B.HoldCamera.Fov)
			expect(math.abs(Math.FractionAtDistance(moopCfg.Height, distance, Data.Round19B.HoldCamera.Fov) - moopCfg.FrameFraction) < 1e-9).toEqual(true)
			local subject = nominal.moop
			local pose = Math.MoopHoldCamera(subject, nominal.wreck, { x = 0, y = 5, z = 20 }, 1, distance, moopCfg.Up, moopCfg.FocusLift, 0)
			-- the subject's head and feet project to a box at least that tall
			local _, vFeet = Math.Project(subject, pose.eye, pose.focus, Data.Round19B.HoldCamera.Fov, screen.aspect)
			local _, vHead = Math.Project({ x = subject.x, y = subject.y + moopCfg.Height, z = subject.z }, pose.eye, pose.focus, Data.Round19B.HoldCamera.Fov, screen.aspect)
			expect(vFeet ~= nil and vHead ~= nil).toEqual(true)
			expect(((vFeet :: number) - (vHead :: number)) >= 1 / 6 - 0.02).toEqual(true)
		end)
	end
	it("moves Spawn and the Moop point only under the flag, and the designed layout is what the spec solved", function()
		local layout = CrashSite.Round19C
		expect(layout.Spawn.x).toEqual(nominal.avatar.x)
		expect(layout.Spawn.z).toEqual(nominal.avatar.z)
		expect(layout.MoopPoint.x).toEqual(nominal.moop.x)
		expect(layout.MoopPoint.z).toEqual(nominal.moop.z)
		expect(layout.FirstPlate.x).toEqual(nominal.plate.x)
		expect(layout.FirstPlate.z).toEqual(nominal.plate.z)
	end)
	it("projects points behind the eye to nothing and the focus to the screen's centre", function()
		local eye = { x = 0, y = 0, z = 0 }
		local focus = { x = 0, y = 0, z = -10 }
		local u, v = Math.Project(focus, eye, focus, 60, 16 / 9)
		expect(math.abs((u :: number) - 0.5) < 1e-9 and math.abs((v :: number) - 0.5) < 1e-9).toEqual(true)
		local behind = Math.Project({ x = 0, y = 0, z = 5 }, eye, focus, 60, 16 / 9)
		expect(behind == nil).toEqual(true)
	end)
end)

describe("crash arrival end state", function()
	local plateAt = { x = nominal.plate.x, y = 0, z = nominal.plate.z }
	local reasons = { "normal", "skip", "reducedMotion", "lateLoad", "respawn", "reconnect", "interrupted" }
	it("is one and the same table whichever way the moment ends", function()
		local first = Math.EndState(reasons[1], plateAt, 0)
		for _, reason in ipairs(reasons) do
			local state = Math.EndState(reason, plateAt, 0)
			expect(state.plateAt.x).toEqual(first.plateAt.x)
			expect(state.plateAt.z).toEqual(first.plateAt.z)
			expect(state.wreckStage).toEqual(first.wreckStage)
			expect(state.wreckVisible).toEqual(true)
			expect(state.moopPresent).toEqual(true)
			expect(state.cameraFree).toEqual(true)
			expect(state.controlsOn).toEqual(true)
			expect(state.catchTriggered).toEqual(false) -- a skip press never starts a catch
		end
	end)
end)
return true
