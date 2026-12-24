--!strict
-- ReplicatedStorage.Shared.GreetMath: the pure decisions behind the first Moop's charm (Round 16; numbers in data/Greet; headless-tested).
-- Notice: Step(state, distance, now) answers "Notice" the moment a player comes inside NoticeStuds, "Settle" once they are past
-- SettleStuds, nil otherwise; after a Settle it greets again only ForgetSeconds later. Idle: IdleDue answers the next idle beat's state when it
-- is time (the player in range, no beat too soon after a notice), nil otherwise. Within is the hysteresis the marker hand-over uses.
-- All times are the caller's clock; no Roblox types.

local Data = require(script.Parent.data.Greet)

local GreetMath = {}

export type State = {
	inside: boolean, -- noticed and not yet settled
	settledAt: number?, -- when it last settled (nil: never greeted)
	noticedAt: number?, -- when it last noticed
	nextIdleAt: number?, -- when the next idle beat is due (nil: not scheduled, the player is out of range)
	idleIndex: number, -- beats played so far
	seed: number, -- 0..1, varies the gap between beats per alien
}

function GreetMath.New(seed: number): State
	return { inside = false, settledAt = nil, noticedAt = nil, nextIdleAt = nil, idleIndex = 0, seed = math.clamp(seed, 0, 1) }
end

-- A boolean with a gap between its two thresholds: on when `distance` is within `enter`, off again beyond `exit`, otherwise `previous`.
function GreetMath.Within(previous: boolean, distance: number, enter: number, exit: number): boolean
	if distance <= enter then
		return true
	elseif distance > exit then
		return false
	end
	return previous
end

-- "Notice", "Settle" or nil for a player `distance` studs away at time `now`.
function GreetMath.Step(state: State, distance: number, now: number): string?
	local cfg = Data.Notice
	if state.inside then
		if distance > cfg.SettleStuds then
			state.inside = false
			state.settledAt = now
			return "Settle"
		end
		return nil
	end
	if distance <= cfg.NoticeStuds then
		local settled = state.settledAt
		if settled ~= nil and now - settled < cfg.ForgetSeconds then
			return nil
		end
		state.inside = true
		state.noticedAt = now
		return "Notice"
	end
	return nil
end

-- The gap before beat `index` (1-based): between the two EverySeconds, varied by the alien's seed and the beat's number.
function GreetMath.Gap(seed: number, index: number): number
	local every = Data.Idle.EverySeconds
	local mix = (seed * 7.13 + index * 0.618034) % 1
	return every[1] + (every[2] - every[1]) * mix
end

-- The state of the idle beat that is due at `now`, or nil. Schedules the first beat on entering the radius and clears the schedule on
-- leaving it (so a far alien costs nothing and a returning player gets a fresh beat soon).
function GreetMath.IdleDue(state: State, distance: number, now: number): string?
	local cfg = Data.Idle
	if distance > cfg.RadiusStuds then
		state.nextIdleAt = nil
		return nil
	end
	local due = state.nextIdleAt
	if due == nil then
		state.nextIdleAt = now + cfg.FirstSeconds
		return nil
	end
	if now < due then
		return nil
	end
	local noticed = state.noticedAt
	if noticed ~= nil and now - noticed < cfg.QuietAfterNoticeSeconds then
		state.nextIdleAt = noticed + cfg.QuietAfterNoticeSeconds
		return nil
	end
	state.idleIndex += 1
	state.nextIdleAt = now + GreetMath.Gap(state.seed, state.idleIndex)
	return cfg.States[(state.idleIndex - 1) % #cfg.States + 1]
end

return GreetMath
