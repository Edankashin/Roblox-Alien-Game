--!strict
-- ReplicatedStorage.Shared.AlienStateMath: the pure decisions behind the per-alien presentation states (data/AlienStates; headless-tested).
-- New(family) is one alien's state machine: Request asks for a state (taken when its priority is at least the current one's), a one-shot
-- runs its seconds and returns to its `returns` state ("Previous": the loop it interrupted), Cancel goes back to Idle, Markers answers the
-- named beats crossed since the last call, Overlay is the root-motion offset of a state at a point in its cycle. All times are the
-- caller's clock (os.clock()). No Roblox types.

local Data = require(script.Parent.data.AlienStates)

local AlienStateMath = {}

export type Offset = { dy: number, squash: number, pitch: number, roll: number, yaw: number }
export type Machine = {
	Request: (state: string, now: number) -> boolean,
	Current: (now: number) -> (string, number),
	Cancel: (now: number) -> (),
	Markers: (now: number) -> { string },
}

local MAX_PER_CALL = 8 -- cycles a marker may fire for in one call (a long gap does not flood)

function AlienStateMath.IsState(state: string): boolean
	return Data.States[state] ~= nil
end

-- The overlay of `state` at `t01` of its cycle for `family`. `out` (optional) is filled and returned, so a caller can reuse one table.
function AlienStateMath.Overlay(state: string, t01: number, family: string, out: Offset?): Offset
	local result: Offset = out or { dy = 0, squash = 0, pitch = 0, roll = 0, yaw = 0 }
	result.dy, result.squash, result.pitch, result.roll, result.yaw = 0, 0, 0, 0, 0
	local row = Data.States[state]
	local params = Data.Overlay[family] and Data.Overlay[family][state]
	if not row or not params then
		return result
	end
	local t = math.clamp(t01, 0, 1)
	local env = if row.loop then 1 else math.sin(math.pi * t)
	local wave = math.sin(2 * math.pi * params.cycles * t)
	local half = math.sin(math.pi * params.cycles * t)
	local lift = if row.bounce then math.abs(half) else wave
	result.dy = params.dy * lift * env
	result.squash = params.squash * wave * env
	result.pitch = params.pitch * wave * env
	result.roll = params.roll * half * env
	result.yaw = params.yaw * wave * env
	return result
end

function AlienStateMath.New(family: string): Machine
	local state = "Idle"
	local since = 0
	local resume = "Idle" -- the loop a "Previous" one-shot returns to
	local passed = -1e-9 -- cycles of the current segment already reported by Markers
	local pending: { string } = {}

	local function cyclesOf(now: number): number
		local row = Data.States[state]
		local c = (now - since) / row.seconds
		if not row.loop and c > 1 then
			c = 1
		end
		return c
	end

	-- queues the markers of the current segment crossed up to `now`
	local function collect(now: number)
		local row = Data.States[state]
		local c = cyclesOf(now)
		if c > passed then
			for _, marker in ipairs(row.markers) do
				local first = math.max(0, math.floor(passed - marker.at) + 1)
				local last = math.floor(c - marker.at)
				if not row.loop then
					last = math.min(last, 0)
				end
				last = math.min(last, first + MAX_PER_CALL - 1)
				for _ = first, last do
					table.insert(pending, marker.name)
				end
			end
			passed = c
		end
	end

	local function enter(next: string, at: number)
		state = next
		since = at
		passed = -1e-9
	end

	-- a finished one-shot hands over to its return state, at the moment it ended
	local function advance(now: number)
		while true do
			local row = Data.States[state]
			if row.loop or now - since < row.seconds then
				return
			end
			collect(now)
			local back = row.returns
			if back == Data.ResumeToken then
				back = resume
			end
			enter(back, since + row.seconds)
		end
	end

	local machine = {} :: Machine

	function machine.Request(want: string, now: number): boolean
		local wanted = Data.States[want]
		if not wanted then
			return false
		end
		advance(now)
		local row = Data.States[state]
		if wanted.priority < row.priority then
			return false
		end
		if want == state and row.loop then
			return true -- already in it; the loop is not restarted
		end
		collect(now)
		if row.loop then
			resume = state
		end
		enter(want, now)
		return true
	end

	function machine.Current(now: number): (string, number)
		advance(now)
		local row = Data.States[state]
		local c = (now - since) / row.seconds
		local t = if row.loop then c - math.floor(c) else math.min(c, 1)
		return state, math.max(t, 0)
	end

	function machine.Cancel(now: number)
		advance(now)
		collect(now)
		resume = "Idle"
		enter("Idle", now)
	end

	function machine.Markers(now: number): { string }
		advance(now)
		collect(now)
		local out = pending
		pending = {}
		return out
	end

	-- the family is kept for callers that read it back with the machine
	assert(Data.Overlay[family] ~= nil or family == "", "AlienStateMath.New: unknown family " .. tostring(family))
	return machine
end

return AlienStateMath
