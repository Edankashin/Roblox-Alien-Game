--!strict
-- ReplicatedStorage.Shared.HoverTrainMath: where the hover train is. A pure function of the ring (data/WorldGen<id> Ring), the numbers in
-- data/HoverTrain and the time since the server published its start (Services/HoverTrain), so the server and every client agree with no
-- per-frame message. The train loops forever: dwell at stop 1, drive to stop 2, dwell, ... drive from the last stop round to stop 1.
-- Distances are studs along the closed track from its first corner; stops are sorted by their distance, not by listed order.
-- No Instances and no Vector3, so the headless specs run it.

local HoverTrainMath = {}

export type Stop = { id: string, x: number, z: number }
export type Route = {
	points: { number }, -- corners, flat x, z, first = last
	segStart: { number }, -- arc distance at each corner (n + 1 entries, the last = length)
	length: number,
	speed: number,
	dwell: number,
	blend: number,
	stopIds: { string },
	stopDistance: { number }, -- ascending
	period: number, -- seconds for one whole lap with every dwell
	dwellStart: { number }, -- seconds into the lap at which each stop's dwell begins
	moveStart: { number }, -- seconds into the lap at which the drive away from each stop begins
}

export type State = {
	distance: number, -- the train's middle, 0 <= distance < length
	travelled: number, -- unwrapped: only ever grows within a lap
	stopIndex: number?, -- the stop it is dwelling at, nil while driving
	stopId: string?,
	secondsLeft: number, -- of the dwell, or until it reaches the next stop while driving
	nextIndex: number, -- the stop it is at or heading for
}

local function segmentCount(points: { number }): number
	return #points // 2 - 1
end

-- Nearest point of the polyline to (x, z): its arc distance along the track.
local function project(route: Route, x: number, z: number): number
	local best, bestAt = math.huge, 0
	local pts = route.points
	for i = 1, segmentCount(pts) do
		local ax, az, bx, bz = pts[2 * i - 1], pts[2 * i], pts[2 * i + 1], pts[2 * i + 2]
		local dx, dz = bx - ax, bz - az
		local len2 = dx * dx + dz * dz
		local t = if len2 > 0 then math.clamp(((x - ax) * dx + (z - az) * dz) / len2, 0, 1) else 0
		local px, pz = ax + dx * t, az + dz * t
		local d = (x - px) ^ 2 + (z - pz) ^ 2
		if d < best then
			best = d
			bestAt = route.segStart[i] + t * math.sqrt(len2)
		end
	end
	return bestAt
end

function HoverTrainMath.Build(points: { number }, stops: { Stop }, speed: number, dwell: number, blend: number): Route
	local segStart = { 0 }
	for i = 1, segmentCount(points) do
		local dx, dz = points[2 * i + 1] - points[2 * i - 1], points[2 * i + 2] - points[2 * i]
		segStart[i + 1] = segStart[i] + math.sqrt(dx * dx + dz * dz)
	end
	local route: Route = {
		points = points,
		segStart = segStart,
		length = segStart[#segStart],
		speed = speed,
		dwell = dwell,
		blend = blend,
		stopIds = {},
		stopDistance = {},
		period = 0,
		dwellStart = {},
		moveStart = {},
	}
	local order: { { id: string, at: number } } = {}
	for _, stop in ipairs(stops) do
		table.insert(order, { id = stop.id, at = project(route, stop.x, stop.z) })
	end
	table.sort(order, function(a, b)
		return a.at < b.at
	end)
	local clock = 0
	for i, entry in ipairs(order) do
		route.stopIds[i] = entry.id
		route.stopDistance[i] = entry.at
		route.dwellStart[i] = clock
		clock += dwell
		route.moveStart[i] = clock
		local nextAt = if i < #order then order[i + 1].at else order[1].at + route.length
		clock += (nextAt - entry.at) / speed
	end
	route.period = clock
	return route
end

-- Where the train is `seconds` after the published start (any number: the lap repeats).
function HoverTrainMath.At(route: Route, seconds: number): State
	local lap = math.floor(seconds / route.period)
	local u = seconds - lap * route.period
	local n = #route.stopDistance
	for i = n, 1, -1 do
		if u >= route.dwellStart[i] then
			local at = route.stopDistance[i]
			local nextAt = if i < n then route.stopDistance[i + 1] else route.stopDistance[1] + route.length
			local nextIndex = if i < n then i + 1 else 1
			if u < route.moveStart[i] then
				return {
					distance = at % route.length,
					travelled = lap * route.length + at,
					stopIndex = i,
					stopId = route.stopIds[i],
					secondsLeft = route.moveStart[i] - u,
					nextIndex = i,
				}
			end
			local driven = (u - route.moveStart[i]) * route.speed
			local travelled = at + math.min(driven, nextAt - at)
			return {
				distance = travelled % route.length,
				travelled = lap * route.length + travelled,
				stopIndex = nil,
				stopId = nil,
				secondsLeft = math.max(0, (nextAt - at - driven) / route.speed),
				nextIndex = nextIndex,
			}
		end
	end
	return { distance = 0, travelled = 0, stopIndex = nil, stopId = nil, secondsLeft = 0, nextIndex = 1 }
end

-- The pose at an arc distance (wrapped): flat x, z and the unit heading (dx, dz). The position follows the track exactly; the heading
-- turns smoothly over route.blend studs either side of a corner so a car (and a rider on it) is not snapped round.
function HoverTrainMath.Pose(route: Route, distance: number): (number, number, number, number)
	local d = distance % route.length
	local pts, starts = route.points, route.segStart
	local count = segmentCount(pts)
	local index = count
	for i = 1, count do
		if d < starts[i + 1] then
			index = i
			break
		end
	end
	local function direction(i: number): (number, number)
		local j = ((i - 1) % count) + 1
		local dx, dz = pts[2 * j + 1] - pts[2 * j - 1], pts[2 * j + 2] - pts[2 * j]
		local len = math.sqrt(dx * dx + dz * dz)
		return dx / len, dz / len
	end
	local ax, az = pts[2 * index - 1], pts[2 * index]
	local ux, uz = direction(index)
	local along = d - starts[index]
	local x, z = ax + ux * along, az + uz * along
	local hx, hz = ux, uz
	local blend = route.blend
	if blend > 0 then
		local segLen = starts[index + 1] - starts[index]
		if along > segLen - blend then -- approaching the next corner: turn toward the next segment
			local nx, nz = direction(index + 1)
			local t = (along - (segLen - blend)) / (2 * blend) -- 0 to 0.5 before the corner
			hx, hz = ux + (nx - ux) * t, uz + (nz - uz) * t
		elseif along < blend then -- just past a corner: finish turning from the previous segment
			local px, pz = direction(index - 1)
			local t = 0.5 + along / (2 * blend) -- 0.5 to 1 after the corner
			hx, hz = px + (ux - px) * t, pz + (uz - pz) * t
		end
		local len = math.sqrt(hx * hx + hz * hz)
		hx, hz = hx / len, hz / len
	end
	return x, z, hx, hz
end

return HoverTrainMath
