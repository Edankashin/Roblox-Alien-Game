--!strict
-- ReplicatedStorage.Shared.data.HowToPlay: every number and key of the How to Play screen (UI/HowToPlayScreen, behind data/Flags.Round19A).
-- Owner request, Round 19A: "Explain why the player is stranded, why aliens need to be caught, how catching works, how workers earn Scrap, how to
-- construct ship components, how to discover new worlds, how to use collection and fusion features. Use short visual explanations and
-- contextual guidance." Seven cards in that order; each is a picture (UI/Art key), a short title, ONE sentence (at most MaxWords words) and a
-- "where" line naming the real button. Strings are keys into strings/en. Fractions are of the screen's width (x) or height (y) unless a name says Px.
export type Card = { id: string, art: string, title: string, line: string, where: string, fusionCount: boolean? }

local Cards: { Card } = {
	{ id = "Stranded", art = "ShipBroken", title = "HOWTO_1_TITLE", line = "HOWTO_1", where = "HOWTO_1_WHERE" },
	{ id = "WhyCatch", art = "Alien", title = "HOWTO_2_TITLE", line = "HOWTO_2", where = "HOWTO_2_WHERE" },
	{ id = "Catch", art = "Catch", title = "HOWTO_3_TITLE", line = "HOWTO_3", where = "HOWTO_3_WHERE" },
	{ id = "Scrap", art = "Crew", title = "HOWTO_4_TITLE", line = "HOWTO_4", where = "HOWTO_4_WHERE" },
	{ id = "Build", art = "Repair", title = "HOWTO_5_TITLE", line = "HOWTO_5", where = "HOWTO_5_WHERE" },
	{ id = "Worlds", art = "Shuttle", title = "HOWTO_6_TITLE", line = "HOWTO_6", where = "HOWTO_6_WHERE" },
	{ id = "Fuse", art = "Fuse", title = "HOWTO_7_TITLE", line = "HOWTO_7", where = "HOWTO_7_WHERE", fusionCount = true },
}

local HowToPlay = {
	MaxWords = 14, -- a card's sentence, written for a nine-year-old
	MinTextPx = 14, -- Theme.TextSize.Min
	DisplayOrder = 20, -- the modal screens' layer (over the HUD at 10 and the plate at 12; the reveal and toasts sit above)
	MenuId = "HowTo", -- the Menu row's id (Hud.AddMenuRow, data/Menu RowOrder) and the Screens registry name
	Panel = {
		Width = 0.74,
		Height = 0.84,
		PadShare = 0.03, -- of the screen's height (at least PadMinPx)
		PadMinPx = 8,
		HeaderShare = 0.12, -- the title row, of the screen's height (at least NavMinPx: the Close pill is a tap target)
		NavShare = 0.12, -- the Back / indicator / Next row
		NavMinPx = 44,
		TitlePx = 0.06, -- the panel title and the card title, of the screen's height (clamped TitleMinPx..TitleMaxPx)
		TitleMinPx = 18,
		TitleMaxPx = 34,
		BodyPx = 0.054, -- one step up (2026-12-26 review: the lower third of the card was empty at 1081x547)
		BodyMaxPx = 30,
		WherePx = 0.045, -- the "Where:" hint
		LineGap = 1.12,
		GlyphEm = 0.6, -- the headless estimate's average glyph width over its size (Fredoka)
		ArtShare = 0.34, -- the picture's side, of the panel's width (never taller than the card area)
		ArtShrinkSteps = { 1, 0.8, 0.62, 0.48, 0.36, 0.24, 0 }, -- of that side, tried in order until the tallest card's text fits above the Back / Next row
		ButtonWidthShare = 0.26, -- Back and Next, of the panel's width (at least NavMinPx * 2.4)
		CloseWidthShare = 0.22,
		GapShare = 0.012,
	},
}

return { Cards = Cards, HowToPlay = HowToPlay }
