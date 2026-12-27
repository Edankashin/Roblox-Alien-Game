--!strict
-- Round 19C closeout: the Moop shot is chosen once and locked, the arrival never restarts after it ended, the objective line depends on watch vs skip.
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.CinematicMath)

describe("CrashCloseout", function()
	it("locks the chosen pose and never calls choose again", function()
		local locks: { [string]: Math.Vec } = {}
		local calls = 0
		local designed: Math.Pose = { eye = { x = 1, y = 2, z = 3 }, focus = { x = 0, y = 0, z = 0 } }
		local first = Math.LockedPose(locks, "moop", designed, function(p: Math.Pose): Math.Pose
			calls += 1
			return { eye = { x = p.eye.x + 4, y = p.eye.y, z = p.eye.z - 1 }, focus = p.focus }
		end)
		expect(first.eye.x).toBeClose(5, 1e-6)
		local moved: Math.Pose = { eye = { x = 10, y = 2, z = 3 }, focus = { x = 0, y = 0, z = 0 } }
		local second = Math.LockedPose(locks, "moop", moved, function(p: Math.Pose): Math.Pose
			calls += 1
			return p
		end)
		expect(calls).toEqual(1)
		expect(second.eye.x).toBeClose(14, 1e-6)
		expect(second.eye.z).toBeClose(2, 1e-6)
	end)
	it("does not restart after the arrival ended or for another client", function()
		expect(Math.ArrivalMayStart(true, false, false, true)).toEqual(true)
		expect(Math.ArrivalMayStart(true, false, true, true)).toEqual(false)
		expect(Math.ArrivalMayStart(true, true, false, true)).toEqual(false)
		expect(Math.ArrivalMayStart(false, false, false, true)).toEqual(false)
		expect(Math.ArrivalMayStart(true, false, false, false)).toEqual(false)
	end)
	it("picks the action for a viewer and the premise for a skipper", function()
		expect(Math.ObjectiveLineKey(true, "PREMISE", "ACTION")).toEqual("ACTION")
		expect(Math.ObjectiveLineKey(false, "PREMISE", "ACTION")).toEqual("PREMISE")
	end)
	it("the hand-back arc stays clear of the avatar and above the ground path", function()
		local a: Math.Pose = { eye = { x = 0, y = 2, z = 0 }, focus = { x = 0, y = 2, z = 5 } }
		local b: Math.Pose = { eye = { x = 0, y = 6, z = 20 }, focus = { x = 0, y = 2, z = 30 } }
		local avoid = { x = 0, y = 2, z = 10 }
		for i = 0, 20 do
			local p = Math.ArcBlend(a, b, i / 20, 3, avoid, 5)
			local dx, dy, dz = p.eye.x - avoid.x, p.eye.y - avoid.y, p.eye.z - avoid.z
			expect(math.sqrt(dx * dx + dy * dy + dz * dz) >= 5 - 1e-6).toEqual(true)
		end
		local start = Math.ArcBlend(a, b, 0, 3, avoid, 5)
		local finish = Math.ArcBlend(a, b, 1, 3, avoid, 5)
		expect(start.eye.z).toBeClose(0, 1e-6)
		expect(finish.eye.z).toBeClose(20, 1e-6)
	end)
	it("puts Moop off the follow axis and keeps the wreck near it", function()
		local avatar: Math.Vec = { x = 0, y = 0, z = 0 }
		local moop: Math.Vec = { x = 0, y = 0, z = 10 } -- straight ahead: would hide behind the avatar
		local wreck: Math.Vec = { x = 15, y = 0, z = 15 }
		local axis = Math.FollowAxis(avatar, moop, wreck, 35)
		expect(Math.OffAxisDegrees(avatar, axis, moop)).toBeClose(35, 1e-3)
		expect(Math.OffAxisDegrees(avatar, axis, wreck) < 45).toEqual(true)
	end)
end)

return true
