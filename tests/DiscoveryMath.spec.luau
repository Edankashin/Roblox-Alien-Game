--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local DiscoveryMath = require(Shared.DiscoveryMath)
local Discovery = require(Shared.data.Discovery)

describe("DiscoveryMath", function()
	it("ignores input inside the guard and accepts it after", function()
		expect(DiscoveryMath.InputOpen(0.1, Discovery.Timing.InputGuardSeconds)).toEqual(false)
		expect(DiscoveryMath.InputOpen(0.35, Discovery.Timing.InputGuardSeconds)).toEqual(true)
	end)
	it("shrinks the stamp only on tight screens", function()
		local layout = Discovery.Layout
		expect(DiscoveryMath.StampScale(1080, layout.TightHeightPx, layout.StampTightScale)).toEqual(1)
		expect(DiscoveryMath.StampScale(320, layout.TightHeightPx, layout.StampTightScale)).toEqual(layout.StampTightScale)
	end)
	it("sweeps from the first angle to the last", function()
		expect(DiscoveryMath.Sweep(0, 1, -40, 18)).toBeClose(-40, 1e-9)
		expect(DiscoveryMath.Sweep(1, 1, -40, 18)).toBeClose(18, 1e-9)
		expect(DiscoveryMath.Sweep(5, 1, -40, 18)).toBeClose(18, 1e-9)
	end)
	it("puts ring segment 1 at the right edge", function()
		local x, y = DiscoveryMath.RingSegment(1, 12)
		expect(x).toBeClose(1, 1e-9)
		expect(y).toBeClose(0.5, 1e-9)
	end)
	it("prices a worker the way the income tick does", function()
		expect(DiscoveryMath.PerMinute(0.5, 1, 0)).toBeClose(30, 1e-9)
		expect(DiscoveryMath.PerMinute(0.5, 2, 0.1)).toBeClose(66, 1e-9)
		expect(DiscoveryMath.PerMinute(0.5, -1, 0)).toEqual(0)
	end)
	it("formats a rate with a decimal only when small", function()
		expect(DiscoveryMath.FormatRate(2.44, 10)).toEqual("2.4")
		expect(DiscoveryMath.FormatRate(3.0, 10)).toEqual("3")
		expect(DiscoveryMath.FormatRate(12.4, 10)).toEqual("12")
		expect(DiscoveryMath.FormatRate(0, 10)).toEqual("0")
	end)
	it("finds the newest record of a species and its seat", function()
		local records = {
			a = { species = "Mossbop", caughtAt = 5, station = nil :: string? },
			b = { species = "Mossbop", caughtAt = 9, station = "Gather" :: string? },
			c = { species = "Otis", caughtAt = 99, station = "Build" :: string? },
		}
		local uid, station = DiscoveryMath.NewestOf(records, "Mossbop")
		expect(uid).toEqual("b")
		expect(station).toEqual("Gather")
		expect((DiscoveryMath.NewestOf(records, "Nobody"))).toEqual(nil)
	end)
	it("sizes the pedestal as a round disc (about 22 percent as tall as wide), moved up and never squashed to clear the text line", function()
		local L = Discovery.Layout19A
		for _, size in ipairs({ { 1920, 1080 }, { 1081, 547 }, { 667, 375 }, { 568, 320 } }) do
			local _, cy, w, h, bottom = DiscoveryMath.BaseRect(size[1], size[2], L.BaseX, L.BaseY, L.BaseWidth, L.BaseHeightOfWidth, L.BaseSideDrop, L.BaseMaxBottom)
			expect(math.abs(h * size[2] / (w * size[1]) - L.BaseHeightOfWidth) < 1e-6).toEqual(true)
			expect(bottom <= L.BaseMaxBottom + 1e-9).toEqual(true)
			expect(cy <= L.BaseY + 1e-9).toEqual(true)
		end
		expect(L.BaseWidth >= 0.2 and L.BaseWidth <= 0.3).toEqual(true)
	end)
	it("keeps the line of text right of the pedestal", function()
		local L, base = Discovery.Layout19A, Discovery.Layout
		local pedestalRight = (L.BaseX + L.BaseWidth / 2 - (base.TrayX - base.TrayWidth / 2)) / base.TrayWidth -- of the tray
		expect(L.Line[1] >= pedestalRight + 0.01).toEqual(true)
		expect(L.Line[1] + L.Line[3] <= 0.98).toEqual(true)
	end)
	it("keeps the tray's buttons above its lip", function()
		local L = Discovery.Layout19A
		for _, key in ipairs({ "ViewCrew", "Primary" }) do
			local rect = (L :: any)[key]
			expect(rect[2] + rect[4] <= L.TrayFaceShare - 0.03).toEqual(true)
		end
	end)
end)

return true