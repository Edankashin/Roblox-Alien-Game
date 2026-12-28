--!strict
-- Shared.HowToMath: the layout of the How to Play screen (UI/HowToPlayScreen) as pixels from the panel's top-left, so the headless spec can
-- prove at 1920x1080, 1081x547, 667x375 and 568x320 that every part lies inside the panel, nothing overlaps, every button is a 44 px tap and
-- the longest card's text fits beside its picture. Header: title at the left, Close at the right. Card area: the picture at the left, the card's
-- title, sentence and "where" hint stacked to its right. Footer: Back, the page indicator, Next. `rowsFor(text, width, px)` wraps text
-- (BriefingMath.Rows is the shared estimate). Pure: the screen measures nothing, it only places what this returns.
local BriefingMath = require(script.Parent.BriefingMath)

local HowToMath = {}

export type Rect = { x: number, y: number, w: number, h: number }
export type Card = { title: string, line: string, where: string }
export type Layout = {
	panel: Rect, -- in screen pixels; every other rect is relative to it
	title: Rect,
	close: Rect,
	art: Rect,
	cardTitle: Rect,
	line: Rect,
	where: Rect,
	back: Rect,
	indicator: Rect,
	next: Rect,
	panelPx: number,
	titlePx: number,
	bodyPx: number,
	wherePx: number,
}

local function words(text: string): number
	return BriefingMath.Words(text)
end

-- The card area's text column height for one card at the layout's widths.
local function columnHeight(p: any, card: Card, w: number, titlePx: number, bodyPx: number, wherePx: number, gap: number): (number, number, number)
	local titleH = titlePx * p.LineGap
	local lineH = BriefingMath.Rows(card.line, w, bodyPx, p.GlyphEm) * bodyPx * p.LineGap
	local whereH = BriefingMath.Rows(card.where, w, wherePx, p.GlyphEm) * wherePx * p.LineGap + 2 * gap
	return titleH, lineH, whereH
end

-- `cards` are the texts of every card (the tallest one sizes the column, so the layout never jumps between pages).
function HowToMath.Compute(screenW: number, screenH: number, d: any, cards: { Card }): Layout
	local p = d.Panel
	local panelW = screenW * p.Width
	local panelH = screenH * p.Height
	local pad = math.max(p.PadMinPx, math.floor(screenH * p.PadShare))
	local gap = math.max(4, math.floor(screenH * p.GapShare))
	local headerH = math.max(p.NavMinPx, screenH * p.HeaderShare)
	local navH = math.max(p.NavMinPx, screenH * p.NavShare)
	local panelPx = math.clamp(math.floor(screenH * p.TitlePx), p.TitleMinPx, p.TitleMaxPx)
	local titlePx = panelPx
	local bodyPx = math.clamp(math.floor(screenH * p.BodyPx), d.MinTextPx, p.BodyMaxPx)
	local wherePx = math.clamp(math.floor(screenH * p.WherePx), d.MinTextPx, p.BodyMaxPx)
	local bodyTop = pad + headerH + pad
	local bodyH = panelH - bodyTop - pad - navH - pad
	-- On a short screen (568x320 under the top bar) the tallest card's text ran under the Back / Next row at the full picture size
	-- (2026-12-28, seen in Studio). The picture gives width to the text, one step of p.ArtShrinkSteps at a time, until the column fits.
	local artSide, textX, textW = 0, 0, 0
	local titleH, lineH, whereH, columnH = 0, 0, 0, 0
	for _, shrink in ipairs((p.ArtShrinkSteps or { 1 }) :: { number }) do
		artSide = math.min(bodyH, panelW * p.ArtShare) * shrink
		textX = pad + artSide + pad
		textW = panelW - textX - pad
		titleH, lineH, whereH = 0, 0, 0
		for _, card in ipairs(cards) do
			local t, l, w = columnHeight(p, card, textW, titlePx, bodyPx, wherePx, gap)
			titleH, lineH, whereH = math.max(titleH, t), math.max(lineH, l), math.max(whereH, w)
		end
		columnH = titleH + gap + lineH + gap + whereH
		if columnH <= bodyH then
			break
		end
	end
	local top = bodyTop + math.max(0, (bodyH - columnH) / 2)
	local closeW = math.max(navH * 2.2, panelW * p.CloseWidthShare)
	local buttonW = math.max(navH * 2.4, panelW * p.ButtonWidthShare)
	local navY = panelH - pad - navH
	return {
		panel = { x = (screenW - panelW) / 2, y = (screenH - panelH) / 2, w = panelW, h = panelH },
		title = { x = pad, y = pad, w = panelW - 3 * pad - closeW, h = headerH },
		close = { x = panelW - pad - closeW, y = pad, w = closeW, h = headerH },
		art = { x = pad, y = bodyTop + (bodyH - artSide) / 2, w = artSide, h = artSide },
		cardTitle = { x = textX, y = top, w = textW, h = titleH },
		line = { x = textX, y = top + titleH + gap, w = textW, h = lineH },
		where = { x = textX, y = top + titleH + gap + lineH + gap, w = textW, h = whereH },
		back = { x = pad, y = navY, w = buttonW, h = navH },
		indicator = { x = pad + buttonW + gap, y = navY, w = panelW - 2 * pad - 2 * buttonW - 2 * gap, h = navH },
		next = { x = panelW - pad - buttonW, y = navY, w = buttonW, h = navH },
		panelPx = panelPx,
		titlePx = titlePx,
		bodyPx = bodyPx,
		wherePx = wherePx,
	}
end

-- The page after `page` (clamped), and whether Next is the last card's "Done".
function HowToMath.Step(page: number, delta: number, count: number): number
	return math.clamp(page + delta, 1, count)
end

HowToMath.Words = words

-- The "Where: ..." line from a place name and the format string (strings HOWTO_WHERE).
function HowToMath.WhereText(place: string, format: string): string
	return (format:gsub("%%s", function()
		return place
	end))
end

return HowToMath
