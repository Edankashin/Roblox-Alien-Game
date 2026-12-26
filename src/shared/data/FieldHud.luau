--!strict
-- ReplicatedStorage.Shared.data.FieldHud: every number of the Field HUD trial layout (data/Flags.FieldHud, Round 14; UI/Hud EnableField,
-- shared/FieldHudMath). Fractions are of the screen's width (x) or height (y) unless a name says Px.
return {
	-- The owner's prototype rule: a safe area under CompactWidthPx wide or CompactHeightPx tall uses the compact sizes.
	CompactWidthPx = 800,
	CompactHeightPx = 425,
	-- The left rail holds Aliens, Ship and Menu (three slots). It shows whole only while its last slot ends above BottomMax of the screen's
	-- height and the screen is at least MinHeightPx tall; otherwise the rail is the Menu alone and the Menu carries Aliens and Ship.
	Rail = {
		Slots = 3,
		BottomMax = 0.7, -- the standard three-row column ends at 0.67 on a 16:9 desktop (seen in Studio, Round 14); a phone ends lower and keeps the Menu alone
		MinHeightPx = 300,
	},
	-- The top-right stack under the radar column (UI/RadarColumn starts at RadarTop): the chips shrink together to fit above it.
	Chips = {
		RadarTop = 0.228,
		Gap = 0.008,
		PlaceHeight = 0.062, -- the place card kept short (the standard HUD uses data/Hud Chips.PlaceHeight)
		CompactScale = 0.85, -- the place card's height share on a compact safe area
		MinScale = 0.85, -- the stack never shrinks below this share of its heights; past it the stack moves left of the tracker column instead (FieldHudMath.ChipLayout)
		CentreRight = 0.645, -- the right edge of the centre goal plates at their widest (the compact layout, measured at 568x320); chips stay right of it
		LaneGap = 0.008, -- clear air between the chips' right edge and the tracker column's left edge when they stand side by side
	},
	-- Power-up slots (UI/PowerUpBar): with the action button at bottom centre (no touch controls) the slots stand to its left, their right
	-- edge here, so an owned power-up never covers the button's word (found at 568x320: "Build" read "B d").
	PowerUps = { AsideRight = 0.4 },
	-- The key or pad button shown on the green action button, by input kind (Hud's hint badge; touch has none). Keyboard E and ButtonX press it.
	ActionHint = { KeyboardAndMouse = "E", Gamepad = "X" },
	ActionHintSize = 0.5, -- the badge's height, of the action button
	-- The objective card's segments (the ship bar's milestone marks, one per module).
	Segments = {
		TickWidth = 0.012, -- of the bar's width: a bolder divider than the standard 0.004
		TickTransparency = 0.1,
	},
	-- Menu drop-down order with the Field rail: what left the HUD comes first after the usual rows.
	RowOrder = { "HowTo", "Shop", "StarterPack", "Quests", "Gifts", "Mail", "Aliens", "Codex", "Ship", "Ride", "Wardrobe", "Friends", "Ranks", "Playtime", "Settings" },
	-- A hidden button's slot hands its bounds to the label gate only while it shows; the touch controls' bounds are read from TouchGui.
	TouchJumpGapPx = 12,
}
