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
	Strip = { TintToward = 0.08 }, -- a section strip's face: the cream shade leaned this far to the screen's colour
	Lead = { HeightShare = 0.43, MinPx = 102, GapPx = 8, IconWidth = 0.14, TrackWidth = 0.26 }, -- the Quests lead row (UI/QuestLead): its height as a share of the list window, floored in px
	Menu = { -- the Menu list rows (UI/Hud buildRow under the skin)
		Art = { Aliens = "Alien", Ship = "Ship", Shop = "Scrap", Repair = "Repair", Crew = "Crew" }, -- row id -> UI/Art picture, where one exists
		ArtFill = 0.86, -- the picture's size, of the icon tile
	},
}
