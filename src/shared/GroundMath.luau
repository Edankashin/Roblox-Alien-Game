--!strict
-- ReplicatedStorage.Shared.GroundMath: the pure maths of grounded wild-creature motion (Round 19A, data/Behavior `grounded`). A ground
-- creature stands still (rest lift exactly 0, a breath and a slow look-around) and acts in short deliberate actions (a hop, a bounce,
-- a trot, a scuttle, a step) on a per-individual schedule: the wait before each action is drawn from the SpawnId, so neighbours are
-- never in step. A hoverer rests at its own height. No Instances, no clock reads. Client/World/WildBehavior calls it.
local Behavior = require(script.Parent.data.Behavior)

local GroundMath = {}

export type Pose = { dy: number, side: number, fwd: number, pitch: number, roll: number, yaw: number } -- studs, radians
export type Cursor = { index: number, start: number, lastEnd: number } -- the next (or running) action: its number and start time

local TAU = math.pi * 2
local MAX_CATCHUP = 64

function GroundMath.NewPose(): Pose
	return { dy = 0, side = 0, fwd = 0, pitch = 0, roll = 0, yaw = 0 }
end

-- A stable number from a SpawnId (or any string).
function GroundMath.SeedOf(id: string): number
	local h = 7
	for i = 1, #id do
		h = (h * 31 + string.byte(id, i)) % 1000003
	end
	return h
end

local function hash01(seed: number, n: number): number
	local v = math.sin(seed * 12.9898 + n * 78.233 + 0.5) * 43758.5453
	return v - math.floor(v)
end

local function smooth(x: number): number
	local k = math.max(0, math.min(1, x))
	return k * k * (3 - 2 * k)
end

-- The style row a species uses: its own style key, else the locomotion's name; nil for a hoverer or an unknown kind.
function GroundMath.StyleOf(speciesId: string, locomotion: string): Behavior.GroundStyle?
	local g = Behavior.grounded
	return g.styles[g.styleOf[speciesId] or locomotion]
end

-- Seconds one action runs.
function GroundMath.Length(style: Behavior.GroundStyle): number
	if style.hops > 0 then
		return style.anticipate + style.hops * (style.hopSeconds + style.landSeconds)
	end
	return (if style.turn then style.turnSeconds else 0) + style.moveSeconds
end

-- Seconds of one action spent above the airborne threshold at most (the hops themselves).
function GroundMath.AirSeconds(style: Behavior.GroundStyle): number
	return style.hops * style.hopSeconds
end

-- The most a cycle can spend airborne: air seconds over the shortest cycle (action plus the shortest wait).
function GroundMath.AirborneBound(style: Behavior.GroundStyle): number
	return GroundMath.AirSeconds(style) / (GroundMath.Length(style) + style.waitMin)
end

-- The wait (seconds) before action `index` of this individual.
function GroundMath.Wait(style: Behavior.GroundStyle, seed: number, index: number): number
	return style.waitMin + (style.waitMax - style.waitMin) * hash01(seed, index)
end

-- A schedule that begins at time `t`: the first action comes after this individual's first wait.
function GroundMath.NewCursor(style: Behavior.GroundStyle, seed: number, t: number): Cursor
	return { index = 0, start = t + GroundMath.Wait(style, seed, 0), lastEnd = t - 1 }
end

-- Moves the schedule on to `t` (amortised constant time; a long gap resumes with a fresh wait).
function GroundMath.Advance(cursor: Cursor, style: Behavior.GroundStyle, seed: number, t: number)
	local length = GroundMath.Length(style)
	local guard = 0
	while t >= cursor.start + length do
		guard += 1
		cursor.lastEnd = cursor.start + length
		cursor.index += 1
		if guard > MAX_CATCHUP then
			cursor.lastEnd = t
			cursor.start = t + GroundMath.Wait(style, seed, cursor.index)
			return
		end
		cursor.start = cursor.lastEnd + GroundMath.Wait(style, seed, cursor.index)
	end
end

-- Where a mover stands at rest after action n (n < 0: before the first): forward or sideways offset and facing (radians). Even actions
-- go out, odd actions come back (turning round first for a walker), so the drift never grows.
local function restOf(style: Behavior.GroundStyle, n: number): (number, number)
	if style.axis == "none" then
		return 0, 0
	end
	if n < 0 then
		return -style.reach, 0
	end
	if n % 2 == 0 then
		return style.reach, 0
	end
	return -style.reach, if style.turn then math.pi else 0
end

-- Writes the pose at time `t`. Call Advance first.
function GroundMath.Pose(out: Pose, style: Behavior.GroundStyle, cursor: Cursor, seed: number, t: number)
	out.dy, out.side, out.fwd, out.pitch, out.roll, out.yaw = 0, 0, 0, 0, 0, 0
	local pos, facing = restOf(style, cursor.index - 1)
	local e = t - cursor.start
	local phase = hash01(seed, 9999) * TAU
	local length = GroundMath.Length(style)
	local acting = e >= 0 and e < length
	local pitch, roll, yaw = 0, 0, 0
	if acting then
		if style.hops > 0 then
			local rad = math.rad
			if e < style.anticipate then
				pitch = -rad(style.bow) * math.sin(e / style.anticipate * math.pi / 2)
			else
				local r = e - style.anticipate
				local per = style.hopSeconds + style.landSeconds
				local hop = math.min(style.hops - 1, math.floor(r / per))
				local u = r - hop * per
				if u < style.hopSeconds then
					local a = u / style.hopSeconds
					out.dy = style.amp * 4 * a * (1 - a)
					-- the first hop leaves from the crouch and unfolds; a later one leans and settles
					pitch = if hop == 0 then -rad(style.bow) * (1 - a) else -rad(style.bow) * 0.4 * math.sin(a * math.pi)
				else
					local a = (u - style.hopSeconds) / style.landSeconds
					pitch = -rad(style.landBow) * math.sin(a * math.pi) * (1 - a)
					pitch += rad(style.spring) * math.sin(a * TAU * 2) * (1 - a) -- the stem rings after the landing
				end
			end
		else
			local turnS = if style.turn then style.turnSeconds else 0
			local pos2, facing2 = restOf(style, cursor.index)
			if turnS > 0 then
				facing = facing + (facing2 - facing) * smooth(e / turnS)
			else
				facing = facing2
			end
			local k = math.max(0, math.min(1, (e - turnS) / style.moveSeconds))
			pos = pos + (pos2 - pos) * (0.5 - 0.5 * math.cos(k * math.pi))
			if k > 0 and k < 1 then
				local step = (e - turnS) / style.stepSeconds
				out.dy = style.bob * math.abs(math.sin(step * math.pi))
				roll = math.rad(style.sway) * math.sin(step * math.pi)
				pitch = math.rad(style.sway) * 0.3 * math.sin(step * TAU)
			end
		end
	else
		-- Still: a breath and a slow look-around, faded out into and out of an action.
		local toNext = cursor.start - t
		local sinceEnd = t - cursor.lastEnd
		local weight = smooth(math.min(toNext, sinceEnd) / 0.4)
		pitch = math.rad(style.breathe) * math.sin(t * 1.6 + phase) * weight
		roll = math.rad(style.breathe) * 0.5 * math.sin(t * 1.1 + phase * 2) * weight
		yaw = math.rad(style.idleYaw) * math.sin(t * 0.3 + phase) * weight
	end
	if style.axis == "fwd" then
		out.fwd = pos
	elseif style.axis == "side" then
		out.side = pos
	end
	out.pitch, out.roll, out.yaw = pitch, roll, yaw + facing
end

-- The hover row of a species, or nil for a ground species.
function GroundMath.HoverOf(speciesId: string): Behavior.HoverRow?
	return Behavior.grounded.hover[speciesId]
end

-- Writes a hoverer's pose: the lift (rest plus bob; never below rest - amp) and a wing or glow shimmer in roll.
function GroundMath.Hover(out: Pose, row: Behavior.HoverRow, seed: number, t: number)
	local phase = hash01(seed, 4242) * TAU
	local u = t / row.period * TAU + phase
	out.dy = row.rest + row.amp * math.sin(u)
	out.side, out.fwd, out.yaw, out.pitch = 0, 0, 0, 0
	out.roll = math.rad(2) * math.sin(u + 1) + math.rad(row.flutter) * math.sin(t * row.flutterHz * TAU + phase)
end

-- Studs a ground species' resting body is lowered into the grass (data/Behavior grounded.seat); 0 for the rest.
function GroundMath.Seat(speciesId: string): number
	return Behavior.grounded.seat[speciesId] or 0
end

-- Where a body stands on stepped ground, from the ground under its middle (`ys[1]`) and under its edges (`ys[2..]`, at `xs[i]`, `zs[i]` flat
-- from the middle). A step higher than the middle by more than `tol` counts as high. No high ray: it stands on its own column. `majority`
-- or more high edge rays (the body mostly overlaps the higher block): it stands on the higher step. Fewer: it stays on its own column and the
-- rest position is nudged `nudge` studs away from the high side, toward room. Returns the height and the nudge (flat).
function GroundMath.Stand(ys: { number }, xs: { number }, zs: { number }, tol: number, majority: number, nudge: number): (number, number, number)
	local centre = ys[1]
	local highs, hx, hz, top = 0, 0, 0, centre
	for i = 2, #ys do
		if ys[i] > centre + tol then
			highs += 1
			hx += xs[i]
			hz += zs[i]
			top = math.max(top, ys[i])
		end
	end
	if highs == 0 then
		return centre, 0, 0
	end
	if highs >= majority then
		return top, 0, 0
	end
	local len = math.sqrt(hx * hx + hz * hz)
	if len < 1e-6 then
		return centre, 0, 0
	end
	return centre, -hx / len * nudge, -hz / len * nudge
end

-- `current` moved toward `target` by at most `maxStep` (a ground that changes under a still creature never jumps).
function GroundMath.StepToward(current: number, target: number, maxStep: number): number
	local d = target - current
	if d > maxStep then
		return current + maxStep
	elseif d < -maxStep then
		return current - maxStep
	end
	return target
end

-- Whether water of this depth over the bed is too deep for a body of `bodyHeight` to stand in (deeper than `share` of its height).
function GroundMath.TooDeep(depth: number, bodyHeight: number, share: number): boolean
	return depth > bodyHeight * share
end

-- Where a body stands in water it cannot wade: its feet no lower than the point that leaves `share` of the body under the surface.
function GroundMath.SurfaceStand(bed: number, water: number, bodyHeight: number, share: number): number
	return math.max(bed, water - bodyHeight * share)
end

return GroundMath
