--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.CinematicMath)
local Data = require(Shared.data.CrashArrival)
local Strings = require(Shared.strings.en)

local cfg = Data.Round19B
local tl = cfg.Timeline
local path: Math.StagedPath = {
	Start = cfg.Path.Start,
	ChaseEnd = cfg.Path.ChaseEnd,
	BrushEnd = cfg.Path.BrushEnd,
	Rest = { x = 0, y = 0, z = 0 },
	FinalHeading = cfg.Path.FinalHeading,
}
local total = Math.StagedTotal(tl)
local restTime = Math.StagedRestTime(tl)

local function near(a: number, b: number, eps: number?): boolean
	return math.abs(a - b) <= (eps or 1e-6)
end

local function dist(a: Math.Vec, b: Math.Vec): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2)
end

describe("CinematicMath staged crash (Round 19B storyboard)", function()
	it("runs 6.5 seconds in the storyboard's four shots", function()
		expect(near(total, 6.5, 1e-6)).toEqual(true)
		expect(near(tl.chase, 1.6)).toEqual(true)
		expect(near(tl.chase + tl.brush, 3.0)).toEqual(true)
		expect(near(restTime, 4.8)).toEqual(true)
	end)
	it("walks chase, brush, skid, hold, done", function()
		local at = 0
		for _, name in ipairs({ "chase", "brush", "skid", "hold" }) do
			local phase, progress = Math.StagedPhase(at + 1e-6, tl)
			expect(phase).toEqual(name)
			expect(progress < 0.01).toEqual(true)
			at += (tl :: any)[name]
		end
		local phase, progress = Math.StagedPhase(total, tl)
		expect(phase).toEqual("done")
		expect(progress).toEqual(1)
		expect((Math.StagedPhase(-5, tl))).toEqual("chase")
		local _, mid = Math.StagedPhase(tl.chase / 2, tl)
		expect(near(mid, 0.5)).toEqual(true)
	end)
	it("keeps the ship path continuous, starting at Start and ending exactly at Rest with no speed", function()
		expect(dist(Math.StagedShipPosition(0, tl, path), path.Start) < 1e-9).toEqual(true)
		expect(dist(Math.StagedShipPosition(tl.chase, tl, path), path.ChaseEnd) < 1e-6).toEqual(true)
		expect(dist(Math.StagedShipPosition(tl.chase + tl.brush, tl, path), path.BrushEnd) < 1e-6).toEqual(true)
		for _, join in ipairs({ tl.chase, tl.chase + tl.brush }) do
			expect(dist(Math.StagedShipPosition(join - 1e-6, tl, path), Math.StagedShipPosition(join + 1e-6, tl, path)) < 0.01).toEqual(true)
		end
		expect(dist(Math.StagedShipPosition(restTime, tl, path), path.Rest) < 1e-9).toEqual(true)
		expect(dist(Math.StagedShipPosition(total + 3, tl, path), path.Rest) < 1e-9).toEqual(true)
		expect(Math.StagedShipSpeed(restTime + 0.5, tl, path) < 1e-6).toEqual(true)
		expect(Math.StagedShipSpeed(restTime - 0.05, tl, path) < Math.StagedShipSpeed(tl.chase + tl.brush, tl, path)).toEqual(true)
	end)
	it("descends from above to the ground and travels toward -X like the wreck's nose", function()
		local last = math.huge
		for i = 0, 20 do
			local p = Math.StagedShipPosition((tl.chase + tl.brush) * i / 20, tl, path)
			expect(p.y <= last + 1e-6).toEqual(true)
			last = p.y
		end
		for i = 0, 20 do
			local p = Math.StagedShipPosition(restTime * i / 20, tl, path)
			expect(p.y > path.Rest.y - 1).toEqual(true) -- it never digs in deeper than a furrow
		end
		expect(path.Start.y - path.Rest.y >= 40).toEqual(true)
		expect(path.Start.x > path.Rest.x).toEqual(true)
		local late = Math.StagedShipHeading(tl.chase + tl.brush + 0.2, tl, path)
		expect(late.x < -0.8).toEqual(true)
	end)
	it("heading is a unit vector, even at rest", function()
		for _, t in ipairs({ 0, 0.4, tl.chase + 0.3, restTime - 0.01, restTime, total }) do
			local h = Math.StagedShipHeading(t, tl, path)
			expect(near(h.x * h.x + h.y * h.y + h.z * h.z, 1, 1e-6)).toEqual(true)
		end
	end)
	it("banks through the flight and settles to the wreck's attitude at rest", function()
		expect(Math.StagedShipRoll(0, tl, cfg.Bank)).toEqual(0)
		expect(near(Math.StagedShipRoll(tl.chase, tl, cfg.Bank), cfg.Bank.ChaseBank, 1e-6)).toEqual(true)
		expect(near(Math.StagedShipRoll(tl.chase + tl.brush, tl, cfg.Bank), cfg.Bank.BrushBank, 1e-6)).toEqual(true)
		expect(near(Math.StagedShipRoll(restTime, tl, cfg.Bank), 0, 1e-6)).toEqual(true)
		expect(Math.StagedSettle(0, tl)).toEqual(0)
		expect(Math.StagedSettle(tl.chase + tl.brush, tl)).toEqual(0)
		expect(near(Math.StagedSettle(restTime, tl), 1, 1e-9)).toEqual(true)
		expect(Math.StagedSettle(total, tl)).toEqual(1)
	end)
	it("puts the chase camera behind and above the tail, looking ahead and down", function()
		local ship = { x = 0, y = 100, z = 0 }
		local heading = { x = -1, y = 0, z = 0 }
		local pose = Math.ChaseCamera(ship, heading, 0, cfg.ChaseCamera)
		expect(pose.eye.x > ship.x).toEqual(true)
		expect(pose.eye.y > ship.y).toEqual(true)
		expect(pose.focus.x < ship.x).toEqual(true)
		expect(pose.focus.y < ship.y).toEqual(true)
		local closer = Math.ChaseCamera(ship, heading, 1, cfg.ChaseCamera)
		expect(closer.eye.x < pose.eye.x).toEqual(true)
	end)
	it("puts the side camera on the door side with the ship crossing the same way", function()
		local ship = { x = 0, y = 10, z = 0 }
		local heading = { x = -1, y = 0, z = 0 }
		local a = Math.SideCamera(ship, heading, 0, cfg.SideCamera)
		expect(near(a.eye.z, cfg.SideCamera.Side, 1e-6)).toEqual(true) -- +Z, the door side
		expect(near(a.eye.y, ship.y + cfg.SideCamera.Up, 1e-6)).toEqual(true)
		local b = Math.SideCamera({ x = -20, y = 10, z = 0 }, heading, 0, cfg.SideCamera)
		expect(b.eye.x < a.eye.x).toEqual(true) -- it tracks with the ship
		expect(a.focus.x < ship.x).toEqual(true) -- looking along the flight
		expect(Math.SideCamera(ship, heading, 1, cfg.SideCamera).eye.z > a.eye.z).toEqual(true)
	end)
	it("holds the wide camera low outside the path and pushes in", function()
		local rest = { x = 0, y = 4, z = 0 }
		local a = Math.WideCamera({ x = 40, y = 4, z = 0 }, rest, 0, cfg.WideCamera)
		expect(a.eye.z > 20).toEqual(true)
		expect(a.eye.y - rest.y < 6).toEqual(true)
		local b = Math.WideCamera({ x = 0, y = 4, z = 0 }, rest, 1, cfg.WideCamera)
		expect(b.eye.z < a.eye.z).toEqual(true)
	end)
	it("frames the subject through the hold, or just drifts when there is none", function()
		local rest = { x = 0, y = 4, z = 0 }
		local eye = { x = 14, y = 7, z = 36 }
		local start = Math.HoldCamera(rest, eye, { x = 6, y = 2, z = 10 }, 0, cfg.HoldCamera)
		expect(dist(start.eye, eye) < 1e-6).toEqual(true)
		local later = Math.HoldCamera(rest, eye, { x = 6, y = 2, z = 10 }, 1, cfg.HoldCamera)
		expect(later.eye.z > 10).toEqual(true) -- beyond the subject, looking back toward the ship
		expect(later.focus.z < 10 and later.focus.z > rest.z).toEqual(true)
		local alone = Math.HoldCamera(rest, eye, nil, 1, cfg.HoldCamera)
		expect(near(alone.eye.x, eye.x + cfg.HoldCamera.Drift.x, 1e-6)).toEqual(true)
	end)
	it("eases to the player's view and back to nothing before the ease starts", function()
		expect(Math.SeatEase(0, cfg.HoldCamera.SeatFrom)).toEqual(0)
		expect(Math.SeatEase(cfg.HoldCamera.SeatFrom, cfg.HoldCamera.SeatFrom)).toEqual(0)
		expect(near(Math.SeatEase(1, cfg.HoldCamera.SeatFrom), 1, 1e-9)).toEqual(true)
		local a = { eye = { x = 0, y = 0, z = 0 }, focus = { x = 0, y = 0, z = -1 } }
		local b = { eye = { x = 10, y = 0, z = 0 }, focus = { x = 10, y = 0, z = -1 } }
		expect(near(Math.BlendPose(a, b, 0).eye.x, 0)).toEqual(true)
		expect(near(Math.BlendPose(a, b, 1).eye.x, 10)).toEqual(true)
		expect(near(Math.BlendPose(a, b, 0.5).eye.x, 5)).toEqual(true)
	end)
	it("throws clods on a plain parabola", function()
		local origin = { x = 0, y = 0, z = 0 }
		local velocity = { x = 4, y = 20, z = 0 }
		expect(dist(Math.Ballistic(origin, velocity, 0, 50), origin) < 1e-9).toEqual(true)
		local apex = Math.Ballistic(origin, velocity, 20 / 50, 50)
		expect(near(apex.y, 4, 1e-6)).toEqual(true)
		expect(near(apex.x, 1.6, 1e-6)).toEqual(true)
		expect(Math.Ballistic(origin, velocity, 1, 50).y < 0).toEqual(true)
	end)
	it("names the captions by shot and has text for each", function()
		expect(Math.StagedCaption("chase")).toEqual(1)
		expect(Math.StagedCaption("hold")).toEqual(2)
		expect(Math.StagedCaption("brush")).toEqual(nil)
		expect(Math.StagedCaption("skid")).toEqual(nil)
		for _, key in pairs(cfg.Captions) do
			expect(#(Strings :: any)[key] > 0).toEqual(true)
		end
	end)
	it("takes its sound keys from data/Sounds", function()
		local Sounds = require(Shared.data.Sounds)
		for _, key in pairs({ cfg.Sounds.Sputter, cfg.Sounds.Brush, cfg.Impact.Sound }) do
			expect(type((Sounds :: any)[key])).toEqual("string")
		end
	end)
	it("keeps the twin thrusters and the data-built ship pieces in step with the cinematic", function()
		local Ship = require(Shared.data.WreckShip)
		local found: { [string]: boolean } = {}
		for _, piece in ipairs(Ship.Pieces) do
			found[piece.name] = true
		end
		expect(#cfg.Tails).toEqual(2)
		expect(found.ThrusterShellP and found.ThrusterShellN).toEqual(true)
		expect(found.ThrusterCoreP and found.ThrusterCoreN).toEqual(true)
		expect(cfg.FailingTail >= 1 and cfg.FailingTail <= #cfg.Tails).toEqual(true)
	end)
end)
return true
