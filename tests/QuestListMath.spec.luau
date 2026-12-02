--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local QuestListMath = require(Shared.QuestListMath)
local Panels = require(Shared.data.Panels)

local FLOORS = Panels.QuestLists
local STEPS = {
	RowCompact = 0.09,
	RowGap = 0.01,
	MinExpanded = 0.45,
	MinCompactPx = FLOORS.MinCompactPx,
	MinGapPx = FLOORS.MinGapPx,
	MinExpandedPx = FLOORS.MinExpandedPx,
}
local CARDS = {
	HeadH = 0.11,
	HintH = 0.1,
	RowH = 0.27,
	Gap = 0.02,
	MinHeadPx = FLOORS.MinHeadPx,
	MinHintPx = FLOORS.MinHintPx,
	MinCardPx = FLOORS.MinCardPx,
	MinGapPx = FLOORS.MinGapPx,
}
local SE_WINDOW = 180 -- iPhone SE (666 x 374): the list window under the What's on card
local DESKTOP_WINDOW = 420

describe("QuestListMath.Steps", function()
	it("keeps a locked row at its pixel floor on a phone and scrolls", function()
		local steps = QuestListMath.Steps(SE_WINDOW, 4, true, STEPS)
		expect(steps.compactPx).toEqual(FLOORS.MinCompactPx)
		expect(steps.expandedPx >= FLOORS.MinExpandedPx).toEqual(true)
		expect(steps.totalPx > SE_WINDOW).toEqual(true)
	end)
	it("is the old fractions on a big window", function()
		local steps = QuestListMath.Steps(DESKTOP_WINDOW, 4, true, STEPS)
		expect(steps.compactPx).toEqual(0.09 * DESKTOP_WINDOW)
		expect(math.abs(steps.totalPx - DESKTOP_WINDOW) < 1e-6).toEqual(true) -- the card takes what the rows leave
	end)
	it("never goes under the window", function()
		expect(QuestListMath.Steps(DESKTOP_WINDOW, 0, false, STEPS).totalPx).toEqual(DESKTOP_WINDOW)
	end)
end)

describe("QuestListMath.Cards", function()
	it("fits a card for two 44 px buttons on a phone", function()
		local cards = QuestListMath.Cards(SE_WINDOW, 2, 3, false, CARDS)
		expect(cards.cardPx >= 2 * 44 + 6).toEqual(true)
		expect(cards.headPx >= 14).toEqual(true)
		expect(cards.totalPx).toEqual(2 * cards.sectionPx)
	end)
	it("makes a section exactly one window on a big window", function()
		local cards = QuestListMath.Cards(DESKTOP_WINDOW, 2, 3, false, CARDS)
		expect(math.abs(cards.sectionPx - DESKTOP_WINDOW) < 1e-6).toEqual(true)
	end)
	it("adds the hint line for the event list", function()
		local plain = QuestListMath.Cards(SE_WINDOW, 1, 5, false, CARDS)
		local event = QuestListMath.Cards(SE_WINDOW, 1, 5, true, CARDS)
		expect(event.hintPx >= FLOORS.MinHintPx).toEqual(true)
		expect(event.totalPx > plain.totalPx - plain.gapPx).toEqual(true)
	end)
end)
return true
