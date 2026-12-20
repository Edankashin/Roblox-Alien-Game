--!strict
-- ReplicatedStorage.Shared.TinkerMath: the pure rules of World 3's Tinker job and Dot's introduction (data/Tinker). The server (Services/Tinker)
-- decides with these; the headless spec (tests/TinkerMath.spec.luau) runs the same functions.

local TinkerMath = {}

-- Advances a work cycle: `progress` is the seconds of speed-1 work already banked toward the next cycle, `dt` the real seconds since the last
-- step, `speed` the station's summed work speed (0 with nobody seated), `cycleSeconds` the seconds one repair takes at speed 1. dt is clamped
-- to [0, maxStep] first (a stalled server or a bad clock never fires a burst). Returns the new progress (always under cycleSeconds) and the
-- cycles finished, at most `maxCycles`; work beyond the cap is dropped, not banked, so an event is always a real recent minute of work.
function TinkerMath.Advance(progress: number, dt: number, speed: number, cycleSeconds: number, maxStep: number, maxCycles: number): (number, number)
	if cycleSeconds <= 0 or speed <= 0 then
		return math.max(0, progress), 0
	end
	local step = math.clamp(dt, 0, maxStep)
	local total = math.max(0, progress) + step * speed
	local cycles = math.min(math.floor(total / cycleSeconds), maxCycles)
	local rest = total - math.floor(total / cycleSeconds) * cycleSeconds
	return rest, cycles
end

-- The slot positions of a Gadget Nook: the station's centre plus its slot direction times the first-slot offset and the spacing. Flat x, z.
function TinkerMath.SlotPoint(stationX: number, stationZ: number, dirX: number, dirZ: number, firstOffset: number, spacing: number, slot: number): (number, number)
	local along = firstOffset + (slot - 1) * spacing
	return stationX + dirX * along, stationZ + dirZ * along
end

export type IntroInput = {
	codexHasSpecies: boolean, -- the player already caught the species
	spawnActive: boolean, -- a reserved one is out for them (or about to hop in)
	distance: number?, -- flat studs from the player's root to the light; nil without a character
	radius: number,
	sinceLeft: number?, -- seconds since a reserved one left uncaught; nil when none did
	retrySeconds: number,
}

-- Whether Dot's hop should start now: not caught yet, none out, the player near the light, and not just after one that left.
function TinkerMath.ShouldHop(input: IntroInput): boolean
	if input.codexHasSpecies or input.spawnActive then
		return false
	end
	local distance = input.distance
	if distance == nil or distance > input.radius then
		return false
	end
	if input.sinceLeft ~= nil and input.sinceLeft < input.retrySeconds then
		return false
	end
	return true
end

-- How many signs are lit `elapsed` seconds after a repair started: one more every stepSeconds, all of them until litSeconds after the last
-- one, then none (they go dark together). 0 before the first step.
function TinkerMath.SignsLit(elapsed: number, count: number, stepSeconds: number, litSeconds: number): number
	if elapsed < 0 then
		return 0
	end
	local lighting = math.min(count, math.floor(elapsed / stepSeconds) + 1)
	if elapsed >= (count - 1) * stepSeconds + litSeconds then
		return 0
	end
	return lighting
end

-- A point on the hop arc: `t` (0..1) along the straight line from a to b, lifted by a parabola that is `height` at the middle.
function TinkerMath.HopPoint(ax: number, ay: number, az: number, bx: number, by: number, bz: number, height: number, t: number): (number, number, number)
	local u = math.clamp(t, 0, 1)
	local lift = 4 * height * u * (1 - u)
	return ax + (bx - ax) * u, ay + (by - ay) * u + lift, az + (bz - az) * u
end

return TinkerMath
