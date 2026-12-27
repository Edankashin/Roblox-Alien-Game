--!strict
-- Round 19C: CinematicMath.ClearView picks the first clear camera eye (line of sight and near clearance are injected).
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.CinematicMath)
local Data = require(Shared.data.CrashArrival)

local rule = Data.Round19C.View
local subject: Math.Vec = { x = 0, y = 0, z = 0 }
local pose: Math.Pose = { eye = { x = 10, y = 2, z = 0 }, focus = subject }
local targets: { Math.Vec } = { { x = 0, y = 3, z = 0 }, { x = 0, y = 0.6, z = 0 } }
local function always(_a: Math.Vec, _b: Math.Vec): boolean
	return true
end
local function room(_eye: Math.Vec): boolean
	return true
end

describe("clear camera selection", function()
	it("keeps a clear designed pose untouched", function()
		local result, changed, found = Math.ClearView(pose, subject, targets, always, room, rule)
		expect(changed).toEqual(false)
		expect(found).toEqual(true)
		expect(result.eye.x).toEqual(10)
	end)
	it("moves a blocked eye to the nearest clear alternate, keeping the focus", function()
		-- a wall on the +X side: any eye with x > 3 cannot see the subject
		local function walled(eye: Math.Vec, _t: Math.Vec): boolean
			return eye.x <= 3
		end
		local result, changed, found = Math.ClearView(pose, subject, targets, walled, room, rule)
		expect(changed).toEqual(true)
		expect(found).toEqual(true)
		expect(result.eye.x <= 3).toEqual(true)
		expect(result.focus.x).toEqual(subject.x)
		-- nearest first: the smallest yaw offset that works is tried before bigger ones
		local planar = math.sqrt((result.eye.x - subject.x) ^ 2 + (result.eye.z - subject.z) ^ 2)
		expect(planar <= 10 * 1.3 + 1e-6).toEqual(true)
	end)
	it("rejects an eye that has no room even when the view is clear", function()
		local function crowded(eye: Math.Vec): boolean
			return eye.x < 5
		end
		local result, _changed, found = Math.ClearView(pose, subject, targets, always, crowded, rule)
		expect(found).toEqual(true)
		expect(result.eye.x < 5).toEqual(true)
	end)
	it("returns the designed pose, flagged not found, when nothing is clear", function()
		local function never(_a: Math.Vec, _b: Math.Vec): boolean
			return false
		end
		local result, changed, found = Math.ClearView(pose, subject, targets, never, room, rule)
		expect(found).toEqual(false)
		expect(changed).toEqual(false)
		expect(result.eye.x).toEqual(10)
	end)
end)
return true
