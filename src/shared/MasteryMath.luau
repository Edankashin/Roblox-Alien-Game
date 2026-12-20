--!strict
-- ReplicatedStorage.Shared.MasteryMath: the pure rules of species mastery stars and Sets (data/Mastery). No Roblox types, so the specs run
-- headless. Services/Mastery records and grants on the live profile; the Codex uses the same functions only to draw, never to decide.
--   Star 1: the species is in the codex (caught at least once).
--   Star 2: caught in every labelled size band (Normal and Small are free, so they are never recorded or asked for).
--   Star 3: a copy reached Elder or was fused to the data/Mastery fusion level.
-- A Set is one Codex page (a world): its species are the non-Secret, non-limited species of that world. Every number is in data/Mastery.

local Mastery = require(script.Parent.data.Mastery)
local Sizes = require(script.Parent.data.Sizes)
local Luck = require(script.Parent.data.Luck)
local Wardrobe = require(script.Parent.data.Wardrobe)
local Species = require(script.Parent.data.Species)
local SeasonMath = require(script.Parent.SeasonMath)
local WeeklyMath = require(script.Parent.WeeklyMath)

local MasteryMath = {}

export type State = { bands: { [string]: { [string]: boolean } }, elder: { [string]: boolean }, setsClaimed: { [string]: boolean } }
export type RosterEntry = { id: string, world: number, tier: string, limited: boolean }
export type SetState = {
	total: number, -- species in the Set
	at: { number }, -- at[star] = how many of them have that star (1 to Stars)
	complete: { boolean }, -- complete[star] = the Set is whole at that star (never with an empty Set)
}

function MasteryMath.Empty(): State
	return { bands = {}, elder = {}, setsClaimed = {} }
end

-- The size band ids a species must be caught in for Star 2: every band the data labels (Tiny, Big, Huge).
function MasteryMath.StarBands(): { string }
	local out: { string } = {}
	for _, band in ipairs(Sizes.Bands) do
		if band.label then
			table.insert(out, band.id)
		end
	end
	return out
end

-- Records a catch in `band` for `species`. Only a labelled band is kept. Returns true when the state changed.
function MasteryMath.RecordBand(state: State, species: string, band: string, starBands: { string }): boolean
	if table.find(starBands, band) == nil then
		return false
	end
	local seen = state.bands[species]
	if not seen then
		seen = {}
		state.bands[species] = seen
	end
	if seen[band] == true then
		return false
	end
	seen[band] = true
	return true
end

-- Records that a copy of `species` reached Elder or the fusion level. Returns true when the state changed.
function MasteryMath.RecordElder(state: State, species: string): boolean
	if state.elder[species] == true then
		return false
	end
	state.elder[species] = true
	return true
end

-- Whether an alien record's own fields prove Star 3: its worked time is at the Elder stage's, or its level is the fusion level or more.
function MasteryMath.ProvesStar3(workedSeconds: number, level: number, elderSeconds: number): boolean
	return workedSeconds >= elderSeconds or level >= Mastery.FusionLevel
end

-- The stars of one species: { star1, star2, star3 }. `caught` is the codex entry's existence.
function MasteryMath.Stars(state: State, species: string, caught: boolean, starBands: { string }): { boolean }
	local seen = state.bands[species]
	local all = #starBands > 0
	for _, band in ipairs(starBands) do
		if not (seen and seen[band] == true) then
			all = false
			break
		end
	end
	return { caught, caught and all, caught and state.elder[species] == true }
end

-- How many stars a species has (0 to Stars).
function MasteryMath.Count(stars: { boolean }): number
	local n = 0
	for _, on in ipairs(stars) do
		if on then
			n += 1
		end
	end
	return n
end

-- The species ids of a world's Set from `entries`: not Secret, not limited (an event or weekly-only species).
function MasteryMath.Roster(entries: { RosterEntry }, world: number): { string }
	local out: { string } = {}
	for _, entry in ipairs(entries) do
		if entry.world == world and entry.tier ~= "Secret" and not entry.limited then
			table.insert(out, entry.id)
		end
	end
	return out
end

local defaultEntries: { RosterEntry }? = nil

-- The roster entries of every species in the game (cached: the tables never change at runtime).
function MasteryMath.Entries(): { RosterEntry }
	local cached = defaultEntries
	if cached then
		return cached
	end
	local list: { RosterEntry } = {}
	for _, def in ipairs(Species.List) do
		local tier: string = def.tier
		table.insert(list, { id = def.id, world = def.world, tier = tier, limited = SeasonMath.IsLimited(def.id) or WeeklyMath.IsLimited(def.id) })
	end
	defaultEntries = list
	return list
end

-- The state of a Set: for each star how many of its species have it, and whether the Set is whole at that star.
-- `caught` is species id -> true for every codex entry.
function MasteryMath.SetState(state: State, caught: { [string]: boolean }, roster: { string }, starBands: { string }): SetState
	local at: { number } = {}
	for star = 1, Mastery.Stars do
		at[star] = 0
	end
	for _, id in ipairs(roster) do
		local stars = MasteryMath.Stars(state, id, caught[id] == true, starBands)
		for star = 1, Mastery.Stars do
			if stars[star] then
				at[star] += 1
			end
		end
	end
	local complete: { boolean } = {}
	for star = 1, Mastery.Stars do
		complete[star] = #roster > 0 and at[star] == #roster
	end
	return { total = #roster, at = at, complete = complete }
end

-- The permanent luck a whole Star 1 page adds (data/Luck CodexPagePermanent), else 0. Scope is the page's own world: Services/Mastery.PageLuck
-- asks it for the world the server runs, so the bonus applies to that world's catches only. A page with no species gives nothing.
function MasteryMath.PageLuck(set: SetState): number
	return if set.complete[Mastery.StarCaught] then Luck.Sources.CodexPagePermanent :: number else 0
end

-- Whether an alien that entered the profile in `band` by any road (a catch, an egg, a gift, a shop grant) is recorded for Star 2: the same
-- test RecordBand makes, so a hatched Big counts exactly as a caught Big does.
function MasteryMath.CountsBand(band: string, starBands: { string }): boolean
	return table.find(starBands, band) ~= nil
end

export type RankedLine = { text: string, rank: number }

-- The lines to show when there are only `room` slots: the `room` lowest ranks (1 first), kept in their given order, ties by order. The Codex
-- card has three fact lines; the Set line is reserved one and the rest compete here, so the overlay's description is never silently replaced.
function MasteryMath.PackLines(lines: { RankedLine }, room: number): { string }
	local order: { number } = {}
	for index = 1, #lines do
		order[index] = index
	end
	table.sort(order, function(a: number, b: number): boolean
		if lines[a].rank ~= lines[b].rank then
			return lines[a].rank < lines[b].rank
		end
		return a < b
	end)
	local keep: { [number]: boolean } = {}
	for place = 1, math.min(math.max(room, 0), #order) do
		keep[order[place]] = true
	end
	local out: { string } = {}
	for index, line in ipairs(lines) do
		if keep[index] then
			table.insert(out, line.text)
		end
	end
	return out
end

-- The key a Set star is paid under in setsClaimed.
function MasteryMath.SetKey(world: number, star: number): string
	return tostring(world) .. ":" .. tostring(star)
end

-- The stars of this Set that are whole and not yet paid, in order. Idempotent: once a key is claimed it never returns.
function MasteryMath.Earned(set: SetState, claimed: { [string]: boolean }, world: number): { number }
	local out: { number } = {}
	for star = 1, Mastery.Stars do
		if set.complete[star] and claimed[MasteryMath.SetKey(world, star)] ~= true then
			table.insert(out, star)
		end
	end
	return out
end

export type Paid = { world: number, star: number, item: string? }

-- Pays every Set star that is whole and unclaimed, in world then star order: writes its key into `state.setsClaimed` and returns what was paid
-- (with the reward item id, nil when the star pays none). Pure and idempotent: a second call right after pays nothing, so a reconnect, a reconcile
-- on join and a second server (each reading the saved setsClaimed) cannot pay a star twice. The caller (Services/Mastery) runs it inside one
-- PlayerData.Update and writes the items. `rosters` is world -> species ids, `worlds` the worlds that have a Set.
function MasteryMath.PaySets(state: State, caught: { [string]: boolean }, worlds: { number }, rosters: { [number]: { string } }, starBands: { string }): { Paid }
	local paid: { Paid } = {}
	for _, world in ipairs(worlds) do
		local roster = rosters[world]
		if roster then
			local set = MasteryMath.SetState(state, caught, roster, starBands)
			for _, star in ipairs(MasteryMath.Earned(set, state.setsClaimed, world)) do
				local item = MasteryMath.RewardItem(world, star)
				if star > Mastery.StarCaught and not (item and Wardrobe.ById[item]) then
					-- a whole page at Star 2 or 3 whose reward row (or Wardrobe item) does not exist yet stays UNCLAIMED, so the day the row is
					-- added the next load pays it; claiming it now would lose the reward for good (World 3 has no rows yet).
					continue
				end
				state.setsClaimed[MasteryMath.SetKey(world, star)] = true
				table.insert(paid, { world = world, star = star, item = item })
			end
		end
	end
	return paid
end

-- What one alien still held proves (the load-time reconcile): its labelled size band (Star 2) and, by its worked time or fusion level, Star 3.
-- A hatched or gifted alien is just a record with a size, so it proves exactly what a caught one does. Returns true when the state changed.
function MasteryMath.RecordHeld(state: State, species: string, size: string, workedSeconds: number, level: number, starBands: { string }, elderSeconds: number): boolean
	local changed = MasteryMath.RecordBand(state, species, size, starBands)
	if MasteryMath.ProvesStar3(workedSeconds, level, elderSeconds) and MasteryMath.RecordElder(state, species) then
		changed = true
	end
	return changed
end

-- The reward item id of a Set star (nil when the star pays nothing: Star 1 is the existing luck page, and a world without a row has none).
function MasteryMath.RewardItem(world: number, star: number): string?
	local row = Mastery.SetRewards[world]
	return if row then row[star] else nil
end

-- A saved block made valid: only string keys with true (bands, elder, setsClaimed), nothing else.
function MasteryMath.Clean(saved: any): State
	local out = MasteryMath.Empty()
	if type(saved) ~= "table" then
		return out
	end
	if type(saved.bands) == "table" then
		for species, set in pairs(saved.bands) do
			if type(species) == "string" and type(set) == "table" then
				local kept: { [string]: boolean } = {}
				for band, value in pairs(set) do
					if type(band) == "string" and value == true then
						kept[band] = true
					end
				end
				out.bands[species] = kept
			end
		end
	end
	for _, field in ipairs({ "elder", "setsClaimed" }) do
		local source = saved[field]
		if type(source) == "table" then
			local target: { [string]: boolean } = (out :: any)[field]
			for key, value in pairs(source) do
				if type(key) == "string" and value == true then
					target[key] = true
				end
			end
		end
	end
	return out
end

return MasteryMath
