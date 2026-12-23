--!strict
-- ReplicatedStorage.Shared.FieldHudMath: the pure arithmetic of the Field HUD layout (UI/Hud EnableField, data/FieldHud): the compact rule,
-- whether the three-button rail fits, how many ship modules are installed from a percent, and how far the right-hand chip stack must
-- shrink to stay above the radar column. No instances; headless-tested (tests/FieldHudMath.spec.luau).

local FieldHudMath = {}

-- The prototype's compact rule: a safe area under `maxW` px wide or `maxH` px tall.
function FieldHudMath.IsCompact(width: number, height: number, maxW: number, maxH: number): boolean
	return width < maxW or height < maxH
end

-- May the rail show `slots` whole slots? Its last slot must end at or above `bottomMax` of the screen's height, and the screen must be
-- at least `minHeightPx` tall. `columnTop` and `slotH` are fractions of the height.
function FieldHudMath.RailFits(columnTop: number, slotH: number, slots: number, bottomMax: number, screenHeightPx: number, minHeightPx: number): boolean
	if screenHeightPx < minHeightPx then
		return false
	end
	return columnTop + slotH * slots <= bottomMax + 1e-9
end

-- How many modules a ship percent has installed, given each module's cumulative mark (0..1, ascending; the last may be 1 or missing, it is
-- then the whole ship). Returns installed, total.
function FieldHudMath.SegmentsDone(percent: number, marks: { number }): (number, number)
	local total = #marks
	if total == 0 or marks[total] < 1 - 1e-9 then
		total += 1
	end
	local done = 0
	for _, mark in ipairs(marks) do
		if mark < 1 - 1e-9 and percent + 1e-6 >= mark then
			done += 1
		end
	end
	if percent >= 1 - 1e-6 then
		done = total
	end
	return math.clamp(done, 0, total), total
end

-- The factor (at most 1, at least minScale) that fits a stack of shown blocks, each `heights[i]` tall with `gap` between, starting at
-- `top`, above `limit`. `visible[i]` false takes no room.
function FieldHudMath.FitScale(heights: { number }, visible: { boolean }, top: number, gap: number, limit: number, minScale: number): number
	local sum, count = 0, 0
	for i, h in ipairs(heights) do
		if visible[i] then
			sum += h
			count += 1
		end
	end
	if count == 0 or sum <= 0 then
		return 1
	end
	local room = limit - top - gap * (count - 1)
	if room >= sum then
		return 1
	end
	return math.clamp(room / sum, minScale, 1)
end

return FieldHudMath
