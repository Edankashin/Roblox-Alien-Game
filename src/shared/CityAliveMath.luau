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

return CityAliveMath
