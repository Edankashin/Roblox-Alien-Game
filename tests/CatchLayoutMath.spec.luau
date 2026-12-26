--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.CatchLayoutMath)
local Layout = require(Shared.data.CatchLayout19A)

local SCREENS = { { 568, 320 }, { 667, 375 }, { 1081, 547 } }

describe("CatchLayoutMath", function()
	it("names one instruction and one Leave key per input", function()
		expect(Math.InstructionKey("Keyboard")).toEqual("CATCH_R19_KEY")
		expect(Math.InstructionKey("Gamepad")).toEqual("CATCH_R19_PAD")
		expect(Math.InstructionKey("Touch")).toEqual("CATCH_R19_TAP")
		expect(Math.LeaveKey("Keyboard")).toEqual("Q")
		expect(Math.LeaveKey("Gamepad")).toEqual("B")
		expect(Math.LeaveKey("Touch")).toEqual(nil)
	end)
	it("draws a zone as exactly its span of the track", function()
		local rect = Math.FlatSpan(0.3, 0.2)[1]
		expect(rect.x).toBeClose(0.3, 1e-9)
		expect(rect.w).toBeClose(0.2, 1e-9)
		expect(Math.FlatSpan(0.3, -1)[1].w).toEqual(0)
	end)
	it("keeps bar, title, instruction, Leave and the chips apart, and clear of the Scrap counter and the Menu pill", function()
		expect(#Math.Clashes(false)).toEqual(0)
		expect(#Math.Clashes(true)).toEqual(0)
	end)
	it("holds the panel's parts inside the panel and low on the screen", function()
		for _, name in ipairs({ "Name", "Chip", "Instruction", "MarkerHead", "Bar" }) do
			expect(Math.Inside(Layout.Rects[name], Layout.Rects.Panel)).toEqual(true)
		end
		expect(Layout.Rects.Panel.y0 >= 0.6).toEqual(true) -- the alien is framed round the screen's middle
		expect(Layout.Rects.Leave.y1 <= 0.98).toEqual(true)
	end)
	it("keeps the alien band clear of the panel, Leave and the chips, and the bar above the panel's lip", function()
		expect(#Math.AlienClashes()).toEqual(0)
		local panel = Layout.Rects.Panel
		expect(Layout.AlienBand.y1 <= panel.y0).toEqual(true)
		expect(Layout.Camera.AlienY > Layout.AlienBand.y0 and Layout.Camera.AlienY < Layout.AlienBand.y1).toEqual(true)
		expect(Layout.Rects.Bar.y1 <= panel.y0 + (panel.y1 - panel.y0) * 0.86).toEqual(true)
		for _, name in ipairs({ "Round", "Sweeps" }) do
			expect(Math.Inside(Layout.Rects[name], panel)).toEqual(true)
		end
	end)
	it("centres the name and chip as a pair and lifts the camera only for an alien that is too low", function()
		local a, b = Math.GroupSpan(0.1, 0.1, 0.01, 0.5)
		expect(a).toBeClose(0.395, 1e-9)
		expect(b).toBeClose(0.505, 1e-9)
		expect(Math.CameraLift(0.55, 0.38, 10, 70, 0.03, 4.5) > 1).toEqual(true)
		expect(Math.CameraLift(0.55, 0.38, 100, 70, 0.03, 4.5)).toEqual(4.5)
		expect(Math.CameraLift(0.36, 0.38, 10, 70, 0.03, 4.5)).toEqual(0)
		expect(Math.CameraLift(0.4, 0.38, 10, 70, 0.03, 4.5)).toEqual(0)
	end)
	it("keeps every text line at or over the 14 px floor on a 568x320 phone", function()
		for _, size in ipairs(SCREENS) do
			for _, name in ipairs({ "Name", "Chip", "Instruction", "Round" }) do
				local _, h = Math.Pixels(Layout.Rects[name], size[1], size[2])
				expect(h >= Layout.MinTextPx).toEqual(true)
			end
		end
	end)
	it("detects an overlap and ignores a shared edge", function()
		expect(Math.Overlap({ x0 = 0, y0 = 0, x1 = 0.5, y1 = 0.5 }, { x0 = 0.4, y0 = 0.4, x1 = 1, y1 = 1 })).toEqual(true)
		expect(Math.Overlap({ x0 = 0, y0 = 0, x1 = 0.5, y1 = 0.5 }, { x0 = 0.5, y0 = 0, x1 = 1, y1 = 0.5 })).toEqual(false)
	end)
end)

return true
