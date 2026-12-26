--!strict
-- ReplicatedStorage.Shared.data.ConsoleHud: every number of the Round 18 console HUD (behind data/Flags.Round18 together with
-- Flags.FieldHud): the objective plate, the catch pill, the Menu pill, the Scrap counter and the shared console pieces
-- (UI/ConsoleKit). Fractions are of the screen's width (x) or height (y) unless a name says Px. Colours come from Theme.Console.
return {
	DisplayOrder = 12, -- over the HUD (10), under the notice strip (38) and the panels
	Panel = {
		Stroke = 3, -- px at Theme.Stroke.ReferenceHeight, scaled by Builder.stroke
		Corner = 16,
		LipShare = 0.14, -- the darker lower lip, of the panel's height
		BevelShare = 0.1, -- the lighter strip along the top, of the panel's height
		BevelInset = 0.04, -- of the panel's width, from each side
		LampSize = 0.07, -- an amber lamp's diameter, of the panel's height
	},
	Pill = {
		Stroke = 3,
		LipShare = 0.16,
		PressedLipShare = 0.05, -- the lip collapses to this while pressed
		TextShare = 0.52, -- the word's height, of the face
		KeycapShare = 0.64, -- the keycap's height, of the face
		SelectedStroke = 5,
		DisabledAlpha = 0.45,
	},
	Plate = { -- the objective plate, top right
		Right = 0.985,
		Top = 0.025,
		MaxWidth = 0.5, -- of the screen's width; past it the objective wraps to a second row
		MinWidth = 0.2,
		TitlePx = 0.05, -- the place's text height, of the screen's height (clamped TitleMinPx..TitleMaxPx)
		TitleMinPx = 15,
		TitleMaxPx = 30,
		BodyPx = 0.038,
		BodyMinPx = 14,
		BodyMaxPx = 24,
		PadPx = 0.026, -- inner padding, of the screen's height (at least PadMinPx)
		PadMinPx = 6,
		DividerWidthPx = 2,
		ChipsTop = 0.2, -- the event, friend and boost chips start under the plate
		LineGap = 1.12, -- a line's box over its text size
		TilePad = 0.16, -- the icon tile's inset, of its side
		IconMaxPx = 48, -- Round 19A: the one square icon slot's largest side on a short screen (FieldGuide.IconRect's 48)...
		IconMaxShare = 0.075, -- ...and its share of the screen height on a tall one (the larger wins)
	},
	Catch = { -- the primary pill, bottom centre
		X = 0.5,
		Bottom = 0.955,
		Width = 0.3,
		Height = 0.125,
		MinHeightPx = 46,
		MinWidthPx = 190,
	},
	Menu = { -- the secondary pill: bottom right on keyboard and gamepad, mid right on touch
		Right = 0.985,
		Bottom = 0.955,
		TouchBottom = 0.5, -- on a touch screen: clear of the jump button below and the objective plate above
		Width = 0.15,
		Height = 0.095,
		MinHeightPx = 44,
		MinWidthPx = 110,
		GlyphLines = 3,
	},
	Counter = { -- the Scrap counter, top left under Roblox's bar
		TokenShare = 0.78, -- the token's height, of the counter's face (the panel keeps the Scrap pill's footprint, data/Hud Left)
		ArtTextX = 0.27, -- Round 19A: the number starts here (of the panel's width) once the picture token is in
	},
	Token = { -- the Scrap token (ConsoleKit.scrapToken), shares of its diameter
		Rim = 0.12,
		Hole = 0.34,
		Highlight = 0.5,
		NotchWidth = 0.1,
		NotchLength = 0.14,
	},
	-- Round 19A (Flags.Round19A): the illustrated pictures (UI/Art) in the console and the native shading that finishes the panels.
	Art = {
		FrameFill = 0.84, -- the share of a 128 px picture the subject covers (tools/art/draw_icons.py fit); the picture's own margin
		TokenGrow = 1.15, -- the picture token's label over the token's holder (the picture carries its own margin)
		SproutPad = 0.04, -- the Verdant picture's inset in a tile, of the tile's side
		MenuLeft = 0.115, -- the Menu picture's left edge, of the pill's width
		MenuShare = 0.62, -- the Menu picture's height, of the pill's face
		MenuCentreY = 0.5, -- its vertical centre on the face
	},
	Shade = { -- UIGradient shading on faces, from Theme.Console by Color3:Lerp (never a new colour constructor)
		PanelTop = 0.55, -- CreamLight mixed into Cream at the top of a panel face
		PanelBottom = 0.45, -- CreamShade mixed into Cream at the foot
		PillTop = 0.45, -- the pill face's lighter top (the highlight colour into the face colour)
		PillBottom = 0.4, -- its darker foot (the lip colour into the face colour)
		Mid = 0.42, -- where the face colour holds before it darkens
		LipTop = 0.0,
		LipBottom = 0.45, -- the lip fades toward the plum
		SheenEnds = 0.85, -- the soft highlight strip's transparency at each end (the middle is 0.15)
		KeycapTop = 0.6,
		KeycapBottom = 0.5,
	},
	Notice = { Bottom = 0.8 }, -- the notice strip's bottom edge under the flag: above the catch pill, clear of the objective plate
	Intro = { -- the opening line: "Your ship needs repairs." for this long, then the catch line
		Seconds = 4,
		PollSeconds = 0.25,
	},
	-- The first sequence: unrelated notices wait (ids routed through FieldState.Notify are held, the rest of the world's banners keep
	-- their own rules) until the first crew assignment completes.
	QuietUntilCrew = true,
	QuietCapSeconds = 900, -- a safety: the held notices are released after this even if no crew assignment is seen
	CompassShown = false, -- the heading strip and its degree read-out: off for players under Round18 (the tutorial arrow stays)
}
