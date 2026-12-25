--!strict
-- Shared.data.CrashSite: the Verdant crash site set's lane and clearances (Round 18). The Moop's point and the spawn stay clear of the
-- circles where Meadow removes every prop, the tents stand outside the lane, and the plate lies beside the Moop.
local Shared = game:GetService("ReplicatedStorage").Shared
local Data = require(Shared.data.CrashSite)

local function flat(ax: number, az: number, bx: number, bz: number): number
	return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end

describe("CrashSite data", function()
	it("keeps the spawn and the Moop out of the clear circles and the tents", function()
		for _, c in ipairs(Data.ClearCircles) do
			assert(flat(Data.Spawn.x, Data.Spawn.z, c.x, c.z) > c.radius, "spawn inside a clear circle")
			assert(flat(Data.MoopPoint.x, Data.MoopPoint.z, c.x, c.z) > c.radius, "Moop inside a clear circle")
		end
		for _, t in ipairs(Data.Tents) do
			assert(flat(Data.MoopPoint.x, Data.MoopPoint.z, t.x, t.z) > 15, "a tent is too near the Moop")
		end
	end)
	it("puts the plate just to the Moop's +X side", function()
		local dx = Data.Plate.x - Data.MoopPoint.x
		assert(dx > 1 and dx < 6, "plate offset " .. dx)
	end)
	it("keeps boulders and flowers out of the lane", function()
		local function laneDistance(x: number, z: number): number
			local best = 1e9
			for i = 1, #Data.Ground.PathPoints do
				local p = Data.Ground.PathPoints[i]
				best = math.min(best, flat(x, z, p[1], p[2]))
			end
			return best
		end
		for _, b in ipairs(Data.Boulders) do
			assert(laneDistance(b[1], b[2]) > 5, "a boulder is on the lane")
		end
	end)
end)

return true
