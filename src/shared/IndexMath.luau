--!strict
-- Shared.IndexMath: the Alien Index's filtering, sorting, visibility and counting (behind data/Flags.AlienIndex), pure so the screen decides
-- nothing and tests/IndexMath.spec.luau checks it. The Index is the Codex screen with a filter row; ownership stays the profile's `codex`
-- field (the screen passes species id -> copies caught; only "more than 0" matters, so a duplicate never counts twice).
--
-- Visibility: a species shows only in a world the player has reached, and a Secret shows only once the player owns it. An uncaught Secret
-- therefore has no tile and counts in no number (no denominator, no offered rarity), so the count of hidden species never leaks. An owned
-- Secret is one more in the numerator and one more in the denominator. Ids in `owned` that no species has are ignored.
-- Known limit: the species table itself is in ReplicatedStorage, so a determined client can still read it; moving it server-side is a
-- separate change.
local Tiers = require(script.Parent.data.Tiers)

local IndexMath = {}

export type Entry = { id: string, name: string, tier: string, world: number, favorite: boolean? } -- favorite: the player starred it (profile.favorites); only a caught species counts as a favourite here
export type Scope = "all" | "owned" | "favorites"
export type Sort = "registry" | "name" | "rarity"
-- world: nil = every reached world; rarity: nil = any
export type Filter = { scope: Scope, world: number?, rarity: string?, sort: Sort }
export type Result = {
	list: { string }, -- the visible species ids, in the filter's order
	found: number, -- distinct species caught in the world scope
	total: number, -- species visible in the world scope (reached worlds, owned Secrets only)
	rarities: { string }, -- the rarity values the filter may offer: tiers present after scope and world, in Tiers.Order
	worlds: { number }, -- the worlds the world control offers, ascending: those with a visible species, plus `pages` worlds not reached yet (locked pages)
	locked: boolean, -- the applied world filter is a page the player has not reached: no tile, no count, the screen says how to reach it
	filter: Filter, -- the filter as it applies: a world not reached or a rarity not offered falls back to nil
}

IndexMath.Scopes = { "all", "owned", "favorites" } :: { Scope }
IndexMath.Sorts = { "registry", "name", "rarity" } :: { Sort }

local function isOwned(owned: { [string]: number }, id: string): boolean
	local count = owned[id]
	return count ~= nil and count > 0
end

local function visible(entry: Entry, owned: { [string]: number }, reached: { [number]: boolean }): boolean
	-- A species the player owns always shows, whatever world it was caught in (a guest, a dev grant, a world still marked unreached).
	if reached[entry.world] ~= true and not isOwned(owned, entry.id) then
		return false
	end
	return entry.tier ~= "Secret" or isOwned(owned, entry.id)
end

local function rankOf(): { [string]: number }
	local rank: { [string]: number } = {}
	for index, tier in ipairs(Tiers.Order) do
		rank[tier] = index
	end
	return rank
end

-- Distinct species caught and species counted over the worlds in `worlds`, by the same visibility rule (the header's progress).
function IndexMath.Count(entries: { Entry }, owned: { [string]: number }, worlds: { [number]: boolean }): (number, number)
	local found, total = 0, 0
	local seen: { [string]: boolean } = {}
	for _, entry in ipairs(entries) do
		if seen[entry.id] or not visible(entry, owned, worlds) then
			continue
		end
		seen[entry.id] = true
		total += 1
		if isOwned(owned, entry.id) then
			found += 1
		end
	end
	return found, total
end

-- The next scope and the next sort of their cycling controls: the one after `current`, wrapping to the first.
function IndexMath.NextScope(current: Scope): Scope
	for index, scope in ipairs(IndexMath.Scopes) do
		if scope == current then
			return IndexMath.Scopes[index % #IndexMath.Scopes + 1]
		end
	end
	return IndexMath.Scopes[1]
end

function IndexMath.NextSort(current: Sort): Sort
	for index, sort in ipairs(IndexMath.Sorts) do
		if sort == current then
			return IndexMath.Sorts[index % #IndexMath.Sorts + 1]
		end
	end
	return IndexMath.Sorts[1]
end

-- The next world filter: each reached world with a species in turn, then nil (every reached world), then the first again.
function IndexMath.NextWorld(worlds: { number }, current: number?): number?
	if current == nil then
		return worlds[1]
	end
	for index, id in ipairs(worlds) do
		if id == current then
			return worlds[index + 1] -- nil past the last: every world
		end
	end
	return nil
end

-- The next rarity filter: any (nil), then each offered tier, then any again.
function IndexMath.NextRarity(rarities: { string }, current: string?): string?
	if current == nil then
		return rarities[1]
	end
	for index, tier in ipairs(rarities) do
		if tier == current then
			return rarities[index + 1]
		end
	end
	return nil
end

-- `pages` (optional): worlds the control may offer even when not reached (the built worlds); one that has species but nothing visible is a
-- locked page: it lists nothing and counts nothing (so no species of it leaks), and Result.locked says so.
function IndexMath.Build(
	entries: { Entry },
	owned: { [string]: number },
	reached: { [number]: boolean },
	filter: Filter,
	pages: { [number]: boolean }?
): Result
	local rank = rankOf()
	local order: { [string]: number } = {} -- registry position
	local worldSeen: { [number]: boolean } = {}
	local worlds: { number } = {}
	local pool: { Entry } = {}
	for index, entry in ipairs(entries) do
		if order[entry.id] == nil and visible(entry, owned, reached) then
			order[entry.id] = index
			table.insert(pool, entry)
			if not worldSeen[entry.world] then
				worldSeen[entry.world] = true
				table.insert(worlds, entry.world)
			end
		end
	end
	local locked: { [number]: boolean } = {}
	if pages then
		for _, entry in ipairs(entries) do
			if pages[entry.world] == true and not worldSeen[entry.world] and not locked[entry.world] then
				locked[entry.world] = true
				table.insert(worlds, entry.world)
			end
		end
	end
	table.sort(worlds)

	local world: number? = filter.world
	if world ~= nil and not worldSeen[world] and not locked[world] then
		world = nil
	end

	local found, total = 0, 0
	local scoped: { Entry } = {}
	local present: { [string]: boolean } = {}
	for _, entry in ipairs(pool) do
		if world ~= nil and entry.world ~= world then
			continue
		end
		total += 1
		local has = isOwned(owned, entry.id)
		if has then
			found += 1
		end
		if filter.scope == "owned" and not has then
			continue
		end
		if filter.scope == "favorites" and not (has and entry.favorite == true) then
			continue
		end
		table.insert(scoped, entry)
		present[entry.tier] = true
	end

	local rarities: { string } = {}
	for _, tier in ipairs(Tiers.Order) do
		if present[tier] then
			table.insert(rarities, tier)
		end
	end
	local rarity: string? = filter.rarity
	if rarity ~= nil and not present[rarity] then
		rarity = nil
	end

	local shown: { Entry } = {}
	for _, entry in ipairs(scoped) do
		if rarity == nil or entry.tier == rarity then
			table.insert(shown, entry)
		end
	end
	local sort = filter.sort
	table.sort(shown, function(a: Entry, b: Entry): boolean
		local oa, ob = order[a.id], order[b.id]
		if sort == "name" then
			local na, nb = string.lower(a.name), string.lower(b.name)
			if na ~= nb then
				return na < nb
			end
		elseif sort == "rarity" then
			local ra, rb = rank[a.tier] or math.huge, rank[b.tier] or math.huge
			if ra ~= rb then
				return ra < rb
			end
			local na, nb = string.lower(a.name), string.lower(b.name)
			if na ~= nb then
				return na < nb
			end
		end
		return oa < ob
	end)

	local list: { string } = {}
	for _, entry in ipairs(shown) do
		table.insert(list, entry.id)
	end
	local applied: Filter = { scope = filter.scope, world = world, rarity = rarity, sort = filter.sort }
	return {
		list = list,
		found = found,
		total = total,
		rarities = rarities,
		worlds = worlds,
		locked = world ~= nil and locked[world] == true,
		filter = applied,
	}
end

return IndexMath
