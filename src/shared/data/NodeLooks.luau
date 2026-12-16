--!strict
-- ReplicatedStorage.Shared.data.NodeLooks: how a key-material node looks in the world (World.NodeRenderer). The server's node stays the plain
-- part the Collect prompt finds; the client hides it and stands these blocks in its place. A block: size and offset in studs from the
-- node's centre (the node is 3 studs across), a shade of the material's own colour (data/KeyMaterials: 1 is that colour, below 1 darker,
-- above 1 towards white) or a colour of its own, roll and yaw in degrees, and whether it glows.
export type NodeBlock = { size: Vector3, at: Vector3, shade: number?, color: string?, roll: number?, yaw: number?, neon: boolean? }

-- a cluster of leaning shards with lit hearts
local Crystal: { NodeBlock } = {
	{ size = Vector3.new(0.95, 2.6, 0.95), at = Vector3.new(0, 0.1, 0), shade = 1, yaw = 20, neon = true },
	{ size = Vector3.new(0.6, 0.6, 0.6), at = Vector3.new(0, 1.55, 0), shade = 1.6, roll = 45, yaw = 20 },
	{ size = Vector3.new(0.7, 1.9, 0.7), at = Vector3.new(0.8, -0.35, 0.1), shade = 0.75, roll = -24 },
	{ size = Vector3.new(0.65, 1.7, 0.65), at = Vector3.new(-0.75, -0.4, 0.25), shade = 0.85, roll = 26 },
	{ size = Vector3.new(0.5, 1.2, 0.5), at = Vector3.new(0.15, -0.7, 0.8), shade = 1.3, roll = 8, yaw = 70 },
	{ size = Vector3.new(0.5, 1.1, 0.5), at = Vector3.new(-0.2, -0.75, -0.75), shade = 0.7, roll = -10, yaw = 70 },
}

-- a torn hull plate: two bent panels, a gold stripe, rivets
local Plate: { NodeBlock } = {
	{ size = Vector3.new(2.2, 0.35, 1.7), at = Vector3.new(-0.25, 0, 0), shade = 1, roll = 18 },
	{ size = Vector3.new(1.3, 0.35, 1.5), at = Vector3.new(1.25, 0.62, 0), shade = 0.8, roll = 42 },
	{ size = Vector3.new(0.5, 0.42, 1.74), at = Vector3.new(-0.6, -0.1, 0), shade = 1.35, roll = 18 },
	{ size = Vector3.new(0.3, 0.44, 1.76), at = Vector3.new(0.25, 0.17, 0), color = "F5B52E", roll = 18 },
	{ size = Vector3.new(0.25, 0.25, 0.25), at = Vector3.new(-1, 0, 0.55), shade = 0.55, roll = 18 },
	{ size = Vector3.new(0.25, 0.25, 0.25), at = Vector3.new(-1, 0, -0.55), shade = 0.55, roll = 18 },
}

-- a glowing bulb on a forked root with two leaves
local Root: { NodeBlock } = {
	{ size = Vector3.new(1.3, 1.3, 1.3), at = Vector3.new(0, 0.35, 0), shade = 1, neon = true },
	{ size = Vector3.new(0.8, 0.4, 0.8), at = Vector3.new(0, 1.15, 0), shade = 1.5 },
	{ size = Vector3.new(0.45, 1.2, 0.45), at = Vector3.new(0.35, -0.8, 0), shade = 0.55, roll = 18 },
	{ size = Vector3.new(0.45, 1.1, 0.45), at = Vector3.new(-0.35, -0.8, 0.1), shade = 0.5, roll = -20 },
	{ size = Vector3.new(1.1, 0.2, 0.55), at = Vector3.new(0.85, 1.2, 0), color = "8CCB3A", roll = 24 },
	{ size = Vector3.new(1.0, 0.2, 0.5), at = Vector3.new(-0.8, 1.15, 0.1), color = "4FA83A", roll = -28 },
}

-- a pearl in an open shell
local Pearl: { NodeBlock } = {
	{ size = Vector3.new(1.1, 1.5, 1.5), at = Vector3.new(0, 0.35, 0), shade = 1.2, neon = true },
	{ size = Vector3.new(1.5, 1.1, 1.5), at = Vector3.new(0, 0.35, 0), shade = 1, neon = true },
	{ size = Vector3.new(1.5, 1.5, 1.1), at = Vector3.new(0, 0.35, 0), shade = 1.1, neon = true },
	{ size = Vector3.new(2.4, 0.45, 2.1), at = Vector3.new(0, -0.75, 0), color = "B5764E" },
	{ size = Vector3.new(1.7, 0.4, 1.5), at = Vector3.new(0, -1.1, 0), color = "8C5A3C" },
	{ size = Vector3.new(0.4, 1.4, 1.9), at = Vector3.new(-1.2, -0.2, 0), color = "D99A6C", roll = 24 },
}

local ByMaterial: { [string]: { NodeBlock } } = {
	WreckPlate = Plate,
	Glowroot = Root,
	CaveCrystal = Crystal,
	StormShard = Crystal,
	IcePlate = Crystal,
	GeyserPearl = Pearl,
	FrostCore = Crystal,
	BlizzardShard = Crystal,
}

return { ByMaterial = ByMaterial }
