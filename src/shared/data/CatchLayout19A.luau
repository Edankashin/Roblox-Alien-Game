--!strict
-- ReplicatedStorage.Shared.data.CatchLayout19A: every number of the Round 19A catch bar (behind Flags.Round19A with Flags.Round18):
-- the cream track panel low on the screen, so it never covers the alien (the camera frames the alien near the screen's centre).
-- Rects are fractions of the screen { x0, y0, x1, y1 }. Shared/CatchLayoutMath checks that none of them overlap and that none touches
-- the Scrap counter (top left) or the Menu pill (bottom right, mid right on touch); tests/CatchLayoutMath.spec.luau pins it.
-- The server's zones, odds, speeds and payouts are not here and are not touched: this is where the same bar is drawn.

export type Rect = { x0: number, y0: number, x1: number, y1: number }

local rects: { [string]: Rect } = {
	Panel = { x0 = 0.24, y0 = 0.6, x1 = 0.76, y1 = 0.835 }, -- the cream panel that holds the next lines (shorter in the 2026-12-26 pass: it hid the alien)
	Name = { x0 = 0.37, y0 = 0.61, x1 = 0.5, y1 = 0.672 }, -- one name line; CaptureBarFlat.CentreGroup re-centres name + chip as a pair
	Chip = { x0 = 0.505, y0 = 0.619, x1 = 0.63, y1 = 0.668 }, -- the rarity chip
	Instruction = { x0 = 0.26, y0 = 0.674, x1 = 0.74, y1 = 0.72 }, -- the one timing line
	MarkerHead = { x0 = 0.27, y0 = 0.722, x1 = 0.73, y1 = 0.75 }, -- the room the marker's head needs above the bar
	Bar = { x0 = 0.28, y0 = 0.75, x1 = 0.72, y1 = 0.792 }, -- the track (ends above the panel's lip, which starts near 0.80)
	Leave = { x0 = 0.4, y0 = 0.848, x1 = 0.6, y1 = 0.94 }, -- the secondary pill under the panel
	Round = { x0 = 0.25, y0 = 0.62, x1 = 0.368, y1 = 0.67 }, -- "Round 2/3", the panel's left end of the name row (inside the panel)
	Sweeps = { x0 = 0.655, y0 = 0.622, x1 = 0.745, y1 = 0.668 }, -- sweeps left, the right end of the name row (inside the panel)
	Lure = { x0 = 0.24, y0 = 0.552, x1 = 0.42, y1 = 0.595 }, -- above the panel's left end
	Countdown = { x0 = 0.58, y0 = 0.552, x1 = 0.76, y1 = 0.595 }, -- above the panel's right end
	Feedback = { x0 = 0.25, y0 = 0.49, x1 = 0.75, y1 = 0.55 }, -- the transient verdict word, over the world just above the panel
}

-- Where the alien must stand while the bar is up (fractions of the screen): the camera lift below aims its centre at Camera.AlienY.
-- It must stay clear of the panel, Leave, Lure and Countdown (Feedback is a short verdict word that may cross its foot).
local alienBand: Rect = { x0 = 0.3, y0 = 0.2, x1 = 0.7, y1 = 0.54 }

-- The parts of the HUD the bar must stay clear of (as the HUD draws them: data/ConsoleHud and the Scrap counter's footprint).
local reserved: { [string]: Rect } = {
	ScrapCounter = { x0 = 0.005, y0 = 0.1, x1 = 0.19, y1 = 0.22 },
	MenuKeyboard = { x0 = 0.835, y0 = 0.86, x1 = 0.985, y1 = 0.955 },
	MenuTouch = { x0 = 0.835, y0 = 0.405, x1 = 0.985, y1 = 0.5 },
}

return {
	Rects = rects,
	Reserved = reserved,
	-- Names that must not overlap each other. Name, Chip, Round and Sweeps share the panel's top row side by side; Lure and Countdown sit above the panel.
	Disjoint = { "Name", "Chip", "Instruction", "MarkerHead", "Bar", "Leave", "Round", "Sweeps", "Lure", "Countdown" },
	AlienClear = { "Panel", "Leave", "Lure", "Countdown" },
	AlienBand = alienBand,
	-- The catch camera (Flags.Round19A): the alien's centre is eased to Camera.AlienY of the screen's height by lowering the camera's subject
	-- (Humanoid.CameraOffset, Y only), at most MaxLiftStuds, over EaseSeconds (snapped under Reduced Motion), and restored when the catch ends.
	-- The player's camera input is never locked. A shift under MinShift (fraction of the height) is not worth a move.
	Camera = { AlienY = 0.38, MaxLiftStuds = 4.5, EaseSeconds = 0.45, MinShift = 0.03, RestoreSeconds = 0.35 },
	SweepDotWidth = 0.24, -- each sweeps-left dot, of the Sweeps row's width (the aspect constraint squares it on the row's height)
	GroupGapShare = 0.012, -- the gap between the name and its chip, of the screen's width
	DimTransparency = 0.8, -- the backdrop (it still takes taps): the world stays readable behind the low panel
	MissTint = 0.55, -- the miss area: Theme.Console.PlumSoft mixed this far toward Cream
	MarkerStem = 0.034, -- the marker's width, of the track's width
	MarkerAbove = 0.67, -- the marker's head rises this far above the track, in track heights
	MarkerBelow = 0.2, -- and the stem runs this far under it
	MarkerHeadShare = 0.2, -- the head's height, of the marker's height
	MarkerStemShare = 0.34, -- the stem's width, of the head's
	ZoneStrokePx = 2,
	TrackStrokePx = 3,
	MinTextPx = 14, -- the text floor (Theme.TextSize.Min): no line may be laid out under it at 568x320
}
