--!strict
-- ServerScriptService.Server.Services.Mastery: species mastery stars and Sets (data/Mastery, rules in Shared/MasteryMath). The server records
-- and pays; the client only draws (UI/CodexScreen reads the profile's `mastery` block and the MasteryChanged push).
--   Star 1 is the codex entry (nothing stored). Star 2: OnCatch records the labelled size band of every alien that enters (Economy.grantAlien: catches, eggs, gifts, shop grants).
--   Star 3: OnGrew records a copy that reached Elder (Economy's income tick, the offline settlement and /grow), OnFused one fused to the
--   data/Mastery fusion level (Economy.Fuse); Reconcile reads the aliens still held when a profile loads, so a path that missed is caught up.
-- Every change runs through settle: apply the record, then pay each Set star that is whole and not yet in setsClaimed. A paid star writes its
-- key and its Wardrobe item (a setOnly item, never sold) inside the same PlayerData.Update, so a re-run, a rejoin or a second server pays
-- nothing twice. Rewards are cosmetic only. Analytics: MasteryStar (a species gained Star 2 or 3), SetComplete (a page's Set paid a star).
-- Secret-tier route (a Set paying a Secret species) is not built: data/Mastery SecretHooks is empty until the owner decides the roster.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.types.Types)
local Data = require(Shared.data.Mastery)
local GrowthData = require(Shared.data.Growth)
local AnalyticsData = require(Shared.data.Analytics)
local Species = require(Shared.data.Species)
local WardrobeData = require(Shared.data.Wardrobe)
local Math = require(Shared.MasteryMath)
local Net = require(Shared.Net)
local PlayerData = require(script.Parent.PlayerData)
local Analytics = require(script.Parent.Analytics)
local Wardrobe = require(script.Parent.Wardrobe)

local Mastery = {}

local changedListeners: { (Player) -> () } = {}

local STAR_BANDS = Math.StarBands()
local ELDER_SECONDS = GrowthData.ById[Data.ElderStage].workedSeconds

export type Earned = { world: number, star: number, item: string? }
type Gain = { species: string, star: number }

-- The worlds that have a Set: any world with at least one species in a page's roster, in id order.
local setWorlds: { number } = {}
local rosters: { [number]: { string } } = {}
do
	local entries = Math.Entries()
	local seen: { [number]: boolean } = {}
	for _, entry in ipairs(entries) do
		if not seen[entry.world] then
			seen[entry.world] = true
			local roster = Math.Roster(entries, entry.world)
			if #roster > 0 then
				rosters[entry.world] = roster
				table.insert(setWorlds, entry.world)
			end
		end
	end
	table.sort(setWorlds)
end

local function caughtSet(profile: Types.Profile): { [string]: boolean }
	local caught: { [string]: boolean } = {}
	for id, entry in pairs(profile.codex) do
		if entry.count > 0 then
			caught[id] = true
		end
	end
	return caught
end

local function starsOf(profile: Types.Profile, species: string): { boolean }
	local entry = profile.codex[species]
	return Math.Stars(profile.mastery, species, entry ~= nil and entry.count > 0, STAR_BANDS)
end

-- Runs `change` on the profile and returns the species stars (Star 2 and up) it newly set.
local function gainsOf(profile: Types.Profile, species: string, change: () -> ()): { Gain }
	local before = starsOf(profile, species)
	change()
	local after = starsOf(profile, species)
	local gains: { Gain } = {}
	for star = Data.StarSizes, Data.Stars do
		if after[star] and not before[star] then
			table.insert(gains, { species = species, star = star })
		end
	end
	return gains
end

-- Pays every Set star that is whole and unclaimed (call inside PlayerData.Update). Returns what was paid, in world then star order.
local function payEarned(profile: Types.Profile): { Earned }
	local paid: { Earned } = {}
	local caught = caughtSet(profile)
	for _, world in ipairs(setWorlds) do
		local set = Math.SetState(profile.mastery, caught, rosters[world], STAR_BANDS)
		for _, star in ipairs(Math.Earned(set, profile.mastery.setsClaimed, world)) do
			profile.mastery.setsClaimed[Math.SetKey(world, star)] = true
			local item = Math.RewardItem(world, star)
			if item and WardrobeData.ById[item] then
				profile.wardrobe.owned[item] = true
			else
				item = nil
			end
			table.insert(paid, { world = world, star = star, item = item })
		end
	end
	return paid
end

-- Tells the owner's client the whole block and what was just paid.
local function push(player: Player, paid: { Earned })
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	local wire: { Earned } = {}
	for _, entry in ipairs(paid) do
		table.insert(wire, { world = entry.world, star = entry.star, item = entry.item })
	end
	Net.event("MasteryChanged"):FireClient(player, Math.Clean(profile.mastery), wire)
end

-- One door for every change: `apply` records into the profile (inside the Update) and returns the species stars it newly set; then the Sets
-- are paid in the same Update, analytics reported, the client told and, when an item was granted, the Wardrobe re-sent.
local function settle(player: Player, apply: (Types.Profile) -> { Gain }): boolean
	local gains: { Gain } = {}
	local paid: { Earned } = {}
	local ok = PlayerData.Update(player, function(profile)
		gains = apply(profile)
		paid = payEarned(profile)
	end)
	if not ok then
		return false
	end
	for _, gain in ipairs(gains) do
		Analytics.Event(player, AnalyticsData.Events.MasteryStar, gain.star, { species = gain.species })
	end
	local granted = false
	for _, entry in ipairs(paid) do
		Analytics.Event(player, AnalyticsData.Events.SetComplete, entry.star, { world = tostring(entry.world) })
		granted = granted or entry.item ~= nil
	end
	if #gains > 0 or #paid > 0 then
		push(player, paid)
	end
	for _, cb in ipairs(changedListeners) do
		task.spawn(cb, player) -- a page may have just become whole at Star 1: Buffs re-sends luck
	end
	if granted then
		Wardrobe.Push(player)
	end
	return true
end

-- cb(player) runs after every settled change (Buffs registers its luck re-send here; Mastery never requires Buffs).
function Mastery.OnChanged(cb: (Player) -> ())
	table.insert(changedListeners, cb)
end

-- The permanent luck from Codex pages for `world`: data/Luck CodexPagePermanent when that world's page is whole at Star 1, else 0. Scope:
-- the page's own world, so Buffs asks with the world this server runs and the bonus applies to that world's catches only (the Spawner
-- rolls tiers with Buffs.Luck). Server-only; the client just shows the luck number it is sent.
function Mastery.PageLuck(player: Player, world: number): number
	local profile = PlayerData.Get(player)
	local roster = rosters[world]
	if not profile or not roster then
		return 0
	end
	return Math.PageLuck(Math.SetState(profile.mastery, caughtSet(profile), roster, STAR_BANDS))
end

-- The size band of an alien that entered the profile (Economy.grantAlien, for a wild catch, an egg, a gift or a shop grant; the band was
-- rolled or given there): Star 2 when it was the last labelled band the species was missing.
function Mastery.OnCatch(player: Player, species: string, size: string)
	if not Species.ById[species] or not Math.CountsBand(size, STAR_BANDS) then
		return -- Normal and Small are free: nothing to record, and no Set can have moved
	end
	settle(player, function(profile)
		return gainsOf(profile, species, function()
			Math.RecordBand(profile.mastery, species, size, STAR_BANDS)
		end)
	end)
end

-- Aliens that crossed a growth stage (Economy's tick, the offline settlement, /grow): a copy that reached Elder gives its species Star 3.
function Mastery.OnGrew(player: Player, grew: { { uid: string, stage: string } })
	local elder = false
	for _, entry in ipairs(grew) do
		if entry.stage == Data.ElderStage then
			elder = true
			break
		end
	end
	if not elder then
		return
	end
	settle(player, function(profile)
		local gains: { Gain } = {}
		for _, entry in ipairs(grew) do
			local record = profile.aliens[entry.uid]
			if entry.stage == Data.ElderStage and record and Species.ById[record.species] then
				for _, gain in ipairs(gainsOf(profile, record.species, function()
					Math.RecordElder(profile.mastery, record.species)
				end)) do
					table.insert(gains, gain)
				end
			end
		end
		return gains
	end)
end

-- A fusion committed (Economy.Fuse): the kept copy's new level. At the data/Mastery fusion level the species has Star 3.
function Mastery.OnFused(player: Player, species: string, level: number)
	if level < Data.FusionLevel or not Species.ById[species] then
		return
	end
	settle(player, function(profile)
		return gainsOf(profile, species, function()
			Math.RecordElder(profile.mastery, species)
		end)
	end)
end

-- On load: what the aliens still held prove (an Elder copy, a fused copy, a labelled size) and any Set that is whole and unpaid. Idempotent,
-- so a rejoin or a second server changes nothing it has already paid. Runs before the client receives the profile.
local function reconcile(player: Player)
	settle(player, function(profile)
		local gains: { Gain } = {}
		for _, record in pairs(profile.aliens) do
			if Species.ById[record.species] then
				for _, gain in ipairs(gainsOf(profile, record.species, function()
					Math.RecordBand(profile.mastery, record.species, record.size, STAR_BANDS)
					if Math.ProvesStar3(record.workedSeconds, record.level, ELDER_SECONDS) then
						Math.RecordElder(profile.mastery, record.species)
					end
				end)) do
					table.insert(gains, gain)
				end
			end
		end
		return gains
	end)
end

-- Studio Dev (/mastery <species> <1|2|3>): the species stands at exactly that many stars (a codex entry for Star 1, every labelled band for
-- Star 2, Elder for Star 3; higher ones removed), then the Sets are paid as in play. Returns false for an unknown species or star.
function Mastery.DevSetSpecies(player: Player, species: string, stars: number): boolean
	if not Species.ById[species] or stars < Data.StarCaught or stars > Data.Stars then
		return false
	end
	return settle(player, function(profile)
		return gainsOf(profile, species, function()
			if profile.codex[species] == nil then
				profile.codex[species] = { count = 1, bestOverlay = "None", firstCaughtAt = os.time() }
			end
			local seen: { [string]: boolean } = {}
			if stars >= Data.StarSizes then
				for _, band in ipairs(STAR_BANDS) do
					seen[band] = true
				end
			end
			profile.mastery.bands[species] = seen
			if stars >= Data.StarElder then
				profile.mastery.elder[species] = true
			else
				profile.mastery.elder[species] = nil
			end
		end)
	end)
end

-- Studio Dev (/mastery page <world> <star>): every species of that page at that star. Returns how many species it set.
function Mastery.DevSetPage(player: Player, world: number, stars: number): number
	local roster = rosters[world]
	if not roster or stars < Data.StarCaught or stars > Data.Stars then
		return 0
	end
	for _, id in ipairs(roster) do
		Mastery.DevSetSpecies(player, id, stars)
	end
	return #roster
end

-- Re-sends the block (a client that boots late asks nothing: the join payload carries it, this is for Dev and tests).
function Mastery.Push(player: Player)
	push(player, {})
end

function Mastery.Init()
	Net.event("MasteryChanged")
	PlayerData.OnLoaded(function(player: Player, _profile: Types.Profile)
		reconcile(player)
	end)
end

return Mastery
