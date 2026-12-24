--!strict
-- Pure helpers for the analytics service (server/Services/Analytics), kept in Shared so the headless specs can run them
-- (tests/AnalyticsMath.spec.luau). No Roblox services, no side effects.

local AnalyticsMath = {}

export type Mode = "off" | "qa" | "print" | "send"

local DAY = 86400

-- What the service does with an event. A QA build (Workspace attribute QaBuild) never sends, in or out of Studio, so test
-- activity can not reach the production charts; it prints a tagged line instead. Off beats everything else.
function AnalyticsMath.Mode(enabled: boolean, isStudio: boolean, studioSends: boolean, isQa: boolean): Mode
	if not enabled then
		return "off"
	end
	if isQa then
		return "qa"
	end
	if isStudio and not studioSends then
		return "print"
	end
	return "send"
end

-- True the first time `key` is seen in `seen` (and records it); false afterwards. Used for once-per-player-per-session steps.
function AnalyticsMath.Once(seen: { [string]: boolean }, key: string): boolean
	if seen[key] then
		return false
	end
	seen[key] = true
	return true
end

-- The 1-based position of `step` in `steps` (nil when it is not a step).
function AnalyticsMath.StepIndex(steps: { string }, step: string): number?
	return table.find(steps, step)
end

-- The funnel session id: one per player per join, so the Creator Hub funnel counts each session once.
function AnalyticsMath.SessionId(userId: number, joinedAt: number): string
	return tostring(userId) .. "-" .. tostring(joinedAt)
end

export type Visit = { kind: string, daysSinceLast: number, cohort: string }

-- How a join relates to the profile's history: firstSeen and lastSeen are the saved timestamps as loaded (lastSeen 0 = never
-- saved before), now is os.time(). Cohort buckets the days since the first session: D0 (the first day), D1, D2_6, D7_13, D14.
function AnalyticsMath.Visit(firstSeen: number, lastSeen: number, now: number): Visit
	local sinceFirst = if firstSeen > 0 then math.max(0, math.floor((now - firstSeen) / DAY)) else 0
	local cohort = "D0"
	if sinceFirst >= 14 then
		cohort = "D14"
	elseif sinceFirst >= 7 then
		cohort = "D7_13"
	elseif sinceFirst >= 2 then
		cohort = "D2_6"
	elseif sinceFirst == 1 then
		cohort = "D1"
	end
	if lastSeen <= 0 then
		return { kind = "new", daysSinceLast = 0, cohort = "D0" }
	end
	return { kind = "return", daysSinceLast = math.max(0, math.floor((now - lastSeen) / DAY)), cohort = cohort }
end

-- Whether a position change counts as the first interaction: the distance moved from where the player first stood is at least `studs`.
function AnalyticsMath.Moved(distance: number, studs: number): boolean
	return distance >= studs
end

return AnalyticsMath
