--!strict
-- Round 19C: the hull plate's throw is exactly on its pickup (CinematicMath.PlateAt, PlateTumble, PlateBounce).
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.CinematicMath)
local Data = require(Shared.data.CrashArrival)

local pc = Data.Round19C.Plate
local origin: Math.Vec = { x = 40, y = 9, z = 12 }
local target: Math.Vec = { x = -32, y = 0.12, z = -23 }

describe("hull plate throw", function()
	it("starts at the bay, ends exactly on the pickup and never overshoots it", function()
		local first = Math.PlateAt(origin, target, pc.Seconds, pc.Gravity, 0)
		expect(math.abs(first.x - origin.x) < 1e-9 and math.abs(first.y - origin.y) < 1e-9 and math.abs(first.z - origin.z) < 1e-9).toEqual(true)
		for _, t in ipairs({ pc.Seconds - 1e-6, pc.Seconds, pc.Seconds + 3 }) do
			local p = Math.PlateAt(origin, target, pc.Seconds, pc.Gravity, t)
			expect(math.abs(p.x - target.x) < 1e-3 and math.abs(p.y - target.y) < 1e-3 and math.abs(p.z - target.z) < 1e-3).toEqual(true)
		end
		for step = 0, 30 do
			local p = Math.PlateAt(origin, target, pc.Seconds, pc.Gravity, pc.Seconds * step / 30)
			expect(p.x >= target.x - 1e-6 and p.x <= origin.x + 1e-6).toEqual(true)
		end
	end)
	it("tumbles to exactly flat and hops to exactly still", function()
		expect(Math.PlateTumble(pc.Seconds, pc.Seconds, 2)).toEqual(0)
		expect(Math.PlateTumble(0, pc.Seconds, 2) > 4 * math.pi - 1e-9).toEqual(true)
		expect(Math.PlateBounce(pc.Bounce.Seconds, pc.Bounce.Seconds, pc.Bounce.Height)).toEqual(0)
		expect(Math.PlateBounce(-1, pc.Bounce.Seconds, pc.Bounce.Height)).toEqual(0)
		for step = 1, 20 do
			expect(Math.PlateBounce(pc.Bounce.Seconds * step / 21, pc.Bounce.Seconds, pc.Bounce.Height) >= 0).toEqual(true)
		end
	end)
end)
describe("hull plate in the wide shot", function()
	local cfg = Data.Round19B
	local rest: Math.Vec = { x = 0, y = 4, z = -20 } -- the wreck pivot (nominal pad)
	local pad: Math.StagedPath = {
		Start = { x = rest.x + cfg.Path.Start.x, y = rest.y + cfg.Path.Start.y, z = rest.z + cfg.Path.Start.z },
		ChaseEnd = { x = rest.x + cfg.Path.ChaseEnd.x, y = rest.y + cfg.Path.ChaseEnd.y, z = rest.z + cfg.Path.ChaseEnd.z },
		BrushEnd = { x = rest.x + cfg.Path.BrushEnd.x, y = rest.y + cfg.Path.BrushEnd.y, z = rest.z + cfg.Path.BrushEnd.z },
		Rest = rest,
		FinalHeading = cfg.Path.FinalHeading,
	}
	local plate: Math.Vec = Data.Round19C.Encounter.Nominal.plate
	local pickup: Math.Vec = { x = plate.x, y = plate.y + pc.Rest, z = plate.z }
	local tl = cfg.Timeline
	local detach = tl.chase + tl.brush + tl.skid * pc.DetachAt
	it("lands within half a stud of the pickup at (22, -8)", function()
		expect(plate.x).toEqual(22)
		expect(plate.z).toEqual(-8)
		local ship = Math.StagedShipPosition(detach, tl, pad)
		local end_ = Math.PlateAt({ x = ship.x, y = ship.y, z = ship.z + 4 }, pickup, pc.Seconds, pc.Gravity, pc.Seconds)
		expect(math.abs(end_.x - plate.x) <= 0.5 and math.abs(end_.z - plate.z) <= 0.5).toEqual(true)
	end)
	it("stays inside the wide shot's frame for at least 80% of the throw", function()
		local inside, samples = 0, 40
		local ship0 = Math.StagedShipPosition(detach, tl, pad)
		local origin: Math.Vec = { x = ship0.x, y = ship0.y, z = ship0.z + 4 }
		for step = 0, samples do
			local t = pc.Seconds * step / samples
			local when = math.min(detach + t, Math.StagedRestTime(tl))
			local ship = Math.StagedShipPosition(when, tl, pad)
			local _, progress = Math.StagedPhase(when, tl)
			local pose = Math.WideCamera(ship, rest, progress, cfg.WideCamera)
			local p = Math.PlateAt(origin, pickup, pc.Seconds, pc.Gravity, t)
			local u, v = Math.Project(p, pose.eye, pose.focus, cfg.WideCamera.Fov, 16 / 9)
			if u ~= nil and v ~= nil and u > 0 and u < 1 and v > 0 and v < 1 then
				inside += 1
			end
		end
		expect(inside / (samples + 1) >= 0.8).toEqual(true)
	end)
	it("shows the pickup on the right of the wreck in the hand-over frame", function()
		local enc = Data.Round19C.Encounter
		for _, screen in ipairs(enc.Screens) do
			local _, pose = Math.EncounterSolve(enc.Nominal, enc, screen.aspect)
			local boxes = Math.EncounterBoxes(enc.Nominal, pose, enc, screen.aspect)
			local plateBox, wreck = boxes.plate :: Math.Box, boxes.wreck :: Math.Box
			expect((plateBox.u0 + plateBox.u1) / 2 > (wreck.u0 + wreck.u1) / 2).toEqual(true)
		end
	end)
end)
return true
