--!strict
-- Shared.ObjectivePlateMath: the geometry of the Round 19A objective plate (UI/TutorialHint, ScreenGui "ConsoleObjective" > "Plate"), as
-- pixels from the plate's top-left, so the headless spec can prove every part sits inside the plate's face and nothing collides.
-- Layout (the supplied package, section 2): ONE square icon slot at the left (FieldGuide.IconRect: centred vertically, at least 8 px above and
-- below, aspect kept), no nested tile and no divider; to its right the title row, the instruction and the optional reason, centred vertically
-- as a block. The ship progress chip ("0/5") sits at the right end of the title row and the title's box ENDS where the chip begins, so the two
-- cannot overlap by construction; the plate widens (up to its maximum) to hold the title, the gap and the short chip.
-- No Roblox types: the caller measures text (TextService) and passes widths and a wrap function.
local FieldGuide = require(script.Parent.FieldGuide)

local ObjectivePlateMath = {}

export type Rect = { x: number, y: number, w: number, h: number }
export type PlateData = {
	Right: number,
	Top: number,
	MaxWidth: number,
	MinWidth: number,
	TitlePx: number,
	TitleMinPx: number,
	TitleMaxPx: number,
	BodyPx: number,
	BodyMinPx: number,
	BodyMaxPx: number,
	PadPx: number,
	PadMinPx: number,
	DividerWidthPx: number,
	LineGap: number,
	IconMaxPx: number?, -- the icon slot's largest side on a short screen (the package's 48)
	IconMaxShare: number?, -- and its share of the screen height on a tall one (the larger of the two wins)
}
export type Params = {
	plate: PlateData,
	lipShare: number,
	screenW: number,
	screenH: number,
	titleW: number, -- the title unwrapped, at titlePx
	bodyW: number, -- the instruction unwrapped, at bodyPx
	reasonW: number, -- the reason unwrapped (0 for none)
	chipFullW: number, -- the full ship chip (picture, gap, "Ship: 1 of 6 parts"), at bodyPx; 0 for no chip
	chipShortW: number, -- the short one ("1/6" with its picture)
	chipTinyW: number?, -- the smallest: "1/6" alone, no picture (the icon slot already shows the shuttle); default the short one
	chipGap: number, -- px between the title and the chip
	rowsH: (width: number) -> (number, number), -- (instruction height, reason height) wrapped to `width`; the reason's is 0 for none
}
export type Layout = {
	holder: { w: number, h: number },
	face: Rect,
	icon: Rect,
	title: Rect,
	chip: Rect?, -- nil when there is no chip
	chipMode: string, -- "full" (picture and "Ship: 1 of 6 parts"), "short" (picture and "1/6") or "tiny" ("1/6" alone): the widest that fits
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

-- The icon slot's largest side for a screen height.
function ObjectivePlateMath.IconMax(d: PlateData, screenH: number): number
	return math.max(d.IconMaxPx or 48, math.floor(screenH * (d.IconMaxShare or 0)))
end

function ObjectivePlateMath.Compute(p: Params): Layout
	local d = p.plate
	local titlePx, bodyPx, pad = ObjectivePlateMath.Sizes(d, p.screenH)
	local titleLine = titlePx * d.LineGap
	local maxW = p.screenW * d.MaxWidth
	local iconMax = ObjectivePlateMath.IconMax(d, p.screenH)
	local hasChip = p.chipShortW > 0
	local tinyW = if hasChip then math.min(p.chipTinyW or p.chipShortW, p.chipShortW) else 0
	local wanted = math.max(p.titleW + (if hasChip then p.chipGap + tinyW else 0), p.bodyW, p.reasonW)
	local size = iconMax
	local textW = wanted
	local bodyH, reasonH = 0, 0
	for _ = 1, 4 do
		textW = math.min(wanted, maxW - size - 32)
		bodyH, reasonH = p.rowsH(textW)
		local block = titleLine + bodyH + reasonH
		size = math.min(block + 2 * pad - 16, iconMax)
	end
	local width = math.min(maxW, math.max(p.screenW * d.MinWidth, size + 32 + wanted))
	textW = width - size - 32
	bodyH, reasonH = p.rowsH(textW)
	local block = titleLine + bodyH + reasonH
	local faceH = math.max(block + 2 * pad, size + 16)
	local height = faceH / (1 - p.lipShare)
	local slot = FieldGuide.IconRect(width, faceH, size, 0, 0) :: FieldGuide.IconRect
	local top = (faceH - block) / 2
	local chipW = 0
	local mode = "tiny"
	if hasChip then
		if p.titleW + p.chipGap + p.chipFullW <= textW then
			mode, chipW = "full", p.chipFullW
		elseif p.titleW + p.chipGap + p.chipShortW <= textW then
			mode, chipW = "short", p.chipShortW
		else
			mode, chipW = "tiny", tinyW
		end
	end
	local titleW = textW - (if hasChip then chipW + p.chipGap else 0)
	local chip: Rect? = if hasChip then { x = slot.textX + textW - chipW, y = top, w = chipW, h = titleLine } else nil
	return {
		holder = { w = width, h = height },
		face = { x = 0, y = 0, w = width, h = faceH },
		icon = { x = slot.x, y = slot.y, w = slot.size, h = slot.size },
		title = { x = slot.textX, y = top, w = titleW, h = titleLine },
		chip = chip,
		chipMode = mode,
		body = { x = slot.textX, y = top + titleLine, w = textW, h = bodyH },
		reason = { x = slot.textX, y = top + titleLine + bodyH, w = textW, h = reasonH },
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

-- Whether two rectangles overlap by more than half a pixel.
function ObjectivePlateMath.Overlap(a: Rect, b: Rect): boolean
	local e = 0.5
	return a.x < b.x + b.w - e and b.x < a.x + a.w - e and a.y < b.y + b.h - e and b.y < a.y + a.h - e
end

return ObjectivePlateMath
