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
end)

return true
