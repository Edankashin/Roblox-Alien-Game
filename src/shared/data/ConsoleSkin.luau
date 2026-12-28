--!strict
-- ReplicatedStorage.Shared.data.ConsoleSkin: the numbers of the Round 19B console skin that UI/Builder draws on every plate, button,
-- panel header, section strip and text box when Flags.Round18, Round19A and Round19B are all on (see Builder.consoleOn).
-- Colours come from Theme.Console and Theme.Colors; nothing here is a colour.
return {
	CornerCells = 1.6, -- a plate's corner radius, in grid cells (ConsoleStyleMath.CornerScale)
	BevelCells = 1.0, -- the lighter top strip's height in grid cells (it fades out), so a tall panel gets a thin one
	BevelMax = 0.22, -- ... and never more than this share of the plate
	LipCells = 1.1, -- the darker lower lip's height in grid cells (it fades in)
	LipMax = 0.28, -- ... and never more than this share
	LightAt = 0.62, -- a ground at or above this luminance gets plum text
	SmearTypeBelow = 0.42, -- type darker than this (0..1 luminance) on a light ground loses its outline
	MatchEps = 0.012, -- two colours this close (largest channel gap) are the same theme colour
	SweepDelaySeconds = 0.05, -- UI/ConsoleSweep: how long a changed label waits before it is judged (changes in one burst are done together)
	SweepSliceSeconds = 0.004, -- ... and how long one slice of the queue runs before it yields to the next frame
	GreySpread = 0.06, -- a plate whose channels differ by less than this is grey ...
	GreyLow = 0.5, -- ... and from this luminance up it is the old pale grey plate (becomes CreamShade)
	DisabledTextAlpha = 0.5, -- a disabled button's word, as transparency
	TrackPlumMix = 0.12, -- a progress track: the plum mixed toward the cream
	Mark = { X = 0.04, Y = 0.45, W = 0.15, H = 0.46 }, -- a chosen button's Check, as fractions of the button (Round 19B)
	Mark19C = { X = 0.07, Y = 0.5, H = 0.64, NarrowPx = 100, CornerY = 0.16, CornerH = 0.26 }, -- Round 19C: the Check with room round it, square (its height sets its width)
	Strip = { TintToward = 0.08 }, -- a section strip's face: the cream shade leaned this far to the screen's colour
	Lead = { HeightShare = 0.43, MinPx = 116, GapPx = 8, IconWidth = 0.14, TrackWidth = 0.26, TitleY = 0.04, TitleH = 0.26, DetailY = 0.3, DetailH = 0.32, RewardY = 0.63, RewardH = 0.35 }, -- the Quests lead row (UI/QuestLead): its height as a share of the list window, floored in px
	Menu = { -- the Menu list rows (UI/Hud buildRow under the skin)
		Art = { Aliens = "Alien", Ship = "Ship", Shop = "Scrap", Repair = "Repair", Crew = "Crew" }, -- row id -> UI/Art picture, where one exists
		ArtFill = 0.86, -- the picture's size, of the icon tile
	},
	ToastArt = { -- Round 19C: a toast with no pack icon gets the UI/Art picture of the first word its text holds (lower case); none matching, no icon square
		ByWord = { { "storage", "Alien" }, { "alien", "Alien" }, { "scrap", "Scrap" }, { "crew", "Crew" }, { "ship", "Ship" }, { "repair", "Repair" }, { "launch", "Launch" } } :: { { string } },
		Size = 0.7, -- the picture, of the toast's height
	},
	RewardArt = { Scrap = "Scrap", Egg = "Alien", Spin = "Fuse" } :: { [string]: string }, -- Round 19C: Gifts day tiles: a reward icon key (Egg for any EggTier) -> a UI/Art picture; others keep the pixel icon
	Pips = { -- Round 19C: rarity read without colour (Builder.rarityPips): the tier's word and as many plum pips as its rung on the ladder
		ByTier = { Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5, Cosmic = 6, Secret = 7 } :: { [string]: number },
		Slots = 7, -- the ladder's length: the empty slots stay faint so "3 of 7" reads
		PipShare = 0.62, -- a pip's size, of its slot (a slot is 1/Slots of the pip group wide, the row's height tall)
		EmptyTransparency = 0.82,
		GroupShare = 0.46, -- with the word beside it, the pips take this share of the row's width
		WordGap = 0.02,
	},
	Wheel = { -- Round 19C: the circular Gifts spin wheel (UI/GiftsScreen with Builder.wheelDisc, wheelPlaque, wheelSpoke, wheelPointer; maths in Shared/WheelMath)
		LabelRadius = 0.358, -- the middle of each prize's two chips, as a share of the wheel's width
		PlaqueW = 0.23, -- a prize's block: its width (across the segment) and its length (along the radius), shares of the wheel's width
		PlaqueH = 0.205,
		NameLen = 0.1, -- the name chip's length along the radius, outermost; the odds chip (OddsLen) is inside it, 0.005 apart
		OddsLen = 0.1,
		OddsW = 0.18, -- the odds chip is narrower (it sits nearer the hub where the segment is)
		SpokeInner = 0.24, -- a radial separator runs from here (the hub's rim) ...
		SpokeOuter = 0.465, -- ... to here (inside the plum rim)
		SpokeW = 0.012, -- its thickness, share of the wheel's width
		HubSize = 0.47, -- the round hub that holds the Spin button
		SpinW = 0.72, -- the Spin button inside the hub, shares of the hub (w^2 + h^2 <= 1 keeps its corners inside the circle)
		SpinH = 0.69,
		FlipFrom = 95, -- a prize whose turned angle is between FlipFrom and FlipTo degrees is turned over so its words never read upside down
		FlipTo = 265,
		RimPx = 3, -- the plum rim, in Theme.Stroke reference pixels
		Pointer = { Size = 0.05, Y = 0 }, -- the fixed pointer: a diamond over the rim at the top
		RarityByOdds = { { 20, "Common" }, { 12, "Uncommon" }, { 10, "Rare" }, { 5, "Epic" }, { 3, "Legendary" }, { 0, "Cosmic" } } :: { { any } }, -- a prize's odds (percent, at least) -> the tier whose colour bands its plaque
		Tints = 3, -- how many plaque tints cycle (Theme.Console.CreamLight, Cream, MintLight)
		ReducedFadeSeconds = 0.25, -- Reduced Motion: no turning; the winning plaque fades in over this long
	},
}
