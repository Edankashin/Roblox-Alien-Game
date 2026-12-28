--!strict
-- Shared.HullViewMath: a camera in or behind the ship comes back to the near side of the hull.
local HullViewMath = require(game:GetService("ReplicatedStorage").Shared.HullViewMath)
local function v(x: number, y: number, z: number): HullViewMath.Point
	return { X = x, Y = y, Z = z }
end
local HALF = v(14, 3.2, 4.3)

describe("HullViewMath.Share", function()
	it("leaves the camera alone while the hull is not between it and the player", function()
		expect(HullViewMath.Share(v(0, 0, 8), v(0, 2, 16), HALF)).toEqual(1)
		expect(HullViewMath.Share(v(0, 0, 8), v(12, 0, 8), HALF)).toEqual(1)
		expect(HullViewMath.Share(v(0, 3, 8), v(0, 20, -9), HALF)).toEqual(1)
	end)
	it("a camera past the hull, with the player hidden behind it, comes to the near side", function()
		expect(HullViewMath.Share(v(0, 0, 8), v(0, 0, -8), HALF)).toBeClose(3.7 / 16, 1e-6)
	end)
	it("stops at the face the line enters by", function()
		local head, camera = v(0, 0, 8), v(0, 0, 0)
		local share = HullViewMath.Share(head, camera, HALF)
		expect(share).toBeClose(3.7 / 8, 1e-6)
	end)
	it("a slanted line stops on the hull's surface, never inside", function()
		local head, camera = v(-3, 5, 9), v(2, 1, 1)
		local share = HullViewMath.Share(head, camera, HALF)
		local x = head.X + (camera.X - head.X) * share
		local y = head.Y + (camera.Y - head.Y) * share
		local z = head.Z + (camera.Z - head.Z) * share
		local outside = math.max(math.abs(x) - HALF.X, math.abs(y) - HALF.Y, math.abs(z) - HALF.Z)
		assert(math.abs(outside) < 1e-6, "off the surface by " .. outside)
	end)
	it("a head inside the box changes nothing", function()
		expect(HullViewMath.Share(v(0, 0, 0), v(1, 1, 1), HALF)).toEqual(1)
	end)
end)

return true
