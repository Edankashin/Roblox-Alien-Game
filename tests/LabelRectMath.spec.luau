--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local LabelRectMath = require(Shared.LabelRectMath)

describe("LabelRectMath", function()
	it("shrinks with distance and centres on the projected point", function()
		local near = LabelRectMath.FromProjection(400, 300, 10, 8, 2, 70, 600)
		local far = LabelRectMath.FromProjection(400, 300, 20, 8, 2, 70, 600)
		expect(near ~= nil and far ~= nil).toEqual(true)
		local n = near :: LabelRectMath.Rect
		local f = far :: LabelRectMath.Rect
		expect(math.abs(n.w - 2 * f.w) < 1e-6).toEqual(true)
		expect(math.abs(n.x + n.w / 2 - 400) < 1e-6).toEqual(true)
		expect(math.abs(n.y + n.h / 2 - 300) < 1e-6).toEqual(true)
		expect(math.abs(n.w / n.h - 4) < 1e-6).toEqual(true)
	end)
	it("a stud covers viewportHeight over the visible height at that depth", function()
		-- fov 90: the visible height at depth d is 2d, so 1 stud at depth 5 is 600 / 10 px
		local s = LabelRectMath.PixelsPerStud(5, 90, 600)
		expect(s ~= nil and math.abs((s :: number) - 60) < 1e-6).toEqual(true)
	end)
	it("gives nothing behind the camera or for bad inputs", function()
		expect(LabelRectMath.FromProjection(0, 0, -1, 8, 2, 70, 600)).toEqual(nil)
		expect(LabelRectMath.FromProjection(0, 0, 0, 8, 2, 70, 600)).toEqual(nil)
		expect(LabelRectMath.FromProjection(0, 0, 5, 0, 2, 70, 600)).toEqual(nil)
		expect(LabelRectMath.FromProjection(0, 0, 5, 8, 2, 0, 600)).toEqual(nil)
		expect(LabelRectMath.FromProjection(0, 0, 5, 8, 2, 70, 0)).toEqual(nil)
	end)
	it("moves a GUI rectangle by the inset", function()
		local r = LabelRectMath.FromGui(10, 20, 30, 40, 0, 36)
		expect(r.x).toEqual(10)
		expect(r.y).toEqual(56)
		expect(r.w).toEqual(30)
		expect(r.h).toEqual(40)
	end)
end)

return true
