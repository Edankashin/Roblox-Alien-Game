--!strict
-- ReplicatedStorage.Shared.SoundPolicy: the rules for when a cue (data/SoundCues) may sound, as pure functions of a state table, the
-- clock and a random number in [0,1) passed in, so the headless specs drive them. Request decides and records in one step:
--   gap     the same cue started less than its minimum interval ago (no machine-gun repeats)
--   cap     MaxOneShots cues are already sounding and this one is below ProtectPriority
--   ducked  a big moment is on and this cue is below DropBelow (it plays at the duck level, or not at all)
-- A cue that plays gets a gain (the duck level, 1 otherwise), a speed multiplier (random pitch variation) and starts a duck if it
-- carries one. Gains scales one cue's layer volumes so they never add past the master ceiling.

local SoundCues = require(script.Parent.data.SoundCues)

export type Active = { endAt: number, priority: number }
export type State = { lastStart: { [string]: number }, active: { Active }, duckUntil: number, duckLevel: number }
export type Decision = { play: boolean, reason: string, gain: number, speed: number }

local SoundPolicy = {}

function SoundPolicy.NewState(): State
	return { lastStart = {}, active = {}, duckUntil = 0, duckLevel = 1 }
end

-- Layer volumes scaled together so their sum stays within `ceiling` (unchanged when already under it).
function SoundPolicy.Gains(layers: { SoundCues.Layer }, ceiling: number): { number }
	local total = 0
	for _, layer in layers do
		total += layer.volume
	end
	local scale = if total > ceiling and total > 0 then ceiling / total else 1
	local out: { number } = {}
	for index, layer in layers do
		out[index] = layer.volume * scale
	end
	return out
end

function SoundPolicy.DuckLevel(state: State, now: number): number
	return if now < state.duckUntil then state.duckLevel else 1
end

local function prune(state: State, now: number)
	local kept: { Active } = {}
	for _, entry in state.active do
		if entry.endAt > now then
			table.insert(kept, entry)
		end
	end
	state.active = kept
end

function SoundPolicy.ActiveCount(state: State, now: number): number
	prune(state, now)
	return #state.active
end

function SoundPolicy.Request(state: State, key: string, cue: SoundCues.Cue, policy: typeof(SoundCues.Policy), now: number, rand: number): Decision
	local gap = cue.minGap or policy.DefaultGap
	local last = state.lastStart[key]
	if last ~= nil and now - last < gap then
		return { play = false, reason = "gap", gain = 0, speed = 1 }
	end
	prune(state, now)
	if #state.active >= policy.MaxOneShots and cue.priority < policy.ProtectPriority then
		return { play = false, reason = "cap", gain = 0, speed = 1 }
	end
	local gain = 1
	if now < state.duckUntil and cue.priority < policy.DuckBelow then
		if cue.priority < policy.DropBelow then
			return { play = false, reason = "ducked", gain = 0, speed = 1 }
		end
		gain = state.duckLevel
	end
	local jitter = cue.pitchJitter or 0
	local speed = 1 + (math.clamp(rand, 0, 1) * 2 - 1) * jitter
	state.lastStart[key] = now
	table.insert(state.active, { endAt = now + cue.length, priority = cue.priority })
	local duck = cue.duck
	if duck then
		state.duckLevel = if now < state.duckUntil then math.min(state.duckLevel, duck.level) else duck.level
		state.duckUntil = math.max(state.duckUntil, now + duck.seconds)
	end
	return { play = true, reason = "ok", gain = gain, speed = speed }
end

-- The asset id for a Sounds path ("CatchHit", "Reveal.Legendary"); "" when the path names nothing.
function SoundPolicy.ResolveId(sounds: any, path: string): string
	local node: any = sounds
	for part in string.gmatch(path, "[^%.]+") do
		if type(node) ~= "table" then
			return ""
		end
		node = node[part]
	end
	return if type(node) == "string" then node else ""
end

return SoundPolicy
