--!strict
-- ServerScriptService.Server.Services.Catching: the server-authoritative capture minigame.
-- The server generates every parameter (ticker speed, zones, zone centre, start clock), hands them
-- to the client, and judges each tap from the client's tap TIME only, using the shared Capture math.
-- The client never reports an outcome. A won encounter hands the alien to Economy.GrantAlien, the one
-- door an alien enters a profile through; this service decides only whether the catch was won.
-- Warden rules: a spawn reserved for one player (Spawner.SpawnAt from the Field Notes horn) refuses
-- everyone else; a multi-round tier (Legendary and above) shrinks both zones by
-- Config.WardenZoneShrinkPerRound each round after the first; catching the world's warden also drops
-- one Warden's Core (KeyMaterials) into the key materials; and a reserved encounter that is lost or
-- cancelled is reported to Quests so the horn's cooldown starts.
-- Catch variants (Shared/data/CatchVariants): the spawn's variant row sets the ticker speed scale, lets the
-- zone centre drift over each sweep (Capture.driftCenter from a per-sweep phase the server rolls and sends),
-- and can put the whole encounter on a clock: a tap stamped after the deadline loses the alien. The control
-- (tap or release) is the client's business; the server judges whichever timestamp arrives the same way.

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.types.Types)
local Config = require(Shared.data.Config)
local Tiers = require(Shared.data.Tiers)
local Lures = require(Shared.data.Lures)
local KeyMaterials = require(Shared.data.KeyMaterials)
local Worlds = require(Shared.data.Worlds)
local AnalyticsData = require(Shared.data.Analytics)
local CatchVariants = require(Shared.data.CatchVariants)
local Flags = require(Shared.data.Flags)
local CatchTrial = require(Shared.data.CatchTrial) -- Round 18: the trial catch table and the Leave rules (Flags.Round18)
local CatchGate = require(Shared.CatchGate)
local Place = require(Shared.Place)
local WardenCore = require(Shared.WardenCore)
local Capture = require(Shared.Capture)
local Net = require(Shared.Net)
local PlayerData = require(script.Parent.PlayerData)
local Analytics = require(script.Parent.Analytics)
local QaDiag = require(script.Parent.QaDiagnostics) -- Round 17: private QA diagnostics, a no-op outside Studio and QA builds
local Leaderboard = require(script.Parent.Leaderboard)
local CatchRush = require(script.Parent.CatchRush)
local DailyQuests = require(script.Parent.DailyQuests)
local Seasons = require(script.Parent.Seasons)
local WorldClock = require(script.Parent.WorldClock)
local Spawner = require(script.Parent.Spawner)
local Economy = require(script.Parent.Economy)
local Buffs = require(script.Parent.Buffs)
local Quests = require(script.Parent.Quests)
local Flight = require(script.Parent.Parent.Flight)
local MoveGuard = require(script.Parent.Parent.MoveGuard)

local Catching = {}

type Encounter = {
	player: Player, -- for the buff reads each sweep (Steady Hands)
	userId: number,
	spawnId: string,
	species: string,
	tier: Types.Tier,
	reserved: boolean, -- a spawn reserved for this player (the Warden): its loss is a retreat
	trainee: boolean, -- a tutorial trainee (reserved, not the Warden): wider zones, so the first catches land
	token: string,
	roundsTotal: number,
	round: number,
	sweepsLeft: number,
	misses: number, -- across the whole encounter, for hidden kindness
	perfectRounds: number,
	kindnessApplied: boolean,
	lure: string?, -- the Lures.Lures id spent on this encounter, if any
	lureBonus: number, -- its zoneBonus (0 with no lure), added to both zones
	variant: CatchVariants.Row, -- the catch variant this encounter runs
	tickerSpeed: number,
	goodZone: number,
	perfectZone: number,
	zoneCenter: number, -- the rolled base; the zone sits at Capture.driftCenter of it at the tap
	driftPhase: number, -- radians, rolled every sweep
	startClock: number,
	deadline: number?, -- server clock the whole encounter must end by (a time-limited variant); nil without one
	lastActivity: number, -- os.clock()
	taps: number, -- Round 18: taps judged so far (a Leave before the first one refunds the lure)
}

-- Round 18: what an alien the player LEFT keeps for them (CatchTrial.Leave), so leaving is never a free retry.
type LeftMemory = { lockUntil: number, forgetAt: number, zoneCenter: number, round: number, sweepsLeft: number, misses: number, perfectRounds: number, kindnessApplied: boolean }

-- The world this place runs: catching its warden drops the Warden's Core, the key material no node holds.
local WARDEN_SPECIES: string = Worlds[Place.WorldId()].warden
-- The Core this world's Warden carries: its KeyMaterials row with condition "Quest" for this world (World 1 WardenCore, World 2
-- SkaddleCore, World 3 HephaestronCore). Granting World 1's Core everywhere left the World 2 and 3 final modules unbuildable.
local WARDEN_CORE: string = WardenCore.PaidIn(Place.WorldId()) -- the world's own Quest Core (Shared/WardenCore, B86)
local START_RATE_PER_SECOND = 2 -- CaptureStart calls per player per second (one encounter at a time)
local HIT_RATE_PER_SECOND = 6 -- CaptureHit calls per player per second (taps on the bar; faster than a thumb, slower than a flood)

local rng = Random.new()
local encounters: { [number]: Encounter } = {} -- by UserId
local claimedSpawns: { [string]: number } = {} -- spawnId -> UserId mid-encounter
local forcedVariants: { [number]: string } = {} -- UserId -> CatchVariants row id; Studio Dev's /variant sets it
-- Exploit-Review D1: each player's scored taps and how many were Perfect since the last judgement, by UserId.
local tapTally: { [number]: { taps: number, perfects: number } } = {}
local leftMemory: { [number]: { [string]: LeftMemory } } = {} -- UserId -> spawnId -> what that alien kept (Round 18)

local function now(): number
	return workspace:GetServerTimeNow()
end

local function rootPosition(player: Player): Vector3?
	local character = player.Character
	if not character then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position
	end
	return nil
end

local function endEncounter(userId: number)
	local encounter = encounters[userId]
	if encounter then
		if claimedSpawns[encounter.spawnId] == userId then
			claimedSpawns[encounter.spawnId] = nil
			Spawner.SetEngaged(encounter.spawnId, false)
		end
		encounters[userId] = nil
	end
end

local function isStale(encounter: Encounter): boolean
	return os.clock() - encounter.lastActivity > Config.CaptureEncounterTimeoutSeconds
end

-- Counts one tap that onCaptureHit judged (valid or not) and, each time the tally reaches
-- Config.SuspectPerfectWindow, judges the Perfect share with Capture.suspect: a suspect share logs a
-- SuspectTiming analytics event and a warn, nothing is refused (a modified client can compute a Perfect
-- time, but progress is solo). The tally restarts after every judgement, suspect or not.
local function tallyTap(player: Player, hit: Types.HitOutcome)
	local tally = tapTally[player.UserId]
	if not tally then
		tally = { taps = 0, perfects = 0 }
		tapTally[player.UserId] = tally
	end
	tally.taps += 1
	if hit == "Perfect" then
		tally.perfects += 1
	end
	if tally.taps < Config.SuspectPerfectWindow then
		return
	end
	local taps, perfects = tally.taps, tally.perfects
	tapTally[player.UserId] = nil
	if Capture.suspect(perfects, taps, Config.SuspectPerfectWindow, Config.SuspectPerfectRate) then
		local percent = math.floor(perfects / taps * 100)
		Analytics.Event(player, AnalyticsData.Events.SuspectTiming, percent, { window = tostring(Config.SuspectPerfectWindow) })
		warn(("[%s] Catching: %s hit Perfect on %d%% of their last %d taps (SuspectTiming; logged, nothing refused)"):format(Config.WorkingTitle, player.Name, percent, taps))
	end
end

local function rollZoneCenter(): number
	return rng:NextNumber(Config.CaptureZoneCenterMin, Config.CaptureZoneCenterMax)
end

-- Round 18 (Flags.Round18): the CatchTrial row this encounter runs on (the tutorial trainee on the Tutorial row), nil with the flag off or
-- for a tier without a row (Secret): then every number is the Round 17 one.
local function trialRowFor(encounter: { trainee: boolean, tier: Types.Tier }): { good: number, speed: number }?
	if not Flags.Round18 then
		return nil
	end
	if encounter.trainee then
		return CatchTrial.Tiers.Tutorial
	end
	return CatchTrial.Tiers[encounter.tier :: string]
end

-- Zone widths for this encounter: tier base, plus the bonus of the lure spent on it, shrunk by
-- WardenZoneShrinkPerRound for every round won so far (round 1 = x1, compounding), grown by an active
-- Steady Hands, plus hidden kindness once the player has missed enough times. Read every sweep, so a
-- power-up that ends mid-encounter stops helping on the next sweep.
local function applyZones(encounter: Encounter)
	local tier = Tiers.Tiers[encounter.tier]
	local baseGood, basePerfect = tier.goodZone, tier.perfectZone
	local trialRow = trialRowFor(encounter)
	if trialRow then
		baseGood = trialRow.good
		basePerfect = trialRow.good * CatchTrial.PerfectShare
	end
	local good = baseGood + encounter.lureBonus
	local perfect = basePerfect + encounter.lureBonus
	local shrink = Config.WardenZoneShrinkPerRound ^ (encounter.round - 1)
	good *= shrink
	perfect *= shrink
	local steady = Buffs.ZoneBonus(encounter.player)
	if steady > 0 then
		good *= 1 + steady
		perfect *= 1 + steady
	end
	if encounter.trainee and not trialRow then
		good *= 1 + Config.TraineeZoneBonus
		perfect *= 1 + Config.TraineeZoneBonus
	end
	if encounter.kindnessApplied then
		good *= 1 + Config.HiddenKindnessZoneBonus
		perfect *= 1 + Config.HiddenKindnessZoneBonus
	end
	encounter.goodZone = math.min(good, 1)
	encounter.perfectZone = math.min(perfect, encounter.goodZone)
end

local function startSweep(encounter: Encounter, newRound: boolean)
	if newRound then
		encounter.zoneCenter = rollZoneCenter()
		encounter.sweepsLeft = Config.CaptureSweepsPerEncounter
	end
	-- a fresh drift phase every sweep, so the swing cannot be memorised
	encounter.driftPhase = rng:NextNumber(0, 2 * math.pi)
	applyZones(encounter)
	encounter.startClock = now() + Config.CaptureSweepLeadSeconds
	encounter.lastActivity = os.clock()
end

local function continued(encounter: Encounter, outcome: Types.CaptureOutcome, hit: Types.HitOutcome, pos: number, zoneAt: number): Types.CaptureHitResult
	return {
		outcome = outcome,
		hit = hit,
		pos = pos,
		sweepsLeft = encounter.sweepsLeft,
		round = encounter.round,
		roundsTotal = encounter.roundsTotal,
		nextStartClock = encounter.startClock,
		zoneCenter = encounter.zoneCenter,
		goodZone = encounter.goodZone,
		perfectZone = encounter.perfectZone,
		driftPhase = encounter.driftPhase,
		zoneAt = zoneAt,
	}
end

-- Spends the best lure the player holds (Lures.Order runs weakest to strongest, so walk it from the
-- end) and tells the client. Returns the id spent, or nil when the player holds none. The lure is not
-- refunded if the alien flees or the player cancels: it bought the wider zones for this attempt, win
-- or lose, which keeps the rule simple and gives cancelling no edge.
local function consumeBestLure(player: Player): string?
	local used: string? = nil
	PlayerData.Update(player, function(profile)
		for index = #Lures.Order, 1, -1 do
			local id = Lures.Order[index]
			local held = profile.inventory.lures[id] or 0
			if held > 0 then
				profile.inventory.lures[id] = held - 1
				used = id
				break
			end
		end
	end)
	if used then
		local profile = PlayerData.Get(player)
		if profile then
			Net.event("InventoryChanged"):FireClient(player, profile.inventory)
		end
	end
	return used
end

-- The world's warden carries its Core: one Warden's Core (the row's dropCount) into the key materials,
-- right after GrantAlien has written the alien. Its own profile write and push, so GrantAlien stays the
-- one plain door for every alien (a Peddler egg never drops one).
local function grantWardenCore(player: Player)
	local def = KeyMaterials[WARDEN_CORE]
	local ok = PlayerData.Update(player, function(profile)
		profile.inventory.keyMaterials[WARDEN_CORE] = (profile.inventory.keyMaterials[WARDEN_CORE] or 0) + def.dropCount
	end)
	local profile = PlayerData.Get(player)
	if ok and profile then
		Net.event("InventoryChanged"):FireClient(player, profile.inventory)
	end
end

-- A reserved encounter that ends without a catch (fled, despawned under the player, or cancelled) is
-- the Warden retreating: Quests starts the horn's cooldown and tells the client.
-- Reserved spawns are the Warden and the tutorial's trainee aliens; only the Warden's loss is a retreat.
local function reportLoss(player: Player, encounter: Encounter)
	if encounter.reserved and encounter.species == WARDEN_SPECIES then
		Quests.OnWardenRetreat(player)
	end
end

-- Remotes ----------------------------------------------------------------

-- CaptureStart(spawnId) -> (result, reason). Reasons: RateLimited, BadArgs, NoProfile, InFlight (a launch or
-- flight is in progress), Dead, Moving (MoveGuard: an impossible move was just seen), Busy, NoSpawn, Reserved (another player's Warden), Taken, NoCharacter, TooFar.
local function onCaptureStart(player: Player, spawnId: any): (Types.CaptureStartResult?, string?)
	if not Net.allow(player, "CaptureStart", START_RATE_PER_SECOND) then
		return nil, "RateLimited"
	end
	if type(spawnId) ~= "string" then
		return nil, "BadArgs"
	end
	if not PlayerData.Get(player) then
		return nil, "NoProfile"
	end
	if Flight.IsInFlight(player.UserId) then
		return nil, "InFlight"
	end
	-- MoveGuard: a dead character's position is stale, and a character that just made an impossible move (a client-set CFrame next
	-- to a far alien) may not start a catch for a few seconds.
	local canAct, actReason = MoveGuard.CanAct(player)
	if not canAct then
		return nil, actReason
	end
	local existing = encounters[player.UserId]
	if existing then
		if isStale(existing) then
			endEncounter(player.UserId)
		else
			return nil, "Busy"
		end
	end
	local spawn = Spawner.GetSpawn(spawnId)
	if not spawn then
		return nil, "NoSpawn"
	end
	local reservedFor = spawn.reservedFor
	if reservedFor and reservedFor ~= player.UserId then
		return nil, "Reserved"
	end
	local claimer = claimedSpawns[spawnId]
	if claimer and claimer ~= player.UserId then
		local other = encounters[claimer]
		if other and not isStale(other) then
			return nil, "Taken"
		end
		endEncounter(claimer)
	end
	local at = rootPosition(player)
	if not at then
		return nil, "NoCharacter"
	end
	if not ((at - spawn.part.Position).Magnitude <= Config.CaptureInteractDistance + Config.CaptureDistanceSlack) then
		return nil, "TooFar"
	end

	-- Round 18: an alien this player just left is locked a moment (spam) and then resumes where it was (no free retry).
	local memory: LeftMemory? = nil
	if Flags.Round18 then
		memory = (leftMemory[player.UserId] or {})[spawnId]
		local verdict = CatchGate.Reengage(memory, os.clock())
		if verdict == "Locked" then
			QaDiag.OnCatchInput(player, "start_refused", ("reason=locked spawn=%s"):format(spawnId))
			return nil, "Cooling"
		elseif verdict == "Fresh" then
			memory = nil
		end
	end

	-- Every check has passed: the attempt is on, so the lure is spent now (see consumeBestLure).
	local lure: string? = nil
	local lureBonus = 0
	if Config.LureAutoUse then
		lure = consumeBestLure(player)
		if lure then
			lureBonus = Lures.Lures[lure].zoneBonus
		end
	end

	local tier = Tiers.Tiers[spawn.tier]
	-- a forced variant (Studio Dev) beats the spawn's; an unknown id falls back to the default row
	local variantId = forcedVariants[player.UserId] or spawn.variant
	local row = CatchVariants.Rows[variantId] or CatchVariants.Rows[CatchVariants.Default]
	local encounter: Encounter = {
		player = player,
		userId = player.UserId,
		spawnId = spawnId,
		species = spawn.species,
		tier = spawn.tier,
		reserved = reservedFor ~= nil,
		trainee = reservedFor ~= nil and spawn.species ~= WARDEN_SPECIES,
		token = HttpService:GenerateGUID(false),
		roundsTotal = math.max(1, tier.rounds),
		round = 1,
		sweepsLeft = Config.CaptureSweepsPerEncounter,
		misses = 0,
		perfectRounds = 0,
		kindnessApplied = false,
		lure = lure,
		lureBonus = lureBonus,
		variant = row,
		tickerSpeed = tier.tickerSpeed * row.tickerSpeedScale, -- Round 18 replaces the tier speed just below
		goodZone = tier.goodZone,
		perfectZone = tier.perfectZone,
		zoneCenter = 0.5,
		driftPhase = 0,
		startClock = 0,
		deadline = nil,
		lastActivity = os.clock(),
		taps = 0,
	}
	local trialRow = trialRowFor(encounter)
	if trialRow then
		encounter.tickerSpeed = trialRow.speed * row.tickerSpeedScale
	end
	startSweep(encounter, true)
	if memory then
		-- the same alien keeps its roll and its progress (CatchTrial.Leave)
		encounter.zoneCenter = memory.zoneCenter
		encounter.round = memory.round
		encounter.sweepsLeft = memory.sweepsLeft
		encounter.misses = memory.misses
		encounter.perfectRounds = memory.perfectRounds
		encounter.kindnessApplied = memory.kindnessApplied
		applyZones(encounter)
		leftMemory[player.UserId][spawnId] = nil
	end
	-- the clock covers every round, counted from the first sweep's start
	encounter.deadline = if row.timeLimitSeconds > 0 then encounter.startClock + row.timeLimitSeconds else nil
	encounters[player.UserId] = encounter
	Analytics.Milestone(player, AnalyticsData.Milestones.CatchAttempt) -- Round 16 funnel (MEASUREMENT_PLAN.md)
	QaDiag.OnCatchAttempt(player, encounter.tier)
	QaDiag.OnCatchInput(player, "start", ("spawn=%s species=%s tier=%s round=%d resumed=%s window=%.0fms"):format(spawnId, encounter.species, encounter.tier, encounter.round, tostring(memory ~= nil), CatchGate.WindowMs(encounter.goodZone, encounter.tickerSpeed)))
	claimedSpawns[spawnId] = player.UserId
	Spawner.SetEngaged(spawnId, true)

	return {
		token = encounter.token,
		species = encounter.species,
		tier = encounter.tier,
		tickerSpeed = encounter.tickerSpeed,
		goodZone = encounter.goodZone,
		perfectZone = encounter.perfectZone,
		zoneCenter = encounter.zoneCenter,
		roundsTotal = encounter.roundsTotal,
		round = encounter.round,
		sweepsLeft = encounter.sweepsLeft,
		startClock = encounter.startClock,
		lure = encounter.lure,
		variant = row.id,
		driftPhase = encounter.driftPhase,
		deadline = encounter.deadline,
	}, nil
end

local function onCaptureHit(player: Player, token: any, clientTapTime: any): Types.CaptureHitResult?
	if not Net.allow(player, "CaptureHit", HIT_RATE_PER_SECOND) then
		return nil
	end
	local encounter = encounters[player.UserId]
	if not encounter or type(token) ~= "string" or token ~= encounter.token then
		return nil
	end
	encounter.lastActivity = os.clock()

	local spawn = Spawner.GetSpawn(encounter.spawnId)
	if not spawn then
		-- despawned mid-encounter (its condition ended, or a Warden's lifetime ran out)
		endEncounter(player.UserId)
		reportLoss(player, encounter)
		return { outcome = "Fled" }
	end

	-- Judge the tap from its timestamp alone. A stamp outside the window the network can explain
	-- is scored as a miss: too early (before the sweep started), too far ahead of the server clock,
	-- or too far behind it (a backdated stamp could otherwise be chosen to land on Perfect).
	local serverNow = now()
	local tapTime = if type(clientTapTime) == "number" and clientTapTime == clientTapTime then clientTapTime else -1
	local valid = tapTime >= encounter.startClock
		and tapTime <= serverNow + Config.LatencyAllowanceSeconds
		and serverNow - tapTime <= Config.CaptureMaxTapLagSeconds
	local pos = if valid then Capture.position(tapTime - encounter.startClock, encounter.tickerSpeed) else -1
	encounter.taps += 1

	-- The clock (a time-limited variant): a tap stamped after the deadline, or any tap that reaches the server
	-- after the deadline plus the lag allowance, means the alien bolts. The raw stamp is used whenever it is a
	-- number (valid or not); a missing or non-numeric stamp is read as arriving now.
	local deadline = encounter.deadline
	if deadline then
		local stamp = if type(clientTapTime) == "number" and clientTapTime == clientTapTime then clientTapTime else serverNow
		if stamp > deadline or serverNow > deadline + Config.CaptureMaxTapLagSeconds then
			Spawner.RemoveSpawn(encounter.spawnId, "fled")
			endEncounter(player.UserId)
			reportLoss(player, encounter)
			Analytics.Event(player, AnalyticsData.Events.Flee, 1, { tier = encounter.tier :: string })
		QaDiag.OnCatchResult(player, "fled")
			QaDiag.OnCatchResult(player, "fled")
			return { outcome = "Fled", hit = "Miss", pos = pos }
		end
	end

	-- Where the zone sits at the tap: the rolled centre drifted by the variant over the sweep so far.
	local row = encounter.variant
	local zoneAt = if valid
		then Capture.driftCenter(tapTime - encounter.startClock, encounter.zoneCenter, row.driftAmplitude, row.driftPeriodSeconds, encounter.driftPhase, row.driftClampMin, row.driftClampMax)
		else encounter.zoneCenter
	local hit: Types.HitOutcome = if valid
		then Capture.outcome(pos, zoneAt, encounter.goodZone, encounter.perfectZone)
		else "Miss"
	tallyTap(player, hit)

	local roundWon = false
	if hit == "Perfect" then
		roundWon = true
		encounter.perfectRounds += 1
	elseif hit == "Good" then
		roundWon = rng:NextNumber() < Tiers.Tiers[encounter.tier].catchChance
	end

	if roundWon then
		if encounter.round >= encounter.roundsTotal then
			local perfect = encounter.perfectRounds >= encounter.roundsTotal
			local overlay: Types.Overlay = spawn.overlay
			local species: string = spawn.species
			local tier: Types.Tier = spawn.tier
			local size: string = spawn.size
			Spawner.RemoveSpawn(encounter.spawnId, "caught")
			endEncounter(player.UserId)
			-- GrantAlien writes the record, codex, Scrap and stats, seats the alien, pushes ScrapChanged
			-- and the camp, moves pity, counts the Field Notes and announces a rare enough tier. Nil only
			-- if the profile is gone.
			local grant = Economy.GrantAlien(player, species, overlay, perfect, size, true) -- a wild catch: the active-play bonus (data/ActiveBonus)
			if not grant then
				return nil
			end
			QaDiag.OnCatchResult(player, "caught")
			QaDiag.OnCatchInput(player, "result", "outcome=caught")
			-- Only a wild catch counts on the weekly board, the Catch Rush, the daily quests and the season's track: eggs and shop aliens go
			-- through GrantAlien too (the Field Notes keep counting those, as before).
			Leaderboard.OnCatch(player)
			CatchRush.OnCatch(player)
			DailyQuests.OnCatch(player, tier, WorldClock.GetConditions(), perfect)
			Seasons.OnCatch(player, species, overlay)
			-- (Mastery.OnCatch runs inside Economy.grantAlien for every alien, so a catch needs no call here.)
			if species == WARDEN_SPECIES then
				grantWardenCore(player)
			end
			if Config.SaveNowCatchTiers[tier] then
				-- A rare catch is written to the store at once, not at the next autosave, so a crash cannot take it.
				task.spawn(PlayerData.SaveNow, player)
			end
			return {
				outcome = "Caught",
				hit = hit,
				pos = pos,
				perfect = perfect,
				species = grant.species,
				tier = tier,
				overlay = grant.overlay,
				isNew = grant.isNew,
				scrapGained = grant.scrapGained,
				scrap = grant.scrap,
				overflowScrap = grant.overflowScrap, -- the storage cap was full: the Reveal says the alien turned into Scrap
				comboScrap = grant.comboScrap, -- the Crew Combo paid on this catch (data/CrewCombo)
				zoneAt = zoneAt,
			}
		end
		-- next round: a fresh zone centre and sweep count; applyZones shrinks the zones for the round
		encounter.round += 1
		startSweep(encounter, true)
		return continued(encounter, "Round", hit, pos, zoneAt)
	end

	-- Good that failed the roll wiggles free; a miss costs a sweep too. Both count toward kindness.
	encounter.sweepsLeft -= 1
	if hit == "Miss" then
		encounter.misses += 1
		if not encounter.kindnessApplied and encounter.misses >= Config.HiddenKindnessAfterMisses then
			encounter.kindnessApplied = true
		end
		Analytics.Event(player, AnalyticsData.Events.CatchMiss, 1, { tier = encounter.tier :: string })
		QaDiag.OnCatchResult(player, "missed")
		QaDiag.OnCatchInput(player, "result", "outcome=missed")
	end
	if encounter.sweepsLeft <= 0 then
		Spawner.RemoveSpawn(encounter.spawnId, "fled")
		endEncounter(player.UserId)
		reportLoss(player, encounter)
		Analytics.Event(player, AnalyticsData.Events.Flee, 1, { tier = encounter.tier :: string })
		QaDiag.OnCatchResult(player, "fled")
		QaDiag.OnCatchInput(player, "result", "outcome=fled")
		return { outcome = "Fled", hit = hit, pos = pos, zoneAt = zoneAt }
	end
	startSweep(encounter, false)
	return continued(encounter, if hit == "Miss" then "Miss" else "Wiggle", hit, pos, zoneAt)
end

-- Walking away from a Warden is giving up on it: the spawn is removed through Quests and the cooldown runs.
local CANCEL_RATE_PER_SECOND = 2 -- CaptureCancel requests per player; cancellation has no result payload.
local function onCaptureCancel(player: Player, token: any)
	if not Net.allow(player, "CaptureCancel", CANCEL_RATE_PER_SECOND) then
		return
	end
	local encounter = encounters[player.UserId]
	if not Flags.Round18 then
		endEncounter(player.UserId)
		if encounter then
			reportLoss(player, encounter)
		end
		return
	end
	-- Round 18: a voluntary Leave. First one wins: a result that already ended the encounter leaves nothing to cancel, and a cancel
	-- naming an older token never ends a newer encounter. No reward, no flee, no Warden retreat, no Scrap.
	if not encounter or not CatchGate.CancelMatches(encounter.token, token) then
		QaDiag.OnCatchInput(player, "cancel_ignored", if encounter then "reason=stale token" else "reason=nothing open")
		return
	end
	local now = os.clock()
	local mine = leftMemory[player.UserId]
	if not mine then
		mine = {}
		leftMemory[player.UserId] = mine
	end
	local count = 0
	for id, entry in pairs(mine) do
		if now >= entry.forgetAt then
			mine[id] = nil
		else
			count += 1
		end
	end
	if count >= CatchTrial.Leave.MemoryMaxEntries then
		mine = {} -- a flood of distinct aliens: start the book again (the oldest are the ones that matter least)
		leftMemory[player.UserId] = mine
	end
	mine[encounter.spawnId] = {
		lockUntil = now + CatchTrial.Leave.ReengageLockSeconds,
		forgetAt = now + CatchTrial.Leave.MemorySeconds,
		zoneCenter = encounter.zoneCenter,
		round = encounter.round,
		sweepsLeft = encounter.sweepsLeft,
		misses = encounter.misses,
		perfectRounds = encounter.perfectRounds,
		kindnessApplied = encounter.kindnessApplied,
	}
	-- a lure spent on an attempt that never scored a tap goes back; once a tap counted it stays spent
	local lure = encounter.lure
	if lure and encounter.taps == 0 then
		PlayerData.Update(player, function(profile)
			profile.inventory.lures[lure] = (profile.inventory.lures[lure] or 0) + 1
		end)
		local profile = PlayerData.Get(player)
		if profile then
			Net.event("InventoryChanged"):FireClient(player, profile.inventory)
		end
	end
	endEncounter(player.UserId)
	QaDiag.OnCatchInput(player, "cancel", ("spawn=%s taps=%d"):format(encounter.spawnId, encounter.taps))
end

-- Public API -------------------------------------------------------------

-- Studio Dev's /variant: every encounter this player starts runs the CatchVariants row `id` instead of the
-- spawn's own, until cleared with nil (or the player leaves). An unknown id falls back to the default row.
function Catching.SetForcedVariant(player: Player, id: string?)
	if id then
		forcedVariants[player.UserId] = id
	else
		forcedVariants[player.UserId] = nil
	end
end

function Catching.Init()
	Net.event("InventoryChanged") -- consumeBestLure, grantWardenCore
	Net.func("CaptureStart").OnServerInvoke = onCaptureStart
	Net.func("CaptureHit").OnServerInvoke = onCaptureHit
	Net.event("CaptureCancel").OnServerEvent:Connect(onCaptureCancel)
end

function Catching.Start()
	PlayerData.OnReleasing(function(player: Player)
		-- Before the leave save, whatever order the services started in (the leave tests, 2026-12-02).
		-- A lure spent on an encounter cut short by leaving goes back to the bag (a played-out miss keeps it spent).
		local open = encounters[player.UserId]
		if open and open.lure then
			local lure: string = open.lure
			PlayerData.Update(player, function(profile)
				profile.inventory.lures[lure] = (profile.inventory.lures[lure] or 0) + 1
				print(("[%s] %s left mid-catch: lure %s returned (now %d)"):format(Config.WorkingTitle, player.Name, lure, profile.inventory.lures[lure]))
			end)
		end
		endEncounter(player.UserId)
		forcedVariants[player.UserId] = nil
		tapTally[player.UserId] = nil
		leftMemory[player.UserId] = nil
	end)
end

return Catching
