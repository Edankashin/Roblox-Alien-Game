--!strict
-- ReplicatedStorage.Shared.data.Onboarding: every number and key of the Round 19B onboarding (behind data/Flags.Round19B):
-- which tutorial steps a first wild recruit of ANY species advances, the starter job, the premise lines, the Stream Bend clue and its
-- Codex habitat stamp. Strings are keys into strings/en (prefix ONB_). The logic is Shared/OnboardingMath, proven by tests/OnboardingMath.spec.
local Onboarding = {
	-- Tutorial step ids (data/Tutorial) whose catchSpecies trigger a recruit of any species meets. T2 is "recruit your first alien" (the
	-- trainee is a Moop but any wild alien the player chooses to catch counts); T4 is "recruit a second alien" (trainee Puffpuff).
	-- Rarity grants nothing extra: the catch pays exactly what Economy.GrantAlien pays for that species, and nothing here spawns anything.
	FirstRecruitSteps = { T2 = true, T4 = true } :: { [string]: boolean },
	StarterJob = "Gather", -- data/Jobs: the station the first crew member is guided to (a Moop's job); a species without it gets the station note
	StarterSpecies = "Mossbop", -- the species the guidance suggests by the wreck when nothing eligible is in range (the trainee's species)
	PremiseKeys = { "ONB_PREMISE_1", "ONB_PREMISE_2" },
	PremiseLineSeconds = 4, -- how long each premise line holds on the plate (the second follows the first; the plate never blocks input)
	WorldShortKey = "ONB_WORLD_", -- strings ONB_WORLD_<id>: the short name the premise uses ("Verdant"); the data/Worlds name when absent
	-- The clue during ship assembly (the tracker's reason line, never a timer): shown from the step that follows the first payment until
	-- the Codex stamp is held. Reaching Stream Bend (data/WorldGen1R19B habitat id StreamBend) records the stamp once, server-side.
	Clue = {
		FromStep = 4, -- tutorial step index: the Hull Frame is paid, the ship is assembling
		HabitatId = "StreamBend",
		HabitatX = 190, -- the habitat's centre in data/WorldGen1R19B (x, z), the radius counts as reached
		HabitatZ = -104,
		Radius = 18,
		-- Round 19C: the blue-stone trail's first stone (the environment's 31 stones run (21,-21) -> (191,-105) -> (177,-159)): a player exploring within
		-- TrailRadius of it sees the clue as a reason under their objective, before step FromStep, never in place of the objective.
		TrailStart = { x = 21, z = -21 },
		TrailRadius = 45,
		StampKey = "Stamp_StreamBend", -- profile.seen (optional map, absent keys read false: no migration), written only by the server
		LineKey = "ONB_CLUE",
		StampKeyLine = "ONB_STAMP",
		HabitatNameKey = "HABITAT_STREAM_BEND",
	},
	StampPollSeconds = 2,

	-- Round 19C (Flags.Round19C): every number and key of the alternative onboarding paths. The logic is Shared/OnboardingMath.
	Round19C = {
		-- One verb. Under the flag the guidance and premise strings read "Catch" where the 19B lines said "Recruit": base key -> 19C key
		-- (strings/en). The 19B keys stay for the flag-off build; "joined your crew!" (ONB_JOINED) is deliberately kept.
		TermKeys = {
			ONB_PREMISE_2 = "ONB_PREMISE_2_C",
			ONB_GOAL_FAR = "ONB_GOAL_FAR_C",
			ONB_GOAL_KEY = "ONB_GOAL_KEY_C",
			ONB_GOAL_TOUCH = "ONB_GOAL_TOUCH_C",
			ONB_GOAL_WHY = "ONB_GOAL_WHY_C",
			ARRIVAL_PREMISE = "ARRIVAL_PREMISE_C",
			FG_APPROACH_LINE = "FG_APPROACH_LINE_C",
		} :: { [string]: string },
		-- Exploring before the first Catch: Moop is named only while the trainee stands within StarterRadius of the player; beyond it the
		-- nearest catchable wild alien is named when it is within NearestRadius, else the line says to explore and names nobody far away.
		StarterRadius = 70, -- studs (flat) from the player to the trainee
		NearestRadius = 90, -- studs from the player to the nearest catchable wild alien
		-- A failed or abandoned catch: one encouraging line for RetrySeconds, the objective unchanged (never a dead end).
		Retry = { Seconds = 6, MissKey = "ONB_RETRY_MISS", LeaveKey = "ONB_RETRY_LEAVE" },
		-- Catch Rush: eligible after the first ship repair is COMPLETED (a module with completedAt), or when the profile already shows
		-- a later world or a finished tutorial (existing players keep it). Ineligible players see LockedKey and are paid normal Scrap only.
		Rush = { LockedKey = "RUSH_LOCKED", LockedAttribute = "RushLocked" },
	},
}

return Onboarding
