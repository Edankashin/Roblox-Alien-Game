--!strict
-- Names the server sends to AnalyticsService. Changing a name here changes the Creator Hub charts, so
-- treat them as stable once live. The onboarding funnel has one step per tutorial step (data/Tutorial
-- Steps, in order) plus the final "Done" step; custom events carry a value and a few fields.
return {
	OnboardingFunnel = "Onboarding", -- LogOnboardingFunnelStepEvent (Roblox's own onboarding funnel, counted once per user, so a returning player re-sending the steps it passed adds nothing); this name labels the Output line; step N = tutorial step N reached, step #Steps + 1 = done
	-- The per-session funnel (Roblox's recurring funnel, LogFunnelStepEvent): one step each time a player first does the thing in a
	-- session, in this order. It answers "of the players who joined, how many touched the game, tried a catch, caught, seated an
	-- alien and paid a ship part", per session, with the time between steps. Step 1 is sent on join.
	SessionFunnel = {
		Name = "Session",
		Steps = { "Join", "Interact", "CatchAttempt", "Catch", "Assign", "ModulePaid" } :: { string },
	},
	Milestones = { Interact = "Interact", CatchAttempt = "CatchAttempt", Catch = "Catch", Assign = "Assign", ModulePaid = "ModulePaid" }, -- the funnel steps a service reports (Analytics.Milestone)
	Interact = { MoveStuds = 6, PollSeconds = 2 }, -- first interaction = the character moved this far from where it first stood (the service watches, no hook), polled this often
	Events = {
		Milestone = "Milestone", -- value: seconds since the player joined this session; field step (a SessionFunnel step). Once per player per session
		SessionStart = "SessionStart", -- value: whole days since the profile was last saved (0 for a new profile); fields kind (new, return), cohort (D0, D1, D2_6, D7_13, D14: days since firstSeen). Once per join
		Catch = "Catch", -- value 1; fields friends (the player's Roblox friends in this server at the catch, 0 when none; split Catch rows by it for co-play), perfect, species. Roblox keeps three custom fields per event, so tier is not sent: it is the species' tier (data/Species)
		CatchMiss = "CatchMiss", -- value 1; fields tier (a sweep missed)
		Flee = "Flee", -- value 1; fields tier
		SuspectMove = "SuspectMove", -- value: 1 per flagged impossible move (MoveGuard); logged, never acted on beyond a short refusal window
		SuspectTiming = "SuspectTiming", -- value: the Perfect share over the window as a whole percent; fields window (Config.SuspectPerfectWindow); logged, never acted on (Exploit-Review D1)
		FirstCatchSeconds = "FirstCatchSeconds", -- value: seconds since firstSeen, once
		FirstModuleSeconds = "FirstModuleSeconds", -- value: seconds since firstSeen, once
		FirstShipSeconds = "FirstShipSeconds", -- value: seconds since firstSeen, once: World 1's last module finished (the first ship)
		ModuleComplete = "ModuleComplete", -- value 1; fields moduleId, worldId
		ShowerAttend = "ShowerAttend", -- value 1 per player online when a shower starts
		PeddlerBuy = "PeddlerBuy", -- value 1; field offer kind
		GiftClaim = "GiftClaim", -- value: day
		Spin = "Spin", -- value 1; field segmentId
		PlaytimeGift = "PlaytimeGift", -- value: the gift's index (1 to 6, data/Playtime)
		WardrobeBuy = "WardrobeBuy", -- value: the Scrap paid; fields id, slot (a Ship Wardrobe item bought)
		MasteryStar = "MasteryStar", -- value: the star gained (2 all labelled sizes, 3 Elder or fused); fields species (data/Mastery)
		SetComplete = "SetComplete", -- value: the star a Codex page's Set reached (1 to 3), paid once; fields world (data/Mastery)
		ShopBuy = "ShopBuy", -- value 1; fields kind, id, and source for Robux items (receipt: a product bought now; pass: a pass bought now; owned: a pass found on join; dev: a Studio command). Count purchases as source receipt or pass only
		ShopDuplicate = "ShopDuplicate", -- value 1; fields id, deferred: a `once` product paid for again was fulfilled with its make-good (data/Shop DuplicateGrants)
		ShopPending = "ShopPending", -- value 1; fields id, part, reason: a grant part its owner refused for good is owed to the buyer (delivered on a later load)
		ShopPendingDelivered = "ShopPendingDelivered", -- value 1; fields id, part: an owed part was delivered
		SessionSeconds = "SessionSeconds", -- value: seconds, on leave
		Launch = "Launch", -- value 1; fields from, to (world ids)
		Fly = "Fly", -- value 1; fields from, to (world ids): a Star Chart flight
		GroupReward = "GroupReward", -- value 1: the group gift claimed
		Referral = "Referral", -- value 1; field role (invitee, inviter)
		NotifyAsk = "NotifyAsk", -- value 1; field answer (yes, no)
		DailyQuest = "DailyQuest", -- value 1; fields period (daily, weekly), id, action (claim, reroll)
		Code = "Code", -- value 1; field id
		FriendsInServer = "FriendsInServer", -- value: friends of the player in this server, on every change
		Party = "Party", -- co-play (docs/GAME_DESIGN.md section 13): value = the player's friends in this server, field players = the server's player count; once at session start (profile loaded and the friend lookups answered), then when a friend joins or leaves, at most one per player per Config.PartyEventGapSeconds
		CatchRush = "CatchRush", -- value: the player's catches in a round; field rank (0 = unranked)
		Fuse = "Fuse", -- value: the kept copy's new level; field species
		Companion = "Companion", -- value 1; fields action (follow, unfollow, token), species
		Mount = "Mount", -- value 1; fields action (mount, dismount), species, traversal
		MailClaim = "MailClaim", -- value 1; field from
		Display = "Display", -- value 1; fields action (on, off), species
		HomePlace = "HomePlace", -- value: the Scrap paid; fields item
		HomeRemove = "HomeRemove", -- value 1; fields item
		SaveFailed = "SaveFailed", -- value: failed attempts in a row; field where (autosave, release). A save that did not land after its retries: progress at risk
		SaveLockRefused = "SaveLockRefused", -- value 1; field where (load, save). Another server holds the profile's session lock
		Admin = "Admin", -- value 1; fields action (luck, shower, weather, say), by (the developer's user id); once per server that applies it
		Sighting = "Sighting", -- value 1 per player online when a Warden sighting starts; field species
		WeeklyFlip = "WeeklyFlip", -- value: the rotation index; fields species, weather; once per server when the week changes
		SeasonStart = "SeasonStart", -- value 1 per player online when a season begins (or is forced on); field id
		SeasonClaim = "SeasonClaim", -- value 1; fields id (the season), quest
		Rest = "Rest", -- value: seconds rested; field earned (the Scrap the crew made meanwhile); on waking or leaving
		Visit = "Visit", -- value 1; fields owner (the home's owner user id), how (here: the view switched in this server; trip: a reserved server)
		Wave = "Wave", -- value: the Scrap paid the visitor; fields owner, species
		UiOpen = "UiOpen", -- value 1; field screen (one of UiOpen.Screens below): a collection screen was opened (R-COLL-015)
		TutorialSkipped = "TutorialSkipped", -- value: the step left behind when a profile left World 1 mid-tutorial; field world (the one moved to)
	},
	Economy = {
		Currency = "Scrap",
		Sources = { Catch = "Catch", Codex = "Codex", Income = "Income", Gift = "Gift", Playtime = "Playtime", Spin = "Spin", Offline = "Offline", Outpost = "Outpost", Social = "Social", Rush = "Rush", Habitat = "Habitat", Mail = "Mail", Wave = "Wave", Release = "Release", Overflow = "Overflow", Combo = "Combo" }, -- Release: aliens released for Scrap; Overflow: a catch past the storage cap (data/Storage) turned into Scrap
		Sinks = { Module = "Module", Shop = "Shop", Peddler = "Peddler", Heater = "Heater", Outpost = "Outpost", Home = "Home", StorageBay = "StorageBay", Wardrobe = "Wardrobe" }, -- Wardrobe: a Ship Wardrobe item bought (data/Wardrobe); StorageBay: a Storage Bay level bought (data/Storage)
	},
	-- Screen opens the client may report (the UiOpened event). Only these names are accepted, each at most MaxPerSession times
	-- a session, so a modified client cannot invent event names or flood the charts.
	UiOpen = {
		Screens = { Codex = true, Aliens = true, Gallery = true, AlienDetail = true } :: { [string]: boolean },
		MaxPerSession = 20,
		RatePerSecond = 2,
	},
	IncomeFlushSeconds = 60, -- passive income is reported as one source event per player every this many seconds
}
