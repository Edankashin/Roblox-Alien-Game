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

-- Round 19A: a worker's Scrap a minute, the way the server's income tick pays it for one alien: Config.BaseScrapPerSecond x its work
-- speed x (1 + the camp's passive bonus), times 60. Presentation only (it omits a boost the client cannot see, so it is the base rate).
function DiscoveryMath.PerMinute(baseScrapPerSecond: number, workSpeed: number, campPassive: number): number
	return math.max(0, baseScrapPerSecond * workSpeed * (1 + campPassive) * 60)
end

-- The rate as text: one decimal under `wholeFrom`, a whole number from it ("2.4", "12").
function DiscoveryMath.FormatRate(perMinute: number, wholeFrom: number): string
	if perMinute >= wholeFrom then
		return tostring(math.floor(perMinute + 0.5))
	end
	local tenths = math.floor(perMinute * 10 + 0.5) / 10
	if tenths == math.floor(tenths) then
		return tostring(math.floor(tenths))
	end
	return string.format("%.1f", tenths)
end

-- The newest record of `species` among `records` (by caughtAt), and whether it holds a seat (a station): { uid, station } or nil.
function DiscoveryMath.NewestOf(records: { [string]: any }, species: string): (string?, string?)
	local bestUid: string? = nil
	local bestAt = -math.huge
	local bestStation: string? = nil
	for uid, record in pairs(records) do
		local caughtAt = record.caughtAt :: number
		if record.species == species and caughtAt >= bestAt then
			bestUid, bestAt, bestStation = uid, caughtAt, record.station :: string?
		end
	end
	return bestUid, bestStation
end

-- Round 19A: the lit base under the alien as a round pedestal. `viewW` and `viewH` are the screen in px; `centreX`, `footY` and `width` are
-- fractions of the screen (the alien's centre, where its feet are, and the base's width: about 1.1 x the alien's on-screen width);
-- `heightOfWidth` is the ellipse's height over its width (about 0.22); `sideDrop` the darker side band's height over the ellipse's; `maxBottom`
-- the lowest screen fraction the side's bottom may reach (the line of text under it). Returns the top face's centre and size (screen fractions)
-- and the side band's bottom: the ellipse is as wide and as tall as asked and is moved up, never squashed, to clear `maxBottom`.
function DiscoveryMath.BaseRect(viewW: number, viewH: number, centreX: number, footY: number, width: number, heightOfWidth: number, sideDrop: number, maxBottom: number): (number, number, number, number, number)
	local height = width * viewW * heightOfWidth / math.max(viewH, 1)
	local bottom = footY + height / 2 + height * sideDrop
	if bottom > maxBottom then
		footY -= bottom - maxBottom
		bottom = maxBottom
	end
	return centreX, footY, width, height, bottom
end

return DiscoveryMath
