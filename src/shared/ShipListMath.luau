--!strict
-- Shared.ShipListMath: the Ship panel's module list under Flags.FieldHud (Round 16). The old plan sized the list by shares and let a
-- phone's rows scroll, which left two and a half rows and a half row at the bottom edge. This sizes every row in px from the panel's
-- height (a floor so a button keeps its tap size, a ceiling so a big screen does not stretch them), then cuts the list's window on a
-- row boundary: only whole rows show, and the list scrolls when more rows exist than fit. Also the footer's row (the next-world
-- strip, Star Chart and Optimize side by side) and whether Optimize is worth showing. Pure numbers (data/Panels.ShipField);
-- tests/ShipListMath.spec.luau runs it headless at 568x320, 667x375, 844x390, 1024x768 and a desktop window.

local Panels = require(script.Parent.data.Panels)

export type Rows = { heights: { number }, gap: number, expanded: number, compact: number } -- expanded and compact: the two row heights in px
export type Window = {
	windowPx: number, -- the list's visible height: whole rows only
	canvasPx: number, -- every row and gap
	scrollPx: number, -- where the canvas starts showing (the first shown row's top)
	firstRow: number, -- the first whole row in the window
	wholeRows: number, -- how many rows show whole
	scrolls: boolean, -- more canvas than window: the scroll bar shows
}
export type Footer = { stripX: number, stripW: number, starX: number, starW: number, optX: number, optW: number }

local ShipListMath = {}

-- The px heights of the module rows for a panel `panelH` px tall; `open[i]` says row i is drawn expanded (the active module and
-- any that can be ordered ahead). Floors and ceilings are data/Panels.ShipField.
function ShipListMath.RowHeights(panelH: number, open: { boolean }): Rows
	local f = Panels.ShipField
	local expanded = math.clamp(f.ExpandedShare * panelH, f.ExpandedMinPx, f.ExpandedMaxPx)
	local compact = math.clamp(f.CompactShare * panelH, f.CompactMinPx, f.CompactMaxPx)
	local gap = math.clamp(f.GapShare * panelH, f.GapMinPx, f.GapMaxPx)
	local heights: { number } = {}
	for index = 1, #open do
		heights[index] = if open[index] then expanded else compact
	end
	return { heights = heights, gap = gap, expanded = expanded, compact = compact }
end

-- Where row `index` (1 = first) starts in the canvas, px.
function ShipListMath.RowTop(rows: Rows, index: number): number
	local top = 0
	for i = 1, index - 1 do
		top += (rows.heights[i] or 0) + rows.gap
	end
	return top
end

local function span(rows: Rows, first: number, last: number): number
	if last < first then
		return 0
	end
	return ShipListMath.RowTop(rows, last + 1) - ShipListMath.RowTop(rows, first) - rows.gap
end

-- The list's window for `availPx` of room, starting at row `first`: the most whole rows from there that fit, never fewer than one.
-- A row taller than the room alone is cut (wholeRows 0 then, a case the floors make rare). The window starts at `first`'s top
-- unless the canvas ends sooner, so the last row never leaves a gap under it.
function ShipListMath.Window(rows: Rows, first: number, availPx: number): Window
	local count = #rows.heights
	local canvas = math.max(0, span(rows, 1, count))
	if count == 0 then
		return { windowPx = 0, canvasPx = 0, scrollPx = 0, firstRow = 1, wholeRows = 0, scrolls = false }
	end
	local start = math.clamp(first, 1, count)
	local last = start - 1
	while last < count and span(rows, start, last + 1) <= availPx + 0.5 do
		last += 1
	end
	if last < start then
		-- not even the first row fits: show it cut by the room
		return {
			windowPx = math.max(0, availPx),
			canvasPx = canvas,
			scrollPx = math.min(ShipListMath.RowTop(rows, start), math.max(0, canvas - availPx)),
			firstRow = start,
			wholeRows = 0,
			scrolls = canvas > availPx + 0.5,
		}
	end
	local windowPx = span(rows, start, last)
	-- Rows above `start` that also fit in the leftover room join the window, so a short list shows from the top.
	local firstShown = start
	while firstShown > 1 and span(rows, firstShown - 1, last) <= availPx + 0.5 do
		firstShown -= 1
	end
	windowPx = span(rows, firstShown, last)
	-- The next row is a tall open card that just misses the room (the part queued ahead while the first assembles, seen 2026-12-28 at 667x375 as
	-- half a panel of nothing): once the leftover would hold a compact row, the card shows cut by the room and the list scrolls to the rest.
	if last < count and availPx - windowPx >= rows.compact + rows.gap then
		windowPx = availPx
	end
	return {
		windowPx = windowPx,
		canvasPx = canvas,
		scrollPx = ShipListMath.RowTop(rows, firstShown),
		firstRow = firstShown,
		wholeRows = last - firstShown + 1,
		scrolls = canvas > windowPx + 0.5,
	}
end

-- The first row the window should start at: the one above the active row (the last finished one, for context), or the first.
function ShipListMath.StartRow(activeIndex: number?): number
	if activeIndex == nil then
		return 1
	end
	return math.max(1, activeIndex - Panels.ShipField.RowsAbove)
end

-- The footer row, as shares of the body's inner width (left margin `margin`): the next-world strip takes what the buttons leave.
-- Optimize is absent (width 0) unless `optimize`.
function ShipListMath.Footer(margin: number, optimize: boolean): Footer
	local f = Panels.ShipField
	local inner = 1 - 2 * margin
	local gap = f.FooterGap
	local starW = f.StarChartW
	local optW = if optimize then f.OptimizeW else 0
	local used = starW + (if optimize then optW + gap else 0) + gap
	local stripW = math.max(0, inner - used)
	local starX = margin + stripW + gap
	return {
		stripX = margin,
		stripW = stripW,
		starX = starX,
		starW = starW,
		optX = if optimize then starX + starW + gap else 0,
		optW = optW,
	}
end

-- Whether the Optimize button is worth showing: it reseats the crew fastest first, which changes nothing for a player with fewer than
-- `data/Panels.ShipField.OptimizeMinAliens` aliens (the server's reseat has nothing to choose between).
function ShipListMath.OptimizeUseful(alienCount: number): boolean
	return alienCount >= Panels.ShipField.OptimizeMinAliens
end

return ShipListMath
