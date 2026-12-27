--!strict
-- StarterPlayerScripts.Client.State: the client's mirror of its own profile. The server owns the real
-- one and pushes changes (ScrapChanged, AliensDelta, ModulesChanged, InventoryChanged, RateChanged,
-- SettingsChanged, PurchasesChanged, ServerLuckChanged, ShowerChanged, CatchRushChanged, CompanionsChanged,
-- WeeklyChanged, HomeChanged, MailChanged, HomeView, SeasonChanged, SeasonProgressChanged, StorageChanged, SeenChanged, CodexChanged);
-- this module applies them to the copy and tells screens which topic changed. Nothing here decides
-- anything; it only remembers what the server said last. InventoryChanged carries the whole inventory
-- table (key materials, lures, power-ups); GearChanged carries the gear table.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Types = require(Shared:WaitForChild("types"):WaitForChild("Types"))
local Economy = require(Shared:WaitForChild("Economy"))
local Companions = require(Shared:WaitForChild("data"):WaitForChild("Companions"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local Overlays = require(Shared:WaitForChild("data"):WaitForChild("Overlays"))
local Worlds = require(Shared:WaitForChild("data"):WaitForChild("Worlds"))
local Settings = require(Shared:WaitForChild("data"):WaitForChild("Settings"))
local Storage = require(Shared:WaitForChild("data"):WaitForChild("Storage"))
local Place = require(Shared:WaitForChild("Place"))
local AlienDelta = require(Shared:WaitForChild("AlienDelta"))
local SeasonMath = require(Shared:WaitForChild("SeasonMath"))
local StorageMath = require(Shared:WaitForChild("StorageMath"))

local State = {}

-- The daily and weekly quest sets with the instants (server wall clock, os.time scale) each one rolls over.
export type DailyQuestsSnapshot = { daily: Types.PeriodQuests, weekly: Types.PeriodQuests, dailyResetsAt: number, weeklyResetsAt: number }

-- "profile" fires once when the whole profile arrives; every topic listener also runs then.
export type Topic = "scrap" | "stations" | "modules" | "inventory" | "gear" | "rate" | "clock" | "biome" | "codex" | "buffs" | "peddler" | "luck" | "quests" | "tutorial" | "gifts" | "shower" | "rush" | "settings" | "purchases" | "serverLuck" | "world" | "outposts" | "friends" | "companions" | "weekly" | "season" | "home" | "mail" | "visit" | "storage" | "mounts" | "mastery" | "seen" | "profile"

local profile: Types.Profile? = nil
local rate: Types.CampState = { ratePerSecond = 0, assemblySpeed = {} }
local ratePushed = false -- until the server's first RateChanged, the rate is derived from the profile
local clock: Types.ClockState = { isNight = false, weather = "Clear", secondsLeft = 0, weatherSecondsLeft = 0 }
local biome: Types.Biome = "Meadow"
local buffs: { [string]: number } = {} -- id -> server wall-clock time (os.time scale) the buff ends at
local gifts: Types.GiftState = { daysPlayed = 0, claimed = {}, freeSpins = 0, bankedSpins = 0 }
local shower: Types.ShowerState = { active = false, secondsLeft = 0, nextInSeconds = 0 }
local showerAt = 0 -- State.Now() when the shower state arrived, so the client counts between pushes
local rush: Types.CatchRushState = { active = false, secondsLeft = 0, nextInSeconds = 0, rows = {} }
local rushAt = 0 -- State.Now() when the Catch Rush state arrived, so the client counts between pushes
local peddler: Types.PeddlerVisit? = nil
local peddlerNextAt = 0 -- os.time() the next Peddler visit lands, as the server last said (PeddlerChanged, GetPeddler); 0 until it does, and for good on the home planet
local peddlerPushed = false -- a PeddlerChanged push has landed, so a late GetPeddler answer is older and is dropped
local luck = 1
local friendCount = 0 -- friends in this server and the luck boost they give (FriendBoostChanged), a fraction
local friendBoost = 0
local dailyResetsAt = 0 -- the last DailyQuests snapshot's reset instants; 0 until one arrives
local weeklyResetsAt = 0
-- Robux products granted and passes owned (PurchasesChanged). Until the first push the table is seeded
-- from the profile, which knows the products and the Starter Pack choice but not the passes.
local purchases: Types.PurchasesState = { purchases = {}, passes = {}, starterSpecies = nil }
local purchasesPushed = false
local serverLuck: Types.ServerLuckState = nil -- the shared luck someone bought (ServerLuckChanged); nil when none runs
local serverLuckAt = 0 -- State.Now() when it arrived, so a banner counts down between pushes
local weeklyOffset = 0 -- the Studio shift of the weekly rotation in whole weeks (WeeklyChanged, GetWeekly); 0 in play
local weeklyKnown = false -- the server has said it (a push or the GetWeekly answer)
local seasonOverride: string? = nil -- the season id Dev's /season forced on (SeasonChanged, GetSeason); nil follows the calendar, always so in play
local seasonKnown = false -- the server has said the override (a push or the GetSeason answer, or the pull failed and the calendar stands)
local seasonPushed = false -- a SeasonChanged push has landed, so a late GetSeason answer is older and is dropped
local seasonSeen: string? = nil -- the season id the mirror last announced on "season", so a calendar start or end is announced once
local seasonProgressId: string? = nil -- the season the saved track below belongs to
local seasonProgress: Types.SeasonProgress? = nil -- the track's counts and claims (SeasonProgressChanged, GetSeasonProgress)
local seasonProgressSeq = 0 -- bumped by every progress push, so a pull that started before one is older and is dropped
local SEASON_POLL_SECONDS = 1 -- how often the mirror re-reads the clock for a calendar start or end (the server announces within data/Seasons PushSeconds, this keeps the banner and the tab exact)
local homePushed = false -- a HomeChanged push has landed, so a late GetHome answer is older and is dropped
local mailPushed = false -- a MailChanged push has landed, so a late GetMail answer's letters are older and are dropped
local homeView: Types.HomeView? = nil -- the home planet of someone else this client is looking at (HomeView, GetVisit); nil at your own home
local visitPushed = false -- a HomeView push has landed, so a late GetVisit answer is older and is dropped
local storagePushed: Types.StorageState? = nil -- the server's last StorageChanged (the alien cap and the Storage Bay level); nil until one lands
-- The alien list is a snapshot (the join profile, or a GetAliens pull) plus the AliensDelta events after it (Shared/AlienDelta,
-- the server's AlienSync). aliensSeq is the number of the last one applied; a delta that skips a number means one was missed,
-- and the snapshot is pulled once (one pull in flight at a time) to catch up.
local aliensSeq = 0
local pullingAliens = false
local slotRiding: string? = nil -- the id of the dedicated-slot mount (data/Mounts Slot) the local player rides (CompanionsChanged); nil on foot
local riding: string? = nil -- the uid of the follower the local player rides (CompanionsChanged); nil on foot. Never saved: a rejoin starts on foot

-- Every data/Settings key with its value in `source`, or the data default where it is missing.
local function settingsWithDefaults(source: { [string]: number }?): Types.SettingsState
	local out: Types.SettingsState = {}
	for _, def in ipairs(Settings.Order) do
		local value = if source then source[def.key] else nil
		out[def.key] = if type(value) == "number" then value else def.default
	end
	return out
end

local settings: Types.SettingsState = settingsWithDefaults(nil) -- the data defaults until the profile arrives
local changed = Instance.new("BindableEvent")
local started = false

local function fire(topic: Topic)
	changed:Fire(topic)
end

function State.Set(p: Types.Profile)
	profile = p
	-- The join push and the boot-time GetProfile pull each carry a fresh number (the server baselines the shadow for every
	-- full copy); when the older copy lands second it must not wind the number back, or the next delta reads as a gap and
	-- pulls a snapshot for nothing (seen in Studio 2026-10-14: "had delta 2, got 4"). The two copies hold the same records.
	aliensSeq = math.max(aliensSeq, p.aliensSeq or 0)
	if not ratePushed then
		-- A client that booted after the server's pushes still shows the right rate: same shared maths.
		rate = Economy.campState(p)
	end
	-- The gift state is part of the profile; the join-time GiftsChanged push can land before this
	-- client listens, so the mirror is rebuilt from the profile and later pushes overwrite it.
	gifts = { daysPlayed = p.gifts.daysPlayed, claimed = p.gifts.claimed, freeSpins = p.spins.free, bankedSpins = p.spins.banked }
	-- Preferences: the profile's table filled out with the data defaults so every key reads; "profile"
	-- reaches the "settings" listeners too, so Prefs applies them from here.
	settings = settingsWithDefaults(p.settings)
	p.settings = settings
	-- Purchases: the profile knows the products and the Starter Pack choice; a PurchasesChanged push that
	-- already arrived also knows the passes and wins, so the profile takes its copy instead.
	if purchasesPushed then
		p.purchases = purchases.purchases
		p.shop.starterSpecies = purchases.starterSpecies
	else
		purchases = { purchases = p.purchases, passes = {}, starterSpecies = p.shop.starterSpecies }
	end
	-- Storage: a StorageChanged push that landed before the profile knows the Storage Bay level better than the profile.
	local pushed = storagePushed
	if pushed then
		p.storage.bayLevel = pushed.bayLevel
	end
	fire("profile")
	fire("gifts")
end

function State.Has(): boolean
	return profile ~= nil
end

function State.Get(): Types.Profile
	local p = profile
	assert(p, "State.Get before State.Set")
	return p
end

function State.GetRate(): Types.CampState
	return rate
end

-- The last ClockChanged state the HUD received (the bootstrap feeds it in).
function State.GetClock(): Types.ClockState
	return clock
end

function State.SetClock(state: Types.ClockState)
	clock = state
	fire("clock")
end

-- The single spawn condition the server judges by: the world's special weather beats Night beats Day
-- (mirrors WorldClock.GetCondition).
function State.GetCondition(): Types.Condition
	local p = profile
	local world = Worlds[if p then p.world.current else 1]
	if world and clock.weather == world.weather.special.id then
		return (clock.weather :: any) :: Types.Condition
	end
	return if clock.isNight then "Night" else "Day"
end

-- Every condition active right now (mirrors WorldClock.GetConditions): the special weather while it
-- runs, plus Night or Day, plus Shower while a Meteor Shower runs.
function State.GetConditions(): { Types.Condition }
	local out: { Types.Condition } = {}
	local p = profile
	local world = Worlds[if p then p.world.current else 1]
	if world and clock.weather == world.weather.special.id then
		table.insert(out, (clock.weather :: any) :: Types.Condition)
	end
	table.insert(out, if clock.isNight then "Night" else "Day")
	if shower.active then
		table.insert(out, "Shower")
	end
	return out
end

-- OutpostsChanged carries the whole outposts table (world id string -> level and lastCollect).
-- Its own topic, not "world": a world change closes every screen (the ship moved), an outpost update
-- only redraws the Star Chart.
function State.SetOutposts(outposts: { [string]: Types.OutpostState })
	if profile then
		profile.world.outposts = outposts
		fire("outposts")
	end
end

-- The biome the local player stands in (the bootstrap polls Biomes.At and feeds it in).
function State.GetBiome(): Types.Biome
	return biome
end

function State.SetBiome(b: Types.Biome)
	if b ~= biome then
		biome = b
		fire("biome")
	end
end

function State.GetGifts(): Types.GiftState
	return gifts
end

-- Whether the profile has watched the first-time moment `key` (data/Cinematics SeenKeys), as the server last said
-- (the profile, then SeenChanged). False before the profile arrives.
function State.HasSeen(key: string): boolean
	local p = profile
	return p ~= nil and p.seen[key] == true
end

-- Marks `key` watched in the mirror at once (the caller tells the server with MarkSeen), so a second look this session
-- already knows. The server's SeenChanged push replaces the table either way.
function State.MarkSeen(key: string)
	local p = profile
	if p then
		p.seen[key] = true
	end
end

-- The server's whole seen table (SeenChanged), after MarkSeen or a Studio reset.
function State.SetSeen(seen: Types.SeenState)
	local p = profile
	if p then
		p.seen = seen
		fire("seen") -- Round 19B: the Codex's Stream Bend stamp pill follows
	end
end

-- Every data/Settings key with the value the server holds (SettingsChanged, seeded from the profile);
-- the data defaults until either arrives.
function State.GetSettings(): Types.SettingsState
	return settings
end

-- The shower clock as pushed, plus the seconds elapsed since, so countdowns run between pushes.
function State.GetShower(): (Types.ShowerState, number)
	return shower, math.max(0, Workspace:GetServerTimeNow() - showerAt)
end

-- A late joiner's GetShower answer; a push that already arrived is newer and wins.
function State.SeedShower(state: Types.ShowerState)
	if showerAt > 0 then
		return
	end
	shower = state
	showerAt = Workspace:GetServerTimeNow()
	fire("shower")
end

-- The Catch Rush clock as pushed (the round's state and its leaders), plus the seconds elapsed since,
-- so countdowns run between pushes.
function State.GetRush(): (Types.CatchRushState, number)
	return rush, math.max(0, Workspace:GetServerTimeNow() - rushAt)
end

-- A late joiner's GetCatchRush answer; a push that already arrived is newer and wins.
function State.SeedRush(state: Types.CatchRushState)
	if rushAt > 0 then
		return
	end
	rush = state
	rushAt = Workspace:GetServerTimeNow()
	fire("rush")
end

-- Robux products granted (id -> count), passes owned and the Starter Pack's Rare, plus whether the
-- server has sent them (PurchasesChanged or GetPurchases); before that the passes are unknown.
function State.GetPurchases(): (Types.PurchasesState, boolean)
	return purchases, purchasesPushed
end

-- The server's purchases state (a PurchasesChanged push or a GetPurchases answer) replaces the mirror
-- and is written back into the profile so profile readers agree.
function State.SetPurchases(state: Types.PurchasesState)
	purchases = state
	purchasesPushed = true
	local p = profile
	if p then
		p.purchases = state.purchases
		p.shop.starterSpecies = state.starterSpecies
	end
	fire("purchases")
end

-- A late GetPurchases answer; a push that already arrived is newer and wins.
function State.SeedPurchases(state: Types.PurchasesState)
	if purchasesPushed then
		return
	end
	State.SetPurchases(state)
end

local COMPANION_PASS = "CompanionSlot4" -- the data/Shop pass row that adds Companions.PassSlots (the server reads the same id)
-- Companion slots the player has right now, as the server counts them: the base (Config.CompanionSlots), plus the
-- slots Companion Tokens unlocked (profile.companionSlots), plus the pass's while it is owned, capped at
-- Companions.MaxSlots. The server judges every follow against its own count; this one only labels the screen.
function State.GetCompanionSlots(): number
	local p = profile
	local slots = Config.CompanionSlots + (if p then p.companionSlots else 0)
	if purchases.passes[COMPANION_PASS] then
		slots += Companions.PassSlots
	end
	return math.min(slots, Companions.MaxSlots)
end

-- Alien storage: how many records the profile may hold, as the server last said (StorageChanged). Before the first push
-- (or when it was missed) the same shared maths derives it from the mirror: the modules finished in every world, the Storage
-- Bay level and the StorageBoost pass. The server judges every grant against its own count; this one only labels the screen.
function State.GetStorageCap(): number
	local pushed = storagePushed
	if pushed then
		return pushed.cap
	end
	local p = profile
	if not p then
		return Storage.BaseCap
	end
	return StorageMath.CapFor(StorageMath.CompletedIds(p.modules), p.storage.bayLevel, purchases.passes[Storage.PassItem] == true)
end

-- The Storage Bay levels bought, as the server last said; 0 before the profile arrives.
function State.GetBayLevel(): number
	local p = profile
	return if p then p.storage.bayLevel else 0
end

-- The server's storage state (a StorageChanged push) replaces the mirror and the profile's Storage Bay level.
function State.SetStorage(state: Types.StorageState)
	storagePushed = state
	local p = profile
	if p then
		p.storage.bayLevel = state.bayLevel
	end
	fire("storage")
end

-- The uid of the follower the local player rides, as the server last said (CompanionsChanged); nil on foot. The
-- Aliens screen labels the ridden card and its Ride button from it; the server alone decides who may ride.
function State.GetRiding(): string?
	return riding
end

-- The dedicated mount slot: the mounts the profile owns (id -> true) and the id the local player rides now, nil on foot. The
-- server alone decides who may ride; the HUD's Ride button only asks.
function State.GetMounts(): { [string]: boolean }
	local p = profile
	return if p then p.mounts.owned else {}
end

function State.GetSlotRiding(): string?
	return slotRiding
end

-- The weekly rotation's shift as the server last said (WeeklyChanged, seeded by GetWeekly); 0 until it does and
-- in play. Pass it to WeeklyMath with State.Now() to find the Alien of the Week.
function State.GetWeeklyOffset(): number
	return weeklyOffset
end

-- Whether the server has said the offset yet, so a banner for the week waits for the real value.
function State.HasWeekly(): boolean
	return weeklyKnown
end

-- The season running now (data/Seasons through SeasonMath: the forced one when Dev's /season set an override, else
-- the calendar's), or nil. Computed from the server clock on every call, which is cheap, so a banner counting down
-- and a screen redrawing both read the same truth with nothing cached to go stale.
function State.GetSeason(): SeasonMath.Current?
	return SeasonMath.Current(Workspace:GetServerTimeNow(), seasonOverride)
end

-- The season id Dev's /season forced on, as the server last said (SeasonChanged, seeded by GetSeason); nil in
-- play. Pass it to SeasonMath with State.Now() to judge a species or a moment.
function State.GetSeasonOverride(): string?
	return seasonOverride
end

-- Whether the server has said the override yet, so a toast for a season that began waits for the real value
-- (the first value, at join, is never announced).
function State.HasSeason(): boolean
	return seasonKnown
end

-- The saved event track as the server last said: the season id it belongs to, and its counts and claimed flags
-- (nil, nil while the server has said nothing or no season runs). Read the id before the counts: after a season
-- change the old track stays until the answer for the new one lands.
function State.GetSeasonProgress(): (string?, Types.SeasonProgress?)
	return seasonProgressId, seasonProgress
end

-- Replaces the track mirror (a SeasonProgressChanged push or a GetSeasonProgress answer) and writes it into the
-- profile's copy so profile readers agree; nil clears it. Fires "season".
function State.SetSeasonProgress(id: string?, state: Types.SeasonProgress?)
	seasonProgressId = id
	seasonProgress = state
	local p = profile
	if p and id ~= nil and state ~= nil then
		p.seasons[id] = state
	end
	fire("season")
end

-- The shared luck someone bought (nil when none runs) and the seconds since the server said so, so a
-- banner can count down between pushes.
function State.GetServerLuck(): (Types.ServerLuckState, number)
	local elapsed = if serverLuckAt > 0 then math.max(0, Workspace:GetServerTimeNow() - serverLuckAt) else 0
	return serverLuck, elapsed
end

-- Tutorial step (TutorialChanged) and the count toward a counted step.
function State.GetTutorial(): (number, number)
	local p = profile
	if p then
		return p.tutorialStep, p.tutorialCounter
	end
	return 1, 0
end

-- Field Notes step per world and objective counts (QuestsChanged); also readable from the profile.
function State.GetQuests(): Types.QuestState
	local p = profile
	if p then
		return { fieldNotes = p.quests.fieldNotes, progress = p.quests.progress }
	end
	return { fieldNotes = {}, progress = {} }
end

-- Applies a daily/weekly quest snapshot (GetDailyQuests result or a DailyQuestsChanged push): the two
-- period tables go into the profile mirror, the reset instants are remembered, and "quests" fires.
function State.SetDailyQuests(snapshot: DailyQuestsSnapshot)
	dailyResetsAt = snapshot.dailyResetsAt
	weeklyResetsAt = snapshot.weeklyResetsAt
	local p = profile
	if p then
		p.quests.daily = snapshot.daily
		p.quests.weekly = snapshot.weekly
	end
	fire("quests")
end

-- When the daily and the weekly set roll over, on the server wall clock (compare with State.Now()).
function State.GetQuestResets(): (number, number)
	return dailyResetsAt, weeklyResetsAt
end

-- Active power-ups as end times on the server wall clock; compare with State.Now().
function State.GetBuffs(): { [string]: number }
	return buffs
end

-- The current Peddler visit, or nil between visits.
function State.GetPeddler(): Types.PeddlerVisit?
	return peddler
end

-- When the next Peddler visit lands, on the server wall clock (compare with State.Now()); 0 while unknown.
function State.GetPeddlerNext(): number
	return peddlerNextAt
end

-- A late joiner's GetPeddler answer (the visit in progress, or nil, and when the next one lands); a push that
-- already arrived is newer and wins.
function State.SeedPeddler(visit: Types.PeddlerVisit?, nextAt: number)
	if peddlerPushed then
		return
	end
	peddler = visit
	peddlerNextAt = nextAt
	fire("peddler")
end

function State.GetLuck(): number
	return luck
end

-- Friends in this server and the Friend Boost they give (a fraction), as the server last said.
function State.SetFriends(count: number, boost: number)
	friendCount = count
	friendBoost = boost
	fire("friends")
end

function State.GetFriends(): (number, number)
	return friendCount, friendBoost
end

-- Whether the player starred `species` in the Alien Index, as the server last said (the profile, then FavoritesChanged).
function State.IsFavorite(species: string): boolean
	local p = profile
	return p ~= nil and p.favorites[species] == true
end

-- The server's whole favourites map (FavoritesChanged, or the ok of SetFavorite): replaces the mirror. Shown by the Codex through its "codex" topic.
function State.SetFavorites(favorites: { [string]: boolean })
	local p = profile
	if p then
		p.favorites = favorites
		fire("codex")
	end
end

-- Mirrors the server's codex write for a catch the server just confirmed (the CaptureHit result is
-- authoritative; this only keeps the local copy current until the next full profile).
function State.ApplyCatch(species: string, overlay: Types.Overlay)
	local p = profile
	if not p then
		return
	end
	local entry = p.codex[species]
	if not entry then
		entry = { count = 0, bestOverlay = "None", firstCaughtAt = 0 }
		p.codex[species] = entry
	end
	if entry.count == 0 then
		entry.firstCaughtAt = Workspace:GetServerTimeNow()
	end
	entry.count += 1
	local rank = table.find(Overlays.Order, overlay) or 0
	local bestRank = table.find(Overlays.Order, entry.bestOverlay) or 0
	if rank > bestRank then
		entry.bestOverlay = overlay
	end
	fire("codex")
end

-- Visiting (milestone 42e) ----------------------------------------------------

-- The server's HomeView (a push, or the GetVisit answer): the home planet this client is looking at, or nil when
-- it looks at its own. A refresh of the same home carries the same ownerId. Fires "visit", on which the renderers
-- redraw and the bootstrap toasts the arrival and the return.
function State.SetHomeView(view: Types.HomeView?)
	homeView = view
	fire("visit")
end

function State.GetHomeView(): Types.HomeView?
	return homeView
end

-- Whether the client is looking at someone else's home (a view is set).
function State.IsVisiting(): boolean
	return homeView ~= nil
end

-- A guest is anyone not standing at their own camp: visiting a home, or in a place that is not the world their
-- ship is on (Studio's /world in the home place).
function State.IsGuest(): boolean
	if homeView ~= nil then
		return true
	end
	local p = profile
	return p ~= nil and Place.WorldId() ~= p.world.current
end

-- The house grid to draw: the viewed home's items while visiting, else the player's own.
function State.HomeItems(): { [string]: Types.HomeItem }
	local view = homeView
	if view then
		return view.items
	end
	local p = profile
	return if p then p.home.items else {}
end

-- The aliens on display to draw: the viewed home's while visiting, else every record of the player's own with a
-- habitat set (uid -> record).
function State.DisplayedAliens(): { [string]: Types.AlienRecord }
	local view = homeView
	if view then
		return view.displayed
	end
	local out: { [string]: Types.AlienRecord } = {}
	local p = profile
	if p then
		for uid, record in pairs(p.aliens) do
			if record.habitat ~= nil then
				out[uid] = record
			end
		end
	end
	return out
end

-- The worlds whose ship hulls stand in the hangar, ascending: the viewed home's while visiting, else the numeric
-- keys of the player's own outposts table.
function State.LaunchedWorlds(): { number }
	local view = homeView
	if view then
		return view.launchedWorlds
	end
	local ids: { number } = {}
	local p = profile
	if p then
		for key in pairs(p.world.outposts) do
			local id = tonumber(key)
			if id ~= nil then
				table.insert(ids, id)
			end
		end
	end
	table.sort(ids)
	return ids
end

-- Server-synced wall clock, comparable with ModuleProgress.updatedAt (os.time() on the server).
function State.Now(): number
	return Workspace:GetServerTimeNow()
end

function State.OnChanged(topic: Topic, fn: () -> ()): RBXScriptConnection
	return changed.Event:Connect(function(fired: Topic)
		if fired == topic or fired == "profile" then
			fn()
		end
	end)
end

-- One pull of the mailbox, seeded into the profile that is already in: the letters unless a push already landed
-- (it is newer and wins), and the visitors, which no push carries. A failed or malformed call leaves the profile's
-- own copy. Runs in its own thread: the boot pull, and State.RefreshVisitors.
local function pullMail()
	local ok, answer = pcall(function(): any
		return Net.func("GetMail"):InvokeServer()
	end)
	if not ok or type(answer) ~= "table" or not profile then
		return
	end
	local reply = answer :: { mail: { Types.MailItem }?, visitors: { Types.Visitor }? }
	local visitors = reply.visitors
	if type(visitors) == "table" then
		profile.home.visitors = visitors
	end
	local mail = reply.mail
	if not mailPushed and type(mail) == "table" then
		profile.home.mail = mail
	end
	fire("mail")
end

-- Asks the server for the Visitor Book again (a visitor just came in; no push carries the book, so the Mail screen
-- would show the old names until the next load). Fires "mail" when the answer lands.
function State.RefreshVisitors()
	task.spawn(pullMail)
end

-- The id of the season running now, or nil.
local function currentSeasonId(): string?
	local current = State.GetSeason()
	return if current then current.season.id else nil
end

-- One pull of the saved track for the season running now. A malformed or failed answer leaves the mirror; a push
-- that landed while the call was out is newer and wins. Runs in its own thread: the boot pull, and every change of
-- season.
local function pullSeasonProgress()
	local seq = seasonProgressSeq
	local ok, id, state = pcall(function(): (any, any)
		return Net.func("GetSeasonProgress"):InvokeServer()
	end)
	if not ok or seq ~= seasonProgressSeq then
		return
	end
	if type(id) == "string" and type(state) == "table" then
		State.SetSeasonProgress(id, state :: Types.SeasonProgress)
	elseif id == nil then
		State.SetSeasonProgress(nil, nil) -- no season runs: the old track is not shown
	end
end

-- The season may have moved (a push, the boot answer, or the clock crossing a window's edge): announce it once on
-- "season" and fetch the track for the new one. A push or an answer is announced even when the id is the same
-- (`force`: the override changed under it, and the first value must reach the listeners).
local function seasonMoved(force: boolean)
	local id = currentSeasonId()
	if id == seasonSeen and not force then
		return
	end
	seasonSeen = id
	fire("season")
	task.spawn(pullSeasonProgress)
end

-- A full profile copy the bootstrap did not adopt (the second of the join push and the boot pull): its records are the ones
-- already held, but the server baselined its shadow for it, so its number is the one the next delta follows. Without this the
-- next change read as a gap and pulled the snapshot for nothing (Studio 2026-10-14, the first catch: "had delta 2, got 4").
function State.AdoptAliensSeq(seq: number?)
	if type(seq) == "number" then
		aliensSeq = math.max(aliensSeq, seq)
	end
end

-- The server's alien list snapshot (the GetAliens answer) replaces the records and stations and sets the number the next delta
-- must follow. An answer older than what is applied is dropped.
local function setAliens(snapshot: Types.AliensSnapshot)
	local p = profile
	if not p or snapshot.seq < aliensSeq then
		return
	end
	p.aliens = snapshot.aliens
	p.stations = snapshot.stations
	aliensSeq = snapshot.seq
	fire("stations")
end

-- One pull of the snapshot after a gap. A failed or empty answer changes nothing: the next delta finds the gap again.
local function pullAliens(have: number, got: number)
	if pullingAliens then
		return
	end
	pullingAliens = true
	task.spawn(function()
		local ok, answer = pcall(function(): any
			return Net.func("GetAliens"):InvokeServer()
		end)
		pullingAliens = false
		if not ok or type(answer) ~= "table" or type((answer :: any).seq) ~= "number" then
			return
		end
		setAliens(answer :: Types.AliensSnapshot)
		if RunService:IsStudio() then
			print(("[%s] client: alien list gap (had delta %d, got %d); pulled the snapshot at %d"):format(Config.WorkingTitle, have, got, aliensSeq))
		end
	end)
end

-- One AliensDelta from the server: applied when it is the next in the sequence, dropped when it was already applied, and a
-- gap (a delta was missed) pulls the snapshot instead. Applying changes the mirror tables in place and fires "stations" for the
-- screens, as the whole-list push did.
local function applyAliensDelta(delta: Types.AliensDelta)
	local p = profile
	if not p then
		return
	end
	local verdict = AlienDelta.Classify(aliensSeq, delta.seq)
	if verdict == "Gap" then
		pullAliens(aliensSeq, delta.seq)
		return
	end
	if verdict == "Stale" then
		return
	end
	AlienDelta.Apply(p, delta)
	aliensSeq = delta.seq
	if not AlienDelta.IsEmpty(delta) then
		fire("stations")
	end
end

-- Connects the server pushes. Each wait runs in its own thread so a remote the server has not
-- created yet never blocks the others.
function State.Start()
	if started then
		return
	end
	started = true
	task.spawn(function()
		Net.event("ScrapChanged").OnClientEvent:Connect(function(scrap: number)
			if profile then
				profile.scrap = scrap
				fire("scrap")
			end
		end)
	end)
	task.spawn(function()
		Net.event("AliensDelta").OnClientEvent:Connect(function(raw: any)
			if type(raw) == "table" and type((raw :: any).seq) == "number" then
				applyAliensDelta(raw :: Types.AliensDelta)
			end
		end)
	end)
	task.spawn(function()
		-- The server's codex entry for one species after a grant (a catch, an egg, a gift, a shop alien, a dev grant): the whole entry,
		-- so it replaces the local copy (ApplyCatch may have mirrored the same catch a moment earlier).
		Net.event("CodexChanged").OnClientEvent:Connect(function(species: any, entry: any)
			if profile and type(species) == "string" and type(entry) == "table" and type(entry.count) == "number" then
				profile.codex[species] = { count = entry.count, bestOverlay = entry.bestOverlay or "None", firstCaughtAt = entry.firstCaughtAt or 0 }
				fire("codex")
			end
		end)
	end)
	task.spawn(function()
		-- Species mastery (data/Mastery): the server's whole block after every change (a size band, an Elder copy, a Set paid). The mirror takes it as it is.
		Net.event("MasteryChanged").OnClientEvent:Connect(function(block: any)
			if profile and type(block) == "table" and type(block.bands) == "table" and type(block.elder) == "table" and type(block.setsClaimed) == "table" then
				profile.mastery = block :: Types.MasteryState
				fire("mastery")
			end
		end)
	end)
	if Flags.AlienIndex then
		task.spawn(function()
			Net.event("FavoritesChanged").OnClientEvent:Connect(function(map: any)
				if type(map) == "table" then
					local clean: { [string]: boolean } = {}
					for id, value in pairs(map) do
						if type(id) == "string" and value == true then
							clean[id] = true
						end
					end
					State.SetFavorites(clean)
				end
			end)
		end)
	end
	task.spawn(function()
		Net.event("WorldChanged").OnClientEvent:Connect(function(current: number, unlocked: { number })
			if profile then
				profile.world.current = current
				profile.world.unlocked = unlocked
				fire("world")
			end
		end)
		Net.event("ModulesChanged").OnClientEvent:Connect(function(worldId: number, modules: { [string]: Types.ModuleProgress })
			if profile then
				profile.modules[tostring(worldId)] = modules
				fire("modules")
			end
		end)
	end)
	task.spawn(function()
		Net.event("InventoryChanged").OnClientEvent:Connect(function(inventory: { keyMaterials: { [string]: number }, lures: { [string]: number }, powerUps: { [string]: number }, items: { [string]: number } })
			if profile then
				profile.inventory = inventory
				fire("inventory")
			end
		end)
	end)
	task.spawn(function()
		Net.event("GearChanged").OnClientEvent:Connect(function(gear: { boots: boolean, hoverboard: boolean, glider: boolean, jetBoost: boolean, radar: number })
			if profile then
				profile.gear = gear
				fire("gear")
			end
		end)
	end)
	task.spawn(function()
		-- BuffsChanged carries seconds remaining per active power-up; stored as end times so the client
		-- can count down between pushes with State.Now().
		Net.event("BuffsChanged").OnClientEvent:Connect(function(remaining: { [string]: number })
			local now = Workspace:GetServerTimeNow()
			local next: { [string]: number } = {}
			for id, seconds in pairs(remaining) do
				next[id] = now + seconds
			end
			buffs = next
			fire("buffs")
		end)
	end)
	task.spawn(function()
		Net.event("PeddlerChanged").OnClientEvent:Connect(function(visit: Types.PeddlerVisit?, nextAt: number?)
			peddlerPushed = true
			peddler = visit
			peddlerNextAt = if type(nextAt) == "number" then nextAt else 0
			fire("peddler")
		end)
	end)
	task.spawn(function()
		Net.event("GiftsChanged").OnClientEvent:Connect(function(state: Types.GiftState)
			gifts = state
			if profile then
				profile.gifts.daysPlayed = state.daysPlayed
				profile.gifts.claimed = state.claimed
				profile.spins.free = state.freeSpins
				profile.spins.banked = state.bankedSpins
			end
			fire("gifts")
		end)
	end)
	task.spawn(function()
		Net.event("ShowerChanged").OnClientEvent:Connect(function(state: Types.ShowerState)
			shower = state
			showerAt = Workspace:GetServerTimeNow()
			fire("shower")
		end)
	end)
	task.spawn(function()
		Net.event("CatchRushChanged").OnClientEvent:Connect(function(state: Types.CatchRushState)
			rush = state
			rushAt = Workspace:GetServerTimeNow()
			fire("rush")
		end)
	end)
	task.spawn(function()
		Net.event("TutorialChanged").OnClientEvent:Connect(function(step: number, counter: number)
			if profile then
				profile.tutorialStep = step
				profile.tutorialCounter = counter
				fire("tutorial")
			end
		end)
	end)
	task.spawn(function()
		Net.event("QuestsChanged").OnClientEvent:Connect(function(state: Types.QuestState)
			if profile then
				profile.quests.fieldNotes = state.fieldNotes
				profile.quests.progress = state.progress
				fire("quests")
			end
		end)
	end)
	task.spawn(function()
		Net.event("LuckChanged").OnClientEvent:Connect(function(value: number)
			luck = value
			fire("luck")
		end)
	end)
	task.spawn(function()
		Net.event("SettingsChanged").OnClientEvent:Connect(function(state: Types.SettingsState)
			settings = settingsWithDefaults(state)
			if profile then
				profile.settings = settings
			end
			fire("settings")
		end)
	end)
	task.spawn(function()
		Net.event("SeenChanged").OnClientEvent:Connect(function(state: Types.SeenState)
			State.SetSeen(state)
		end)
	end)
	task.spawn(function()
		Net.event("RateChanged").OnClientEvent:Connect(function(state: Types.CampState)
			rate = state
			ratePushed = true
			fire("rate")
		end)
	end)
	task.spawn(function()
		Net.event("PurchasesChanged").OnClientEvent:Connect(function(state: Types.PurchasesState)
			State.SetPurchases(state)
		end)
	end)
	task.spawn(function()
		Net.event("StorageChanged").OnClientEvent:Connect(function(state: Types.StorageState)
			State.SetStorage(state)
		end)
	end)
	task.spawn(function()
		Net.event("ServerLuckChanged").OnClientEvent:Connect(function(state: Types.ServerLuckState)
			serverLuck = state
			serverLuckAt = Workspace:GetServerTimeNow()
			fire("serverLuck")
		end)
	end)
	task.spawn(function()
		-- Every client gets every player's followers; only the local player's own list is kept here (the
		-- companion renderer draws everyone's from the same push). The rows' order is the slot order. The push
		-- also names the uid the owner rides (nil on foot), kept the same way.
		Net.event("CompanionsChanged").OnClientEvent:Connect(function(snapshot: Types.CompanionsSnapshot)
			if profile and snapshot.userId == Players.LocalPlayer.UserId then
				local uids: { string } = {}
				for _, row in ipairs(snapshot.rows) do
					table.insert(uids, row.uid)
				end
				profile.companions = uids
				riding = snapshot.riding
				slotRiding = snapshot.slotMount
				fire("companions")
				fire("mounts")
			end
		end)
	end)
	task.spawn(function()
		-- The mount slot's owned mounts and remembered pick (MountsChanged, on load and on a grant or a pick).
		Net.event("MountsChanged").OnClientEvent:Connect(function(mounts: Types.MountsState)
			if profile and type(mounts) == "table" and type(mounts.owned) == "table" then
				profile.mounts = mounts
				fire("mounts")
			end
		end)
	end)
	task.spawn(function()
		-- The weekly rotation's shift: a push whenever the week or the shift changes, and one pull for a
		-- client that joined after the last push (a push that already arrived is newer and wins).
		Net.event("WeeklyChanged").OnClientEvent:Connect(function(offset: number)
			weeklyOffset = offset
			weeklyKnown = true
			fire("weekly")
		end)
		local ok, answer = pcall(function(): any
			return Net.func("GetWeekly"):InvokeServer()
		end)
		if ok and not weeklyKnown and type(answer) == "number" then
			weeklyOffset = answer
			weeklyKnown = true
			fire("weekly")
		end
	end)
	task.spawn(function()
		-- The seasonal event (data/Seasons): the season itself is a function of the clock and the override, so the
		-- server pushes only the override (SeasonChanged, nil for the calendar) and one pull seeds a client that joined
		-- after the last push (a push that already landed is newer and wins). Either way the first value is silent
		-- for the bootstrap's toasts: HasSeason turns true with it.
		Net.event("SeasonChanged").OnClientEvent:Connect(function(override: string?)
			seasonPushed = true
			seasonOverride = if type(override) == "string" then override else nil
			seasonKnown = true
			seasonMoved(true)
		end)
		local ok, answer = pcall(function(): any
			return Net.func("GetSeason"):InvokeServer()
		end)
		if not seasonPushed then
			if ok then
				seasonOverride = if type(answer) == "string" then answer else nil
			end
			seasonKnown = true
			seasonMoved(true)
		end
	end)
	task.spawn(function()
		-- The track's counts and claims: pushed whenever they change; the pull seeds the mirror at boot.
		Net.event("SeasonProgressChanged").OnClientEvent:Connect(function(seasonId: string, state: Types.SeasonProgress)
			if type(seasonId) ~= "string" or type(state) ~= "table" then
				return
			end
			seasonProgressSeq += 1
			State.SetSeasonProgress(seasonId, state)
		end)
		pullSeasonProgress()
	end)
	task.spawn(function()
		-- A window's start or end by the calendar needs no push to show: the season is computed from the clock, so
		-- this loop only notices the id changed ("season" fires, the track is pulled again).
		seasonSeen = currentSeasonId()
		while true do
			task.wait(SEASON_POLL_SECONDS)
			seasonMoved(false)
		end
	end)
	task.spawn(function()
		-- The house grid (data/HomeBuild): every change the server accepts comes back as the whole item table
		-- (uid -> item), which replaces the profile's copy; the HomeRenderer and the Build screen redraw on "home".
		Net.event("HomeChanged").OnClientEvent:Connect(function(items: { [string]: Types.HomeItem })
			homePushed = true
			if profile then
				profile.home.items = items
				fire("home")
			end
		end)
	end)
	task.spawn(function()
		-- One pull for a client that joined after the last push, seeded into the profile that is already in; a push
		-- that arrived first is newer and wins. A failed call leaves the profile's own copy.
		local ok, answer = pcall(function(): any
			return Net.func("GetHome"):InvokeServer()
		end)
		if ok and not homePushed and type(answer) == "table" and profile then
			profile.home.items = answer :: { [string]: Types.HomeItem }
			fire("home")
		end
	end)
	task.spawn(function()
		-- The mailbox (data/Mail): every change to the letters comes back as the whole list (newest last), which
		-- replaces the profile's copy; the Mail screen redraws on "mail". The Visitor Book rides only the pull.
		Net.event("MailChanged").OnClientEvent:Connect(function(mail: { Types.MailItem })
			mailPushed = true
			if profile then
				profile.home.mail = mail
				fire("mail")
			end
		end)
	end)
	task.spawn(pullMail)
	task.spawn(function()
		-- The home someone else is viewing (HomeView): set, refreshed or cleared (nil) by the server. One pull for a
		-- client that joined after the last push (a teleported visitor, a rejoin); a push that already landed is newer
		-- and wins. nil answers (your own home) and failed calls change nothing.
		Net.event("HomeView").OnClientEvent:Connect(function(view: Types.HomeView?)
			visitPushed = true
			State.SetHomeView(view)
		end)
		local ok, answer = pcall(function(): any
			return Net.func("GetVisit"):InvokeServer()
		end)
		if ok and not visitPushed and type(answer) == "table" then
			State.SetHomeView(answer :: Types.HomeView)
		end
	end)
end

return State
