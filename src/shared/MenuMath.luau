--!strict
-- Shared.MenuMath: the arithmetic of the HUD's Menu drop-down (UI Playbook "Menu drop-down and icons (B52)", Decision B53).
-- The drop-down is a column of full-width rows under the Menu button: every screen but the Shop, one row each. Everything here is a
-- fraction of the screen height (the HUD's unit) so the UI places it with Scale only; the row is never under the 44 px tap floor, the
-- panel never runs past the bottom of the screen (it scrolls instead), and the badges of the rows add up on the Menu button.
-- Pure numbers, no Roblox types: tests/MenuMath.spec.luau runs it headless, including iPhone SE (667 by 375) and an iPad.

local MenuMath = {}

-- The panel's layout. `height` is the visible height; `canvas` is the rows' total height over the visible one (1 when everything
-- fits, more when it scrolls); `rowY` and `rowH` are each row's top and height as fractions of the canvas.
export type Layout = {
	height: number,
	canvas: number,
	rowY: { number },
	rowH: number,
	scrolls: boolean,
}

-- A left-column slot's real height as a fraction of the screen height: `slotH` on a wide screen; on a tall one the slot's aspect
-- (width over height) keeps it narrow, `slotW` of the width, so it is shorter. The drop-down hangs from the Menu slot's bottom.
function MenuMath.SlotHeight(slotH: number, slotW: number, aspect: number, screenW: number, screenH: number): number
	if screenW <= 0 or screenH <= 0 or aspect <= 0 then
		return slotH
	end
	return math.min(slotH, slotW * screenW / aspect / screenH)
end

-- A slot's width as a fraction of the screen width, from its height (SlotHeight) and its width-over-height aspect: the Menu panel
-- stands this far right of the column's left edge (Decide-Now 54a).
function MenuMath.SlotWidth(slotHeight: number, aspect: number, screenW: number, screenH: number): number
	if screenW <= 0 or screenH <= 0 then
		return slotHeight * aspect
	end
	return slotHeight * screenH * aspect / screenW
end

-- A row's height as a fraction of the screen height: `frac`, but never fewer than `minPx` pixels on a screen `screenPx` tall.
function MenuMath.RowHeight(screenPx: number, frac: number, minPx: number): number
	if screenPx <= 0 then
		return frac
	end
	return math.max(frac, minPx / screenPx)
end

-- The panel: `count` rows `rowH` tall with `gap` between them and `pad` round them (all fractions of the screen height), shown in
-- at most `available`. Rows past what fits scroll; with no rows the panel is empty.
function MenuMath.Panel(count: number, rowH: number, gap: number, pad: number, available: number): Layout
	local rows = math.max(0, math.floor(count))
	if rows == 0 then
		return { height = 0, canvas = 1, rowY = {}, rowH = 1, scrolls = false }
	end
	local content = 2 * pad + rows * rowH + (rows - 1) * gap
	local height = math.max(0, math.min(content, available))
	if height <= 0 then
		return { height = 0, canvas = 1, rowY = {}, rowH = 1, scrolls = false }
	end
	local rowY: { number } = {}
	for index = 1, rows do
		rowY[index] = (pad + (index - 1) * (rowH + gap)) / content
	end
	return { height = height, canvas = content / height, rowY = rowY, rowH = rowH / content, scrolls = content > height + 1e-9 }
end

-- How many columns the rows tile in: one when all `count` rows fit whole in `available` (fractions of the screen height), else
-- `maxCols` (a phone), so the rows read without a scroll. Never more than the count.
function MenuMath.Columns(count: number, rowH: number, gap: number, pad: number, available: number, maxCols: number): number
	local rows = math.max(0, math.floor(count))
	if rows <= 1 or maxCols <= 1 then
		return 1
	end
	local content = 2 * pad + rows * rowH + (rows - 1) * gap
	if content <= available + 1e-9 then
		return 1
	end
	return math.min(math.floor(maxCols), rows)
end

-- The lines of a `count`-row panel tiled in `cols` columns.
function MenuMath.Lines(count: number, cols: number): number
	local rows = math.max(0, math.floor(count))
	return math.ceil(rows / math.max(1, math.floor(cols)))
end

-- Where the panel's top stands: at `top` (level with the Menu button's top) when `minRows` whole rows fit between there and
-- `bottom`, and otherwise as far above it as they need (never above the screen's top). `extra` is what the panel adds round its
-- rows besides the pad (its ink, top and bottom together). With fewer rows than `minRows` the panel only has to fit its own.
function MenuMath.DropTop(top: number, bottom: number, count: number, rowH: number, gap: number, pad: number, minRows: number, extra: number): number
	local rows = math.max(0, math.min(math.floor(count), math.floor(minRows)))
	if rows == 0 then
		return top
	end
	local needed = 2 * pad + rows * rowH + (rows - 1) * gap + extra
	return math.max(0, math.min(top, bottom - needed))
end

-- Where the panel's top stands so that ALL `count` rows show whole with no scrolling: level with the Menu button's top (`top`) when
-- they fit between there and `bottom`, otherwise as far above it as they need; nil when they do not fit even from the screen's top
-- (a phone: the caller then keeps DropTop's partial window and the scroll cue).
function MenuMath.FitTop(top: number, bottom: number, count: number, rowH: number, gap: number, pad: number, extra: number): number?
	local rows = math.max(0, math.floor(count))
	if rows == 0 then
		return top
	end
	local needed = 2 * pad + rows * rowH + (rows - 1) * gap + extra
	if bottom - needed < 0 then
		return nil
	end
	return math.min(top, bottom - needed)
end

-- The panel's width as a fraction of the screen width: a row is `aspect` times as wide as it is tall in pixels, never wider than
-- `maxFrac` of the screen (a narrow phone in portrait takes the cap).
-- Round 19C: the height, as a fraction of the screen's, that a scrolling list gives its "More" cue so the cue never covers a row:
-- the cue's own height (a share of a row's) plus a gap above it.
function MenuMath.CueLane(cueShare: number, rowH: number, gap: number): number
	return cueShare * rowH + gap
end

function MenuMath.PanelWidth(screenW: number, screenH: number, rowH: number, aspect: number, maxFrac: number): number
	if screenW <= 0 or screenH <= 0 then
		return maxFrac
	end
	return math.min(maxFrac, rowH * aspect * screenH / screenW)
end

-- The tallest window, no more than `available`, that ends just under a whole row (R-ASK-037: at 667x375 the fifth row stood cut in half on the
-- "More" cue's lane, and a tap on it closed the menu). At least one row; `lane` is what the cue takes under the rows and is part of the result.
function MenuMath.WholeRowsWindow(available: number, rowH: number, gap: number, pad: number, lane: number): number
	local whole = math.max(1, math.floor((available - lane - pad) / (rowH + gap) + 1e-9))
	-- half the last gap: past the whole row's outline and short of the next row's
	return math.min(available, pad + whole * (rowH + gap) - gap / 2 + lane)
end

-- How many rows fit whole in a panel `height` tall (the count a player sees before scrolling).
function MenuMath.RowsShown(layout: Layout): number
	if layout.rowH <= 0 then
		return 0
	end
	local shown = 0
	for _, y in ipairs(layout.rowY) do
		if (y + layout.rowH) * layout.height * layout.canvas <= layout.height + 1e-9 then
			shown += 1
		end
	end
	return shown
end

-- The number on the Menu button: the badge counts of the rows that show, added up (a hidden row counts nothing).
function MenuMath.BadgeTotal(counts: { [string]: number }, hidden: { [string]: boolean }): number
	local total = 0
	for id, count in pairs(counts) do
		if not hidden[id] and count > 0 then
			total += count
		end
	end
	return total
end

-- A badge's text: the count, or "99+" past two digits; nothing at zero.
function MenuMath.BadgeText(count: number): string
	if count <= 0 then
		return ""
	end
	if count > 99 then
		return "99+"
	end
	return tostring(math.floor(count))
end

-- Zero-value lines stay off the HUD: the luck line shows only when luck, read to one decimal as it is shown, is not x1.0.
function MenuMath.LuckShown(luck: number): boolean
	return math.floor(luck * 10 + 0.5) ~= 10
end

-- The Friend Boost chip shows only while the boost, read as the whole percent it is shown as, is above +0%.
function MenuMath.FriendBoostShown(boost: number): boolean
	return math.floor(boost * 100 + 0.5) > 0
end

return MenuMath
