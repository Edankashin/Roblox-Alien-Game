--!strict
-- The HUD's Menu drop-down (UI Playbook "Menu drop-down and icons (B52)", Decision B53): the Shop stays on the left edge on its own,
-- one Menu button sits under it, and every other screen is a row of the panel that drops from the Menu button. The numbers here are
-- fractions of the screen height unless they say pixels (Shared/MenuMath turns them into a layout; UI/Hud places it, Scale only).
-- Every number here, never in code.

local Menu = {
	RowHeight = 0.075, -- a row's height on a tall screen: 50 px at 663 px
	MinRowPx = 44, -- and never under this on a short one (Theme.TapMin: tools/tests/test_block_theme.py keeps the two equal)
	RowGap = 0.008, -- between rows
	Pad = 0.012, -- the panel's inner margin, inside its ink
	Bottom = 0.97, -- the panel never reaches below this (the rows scroll instead)
	MinWholeRows = 3, -- the panel shows this many whole rows before it scrolls: where they do not fit under the Menu button's top (an iPhone SE under Roblox's 58 px bar, job 82), the panel's top rises until they do
	WholeRowSlack = 0.015, -- added to the height those rows need: the panel's block plate snaps to whole cells and its rows grow with it (about 5% at an iPhone SE), which cut the third row's foot by 2 px without this
	WidthAspect = 4.6, -- a row is this many times as wide as it is tall, in pixels
	MaxWidth = 0.4, -- of the screen width, at most
	IconShare = 0.74, -- the icon tile's height, as a fraction of the row's
	LabelWidth19A = 0.58, -- a row's label, of the row's width, under Flags.Round19A (0.5 before: it left the name too little room beside the icon)
	BadgeShare = 0.5, -- a row's red count, as a fraction of the row's height
	ScrollBarPx = 8, -- the rows' scrollbar: wide enough to see (it was 4 px in the panel colour, invisible)
	CueHeight = 0.34, -- the "More" cue's height, as a fraction of a row's: shown at the window's foot while rows wait below
	CueWidth = 0.22, -- and its width, as a fraction of the panel's
	CueGap = 0.006, -- Round 19C: the lane under the scrolling rows that holds the cue, above its own height, as a fraction of the screen's height
	CueRight = 0.03, -- its gap from the window's right edge, as a fraction of the panel's width
	-- Phone pass, 2026-12-19: on an iPhone SE nine 45 px rows in one column showed three and the panel covered the thumbstick.
	-- Where one column cannot hold every row (MenuMath.Columns) the rows tile in TwoColumns columns, and the panel never stands
	-- left of the touch thumbstick's right edge plus ThumbGapPx (the thumbstick's real frame is read; ThumbFallbackPx is the guess).
	TwoColumns = 2,
	ColumnAspect = 3.6, -- a row's width over its height in the two-column panel (a row is 158 px wide at an iPhone SE)
	TwoColumnMaxWidth = 0.5, -- of the screen width, at most, in two columns
	ColumnGap = 0.02, -- between the two columns, as a fraction of the window's width
	ThumbGapPx = 12,
	ThumbFallbackPx = 190,
	-- Most-used first (the bootstrap adds rows in its own order; the panel shows them in this one, ids not listed follow in the order added).
	RowOrder = { "HowTo", "Quests", "Gifts", "Mail", "Codex", "Ship", "Wardrobe", "Friends", "Ranks", "Playtime", "Settings" },
	PillGap = 0.012, -- Round 19A: the gap between the open list and the console Menu pill (the list ends above it, or stands left of it on touch)
	Dim = 0.3, -- the outside-tap layer's dim over the world while the drop-down is open (0 clear, 1 black)
}

return Menu
