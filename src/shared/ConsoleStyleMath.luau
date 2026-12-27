--!strict
-- Shared.ConsoleStyleMath: the arithmetic behind the Round 19B console skin on every panel (UI/Builder under Flags.Round19B).
-- Pure numbers (colours as r, g, b in 0 to 1) so it runs headless: whether a ground is light enough for plum text, how close two
-- colours are (a plate's colour matched to a theme colour), and the corner radius of a drawn plate as a share of its smaller side.
local ConsoleStyleMath = {}

-- Relative luminance (Rec. 709 weights on the raw channels, as the UI Playbook's contrast checks use).
function ConsoleStyleMath.Luminance(r: number, g: number, b: number): number
	return 0.2126 * r + 0.7152 * g + 0.0722 * b
end

-- True when plum text reads on this ground (the console cream, mint, light greys); false on the dark plates.
function ConsoleStyleMath.IsLight(r: number, g: number, b: number, threshold: number): boolean
	return ConsoleStyleMath.Luminance(r, g, b) >= threshold
end

-- The largest channel difference between two colours; a plate matches a theme colour when this is under a small epsilon.
function ConsoleStyleMath.Distance(ar: number, ag: number, ab: number, br: number, bg: number, bb: number): number
	return math.max(math.abs(ar - br), math.abs(ag - bg), math.abs(ab - bb))
end

-- A plate's corner as UICorner Scale (a share of the plate's smaller side) for a radius of `cells` grid cells on a plate `rows` cells
-- tall and `cols` wide. Never above 0.5 (a full pill).
function ConsoleStyleMath.CornerScale(cells: number, rows: number, cols: number): number
	if rows <= 0 or cols <= 0 then
		return 0.25
	end
	local smaller = math.min(rows, cols)
	return math.clamp(cells / smaller, 0.05, 0.5)
end

-- WCAG-style contrast ratio between two luminances (1 to 21).
function ConsoleStyleMath.Contrast(a: number, b: number): number
	local hi, lo = math.max(a, b), math.min(a, b)
	return (hi + 0.05) / (lo + 0.05)
end

-- What a text colour should become on a ground (the central contrast pass, UI/ConsoleSweep). Returns "keep", "plum" (dark text for a
-- light ground) or "cream" (light text for a dark ground). `lightAt` is the luminance from which a colour counts as light.
--   light text on a light ground  -> "plum"   (white, pale and gold words on cream, white, pale grey, mint or gold plates)
--   dark text on a dark ground    -> "cream"  (a navy word left on a plum plate)
--   anything else                 -> "keep"   (white on plum, navy or red; plum on cream)
function ConsoleStyleMath.Decide(tr: number, tg: number, tb: number, gr: number, gg: number, gb: number, lightAt: number): string
	local text = ConsoleStyleMath.Luminance(tr, tg, tb)
	local ground = ConsoleStyleMath.Luminance(gr, gg, gb)
	local textLight = text >= lightAt - 0.15
	local groundLight = ground >= lightAt
	if groundLight and textLight and ConsoleStyleMath.Contrast(text, ground) < 4.5 then
		return "plum"
	end
	if not groundLight and not textLight and ConsoleStyleMath.Contrast(text, ground) < 3 then
		return "cream"
	end
	return "keep"
end

return ConsoleStyleMath
