--!strict
-- ServerScriptService.Server.Services.Economy: the camp. Owns every mutation of station seating,
-- module gates and assembly, pays station income into profiles on a fixed tick, settles offline time
-- on join, and pushes each result to the owning client. All the maths comes from the shared
-- ReplicatedStorage.Shared.Economy module so the client extrapolates with the same formulas; this
-- service only decides when the real profile changes. Clients send module ids and nothing else.
-- It is also the one door an alien enters a profile through (GrantAlien): a wild catch from Catching
-- and a Peddler egg both write the record, the codex and the Scrap here, then seat the newcomer and
-- report the catch to Quests for the Field Notes and to the Tutorial, which also hears every module
-- start (both gates paid) and completion from here.
-- Growth (data/Growth) is paid here too: every income tick adds its seconds of worked time to each seated
-- alien, a rejoin adds the time away (capped like offline Scrap) to the aliens that were seated at leave,
-- and a record that crosses a stage is told to the client (AlienGrew, or the offline summary's grown list).
-- The records and the seats reach the client as one snapshot on join and then as AliensDelta events (AlienSync); every push
-- site below calls pushStations after its PlayerData.Update, which sends the one delta that update made.
-- Fusion (data/Fusion) lives here too, because this service owns the records and the seats: Fuse spends
-- DuplicatesPerLevel spare copies of one species to raise the best copy's level by one, unseating any seated
-- copy it consumes and reseating the freed slots (the FuseSpecies remote). A follower (a uid in
-- profile.companions) counts like a seated copy for fodder order and leaves the list when it is consumed; the
-- followers are redrawn through Companions.Push. A fusion is not a catch: the codex, the Scrap and the quests
-- never hear it.
-- A companion is never seated: seatNewcomer and reseatAll skip the uids in profile.companions, so their station
-- and slot stay nil (the Companions service owns that list; it requires nothing that requires this module).
-- An alien on display in a home habitat (record.habitat set, the Habitats service owns that field) is skipped the
-- same way and counts like a seated copy for fusion fodder order; Habitats requires this module, never the reverse.
-- Storage (data/Storage, Shared/StorageMath, milestones 50 and 50b): a profile holds a limited number of alien records,
-- because the save is one DataStore value with a hard size limit, and the limit grows with progress: the cap is
-- StorageMath.CapFor over the ship modules finished (every world), the Storage Bay level bought with Scrap
-- (BuyStorageBay) and the StorageBoost pass, under the absolute Storage.HardCap. The client is told the cap on join and
-- whenever it moves (StorageChanged). GrantAlien at the cap adds no record and pays the tier's release
-- value instead (GrantResult.overflowScrap); everything else a catch does still happens. Release (the ReleaseAliens
-- remote) and ReleaseTier (ReleaseAllOfTier) delete resting records for the same Scrap. Neither touches an alien that
-- works at a station, follows the player or is on display, so no seat, follower or display ever needs repair.
-- Robux (Monetization) reaches the camp three ways: the alien and slots granters registered at Init
-- (a Starter Pack Rare, +1 slot on every station), the Auto Optimize pass (the crew is reseated after
-- every newcomer). (The Longer Offline pass was withdrawn on 2026-10-07; resting in the game, data/Afk, is the long stretch now.)

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.types.Types)
local Config = require(Shared.data.Config)
local Species = require(Shared.data.Species)
local Tiers = require(Shared.data.Tiers)
local Sizes = require(Shared.data.Sizes)
local Overlays = require(Shared.data.Overlays)
local Modules = require(Shared.data.Modules)
local Jobs = require(Shared.data.Jobs)
local GrowthData = require(Shared.data.Growth)
local FusionData = require(Shared.data.Fusion)
local StorageData = require(Shared.data.Storage)
local ActiveBonusData = require(Shared.data.ActiveBonus)
local ActiveBonusMath = require(Shared.ActiveBonusMath)
local CrewComboData = require(Shared.data.CrewCombo)
local CrewComboMath = require(Shared.CrewComboMath)
local Flags = require(Shared.data.Flags)
local AnalyticsData = require(Shared.data.Analytics)
local Economy = require(Shared.Economy)
local ModuleQueue = require(Shared.ModuleQueue)
local Growth = require(Shared.Growth)
local StorageMath = require(Shared.StorageMath)
local Net = require(Shared.Net)
local WorldStats = require(Shared.WorldStats)
local PlayerData = require(script.Parent.PlayerData)
local ShipCelebration = require(script.Parent.ShipCelebration)
local AlienSync = require(script.Parent.AlienSync)
local Analytics = require(script.Parent.Analytics)
local Buffs = require(script.Parent.Buffs)
local Friends = require(script.Parent.Friends)
local WorldClock = require(script.Parent.WorldClock)
local Quests = require(script.Parent.Quests)
local Tutorial = require(script.Parent.Tutorial)
local Spawner = require(script.Parent.Spawner)
local Monetization = require(script.Parent.Monetization)
local Companions = require(script.Parent.Companions)
local Mounts = require(script.Parent.Mounts)
local Mastery = require(script.Parent.Mastery)
local Flight = require(script.Parent.Parent.Flight)

local EconomyService = {}

local REMOTE_RATE_PER_SECOND = 4 -- ModulePay, ModuleInsertKey and StationOptimize calls per player per second
local FUSE_RATE_PER_SECOND = Config.FuseRatePerSecond -- FuseSpecies calls per player per second (the client paces itself under it, Config.FuseCallGapSeconds)
local RELEASE_RATE_PER_SECOND = 2 -- ReleaseAliens and ReleaseAllOfTier calls per player per second
local STORAGE_RATE_PER_SECOND = 2 -- BuyStorageBay calls per player per second
local STARTING_LEVEL = 1 -- GrantAlien writes every record at this level; fusion cap is this plus Fusion.MaxFusionLevels

local carries: { [number]: number } = {} -- fractional Scrap not yet paid out, by UserId
-- Settled on join and handed over when the client asks (ClaimOfflineSummary), because a push at load
-- time can arrive before the client's scripts are listening.
local pendingOffline: { [number]: Types.OfflineSummary } = {}

-- Active-play bonus (data/ActiveBonus): the server time each player's crew boost ends. Session state only: never saved, never
-- read from the client. The player attribute is a read-only mirror for the HUD chip (a client cannot write it to the server).
local boostUntil: { [number]: number } = {}

local function startBoost(player: Player)
	local until_ = ActiveBonusMath.Refresh(workspace:GetServerTimeNow(), ActiveBonusData.BoostSeconds)
	boostUntil[player.UserId] = until_
	player:SetAttribute(ActiveBonusData.AttributeName, until_)
end

-- Pushes -----------------------------------------------------------------

local function pushScrap(player: Player, profile: Types.Profile)
	Net.event("ScrapChanged"):FireClient(player, profile.scrap)
end

-- The camp rate with the station factor the income tick applies (Buffs.StationMultiplier), so the HUD shows what is paid.
local function pushRate(player: Player, profile: Types.Profile)
	local state = Economy.campState(profile)
	state.multiplier = Buffs.StationMultiplier(player)
	Net.event("RateChanged"):FireClient(player, state)
end

-- Tells the client what changed in the records and the seats since it was last told: one AliensDelta for the whole update
-- (AlienSync diffs the live profile against what the client holds), nothing when nothing changed.
local function pushStations(player: Player, profile: Types.Profile)
	AlienSync.Flush(player, profile)
end

local function pushModules(player: Player, profile: Types.Profile)
	local worldId = profile.world.current
	Net.event("ModulesChanged"):FireClient(player, worldId, profile.modules[tostring(worldId)] or {})
end

local function pushInventory(player: Player, profile: Types.Profile)
	Net.event("InventoryChanged"):FireClient(player, profile.inventory)
end

-- Analytics only: how many modules this profile has ever finished, across worlds.
local function completedModuleCount(profile: Types.Profile): number
	local count = 0
	for _, world in pairs(profile.modules) do
		for _, state in pairs(world) do
			if state.completedAt ~= nil then
				count += 1
			end
		end
	end
	return count
end

-- Analytics only: a finished module, and for the first one this profile ever finished, the seconds since
-- firstSeen. Modules usually finish one at a time; with an order waiting (Shared/ModuleQueue) one settlement can finish
-- several, all already written on the profile: `laterInBatch` is how many of them come after this one, so the first
-- module is still counted once and the first ship is reported by the batch's last module only.
local function reportModuleComplete(player: Player, worldId: number, moduleId: string, laterInBatch: number)
	Analytics.Event(player, AnalyticsData.Events.ModuleComplete, 1, { moduleId = moduleId, worldId = tostring(worldId) })
	local profile = PlayerData.Get(player)
	if profile and completedModuleCount(profile) - laterInBatch == 1 then
		Analytics.Event(player, AnalyticsData.Events.FirstModuleSeconds, os.time() - profile.firstSeen)
	end
	-- The first ship (Shared Economy.isFirstShip, under tests/Economy.spec.luau): the first world's last module.
	if profile and laterInBatch == 0 and Economy.isFirstShip(profile, worldId) then
		Analytics.Event(player, AnalyticsData.Events.FirstShipSeconds, os.time() - profile.firstSeen)
	end
end

-- Storage cap (data/Storage, Shared/StorageMath) --------------------------

-- The cap and its parts for this player now: the modules finished in every world, the Storage Bay level and the pass.
-- The pass is read live (Monetization.OwnsPass), like AutoOptimize and the extra companion slot.
local function storageParts(player: Player, profile: Types.Profile): StorageMath.Parts
	return StorageMath.Parts(StorageMath.CompletedIds(profile.modules), profile.storage.bayLevel, Monetization.OwnsPass(player, StorageData.PassItem))
end

local function storageCap(player: Player, profile: Types.Profile): number
	return storageParts(player, profile).cap
end

-- Tells the client the cap and the Storage Bay level. `gained` is how much a finished module raised the cap, for the
-- client's toast; nil for every other reason (join, a bought level, the pass).
local function pushStorage(player: Player, profile: Types.Profile, gained: number?)
	local state: Types.StorageState = { cap = storageCap(player, profile), bayLevel = profile.storage.bayLevel, gained = gained }
	Net.event("StorageChanged"):FireClient(player, state)
end

-- Modules just finished (`completed`, already written on the profile) can raise the cap: push the new cap with the rise,
-- measured against the cap the player had without them. The rise is 0 when a module has no data/Storage row or the
-- hard cap already holds.
local function pushStorageAfterModules(player: Player, completed: { string })
	local profile = PlayerData.Get(player)
	if not profile or #completed == 0 then
		return
	end
	local before: { string } = {}
	for _, id in ipairs(StorageMath.CompletedIds(profile.modules)) do
		if not table.find(completed, id) then
			table.insert(before, id)
		end
	end
	local hasPass = Monetization.OwnsPass(player, StorageData.PassItem)
	local wasCap = StorageMath.CapFor(before, profile.storage.bayLevel, hasPass)
	local nowCap = storageCap(player, profile)
	pushStorage(player, profile, if nowCap > wasCap then nowCap - wasCap else nil)
end

-- The Tutorial hears a module whose clock started because the one before it finished (an order waiting in the queue,
-- Shared/ModuleQueue), as it hears one started by a payment: for each finished module, the next one if it is running.
local function reportQueueStarts(player: Player, worldId: number, completed: { string })
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	local defs = Economy.moduleDefs(worldId)
	for index, def in ipairs(defs) do
		local nextDef = defs[index + 1]
		local nextState = if nextDef then Economy.moduleState(profile, worldId, nextDef.id) else nil
		if nextDef and nextState and nextState.started and table.find(completed, def.id) then
			Tutorial.OnModuleStarted(player, nextDef.id)
		end
	end
end

-- Tells the client about each module that just finished, and the Tutorial (a moduleComplete step). A finished module
-- can also raise the alien storage cap.
local function announceCompleted(player: Player, worldId: number, completed: { string })
	for index, moduleId in ipairs(completed) do
		Net.event("ModuleCompleted"):FireClient(player, worldId, moduleId)
		Tutorial.OnModuleComplete(player, moduleId)
		Mounts.OnModuleComplete(player, moduleId) -- a module can grant a mount (data/Mounts Slot grantOnModule)
		reportModuleComplete(player, worldId, moduleId, #completed - index)
	end
	reportQueueStarts(player, worldId, completed)
	if Flags.EconTrial and #completed > 0 then
		-- A finished module may have opened slots and seated waiting aliens (fillOpenSlots): the client hears the seats and the rate.
		local profile = PlayerData.Get(player)
		if profile then
			pushStations(player, profile)
			pushRate(player, profile)
		end
	end
	pushStorageAfterModules(player, completed)
	ShipCelebration.OnModulesCompleted(player, worldId, completed) -- after the commit; a no-op unless the ship is now complete and the flag is on
end

-- Everything a seating change touches: who stands where, the rates, and the re-based progress.
local function pushCamp(player: Player, profile: Types.Profile)
	pushStations(player, profile)
	pushRate(player, profile)
	pushModules(player, profile)
end

-- Server-wide banner for catches of Config.AnnounceMinTier and above, so rarity is read out to everyone.
local function announceCatch(player: Player, species: string, tier: Types.Tier, overlay: Types.Overlay)
	local rank = table.find(Tiers.Order, tier) or 0
	local minRank = table.find(Tiers.Order, Config.AnnounceMinTier) or math.huge
	if rank < minRank then
		return
	end
	local note: Types.Announcement = { kind = "catch", playerName = player.DisplayName, species = species, tier = tier, overlay = overlay }
	Net.event("Announcement"):FireAllClients(note)
end

-- Module state -----------------------------------------------------------

local function ensureModuleState(profile: Types.Profile, worldId: number, moduleId: string): Types.ModuleProgress
	local key = tostring(worldId)
	local world = profile.modules[key]
	if not world then
		world = {}
		profile.modules[key] = world
	end
	local state = world[moduleId]
	if not state then
		local fresh: Types.ModuleProgress = { scrapPaid = 0, keyPaid = 0, progress = 0, started = false, completedAt = nil, updatedAt = os.time() }
		world[moduleId] = fresh
		state = fresh
	end
	return state
end

local function ensureWorldModules(profile: Types.Profile)
	local worldId = profile.world.current
	for _, def in ipairs(Economy.moduleDefs(worldId)) do
		ensureModuleState(profile, worldId, def.id)
	end
end

-- Once both gates are paid the clock starts; both sides extrapolate progress from updatedAt.
local function maybeStart(def: Modules.ModuleDef, state: Types.ModuleProgress)
	if state.started or not Economy.gatesPaid(def, state) then
		return
	end
	state.started = true
	state.progress = 0
	state.updatedAt = os.time()
end

-- The module `moduleId` when it takes Scrap and key parts now, and whether it is the active one: the active module, or
-- one ordered ahead while the modules before it are paid in full (Shared/ModuleQueue, Config.ModuleQueueSlots). Only
-- the active module's clock may start with a payment; an order starts when the module before it finishes.
local function payableModule(profile: Types.Profile, moduleId: string): (Modules.ModuleDef?, Types.ModuleProgress?, boolean)
	local worldId = profile.world.current
	local index, isActive = ModuleQueue.PayableIndex(profile, worldId, moduleId)
	if not index then
		return nil, nil, false
	end
	local def = Economy.moduleDefs(worldId)[index]
	return def, ensureModuleState(profile, worldId, def.id), isActive
end

-- Defined with the seating functions below; snapshotModules calls it when a finished module opens slots.
local fillOpenSlots: (profile: Types.Profile) -> number

-- Writes the active module's extrapolated progress into the profile so later extrapolation (here and
-- on the client) starts from now. Returns the ids of modules that finished in this call: the active one, and after it
-- each module that was ordered ahead and has also run its time (Shared/ModuleQueue.Settle: an order starts at the
-- finish time of the module before it, so a long absence can finish more than one).
local function snapshotModules(profile: Types.Profile): { string }
	local worldId = profile.world.current
	local completed = ModuleQueue.Settle(profile, worldId, os.time(), function(job: string): number
		return Economy.assemblySpeed(profile, job)
	end)
	for _, moduleId in ipairs(completed) do
		-- Free slot growth: a finished module can raise every station's slot count (never above the cap).
		-- Bought slots (station.bonus, the +1 slot pass) ride on top of the unlock and lift the cap with them.
		local def = Economy.moduleDef(worldId, moduleId)
		local unlocks = if def then def.unlocksSlots else nil
		if unlocks then
			for _, station in pairs(profile.stations) do
				local bonus = station.bonus or 0
				station.slots = math.clamp(math.max(station.slots, unlocks + bonus), 1, Config.StationMaxSlots + bonus)
			end
			if Flags.EconTrial then
				-- Round 17: the new slots are filled at once by the fastest aliens that were waiting, so the unlock is felt
				-- (a fresh-save run sat at +780/min with eight aliens idle until the player found Optimize). Nobody seated moves.
				fillOpenSlots(profile)
			end
		end
	end
	return completed
end

-- Seating ----------------------------------------------------------------
-- record.station / record.slot and station.assigned always agree: slot is the index in assigned.

-- The station for this job when it exists and has a free slot.
local function openStation(profile: Types.Profile, job: string): Types.StationState?
	local station = profile.stations[job]
	if station and #station.assigned < station.slots then
		return station
	end
	return nil
end

local function assign(record: Types.AlienRecord, station: Types.StationState, job: Types.Job)
	table.insert(station.assigned, record.uid)
	record.station = job
	record.slot = #station.assigned
end

local function unassign(profile: Types.Profile, record: Types.AlienRecord)
	local job = record.station
	record.station = nil
	record.slot = nil
	if not job then
		return
	end
	local station = profile.stations[job]
	if not station then
		return
	end
	local index = table.find(station.assigned, record.uid)
	if index then
		table.remove(station.assigned, index)
	end
	for slot, uid in ipairs(station.assigned) do
		local other = profile.aliens[uid]
		if other then
			other.slot = slot
		end
	end
end

-- Jobs this alien can work in this world, best first.
local function jobsOf(profile: Types.Profile, record: Types.AlienRecord): { Types.Job }
	local def = Species.ById[record.species]
	if not def then
		return {}
	end
	return Economy.jobsFor(def, Economy.unlockWorld(profile))
end

-- Seats the alien at the first of its jobs with a free slot. False when every one is full.
local function placeInOpenSlot(profile: Types.Profile, record: Types.AlienRecord, jobs: { Types.Job }): boolean
	-- Annotated local: the type checker widens an unannotated loop variable of a singleton union to string.
	for index = 1, #jobs do
		local job: Types.Job = jobs[index]
		local station = openStation(profile, job)
		if station then
			assign(record, station, job)
			return true
		end
	end
	return false
end

-- The slowest alien seated at any of these jobs, and its speed.
local function slowestWorker(profile: Types.Profile, jobs: { Types.Job }): (Types.AlienRecord?, number)
	local slowest: Types.AlienRecord? = nil
	local slowestSpeed = math.huge
	for _, job in ipairs(jobs) do
		local station = profile.stations[job]
		if station then
			for _, uid in ipairs(station.assigned) do
				local record = profile.aliens[uid]
				if record then
					local speed = Economy.workSpeed(record)
					if speed < slowestSpeed then
						slowest = record
						slowestSpeed = speed
					end
				end
			end
		end
	end
	return slowest, slowestSpeed
end

-- Whether this record follows the player (its uid is in profile.companions). A follower is never seated.
local function isCompanion(profile: Types.Profile, record: Types.AlienRecord): boolean
	return table.find(profile.companions, record.uid) ~= nil
end

-- Whether this record is off the crew: it follows the player or is on display in a home habitat. Such a record
-- is never seated.
local function isOffCrew(profile: Types.Profile, record: Types.AlienRecord): boolean
	return record.habitat ~= nil or isCompanion(profile, record)
end

-- A newcomer takes an open slot at its best job, or bumps the slowest worker it beats. The bumped
-- alien only looks for open slots, so one catch never cascades through the whole camp. A companion and an
-- alien on display are never seated.
local function seatNewcomer(profile: Types.Profile, record: Types.AlienRecord)
	if isOffCrew(profile, record) then
		return
	end
	local jobs = jobsOf(profile, record)
	if placeInOpenSlot(profile, record, jobs) then
		return
	end
	local slow, slowSpeed = slowestWorker(profile, jobs)
	if not slow or slowSpeed >= Economy.workSpeed(record) then
		return
	end
	unassign(profile, slow)
	placeInOpenSlot(profile, record, jobs)
	placeInOpenSlot(profile, slow, jobsOf(profile, slow))
end

-- Seats waiting aliens (no station, not a companion, not on display) in open slots, fastest first, each at its best job
-- with room. Nobody already seated moves. Returns how many were seated.
function fillOpenSlots(profile: Types.Profile): number
	local waiting: { Types.AlienRecord } = {}
	for _, record in pairs(profile.aliens) do
		if record.station == nil and not isOffCrew(profile, record) then
			table.insert(waiting, record)
		end
	end
	table.sort(waiting, function(a, b)
		local speedA, speedB = Economy.workSpeed(a), Economy.workSpeed(b)
		if speedA ~= speedB then
			return speedA > speedB
		end
		return a.uid < b.uid
	end)
	local seated = 0
	for _, record in ipairs(waiting) do
		if placeInOpenSlot(profile, record, jobsOf(profile, record)) then
			seated += 1
		end
	end
	return seated
end

-- Clears every station and reseats all aliens fastest first, each at its best job with room. Companions and
-- displayed aliens are left out: they keep no station and no slot.
local function reseatAll(profile: Types.Profile)
	for _, station in pairs(profile.stations) do
		table.clear(station.assigned)
	end
	local ordered: { Types.AlienRecord } = {}
	for _, record in pairs(profile.aliens) do
		record.station = nil
		record.slot = nil
		if not isOffCrew(profile, record) then
			table.insert(ordered, record)
		end
	end
	table.sort(ordered, function(a, b)
		local speedA, speedB = Economy.workSpeed(a), Economy.workSpeed(b)
		if speedA ~= speedB then
			return speedA > speedB
		end
		return a.uid < b.uid -- deterministic on ties
	end)
	for _, record in ipairs(ordered) do
		placeInOpenSlot(profile, record, jobsOf(profile, record))
	end
end

-- Remotes ----------------------------------------------------------------

-- Runs fn against the live profile inside PlayerData.Update. fn returns a refusal reason or nil.
local function mutate(player: Player, fn: (Types.Profile) -> string?): (boolean, string?)
	local reason: string? = nil
	local ok = PlayerData.Update(player, function(profile)
		reason = fn(profile)
	end)
	if not ok then
		return false, "NoProfile"
	end
	if reason then
		return false, reason
	end
	return true, nil
end

-- ModulePay(moduleId) -> (ok, reason). Reasons: BadArgs, RateLimited, InFlight (a launch or flight is in
-- progress: the profile already names the next world, so a payment would land on the wrong ship), NoProfile,
-- NotActive (not the player's active module, nor one that can be ordered ahead: Shared/ModuleQueue), AlreadyPaid, NotEnoughScrap.
local function onModulePay(player: Player, moduleId: any): (boolean, string?)
	if type(moduleId) ~= "string" then
		return false, "BadArgs"
	end
	if not Net.allow(player, "ModulePay", REMOTE_RATE_PER_SECOND) then
		return false, "RateLimited"
	end
	if Flight.IsInFlight(player.UserId) then
		return false, "InFlight"
	end
	local startedId: string? = nil -- the module whose clock started with this payment (the Tutorial hears it)
	local paid = 0 -- the Scrap this call took (Analytics)
	local ok, reason = mutate(player, function(profile)
		local def, state, isActive = payableModule(profile, moduleId)
		if not def or not state then
			return "NotActive"
		end
		local remaining = def.scrap - state.scrapPaid
		if remaining <= 0 then
			return "AlreadyPaid"
		end
		if profile.scrap < remaining then
			return "NotEnoughScrap"
		end
		profile.scrap -= remaining
		paid = remaining
		state.scrapPaid = def.scrap
		local wasStarted = state.started
		if isActive then
			maybeStart(def, state) -- an order waits: its clock starts when the module before it finishes (snapshotModules)
		end
		if state.started and not wasStarted then
			startedId = def.id
		end
		return nil
	end)
	if not ok then
		return false, reason
	end
	local profile = PlayerData.Get(player)
	if profile then
		pushScrap(player, profile)
		pushModules(player, profile)
		Analytics.Economy(player, "Sink", paid, profile.scrap, "ModulePay", AnalyticsData.Economy.Sinks.Module)
		Analytics.Milestone(player, AnalyticsData.Milestones.ModulePaid)
	end
	if startedId then
		Tutorial.OnModuleStarted(player, startedId)
	end
	return true
end

-- ModuleCancel(moduleId) -> (ok, reason). Takes back an order that has not started and refunds what it recorded as paid
-- (Shared/ModuleQueue.Cancel). Exactly once: the queue is settled first and the cancel runs in the same PlayerData.Update, a
-- single-threaded step with no yield, so a module that has just started on its own is refused (AlreadyStarted) and a module
-- that was cancelled is no longer queued (NotQueued) for any second call. The refund is in the profile before this returns.
-- Reasons: BadArgs, RateLimited, InFlight, NoProfile, NotQueued, AlreadyStarted.
local function onModuleCancel(player: Player, moduleId: any): (boolean, string?)
	if type(moduleId) ~= "string" then
		return false, "BadArgs"
	end
	if not Net.allow(player, "ModuleCancel", REMOTE_RATE_PER_SECOND) then
		return false, "RateLimited"
	end
	if Flight.IsInFlight(player.UserId) then
		return false, "InFlight"
	end
	local completed: { string } = {}
	local refund: ModuleQueue.Refund? = nil
	local ok, reason = mutate(player, function(profile)
		completed = snapshotModules(profile) -- the clock first: an order whose turn has come has started and cannot be cancelled
		local result, why = ModuleQueue.Cancel(profile, profile.world.current, moduleId)
		refund = result
		return why
	end)
	local profile = PlayerData.Get(player)
	if profile then
		if #completed > 0 or refund then
			pushModules(player, profile)
		end
		if refund then
			pushScrap(player, profile)
			pushInventory(player, profile)
		end
		if #completed > 0 then
			announceCompleted(player, profile.world.current, completed)
		end
	end
	if not ok then
		return false, reason
	end
	return true, nil
end

-- ModuleInsertKey(moduleId) -> (ok, reason). Reasons: BadArgs, RateLimited, InFlight (as ModulePay), NoProfile,
-- NotActive (not the player's active module, nor one that can be ordered ahead), AlreadyFull, NoMaterial.
local function onModuleInsertKey(player: Player, moduleId: any): (boolean, string?)
	if type(moduleId) ~= "string" then
		return false, "BadArgs"
	end
	if not Net.allow(player, "ModuleInsertKey", REMOTE_RATE_PER_SECOND) then
		return false, "RateLimited"
	end
	if Flight.IsInFlight(player.UserId) then
		return false, "InFlight"
	end
	local startedId: string? = nil -- the module whose clock started with these keys (the Tutorial hears it)
	local ok, reason = mutate(player, function(profile)
		local def, state, isActive = payableModule(profile, moduleId)
		if not def or not state then
			return "NotActive"
		end
		local missing = def.keyCount - state.keyPaid
		if missing <= 0 then
			return "AlreadyFull"
		end
		local held = profile.inventory.keyMaterials[def.keyMaterial] or 0
		local move = math.min(missing, held)
		if move <= 0 then
			return "NoMaterial"
		end
		profile.inventory.keyMaterials[def.keyMaterial] = held - move
		state.keyPaid += move
		local wasStarted = state.started
		if isActive then
			maybeStart(def, state)
		end
		if state.started and not wasStarted then
			startedId = def.id
		end
		return nil
	end)
	if not ok then
		return false, reason
	end
	local profile = PlayerData.Get(player)
	if profile then
		pushInventory(player, profile)
		pushModules(player, profile)
	end
	if startedId then
		Tutorial.OnModuleStarted(player, startedId)
	end
	return true
end

-- The client calls this once after it boots; the summary is handed over once and forgotten.
local function onClaimOfflineSummary(player: Player): Types.OfflineSummary?
	if not Net.allow(player, "ClaimOfflineSummary", REMOTE_RATE_PER_SECOND) then
		return nil
	end
	local summary = pendingOffline[player.UserId]
	pendingOffline[player.UserId] = nil
	return summary
end

-- Banks progress at the old speed, reseats every alien fastest first and pushes the camp. The remote
-- below and the Auto Optimize pass (after every alien that enters the profile) both run this.
local function optimize(player: Player): (boolean, string?)
	local completed: { string } = {}
	local ok = PlayerData.Update(player, function(profile)
		completed = snapshotModules(profile) -- bank progress at the old speed before the crew moves
		reseatAll(profile)
	end)
	if not ok then
		return false, "NoProfile"
	end
	local profile = PlayerData.Get(player)
	if profile then
		pushCamp(player, profile)
		announceCompleted(player, profile.world.current, completed)
	end
	return true
end

local function onStationOptimize(player: Player): (boolean, string?)
	if not Net.allow(player, "StationOptimize", REMOTE_RATE_PER_SECOND) then
		return false, "RateLimited"
	end
	return optimize(player)
end

-- Growth -----------------------------------------------------------------

-- Adds `seconds` of worked time to every alien seated at a station (call it inside PlayerData.Update) and
-- returns the aliens that crossed into a new growth stage, in station then slot order. A stage is a pure
-- function of workedSeconds (shared Growth.StageAt), so a crossing is a change of stage id.
local function addWorkedTime(profile: Types.Profile, seconds: number): { { uid: string, stage: string } }
	local grew: { { uid: string, stage: string } } = {}
	for _, job in ipairs(Jobs.Order) do
		local station = profile.stations[job]
		if station then
			for _, uid in ipairs(station.assigned) do
				local record = profile.aliens[uid]
				if record then
					local before = Growth.StageAt(record.workedSeconds).id
					record.workedSeconds += seconds
					local after = Growth.StageAt(record.workedSeconds).id
					if after ~= before then
						table.insert(grew, { uid = uid, stage = after })
					end
				end
			end
		end
	end
	return grew
end

-- Tells the client which aliens just grew a stage. The camp push that follows carries the new
-- workedSeconds (AliensDelta) and the new work speed (RateChanged).
local function announceGrew(player: Player, grew: { { uid: string, stage: string } })
	for _, entry in ipairs(grew) do
		Net.event("AlienGrew"):FireClient(player, entry.uid, entry.stage)
	end
end

-- Income -----------------------------------------------------------------

-- Pays dt seconds of station income to every loaded player, whole Scrap only, and re-bases assembly.
-- An active Double Shift multiplies the tick by Buffs.StationMultiplier (1 otherwise). The same tick adds
-- dt seconds of worked time to every seated alien; a stage crossing is announced and the camp re-pushed.
local function tickIncome(dt: number)
	for _, player in ipairs(Players:GetPlayers()) do
		local profile = PlayerData.Get(player)
		if profile then
			local before = profile.scrap
			local completed: { string } = {}
			local grew: { { uid: string, stage: string } } = {}
			local multiplier = Buffs.StationMultiplier(player)
			if ActiveBonusData.Enabled then -- online crew income only; offline settlement (onLoaded) never reads this
				multiplier *= ActiveBonusMath.TickFactor(boostUntil[player.UserId], workspace:GetServerTimeNow(), dt, ActiveBonusData.BoostMultiplier)
			end
			PlayerData.Update(player, function(p)
				local carry = (carries[player.UserId] or 0) + Economy.totalRate(p) * multiplier * dt
				local whole = math.floor(carry)
				carries[player.UserId] = carry - whole
				p.scrap += whole
				completed = snapshotModules(p)
				grew = addWorkedTime(p, dt) -- after the snapshot, so assembly progress is banked at the speed before any growth
			end)
			if profile.scrap ~= before then
				-- Round 16: the crew tick says so, with the amount it paid, so the client can show "+N Scrap" rising from a worker
				-- (World/CampRenderer). The total is still the first argument and the only one State reads; the tag grants nothing.
				Net.event("ScrapChanged"):FireClient(player, profile.scrap, "Crew", profile.scrap - before)
				Analytics.Income(player, profile.scrap - before, profile.scrap)
			end
			announceGrew(player, grew)
			Mastery.OnGrew(player, grew) -- an alien that reached Elder gives its species Star 3 (data/Mastery)
			if #completed > 0 or #grew > 0 then
				-- A completed module can also have grown the station slots; a new stage changes the work
				-- speed (RateChanged) and the drawn scale (the AliensDelta carries the records).
				pushCamp(player, profile)
			end
			if #completed > 0 then
				announceCompleted(player, profile.world.current, completed)
			end
		end
	end
end

-- Join -------------------------------------------------------------------

-- Runs before the join payload is sent, so the client boots from a settled profile. Changes still go
-- through PlayerData.Update so every mutation has one door.
local function onLoaded(player: Player, _profile: Types.Profile)
	local live = PlayerData.Get(player)
	if not live then
		return
	end
	local scrapBefore = live.scrap
	local summary: Types.OfflineSummary? = nil
	-- Modules that finished while away reach the client in the summary, not as ModuleCompleted
	-- events; the Tutorial still hears each one below.
	local completedAway: { string } = {}
	PlayerData.Update(player, function(profile)
		ensureWorldModules(profile)
		-- The time away is paid once, here: stamp lastSeen now so a save before the next ordinary stamp (PlayerData does not
		-- stamp while the load callbacks run) cannot leave the old time in the store and pay the same stretch again.
		local seen = profile.lastSeen
		profile.lastSeen = os.time()
		if seen <= 0 then
			return
		end
		local away = os.time() - seen
		if away < Config.OfflineMinSeconds then
			return
		end
		-- Shared Economy.offlineScrap (under tests/Economy.spec.luau). The cap is the same for everyone: the long stretch belongs to resting
		-- in the game (data/Afk), not to a pass (the Longer Offline pass was withdrawn on 2026-10-07).
		local cap = Config.OfflineCapSeconds
		local gain = Economy.offlineScrap(profile, away)
		profile.scrap += gain
		local completed = snapshotModules(profile) -- assembly ran on the wall clock while away
		completedAway = completed
		-- Time away is worked time for the aliens seated at leave, up to the same cap the Scrap used; the
		-- ones that grew a stage reach the client in the summary (grown), not as AlienGrew events.
		local grewAway: { { uid: string, stage: string } } = {}
		if GrowthData.OfflineCountsWhileSeated then
			grewAway = addWorkedTime(profile, math.clamp(away, 0, cap))
		end
		if gain > 0 or #completed > 0 or #grewAway > 0 then
			local built: Types.OfflineSummary = { awaySeconds = away, scrap = gain, completedModules = completed }
			if #grewAway > 0 then
				built.grown = grewAway
			end
			summary = built
		end
	end)
	if summary then
		pendingOffline[player.UserId] = summary
	end
	-- The join payload carries all of this; the pushes cover a client that pulled its profile early.
	pushCamp(player, live)
	pushStorage(player, live, nil) -- modules that finished while away and the pass (Monetization's check already ran) are in the cap
	if live.scrap ~= scrapBefore then
		pushScrap(player, live)
		Analytics.Economy(player, "Source", live.scrap - scrapBefore, live.scrap, "Gameplay", AnalyticsData.Economy.Sources.Offline)
	end
	for index, moduleId in ipairs(completedAway) do
		Tutorial.OnModuleComplete(player, moduleId)
		Mounts.OnModuleComplete(player, moduleId)
		reportModuleComplete(player, live.world.current, moduleId, #completedAway - index)
	end
	reportQueueStarts(player, live.world.current, completedAway)
end

-- Granting ---------------------------------------------------------------

local function overlayRank(overlay: Types.Overlay): number
	return table.find(Overlays.Order, overlay) or 0
end

-- Seats an alien already in the profile and tells the client about the camp. Banks assembly progress
-- at the old speed first so the crew change never rewrites history.
local function seatAndPush(player: Player, uid: string)
	local completed: { string } = {}
	local ok = PlayerData.Update(player, function(profile)
		local record = profile.aliens[uid]
		if not record then
			return
		end
		completed = snapshotModules(profile) -- bank progress at the old speed before the crew changes
		seatNewcomer(profile, record)
	end)
	local profile = PlayerData.Get(player)
	if not ok or not profile then
		return
	end
	pushCamp(player, profile)
	local seated = profile.aliens[uid]
	if seated and seated.station ~= nil then
		Analytics.Milestone(player, AnalyticsData.Milestones.Assign)
	end
	announceCompleted(player, profile.world.current, completed)
end

-- Public API -------------------------------------------------------------

-- An alien enters the profile: a new level-1 record, the codex entry (count, best overlay, first
-- catch), the Scrap it pays (the tier's catch pay, times Config.PerfectScrapMultiplier on a Perfect,
-- times the size band's Scrap multiplier, times an active Scrap Magnet, whole Scrap, plus the codex payout on a first catch) and the catch
-- stats, in one profile update. Then the newcomer is seated, the client hears ScrapChanged and the
-- camp pushes, pity moves, a rare enough tier is announced to the whole server, and the Field Notes
-- count the catch under every condition active now (a rainy night is both Rain and Night), and the
-- Tutorial hears the species. Returns the Reveal payload, or nil when the player has no profile (or
-- the species id is unknown). size is a Sizes band id from the wild spawn that was caught; nil (eggs,
-- gifts, shop grants) rolls one with Spawner.RollSize, and an unknown id falls back to the default band.
-- Storage (data/Storage): when the profile already holds as many records as its cap (StorageMath.CapFor), no record is
-- written and the newcomer is not seated; the alien turns into StorageMath.ReleaseValue(tier) Scrap instead, added to
-- scrapGained and reported as overflowScrap. The codex, the catch stats and every report below (pity, announcement,
-- quests, tutorial, analytics) still happen, so a catch at the cap counts like any other. `capExempt` (a Robux purchase)
-- always writes the record: a paid alien is never turned into Scrap.
local function grantAlien(player: Player, species: string, overlay: Types.Overlay, perfect: boolean, size: string?, capExempt: boolean, isCatch: boolean): Types.GrantResult?
	local def = Species.ById[species]
	if not def then
		return nil
	end
	local tier: Types.Tier = def.tier
	local tierDef = Tiers.Tiers[tier]
	local magnet = Buffs.CatchScrapMultiplier(player)
	local sizeId: string = if size == nil then Spawner.RollSize() elseif Sizes.ById[size] then size else Sizes.Default
	local band = Sizes.ById[sizeId]
	local uid = HttpService:GenerateGUID(false)
	local caughtAt = os.time()
	local isNew = false
	local scrapGained = 0
	local scrapNow = 0
	local overflow = false -- the storage cap was full: no record was written
	local overflowScrap = 0
	local comboScrap = 0 -- the Crew Combo's payout on this catch (data/CrewCombo), 0 on every other one
	local comboCount = 0
	local ok = PlayerData.Update(player, function(profile)
		overflow = not capExempt and StorageMath.IsFull(StorageMath.CountOf(profile.aliens), storageCap(player, profile))
		if overflow then
			overflowScrap = StorageMath.ReleaseValue(tier)
		else
			local record: Types.AlienRecord = {
				uid = uid,
				species = species,
				level = 1,
				overlay = overlay,
				caughtAt = caughtAt,
				size = sizeId,
				workedSeconds = 0,
			}
			profile.aliens[uid] = record
		end

		local entry = profile.codex[species]
		if not entry then
			entry = { count = 0, bestOverlay = "None", firstCaughtAt = 0 }
			profile.codex[species] = entry
		end
		isNew = entry.count == 0
		entry.count += 1
		if overlayRank(overlay) > overlayRank(entry.bestOverlay) then
			entry.bestOverlay = overlay
		end

		local pay = math.floor(tierDef.catchScrap * band.scrapMultiplier + 0.5) -- the size band's multiplier, rounded half up, before the Perfect and Magnet buffs
		if perfect then
			pay *= Config.PerfectScrapMultiplier
		end
		scrapGained = math.floor(pay * magnet)
		if isNew then
			entry.firstCaughtAt = caughtAt
			scrapGained += tierDef.codexScrap
		end
		scrapGained += overflowScrap
		if isCatch and ActiveBonusData.Enabled then -- active-play bonus: seconds of the crew's income, paid once per wild catch
			scrapGained += ActiveBonusMath.CatchBonus(Economy.totalRate(profile), ActiveBonusData.CatchPaysCrewSeconds)
		end
		profile.scrap += scrapGained
		if isCatch and CrewComboData.Enabled then
			-- Crew Combo: the count and the payout are written with the catch itself, so one catch can never pay twice and the
			-- count survives leaving. The rate is the crew's baseline (no multiplier), read after the new alien's record exists
			-- but before it is seated, so a catch does not pay for the worker it is about to become.
			local paid: boolean
			comboCount, paid = CrewComboMath.Step(profile.stats.combo, CrewComboData.Every)
			profile.stats.combo = comboCount
			if paid then
				local cap = CrewComboData.MaxScrap[profile.world.current] or CrewComboData.DefaultMaxScrap
				comboScrap = CrewComboMath.Payout(Economy.totalRate(profile), CrewComboData.CrewSeconds, CrewComboData.MinScrap, cap)
				profile.scrap += comboScrap
			end
		end

		profile.stats.catches += 1
		WorldStats.Add(profile.worldStats, profile.world.current, "catches", 1) -- per-world figures (Shared/WorldStats)
		if perfect then
			profile.stats.perfects += 1
			WorldStats.Add(profile.worldStats, profile.world.current, "perfects", 1)
		end
		scrapNow = profile.scrap
	end)
	local profile = PlayerData.Get(player)
	if not ok or not profile then
		return nil
	end
	pushScrap(player, profile)
	if isCatch and ActiveBonusData.Enabled then
		startBoost(player) -- a full window from now; a catch during a boost refreshes it
	end
	if not overflow then
		seatAndPush(player, uid) -- AliensDelta, RateChanged, ModulesChanged
		if Monetization.OwnsPass(player, "AutoOptimize") then
			optimize(player) -- the Auto Optimize pass: the whole crew is reseated fastest first after every newcomer
		end
	end
	Buffs.OnCatch(player, tier)
	-- Deferred so the grant's own reply (AlienGranted, or the remote's return value) leaves first and the client opens its Reveal before the server-wide banner arrives.
	-- The codex entry rides the same deferral: a catch has already mirrored it (State.ApplyCatch) and takes the same values again; a grant
	-- that is not a catch (an egg, a gift, a shop alien, /dupes) had no other way to reach the client's Codex until a rejoin (Mac, 2026-11-01).
	task.defer(function()
		announceCatch(player, species, tier, overlay)
		local entry = profile.codex[species]
		if entry then
			Net.event("CodexChanged"):FireClient(player, species, { count = entry.count, bestOverlay = entry.bestOverlay, firstCaughtAt = entry.firstCaughtAt })
		end
	end)
	Quests.OnCatch(player, species, tier, WorldClock.GetConditions())
	Tutorial.OnCatch(player, species)
	Mastery.OnCatch(player, species, sizeId) -- the size band for Star 2 (a hatched or gifted Big counts like a caught one), and any Set it completes
	-- Analytics: the catch, its Scrap split into the catch pay and the codex payout, and the first catch ever.
	local codexScrap = if isNew then tierDef.codexScrap else 0
	-- Three fields is Roblox's limit per event; friends (the co-play split) took the place of tier, which is the species' tier.
	Analytics.Event(player, AnalyticsData.Events.Catch, 1, { friends = tostring(Friends.CountInServer(player)), species = species, perfect = tostring(perfect) })
	Analytics.Milestone(player, AnalyticsData.Milestones.Catch)
	-- The three Scrap sources in the order they landed, each with the balance after it.
	Analytics.Economy(player, "Source", scrapGained - codexScrap - overflowScrap, scrapNow - codexScrap - overflowScrap, "Gameplay", AnalyticsData.Economy.Sources.Catch)
	Analytics.Economy(player, "Source", codexScrap, scrapNow - overflowScrap, "Gameplay", AnalyticsData.Economy.Sources.Codex)
	Analytics.Economy(player, "Source", overflowScrap, scrapNow, "Gameplay", AnalyticsData.Economy.Sources.Overflow)
	if comboScrap > 0 then
		Analytics.Economy(player, "Source", comboScrap, scrapNow, "Gameplay", AnalyticsData.Economy.Sources.Combo)
	end
	if profile.stats.catches == 1 then
		Analytics.Event(player, AnalyticsData.Events.FirstCatchSeconds, os.time() - profile.firstSeen)
	end
	return {
		species = species,
		tier = tier,
		overlay = overlay,
		size = sizeId,
		isNew = isNew,
		scrapGained = scrapGained,
		scrap = scrapNow,
		overflowScrap = if overflow then overflowScrap else nil,
		comboScrap = if comboScrap > 0 then comboScrap else nil,
		comboCount = if isCatch and CrewComboData.Enabled then comboCount else nil,
	}
end

function EconomyService.GrantAlien(player: Player, species: string, overlay: Types.Overlay, perfect: boolean, size: string?, isCatch: boolean?): Types.GrantResult?
	return grantAlien(player, species, overlay, perfect, size, false, isCatch == true)
end

-- Re-sends the camp from the live profile: what changed in the records and stations since the client was told (AliensDelta),
-- the rates and the module progress. Habitats and HomeBuild call it after a record's habitat field changes, since the client
-- draws the displayed aliens from the records. Nothing happens without a profile.
function EconomyService.PushCamp(player: Player)
	local profile = PlayerData.Get(player)
	if profile then
		pushCamp(player, profile)
	end
end

-- Seat an alien another service has already written into the profile and tell the client.

-- The StationOptimize remote's work without its rate limit: bank progress, reseat everyone fastest
-- first, push the camp. NoProfile is the only refusal.
function EconomyService.Optimize(player: Player): (boolean, string?)
	return optimize(player)
end

-- Every station gains `amount` slots (a Robux pass) on top of whatever the modules unlock, now and later:
-- the amount is kept as the station's bonus, which lifts the cap by as much, so a later unlock never
-- swallows a bought slot (plan decision 17). Never below 1 slot;
-- the client hears AliensDelta (the stations). NoProfile is the only refusal.
function EconomyService.AddSlots(player: Player, amount: number): (boolean, string?)
	local ok = PlayerData.Update(player, function(profile)
		for _, station in pairs(profile.stations) do
			local added = math.floor(amount)
			local bonus = (station.bonus or 0) + added
			station.bonus = bonus
			station.slots = math.clamp(station.slots + added, 1, Config.StationMaxSlots + bonus)
		end
	end)
	local profile = PlayerData.Get(player)
	if not ok or not profile then
		return false, "NoProfile"
	end
	pushStations(player, profile)
	return true, nil
end

-- Studio Dev (/grow): adds `seconds` of worked time to every seated alien through the same helper the
-- income tick uses, announces each stage crossing and re-pushes the camp. Assembly progress is banked at
-- the old speed first. Returns how many aliens crossed a stage (0 when the player has no profile).
function EconomyService.DevGrow(player: Player, seconds: number): number
	local completed: { string } = {}
	local grew: { { uid: string, stage: string } } = {}
	local ok = PlayerData.Update(player, function(profile)
		completed = snapshotModules(profile)
		grew = addWorkedTime(profile, math.max(0, seconds)) -- workedSeconds only ever goes up
	end)
	local profile = PlayerData.Get(player)
	if not ok or not profile then
		return 0
	end
	announceGrew(player, grew)
	Mastery.OnGrew(player, grew)
	pushCamp(player, profile) -- the records (workedSeconds) and the new work speed, crossing or not
	announceCompleted(player, profile.world.current, completed)
	return #grew
end

-- Fusion -----------------------------------------------------------------

-- The model's size scale on its band; a record from before sizes (or an unknown id) counts as the default band.
local function sizeScale(record: Types.AlienRecord): number
	local band = Sizes.ById[record.size] or Sizes.ById[Sizes.Default]
	return band.scale
end

-- Whether copy a is the better of two copies of one species: overlay rank, then size band scale, then time
-- worked, then level, then uid (so the order is total and the same on every call).
local function betterCopy(a: Types.AlienRecord, b: Types.AlienRecord): boolean
	-- Level first: a fused copy stands for the copies it consumed, so it is kept over a shinier Lv 1 and is
	-- never fodder while a lower copy exists. Then overlay, size, time worked, and the uid for a stable order.
	if a.level ~= b.level then
		return a.level > b.level
	end
	local rankA, rankB = overlayRank(a.overlay), overlayRank(b.overlay)
	if rankA ~= rankB then
		return rankA > rankB
	end
	local scaleA, scaleB = sizeScale(a), sizeScale(b)
	if scaleA ~= scaleB then
		return scaleA > scaleB
	end
	if a.workedSeconds ~= b.workedSeconds then
		return a.workedSeconds > b.workedSeconds
	end
	return a.uid < b.uid
end

-- Fuses DuplicatesPerLevel spare copies of one species into +1 level on the best copy that is below the cap
-- (STARTING_LEVEL + Fusion.MaxFusionLevels). The player's copies are sorted best first (betterCopy); the kept copy
-- is the first below the cap; the consumed copies are the DuplicatesPerLevel worst of the others, resting ones
-- before seated ones when Fusion.ConsumeRestingFirst (a companion or a copy on display counts as seated here: it
-- is taken only in the second pass). A seated copy is unseated before its record goes, and when a seat was freed the whole crew is
-- reseated (the optimize pass) in the same update, after assembly progress is banked at the old speed. A consumed
-- companion is removed from profile.companions in the same update; when one was consumed or the kept copy is a
-- companion, Companions.Push re-sends the followers to every client. Scrap, the codex and the quests are
-- untouched: a fusion is not a catch.
-- Refusals: BadArgs (not a species id), NoProfile, NotEnough (fewer than DuplicatesPerLevel + 1 copies, or fewer
-- than DuplicatesPerLevel at or below the kept copy's level), MaxLevel (every copy is already at the cap).
function EconomyService.Fuse(player: Player, species: string): (Types.FuseResult?, string?)
	if not Species.ById[species] then
		return nil, "BadArgs"
	end
	local cap = STARTING_LEVEL + FusionData.MaxFusionLevels
	local completed: { string } = {}
	local result: Types.FuseResult? = nil
	local touchedCompanion = false -- a consumed copy or the kept copy follows the player
	local ok, reason = mutate(player, function(profile)
		local copies: { Types.AlienRecord } = {}
		for _, record in pairs(profile.aliens) do
			if record.species == species then
				table.insert(copies, record)
			end
		end
		table.sort(copies, betterCopy)
		local FusionMath = require(Shared.FusionMath)
		local kept, consumed, refusal = FusionMath.Select(copies, profile.companions, cap)
		if not kept then
			return refusal
		end
		completed = snapshotModules(profile) -- bank assembly progress at the old speed before the crew changes
		local freedSeat = false
		for _, record in ipairs(consumed) do
			if record.station ~= nil then
				freedSeat = true
				unassign(profile, record)
			end
			local followerAt = table.find(profile.companions, record.uid)
			if followerAt then
				table.remove(profile.companions, followerAt)
				touchedCompanion = true
			end
			profile.aliens[record.uid] = nil
		end
		if isCompanion(profile, kept) then
			touchedCompanion = true
		end
		kept.level += 1
		if freedSeat then
			reseatAll(profile) -- the same pass Optimize runs, so the freed slots fill fastest first
		end
		result = { species = species, uid = kept.uid, level = kept.level, consumed = FusionData.DuplicatesPerLevel }
		return nil
	end)
	local fused = result
	if not ok or not fused then
		return nil, reason or "NoProfile"
	end
	local profile = PlayerData.Get(player)
	if profile then
		pushCamp(player, profile) -- the records, the work speed and the module rates
		announceCompleted(player, profile.world.current, completed)
	end
	if touchedCompanion then
		Companions.Push(player) -- the followers' list or a follower's level changed: every client redraws
	end
	Analytics.Event(player, AnalyticsData.Events.Fuse, fused.level, { species = species })
	Mastery.OnFused(player, species, fused.level) -- a copy at the fusion level gives its species Star 3 (data/Mastery)
	return fused, nil
end

local function onFuseSpecies(player: Player, species: any): (Types.FuseResult?, string?)
	if type(species) ~= "string" then
		return nil, "BadArgs"
	end
	if not Net.allow(player, "FuseSpecies", FUSE_RATE_PER_SECOND) then
		return nil, "RateLimited"
	end
	return EconomyService.Fuse(player, species)
end

-- Release ----------------------------------------------------------------

-- Deletes the records `choose` picks and pays their release value, in one profile update. `choose` runs inside the
-- update on the live profile and returns the uids to release or a refusal reason. Only records StorageMath.InUse
-- passes are ever picked (no seat, follower or display), so nothing needs reseating or re-sending but the records
-- and the Scrap: the client hears ScrapChanged and AliensDelta (the removed uids), and the sum is reported as the
-- Release source. Returns ok, the refusal, the records released and the Scrap paid.
local function releaseRecords(player: Player, choose: (Types.Profile) -> ({ string }, string?)): (boolean, string?, number, number)
	local released = 0
	local paid = 0
	local ok, reason = mutate(player, function(profile)
		local uids, refusal = choose(profile)
		if refusal then
			return refusal
		end
		for _, uid in ipairs(uids) do
			local record = profile.aliens[uid]
			if record then
				local def = Species.ById[record.species]
				paid += if def then StorageMath.ReleaseValue(def.tier) else 0
				profile.aliens[uid] = nil
				released += 1
			end
		end
		profile.scrap += paid
		return nil
	end)
	if not ok then
		return false, reason, 0, 0
	end
	if released > 0 then
		local profile = PlayerData.Get(player)
		if profile then
			pushScrap(player, profile)
			pushStations(player, profile)
			Analytics.Economy(player, "Source", paid, profile.scrap, "Gameplay", AnalyticsData.Economy.Sources.Release)
		end
	end
	return true, nil, released, paid
end

-- Releases the records named in `uids` for their tiers' release value, all or nothing: one uid that is not owned
-- (NotOwned) or is working, following, ridden or on display (InUse) refuses the whole call and changes nothing.
-- BadArgs: no uids, more than Storage.MaxReleasePerCall, or the same uid twice. NoProfile: no loaded profile.
-- Returns ok, the reason and the Scrap paid.
function EconomyService.Release(player: Player, uids: { string }): (boolean, string?, number?)
	if #uids == 0 or #uids > StorageData.MaxReleasePerCall then
		return false, "BadArgs", nil
	end
	local seen: { [string]: boolean } = {}
	for _, uid in ipairs(uids) do
		if seen[uid] then
			return false, "BadArgs", nil
		end
		seen[uid] = true
	end
	local ok, reason, _, paid = releaseRecords(player, function(profile)
		for _, uid in ipairs(uids) do
			local record = profile.aliens[uid]
			if not record then
				return {}, "NotOwned"
			end
			if StorageMath.InUse(record, profile.companions) ~= nil then
				return {}, "InUse"
			end
		end
		return uids, nil
	end)
	return ok, reason, if ok then paid else nil
end

-- Releases every owned record of `tier` that is not in use. Only Storage.BulkReleaseTiers qualify (BadArgs
-- otherwise); with nothing free it succeeds and pays nothing. Returns ok, the reason, the count and the Scrap paid.
function EconomyService.ReleaseTier(player: Player, tier: string): (boolean, string?, number?, number?)
	if not StorageMath.IsBulkTier(tier) then
		return false, "BadArgs", nil, nil
	end
	local ok, reason, count, paid = releaseRecords(player, function(profile)
		local uids = StorageMath.Releasable(profile.aliens, profile.companions, tier :: Types.Tier)
		return uids, nil
	end)
	if not ok then
		return false, reason, nil, nil
	end
	return true, nil, count, paid
end

-- A plain list of Storage.MaxReleasePerCall strings or less: no gaps, no dictionary part, no other types. nil when
-- the table is anything else (an exploiter's call, never the game's own client).
local function readUids(raw: { any }): { string }?
	local count = #raw
	if count == 0 or count > StorageData.MaxReleasePerCall then
		return nil
	end
	local out: { string } = {}
	for index = 1, count do
		local uid = raw[index]
		if type(uid) ~= "string" then
			return nil
		end
		out[index] = uid
	end
	-- No keys beyond the array part. Stop at the first extra one: a client could send a table with a huge hash part.
	local keys = 0
	for _ in pairs(raw) do
		keys += 1
		if keys > count then
			return nil
		end
	end
	return out
end

local function onReleaseAliens(player: Player, uids: any): (boolean, string?, number?)
	if type(uids) ~= "table" then
		return false, "BadArgs", nil
	end
	if not Net.allow(player, "ReleaseAliens", RELEASE_RATE_PER_SECOND) then
		return false, "RateLimited", nil
	end
	local list = readUids(uids)
	if not list then
		return false, "BadArgs", nil
	end
	return EconomyService.Release(player, list)
end

local function onReleaseAllOfTier(player: Player, tier: any): (boolean, string?, number?, number?)
	if type(tier) ~= "string" then
		return false, "BadArgs", nil, nil
	end
	if not Net.allow(player, "ReleaseAllOfTier", RELEASE_RATE_PER_SECOND) then
		return false, "RateLimited", nil, nil
	end
	return EconomyService.ReleaseTier(player, tier)
end

-- Storage Bay ------------------------------------------------------------

-- Buys the next Storage Bay level with Scrap: StorageMath.NextBayLevel names the row (its price and the world it needs),
-- the level is paid in full or not at all, and the client hears the new Scrap and the new cap. Refusals: Max (every level
-- bought), NeedsWorld (the next level's world is not unlocked), NotEnoughScrap, NoProfile. Returns ok, the refusal and the
-- new cap. Robux never buys Scrap here: the StorageBoost pass sells space, not levels.
function EconomyService.BuyStorageBay(player: Player): (boolean, string?, number?)
	local paid = 0
	local ok, reason = mutate(player, function(profile)
		local row, why = StorageMath.NextBayLevel(profile.storage.bayLevel, profile.world.unlocked)
		if not row or why == "Max" then
			return "Max"
		end
		if why == "NeedsWorld" then
			return "NeedsWorld"
		end
		if profile.scrap < row.scrap then
			return "NotEnoughScrap"
		end
		profile.scrap -= row.scrap
		profile.storage.bayLevel += 1
		paid = row.scrap
		return nil
	end)
	if not ok then
		return false, reason, nil
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return true, nil, nil
	end
	pushScrap(player, profile)
	pushStorage(player, profile, nil) -- no `gained`: the buyer's own toast reads the new cap this call returns
	Analytics.Economy(player, "Sink", paid, profile.scrap, "Shop", AnalyticsData.Economy.Sinks.StorageBay)
	return true, nil, storageCap(player, profile)
end

local function onBuyStorageBay(player: Player): (boolean, string?, number?)
	if not Net.allow(player, "BuyStorageBay", STORAGE_RATE_PER_SECOND) then
		return false, "RateLimited", nil
	end
	return EconomyService.BuyStorageBay(player)
end

-- The player's alien storage cap and where it comes from (nil without a profile): Dev's /storage cap prints it, and
-- Dev's fill stops at it.
function EconomyService.StorageParts(player: Player): StorageMath.Parts?
	local profile = PlayerData.Get(player)
	if not profile then
		return nil
	end
	return storageParts(player, profile)
end

-- Studio Dev (/storage bay N): sets the Storage Bay level without paying for it (clamped to the levels the data has) and
-- pushes the new cap. Returns the level now held, nil without a profile.
function EconomyService.DevSetBayLevel(player: Player, level: number): number?
	local held = 0
	local ok = PlayerData.Update(player, function(profile)
		held = math.clamp(math.floor(level), 0, #StorageData.Bay.Levels)
		profile.storage.bayLevel = held
	end)
	local profile = PlayerData.Get(player)
	if not ok or not profile then
		return nil
	end
	pushStorage(player, profile, nil)
	return held
end

-- Studio Dev (/complete) writes module completions itself; this is the cap push a real completion makes.
function EconomyService.PushStorageAfterModules(player: Player, completed: { string })
	pushStorageAfterModules(player, completed)
end

function EconomyService.Init()
	-- A Double Shift, a friend or resting moves the station factor: the HUD's rate follows (Buffs never requires Economy).
	Buffs.OnStationMultiplierChanged(function(player: Player)
		local profile = PlayerData.Get(player)
		if profile then
			pushRate(player, profile)
		end
	end)
	for _, name in ipairs({ "ScrapChanged", "CodexChanged", "RateChanged", "ModulesChanged", "InventoryChanged", "ModuleCompleted", "Announcement", "AlienGranted", "AlienGrew", "StorageChanged" }) do
		Net.event(name)
	end
	Net.func("ModulePay").OnServerInvoke = onModulePay
	Net.func("ModuleInsertKey").OnServerInvoke = onModuleInsertKey
	Net.func("ModuleCancel").OnServerInvoke = onModuleCancel
	Net.func("StationOptimize").OnServerInvoke = onStationOptimize
	Net.func("FuseSpecies").OnServerInvoke = onFuseSpecies
	Net.func("ReleaseAliens").OnServerInvoke = onReleaseAliens
	Net.func("ReleaseAllOfTier").OnServerInvoke = onReleaseAllOfTier
	Net.func("BuyStorageBay").OnServerInvoke = onBuyStorageBay
	Net.func("ClaimOfflineSummary").OnServerInvoke = onClaimOfflineSummary
	PlayerData.OnLoaded(onLoaded)
	-- The StorageBoost pass bought (or owned by Dev) in the game raises the cap at once; a pass owned on join is in the
	-- cap onLoaded pushes.
	Monetization.OnPassChanged(function(player: Player, itemId: string)
		if itemId ~= StorageData.PassItem then
			return
		end
		local profile = PlayerData.Get(player)
		if profile then
			pushStorage(player, profile, nil)
		end
	end)
	-- Robux grants that land in the camp, registered with Monetization rather than required from it (see
	-- its header): an alien of the species the grant names, which must exist and be of the grant's tier,
	-- with the wild overlay odds and no Perfect pay; and slots on every station.
	Monetization.SetGranter("alien", function(player: Player, grant: Monetization.Grant): (boolean, string?)
		local species = grant.id
		local def = if species then Species.ById[species] else nil
		if not species or not def then
			return false, "Unknown"
		end
		if grant.tier ~= nil and def.tier ~= grant.tier then
			return false, "WrongTier"
		end
		local result = grantAlien(player, species, Spawner.RollOverlay(), false, nil, true, false) -- a paid alien is exempt from the storage cap
		if result then
			Net.event("AlienGranted"):FireClient(player, result) -- the client plays the Reveal for it
		end
		return result ~= nil, if result then nil else "NoProfile"
	end)
	Monetization.SetGranter("slots", function(player: Player, grant: Monetization.Grant): (boolean, string?)
		return EconomyService.AddSlots(player, grant.amount or 0)
	end)
end

function EconomyService.Start()
	Players.PlayerRemoving:Connect(function(player: Player)
		carries[player.UserId] = nil
		boostUntil[player.UserId] = nil
		pendingOffline[player.UserId] = nil
	end)
	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(Config.IncomeTickSeconds)
			local now = os.clock()
			tickIncome(now - last)
			last = now
		end
	end)
	print(("[%s] Economy: ticking every %ss"):format(Config.WorkingTitle, tostring(Config.IncomeTickSeconds)))
end

return EconomyService
