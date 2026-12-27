--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.CinematicMath)
local Data = require(Shared.data.CrashArrival)
local Strings = require(Shared.strings.en)

local cfg = Data.Round19B
local tl = cfg.Timeline
local path: Math.StagedPath = {
	CruiseStart = cfg.Path.CruiseStart,
	CruiseEnd = cfg.Path.CruiseEnd,
	FailureControl = cfg.Path.FailureControl,
	FlightStart = cfg.Path.FlightStart,
	FlightControl = cfg.Path.FlightControl,
	Rest = cfg.Path.Rest,
	FailPower = cfg.FailPower,
	FlightPower = cfg.FlightPower,
}
local total = Math.StagedTotal(tl)

local function near(a: number, b: number, eps: number?): boolean
	return math.abs(a - b) <= (eps or 1e-6)
end

local function dist(a: Math.Vec, b: Math.Vec): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2)
end

describe("CinematicMath staged crash (Round 19B)", function()
	it("runs nine to eleven seconds", function()
		expect(total >= 9).toEqual(true)
		expect(total <= 11).toEqual(true)
	end)
	it("walks cruise, failure, flight, impact, dip, done", function()
		local names = { "cruise", "failure", "flight", "impact", "dip" }
		local at = 0
		for _, name in ipairs(names) do
			local phase, progress = Math.StagedPhase(at + 1e-6, tl)
			expect(phase).toEqual(name)
			expect(progress < 0.01).toEqual(true)
			at += (tl :: any)[name]
		end
		local phase, progress = Math.StagedPhase(total, tl)
		expect(phase).toEqual("done")
		expect(progress).toEqual(1)
		expect((Math.StagedPhase(-5, tl))).toEqual("cruise")
		local _, mid = Math.StagedPhase(tl.cruise / 2, tl)
		expect(near(mid, 0.5)).toEqual(true)
	end)
	it("keeps the ship path continuous across the joins", function()
		local before = Math.StagedShipPosition(tl.cruise - 1e-6, tl, path)
		local after = Math.StagedShipPosition(tl.cruise + 1e-6, tl, path)
		expect(dist(before, after) < 0.01).toEqual(true)
		local t2 = tl.cruise + tl.failure
		expect(dist(Math.StagedShipPosition(t2 - 1e-6, tl, path), Math.StagedShipPosition(t2 + 1e-6, tl, path)) < 0.01).toEqual(true)
		local t3 = t2 + tl.flight
		expect(dist(Math.StagedShipPosition(t3 - 1e-6, tl, path), path.Rest) < 0.01).toEqual(true)
		expect(dist(Math.StagedShipPosition(t3 + 1, tl, path), path.Rest) < 1e-9).toEqual(true)
	end)
	it("cruises level high above the rest point and then descends", function()
		local start = Math.StagedShipPosition(0, tl, path)
		local cruiseEnd = Math.StagedShipPosition(tl.cruise - 1e-6, tl, path)
		expect(near(start.y, cruiseEnd.y)).toEqual(true)
		expect(start.y - path.Rest.y >= 150).toEqual(true)
		local last = cruiseEnd.y
		for i = 1, 20 do
			local p = Math.StagedShipPosition(tl.cruise + tl.failure * i / 20, tl, path)
			expect(p.y <= last + 1e-9).toEqual(true)
			last = p.y
		end
	end)
	it("heading is a unit vector, level in the cruise and nose down in the fall", function()
		local h0 = Math.StagedShipHeading(0, tl, path)
		expect(near(h0.x * h0.x + h0.y * h0.y + h0.z * h0.z, 1, 1e-6)).toEqual(true)
		expect(near(h0.y, 0, 1e-6)).toEqual(true)
		local late = Math.StagedShipHeading(tl.cruise + tl.failure - 0.1, tl, path)
		expect(late.y < -0.3).toEqual(true)
		local resting = Math.StagedShipHeading(total, tl, path)
		expect(near(resting.x * resting.x + resting.y * resting.y + resting.z * resting.z, 1, 1e-6)).toEqual(true)
		expect(resting.x < -0.8).toEqual(true) -- it lands along the wreck's own long axis, nose toward -X
	end)
	it("rolls from none to the failure roll and settles", function()
		expect(Math.StagedShipRoll(0, tl, cfg.FailRollDegrees, cfg.RollDegrees)).toEqual(0)
		expect(near(Math.StagedShipRoll(tl.cruise + tl.failure, tl, cfg.FailRollDegrees, cfg.RollDegrees), cfg.FailRollDegrees, 1e-6)).toEqual(true)
		expect(near(Math.StagedShipRoll(total, tl, cfg.FailRollDegrees, cfg.RollDegrees), cfg.RollDegrees)).toEqual(true)
	end)
	it("puts the cruise camera beside and above the ship and the failure camera behind it", function()
		local ship = { x = 0, y = 200, z = 0 }
		local heading = { x = 0, y = 0, z = -1 }
		local cruise = Math.CruiseCamera(ship, heading, 0, cfg.CruiseCamera)
		expect(cruise.eye.y > ship.y).toEqual(true)
		expect(near(math.abs(cruise.eye.x), cfg.CruiseCamera.Side, 1e-6)).toEqual(true)
		expect(cruise.eye.z < ship.z).toEqual(true) -- slightly ahead
		expect(cruise.focus.y < ship.y).toEqual(true)
		local drifted = Math.CruiseCamera(ship, heading, 1, cfg.CruiseCamera)
		expect(math.abs(drifted.eye.x) > math.abs(cruise.eye.x)).toEqual(true)
		local site = { x = 0, y = 0, z = -300 }
		local fail = Math.FailureCamera(ship, heading, site, 0, cfg.FailureCamera)
		expect(fail.eye.z > ship.z).toEqual(true) -- behind
		expect(fail.eye.y > ship.y).toEqual(true)
		expect(fail.focus.z < ship.z).toEqual(true) -- looking on toward the site
		local closer = Math.FailureCamera(ship, heading, site, 1, cfg.FailureCamera)
		expect(closer.eye.z < fail.eye.z).toEqual(true)
	end)
	it("names the captions by shot and pulses the warning inside its bounds", function()
		expect(Math.StagedCaption("cruise")).toEqual(1)
		expect(Math.StagedCaption("failure")).toEqual(2)
		expect(Math.StagedCaption("flight")).toEqual(3)
		expect(Math.StagedCaption("impact")).toEqual(nil)
		for i = 0, 40 do
			local a = Math.WarningTransparency(i * 0.05, cfg.Warning.Hz, cfg.Warning.Low, cfg.Warning.High)
			expect(a >= cfg.Warning.Low - 1e-9 and a <= cfg.Warning.High + 1e-9).toEqual(true)
		end
		for _, key in pairs(cfg.Captions) do
			expect(#(Strings :: any)[key] > 0).toEqual(true)
		end
	end)
	it("takes its sound keys from data/Sounds", function()
		local Sounds = require(Shared.data.Sounds)
		for _, key in pairs(cfg.Sounds) do
			expect(type((Sounds :: any)[key])).toEqual("string")
		end
	end)
end)
return true
