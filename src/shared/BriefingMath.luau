--!strict
-- Shared.BriefingMath: the layout of the Round 19A mission briefing (UI/MissionBriefing) as pixels from the panel's top-left, so the headless
-- spec can prove every part lies inside the panel and the cells do not overlap at 1920x1080, 667x375 and 568x320. One panel: a title, then the
-- beats as a left-to-right chain (a picture over its words) with an arrow between each pair, then one button. `rowsFor(text, width, px)` wraps text.
local BriefingMath = {}

export type Rect = { x: number, y: number, w: number, h: number }
export type Cell = { art: Rect, text: Rect }
export type Layout = {
	panel: Rect, -- in screen pixels; every other rect is relative to it
	title: Rect,
	cells: { Cell },
	arrows: { [number]: Rect }, -- keyed by the cell the arrow follows (1 and 3: the gap between the two columns of each row)
	button: Rect,
	titlePx: number,
	bodyPx: number,
	rows: number, -- the text rows reserved beside each picture
	columns: number,
	lipTop: number, -- where the panel's darker lower lip starts, px from the panel's top: no text or picture rectangle reaches below it
}

-- A rough word wrap: how many rows `text` takes in a box `width` px wide at `px` text size, glyphs `em` of the size wide.
function BriefingMath.Rows(text: string, width: number, px: number, em: number): number
	local rows, used = 1, 0
	local space = px * em * 0.6
	for word in string.gmatch(text, "%S+") do
		local w = #word * px * em
		if used == 0 then
			used = w
		elseif used + space + w <= width then
			used += space + w
		else
			rows += 1
			used = w
		end
	end
	return rows
end

-- The compact card (Round 19A review): a title row (the title at the left, the button at the right), then the beats in a grid of `columns`
-- columns (2: a 2 by 2 grid), each cell a picture at the left with its words beside it, an arrow in the gap between the columns.
function BriefingMath.Compute(screenW: number, screenH: number, d: any, texts: { string }): Layout
	local p = d.Panel
	local count = #texts
	local columns = 2
	local gridRows = math.ceil(count / columns)
	local pad = math.max(6, math.floor(screenH * p.PadShare))
	local gap = math.max(4, math.floor(screenH * p.GapShare))
	local panelW = math.min(screenW * p.MaxWidth, math.max(screenW * p.Width, p.MinWidthPx))
	local inner = panelW - 2 * pad
	local arrowW = panelW * p.ArrowShare
	local cellW = (inner - (columns - 1) * arrowW) / columns
	local titlePx = math.clamp(math.floor(screenH * p.TitlePx), 16, p.TitleMaxPx)
	local bodyPx = math.clamp(math.floor(screenH * p.BodyPx), d.MinTextPx, p.BodyMaxPx)
	local artSide = math.clamp(math.floor(screenH * p.ArtShare), p.ArtMinPx, cellW * p.ArtMaxCell)
	local textW = cellW - artSide - gap
	local rows = 1
	for _, t in ipairs(texts) do
		rows = math.max(rows, BriefingMath.Rows(t, textW, bodyPx, p.GlyphEm))
	end
	local textH = rows * bodyPx * p.LineGap
	local cellH = math.max(artSide, textH)
	local buttonH = math.max(p.ButtonMinPx, screenH * p.ButtonHeight)
	local buttonW = math.max(panelW * p.ButtonWidth, buttonH * 2.5)
	local contentBottom = pad + buttonH + gap + gridRows * cellH + (gridRows - 1) * gap
	-- the content area is the panel above its lip (ConsoleKit.panel: Face = 1 - LipShare): size the panel so the content ends a half pad above the lip
	local panelH = (contentBottom + pad * p.LipClearPad) / (1 - p.LipShare)
	local cells: { Cell } = {}
	local arrows: { [number]: Rect } = {}
	local top = pad + buttonH + gap
	for index = 1, count do
		local column = (index - 1) % columns
		local row = (index - 1) // columns
		local x = pad + column * (cellW + arrowW)
		local y = top + row * (cellH + gap)
		cells[index] = {
			art = { x = x, y = y + (cellH - artSide) / 2, w = artSide, h = artSide },
			text = { x = x + artSide + gap, y = y + (cellH - textH) / 2, w = textW, h = textH },
		}
		if column < columns - 1 and index < count then
			local ah = math.min(cellH, arrowW)
			arrows[index] = { x = x + cellW, y = y + (cellH - ah) / 2, w = arrowW, h = ah }
		end
	end
	local panelY = math.max((screenH - panelH) / 2, screenH * p.TopMin)
	panelY = math.min(panelY, screenH * p.BottomMax - panelH)
	return {
		panel = { x = (screenW - panelW) / 2, y = panelY, w = panelW, h = panelH },
		title = { x = pad, y = pad, w = inner - buttonW - gap, h = buttonH },
		cells = cells,
		arrows = arrows,
		button = { x = panelW - pad - buttonW, y = pad, w = buttonW, h = buttonH },
		titlePx = titlePx,
		bodyPx = bodyPx,
		rows = rows,
		columns = columns,
		lipTop = panelH * (1 - p.LipShare),
	}
end

-- The once-only rule: the briefing auto-opens when the flag is on, a profile is loaded and its saved "seen" table lacks the key.
function BriefingMath.ShouldAutoShow(flagOn: boolean, hasProfile: boolean, seen: { [string]: boolean }, key: string): boolean
	return flagOn and hasProfile and seen[key] ~= true
end

-- Words in a beat's line (the briefing's 8-word limit).
function BriefingMath.Words(text: string): number
	local n = 0
	for _ in string.gmatch(text, "%S+") do
		n += 1
	end
	return n
end

return BriefingMath
