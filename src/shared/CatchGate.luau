--!strict
-- ReplicatedStorage.Shared.CatchGate: the pure decisions behind the Round 18 deliberate catch (Flags.Round18), headless-testable.
--  * Press gate (client): a key counts as a fresh press only if it went DOWN after the gate was last armed. Arm it with the keys
--    held at the moment something changed (a target became eligible, a panel closed, a reveal ended, an encounter ended); a held key
--    stays blocked until it is released.
--  * Re-engage (server): what to do when a player starts an encounter on an alien they left a moment ago.
--  * Window: the milliseconds the ticker spends inside a zone on one pass.

local CatchGate = {}

export type Gate = { held: { [string]: boolean }, blocked: { [string]: boolean } }

function CatchGate.new(): Gate
	return { held = {}, blocked = {} }
end

-- Something changed: every key down right now is blocked until it is released and pressed again.
function CatchGate.Arm(gate: Gate)
	for key, down in pairs(gate.held) do
		if down then
			gate.blocked[key] = true
		end
	end
end

-- A key went down (call for every down edge). Answers whether it is a fresh press that may act.
function CatchGate.Down(gate: Gate, key: string): boolean
	local wasHeld = gate.held[key] == true
	gate.held[key] = true
	if wasHeld then
		return false -- a repeat of a key that never came up
	end
	gate.blocked[key] = nil -- a real new down edge: whatever was blocked was blocked by an older press
	return true
end

-- A key came up.
function CatchGate.Up(gate: Gate, key: string)
	gate.held[key] = nil
	gate.blocked[key] = nil
end

-- Whether a press the gate accepted may start an encounter, and why not.
function CatchGate.PressVerdict(fresh: boolean, hasTarget: boolean, panelOpen: boolean): (boolean, string?)
	if panelOpen then
		return false, "panel open"
	end
	if not fresh then
		return false, "held"
	end
	if not hasTarget then
		return false, "no target"
	end
	return true, nil
end

-- Whether a key that is already down (seen by polling, not by an edge) may act: only if not blocked.
function CatchGate.MayAct(gate: Gate, key: string): boolean
	return gate.blocked[key] ~= true
end

export type Memory = { lockUntil: number, forgetAt: number }

-- Starting an encounter on an alien the player left: "Fresh" (nothing remembered or the memory expired), "Locked" (inside the short
-- lock) or "Resume" (the remembered roll and progress apply).
function CatchGate.Reengage(memory: Memory?, now: number): string
	if memory == nil or now >= memory.forgetAt then
		return "Fresh"
	end
	if now < memory.lockUntil then
		return "Locked"
	end
	return "Resume"
end

-- A cancel names the encounter it means with the token it saw; no token (an older client) cancels whatever is open.
function CatchGate.CancelMatches(openToken: string?, givenToken: any): boolean
	if openToken == nil then
		return false
	end
	if type(givenToken) ~= "string" then
		return true
	end
	return givenToken == openToken
end

-- Seconds the ticker spends inside a zone of `width` (a fraction of the bar) per pass. A pass is half a cycle, 1 / (2 * speed)
-- seconds end to end, so the window is width / (2 * speed) seconds, returned in milliseconds.
function CatchGate.WindowMs(width: number, speed: number): number
	if speed <= 0 then
		return math.huge
	end
	return width / (2 * speed) * 1000
end

return CatchGate
