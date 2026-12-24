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

-- A species the card names as the world's best catch: its display name and tier id (data/Tiers).
export type Rarest = { name: string, tier: string }
export type SpeciesRow = { id: string, name: string, tier: string, world: number }

export type Summary = {
	catches: number,
	perfects: number,
	found: number,
	total: number,
	playSeconds: number,
	canSkip: boolean,
	scope: WorldStats.Scope, -- whose figures these are: this world's, this world's since tracking began, or all worlds (WorldStats.Pick)
	rarest: Rarest?, -- Round 16: the rarest species the player has in this world's Codex (LaunchStats.Rarest); nil when none or an older server
}

local function shortText(value: any): string?
	if type(value) ~= "string" or value == "" then
		return nil
	end
	return string.sub(value, 1, 32)
end

local function whole(value: any): number
	if type(value) ~= "number" or value ~= value or value < 0 then
		return 0
	end
	return math.floor(math.min(value, 2 ^ 31))
end

-- The summary for a launch. `stats` is profile.stats; `repeatLaunch` is true when the player has launched before.
-- `worldStats` is profile.worldStats and `worldId` the world being left: the card shows that world's own figures, or
-- (an unrecorded world, or a legacy one with nothing counted yet) the lifetime totals labelled as such.
function LaunchStats.Summarise(stats: { catches: number, perfects: number, playSeconds: number }, worldStats: WorldStats.Map?, worldId: number, found: number, total: number, repeatLaunch: boolean, rarest: Rarest?): Summary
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
		rarest = rarest,
	}
end

-- The rarest species of `worldId` that the Codex holds (round 16 recap): highest tier on `tierOrder` (data/Tiers Order, Common
-- first), the first in the list on a tie. A Secret is left out (its surprise stays hidden on the card too). Nil when none is caught.
function LaunchStats.Rarest(worldId: number, species: { SpeciesRow }, codex: { [string]: any }, tierOrder: { string }): Rarest?
	local best: SpeciesRow? = nil
	local bestRank = 0
	for _, def in ipairs(species) do
		if def.world == worldId and codex[def.id] ~= nil and def.tier ~= "Secret" then
			local rank = table.find(tierOrder, def.tier) or 0
			if rank > bestRank then
				best, bestRank = def, rank
			end
		end
	end
	if best == nil then
		return nil
	end
	return { name = best.name, tier = best.tier }
end

-- A payload from the wire as a Summary, or nil when it is not a table (an older server sends none: no card, no skip).
function LaunchStats.Clean(payload: any): Summary?
	if type(payload) ~= "table" then
		return nil
	end
	local found, total = whole(payload.found), whole(payload.total)
	local rarest: Rarest? = nil
	if type(payload.rarest) == "table" then
		local name, tier = shortText(payload.rarest.name), shortText(payload.rarest.tier)
		if name and tier then
			rarest = { name = name, tier = tier }
		end
	end
	return {
		catches = whole(payload.catches),
		perfects = whole(payload.perfects),
		found = math.min(found, total),
		total = total,
		playSeconds = whole(payload.playSeconds),
		canSkip = payload.canSkip == true,
		scope = if payload.scope == "world" then "world" elseif payload.scope == "since" then "since" else "all",
		rarest = rarest,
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
-- Round 16 (Flags.FieldHud): Formats.Best ("%s (%s)": name, tier) adds the best-catch line after Found when the summary has one; without
-- that key the card is the four lines it always was.
export type Formats = { Caught: string, Perfect: string, Found: string, TimeHours: string, TimeMinutes: string, [string]: string }
LaunchStats.MaxLines = 4
LaunchStats.MaxLinesField = 5
function LaunchStats.Lines(summary: Summary, formats: Formats, tierLabel: ((string) -> string)?): { string }
	local suffix = if summary.scope == "since" then "Since" elseif summary.scope == "all" then "All" else ""
	local function pick(key: string): string
		return formats[key .. suffix] or formats[key]
	end
	local lines = { pick("Caught"):format(summary.catches) }
	if summary.total > 0 then
		table.insert(lines, formats.Found:format(summary.found, summary.total))
	end
	if summary.rarest and formats.Best then
		table.insert(lines, formats.Best:format(summary.rarest.name, if tierLabel then tierLabel(summary.rarest.tier) else summary.rarest.tier))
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

-- The warden the next world teases ("Up next: meet <warden>"), or nil for a world with none (the home planet) or no data.
function LaunchStats.TeaseWarden(nextWorld: { warden: string }?): string?
	if nextWorld == nil or type(nextWorld.warden) ~= "string" or nextWorld.warden == "" then
		return nil
	end
	return nextWorld.warden
end

-- May a tap `elapsed` seconds into the lift cut it short? Only on a repeat launch, and not in the first `minSeconds`
-- (the tap that confirmed Launch is still on its way up, and the ship should at least leave the ground).
function LaunchStats.SkipAllowed(summary: Summary?, elapsed: number, minSeconds: number): boolean
	return summary ~= nil and summary.canSkip and elapsed >= minSeconds
end

return LaunchStats
