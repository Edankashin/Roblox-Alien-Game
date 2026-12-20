--!strict
-- Shared/MoveMath: the pure decision behind server/MoveGuard. Given where a character was and where it is now, with the time between,
-- it spends a token bucket of "legitimate travel" (top speed x elapsed time, topped up to SlackSeconds of top speed) and says whether
-- the move was a jump: one the allowed speed cannot explain. Horizontal and vertical travel have their own buckets. A bucket (not a
-- plain distance <= speed x dt test) is what catches repeated small hops above top speed: each hop drains the bucket and the next
-- sample finds it empty, while a lag spike that delivers a short burst of real movement still fits inside the slack.
local MoveMath = {}

export type Limits = {
	maxHorizontal: number, -- studs per second
	maxRise: number,
	maxFall: number,
	slackSeconds: number,
	fixedSlackStuds: number,
}

export type State = {
	x: number,
	y: number,
	z: number,
	t: number,
	hBudget: number, -- studs of horizontal travel still allowed
	vBudget: number,
	allowUntil: number, -- no flag before this time
}

export type Speeds = {
	baseWalk: number, -- Gear.BaseWalkSpeed
	gearMultipliers: { number }, -- every gear row's speedMultiplier
	mountMultipliers: { number }, -- every mount's speed multiplier x its traversal speedScale
	buffMultiplier: number, -- 1 + the best speed power-up's bonus
	trainSpeed: number, -- the hover train's cruise speed, 0 where none
	glideSpeed: number,
	headroom: number,
}

-- The fastest horizontal speed a legitimate character can hold: walking at base x the best multiplier x the best buff (plus a hover
-- train deck under the feet), or a glide, whichever is larger, times headroom.
function MoveMath.MaxHorizontal(s: Speeds): number
	local best = 1
	for _, m in ipairs(s.gearMultipliers) do
		best = math.max(best, m)
	end
	for _, m in ipairs(s.mountMultipliers) do
		best = math.max(best, m)
	end
	local walk = s.baseWalk * best * math.max(1, s.buffMultiplier) + s.trainSpeed
	return math.max(walk, s.glideSpeed) * s.headroom
end

function MoveMath.NewState(x: number, y: number, z: number, t: number, limits: Limits): State
	return {
		x = x, y = y, z = z, t = t,
		hBudget = limits.maxHorizontal * limits.slackSeconds + limits.fixedSlackStuds,
		vBudget = limits.maxRise * limits.slackSeconds + limits.fixedSlackStuds, -- only rises are judged (Step)
		allowUntil = t,
	}
end

-- A server-made move (respawn, teleport) is coming: nothing flags until t + seconds, and the position tracking restarts at the
-- first sample after that.
function MoveMath.Allow(state: State, t: number, seconds: number)
	state.allowUntil = math.max(state.allowUntil, t + seconds)
end

-- Judges the move from the state's last sample to (x, y, z) at time t and records the new sample. Returns (jumped, excessStuds):
-- the studs by which the move beat the bucket. After a flag the buckets restart full from the new position so one teleport is one flag.
function MoveMath.Step(state: State, x: number, y: number, z: number, t: number, limits: Limits): (boolean, number)
	local dt = math.max(0, t - state.t)
	local dx, dz = x - state.x, z - state.z
	local horizontal = math.sqrt(dx * dx + dz * dz)
	local dy = y - state.y
	local full = MoveMath.NewState(x, y, z, t, limits)
	if t < state.allowUntil then
		full.allowUntil = state.allowUntil
		state.x, state.y, state.z, state.t = x, y, z, t
		state.hBudget, state.vBudget, state.allowUntil = full.hBudget, full.vBudget, full.allowUntil
		return false, 0
	end
	local hCap = limits.maxHorizontal * math.max(limits.slackSeconds, dt) + limits.fixedSlackStuds
	local vCap = limits.maxRise * math.max(limits.slackSeconds, dt) + limits.fixedSlackStuds
	local hBudget = math.min(state.hBudget + limits.maxHorizontal * dt, hCap)
	local vBudget = math.min(state.vBudget + limits.maxRise * dt, vCap)
	local hLeft = hBudget - horizontal
	-- A drop is never judged (review R5): Roblox has no air drag, so a long legitimate fall passes any fixed fall speed,
	-- and moving down gains an exploiter nothing the horizontal check does not already catch. Only rises spend the budget.
	local vLeft = if dy < 0 then vBudget else vBudget - dy
	state.x, state.y, state.z, state.t = x, y, z, t
	if hLeft < 0 or vLeft < 0 then
		state.hBudget, state.vBudget = full.hBudget, full.vBudget
		return true, math.max(-hLeft, -vLeft, 0)
	end
	state.hBudget, state.vBudget = hLeft, vLeft
	return false, 0
end

-- How long position actions are refused after a flag (review R6). A flag that beat the bucket by less than `softExcess` studs is the
-- shape of a lag burst on a phone (the bucket holds about a second of top speed; a longer stall that then delivers its real
-- movement at once overshoots it by a few tens of studs), so the first such flag costs only `softSeconds`. A big overshoot (a
-- teleport), or any flag within `escalateWindow` seconds of the last one (a hopper), costs the full `hardSeconds`. A "two flags
-- before refusing" rule would let every exploiter teleport once for free and act in the same frame, so the grading is by size.
function MoveMath.RefuseSeconds(excess: number, secondsSinceLastFlag: number?, softExcess: number, softSeconds: number, hardSeconds: number, escalateWindow: number): number
	if excess >= softExcess then
		return hardSeconds
	end
	if secondsSinceLastFlag ~= nil and secondsSinceLastFlag <= escalateWindow then
		return hardSeconds
	end
	return math.min(softSeconds, hardSeconds)
end

return MoveMath
