--!strict
-- Every tunable timer and cap. Nothing in logic hard-codes these.
return {
	WorkingTitle = "AlienGame", -- the log prefix ("[AlienGame] ..." in Output) and nothing a player reads; it stays as it is
	GameTitle = "Catch an Alien", -- the name players see (decided 2026-10-14): the loading screen's title

	-- world clock
	DaySeconds = 180,
	NightSeconds = 90,
	WeatherMinSeconds = 120,
	WeatherMaxSeconds = 300,
	ClockTweenSeconds = 3, -- Lighting.ClockTime eases between day (12) and night (0) over this
	DayClockTime = 12,
	DuskLampClock = 17, -- a world whose day holds at this hour or later (data/Worlds dayClock) keeps its lamps lit by day: its board paints them lit
	NightClockTime = 0,

	-- Meteor Shower (server clock)
	ShowerIntervalSeconds = 7200, -- fixed server clock: showers start at multiples of this since the epoch
	ShowerDurationSeconds = 180,
	ShowerLuckBonus = 2.0, -- +200% luck for everyone on the server while it runs
	ShowerCosmicShare = 0.2, -- percent of spawns that roll Cosmic during a shower (0 outside one)
	ShowerWarnSeconds = 300, -- the countdown chip appears this long before a shower
	ShowerPushSeconds = 10, -- how often the server refreshes the shower clock on clients
	GiftDaySeconds = 86400, -- a "day played" ticks over every this many seconds of wall clock (UTC days)

	-- economy
	BaseScrapPerSecond = 1, -- a Common at level 1 in a station
	LevelSpeedStep = 0.35, -- each level above 1 adds this fraction of work speed
	StationMaxSlots = 3,
	StationStartSlots = 1,

	-- camp (stations and ship assembly)
	CrewComboToastDelaySeconds = 2.2, -- the Crew Combo notice (data/CrewCombo) waits this long after the catch so the catch card reads first
	IncomeTickSeconds = 1, -- the server accrues station Scrap this often
	AssemblyPlayerSpeed = 1, -- the player's own crew assembles at this work speed even with no aliens at the station
	ModuleQueueSlots = 1, -- R11: modules past the assembling one that can be paid ahead; each starts when the one before it finishes, also offline (Shared/ModuleQueue). Free for everyone, never sold. 0 = off (the old rule: only the active module takes payment)
	CampInteractDistance = 14, -- studs from the ship to show the Build button
	MaterialInteractDistance = 8, -- studs from a material node to show Collect
	MaterialDistanceSlack = 3, -- extra studs the server allows for movement between the tap and the check
	OfflineMinSeconds = 60, -- absences shorter than this show no welcome-back

	-- offline
	OfflineRate = 0.5,
	OfflineCapSeconds = 14400, -- cap on accrued income time (4 h of income at OfflineRate). R11: owner-approved for reversible dev testing, was 3600; revert by restoring 3600

	-- companions and gear
	CompanionSlots = 3,

	-- saves
	AutosaveSeconds = 90, -- was 180: a server crash loses at most this much unsaved play (the lock, SessionLockSeconds, must stay several times longer)
	SaveSoonSeconds = 8, -- PlayerData.SaveSoon: a spin, a Peddler buy, a code and a claim are written this soon after, calls in between share the one save
	SessionLockSeconds = 600,
	LoadRetries = 6, -- profile load attempts on join (a held lock or a DataStore error) before the player is asked to rejoin
	LoadRetrySeconds = 5, -- pause between two load attempts
	ReleaseSaveRetries = 3, -- attempts at the leave and shutdown save before the profile is dropped (the lock then expires on its own)
	ReleaseSaveRetryCapSeconds = 8, -- the doubling pause between leave-save attempts never goes above this
	SaveBudgetFloor = 8, -- an autosave or SaveSoon waits when DataStoreService has fewer UpdateAsync requests than this left (a leave save, a receipt and a teleport save never wait)
	SaveFailAlertStreak = 3, -- saves in a row that fail before the failure is reported to Analytics (the autosave is every AutosaveSeconds)
	GrantOfflineRetries = 3, -- PlayerData.GrantOffline: DataStore attempts (pause doubling from ReleaseSaveRetrySeconds, capped) before it answers false
	GrantOfflineLoadWaitSeconds = 45, -- after an offline write, how long to wait for the same player's profile to load in this server so the write is not lost under it
	ReleaseSaveRetrySeconds = 1, -- pause before the second attempt; it doubles before each later one
	UseDataStoreInStudio = true, -- Studio API access is on (owner guide Part B, 2026-10-07): Studio plays use the real saves

	-- servers
	MaxPlayers = 8,
	PreferredPlayers = 6,

	-- capture
	CaptureSweepsPerEncounter = 3,
	SaveNowCatchTiers = { Legendary = true, Cosmic = true, Secret = true } :: { [string]: boolean }, -- a catch of these tiers is saved at once, not at the next autosave
	HiddenKindnessAfterMisses = 2,
	HiddenKindnessZoneBonus = 0.20, -- both zones grow by this fraction of their width (x1.20)
	TraineeZoneBonus = 0.60, -- the tutorial's trainee aliens: both zones x1.6 (playtest round 4, 2026-12-19: a new player failed the first catch twice and took 2.5 minutes to land it)
	LatencyAllowanceSeconds = 0.10, -- a tap may be stamped this far ahead of the server clock
	CaptureMaxTapLagSeconds = 0.35, -- a tap may be stamped this far behind the server clock (network delay)
	CaptureInteractDistance = 12, -- studs from the alien to start a catch; the Catch! button shows inside this
	CaptureDistanceSlack = 3, -- extra studs the server allows for movement between the tap and the check
	CaptureZoneCenterMin = 0.25,
	CaptureZoneCenterMax = 0.75,
	CaptureSweepLeadSeconds = 0.45, -- pause between a result and the next sweep so feedback can land
	CaptureEncounterTimeoutSeconds = 30, -- an idle encounter is dropped after this
	CaptureNearMissWidth = 0.05, -- a miss within this fraction of the Good zone edge flashes the zone
	SuspectPerfectWindow = 40, -- scored taps per player before the Perfect rate is judged (Exploit-Review D1 telemetry)
	SuspectPerfectRate = 0.97, -- a Perfect share at or above this over the window logs a SuspectTiming analytics event and a warn; nothing is refused
	PerfectScrapMultiplier = 2, -- a Perfect hit multiplies the catch Scrap by this
	LureAutoUse = true, -- the best lure held is spent automatically when a catch starts

	-- fusion (the Fuse button asks the server once per level gained, species by species)
	FuseCallGapSeconds = 0.12, -- the client waits this long between FuseSpecies calls, under the server's FuseRatePerSecond
	FuseRatePerSecond = 10, -- FuseSpecies calls the server allows per player per second (a burst of levels, not a flood)
	FuseRetryWaitSeconds = 0.6, -- after a RateLimited answer the client waits this long and asks the same species again
	ConfirmTapMinSeconds = 0.8, -- a tap-again confirm (Launch, Fuse all, a storage bay): the confirming tap must come this long after the LAST tap, so mashing never confirms (the live kid fused 14 aliens at 0.4)
	ConfirmTapMaxSeconds = 4, -- to this long after it; later it asks again
	FuseRetries = 3, -- at most this many such retries per species before it gives up on it

	-- spawning
	SpawnDensityTarget = 9, -- wild aliens kept around each player (14 until 2026-11-14: Ethan, "harder to find")
	-- A server-wide ceiling on wild spawns: the density target above is per player, so spread-out players could
	-- otherwise hold far more. Reserved spawns (a summoned Warden, a trainee) do not count against it and are
	-- never blocked by it.
	SpawnMaxWild = 80,
	SpawnRespawnMinSeconds = 60,
	SpawnRespawnMaxSeconds = 90,
	SpawnRadius = 90, -- studs around each player
	SpawnMinDistanceFromPlayer = 30, -- a new spawn lands this far out at least, so a player walks and looks (10 until 2026-11-14)
	SpawnMinSeparation = 5, -- studs between wild aliens
	SpawnCampClearance = 20, -- studs beyond the camp pad edge kept free of spawns (the ship and stations sit here)
	-- Rare spots (the generated worlds' most beautiful places, data/WorldGen<id> Spots): this share of top-ups near a free spot (one
	-- within SpawnRadius of the player with no alien in it) lands inside it, and a spawn inside a spot rolls its tier with the player's
	-- luck times the spot's own luck (rarer, never bigger: the size roll is unchanged).
	RareSpotShare = 0.12,
	RareSpotInset = 0.8, -- a spot spawn lands within this fraction of the spot's radius
	SpawnCullDistance = 180, -- spawns farther than this from every player are removed
	SpawnTickSeconds = 1,
	ShadowRevealDistance = 40,
	NameplateDistance = 60, -- nameplates render inside this
	NameplateLiftStuds = 1.2, -- studs between the top of a wild alien (plus its bob) and the centre of its nameplate
	NameplateStudsH = 2, -- a wild nameplate's height in studs at range (WildRenderer scales it down near the camera); a bubble over the alien stands above it (Spectacle)
	NameplateStackRadiusStuds = 7, -- wild aliens closer than this (flat) would put their 7-stud plates on one another: the later one's plate stands higher (WildRenderer, PlateMath.StackLifts)
	NameplateStackStepStuds = 2.3, -- how much higher each plate in such a group stands: a plate's height (2) and a little air
	NameplateMaxScreenShare = 0.1, -- a wild nameplate is never taller than this share of the screen (Shared/PlateMath; it grew huge within a few studs, Studio 2026-10-22)
	NameplateMinScale = 0.05, -- the least its stud size is scaled to, with the camera nearly inside it
	NameplateRescaleStep = 0.02, -- a plate's size is rewritten only when its scale moves more than this (relative)
	RadarRefreshSeconds = 0.5, -- the radar column re-sorts the nearby aliens this often (a slower beat than the minimap's 0.1 s: the column has no positions to keep smooth, and two aliens at near the same distance swap places less often)

	-- juice: presentation timings and sizes (client only; nothing here decides an outcome)
	CameraPanSeconds = 2.5, -- the camera glides to a finished module over this
	CameraPanHoldSeconds = 1.2, -- and rests on it this long before gliding back
	CameraPanDistance = 26, -- studs the pan looks at the ship from
	CameraPanHeight = 14, -- studs above the ship the pan looks down from
	BuildCameraSeconds = 0.6, -- opening the Build tray glides the camera over the plot in this long, and back on close
	BuildCameraPitchDegrees = 55, -- the build view looks down at the plot at this angle from flat
	BuildCameraFitMargin = 1.25, -- the plot's half-diagonal times this must fit in the screen above the tray
	CrashCinematicSeconds = 2.6, -- the opening drop from the sky to the character (round 5 FTUE: was 4; first input came about 7 s in, the target is about 5)
	FirstCatchConfetti = 24, -- confetti pieces thrown at the player's first alien ever, whatever its tier (Reveal.isFirstCatchEver)
	CrashStartHeight = 140, -- studs above the camp the opening starts at
	CrashShakeStuds = 0.6, -- camera shake amplitude at touchdown
	CrashLineSeconds = 2.2, -- each crash line stays this long
	AmbienceFadeSeconds = 2, -- ambience loops crossfade over this
	-- The Legendary opening (a catch on a Legendary or higher alien, Music.Capture.intenseFromTier): the screen rumbles and the
	-- phone buzzes for this long BEFORE the catch bar opens, with the intense music already on. Reduced motion skips both.
	LegendaryRumbleSeconds = 1.2, -- the camera shake; the catch request waits this long, so the first sweep is untouched
	LegendaryRumbleStuds = 0.45, -- the shake's starting amplitude (it eases to 0 over the rumble); CrashShakeStuds is 0.6
	LegendaryHapticSeconds = 0.8, -- the Small motor's pulse (HapticService; phones and controllers that support it)
	LegendaryHapticStrength = 0.8, -- the pulse's strength, 0..1
	VfxCatchBurstSeconds = 0.8, -- the burst where a caught alien stood
	VfxModuleBurstSeconds = 1.5, -- the burst over a finished module
	VfxShowerStreaksPerSecond = 6, -- meteor streaks over the camp during a shower
	VfxPerfectFlashSeconds = 0.35, -- the white flash on a Perfect catch fades over this
	VfxAuraPulseSeconds = 1.6, -- a rare spawn's glow sprite breathes over this (Tiers aura > 0)
	VfxRevealRaysSeconds = 12, -- one full turn of the sunburst behind the reveal card
	VfxAssembleRiseSeconds = 0.8, -- the assembly effect: pieces rise from the ground ring and snap into a finished module or a placed house piece over this
	VfxAssembleFlashSeconds = 0.3, -- the white flash when the pieces land fades over this
	VfxFxRecheckSeconds = 0.5, -- how often the client re-ranks the aliens on screen: only the nearest Effects.Caps.MaxActive keep their species effects, the rest keep the tier aura
	GainFlySeconds = 0.6, -- a "+25" flies from the action button to the Scrap pill over this
	ReducedMotionFactor = 0.5, -- tween lengths shrink by this when the player's reduced-motion setting is on
	FirstWorldId = 1, -- the world every profile starts on; its ship is "the first ship" for analytics (FirstShipSeconds)
	AnalyticsEnabled = true, -- AnalyticsService events (funnel, custom, economy); off in Studio by default below
	AnalyticsInStudio = false, -- Studio sessions only print what they would send
	ReceiptMemory = 100, -- receipt ids remembered per profile so a repeated ProcessReceipt never grants twice
	ServerLuckPushSeconds = 10, -- how often the server-luck countdown is refreshed on clients
	PassCheckRetries = 3, -- UserOwnsGamePassAsync attempts on join before giving up for this session
	-- launch: the complete ship lifts off and the player moves to the next world's place
	LaunchLiftSeconds = 4, -- the ship rises over this (client animation)
	LaunchLiftStuds = 80, -- and this high before the screen fades
	LaunchFadeSeconds = 1.2, -- the fade to black at the end of the lift
	LaunchTeleportDelaySeconds = 5.5, -- the server teleports this long after Launch is accepted (lift + fade)
	LaunchHoldSeconds = 2, -- without a live place id the fade holds this long, then the camp returns
	LaunchStatsHoldSeconds = 4, -- with the statistics card on the black screen it holds this long instead (a tap ends it sooner)
	LaunchStatsStaggerSeconds = 0.25, -- each line of the card fades in this long after the one above
	LaunchSkipMinSeconds = 0.8, -- a repeat launch's lift can be skipped by a tap, but not this soon (the confirming tap is still up, and the ship should leave the ground)
	LaunchSkipHintSeconds = 1.2, -- the "Tap to skip" hint fades in this long into a repeat launch's lift
	LaunchCameraDistance = 40, -- the launch camera stands this far from the ship, on the side it already stands (R11: was 60; in a real launch the ship filled about a tenth of the frame and the trail and fanfare were specks)
	LaunchCameraHeight = 16, -- and this high above the landing slab before the ship rises
	LaunchCameraFollow = 0.4, -- it climbs this fraction of the ship's rise, so the tilt up to the ship stays gentle
	LaunchCameraFocusStuds = 8, -- it aims this far above the landing slab (the hull's middle), riding up with it
	LaunchCameraGlideSeconds = 1.5, -- the glide from the player's view to that side view (the ship is still low by then)
	-- the Heater rule (worlds whose rule is "Blizzard"): the special weather hides wild aliens beyond a short
	-- distance; a Heater placed for Scrap reveals everything inside its radius for a while
	BlizzardHideStuds = 25, -- wild aliens farther than this from the player are hidden during the blizzard
	HeaterScrap = 150,
	HeaterRadius = 40,
	HeaterSeconds = 60,
	HeaterMaxActive = 2, -- heaters one player may have burning at once
	HeaterPlaceStuds = 6, -- placed this far in front of the player
	WildBobStuds = 0.3, -- client-side idle bob amplitude
	WildBobHz = 0.6,
	WildHoverStuds = 1, -- wild aliens float this far above the ground

	-- Friend Boost (docs/GAME_DESIGN.md, co-play): per Roblox friend in the same server, up to the cap,
	-- added to station income, catch Scrap and luck; shown on the HUD as "Friend Boost +N%"
	FriendBoostPerFriend = 0.05,
	FriendBoostMaxFriends = 3,
	FriendCheckRetrySeconds = 300, -- a friendship lookup that failed is asked again after this long
	PartyEventGapSeconds = 60, -- co-play measurement: a player's Party analytics event on a friend joining or leaving goes out at most this often (the one at session start always goes); the FriendsInServer event still logs every change

	BannerDeferSeconds = 0.5, -- a server-wide catch banner waits in steps of this while the Reveal is open, up to AnnounceSeconds
	-- Quiet moments (UI/Toast): while the Reveal or a catch (the Legendary opening included) is up, new toasts and banners wait in a queue.
	ToastHoldMax = 6, -- held toasts kept; one more drops the oldest held toast (a banner is one per kind, so it never counts)
	ToastHoldGapSeconds = 0.35, -- when the moment ends the held ones show one at a time this far apart, so they never stack three deep at once
	GrantRevealQuietSeconds = 2, -- the tap on an egg claim or purchase starts a quiet moment this long (UI/Toast QuietFor); the server's announcement and the quest toasts land before AlienGranted, and the Reveal's own quiet takes over when the card opens

	WeatherParticleMax = 200, -- the weather sheet's rate x max lifetime stays under this (a phone budget); data/Weather

	-- lighting looks (data/Lighting): the client tweens between looks over this long; snaps under Reduced Motion
	LightingTweenSeconds = 2.5,

	-- Star Chart and outposts (data/Outposts has the production numbers)
	TeleportGraceSeconds = 10, -- with a live place, how long the black screen waits for a launch or fly teleport before lifting as a safety net
	FlyTeleportDelaySeconds = 1.5, -- the client fades for this long before the server teleports a Fly
	StarChartPulseSeconds = 1.2, -- the current world's card pulses with this period (off under Reduced Motion)
	StarChartTickSeconds = 1, -- the pending numbers on the chart refresh this often while it is open
	NotifyRetrySeconds = 5, -- a notifications card waiting for a clear screen (no catch, reveal, launch, fly or panel) re-checks this often
	NotifyRetryCount = 12, -- and gives up after this many re-checks (the server asks again on a later session)

	-- models (ReplicatedStorage.Models.<SpeciesId>, imported by hand: .claude/skills/import-model; the client falls back to placeholders)
	LoadModelsAtBoot = true, -- the server loads every model in data/ModelAssets with InsertService:LoadAsset at boot (Services/Models), skipping names already installed in the place
	ModelLoadTimeoutSeconds = 20, -- boot waits at most this long for the loads before the world is built; late arrivals still land in the folder
	LoadingScreenMaxSeconds = 25, -- src/first/LoadingScreen (ReplicatedFirst) always removes itself after this long, even if the client bootstrap never starts, so a broken boot cannot trap the player behind it; set above ModelLoadTimeoutSeconds plus the profile load. The script keeps its own copy of this number for when Config has not arrived
	LoadingScreenHardMaxSeconds = 75, -- the loading screen's ceiling: LoadingScreenMaxSeconds counts from the last time the model count moved (a slow boot keeps the screen), this from the start
	ModelLoadConcurrency = 8, -- LoadAsset calls in flight at once
	ModelFolderName = "Models",
	PropsFolderName = "Props", -- ReplicatedStorage.<ModelFolderName>.<PropsFolderName>.<Name>: imported scenery Models (trees, rocks, ship hull, station and heater meshes), by hand; builders fall back to part-built placeholders
	HeaterPropName = "HeaterLamp", -- the Props entry the Heaters service stands on its disc, when imported
	PropScaleJitter = 0.1, -- scattered props (trees, rocks, geyser cones) are scaled 1 +- this
	ModelFacesPlusZ = true, -- true when the imported meshes face +Z: clones turn 180 degrees so the eyes face -Z, the Roblox front (the block-cell uploads put the FacePlate on +Z: Studio 2026-10-22)
	ModelWildScale = 1, -- multiplier on the mesh's own size for wild aliens
	ModelWorkerScale = 1, -- multiplier on the mesh's own size for station workers, on top of Camp.WorkerScale
	ModelViewportScale = 1, -- multiplier on the mesh's own size in the Reveal card and the Codex pedestal
	ModelGlossReflectance = 0.25, -- MeshPart.Reflectance (0 to 1) for a model slot marked glossy in its materials.json (eyes, highlights): a soft environment sheen on SmoothPlastic, the cheap specular dot (Surface-Pass.md layer A)
	SurfaceTemplatesFolderName = "SurfaceTemplates", -- ReplicatedStorage.Shared.<this>.<Textures key>: one prebuilt SurfaceAppearance per data/Textures row (Rojo builds them from src/shared/SurfaceTemplates, tools/surface_templates.py); Services/Models clones one onto each textured slot, because a Script cannot create its own (SurfaceAppearance-Capability.md)
	SurfaceTemplatesWaitSeconds = 3, -- boot waits at most this long for that folder; after that textures are skipped with one warning and the parts keep their plain look

	-- Field Notes and the Warden
	ShrineInteractDistance = 14, -- studs from the shrine centre to offer "Sound the horn"
	ShrineScatterClearance = 6, -- rocks and trees keep this far outside the shrine ring
	WardenSummonOffset = 6, -- the summoned Warden appears this far from the shrine centre, toward the camp
	WardenEncounterSeconds = 180, -- a summoned Warden waits this long before it retreats
	WardenRetreatSeconds = 900, -- after a failed or expired encounter the horn works again after this
	WardenZoneShrinkPerRound = 0.85, -- a multi-round capture multiplies both zones by this each round after the first

	-- tutorial
	TutorialPollSeconds = 1, -- the server checks position-based steps (the Forest walk) this often
	TutorialSpawnRespawnSeconds = 5, -- a guaranteed trainee alien that fled comes back after this (it was 20: a failed FIRST catch, about one in three, left a new player with nothing to do for 20 s)

	-- announcements
	AnnounceMinTier = "Rare", -- catches of this tier and above are announced to the whole server
	AnnounceSeconds = 4, -- how long the server-wide banner stays up

	-- luck
	LuckCap = 8.0,
	PityStepPerCatch = 0.05, -- added to luck for each catch without a Rare+
	PityMax = 1.0,
	PityResetMinTier = "Rare", -- a catch of this tier or above resets the pity bonus to 0

	-- Peddler
	PeddlerIntervalSeconds = 300, -- a visit starts this often, measured from the previous visit's start
	PeddlerFirstVisitSeconds = 20, -- the first visit after a server boots lands this soon
	PeddlerVisitSeconds = 90, -- how long the ship stays
	PeddlerInteractDistance = 12, -- studs from the ship to show Trade
	PeddlerDistanceSlack = 3, -- extra studs the server allows for movement between the tap and the check
	PeddlerDescendSeconds = 2.5, -- client landing and take-off tween
	PeddlerHoverHeight = 60, -- where the ship waits in the sky between visits

	-- power-ups
	BuffTickSeconds = 1, -- the server counts active power-ups down this often, only while the player is online
	BuffPushSeconds = 5, -- and tells the client the remaining seconds this often (the client counts between pushes)
	LuckNightBonus = 0.25, -- luck bonus while it is night (design: night, for night-conditional species)

	-- "What's on" card (UI/QuestsScreen) and Shared/Countdown
	WhatsOnRefreshSeconds = 1, -- the card redraws this often while the Quests screen is open, never while it is closed
	CountdownDaysOnlyFrom = 3, -- a countdown of this many whole days or more drops the hours ("4d", not "4d 7h")
	FavoriteRatePerSecond = 4, -- SetFavorite calls per player per second (Alien Index stars, Decision B76)
	FirstCrewMomentWaitSeconds = 20, -- Round 16: how long the first alien's "got to work" camera glance waits for the reveal or a panel to close before giving up (presentation only)
}
