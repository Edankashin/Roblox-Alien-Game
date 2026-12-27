--!strict
-- Shared.WheelMath: where the Round 19C circular wheel places its pieces and where it stops for the server's segment.
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.WheelMath)
local Spins = require(Shared.data.Spins)
local Skin = require(Shared.data.ConsoleSkin)

describe("WheelMath", function()
	it("puts segment 1 at the top and walks clockwise", function()
		local top = Math.RingPoint(Math.SegmentAngle(1, 9), 0.3)
		expect(top.x).toBeClose(0.5, 1e-9)
		expect(top.y).toBeClose(0.2, 1e-9)
		local right = Math.RingPoint(90, 0.3)
		expect(right.x).toBeClose(0.8, 1e-9)
		expect(right.y).toBeClose(0.5, 1e-9)
	end)
	it("stops every segment under the pointer, after at least the asked turns", function()
		local count = #Spins.Segments
		for index = 1, count do
			for _, start in ipairs({ 0, 17, 359, 725 }) do
				local final = Math.FinalRotation(start, index, count, 3)
				expect(final >= start % 360 + 3 * 360).toEqual(true)
				expect(Math.SegmentAt(final, count)).toEqual(index)
			end
		end
	end)
	it("never gives two neighbours (the seam included) the same plaque tint", function()
		for count = 2, 12 do
			for index = 1, count do
				local next = if index == count then 1 else index + 1
				expect(Math.TintIndex(index, count, Skin.Wheel.Tints) ~= Math.TintIndex(next, count, Skin.Wheel.Tints)).toEqual(true)
			end
		end
	end)
	it("places a spoke at each segment boundary inside the rim", function()
		local spoke = Math.Spoke(1, 9, Skin.Wheel.SpokeInner, Skin.Wheel.SpokeOuter)
		expect(spoke.rotation).toBeClose(-20, 1e-9)
		expect(spoke.length).toBeClose(Skin.Wheel.SpokeOuter - Skin.Wheel.SpokeInner, 1e-9)
	end)
	it("shows odds that add to 100", function()
		local odds: { number } = {}
		for _, segment in ipairs(Spins.Segments) do
			table.insert(odds, segment.odds)
		end
		expect(Math.OddsTotal(odds)).toEqual(100)
	end)
	-- The wheel is height-bound on a phone: GiftsScreen's WHEEL_H_19C (0.735 - 0.01 - 0.18) of the panel, which is 0.84 of the screen
	-- less the 22 px the simulator takes.
	local WHEEL_Y, WHEEL_H, BODY_Y = 0.18, 0.545, 0.16
	local function wheelPx(screenH: number): number
		return WHEEL_H * 0.84 * (screenH - 22)
	end
	it("gives every prize two lines, name and percent, each at least 13.5 px on a phone", function()
		local w = Skin.Wheel
		expect(w.NameLen > 0 and w.OddsLen > 0).toEqual(true) -- two chips per prize, never one dropped
		expect(w.NameLen + w.OddsLen <= w.PlaqueH).toEqual(true) -- and they fit their block
		for _, screenH in ipairs({ 320, 375 }) do
			expect(w.NameLen * wheelPx(screenH) >= 13.5).toEqual(true)
			expect(w.OddsLen * wheelPx(screenH) >= 13.5).toEqual(true)
		end
	end)
	it("keeps neighbouring prize chips off each other and the spokes, inside the rim and clear of the hub", function()
		local w = Skin.Wheel
		local half = Math.Step(#Spins.Segments) / 2 -- degrees from a prize's middle to its spoke
		local outerR = w.LabelRadius + w.PlaqueH / 2
		local innerR = outerR - w.PlaqueH
		-- a chip's inner corners are its widest reach toward a spoke: the angle they subtend must stay inside the segment
		local nameInner = outerR - w.NameLen
		local nameAngle = math.deg(math.atan((w.PlaqueW / 2) / nameInner))
		local oddsAngle = math.deg(math.atan((w.OddsW / 2) / innerR))
		expect(nameAngle < half - 1).toEqual(true)
		expect(oddsAngle < half - 0.5).toEqual(true)
		expect(math.sqrt(outerR * outerR + (w.PlaqueW / 2) ^ 2) < 0.476).toEqual(true) -- the farthest corner is inside the plum rim
		expect(innerR > w.HubSize / 2 + 0.01).toEqual(true) -- clear of the hub
		expect(w.SpokeOuter < 0.5).toEqual(true)
		expect(w.SpinW ^ 2 + w.SpinH ^ 2 <= 1.0001).toEqual(true) -- the Spin button's corners stay inside the round hub
		for _, screenH in ipairs({ 320, 375 }) do
			expect(w.SpinH * w.HubSize * wheelPx(screenH) >= 44).toEqual(true) -- a thumb-sized Spin
		end
	end)
	it("keeps the pointer under the panel's top and above the top prize", function()
		local w = Skin.Wheel
		for _, screenH in ipairs({ 320, 375 }) do
			local panelH = 0.84 * (screenH - 22)
			local px = wheelPx(screenH)
			local half = w.Pointer.Size * math.sqrt(2) / 2 -- a diamond: half its diagonal, of the wheel's width
			expect(WHEEL_Y * panelH + (w.Pointer.Y - half) * px >= BODY_Y * panelH).toEqual(true)
			local pointerBottom = (w.Pointer.Y + half) * px
			local chipTop = (0.5 - w.LabelRadius - w.PlaqueH / 2) * px
			expect(pointerBottom <= chipTop).toEqual(true)
		end
	end)
end)

return true
