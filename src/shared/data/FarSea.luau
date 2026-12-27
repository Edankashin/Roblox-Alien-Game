--!strict
-- ReplicatedStorage.Shared.data.FarSea: the far sea of the Round 19A Verdant ground (Flags.Round19A; Services/Meadow builds it).
-- The generated sea stops at the grid's edge, a hard line a short way off the coast. Four flat slabs carry the water on to the
-- horizon: no collision, no shadow, always streamed in.
return {
	reach = 700, -- studs past the grid's edge on every side
	thickness = 1,
	top = -0.3, -- studs above the floor top; the generated water's surface stands at -0.25, so the two never fight
	color = "33BDD6", -- the generated water's colour as it reads over its bed
	lap = 8, -- Round 19B: studs each slab reaches in under the generated water
	tile = "VerdantWater", -- Round 19B: the data/BlockTiles key of the ripple picture the generated water wears (nil: plain colour)
}
