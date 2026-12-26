--!strict
-- ReplicatedStorage.Shared.CatchLayoutMath: the pure half of the Round 19A catch bar (client/UI/CaptureBar behind Flags.Round19A):
-- which instruction and Leave key each input gets, the flat (cell-free) maths of a zone and the marker along the track, and the
-- rectangle checks that keep the bar clear of the alien, the Scrap counter and the Menu pill. Presentation only; it reads no score.
-- tests/CatchLayoutMath.spec.luau runs it headless.

local Layout = require(script.Parent.data.CatchLayout19A)

local CatchLayoutMath = {}

export type Rect = Layout.Rect

-- The strings key of the one timing line for the player's last input ("Gamepad", "Keyboard", anything else is a tap).
function CatchLayoutMath.InstructionKey(inputKind: string): string
	if inputKind == "Gamepad" then
		return "CATCH_R19_PAD"
	elseif inputKind == "Keyboard" then
		return "CATCH_R19_KEY"
	end
	return "CATCH_R19_TAP"
end

-- The key hint on the Leave pill: Q on a keyboard (data/CatchTrial.Leave.CancelKeys), B on a pad, none on touch.
function CatchLayoutMath.LeaveKey(inputKind: string): string?
	if inputKind == "Gamepad" then
		return "B"
	elseif inputKind == "Keyboard" then
		return "Q"
	end
	return nil
end

-- A zone from `left` to `left + width` (fractions of the track) as a rect of the track's face: exactly where the server scores it.
function CatchLayoutMath.FlatSpan(left: number, width: number): { { x: number, y: number, w: number, h: number } }
	return { { x = left, y = 0, w = math.max(0, width), h = 1 } }
end

-- Whether two rects overlap by more than an edge.
function CatchLayoutMath.Overlap(a: Rect, b: Rect): boolean
	return a.x0 < b.x1 and b.x0 < a.x1 and a.y0 < b.y1 and b.y0 < a.y1
end

-- Whether `inner` lies inside `outer`.
function CatchLayoutMath.Inside(inner: Rect, outer: Rect): boolean
	return inner.x0 >= outer.x0 and inner.y0 >= outer.y0 and inner.x1 <= outer.x1 and inner.y1 <= outer.y1
end

-- A rect's width and height in px on a screen of w by h.
function CatchLayoutMath.Pixels(rect: Rect, w: number, h: number): (number, number)
	return (rect.x1 - rect.x0) * w, (rect.y1 - rect.y0) * h
end

-- Every clash among the layout's own rects and between them and the reserved HUD rects: a list of "A / B" strings, empty when clean.
-- `touch` picks the Menu pill's touch position over the keyboard one.
function CatchLayoutMath.Clashes(touch: boolean): { string }
	local found: { string } = {}
	local names = Layout.Disjoint
	for i = 1, #names do
		for j = i + 1, #names do
			if CatchLayoutMath.Overlap(Layout.Rects[names[i]], Layout.Rects[names[j]]) then
				table.insert(found, names[i] .. " / " .. names[j])
			end
		end
	end
	local menu = if touch then "MenuTouch" else "MenuKeyboard"
	for _, name in ipairs({ "Panel", "Leave", "Round", "Sweeps", "Lure", "Countdown", "Feedback" }) do
		for _, other in ipairs({ "ScrapCounter", menu }) do
			if CatchLayoutMath.Overlap(Layout.Rects[name], Layout.Reserved[other]) then
				table.insert(found, name .. " / " .. other)
			end
		end
	end
	return found
end

-- The name and its chip as one centred pair: `textW` and `chipW` and `gap` as fractions of the screen's width, centred on `centre`.
-- Returns the name's left edge and the chip's left edge.
function CatchLayoutMath.GroupSpan(textW: number, chipW: number, gap: number, centre: number): (number, number)
	local left = centre - (textW + gap + chipW) / 2
	return left, left + textW + gap
end

-- The camera subject's lift (studs, always >= 0) that moves an alien now at `currentY` of the screen's height (0 top, 1 bottom) up to
-- `targetY`, for an alien `depth` studs ahead of a camera with vertical field of view `fovDeg`: screen height is 2 * depth * tan(fov / 2) studs.
-- Zero when the alien is already at or above the target, or the shift is under `minShift` (a fraction of the height); at most `maxStuds`.
function CatchLayoutMath.CameraLift(currentY: number, targetY: number, depth: number, fovDeg: number, minShift: number, maxStuds: number): number
	local shift = currentY - targetY
	if shift < minShift or depth <= 0 then
		return 0
	end
	local studs = shift * 2 * depth * math.tan(math.rad(fovDeg) / 2)
	return math.clamp(studs, 0, maxStuds)
end

-- Every rect the alien band (Layout.AlienBand) wrongly touches: a list of names, empty when clean.
function CatchLayoutMath.AlienClashes(): { string }
	local found: { string } = {}
	for _, name in ipairs(Layout.AlienClear) do
		if CatchLayoutMath.Overlap(Layout.AlienBand, Layout.Rects[name]) then
			table.insert(found, name)
		end
	end
	return found
end

return CatchLayoutMath
