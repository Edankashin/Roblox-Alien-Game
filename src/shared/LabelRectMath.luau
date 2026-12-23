--!strict
-- ReplicatedStorage.Shared.LabelRectMath: the pure maths behind the HUD-aware world labels (Round 14, Flags.FieldHud).
-- A world label is a BillboardGui sized in studs; this gives the pixel rectangle it covers on screen, in viewport pixels
-- (the space of Camera:WorldToViewportPoint, top-left of the visible viewport) so it can be compared with the reserved
-- HUD rectangles in the same space. Headless-tested in tests/LabelRectMath.spec.luau.

local LabelRectMath = {}

export type Rect = { x: number, y: number, w: number, h: number }

-- Pixels one stud covers at `depth` studs in front of the camera (vertical fov in degrees, viewport height in pixels).
function LabelRectMath.PixelsPerStud(depth: number, fovDegrees: number, viewportHeight: number): number?
	if depth <= 0 or viewportHeight <= 0 or fovDegrees <= 0 or fovDegrees >= 180 then
		return nil
	end
	return viewportHeight / (2 * math.tan(math.rad(fovDegrees) / 2) * depth)
end

-- The rectangle of a label `studsW` x `studsH` studs, centred on the projected point (cx, cy) in viewport pixels, at `depth`
-- studs from the camera. nil when the label is behind the camera or the inputs make no sense.
function LabelRectMath.FromProjection(cx: number, cy: number, depth: number, studsW: number, studsH: number, fovDegrees: number, viewportHeight: number): Rect?
	local scale = LabelRectMath.PixelsPerStud(depth, fovDegrees, viewportHeight)
	if scale == nil or studsW <= 0 or studsH <= 0 then
		return nil
	end
	local w = studsW * scale
	local h = studsH * scale
	return { x = cx - w / 2, y = cy - h / 2, w = w, h = h }
end

-- A GUI object's bounds in viewport pixels: its AbsolutePosition and AbsoluteSize plus the inset of the ScreenGui it sits
-- in (the top-bar inset when that ScreenGui does not ignore it, else zero).
function LabelRectMath.FromGui(absX: number, absY: number, absW: number, absH: number, insetX: number, insetY: number): Rect
	return { x = absX + insetX, y = absY + insetY, w = absW, h = absH }
end

return LabelRectMath
