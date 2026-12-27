--!strict
-- ReplicatedStorage.Shared.CinematicMath: the pure half of the cinematic camera (data/Cinematics), shared so the client's
-- CameraDirector, the server's Seen service and the headless tests agree. Nothing here touches the camera, a Part or a
-- clock. Vectors are plain { x, y, z } tables so the maths runs outside Roblox. What it answers:
--   * Fallback: where a shot's camera stands (eye) and what it looks at (focus) when the shot has no anchor Part in the
--     place's camera rig, from the world's layout (the camp and the biome centres), the character and the moment's
--     target. nil when the rule lacks a field or an input it needs (an unknown biome, no character yet).
--   * Easing: the Quad or Sine curve and its direction named by a shot's easing string.
--   * BlurIntensities: the depth-of-field near and far intensities a shot's blur stands for.
--   * Moment lookups and the seen-key allow-list the MarkSeen remote checks.

local Cinematics = require(script.Parent.data.Cinematics)

local CinematicMath = {}

export type Vec = { x: number, y: number, z: number }
export type Pose = { eye: Vec, focus: Vec }

-- What the rules read. `camp` is the ship (the camp's centre, on the ground) and `biomes` the layout's region centres at
-- ground height; the rest is whatever is known when a shot starts: the character's position and the flat unit
-- direction behind it, the camera's position and look direction, and the moment's target (the alien being caught).
export type Context = {
	camp: Vec,
	biomes: { [string]: Vec },
	character: Vec?,
	characterBack: Vec?,
	camera: Vec?,
	cameraLook: Vec?,
	target: Vec?,
}

local MIN_FLAT = 1e-3 -- a horizontal distance shorter than this has no usable direction
local FALLBACK_BACK = { x = 0, y = 0, z = 1 } -- the side to stand on when nothing says which

local STYLES: { [string]: boolean } = { Quad = true, Sine = true }
local DIRECTIONS: { [string]: boolean } = { InOut = true, In = true, Out = true }

-- Moment lookups ------------------------------------------------------------

-- The moment (and seen key) for a world's first arrival: data/Cinematics.ArrivalPrefix then the world id.
function CinematicMath.ArrivalMoment(worldId: number): string
	return ("%s%d"):format(Cinematics.ArrivalPrefix, worldId)
end

function CinematicMath.HasMoment(momentId: any): boolean
	return type(momentId) == "string" and Cinematics.Moments[momentId] ~= nil
end

-- Whether `key` is one of the keys profile.seen may hold: the only ones the MarkSeen remote accepts, whatever the client sends.
function CinematicMath.IsSeenKey(key: any): boolean
	return type(key) == "string" and (Cinematics.SeenKeys[key] == true or (Cinematics :: any).ExtraSeenKeys[key] == true)
end

-- The seconds a moment's shots add up to (the first shot's rest included); 0 for an unknown moment.
function CinematicMath.TotalSeconds(momentId: string): number
	local moment = Cinematics.Moments[momentId]
	if not moment then
		return 0
	end
	local total = 0
	for _, shot in ipairs(moment.shots) do
		total += shot.seconds
	end
	return total
end

-- Easing and blur -------------------------------------------------------------

-- The easing style ("Quad" or "Sine") and direction ("In", "Out" or "InOut") a shot's easing string names; nil when it names neither.
function CinematicMath.Easing(easing: string): (string?, string?)
	for style in pairs(STYLES) do
		local direction = string.match(easing, "^" .. style .. "(%a+)$")
		if direction ~= nil and DIRECTIONS[direction] then
			return style, direction
		end
	end
	return nil, nil
end

-- The depth-of-field (near, far) intensities for a shot's blur (0 none .. 1 full), each clamped to 0..1.
function CinematicMath.BlurIntensities(blur: number): (number, number)
	local level = math.clamp(blur, 0, 1)
	local effect = Cinematics.DepthOfField
	return math.clamp(level * effect.NearFactor, 0, 1), math.clamp(level * effect.FarFactor, 0, 1)
end

-- Vector helpers --------------------------------------------------------------

local function add(a: Vec, b: Vec): Vec
	return { x = a.x + b.x, y = a.y + b.y, z = a.z + b.z }
end

local function scale(a: Vec, factor: number): Vec
	return { x = a.x * factor, y = a.y * factor, z = a.z * factor }
end

local function lifted(a: Vec, height: number): Vec
	return { x = a.x, y = a.y + height, z = a.z }
end

-- The unit direction in the ground plane from `from` to `to`; nil when they stand on one vertical line.
function CinematicMath.FlatDirection(from: Vec, to: Vec): Vec?
	local dx, dz = to.x - from.x, to.z - from.z
	local length = math.sqrt(dx * dx + dz * dz)
	if length < MIN_FLAT then
		return nil
	end
	return { x = dx / length, y = 0, z = dz / length }
end

-- Fallback views ---------------------------------------------------------------

-- The view a rule stands for in `context`, or nil when a field or an input it needs is missing.
function CinematicMath.Fallback(rule: Cinematics.Rule, context: Context): Pose?
	local kind = rule.kind
	local camp = context.camp
	local lookHeight = rule.lookHeight or 0
	if kind == "orbitCamp" then
		local radius, height, angle = rule.radius, rule.height, rule.angle
		if radius == nil or height == nil or angle == nil then
			return nil
		end
		local turn = math.rad(angle)
		local eye = { x = camp.x + math.cos(turn) * radius, y = camp.y + height, z = camp.z + math.sin(turn) * radius }
		return { eye = eye, focus = lifted(camp, lookHeight) }
	elseif kind == "overBiome" then
		local name, height = rule.biome, rule.height
		if name == nil or height == nil then
			return nil
		end
		local centre = context.biomes[name]
		if not centre then
			return nil
		end
		return { eye = lifted(centre, height), focus = lifted(camp, lookHeight) }
	elseif kind == "behindCharacter" then
		local back, height = rule.back, rule.height
		local character = context.character
		if back == nil or height == nil or character == nil then
			return nil
		end
		local behind = context.characterBack or FALLBACK_BACK
		return { eye = lifted(add(character, scale(behind, back)), height), focus = character }
	elseif kind == "towardTarget" then
		local distance, height = rule.distance, rule.height
		local target = context.target
		if distance == nil or height == nil or target == nil then
			return nil
		end
		-- Stay on the side the camera already stands, so the push-in never swings through the alien.
		local side: Vec? = nil
		if context.camera then
			side = CinematicMath.FlatDirection(target, context.camera)
		end
		local direction = side or context.characterBack or FALLBACK_BACK
		return { eye = lifted(add(target, scale(direction, distance)), height), focus = lifted(target, lookHeight) }
	elseif kind == "current" then
		local camera, look = context.camera, context.cameraLook
		if camera == nil or look == nil then
			return nil
		end
		return { eye = camera, focus = add(camera, look) }
	end
	return nil
end

-- Round 18: the crash arrival's timeline (data/CrashArrival) ------------------

export type CrashTimeline = { flight: number, impact: number, dip: number }

-- The whole moment's length: the flight, the impact hold and the dip to white.
function CinematicMath.CrashTotal(timeline: CrashTimeline): number
	return timeline.flight + timeline.impact + timeline.dip
end

-- Which part of the moment `elapsed` seconds in is, and how far through that part (0 to 1): "flight", "impact", "dip", then
-- "done" (progress 1) at the moment's end and after. A negative elapsed is the start of the flight.
function CinematicMath.CrashPhase(elapsed: number, timeline: CrashTimeline): (string, number)
	local t = math.max(elapsed, 0)
	if t < timeline.flight then
		return "flight", t / timeline.flight
	end
	t -= timeline.flight
	if t < timeline.impact then
		return "impact", t / timeline.impact
	end
	t -= timeline.impact
	if t < timeline.dip then
		return "dip", t / timeline.dip
	end
	return "done", 1
end

-- How far along its path the falling shuttle is at flight progress `t` (0 to 1): t to a power, so it speeds up as it falls.
function CinematicMath.FallProgress(t: number, power: number): number
	local clamped = math.clamp(t, 0, 1)
	return clamped ^ power
end

-- A point on the quadratic Bezier p0 -> p1 -> p2 at `t` (clamped to 0..1).
function CinematicMath.Bezier(p0: Vec, p1: Vec, p2: Vec, t: number): Vec
	local u = math.clamp(t, 0, 1)
	local a = (1 - u) * (1 - u)
	local b = 2 * (1 - u) * u
	local c = u * u
	return {
		x = a * p0.x + b * p1.x + c * p2.x,
		y = a * p0.y + b * p1.y + c * p2.y,
		z = a * p0.z + b * p1.z + c * p2.z,
	}
end

-- Round 19B: the staged crash (data/CrashArrival.Round19B) ----------------------

export type StagedTimeline = { cruise: number, failure: number, flight: number, impact: number, dip: number }
export type StagedPath = { CruiseStart: Vec, CruiseEnd: Vec, FailureControl: Vec, FlightStart: Vec, FlightControl: Vec, Rest: Vec, FailPower: number, FlightPower: number }
export type CruiseCameraRule = { Ahead: number, Side: number, SideDrift: number, Up: number, LookBelow: number }
export type FailureCameraRule = { BehindStart: number, BehindEnd: number, Above: number, LookWreckBlend: number }

local STAGED_ORDER = { "cruise", "failure", "flight", "impact", "dip" }
local UP: Vec = { x = 0, y = 1, z = 0 }
local HEADING_STEP = 0.06 -- seconds: how far back the heading looks along the path

-- The whole staged moment's length.
function CinematicMath.StagedTotal(timeline: StagedTimeline): number
	return timeline.cruise + timeline.failure + timeline.flight + timeline.impact + timeline.dip
end

-- Which shot `elapsed` seconds in is ("cruise", "failure", "flight", "impact", "dip", then "done") and how far through it (0 to 1).
function CinematicMath.StagedPhase(elapsed: number, timeline: StagedTimeline): (string, number)
	local t = math.max(elapsed, 0)
	for _, name in ipairs(STAGED_ORDER) do
		local length = (timeline :: any)[name] :: number
		if t < length then
			return name, t / length
		end
		t -= length
	end
	return "done", 1
end

local function lerpVec(a: Vec, b: Vec, t: number): Vec
	return { x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t, z = a.z + (b.z - a.z) * t }
end

local function unit(a: Vec, fallback: Vec): Vec
	local length = math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
	if length < 1e-6 then
		return fallback
	end
	return { x = a.x / length, y = a.y / length, z = a.z / length }
end

local function cross(a: Vec, b: Vec): Vec
	return { x = a.y * b.z - a.z * b.y, y = a.z * b.x - a.x * b.z, z = a.x * b.y - a.y * b.x }
end

-- Where the ship is `elapsed` seconds in: level along the cruise line, a Bezier fall that speeds up out of it, the existing
-- ground-camera Bezier flight to Rest, then Rest. The three joins share a point, and the fall's ends share the cruise's and the
-- flight's headings when the path's control points lie on those headings (data/CrashArrival.Round19B.Path).
function CinematicMath.StagedShipPosition(elapsed: number, timeline: StagedTimeline, path: StagedPath): Vec
	local phase, progress = CinematicMath.StagedPhase(elapsed, timeline)
	if phase == "cruise" then
		return lerpVec(path.CruiseStart, path.CruiseEnd, progress)
	elseif phase == "failure" then
		return CinematicMath.Bezier(path.CruiseEnd, path.FailureControl, path.FlightStart, CinematicMath.FallProgress(progress, path.FailPower))
	elseif phase == "flight" then
		return CinematicMath.Bezier(path.FlightStart, path.FlightControl, path.Rest, CinematicMath.FallProgress(progress, path.FlightPower))
	end
	return path.Rest
end

-- The unit direction the ship is travelling (a short step back along the path; the very start looks forward).
function CinematicMath.StagedShipHeading(elapsed: number, timeline: StagedTimeline, path: StagedPath): Vec
	local fallback = unit({ x = path.CruiseEnd.x - path.CruiseStart.x, y = 0, z = path.CruiseEnd.z - path.CruiseStart.z }, { x = 0, y = 0, z = -1 })
	local now = CinematicMath.StagedShipPosition(elapsed, timeline, path)
	local before = math.max(elapsed - HEADING_STEP, 0)
	local from = CinematicMath.StagedShipPosition(before, timeline, path)
	local delta = { x = now.x - from.x, y = now.y - from.y, z = now.z - from.z }
	if before == elapsed or (delta.x * delta.x + delta.y * delta.y + delta.z * delta.z) < 1e-8 then
		local ahead = CinematicMath.StagedShipPosition(elapsed + HEADING_STEP, timeline, path)
		delta = { x = ahead.x - now.x, y = ahead.y - now.y, z = ahead.z - now.z }
	end
	-- Past the end of the flight the ship holds the heading it arrived with.
	if (delta.x * delta.x + delta.y * delta.y + delta.z * delta.z) < 1e-8 then
		local last = math.max(timeline.cruise + timeline.failure + timeline.flight - HEADING_STEP, 0)
		return CinematicMath.StagedShipHeading(last, timeline, path)
	end
	return unit(delta, fallback)
end

local function smooth(t: number): number
	local u = math.clamp(t, 0, 1)
	return u * u * (3 - 2 * u)
end

-- The ship's roll in degrees: none in the cruise, a smooth roll to `failRoll` through the fall, then easing down to `settle` in the flight.
function CinematicMath.StagedShipRoll(elapsed: number, timeline: StagedTimeline, failRoll: number, settle: number): number
	local phase, progress = CinematicMath.StagedPhase(elapsed, timeline)
	if phase == "cruise" then
		return 0
	elseif phase == "failure" then
		return failRoll * smooth(progress)
	elseif phase == "flight" then
		return failRoll + (settle - failRoll) * smooth(progress)
	end
	return settle
end

-- The cruise shot's view: beside and a little ahead of the ship, above it, drifting outward, looking at a point below the ship.
function CinematicMath.CruiseCamera(ship: Vec, heading: Vec, progress: number, rule: CruiseCameraRule): Pose
	local right = unit(cross(heading, UP), { x = 1, y = 0, z = 0 })
	local side = rule.Side + rule.SideDrift * math.clamp(progress, 0, 1)
	local eye = {
		x = ship.x + heading.x * rule.Ahead + right.x * side,
		y = ship.y + heading.y * rule.Ahead + right.y * side + rule.Up,
		z = ship.z + heading.z * rule.Ahead + right.z * side,
	}
	return { eye = eye, focus = { x = ship.x, y = ship.y - rule.LookBelow, z = ship.z } }
end

-- The failure shot's view: behind and above the ship (closing in as it falls), looking between the ship and the crash site.
function CinematicMath.FailureCamera(ship: Vec, heading: Vec, site: Vec, progress: number, rule: FailureCameraRule): Pose
	local behind = rule.BehindStart + (rule.BehindEnd - rule.BehindStart) * math.clamp(progress, 0, 1)
	local eye = {
		x = ship.x - heading.x * behind,
		y = ship.y - heading.y * behind + rule.Above,
		z = ship.z - heading.z * behind,
	}
	return { eye = eye, focus = lerpVec(ship, site, rule.LookWreckBlend) }
end

-- The caption number (1..3) a shot shows, or nil when it shows none.
function CinematicMath.StagedCaption(phase: string): number?
	if phase == "cruise" then
		return 1
	elseif phase == "failure" then
		return 2
	elseif phase == "flight" then
		return 3
	end
	return nil
end

-- The warning tint's transparency at `t` seconds: a sine between `high` (faint) and `low` (strong) at `hz` pulses a second.
function CinematicMath.WarningTransparency(t: number, hz: number, low: number, high: number): number
	local wave = 0.5 + 0.5 * math.sin(t * hz * 2 * math.pi)
	return high + (low - high) * wave
end

return CinematicMath
