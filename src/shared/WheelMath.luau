--!strict
-- Shared.WheelMath: the arithmetic of the Round 19C circular spin wheel (UI/GiftsScreen with the Builder.wheel* pieces).
-- Pure numbers, so tests/WheelMath.spec.luau runs it headless. The server decides which segment wins (Spin remote); nothing here
-- chooses an outcome, it only places pieces and works out where the disc must stop for a segment the server named.
local WheelMath = {}

export type Point = { x: number, y: number }
export type Spoke = { x: number, y: number, length: number, rotation: number }

-- The angle step between two neighbouring segments, in degrees.
function WheelMath.Step(count: number): number
	return 360 / math.max(1, count)
end

-- Segment `index` (1-based) sits this many degrees clockwise from the pointer at the top, in the wheel's own frame.
function WheelMath.SegmentAngle(index: number, count: number): number
	return (index - 1) * WheelMath.Step(count)
end

-- A point on the wheel square (0..1 each way) at `radius` (share of the square's width) along `angle` clockwise from the top.
function WheelMath.RingPoint(angle: number, radius: number): Point
	local rad = math.rad(angle)
	return { x = 0.5 + radius * math.sin(rad), y = 0.5 - radius * math.cos(rad) }
end

-- The boundary between segment `index - 1` and `index`, as a thin vertical bar from `inner` to `outer` (shares of the width),
-- placed by its centre and turned by the boundary angle.
function WheelMath.Spoke(index: number, count: number, inner: number, outer: number): Spoke
	local boundary = WheelMath.SegmentAngle(index, count) - WheelMath.Step(count) / 2
	local mid = WheelMath.RingPoint(boundary, (inner + outer) / 2)
	return { x = mid.x, y = mid.y, length = outer - inner, rotation = boundary }
end

-- Which of `tints` plaque tints segment `index` wears: they cycle, and with an odd count the last segment takes a third tint so it
-- never matches its neighbour across the seam. Always in 1..tints; with fewer than 3 tints it simply alternates.
function WheelMath.TintIndex(index: number, count: number, tints: number): number
	local t = math.max(1, tints)
	if t < 3 then
		return (index - 1) % t + 1
	end
	if count % 2 == 1 and index == count and count > 1 then
		return 3
	end
	return (index - 1) % 2 + 1
end

-- The disc rotation (degrees, always at or above `start`) that stops with segment `index` under the pointer after `turns` full
-- turns: rotating the disc by -angle puts that segment at the top.
function WheelMath.FinalRotation(start: number, index: number, count: number, turns: number): number
	local from = start % 360
	local target = -WheelMath.SegmentAngle(index, count)
	local delta = (target - from) % 360
	return from + delta + math.max(0, turns) * 360
end

-- The segment (1-based) under the pointer when the disc stands at `rotation` degrees.
function WheelMath.SegmentAt(rotation: number, count: number): number
	local step = WheelMath.Step(count)
	local slot = math.floor(((-rotation) % 360 + step / 2) / step) % math.max(1, count)
	return slot + 1
end

-- The odds as shown on the wheel, as whole percents; true when they add to 100 (the paid-random-items promise).
function WheelMath.OddsTotal(odds: { number }): number
	local total = 0
	for _, value in ipairs(odds) do
		total += value
	end
	return total
end

return WheelMath
