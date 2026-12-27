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
		StampKey = "Stamp_StreamBend", -- profile.seen (optional map, absent keys read false: no migration), written only by the server
		LineKey = "ONB_CLUE",
		StampKeyLine = "ONB_STAMP",
		HabitatNameKey = "HABITAT_STREAM_BEND",
	},
	StampPollSeconds = 2,
}

return Onboarding
