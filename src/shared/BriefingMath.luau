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
	arrows: { Rect },
	button: Rect,
	titlePx: number,
	bodyPx: number,
	rows: number, -- the text rows reserved under each picture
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

function BriefingMath.Compute(screenW: number, screenH: number, d: any, texts: { string }): Layout
	local p = d.Panel
	local count = #texts
	local pad = math.max(6, math.floor(screenH * p.PadShare))
	local gap = math.max(4, math.floor(screenH * p.GapShare))
	local panelW = screenW * p.Width
	local inner = panelW - 2 * pad
	local arrowW = panelW * p.ArrowShare
	local cellW = (inner - (count - 1) * arrowW) / count
	local titlePx = math.clamp(math.floor(screenH * p.TitlePx), 16, p.TitleMaxPx)
	local bodyPx = math.clamp(math.floor(screenH * p.BodyPx), d.MinTextPx, p.BodyMaxPx)
	local rows = 1
	for _, t in ipairs(texts) do
		rows = math.max(rows, BriefingMath.Rows(t, cellW, bodyPx, p.GlyphEm))
	end
	local titleH = titlePx * p.LineGap
	local textH = rows * bodyPx * p.LineGap
	local buttonH = math.max(p.ButtonMinPx, screenH * p.ButtonHeight)
	local buttonW = math.max(panelW * p.ButtonWidth, buttonH * 2.5)
	local fixedH = 2 * pad + titleH + textH + buttonH + 3 * gap
	local artH = math.min(cellW / p.ArtAspect, screenH * p.MaxHeight - fixedH)
	artH = math.max(artH, 0)
	local panelH = fixedH + artH
	local cells: { Cell } = {}
	local arrows: { Rect } = {}
	local top = pad + titleH + gap
	for index = 1, count do
		local x = pad + (index - 1) * (cellW + arrowW)
		cells[index] = { art = { x = x, y = top, w = cellW, h = artH }, text = { x = x, y = top + artH + gap, w = cellW, h = textH } }
		if index < count then
			local ah = math.min(artH, arrowW)
			arrows[index] = { x = x + cellW, y = top + (artH - ah) / 2, w = arrowW, h = ah }
		end
	end
	return {
		panel = { x = (screenW - panelW) / 2, y = (screenH - panelH) / 2, w = panelW, h = panelH },
		title = { x = pad, y = pad, w = inner, h = titleH },
		cells = cells,
		arrows = arrows,
		button = { x = (panelW - buttonW) / 2, y = panelH - pad - buttonH, w = buttonW, h = buttonH },
		titlePx = titlePx,
		bodyPx = bodyPx,
		rows = rows,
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
