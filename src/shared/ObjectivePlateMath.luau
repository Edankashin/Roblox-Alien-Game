--!strict
-- Shared.ObjectivePlateMath: the geometry of the Round 19A objective plate (UI/TutorialHint, ScreenGui "ConsoleObjective" > "Plate"), as
-- pixels from the plate's top-left, so the headless spec can prove the picture tile sits fully inside the plate's face. Rows from the top:
-- the place with the ship chip at the row's right edge, the instruction, the reason. The tile is a square as tall as the three rows, centred
-- in the face (the plate's top 1 - LipShare), with the same pad above, below and to its left; the divider and the text follow it.
-- No Roblox types: the caller measures text (TextService) and passes widths and a wrap function.
local ObjectivePlateMath = {}

export type Rect = { x: number, y: number, w: number, h: number }
export type PlateData = { Right: number, Top: number, MaxWidth: number, MinWidth: number, TitlePx: number, TitleMinPx: number, TitleMaxPx: number, BodyPx: number, BodyMinPx: number, BodyMaxPx: number, PadPx: number, PadMinPx: number, DividerWidthPx: number, LineGap: number }
export type Params = {
	plate: PlateData,
	lipShare: number,
	screenW: number,
	screenH: number,
	titleW: number, -- the place's width at titlePx
	bodyW: number, -- the instruction unwrapped, at bodyPx
	reasonW: number, -- the reason unwrapped (0 for none)
	chipFullW: number, -- the full ship chip (picture, gap, "Ship: 1 of 6 parts"), at bodyPx; 0 for no chip
	chipShortW: number, -- the short one ("Ship 1/6")
	chipGap: number, -- px between the place and the chip
	rowsH: (width: number) -> (number, number), -- (instruction height, reason height) wrapped to `width`; the reason's is 0 for none
}
export type Layout = {
	holder: { w: number, h: number },
	face: Rect,
	tile: Rect,
	divider: Rect,
	title: Rect,
	chip: Rect?, -- nil when there is no chip
	chipShort: boolean,
	body: Rect,
	reason: Rect,
	titlePx: number,
	bodyPx: number,
	pad: number,
}

-- The text sizes and the pad for a screen height (the caller measures its words at these sizes before calling Compute).
function ObjectivePlateMath.Sizes(d: PlateData, screenH: number): (number, number, number)
	local titlePx = math.clamp(math.floor(screenH * d.TitlePx), d.TitleMinPx, d.TitleMaxPx)
	local bodyPx = math.clamp(math.floor(screenH * d.BodyPx), d.BodyMinPx, d.BodyMaxPx)
	local pad = math.max(d.PadMinPx, math.floor(screenH * d.PadPx))
	return titlePx, bodyPx, pad
end

function ObjectivePlateMath.Compute(p: Params): Layout
	local d = p.plate
	local titlePx, bodyPx, pad = ObjectivePlateMath.Sizes(d, p.screenH)
	local titleLine = titlePx * d.LineGap
	local maxW = p.screenW * d.MaxWidth
	local fixed = 4 * pad + d.DividerWidthPx
	local hasChip = p.chipShortW > 0
	local wanted = math.max(p.titleW + (if hasChip then p.chipGap + p.chipShortW else 0), p.bodyW, p.reasonW)
	local tile = titleLine + 2 * bodyPx * d.LineGap
	local textW = wanted
	local bodyH, reasonH = 0, 0
	for _ = 1, 4 do
		textW = math.min(wanted, maxW - fixed - tile)
		bodyH, reasonH = p.rowsH(textW)
		tile = titleLine + bodyH + reasonH
	end
	local width = math.max(p.screenW * d.MinWidth, fixed + tile + textW)
	width = math.min(width, maxW)
	textW = width - fixed - tile
	bodyH, reasonH = p.rowsH(textW)
	tile = titleLine + bodyH + reasonH
	local faceH = tile + 2 * pad
	local height = faceH / (1 - p.lipShare)
	local textX = 3 * pad + tile + d.DividerWidthPx
	local titleRect = { x = textX, y = pad, w = textW, h = titleLine }
	local chip: Rect? = nil
	local short = true
	if hasChip then
		short = p.titleW + p.chipGap + p.chipFullW > textW
		local cw = if short then p.chipShortW else p.chipFullW
		chip = { x = textX + textW - cw, y = pad, w = cw, h = titleLine }
	end
	return {
		holder = { w = width, h = height },
		face = { x = 0, y = 0, w = width, h = faceH },
		tile = { x = pad, y = (faceH - tile) / 2, w = tile, h = tile },
		divider = { x = 2 * pad + tile, y = pad, w = d.DividerWidthPx, h = tile },
		title = titleRect,
		chip = chip,
		chipShort = short,
		body = { x = textX, y = pad + titleLine, w = textW, h = bodyH },
		reason = { x = textX, y = pad + titleLine + bodyH, w = textW, h = reasonH },
		titlePx = titlePx,
		bodyPx = bodyPx,
		pad = pad,
	}
end

-- Whether rectangle a lies wholly inside b (to half a pixel of rounding).
function ObjectivePlateMath.Inside(a: Rect, b: Rect): boolean
	local e = 0.5
	return a.x >= b.x - e and a.y >= b.y - e and a.x + a.w <= b.x + b.w + e and a.y + a.h <= b.y + b.h + e
end

return ObjectivePlateMath
