--!strict
-- ReplicatedStorage.Shared.data.MissionBriefing: every number and key of the Round 19A onboarding (behind data/Flags.Round19A):
-- the mission briefing (UI/MissionBriefing), the objective plate's reason lines, its picture per step and its ship chip, and the
-- milestone explainers. Strings are keys into strings/en. Fractions are of the screen's width (x) or height (y) unless a name says Px.
-- Format chosen: ONE panel with all four beats as a left-to-right chain with arrows (see docs/production/reviews/r19a_onboarding_script.md):
-- at 568x320 one glance shows the whole loop and one tap ends it; four separate taps cost three extra taps and hide the chain.
export type Beat = { id: string, art: string, text: string }

local Beats: { Beat } = {
	{ id = "Crashed", art = "ShipBroken", text = "BRIEF_1" },
	{ id = "Crew", art = "Alien", text = "BRIEF_2" },
	{ id = "Scrap", art = "Scrap", text = "BRIEF_3" },
	{ id = "Launch", art = "Launch", text = "BRIEF_4" },
}

local Briefing = {
	SeenKey = "Briefing_1", -- profile.seen key (data/Cinematics SeenKeys lists it, so the MarkSeen remote accepts it): once per profile
	MaxWordsPerBeat = 8,
	MinTextPx = 14, -- the floor (Theme.TextSize.Min)
	AutoCloseSeconds = 16, -- the panel closes itself; nothing is ever held (movement is never locked, only Space/E are taken while it is open)
	InputGuardSeconds = 0.6, -- a key held from the arrival never dismisses it
	StartDelaySeconds = 0.5, -- after the arrival's end or skip
	DisplayOrder = 31, -- over the objective plate (12) and notices, under the loading and cinematic layers
	-- Panel geometry. Everything below is a share of the SCREEN; the layout is checked at 1920x1080, 667x375 and 568x320 (tests/MissionBriefing.spec).
	Panel = { Width = 0.88, MaxHeight = 0.86, CentreX = 0.5, CentreY = 0.5, PadShare = 0.025, TitlePx = 0.062, TitleMaxPx = 40, BodyPx = 0.04, BodyMaxPx = 26, ArrowShare = 0.05, GapShare = 0.012, ButtonHeight = 0.13, ButtonWidth = 0.3, ButtonMinPx = 44, ArtAspect = 1.1, LineGap = 1.12, GlyphEm = 0.56 },
	ReopenHint = "HOWTO_NAME",
}

-- The objective plate (UI/TutorialHint under Round19A): the picture per tutorial step, the reason line per step lives on data/Tutorial.
local PlateArt: { [string]: string } = { T2 = "Alien", T1 = "Repair", T3 = "Ship", T4 = "Alien", T5 = "Alien", T6 = "Ship", T7 = "Verdant" }
local PlateFallbackArt = "Ship" -- opening, ship-need and notes lines

-- Milestone explainers: seen-keys (data/Cinematics SeenKeys), plate line and reason keys. Each shows once per profile for Seconds.
local Milestones = {
	Seconds = 7,
	Crew = { seen = "Milestone_Crew", line = "MS_CREW", why = "MS_CREW_WHY" },
	Scrap = { seen = "Milestone_Scrap", line = "MS_SCRAP", why = "MS_SCRAP_WHY" },
	Paid = { seen = "Milestone_Paid", line = "MS_PAID", why = "MS_PAID_WHY" },
	Done = { seen = "Milestone_Done", line = "MS_DONE", why = "MS_DONE_WHY" },
}

-- The plate's measuring numbers for the headless estimate (the UI measures with TextService): Fredoka's average glyph width over its size.
local Plate = { ChipGapShare = 0.5, ChipIconShare = 1.0, ChipPadShare = 0.35, GlyphEm = 0.56 }

return { Beats = Beats, Briefing = Briefing, PlateArt = PlateArt, PlateFallbackArt = PlateFallbackArt, Milestones = Milestones, Plate = Plate }
