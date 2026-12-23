--!strict
-- ReplicatedStorage.Shared.LaunchStats: the pure pieces of the lift-off's statistics card and its skip (headless-tested).
-- The server builds a Summary when it accepts a launch (Services/Launch) and sends it with Launched; the client checks
-- it (Clean: a remote payload is never trusted to have its shape) and draws it on the black screen under "Next stop".
-- Presentation only: nothing here grants or decides anything about the launch itself.
-- catches, perfects and playSeconds are the player's totals so far (profile.stats; playSeconds counts active play from
-- 2026-12-22, when Services/Playtime began adding to it, so an older profile shows less and a zero is left off the
-- card). found/total are this world's species in the Codex, counted as the world card counts them (WorldCardMath.Counts).
-- canSkip: this is not the player's first launch, so a tap may cut the lift short (SkipAllowed).

local LaunchStats = {}

export type Summary = {
	catches: number,
	perfects: number,
	found: number,
	total: number,
	playSeconds: number,
	canSkip: boolean,
}

local function whole(value: any): number
	if type(value) ~= "number" or value ~= value or value < 0 then
		return 0
	end
	return math.floor(math.min(value, 2 ^ 31))
end

-- The summary for a launch. `stats` is profile.stats; `repeatLaunch` is true when the player has launched before.
function LaunchStats.Summarise(stats: { catches: number, perfects: number, playSeconds: number }, found: number, total: number, repeatLaunch: boolean): Summary
	return {
		catches = whole(stats.catches),
		perfects = whole(stats.perfects),
		found = whole(found),
		total = whole(total),
		playSeconds = whole(stats.playSeconds),
		canSkip = repeatLaunch,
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
	}
end

-- Whole hours and the minutes left over.
function LaunchStats.Duration(seconds: number): (number, number)
	local minutes = math.floor(whole(seconds) / 60)
	return math.floor(minutes / 60), minutes % 60
end

-- The card's lines, top to bottom. `formats` are the strings (two %d for Found and TimeHours, one for the rest).
-- A line with nothing to say is left off: no species row for a world with no roster, no time under a minute.
export type Formats = { Caught: string, Perfect: string, Found: string, TimeHours: string, TimeMinutes: string }
LaunchStats.MaxLines = 4
function LaunchStats.Lines(summary: Summary, formats: Formats): { string }
	local lines = { formats.Caught:format(summary.catches) }
	if summary.total > 0 then
		table.insert(lines, formats.Found:format(summary.found, summary.total))
	end
	if summary.perfects > 0 then
		table.insert(lines, formats.Perfect:format(summary.perfects))
	end
	local hours, minutes = LaunchStats.Duration(summary.playSeconds)
	if hours > 0 then
		table.insert(lines, formats.TimeHours:format(hours, minutes))
	elseif minutes > 0 then
		table.insert(lines, formats.TimeMinutes:format(minutes))
	end
	return lines
end

-- May a tap `elapsed` seconds into the lift cut it short? Only on a repeat launch, and not in the first `minSeconds`
-- (the tap that confirmed Launch is still on its way up, and the ship should at least leave the ground).
function LaunchStats.SkipAllowed(summary: Summary?, elapsed: number, minSeconds: number): boolean
	return summary ~= nil and summary.canSkip and elapsed >= minSeconds
end

return LaunchStats
