--!strict
-- ReplicatedStorage.Shared.WorldStats: the pure bookkeeping of per-world statistics (profile.worldStats), headless-tested.
-- profile.worldStats is { [worldId as a string]: Record } (a DataStore table needs string keys). Each Record counts what the
-- player did while their ship was on that world, from the day tracking began.
-- partial = true marks a world the save had already seen when tracking began (the v25 migration): its figures count only
-- from then and are never backfilled from the lifetime totals (profile.stats), so a card can say "since the update".
-- A world first entered after that has no flag: its figures are complete.

local WorldStats = {}

export type Record = { catches: number, perfects: number, playSeconds: number, partial: boolean? }
export type Map = { [string]: Record }

local FIELDS = { "catches", "perfects", "playSeconds" }

local function whole(value: any): number
	if type(value) ~= "number" or value ~= value or value < 0 then
		return 0
	end
	return math.floor(math.min(value, 2 ^ 31))
end

function WorldStats.Key(worldId: number): string
	return tostring(math.floor(worldId))
end

-- The world's record, created empty (complete, not partial) when there is none yet.
function WorldStats.Record(map: Map, worldId: number): Record
	local key = WorldStats.Key(worldId)
	local record = map[key]
	if not record then
		record = { catches = 0, perfects = 0, playSeconds = 0 }
		map[key] = record
	end
	return record
end

-- Adds `amount` (a whole, non-negative number) to one field of the world's record.
function WorldStats.Add(map: Map, worldId: number, field: "catches" | "perfects" | "playSeconds", amount: number)
	local record = WorldStats.Record(map, worldId)
	record[field] = whole(record[field]) + whole(amount)
end

-- Which numbers a world's card shows. "world": the world's own complete figures. "since": a partial record that has
-- counted something (its own figures, labelled as counted since the update). "all": no usable record, so the lifetime
-- totals, labelled as such (never a made-up zero).
export type Scope = "world" | "since" | "all"
function WorldStats.Pick(map: Map?, worldId: number, lifetime: { catches: number, perfects: number, playSeconds: number }): (Scope, { catches: number, perfects: number, playSeconds: number })
	local record = if map then map[WorldStats.Key(worldId)] else nil
	local all: Scope = "all"
	local since: Scope = "since"
	local own: Scope = "world"
	if type(record) ~= "table" then
		return all, lifetime
	end
	local figures = { catches = whole(record.catches), perfects = whole(record.perfects), playSeconds = whole(record.playSeconds) }
	if record.partial == true then
		if figures.catches == 0 and figures.perfects == 0 and figures.playSeconds == 0 then
			return all, lifetime
		end
		return since, figures
	end
	return own, figures
end

WorldStats.Fields = FIELDS

return WorldStats
