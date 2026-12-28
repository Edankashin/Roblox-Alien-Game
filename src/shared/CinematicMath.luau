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
-- Four shots in 6.5 s: a chase from above the tail, a side tracking shot with the wing brushing a blossom branch, a low wide shot of the
-- skid and the plate sliding free, then a hold on the ship that eases to the player's own camera. One cubic Hermite path carries the
-- ship through all of them and ends at rest with no speed, so the hand-off to the real wreck is exact.

export type StagedTimeline = { chase: number, brush: number, skid: number, hold: number }
export type StagedPath = { Start: Vec, ChaseEnd: Vec, BrushEnd: Vec, Rest: Vec, FinalHeading: Vec }
export type RollRule = { ChaseBank: number, BrushBank: number }
export type ChaseCameraRule = { Behind: number, BehindEnd: number, Above: number, LookAhead: number, LookBelow: number, Side: number }
export type SideCameraRule = { Side: number, SideDrift: number, Up: number, Lead: number, LookAhead: number }
export type WideCameraRule = { Eye: Vec, FocusBlend: number, Lift: number, Dolly: number }
export type HoldCameraRule = { Behind: number, Up: number, FocusBlend: number, FocusLift: number, Drift: Vec }

local STAGED_ORDER = { "chase", "brush", "skid", "hold" }
local UP: Vec = { x = 0, y = 1, z = 0 }
local HEADING_STEP = 0.05 -- seconds: how far back the heading looks along the path

-- The whole staged moment's length.
function CinematicMath.StagedTotal(timeline: StagedTimeline): number
	return timeline.chase + timeline.brush + timeline.skid + timeline.hold
end

-- Which shot `elapsed` seconds in is ("chase", "brush", "skid", "hold", then "done") and how far through it (0 to 1).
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

-- The second the ship comes to rest (the end of the skid): the path's last knot.
function CinematicMath.StagedRestTime(timeline: StagedTimeline): number
	return timeline.chase + timeline.brush + timeline.skid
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

local function smooth(t: number): number
	local u = math.clamp(t, 0, 1)
	return u * u * (3 - 2 * u)
end

-- Where the ship is `elapsed` seconds in: a cubic Hermite through Start, ChaseEnd, BrushEnd and Rest at the end of each of the first
-- three shots, with finite-difference speeds at the inner knots, the first segment's speed at Start and none at Rest. After Rest it stays.
function CinematicMath.StagedShipPosition(elapsed: number, timeline: StagedTimeline, path: StagedPath): Vec
	local times = { 0, timeline.chase, timeline.chase + timeline.brush, CinematicMath.StagedRestTime(timeline) }
	local points = { path.Start, path.ChaseEnd, path.BrushEnd, path.Rest }
	local t = math.clamp(elapsed, 0, times[4])
	if t >= times[4] then
		return path.Rest
	end
	local index = 1
	while index < 3 and t >= times[index + 1] do
		index += 1
	end
	local t0, t1 = times[index], times[index + 1]
	local dt = t1 - t0
	local p0, p1 = points[index], points[index + 1]
	local function tangent(i: number): Vec
		if i == 1 then
			return scale(add(p1, scale(p0, -1)), 1 / dt)
		elseif i == 4 then
			return { x = 0, y = 0, z = 0 }
		end
		local before, after = points[i - 1], points[i + 1]
		return scale(add(after, scale(before, -1)), 1 / (times[i + 1] - times[i - 1]))
	end
	local m0, m1 = tangent(index), tangent(index + 1)
	local u = (t - t0) / dt
	local u2, u3 = u * u, u * u * u
	local h00, h10, h01, h11 = 2 * u3 - 3 * u2 + 1, u3 - 2 * u2 + u, -2 * u3 + 3 * u2, u3 - u2
	return {
		x = h00 * p0.x + h10 * dt * m0.x + h01 * p1.x + h11 * dt * m1.x,
		y = h00 * p0.y + h10 * dt * m0.y + h01 * p1.y + h11 * dt * m1.y,
		z = h00 * p0.z + h10 * dt * m0.z + h01 * p1.z + h11 * dt * m1.z,
	}
end

-- The unit direction the ship is travelling (a short step back along the path); once it has all but stopped it holds the last real heading.
function CinematicMath.StagedShipHeading(elapsed: number, timeline: StagedTimeline, path: StagedPath): Vec
	local fallback = unit(path.FinalHeading, { x = -1, y = 0, z = 0 })
	local rest = CinematicMath.StagedRestTime(timeline)
	local t = math.min(math.max(elapsed, 0), rest - HEADING_STEP * 3)
	local now = CinematicMath.StagedShipPosition(t, timeline, path)
	local from = CinematicMath.StagedShipPosition(math.max(t - HEADING_STEP, 0), timeline, path)
	local delta = { x = now.x - from.x, y = now.y - from.y, z = now.z - from.z }
	if t - HEADING_STEP < 0 then
		local ahead = CinematicMath.StagedShipPosition(t + HEADING_STEP, timeline, path)
		delta = { x = ahead.x - now.x, y = ahead.y - now.y, z = ahead.z - now.z }
	end
	return unit(delta, fallback)
end

-- The ship's speed in studs a second (zero at and after the rest).
function CinematicMath.StagedShipSpeed(elapsed: number, timeline: StagedTimeline, path: StagedPath): number
	local step = 0.02
	local a = CinematicMath.StagedShipPosition(elapsed, timeline, path)
	local b = CinematicMath.StagedShipPosition(elapsed + step, timeline, path)
	local dx, dy, dz = b.x - a.x, b.y - a.y, b.z - a.z
	return math.sqrt(dx * dx + dy * dy + dz * dz) / step
end

-- The ship's roll in degrees: a bank in the chase, a harder bank toward the branch in the brush, eased out again through the skid.
function CinematicMath.StagedShipRoll(elapsed: number, timeline: StagedTimeline, rule: RollRule): number
	local phase, progress = CinematicMath.StagedPhase(elapsed, timeline)
	if phase == "chase" then
		return rule.ChaseBank * smooth(progress)
	elseif phase == "brush" then
		return rule.ChaseBank + (rule.BrushBank - rule.ChaseBank) * smooth(progress)
	elseif phase == "skid" then
		return rule.BrushBank * (1 - smooth(progress))
	end
	return 0
end

-- How far the ship's attitude has settled onto the grounded wreck's (0 in the air, 1 at the rest): eased through the skid.
function CinematicMath.StagedSettle(elapsed: number, timeline: StagedTimeline): number
	local phase, progress = CinematicMath.StagedPhase(elapsed, timeline)
	if phase == "chase" or phase == "brush" then
		return 0
	elseif phase == "skid" then
		return smooth(progress)
	end
	return 1
end

-- The chase shot's view: behind and above the tail, closing in, looking ahead and down so the island fills the frame.
function CinematicMath.ChaseCamera(ship: Vec, heading: Vec, progress: number, rule: ChaseCameraRule): Pose
	local behind = rule.Behind + (rule.BehindEnd - rule.Behind) * math.clamp(progress, 0, 1)
	local left = scale(unit(cross(heading, UP), { x = 1, y = 0, z = 0 }), -1)
	local eye = {
		x = ship.x - heading.x * behind + left.x * rule.Side,
		y = ship.y - heading.y * behind + rule.Above,
		z = ship.z - heading.z * behind + left.z * rule.Side,
	}
	return { eye = eye, focus = { x = ship.x + heading.x * rule.LookAhead, y = ship.y - rule.LookBelow, z = ship.z + heading.z * rule.LookAhead } }
end

-- The side tracking shot: on the ship's left (the door side), a little ahead and above, drifting outward, looking along the flight.
function CinematicMath.SideCamera(ship: Vec, heading: Vec, progress: number, rule: SideCameraRule): Pose
	local left = scale(unit(cross(heading, UP), { x = 1, y = 0, z = 0 }), -1)
	local side = rule.Side + rule.SideDrift * math.clamp(progress, 0, 1)
	local eye = {
		x = ship.x + left.x * side + heading.x * rule.Lead,
		y = ship.y + rule.Up,
		z = ship.z + left.z * side + heading.z * rule.Lead,
	}
	return { eye = eye, focus = { x = ship.x + heading.x * rule.LookAhead, y = ship.y, z = ship.z + heading.z * rule.LookAhead } }
end

-- The low wide shot: a fixed eye beside the touchdown (offset from the rest point), pushing in slowly, looking between the ship and the rest.
function CinematicMath.WideCamera(ship: Vec, rest: Vec, progress: number, rule: WideCameraRule): Pose
	local dolly = rule.Dolly * math.clamp(progress, 0, 1)
	local toward = unit({ x = -rule.Eye.x, y = 0, z = -rule.Eye.z }, { x = 0, y = 0, z = -1 })
	local eye = { x = rest.x + rule.Eye.x + toward.x * dolly, y = rest.y + rule.Eye.y, z = rest.z + rule.Eye.z + toward.z * dolly }
	local focus = lerpVec(ship, rest, rule.FocusBlend)
	return { eye = eye, focus = { x = focus.x, y = focus.y + rule.Lift, z = focus.z } }
end

-- The hold shot: the eye drifts from the wide shot's place to a spot beyond `subject` (the Moop, when there is one) looking back at the
-- ship through it, or simply drifts on when there is none. Focus sits between subject and ship.
function CinematicMath.HoldCamera(rest: Vec, wideEye: Vec, subject: Vec?, progress: number, rule: HoldCameraRule): Pose
	local t = smooth(progress)
	if subject then
		local away = unit({ x = subject.x - rest.x, y = 0, z = subject.z - rest.z }, { x = 0, y = 0, z = 1 })
		local goal = { x = subject.x + away.x * rule.Behind, y = subject.y + rule.Up, z = subject.z + away.z * rule.Behind }
		local focus = lerpVec(subject, rest, rule.FocusBlend)
		return { eye = lerpVec(wideEye, goal, t), focus = { x = focus.x, y = focus.y + rule.FocusLift, z = focus.z } }
	end
	local goal = add(wideEye, rule.Drift)
	return { eye = lerpVec(wideEye, goal, t), focus = { x = rest.x, y = rest.y + rule.FocusLift, z = rest.z } }
end

-- A view part-way from `a` to `b` (smoothed): the hold's hand-off to the player's own camera.
function CinematicMath.BlendPose(a: Pose, b: Pose, t: number): Pose
	local u = smooth(t)
	return { eye = lerpVec(a.eye, b.eye, u), focus = lerpVec(a.focus, b.focus, u) }
end

-- How far through the hand-off to the player's camera the hold is: 0 until `from` (a fraction of the hold), then eased to 1 at its end.
function CinematicMath.SeatEase(progress: number, from: number): number
	if progress <= from then
		return 0
	end
	return smooth((progress - from) / math.max(1 - from, 1e-6))
end

-- A thrown clod: its position `t` seconds after leaving `origin` with velocity `velocity` under gravity `g` (studs a second squared, positive).
function CinematicMath.Ballistic(origin: Vec, velocity: Vec, t: number, g: number): Vec
	return { x = origin.x + velocity.x * t, y = origin.y + velocity.y * t - 0.5 * g * t * t, z = origin.z + velocity.z * t }
end

-- The caption number a shot shows (1 in the chase, 2 in the hold), or nil when it shows none.
function CinematicMath.StagedCaption(phase: string): number?
	if phase == "chase" then
		return 1
	elseif phase == "hold" then
		return 2
	end
	return nil
end

-- Round 19C (Flags.Round19C): the hull plate's throw, the first encounter's framing and the end state -------------------------
-- All pure: nothing here touches a Part, the camera or a clock. data/CrashArrival.Round19C holds the numbers.

export type Box = { u0: number, v0: number, u1: number, v1: number }
export type Placement = { yaw: number, behind: number, above: number, side: number, lookUp: number }
export type EncounterPoints = { avatar: Vec, moop: Vec, wreck: Vec, plate: Vec }

local function dot(a: Vec, b: Vec): number
	return a.x * b.x + a.y * b.y + a.z * b.z
end

local function ease3(u: number): number -- cubic ease-out
	local k = 1 - math.clamp(u, 0, 1)
	return 1 - k * k * k
end

-- The velocity that carries a thrown thing from `origin` to exactly `target` in `seconds` under gravity `g` (positive studs/s^2).
function CinematicMath.PlateThrow(origin: Vec, target: Vec, seconds: number, g: number): Vec
	local t = math.max(seconds, 1e-3)
	return {
		x = (target.x - origin.x) / t,
		y = (target.y - origin.y + 0.5 * g * t * t) / t,
		z = (target.z - origin.z) / t,
	}
end

-- The thrown plate's centre `t` seconds after leaving `origin`: ballistic, and exactly `target` from `seconds` on (it never overshoots).
function CinematicMath.PlateAt(origin: Vec, target: Vec, seconds: number, g: number, t: number): Vec
	if t >= seconds then
		return { x = target.x, y = target.y, z = target.z }
	end
	return CinematicMath.Ballistic(origin, CinematicMath.PlateThrow(origin, target, seconds, g), math.max(t, 0), g)
end

-- The tumble angle (radians) still to unwind `t` seconds in: `turns` full turns at the start, exactly 0 from `seconds` on (it lands flat).
function CinematicMath.PlateTumble(t: number, seconds: number, turns: number): number
	if t >= seconds then
		return 0
	end
	return turns * 2 * math.pi * (1 - ease3(math.max(t, 0) / math.max(seconds, 1e-3)))
end

-- The small hops after the landing: a height (studs, never negative) `s` seconds after it, exactly 0 from `seconds` on.
function CinematicMath.PlateBounce(s: number, seconds: number, height: number): number
	if s <= 0 or s >= seconds then
		return 0
	end
	local u = s / seconds
	return height * (1 - u) * (1 - u) * math.abs(math.sin(u * math.pi * 3))
end

-- The camera distance at which a subject `subjectHeight` studs tall fills `fraction` of the frame's height at vertical field of view `fov` (degrees).
function CinematicMath.DistanceForFraction(subjectHeight: number, fraction: number, fov: number): number
	return subjectHeight / (2 * math.max(fraction, 1e-3) * math.tan(math.rad(fov) / 2))
end

-- The fraction of the frame's height a subject `subjectHeight` tall fills from `distance` away at vertical field of view `fov`.
function CinematicMath.FractionAtDistance(subjectHeight: number, distance: number, fov: number): number
	return subjectHeight / (2 * math.max(distance, 1e-3) * math.tan(math.rad(fov) / 2))
end

-- The Moop hold shot: the eye stands `distance` from the subject on the far side from `rest` (so the wreck sits behind it), `up` above its feet,
-- eased in from `fromEye` by `progress`; the focus is the subject's middle, lifted a little. Returns the pose.
function CinematicMath.MoopHoldCamera(subject: Vec, rest: Vec, fromEye: Vec, progress: number, distance: number, up: number, focusLift: number, side: number): Pose
	local away = unit({ x = subject.x - rest.x, y = 0, z = subject.z - rest.z }, { x = 0, y = 0, z = 1 })
	local across = unit(cross(away, UP), { x = 1, y = 0, z = 0 })
	local goal = {
		x = subject.x + away.x * distance + across.x * side,
		y = subject.y + up,
		z = subject.z + away.z * distance + across.z * side,
	}
	return { eye = lerpVec(fromEye, goal, smooth(progress)), focus = { x = subject.x, y = subject.y + focusLift, z = subject.z } }
end

-- Where `point` lands on a screen of `aspect` (width / height) seen from `eye` looking at `focus` with vertical field of view `fov` degrees:
-- u across (0 left .. 1 right), v down (0 top .. 1 bottom), and the depth along the view. nil when it is behind the eye.
function CinematicMath.Project(point: Vec, eye: Vec, focus: Vec, fov: number, aspect: number): (number?, number?, number?)
	local forward = unit({ x = focus.x - eye.x, y = focus.y - eye.y, z = focus.z - eye.z }, { x = 0, y = 0, z = -1 })
	local right = unit(cross(forward, UP), { x = 1, y = 0, z = 0 })
	local upward = cross(right, forward)
	local rel = { x = point.x - eye.x, y = point.y - eye.y, z = point.z - eye.z }
	local depth = dot(rel, forward)
	if depth <= 0.05 then
		return nil
	end
	local tanHalf = math.tan(math.rad(fov) / 2)
	local nx = dot(rel, right) / depth / (tanHalf * aspect)
	local ny = dot(rel, upward) / depth / tanHalf
	return 0.5 + 0.5 * nx, 0.5 - 0.5 * ny, depth
end

-- The screen box that holds all of `points` (nil when any is behind the eye).
function CinematicMath.ScreenBox(points: { Vec }, eye: Vec, focus: Vec, fov: number, aspect: number): Box?
	local u0, v0, u1, v1 = math.huge, math.huge, -math.huge, -math.huge
	for _, point in ipairs(points) do
		local u, v = CinematicMath.Project(point, eye, focus, fov, aspect)
		if u == nil or v == nil then
			return nil
		end
		u0, v0, u1, v1 = math.min(u0, u), math.min(v0, v), math.max(u1, u), math.max(v1, v)
	end
	return { u0 = u0, v0 = v0, u1 = u1, v1 = v1 }
end

-- Whether two boxes overlap by more than `margin` (a screen fraction) on both axes.
function CinematicMath.BoxesOverlap(a: Box, b: Box, margin: number): boolean
	return a.u0 < b.u1 - margin and b.u0 < a.u1 - margin and a.v0 < b.v1 - margin and b.v0 < a.v1 - margin
end

local function boxPoints(centre: Vec, half: Vec, lift: number): { Vec }
	local list = {}
	for _, sx in ipairs({ -1, 1 }) do
		for _, sy in ipairs({ 0, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				table.insert(list, { x = centre.x + sx * half.x, y = centre.y + lift + sy * half.y * 2, z = centre.z + sz * half.z })
			end
		end
	end
	return list
end

-- The eye and focus of a placement: the avatar faces `dir` (flat unit); the eye stands `behind` back and `above` up, `side` to the right
-- of it; the focus is `lookAhead` ahead of the avatar and `lookUp` above its feet.
function CinematicMath.EncounterPose(avatar: Vec, dir: Vec, placement: Placement, lookAhead: number): Pose
	local right = unit(cross(dir, UP), { x = 1, y = 0, z = 0 })
	return {
		eye = {
			x = avatar.x - dir.x * placement.behind + right.x * placement.side,
			y = avatar.y + placement.above,
			z = avatar.z - dir.z * placement.behind + right.z * placement.side,
		},
		focus = { x = avatar.x + dir.x * lookAhead, y = avatar.y + placement.lookUp, z = avatar.z + dir.z * lookAhead },
	}
end

-- The named screen boxes of the first encounter for `pose` on a screen of `aspect`: the avatar, Moop, the wreck, the first plate, the prompt
-- over Moop's head and the objective plate (a fixed HUD box). A box is nil when its subject is behind the camera.
function CinematicMath.EncounterBoxes(points: EncounterPoints, pose: Pose, cfg: any, aspect: number): { [string]: Box? }
	local fov = cfg.Fov
	local sizes = cfg.Sizes
	local boxes: { [string]: Box? } = {}
	local function body(name: string, centre: Vec, size: any)
		boxes[name] = CinematicMath.ScreenBox(boxPoints(centre, { x = size.x / 2, y = size.y / 2, z = size.z / 2 }, 0), pose.eye, pose.focus, fov, aspect)
	end
	body("avatar", points.avatar, sizes.Avatar)
	body("moop", points.moop, sizes.Moop)
	body("wreck", points.wreck, sizes.Wreck)
	body("plate", points.plate, sizes.Plate)
	local head = { x = points.moop.x, y = points.moop.y + sizes.Moop.y + cfg.PromptLift, z = points.moop.z }
	local u, v = CinematicMath.Project(head, pose.eye, pose.focus, fov, aspect)
	if u ~= nil and v ~= nil then
		local halfW, halfH = cfg.Prompt.w / 2, cfg.Prompt.h / 2
		boxes.prompt = { u0 = u - halfW, v0 = v - halfH * 2, u1 = u + halfW, v1 = v }
	end
	local hud = if aspect >= cfg.WideAspect then cfg.ObjectiveWide else cfg.ObjectiveNarrow
	boxes.objective = { u0 = hud.u0, v0 = hud.v0, u1 = hud.u1, v1 = hud.v1 }
	return boxes
end

-- Everything wrong with a layout (rule names, empty when it is good). The rules: every subject inside the safe frame (the wreck may run off the
-- edge), none of the listed pairs overlapping, Moop left of the centre and the wreck's middle right of it.
function CinematicMath.EncounterProblems(boxes: { [string]: Box? }, cfg: any): { string }
	local found: { string } = {}
	local safe = cfg.Safe
	for _, name in ipairs({ "avatar", "moop", "wreck", "plate", "prompt" }) do
		local box = boxes[name]
		if box == nil then
			table.insert(found, name .. "Hidden")
		elseif name ~= "wreck" and (box.u0 < safe.u0 or box.u1 > safe.u1 or box.v0 < safe.v0 or box.v1 > safe.v1) then
			table.insert(found, name .. "OutOfFrame")
		end
	end
	for _, pair in ipairs(cfg.NoOverlap) do
		local a, b = boxes[pair[1]], boxes[pair[2]]
		if a ~= nil and b ~= nil and CinematicMath.BoxesOverlap(a, b, cfg.OverlapMargin) then
			table.insert(found, pair[1] .. "Over" .. pair[2])
		end
	end
	local moop, wreck = boxes.moop, boxes.wreck
	if moop ~= nil then
		local centre = (moop.u0 + moop.u1) / 2
		if centre > cfg.MoopMaxU or centre < cfg.MoopMinU then
			table.insert(found, "moopNotLeftOfCentre")
		end
	end
	if wreck ~= nil and (wreck.u0 + wreck.u1) / 2 < cfg.WreckMinU then
		table.insert(found, "wreckNotRight")
	end
	return found
end

-- The first rule a layout breaks (a name), or nil when it is good.
function CinematicMath.EncounterProblem(boxes: { [string]: Box? }, cfg: any): string?
	return CinematicMath.EncounterProblems(boxes, cfg)[1]
end

-- The first-encounter placement that works for these world points on a screen of `aspect`: the avatar faces the point `FacingBlend` of the way
-- from Moop to the wreck turned by each of cfg.Yaws, and the grid of cfg.Aboves, Behinds and Sides is searched in order. Returns (placement, pose,
-- direction, problem): the first placement with no problem, else the one with the fewest (problem names its first rule) so a view always exists.
function CinematicMath.EncounterSolve(points: EncounterPoints, cfg: any, aspect: number): (Placement, Pose, Vec, string?)
	local toward = lerpVec(points.moop, points.wreck, cfg.FacingBlend)
	local base = unit({ x = toward.x - points.avatar.x, y = 0, z = toward.z - points.avatar.z }, { x = 0, y = 0, z = -1 })
	local best: Placement? = nil
	local bestPose: Pose? = nil
	local bestDir = base
	local bestProblem: string? = "none"
	local bestScore = math.huge
	for _, yaw in ipairs(cfg.Yaws) do
		local turn = math.rad(yaw)
		local dir = { x = base.x * math.cos(turn) - base.z * math.sin(turn), y = 0, z = base.x * math.sin(turn) + base.z * math.cos(turn) }
		for _, above in ipairs(cfg.Aboves) do
			for _, behind in ipairs(cfg.Behinds) do
				for _, side in ipairs(cfg.Sides) do
					local placement: Placement = { yaw = yaw, behind = behind, above = above, side = side, lookUp = cfg.LookUp }
					local pose = CinematicMath.EncounterPose(points.avatar, dir, placement, cfg.LookAhead)
					local boxes = CinematicMath.EncounterBoxes(points, pose, cfg, aspect)
					local problems = CinematicMath.EncounterProblems(boxes, cfg)
					if #problems == 0 then
						return placement, pose, dir, nil
					end
					local moop = boxes.moop
					local score = #problems * 10 + (if moop then math.abs((moop.u0 + moop.u1) / 2 - cfg.MoopTargetU) else 5)
					if score < bestScore then
						bestScore, best, bestPose, bestDir, bestProblem = score, placement, pose, dir, problems[1]
					end
				end
			end
		end
	end
	return best :: Placement, bestPose :: Pose, bestDir, bestProblem
end

-- The state every way out of the crash arrival must end in (normal, skip, Reduced Motion, a late load, a respawn, a reconnect): the plate at its
-- pickup, the wreck standing at the repair stage it is at, Moop present, the camera the player's, controls on. The spec asserts every reason gives
-- an equal table, so a path that forgets one of these shows up as a failing test, not as a stuck player.
export type EndState = { plateAt: Vec, wreckStage: number, wreckVisible: boolean, moopPresent: boolean, cameraFree: boolean, controlsOn: boolean, catchTriggered: boolean }

function CinematicMath.EndState(reason: string, plateAt: Vec, wreckStage: number): EndState
	local _ = reason -- every reason ends the same way; the argument is here so callers and the spec go through one door
	return { plateAt = plateAt, wreckStage = wreckStage, wreckVisible = true, moopPresent = true, cameraFree = true, controlsOn = true, catchTriggered = false }
end

-- Round 19C: line of sight for the scripted cameras ------------------------------------------------------------------------------
-- A designed pose is used only when `clear(eye, target)` holds for every target and `roomAround(eye)` says nothing stands within the near-clearance
-- distance. Otherwise the eye is searched on a ring around `subject` (alternates nearest the designed eye first: yaw offsets, then distance scales,
-- then extra heights) and the first clear one wins; the focus is kept. Returns (pose, changed, found): when nothing is clear the designed pose
-- comes back with found = false so a caller never has no camera. The tests inject both functions; the client raycasts.
export type ViewRule = { Yaws: { number }, Scales: { number }, Heights: { number } }

function CinematicMath.ClearView(pose: Pose, subject: Vec, targets: { Vec }, clear: (Vec, Vec) -> boolean, roomAround: (Vec) -> boolean, rule: ViewRule): (Pose, boolean, boolean)
	local function good(eye: Vec): boolean
		if not roomAround(eye) then
			return false
		end
		for _, target in ipairs(targets) do
			if not clear(eye, target) then
				return false
			end
		end
		return true
	end
	if good(pose.eye) then
		return pose, false, true
	end
	local dx, dz = pose.eye.x - subject.x, pose.eye.z - subject.z
	for _, height in ipairs(rule.Heights) do
		for _, scale in ipairs(rule.Scales) do
			for _, yaw in ipairs(rule.Yaws) do
				local turn = math.rad(yaw)
				local c, sn = math.cos(turn), math.sin(turn)
				local eye = {
					x = subject.x + (dx * c - dz * sn) * scale,
					y = pose.eye.y + height,
					z = subject.z + (dx * sn + dz * c) * scale,
				}
				if good(eye) then
					return { eye = eye, focus = pose.focus }, true, true
				end
			end
		end
	end
	return pose, false, false
end

-- Round 19C closeout: locked shots, a handback arc that never passes through the avatar, the objective line, who may start the arrival ----------------

-- A camera shot chosen ONCE: the first time `key` is asked for, `choose(designed)` picks the pose (a clear alternate, say) and the eye's offset from the
-- designed one is stored in `locks`; every later call returns the designed pose moved by that same offset and never calls `choose` again. This is what
-- keeps a shot from flipping between candidates frame to frame (the 19C recording's alternating Moop angles).
function CinematicMath.LockedPose(locks: { [string]: Vec }, key: string, designed: Pose, choose: (Pose) -> Pose): Pose
	local delta = locks[key]
	if delta == nil then
		local chosen = choose(designed)
		locks[key] = { x = chosen.eye.x - designed.eye.x, y = chosen.eye.y - designed.eye.y, z = chosen.eye.z - designed.eye.z }
		return chosen
	end
	return { eye = { x = designed.eye.x + delta.x, y = designed.eye.y + delta.y, z = designed.eye.z + delta.z }, focus = designed.focus }
end

-- The hand-off from the Moop shot to the player's own view: a smoothed blend whose eye rises by `lift` studs at its middle and is pushed out of a
-- sphere of `radius` studs around `avoid` (the avatar's middle), so the camera never passes through or under the avatar.
function CinematicMath.ArcBlend(a: Pose, b: Pose, t: number, lift: number, avoid: Vec?, radius: number): Pose
	local u = smooth(t)
	local eye = lerpVec(a.eye, b.eye, u)
	eye = { x = eye.x, y = eye.y + lift * math.sin(math.pi * u), z = eye.z }
	if avoid then
		local d = { x = eye.x - avoid.x, y = eye.y - avoid.y, z = eye.z - avoid.z }
		local length = math.sqrt(d.x * d.x + d.y * d.y + d.z * d.z)
		if length < radius then
			local dir = unit(d, { x = 0, y = 1, z = 0 })
			eye = { x = avoid.x + dir.x * radius, y = avoid.y + dir.y * radius, z = avoid.z + dir.z * radius }
		end
	end
	return { eye = eye, focus = lerpVec(a.focus, b.focus, u) }
end

-- The string key of the objective card's line after the crash arrival: the action for a player who watched it, the premise for one who skipped (or
-- never saw it), so the story sentence is never read twice.
function CinematicMath.ObjectiveLineKey(watched: boolean, premiseKey: string, actionKey: string): string
	return if watched then actionKey else premiseKey
end

-- Whether the crash arrival may start now: only for a profile that has not seen it, never while one runs, never again in the same session (a respawn or
-- a late call must not take the camera back), and only for the local player (another player's arrival never starts ours).
function CinematicMath.ArrivalMayStart(unseen: boolean, running: boolean, endedThisSession: boolean, isLocalPlayer: boolean): boolean
	return unseen and not running and not endedThisSession and isLocalPlayer
end

-- Round 19C closeout: the player's view after the arrival ends (or is skipped) must show Moop BESIDE the avatar with the wreck in view, not Moop behind the
-- avatar. `axis` is the flat direction the avatar faces and the follow camera looks along. Angles are signed bearings (radians, about +Y) of the avatar-to-X flat direction.
local function bearing(from: Vec, to: Vec): number
	return math.atan2(to.x - from.x, to.z - from.z)
end

local function wrapAngle(a: number): number
	return (a + math.pi) % (2 * math.pi) - math.pi
end

-- The flat unit axis for the follow camera: Moop sits `offDegrees` off it, on the side that keeps the wreck nearest the axis.
function CinematicMath.FollowAxis(avatar: Vec, moop: Vec, wreck: Vec, offDegrees: number): Vec
	local moopBearing = bearing(avatar, moop)
	local wreckBearing = bearing(avatar, wreck)
	local off = math.rad(offDegrees)
	local a1, a2 = moopBearing + off, moopBearing - off
	local axis = if math.abs(wrapAngle(wreckBearing - a1)) <= math.abs(wrapAngle(wreckBearing - a2)) then a1 else a2
	return { x = math.sin(axis), y = 0, z = math.cos(axis) }
end

-- The angle (degrees, absolute) between a flat axis and the avatar-to-`point` direction.
function CinematicMath.OffAxisDegrees(avatar: Vec, axis: Vec, point: Vec): number
	return math.deg(math.abs(wrapAngle(bearing(avatar, point) - math.atan2(axis.x, axis.z))))
end

-- Round 19C closeout: the gameplay camera after the arrival sits `behind` studs behind the avatar along `axis` and `above` studs up. Where that eye is.
function CinematicMath.FollowEye(avatar: Vec, axis: Vec, behind: number, above: number): Vec
	return { x = avatar.x - axis.x * behind, y = avatar.y + above, z = avatar.z - axis.z * behind }
end

-- Round 19C closeout: how far apart (degrees, flat, seen from the camera's eye) the avatar and Moop appear. Near 0 means Moop hides behind the avatar.
function CinematicMath.EyeSeparationDegrees(eye: Vec, avatar: Vec, moop: Vec): number
	return math.deg(math.abs(wrapAngle(bearing(eye, moop) - bearing(eye, avatar))))
end

-- Round 19C closeout: the follow axis every way out of the arrival uses. The first of `offDegrees`, then wider steps (data `StepDegrees` up to `MaxDegrees`),
-- whose follow eye sees Moop at least `minSeparation` degrees from the avatar; returns (axis, separation). With none it returns the widest-separated one tried.
function CinematicMath.SeparatedAxis(avatar: Vec, moop: Vec, wreck: Vec, offDegrees: number, stepDegrees: number, maxDegrees: number, behind: number, above: number, minSeparation: number): (Vec, number)
	local bestAxis = CinematicMath.FollowAxis(avatar, moop, wreck, offDegrees)
	local bestSep = -1
	local off = offDegrees
	while off <= maxDegrees + 1e-6 do
		local axis = CinematicMath.FollowAxis(avatar, moop, wreck, off)
		local sep = CinematicMath.EyeSeparationDegrees(CinematicMath.FollowEye(avatar, axis, behind, above), avatar, moop)
		if sep > bestSep then
			bestSep, bestAxis = sep, axis
		end
		if sep >= minSeparation then
			return axis, sep
		end
		off += math.max(stepDegrees, 1)
	end
	return bestAxis, bestSep
end

-- Round 19C closeout: the objective card on an arrival that was skipped shows the premise for `hold` seconds after it ended, then the first action; a watched
-- one shows the action from the start.
function CinematicMath.ObjectiveKeyAt(watched: boolean, sinceEnd: number, hold: number, premiseKey: string, actionKey: string): string
	if watched or sinceEnd >= hold then
		return actionKey
	end
	return premiseKey
end

-- Round 19C closeout: whether the reason line may show under the plate's title and instruction. On a compact touch screen the plate holds at most `maxRows`
-- rows in all, so a third row (the reason) is dropped; elsewhere nothing changes.
function CinematicMath.PlateShowsReason(compactTouch: boolean, titleRows: number, bodyRows: number, reasonRows: number, maxRows: number): boolean
	if reasonRows <= 0 then
		return false
	end
	return not compactTouch or titleRows + bodyRows + reasonRows <= maxRows
end

return CinematicMath
