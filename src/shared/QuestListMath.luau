--!strict
-- Shared.QuestListMath: the pixel-floored heights of the Quests screen's three scrolling lists (Field Notes steps, Daily & Weekly,
-- Event). A list's rows were fractions of its window, which on a phone (iPhone SE, 666 x 374: the window is about 180 px) left a
-- locked step 16 px tall, a daily's reward line 12 px and its two buttons 22 px. Here each height is its old fraction of the window
-- or a floor in pixels (Panels.QuestLists), whichever is larger; the list's canvas grows to hold them and scrolls. On a big window
-- the fractions win and the look is the old one. Pure numbers: tests/QuestListMath.spec.luau runs it headless. UI/QuestsScreen
-- measures the window and turns the pixel answers into the scale fractions of its canvas.

local QuestListMath = {}

export type StepsCfg = {
	RowCompact: number, -- a claimed or locked row's height, of the window
	RowGap: number, -- the gap between rows, of the window
	MinExpanded: number, -- the current step's smallest height, of the window
	MinCompactPx: number,
	MinGapPx: number,
	MinExpandedPx: number,
}

export type Steps = { compactPx: number, gapPx: number, expandedPx: number, totalPx: number }

-- The Field Notes column: `compactCount` compact rows and, when `hasCurrent`, one expanded card that takes what the compact rows
-- leave (never less than its floor). `totalPx` is the canvas height; it is at least the window.
function QuestListMath.Steps(windowPx: number, compactCount: number, hasCurrent: boolean, cfg: StepsCfg): Steps
	local compact = math.max(cfg.RowCompact * windowPx, cfg.MinCompactPx)
	local gap = math.max(cfg.RowGap * windowPx, cfg.MinGapPx)
	local expanded = 0
	local rows = compactCount
	if hasCurrent then
		expanded = math.max(windowPx - compactCount * (compact + gap), cfg.MinExpanded * windowPx, cfg.MinExpandedPx)
		rows += 1
	end
	local total = expanded + compactCount * compact + math.max(rows - 1, 0) * gap
	return { compactPx = compact, gapPx = gap, expandedPx = expanded, totalPx = math.max(total, windowPx) }
end

export type CardsCfg = {
	HeadH: number, -- a section heading's height, of the window
	HintH: number, -- the event hint's height, of the window (Event only)
	RowH: number, -- a card's height, of the window
	Gap: number, -- of the window
	MinHeadPx: number,
	MinHintPx: number,
	MinCardPx: number,
	MinGapPx: number,
}

export type Cards = { headPx: number, hintPx: number, cardPx: number, gapPx: number, sectionPx: number, totalPx: number }

-- A list of `sections` sections, each a heading over `rows` cards (Daily & Weekly: 2 sections of 3). With `withHint` the heading is
-- followed by the hint line (Event: one section, a title, a hint, then the cards).
function QuestListMath.Cards(windowPx: number, sections: number, rows: number, withHint: boolean, cfg: CardsCfg): Cards
	local head = math.max(cfg.HeadH * windowPx, cfg.MinHeadPx)
	local hint = if withHint then math.max(cfg.HintH * windowPx, cfg.MinHintPx) else 0
	local card = math.max(cfg.RowH * windowPx, cfg.MinCardPx)
	local gap = math.max(cfg.Gap * windowPx, cfg.MinGapPx)
	local section = head + hint + gap * (if withHint then 0 else 1) + rows * (card + gap)
	return { headPx = head, hintPx = hint, cardPx = card, gapPx = gap, sectionPx = section, totalPx = section * sections }
end

return QuestListMath
