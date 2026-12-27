--!strict
-- ReplicatedStorage.Shared.OnboardingMath: the pure decisions of the Round 19B onboarding (Flags.Round19B). No Roblox services, no profile
-- writes: Services/Tutorial and UI/TutorialHint call these and tests/OnboardingMath.spec proves them. Numbers come from data/Onboarding.
local TutorialData = require(script.Parent.data.Tutorial)

local OnboardingMath = {}

export type Step = TutorialData.Step
export type Event = { kind: string, species: string?, material: string?, moduleId: string? }
export type State = { step: number, counter: number }
export type Config = { FirstRecruitSteps: { [string]: boolean } }

-- Whether `event` meets a step's trigger. With the flag on, a catchSpecies trigger of a first-recruit step is met by a catch of ANY species
-- (the Moop-only predicate of Round 19A); every other trigger reads as before. A missed catch or an exit is not a catch event.
function OnboardingMath.Matches(step: Step, event: Event, flagOn: boolean, config: Config): boolean
	local trigger = step.trigger
	local kind = event.kind
	if trigger.kind == "catchSpecies" then
		if kind ~= "catch" then
			return false
		end
		if flagOn and config.FirstRecruitSteps[step.id] == true then
			return true
		end
		return trigger.species == event.species
	elseif trigger.kind == "catchCount" then
		return kind == "catch"
	elseif trigger.kind == "collect" then
		return kind == "collect" and trigger.material == event.material
	elseif trigger.kind == "moduleStarted" then
		return kind == "moduleStarted" and trigger.moduleId == event.moduleId
	elseif trigger.kind == "moduleComplete" then
		return kind == "moduleComplete" and trigger.moduleId == event.moduleId
	end
	return false
end

-- One event applied to the saved progress: returns the new progress and whether the step advanced. The same catch can never advance twice:
-- the step moves on at once, and the next step's trigger is another kind or needs another catch.
function OnboardingMath.Apply(steps: { Step }, state: State, event: Event, flagOn: boolean, config: Config): (State, boolean)
	local step = steps[state.step]
	if step == nil or not OnboardingMath.Matches(step, event, flagOn, config) then
		return { step = state.step, counter = state.counter }, false
	end
	local counter = state.counter + 1
	if counter >= (step.trigger.count or 1) then
		return { step = state.step + 1, counter = 0 }, true
	end
	return { step = state.step, counter = counter }, false
end

-- The species the player's reserved trainee should be after a rejoin at `state` (nil when the step has none): the same as before the leave.
function OnboardingMath.TraineeSpecies(steps: { Step }, state: State): string?
	local step = steps[state.step]
	return if step and step.spawn then step.spawn.species else nil
end

-- The objective's guidance. `target` is the alien the Catch prompt names right now (in reach), nil when none is. Out of reach of every
-- eligible alien the goal suggests the starter species by the wreck; in reach it names the ACTUAL target and the device action. The goal text,
-- the pointer label and the highlight all take `name`, so they cannot disagree. kind: "Touch", "Gamepad" or "KeyboardAndMouse".
export type Guidance = { mode: string, name: string, textKey: string, action: string? }
function OnboardingMath.Guidance(targetName: string?, starterName: string, inputKind: string, hints: { [string]: string }): Guidance
	if targetName == nil or targetName == "" then
		return { mode = "far", name = starterName, textKey = "ONB_GOAL_FAR", action = nil }
	end
	local action = hints[inputKind]
	if action == nil then
		return { mode = "near", name = targetName, textKey = "ONB_GOAL_TOUCH", action = nil }
	end
	return { mode = "near", name = targetName, textKey = "ONB_GOAL_KEY", action = action }
end

-- Whether a species can work the starter station: "starter" when its jobs include it, else "other" with the job it does work (best first).
export type Crew = { fit: string, job: string }
function OnboardingMath.CrewNote(jobs: { string }, starterJob: string): Crew
	for _, job in ipairs(jobs) do
		if job == starterJob then
			return { fit = "starter", job = job }
		end
	end
	return { fit = "other", job = jobs[1] or starterJob }
end

-- The "joined" beat is true only for the first real recruit: the profile held no alien before this catch.
function OnboardingMath.IsFirstRecruit(aliensBefore: number): boolean
	return aliensBefore <= 0
end

-- The first real payout: the Scrap the crew just paid (positive), apart from the catch award. nil when nothing was paid.
function OnboardingMath.PayoutDelta(before: number, after: number): number?
	local delta = after - before
	return if delta > 0 then delta else nil
end

-- The premise lines, the same for a player who watched the arrival and one who skipped it: [1] then [2], each a {key, args}.
export type Line = { key: string, a: any?, b: any? }
function OnboardingMath.Premise(keys: { string }, worldName: string, parts: number, nextName: string): { Line }
	return { { key = keys[1], a = worldName }, { key = keys[2], a = parts, b = nextName } }
end

-- The premise sentence `index` as text: strings come from strings/en (the caller passes the table), the world names from data/Worlds, the part
-- count from the world's ship modules. The short name key is "<prefix><worldId>" ("Verdant"), else the world's own name.
function OnboardingMath.PremiseText(index: number, strings: { [string]: any }, keys: { string }, shortPrefix: string, worldId: number, parts: number, worlds: { [number]: { name: string } }): string
	local own = worlds[worldId]
	local short = strings[shortPrefix .. tostring(worldId)] or (if own then own.name else "")
	local nextWorld = worlds[worldId + 1]
	local nextName = if nextWorld then nextWorld.name else short
	local lines = OnboardingMath.Premise(keys, short, parts, nextName)
	local line = lines[math.clamp(index, 1, #lines)]
	local template = strings[line.key] :: string
	if line.b ~= nil then
		return template:format(line.a, line.b)
	end
	return template:format(line.a)
end

-- Which premise line shows `elapsed` seconds into the premise window (1-based; the last line holds until the window ends).
function OnboardingMath.PremiseIndex(elapsed: number, lineSeconds: number, count: number): number
	return math.clamp(math.floor(math.max(elapsed, 0) / math.max(lineSeconds, 0.01)) + 1, 1, count)
end

-- The clue shows from its step on while the stamp is not held and the ship is not finished.
function OnboardingMath.ClueVisible(step: number, fromStep: number, stamped: boolean, partsDone: number, partsTotal: number): boolean
	return step >= fromStep and not stamped and partsDone < partsTotal
end

-- True when a player at (x, z) stands inside the habitat circle and has no stamp yet (the server records it once).
function OnboardingMath.StampDue(stamped: boolean, x: number, z: number, cx: number, cz: number, radius: number): boolean
	if stamped then
		return false
	end
	local dx, dz = x - cx, z - cz
	return dx * dx + dz * dz <= radius * radius
end

return OnboardingMath
