--!strict
-- Shared/Biomes.At answers the first region that holds a point, walking the Regions table in no fixed order. That is only
-- one answer for the server (spawn tables, nodes) and the client (the biome chip) while no two regions of a layout overlap.
local Shared = game:GetService("ReplicatedStorage").Shared
local Layouts = require(Shared.data.Layouts)
local F = require(script.Parent.Fixtures)

describe("Layouts", function()
	it("keeps the regions of every layout apart, so a point has one biome", function()
		for worldId, layout in pairs(Layouts) do
			local names = {}
			for name in pairs(layout.Regions) do
				table.insert(names, name)
			end
			table.sort(names)
			for i = 1, #names do
				for j = i + 1, #names do
					local a, b = layout.Regions[names[i]], layout.Regions[names[j]]
					local gap = math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) - (a.radius + b.radius)
					if gap < F.zero then
						error(("world %d: regions %s and %s overlap by %.1f studs"):format(worldId, names[i], names[j], -gap))
					end
				end
			end
		end
	end)
	it("gives every region room inside its edge margin and never names the base biome as a region", function()
		for worldId, layout in pairs(Layouts) do
			for name, region in pairs(layout.Regions) do
				if region.radius <= layout.RegionEdgeMargin then
					error(("world %d: region %s (radius %s) is no larger than the edge margin"):format(worldId, name, tostring(region.radius)))
				end
				if name == layout.BaseBiome then
					error(("world %d: the base biome %s is also a region"):format(worldId, name))
				end
			end
		end
	end)
end)
return true
