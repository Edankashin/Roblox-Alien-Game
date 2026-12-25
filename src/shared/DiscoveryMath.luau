--!strict
-- Shared.DiscoveryMath: the pure half of the discovery card (client/UI/DiscoveryCard): the input guard, the stamp's size on a tight
-- screen, the sweep curve and the scan ring's segment positions. tests/DiscoveryMath.spec.luau runs it headless.

local DiscoveryMath = {}

-- Whether a press `elapsed` seconds after the card opened may dismiss it (a key held from the catch must not).
function DiscoveryMath.InputOpen(elapsed: number, guardSeconds: number): boolean
	return elapsed >= guardSeconds
end

-- The stamp's scale: 1, or `tightScale` on a screen shorter than `tightHeightPx`.
function DiscoveryMath.StampScale(heightPx: number, tightHeightPx: number, tightScale: number): number
	if heightPx < tightHeightPx then
		return tightScale
	end
	return 1
end

-- The sweep's angle (degrees) at time `t` of `total`: from `from` to `to`, eased in and out.
function DiscoveryMath.Sweep(t: number, total: number, from: number, to: number): number
	local u = math.clamp(t / math.max(total, 1e-6), 0, 1)
	local eased = u * u * (3 - 2 * u)
	return from + (to - from) * eased
end

-- Centre (0..1 of the ring's box) and rotation (degrees) of segment `i` of `count` on a ring.
function DiscoveryMath.RingSegment(i: number, count: number): (number, number, number)
	local angle = (i - 1) / count * math.pi * 2
	return 0.5 + math.cos(angle) * 0.5, 0.5 + math.sin(angle) * 0.5, math.deg(angle) + 90
end

return DiscoveryMath
