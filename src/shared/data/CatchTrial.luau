--!strict
-- ReplicatedStorage.Shared.data.CatchTrial: every number of the Round 18 catch trial (behind Flags.Round18): the owner's difficulty
-- table (O17, "common catch timing too hard, especially Pip"), the deliberate-start rules (O18) and the Leave exit (O18, "no catch exit").
-- The table is the owner's PROPOSAL, applied as given; see docs/production for the measured windows. There is no Mythical tier in
-- data/Tiers (the ladder is Common, Uncommon, Rare, Epic, Legendary, Cosmic, Secret), so that row of the owner's list has no home.
-- Secret has no row: it keeps its Round 17 numbers.

local CatchTrial = {}

-- Per tier: `good` is the Good zone's width as a fraction of the bar (replaces the tier's goodZone); `speed` is the ticker speed in bar
-- lengths per half-cycle-second, used as the tier's tickerSpeed (replaces it; the variant's tickerSpeedScale still multiplies).
-- "Tutorial" is the reserved tutorial trainee, which also drops Config.TraineeZoneBonus (it would stack on this row).
CatchTrial.Tiers = {
	Tutorial = { good = 0.70, speed = 0.55 },
	Common = { good = 0.60, speed = 0.65 }, -- coordinator: the owner's proposal (0.55 / 0.70) gives about 393 ms a pass, under the 450 ms floor; this gives about 460 ms (Round 17: 150 ms)
	Uncommon = { good = 0.45, speed = 0.85 },
	Rare = { good = 0.35, speed = 1.00 },
	Epic = { good = 0.28, speed = 1.10 },
	Legendary = { good = 0.23, speed = 1.20 },
	Cosmic = { good = 0.16, speed = 1.40 },
} :: { [string]: { good: number, speed: number } }

CatchTrial.PerfectShare = 0.33 -- the optional Perfect zone: this share of the Good zone (Round 17 Common was 0.10 of 0.30)

CatchTrial.Start = {
	-- Keys and buttons that may START an encounter. Each must be a fresh down edge made while a target is eligible.
	-- Space and gamepad A are the jump controls and no longer start a catch under the trial.
	StartKeys = { "E", "ButtonX" },
	-- Keys whose "held" state is remembered so one already down when something changed does not count.
	WatchedKeys = { "E", "ButtonX", "Space", "ButtonA" },
	PromptStickStuds = 1.5, -- the alien the prompt names keeps it unless another is this much nearer
	TapGraceSeconds = 0.3, -- the bar ignores taps this long after it opens, so the press that started it can never score
}

CatchTrial.Leave = {
	CancelKeys = { "Q", "Backspace" }, -- NOT Escape, which Roblox owns
	CancelButtons = { "ButtonB" },
	ButtonPosition = { 0.5, 0.89 }, -- Scale centre: under the bar, between the thumbstick and the jump button
	ButtonSize = { 0.22, 0.12 }, -- Scale
	ButtonMinHeightPx = 44, -- the touch floor
	RoundLabelPosition = { 0.28, 0.915 }, -- the "Round n/m" line moves aside for the button
	-- Re-engage rule (smallest safe one): the alien keeps the zone centre, the round, the sweeps left, the misses and the kindness it had
	-- when the player left, for as long as the memory lives, so leaving is never a free retry; a short lock stops button spam.
	ReengageLockSeconds = 0.75,
	MemorySeconds = 120,
	MemoryMaxEntries = 12, -- remembered encounters per player
}

CatchTrial.Qa = {
	PromptLogSeconds = 1, -- a prompt-eligible log line for the same target at most this often
}

return CatchTrial
