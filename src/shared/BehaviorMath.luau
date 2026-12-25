--!strict
-- ReplicatedStorage.Shared.BehaviorMath: the pure maths behind wild-alien behaviour (Round 18, data/Behavior). No Instances, no
-- clock reads: every function takes the time it is asked about, so the specs can run it headless. Client/World/WildBehavior calls it.
local Behavior = require(script.Parent.data.Behavior)

local BehaviorMath = {}

export type Pose = { dy: number, side: number, pitch: number, roll: number, yaw: number } -- studs, studs along the body's right, radians

local TAU = math.pi * 2

function BehaviorMath.NewPose(): Pose
	return { dy = 0, side = 0, pitch = 0, roll = 0, yaw = 0 }
end

function BehaviorMath.Clamp(x: number, lo: number, hi: number): number
	return math.max(lo, math.min(hi, x))
end

-- Locomotion by words in the concept, for species without a reviewed row (every world but 1). Winged, ghost, floating and balloon
-- types hover; crabs and beetles scuttle; four-legged mammals trot; blobby round things hop; everything else walks.
local HOVER = { "bat", "bird", "ibis", "owl", "moth", "bee", "wisp", "floating", "drone", "eyeball", "ghost", "cloud", "balloon", "flame", "wing", "firefly" }
local SCUTTLE = { "crab", "beetle", "spider", "scorpion", "insect" }
local TROT = { "fox", "lynx", "cub", "puppy", "reindeer", "deer", "stag", "capybara", "hedgehog", "goat", "wolf", "dog", "cat", "griffin", "griffon", "beast", "boar", "bear" }
local HOP = { "bunny", "frog", "toad", "urchin", "snowball", "ball", "blob", "slime" }

local function hasWord(text: string, words: { string }): boolean
	for _, w in ipairs(words) do
		if string.find(text, w, 1, true) then
			return true
		end
	end
	return false
end

function BehaviorMath.Infer(concept: string): string
	local text = string.lower(concept)
	if hasWord(text, SCUTTLE) then
		return "scuttle"
	elseif hasWord(text, HOVER) then
		return "hover"
	elseif hasWord(text, TROT) then
		return "trot"
	elseif hasWord(text, HOP) then
		return "hop"
	end
	return "walk"
end

-- The reviewed row, else the inferred one. `reviewed` says which.
function BehaviorMath.LocomotionOf(speciesId: string, concept: string): (string, boolean)
	local row = Behavior.locomotion[speciesId]
	if row ~= nil then
		return row, true
	end
	return BehaviorMath.Infer(concept), false
end

-- Writes into `out` the lift (studs, never below zero: the alien stands on the ground and only leaves it by design), sideways shuffle
-- and rocking for locomotion `kind` at time `t`; `phase` is the record's own offset so a field does not move in step. A hover type
-- rests at `rest` studs and swings `amp` either way (its lowest point is still above the ground by rest - amp).
function BehaviorMath.Locomote(out: Pose, kind: string, t: number, phase: number, rest: number?)
	local style = Behavior.styles[kind] or Behavior.styles.walk
	local u = ((t + phase) / style.period) % 1
	local dy, side, roll = 0, 0, 0
	if kind == "hop" then
		-- Crouched on the ground for `pause` of the cycle (a squash read from a slight bow), then one arc.
		if u >= style.pause then
			local a = (u - style.pause) / (1 - style.pause)
			dy = style.amp * 4 * a * (1 - a)
			out.pitch = 0
		else
			local c = u / style.pause
			out.pitch = math.rad(-3) * math.sin(c * math.pi) -- the bow of the squash
		end
	elseif kind == "trot" then
		dy = style.amp * 0.5 * (1 - math.cos(u * TAU * 2)) -- two bobs per cycle: one per pair of paws
		roll = math.sin(u * TAU) * style.roll
	elseif kind == "scuttle" then
		-- Moves for the first (1 - pause) of the cycle, rests the rest; the direction flips each cycle.
		local cycle = math.floor((t + phase) / style.period)
		local dir = if cycle % 2 == 0 then 1 else -1
		if u < 1 - style.pause then
			local a = u / (1 - style.pause)
			dy = style.amp * math.abs(math.sin(a * TAU * 3))
			side = dir * style.slide * (0.5 - 0.5 * math.cos(a * math.pi) - 0.5) -- sweeps -half to +half of the slide
			roll = math.sin(a * TAU * 3) * style.roll
		else
			side = dir * style.slide * 0.5
		end
	elseif kind == "hover" then
		dy = (rest or style.rest) + style.amp * math.sin(u * TAU)
		roll = math.sin(u * TAU + 1) * style.roll
	else
		dy = style.amp * 0.5 * (1 - math.cos(u * TAU * 2))
		roll = math.sin(u * TAU) * style.roll
	end
	out.dy = dy
	out.side = BehaviorMath.Clamp(side, -Behavior.MaxDriftStuds, Behavior.MaxDriftStuds)
	out.roll = math.rad(roll)
	if kind ~= "hop" then
		out.pitch = 0
	end
	out.yaw = 0
end

-- The weight (0..1) the behaviour layer has: eased toward 1, or toward 0 when `frozen`, `dt` seconds on. Never leaves 0..1.
function BehaviorMath.Weight(current: number, frozen: boolean, dt: number, fast: boolean): number
	local seconds = if fast then Behavior.EaseSecondsFast else Behavior.EaseSeconds
	local step = dt / math.max(seconds, 1e-3)
	if frozen then
		return math.max(0, current - step)
	end
	return math.min(1, current + step)
end

-- Whether the layer must be off: inside the freeze radius or while an encounter is on.
function BehaviorMath.Frozen(distance: number, encounter: boolean): boolean
	return encounter or distance <= Behavior.FreezeStuds
end

-- Peek timeline. `e` is seconds since the peek began. Writes lean (0..1: how far out it is), bow (0..1: the duck) and returns
-- false once the peek is over.
function BehaviorMath.Peek(e: number): (boolean, number, number)
	local p = Behavior.peek
	if e < 0 then
		return true, 0, 0
	end
	if e < p.duckSeconds then
		local k = e / p.duckSeconds
		return true, 0, math.sin(k * math.pi / 2)
	end
	local f = e - p.duckSeconds
	if f < p.holdSeconds then
		local k = math.min(1, f / 0.35)
		return true, k * k * (3 - 2 * k), 1 - k * 0.8
	end
	local r = f - p.holdSeconds
	if r < p.recoverSeconds then
		local k = r / p.recoverSeconds
		local s = 1 - k
		return true, s * s * (3 - 2 * s), 0.2 * s
	end
	return false, 0, 0
end

function BehaviorMath.PeekTotal(): number
	local p = Behavior.peek
	return p.duckSeconds + p.holdSeconds + p.recoverSeconds
end

-- Whether a peek may start now: the player is inside the trigger radius and outside catch range, the alien's cooldown is over and
-- no peek is running.
function BehaviorMath.ShouldPeek(distance: number, sinceLast: number, running: boolean): boolean
	return not running and distance <= Behavior.peek.triggerStuds and distance > Behavior.FreezeStuds and sinceLast >= Behavior.peek.cooldownSeconds
end

-- Whether the player counts as standing still near the alien (head tilt): `stillFor` is how long they have been slower than the
-- still speed.
function BehaviorMath.ShouldTilt(distance: number, stillFor: number): boolean
	return distance <= Behavior.peek.triggerStuds and distance > Behavior.FreezeStuds and stillFor >= Behavior.tilt.stillSeconds
end

-- The joy hop: `e` seconds into it; lift in studs (one grounded arc) or nil when over.
function BehaviorMath.Joy(e: number): number?
	local j = Behavior.joy
	if e < 0 or e >= j.seconds then
		return nil
	end
	local a = e / j.seconds
	return j.height * 4 * a * (1 - a)
end

-- Local-space lean: the pitch and roll (radians) that tip a body toward the world direction (dx, dz), given the body's right and
-- back unit vectors flattened to XZ. Positive pitch tips the top toward the back; positive roll tips it toward the left.
function BehaviorMath.Lean(dx: number, dz: number, rightX: number, rightZ: number, backX: number, backZ: number, radians: number): (number, number)
	local len = math.sqrt(dx * dx + dz * dz)
	if len < 1e-4 then
		return 0, 0
	end
	dx, dz = dx / len, dz / len
	local localX = dx * rightX + dz * rightZ
	local localBack = dx * backX + dz * backZ
	return localBack * radians, -localX * radians
end

-- The yaw (radians, clamped) that turns the body's front toward (dx, dz) by at most `limit` radians.
function BehaviorMath.Turn(dx: number, dz: number, rightX: number, rightZ: number, backX: number, backZ: number, limit: number): number
	local localX = dx * rightX + dz * rightZ
	local localBack = dx * backX + dz * backZ
	local yaw = math.atan2(-localX, localBack)
	return BehaviorMath.Clamp(yaw, -limit, limit)
end

-- Fox chase decision: two foxes of the chase species within pairStuds and off cooldown start one. Pure.
function BehaviorMath.ChasePair(ax: number, az: number, bx: number, bz: number, sinceLast: number): boolean
	local c = Behavior.chase
	if not c.enabled or sinceLast < c.cooldownSeconds then
		return false
	end
	local dx, dz = ax - bx, az - bz
	return dx * dx + dz * dz <= c.pairStuds * c.pairStuds
end

-- Chase pose: offset (x, z) from the server position `e` seconds in, `index` 0 or 1 (opposite sides of the circle), or nil when over.
-- The radius is clamped to MaxDriftStuds.
function BehaviorMath.ChaseOffset(e: number, index: number): (number?, number?)
	local c = Behavior.chase
	if e < 0 or e >= c.seconds then
		return nil, nil
	end
	local fade = math.min(1, e / 0.4, (c.seconds - e) / 0.4)
	local r = math.min(c.radius, Behavior.MaxDriftStuds) * fade
	local angle = math.rad(c.degreesPerSecond) * e + index * math.pi
	return math.cos(angle) * r, math.sin(angle) * r
end

-- Rain shelter: where (flat) a creature should drift to, as an offset from its server position clamped to MaxDriftStuds, or nil when
-- it is not raining, shelter is off or the prop is out of range.
function BehaviorMath.ShelterOffset(px: number, pz: number, sx: number, sz: number, raining: boolean): (number?, number?)
	local s = Behavior.shelter
	if not s.enabled or not raining then
		return nil, nil
	end
	local dx, dz = sx - px, sz - pz
	local d = math.sqrt(dx * dx + dz * dz)
	if d > s.rangeStuds or d < 1e-3 then
		return nil, nil
	end
	local reach = math.min(s.sitStuds, Behavior.MaxDriftStuds, d)
	return dx / d * reach, dz / d * reach
end

return BehaviorMath
