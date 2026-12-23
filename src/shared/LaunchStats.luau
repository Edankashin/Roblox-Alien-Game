--!strict
-- ReplicatedStorage.Shared.LaunchStats: the pure pieces of the lift-off's statistics card and its skip (headless-tested).
-- The server builds a Summary when it accepts a launch (Services/Launch) and sends it with Launched; the client checks
-- it (Clean: a remote payload is never trusted to have its shape) and draws it on the black screen under "Next stop".
-- Presentation only: nothing here grants or decides anything about the launch itself.
-- catches, perfects and playSeconds are the world's own figures (profile.worldStats, WorldStats.Pick), or the lifetime
-- totals (profile.stats) when that world has no usable record; a zero is left off the card. found/total are this world's species in the Codex, counted as the world card counts them (WorldCardMath.Counts).
-- canSkip: this is not the player's first launch, so a tap may cut the lift short (SkipAllowed).

local WorldStats = require(script.Parent.WorldStats)

local LaunchStats = {}

export type Summary = {
	catches: number,
	perfects: number,
	found: number,
	total: number,
	playSeconds: number,
	canSkip: boolean,
	scope: WorldStats.Scope, -- whose figures these are: this world's, this world's since tracking began, or all worlds (WorldStats.Pick)
}

local function whole(value: any): number
	if type(value) ~= "number" or value ~= value or value < 0 then
		return 0
	end
	return math.floor(math.min(value, 2 ^ 31))
end

-- The summary for a launch. `stats` is profile.stats; `repeatLaunch` is true when the player has launched before.
-- `worldStats` is profile.worldStats and `worldId` the world being left: the card shows that world's own figures, or
-- (an unrecorded world, or a legacy one with nothing counted yet) the lifetime totals labelled as such.
function LaunchStats.Summarise(stats: { catches: number, perfects: number, playSeconds: number }, worldStats: WorldStats.Map?, worldId: number, found: number, total: number, repeatLaunch: boolean): Summary
	local picked, figures = WorldStats.Pick(worldStats, worldId, stats)
	local scope: WorldStats.Scope = if picked == "world" then "world" elseif picked == "since" then "since" else "all"
	return {
		catches = whole(figures.catches),
		perfects = whole(figures.perfects),
		found = whole(found),
		total = whole(total),
		playSeconds = whole(figures.playSeconds),
		canSkip = repeatLaunch,
		scope = scope,
	}
end

-- A payload from the wire as a Summary, or nil when it is not a table (an older server sends none: no card, no skip).
function LaunchStats.Clean(payload: any): Summary?
	if type(payload) ~= "table" then
		return nil
	end
	local found, total = whole(payload.found), whole(payload.total)
	return {
		catches = whole(payload.catches),
		perfects = whole(payload.perfects),
		found = math.min(found, total),
		total = total,
		playSeconds = whole(payload.playSeconds),
		canSkip = payload.canSkip == true,
		scope = if payload.scope == "world" then "world" elseif payload.scope == "since" then "since" else "all",
	}
end

-- Whole hours and the minutes left over.
function LaunchStats.Duration(seconds: number): (number, number)
	local minutes = math.floor(whole(seconds) / 60)
	return math.floor(minutes / 60), minutes % 60
end

-- The card's lines, top to bottom. `formats` are the strings (two %d for Found and TimeHours, one for the rest).
-- A line with nothing to say is left off: no species row for a world with no roster, no time under a minute.
-- For the scopes "since" and "all" the keys CaughtSince, PerfectSince, TimeHoursSince, TimeMinutesSince (and the same with All)
-- are used when given, so a figure never passes for more or less than it is.
export type Formats = { Caught: string, Perfect: string, Found: string, TimeHours: string, TimeMinutes: string, [string]: string }
LaunchStats.MaxLines = 4
function LaunchStats.Lines(summary: Summary, formats: Formats): { string }
	local suffix = if summary.scope == "since" then "Since" elseif summary.scope == "all" then "All" else ""
	local function pick(key: string): string
		return formats[key .. suffix] or formats[key]
	end
	local lines = { pick("Caught"):format(summary.catches) }
	if summary.total > 0 then
		table.insert(lines, formats.Found:format(summary.found, summary.total))
	end
	if summary.perfects > 0 then
		table.insert(lines, pick("Perfect"):format(summary.perfects))
	end
	local hours, minutes = LaunchStats.Duration(summary.playSeconds)
	if hours > 0 then
		table.insert(lines, pick("TimeHours"):format(hours, minutes))
	elseif minutes > 0 then
		table.insert(lines, pick("TimeMinutes"):format(minutes))
	end
	return lines
end

-- May a tap `elapsed` seconds into the lift cut it short? Only on a repeat launch, and not in the first `minSeconds`
-- (the tap that confirmed Launch is still on its way up, and the ship should at least leave the ground).
function LaunchStats.SkipAllowed(summary: Summary?, elapsed: number, minSeconds: number): boolean
	return summary ~= nil and summary.canSkip and elapsed >= minSeconds
end

return LaunchStats
