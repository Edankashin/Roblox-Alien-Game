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
	-- Panel geometry (Round 19A review, 2026-12-25: the first panel took 88% of a 1081x547 window and sat over the Scrap counter and the plate).
	-- A compact card: a title row with the button at its right, then the four beats as a 2 by 2 grid (a picture beside its words), an arrow
	-- between the two columns. Width is a share of the SCREEN (at least MinWidthPx so the words fit a phone, at most MaxWidth so the left
	-- column of buttons and the right edge stay clear); the panel's top never rises above TopMin (under the Scrap counter and the objective
	-- plate). LipShare mirrors data/ConsoleHud Panel.LipShare (a spec checks they agree); content ends LipClearPad pads above the lip. Checked at 1920x1080, 1081x547, 667x375 and 568x320 (tests/MissionBriefing.spec).
	Panel = { Width = 0.62, MinWidthPx = 400, MaxWidth = 0.72, MaxHeight = 0.58, TopMin = 0.38, BottomMax = 0.97, PadShare = 0.028, TitlePx = 0.06, TitleMaxPx = 40, BodyPx = 0.04, BodyMaxPx = 26, ArrowShare = 0.05, GapShare = 0.014, ButtonHeight = 0.1, ButtonWidth = 0.3, ButtonMinPx = 44, ArtShare = 0.12, ArtMinPx = 36, ArtMaxCell = 0.4, LineGap = 1.12, GlyphEm = 0.6, LipShare = 0.14, LipClearPad = 0.6 },
	ReopenHint = "HOWTO_NAME",
}

-- The objective plate (UI/TutorialHint under Round19A): the picture per tutorial step, the reason line per step lives on data/Tutorial.
-- Round 19A review: ONE picture for the plate, the supplied shuttle (assets/art19a/Shuttle.png, from the reference package), on every line.
local PlateArt: { [string]: string } = { T2 = "Shuttle", T1 = "Shuttle", T3 = "Shuttle", T4 = "Shuttle", T5 = "Shuttle", T6 = "Shuttle", T7 = "Shuttle" }
local PlateFallbackArt = "Shuttle" -- opening, ship-need and notes lines

-- FieldGuide stages (Shared/FieldGuide) by the real tutorial step id: which step shows which card. Steps not named keep their own tracker
-- line. T3 (pay for the Hull Frame) shows the "fit the plates" card because the plates are already in hand when it starts; T6 (the crew builds)
-- is the "assign" card: our crew is assigned automatically (docs/GAME_DESIGN.md: auto-assign), so it says "See Moop at work", not a fake action.
local Stages: { [string]: string } = { T2 = "approach", T1 = "plates", T3 = "plates", T6 = "assign" }

-- The premise, stated once in the objective area when the briefing closes or is skipped (strings key), for PremiseSeconds, then the objective.
local Premise = { Line = "ARRIVAL_PREMISE", Seconds = 6 }

-- Milestone explainers: seen-keys (data/Cinematics SeenKeys), plate line and reason keys. Each shows once per profile for Seconds.
local Milestones = {
	Seconds = 7,
	Crew = { seen = "Milestone_Crew", line = "MS_CREW", why = "MS_CREW_WHY" },
	Scrap = { seen = "Milestone_Scrap", line = "MS_SCRAP", why = "MS_SCRAP_WHY" },
	Paid = { seen = "Milestone_Paid", line = "MS_PAID", why = "MS_PAID_WHY" },
	Done = { seen = "Milestone_Done", line = "MS_DONE", why = "MS_DONE_WHY" },
}

-- The plate's measuring numbers for the headless estimate (the UI measures with TextService): Fredoka's average glyph width over its size.
local Plate = { ChipGapShare = 0.5, ChipIconShare = 1.0, ChipPadShare = 0.35, GlyphEm = 0.56, MaxHeightShare = 0.34 }

return { Beats = Beats, Briefing = Briefing, Stages = Stages, Premise = Premise, PlateArt = PlateArt, PlateFallbackArt = PlateFallbackArt, Milestones = Milestones, Plate = Plate }
