--!strict
-- ReplicatedStorage.Shared.CityAliveMath: the pure rules of the Neon Nexus "city comes alive" prototype (data/CityAlive). The client renderer
-- (World/CityAliveRenderer) asks these; the headless spec (tests/CityAliveMath.spec.luau) runs the same functions.

local CityAliveMath = {}

export type Progress = {
	modules: number, -- World 3 ship modules finished
	notes: number, -- World 3 Field Notes steps done
	repairs: number, -- Tinker repairs announced this session
	crew: boolean, -- the Gadget Nook has somebody seated
	gridLit: boolean?, -- the "Light Up Neon Nexus" module (data/CityAlive Score.GridModule) is finished
}

export type ScoreRules = { PerModule: number, PerNote: number, PerRepair: number, MaxRepairs: number, CrewPoints: number, GridPoints: number? }
export type StageRow = { id: string, minScore: number, note: string }

-- The progress score; negative or fractional inputs count as zero or round down.
function CityAliveMath.Score(progress: Progress, rules: ScoreRules): number
	local modules = math.max(0, math.floor(progress.modules))
	local notes = math.max(0, math.floor(progress.notes))
	local repairs = math.clamp(math.floor(progress.repairs), 0, rules.MaxRepairs)
	return modules * rules.PerModule + notes * rules.PerNote + repairs * rules.PerRepair + (if progress.crew then rules.CrewPoints else 0)
		+ (if progress.gridLit == true then (rules.GridPoints or 0) else 0)
end

-- The stage a score reaches: the highest row whose minScore it meets (0 when none). Rows must be listed in rising minScore order.
-- `holdTop` (R12): the top stage (the whole city lit) needs the "Light Up Neon Nexus" module, so a score from Field Notes alone stops one short.
function CityAliveMath.StageFor(score: number, stages: { StageRow }, holdTop: boolean?): number
	local reached = 0
	for index, row in ipairs(stages) do
		if holdTop == true and index == #stages then
			break
		end
		if score >= row.minScore then
			reached = index
		end
	end
	return reached
end

-- Field Notes steps done from the saved step index: 1-based current step, so steps done = index - 1, capped at the chain length.
function CityAliveMath.NotesDone(stepIndex: number?, chainLength: number): number
	if stepIndex == nil then
		return 0
	end
	return math.clamp(math.floor(stepIndex) - 1, 0, chainLength)
end

-- Whether an element of wake stage `wake` is awake at `stage`.
function CityAliveMath.IsAwake(wake: number, stage: number): boolean
	return stage >= wake
end

-- The stage in force: a forced stage (Studio /alive) wins when it is a whole number 0..maxStage, otherwise the progress stage.
function CityAliveMath.Effective(progressStage: number, forced: number?, maxStage: number): number
	if forced ~= nil and forced >= 0 and forced <= maxStage and forced == math.floor(forced) then
		return forced
	end
	return progressStage
end

-- R13 restoration blackout --------------------------------------------------------------------------

-- A stable number in [0, 1) from a world position and a salt: integer hash of the position rounded to a quarter stud, so it is the same
-- every session and on every machine.
function CityAliveMath.Hash(x: number, y: number, z: number, salt: number): number
	local h = (math.floor(x * 4 + 0.5) * 73856093 + math.floor(y * 4 + 0.5) * 19349663 + math.floor(z * 4 + 0.5) * 83492791 + salt * 2654435) % 4294967296
	h = bit32.bxor(h, bit32.rshift(h, 15))
	h = (h * 40503) % 4294967296
	h = bit32.bxor(h, bit32.rshift(h, 13))
	h = (h * 40503) % 4294967296
	h = bit32.bxor(h, bit32.rshift(h, 16))
	return h / 4294967296
end

-- The distance 0..1 of a point from the camp (the origin), saturating at maxDistance.
function CityAliveMath.Distance01(x: number, z: number, maxDistance: number): number
	return math.min(1, math.sqrt(x * x + z * z) / math.max(maxDistance, 1))
end

-- The order in which a part is restored: a blend of its hash and its distance from the camp (0 comes back first).
function CityAliveMath.Rank(x: number, y: number, z: number, distanceWeight: number, maxDistance: number): number
	return (1 - distanceWeight) * CityAliveMath.Hash(x, y, z, 1) + distanceWeight * CityAliveMath.Distance01(x, z, maxDistance)
end

-- Whether a part never dims (the emergency lighting): by position, independent of progress.
function CityAliveMath.IsEmergency(x: number, y: number, z: number, emergency: number): boolean
	return CityAliveMath.Hash(x, y, z, 2) < emergency
end

-- The share (0..1) of dimmable parts restored for the finished modules: the sum of their shares (capped below 1), or 1 when the grid module is done.
-- `launched` (a player who has already launched from this world) is always fully lit.
function CityAliveMath.RestoredShare(done: { [string]: boolean }, shares: { [string]: number }, gridModule: string, launched: boolean?): number
	if launched == true or done[gridModule] == true then
		return 1
	end
	local sum = 0
	for id, share in pairs(shares) do
		if done[id] == true then
			sum += share
		end
	end
	return math.clamp(sum, 0, 0.95)
end

-- Whether a part of the given rank is lit at that restored share.
function CityAliveMath.IsLit(rank: number, share: number): boolean
	return share >= 1 or rank < share
end

-- When (seconds after the sweep starts) a part of that rank's distance switches: nearest the camp first.
function CityAliveMath.SweepDelay(distance01: number, seconds: number): number
	return math.clamp(distance01, 0, 1) * seconds
end

-- T-R14-NEON ----------------------------------------------------------------------------------------

export type Pt = { x: number, z: number }

-- Flat distance from (x, z) to the segment a-b.
function CityAliveMath.SegmentDistance(x: number, z: number, a: Pt, b: Pt): number
	local dx, dz = b.x - a.x, b.z - a.z
	local lenSq = dx * dx + dz * dz
	local t = 0
	if lenSq > 0 then
		t = math.clamp(((x - a.x) * dx + (z - a.z) * dz) / lenSq, 0, 1)
	end
	local px, pz = a.x + t * dx, a.z + t * dz
	return math.sqrt((x - px) ^ 2 + (z - pz) ^ 2)
end

-- Whether (x, z) is within width/2 of any polyline (a single-point line counts as a disc).
function CityAliveMath.NearRoute(x: number, z: number, lines: { { Pt } }, width: number): boolean
	local reach = width / 2
	for _, line in ipairs(lines) do
		if #line == 1 then
			if CityAliveMath.SegmentDistance(x, z, line[1], line[1]) <= reach then
				return true
			end
		end
		for i = 1, #line - 1 do
			if CityAliveMath.SegmentDistance(x, z, line[i], line[i + 1]) <= reach then
				return true
			end
		end
	end
	return false
end

-- The modules finished at a forced step: the first `step` ids of the world's module list (clamped to 0..#ids).
function CityAliveMath.DoneForStep(ids: { string }, step: number): { [string]: boolean }
	local done: { [string]: boolean } = {}
	for i = 1, math.clamp(math.floor(step), 0, #ids) do
		done[ids[i]] = true
	end
	return done
end

-- The module ids in `now` that were not in `before`, in list order (the cue per step).
function CityAliveMath.NewlyDone(ids: { string }, before: { [string]: boolean }, now: { [string]: boolean }): { string }
	local out = {}
	for _, id in ipairs(ids) do
		if now[id] == true and before[id] ~= true then
			table.insert(out, id)
		end
	end
	return out
end

return CityAliveMath
