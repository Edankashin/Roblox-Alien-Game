--!strict
-- Shared/HoverTrainMath on World 3's real ring and data/HoverTrain: the loop wraps, the train dwells at each stop for DwellSeconds, only
-- ever moves forward, and stays on the track.
local Shared = game:GetService("ReplicatedStorage").Shared
local HoverTrainMath = require(Shared.HoverTrainMath)
local HoverTrain = require(Shared.data.HoverTrain)
local WorldGen3 = require(Shared.data.WorldGen3)

local ring = assert(WorldGen3.Ring, "world 3 has no ring")
local route = HoverTrainMath.Build(ring.Points, ring.Stops, HoverTrain.SpeedStudsPerSecond, HoverTrain.DwellSeconds, HoverTrain.CornerBlendStuds)

describe("HoverTrainMath.Build", function()
	it("measures the closed ring and finds the four stops in order along it", function()
		expect(route.length).toEqual(660)
		expect(#route.stopDistance).toEqual(4)
		for i = 2, 4 do
			expect(route.stopDistance[i] > route.stopDistance[i - 1]).toEqual(true)
		end
		expect(route.period).toEqual(660 / HoverTrain.SpeedStudsPerSecond + 4 * HoverTrain.DwellSeconds)
	end)
end)

describe("HoverTrainMath.At", function()
	it("repeats every period", function()
		for _, seconds in ipairs({ 0, 3.5, 17, 41.25, 60 }) do
			local a = HoverTrainMath.At(route, seconds)
			local b = HoverTrainMath.At(route, seconds + 3 * route.period)
			expect(math.abs(a.distance - b.distance) < 1e-6).toEqual(true)
			expect(a.stopIndex).toEqual(b.stopIndex)
		end
	end)
	it("dwells at each stop for the dwell time and stands still there", function()
		for i = 1, #route.stopDistance do
			local first = HoverTrainMath.At(route, route.dwellStart[i] + 0.01)
			local last = HoverTrainMath.At(route, route.moveStart[i] - 0.01)
			expect(first.stopIndex).toEqual(i)
			expect(last.stopIndex).toEqual(i)
			expect(math.abs(first.distance - route.stopDistance[i]) < 1e-6).toEqual(true)
			expect(math.abs(last.distance - route.stopDistance[i]) < 1e-6).toEqual(true)
			expect(math.abs(last.secondsLeft - 0.01) < 1e-6).toEqual(true)
			expect(HoverTrainMath.At(route, route.moveStart[i] + 0.5).stopIndex == nil).toEqual(true)
		end
		expect(route.moveStart[1] - route.dwellStart[1]).toEqual(HoverTrain.DwellSeconds)
	end)
	it("only ever moves forward, and no faster than the cruising speed", function()
		local previous = HoverTrainMath.At(route, 0).travelled
		local step = 0.25
		for k = 1, math.floor(2.5 * route.period / step) do
			local now = HoverTrainMath.At(route, k * step).travelled
			expect(now >= previous).toEqual(true)
			expect(now - previous <= HoverTrain.SpeedStudsPerSecond * step + 1e-6).toEqual(true)
			previous = now
		end
		expect(math.abs(previous - 2.5 * route.length) < route.length).toEqual(true)
	end)
	it("goes round the whole loop once per lap and wraps the distance", function()
		local atLapEnd = HoverTrainMath.At(route, route.period - 0.001)
		local atLapStart = HoverTrainMath.At(route, route.period + 0.001)
		expect(atLapStart.stopIndex).toEqual(1)
		expect(math.abs(atLapEnd.travelled + 0.001 * 0 - (route.stopDistance[1] + route.length)) < 0.1).toEqual(true)
		for k = 0, 400 do
			local d = HoverTrainMath.At(route, k * 0.7).distance
			expect(d >= 0 and d < route.length).toEqual(true)
		end
	end)
end)

describe("HoverTrainMath.Pose", function()
	it("stays on the track and turns smoothly", function()
		local half = 90
		for k = 0, 660, 3 do
			local x, z, hx, hz = HoverTrainMath.Pose(route, k)
			expect(math.abs(hx * hx + hz * hz - 1) < 1e-6).toEqual(true)
			local onEdge = math.abs(x - 90) < 1e-6 or math.abs(x + 80) < 1e-6 or math.abs(z - 80) < 1e-6 or math.abs(z + 80) < 1e-6
			expect(onEdge and x <= half and x >= -80 and z <= 80 and z >= -80).toEqual(true)
		end
		local _, _, h1x, h1z = HoverTrainMath.Pose(route, 169)
		local _, _, h2x, h2z = HoverTrainMath.Pose(route, 171)
		expect(math.abs(h1x - h2x) + math.abs(h1z - h2z) < 0.5).toEqual(true)
	end)
	it("starts at the first corner heading along the first side", function()
		local x, z, hx, hz = HoverTrainMath.Pose(route, 20)
		expect(math.abs(x - -60) < 1e-6 and math.abs(z + 80) < 1e-6).toEqual(true)
		expect(hx > 0.99 and math.abs(hz) < 0.01).toEqual(true)
	end)
end)

return {}
