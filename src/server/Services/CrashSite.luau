--!strict
-- ServerScriptService.Server.Services.CrashSite: the Verdant crash site set (Round 18, Flags.Round18, World 1 only). Builds, as anchored
-- Parts under Workspace.World.CrashSite, the great arching tree with its bellflowers and vines, two ridge tents with guy ropes, the
-- lantern pole, crates and the computer table, boulders, flower clumps, broad-leaf plants, the rim's teal trees, the painted dirt path,
-- the warm earth patch under Moop, the shuttle's gouged scar with torn panel and cables, and the Wreck Plate prop beside Moop. Every
-- number is data/CrashSite. Server-built so it replicates and streams; one Model per object (Atomic streaming). Small decorative parts
-- carry the attribute Detail = true (a low-graphics path may skip them) and are not built when CrashSite.DetailEnabled is false.
-- Publishes the plate's position as the Workspace attribute PeekAnchor (Vector3). No scenery here carries a label or a prompt (O10).
-- Starts after Meadow (it asks Meadow for the real ground height under every piece).

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.data.Config)
local Flags = require(Shared.data.Flags)
local Data = require(Shared.data.CrashSite)
local Place = require(Shared.Place)
local Meadow = require(script.Parent.Meadow)

local CrashSite = {}

local partCount = 0

local function hex(value: string): Color3
	return Color3.fromHex(value)
end

local function ground(x: number, z: number): number
	return Meadow.GetSurfaceTop(Vector3.new(x, 0, z))
end

local function groundMax(points: { Vector3 }): number
	local top = -1e9
	for _, p in ipairs(points) do
		top = math.max(top, ground(p.X, p.Z))
	end
	return top
end

-- One anchored part. `detail` marks a small decorative part (skipped when DetailEnabled is false).
local function mk(parent: Instance, name: string, shape: Enum.PartType, size: Vector3, cframe: CFrame, color: string, material: Enum.Material, collide: boolean, shadow: boolean, detail: boolean?): Part?
	if detail and not Data.DetailEnabled then
		return nil
	end
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	part.Size = size
	part.CFrame = cframe
	part.Color = hex(color)
	part.Material = material
	part.Anchored = true
	part.CanCollide = collide
	part.CanTouch = false
	part.CanQuery = collide
	part.CastShadow = shadow
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if detail then
		part:SetAttribute("Detail", true)
	end
	part.Parent = parent
	partCount += 1
	return part
end

local function block(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: string, material: Enum.Material, collide: boolean, shadow: boolean, detail: boolean?): Part?
	return mk(parent, name, Enum.PartType.Block, size, cframe, color, material, collide, shadow, detail)
end

-- A thin rotated part between two points (a rope, a vine segment, a cable, a trunk piece).
local function link(parent: Instance, name: string, a: Vector3, b: Vector3, thick: number, color: string, material: Enum.Material, collide: boolean, detail: boolean?): Part?
	local delta = b - a
	local length = delta.Magnitude
	if length < 0.05 then
		return nil
	end
	local cframe = CFrame.lookAt((a + b) / 2, b + Vector3.new(0, 0, 1e-4))
	return block(parent, name, Vector3.new(thick, thick, length), cframe, color, material, collide, false, detail)
end

local function newModel(name: string, parent: Instance): Model
	local model = Instance.new("Model")
	model.Name = name
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model.Parent = parent
	return model
end

local function addLight(part: Part?, color: string, range: number, brightness: number)
	if part then
		local light = Instance.new("PointLight")
		light.Color = hex(color)
		light.Range = range
		light.Brightness = brightness
		light.Shadows = false
		light.Parent = part
	end
end

local function catmull(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: number): Vector3
	local t2, t3 = t * t, t * t * t
	return 0.5 * ((2 * p1) + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (3 * p1 - 3 * p2 + p3 - p0) * t3)
end

-- n + 1 points along a smooth curve through the control points.
local function sampleCurve(points: { Vector3 }, n: number): { Vector3 }
	local out: { Vector3 } = {}
	local m = #points
	for k = 0, n do
		local u = k / n * (m - 1)
		local i = math.min(math.floor(u), m - 2)
		local t = u - i
		local p1, p2 = points[i + 1], points[i + 2]
		local p0 = points[math.max(i, 1)]
		local p3 = points[math.min(i + 3, m)]
		out[#out + 1] = catmull(p0, p1, p2, p3, t)
	end
	return out
end

local function toVectors(rows: { { number } }, origin: Vector3): { Vector3 }
	local out: { Vector3 } = {}
	for _, row in ipairs(rows) do
		out[#out + 1] = origin + Vector3.new(row[1], row[2], row[3])
	end
	return out
end

-- A chain of tapered blocks following a curve (trunk, limb).
local function taperedChain(parent: Instance, name: string, points: { Vector3 }, baseWidth: number, tipWidth: number, colors: { string }, rng: Random, collide: boolean)
	local n = #points - 1
	for k = 1, n do
		local a, b = points[k], points[k + 1]
		local t = (k - 0.5) / n
		local width = baseWidth + (tipWidth - baseWidth) * (t ^ 0.8)
		local length = (b - a).Magnitude * 1.14
		local cframe = CFrame.lookAt((a + b) / 2, b + Vector3.new(0, 0, 1e-4)) * CFrame.Angles(0, 0, (rng:NextNumber() - 0.5) * 0.5)
		block(parent, name .. k, Vector3.new(width, width, length), cframe, colors[(k % #colors) + 1], Enum.Material.Wood, collide, true)
	end
end

local function leafCluster(parent: Instance, center: Vector3, size: number, colors: { string }, rng: Random)
	local yaw = rng:NextNumber(0, math.pi)
	block(parent, "Leaves", Vector3.new(size, size * 0.62, size), CFrame.new(center) * CFrame.Angles(0, yaw, 0), colors[1], Enum.Material.SmoothPlastic, false, true)
	for i = 1, 2 do
		local off = Vector3.new(rng:NextNumber(-0.35, 0.35) * size, rng:NextNumber(-0.18, 0.22) * size, rng:NextNumber(-0.35, 0.35) * size)
		local s = size * rng:NextNumber(0.62, 0.8)
		block(parent, "Leaves", Vector3.new(s, s * 0.6, s), CFrame.new(center + off) * CFrame.Angles(rng:NextNumber(-0.2, 0.2), rng:NextNumber(0, math.pi), rng:NextNumber(-0.2, 0.2)), colors[1 + (i % #colors)], Enum.Material.SmoothPlastic, false, false)
	end
end

local function bellflower(parent: Instance, anchor: Vector3, stem: number, scale: number, colors: { string }, stemColor: string, bulb: string, lightData: { color: string, range: number, brightness: number })
	local mid = anchor - Vector3.new(-0.5, stem * 0.5, 0)
	local bottom = anchor - Vector3.new(0, stem, 0)
	link(parent, "Stem", anchor, mid, 0.3, stemColor, Enum.Material.Wood, false)
	link(parent, "Stem", mid, bottom, 0.3, stemColor, Enum.Material.Wood, false)
	local widths = { 1.2, 2.0, 3.0, 4.2 }
	local y = bottom.Y
	for i, w in ipairs(widths) do
		local h = 0.9 * scale
		y -= h / 2
		block(parent, "Bell", Vector3.new(w * scale, h, w * scale), CFrame.new(bottom.X, y, bottom.Z), colors[(i % 2) + 1], Enum.Material.SmoothPlastic, false, false)
		y -= h / 2
	end
	-- the flared rim: four tilted petal tips
	local rimY = y + 0.35 * scale
	for k = 0, 3 do
		local a = math.rad(90 * k)
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local at = Vector3.new(bottom.X, rimY, bottom.Z) + dir * (1.75 * scale)
		block(parent, "Petal", Vector3.new(1.1 * scale, 0.5 * scale, 1.0 * scale), CFrame.lookAt(at, at + dir) * CFrame.Angles(math.rad(-25), 0, 0), colors[1 + (k % 2)], Enum.Material.SmoothPlastic, false, false)
	end
	local core = mk(parent, "BulbCore", Enum.PartType.Ball, Vector3.one * (1.1 * scale), CFrame.new(bottom.X, y + 0.55 * scale, bottom.Z), bulb, Enum.Material.Neon, false, false)
	addLight(core, lightData.color, lightData.range, lightData.brightness)
end

local function buildTree(folder: Instance)
	local t = Data.Tree
	local model = newModel("GreatTree", folder)
	local rng = Random.new(Data.Seed)
	local origin = Vector3.new(t.x, ground(t.x, t.z) - t.sink, t.z)
	local trunkPoints = sampleCurve(toVectors(t.points, origin), t.segments)
	taperedChain(model, "Trunk", trunkPoints, t.baseWidth, t.tipWidth, t.trunkColors, rng, true)
	-- the second limb, rooted on the trunk's lower third
	local limbPoints = sampleCurve(toVectors(t.limbPoints, origin), t.limbSegments)
	taperedChain(model, "Limb", limbPoints, t.limbBaseWidth, t.limbTipWidth, t.trunkColors, rng, false)
	-- root flares
	for i = 1, t.rootCount do
		local a = (i - 1) / t.rootCount * math.pi * 2 + rng:NextNumber(-0.25, 0.25)
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local gy = ground(origin.X + dir.X * t.rootLength, origin.Z + dir.Z * t.rootLength)
		local p0 = origin + Vector3.new(0, t.sink + 2.6, 0) + dir * 1.8
		local p1 = origin + dir * (t.rootLength * 0.6) + Vector3.new(0, math.max(gy - origin.Y, t.sink) + 0.9, 0)
		local p2 = Vector3.new(origin.X + dir.X * t.rootLength, gy - 0.2, origin.Z + dir.Z * t.rootLength)
		link(model, "Root", p0, p1, t.rootWidth, t.trunkColors[1], Enum.Material.Wood, false)
		link(model, "Root", p1, p2, t.rootWidth * 0.55, t.trunkColors[2], Enum.Material.Wood, false)
	end
	for _, leaf in ipairs(t.leaves) do
		leafCluster(model, origin + Vector3.new(leaf[1], leaf[2], leaf[3]), leaf[4], t.leafColors, rng)
	end
	for _, vine in ipairs(t.vines) do
		local top = origin + Vector3.new(vine[1], vine[2], vine[3])
		local count = vine[5]
		local step = vine[4] / count
		local prev = top
		for s = 1, count do
			local nextPoint = prev + Vector3.new(rng:NextNumber(-0.35, 0.35), -step, rng:NextNumber(-0.35, 0.35))
			link(model, "Vine", prev, nextPoint, 0.3, t.vineColor, Enum.Material.SmoothPlastic, false, true)
			if s % 2 == 0 then
				block(model, "VineLeaf", Vector3.new(0.8, 0.8, 0.8), CFrame.new(nextPoint) * CFrame.Angles(rng:NextNumber(0, 1), rng:NextNumber(0, 1), 0), t.leafBit, Enum.Material.SmoothPlastic, false, false, true)
			end
			prev = nextPoint
		end
	end
	for _, bell in ipairs(t.bells) do
		bellflower(model, origin + Vector3.new(bell[1], bell[2], bell[3]), bell[4], bell[5], t.bellColors, t.bellStemColor, t.bulbColor, t.bulbLight)
	end
end

local function ropeBetween(parent: Instance, a: Vector3, b: Vector3, detail: boolean?)
	link(parent, "Rope", a, b, 0.14, Data.RopeColor, Enum.Material.SmoothPlastic, false, detail)
end

local function buildTent(folder: Instance, index: number, def: { x: number, z: number, faceX: number, faceZ: number }): (Vector3, Vector3)
	local w, d, h = Data.TentSize[1], Data.TentSize[2], Data.TentSize[3]
	local model = newModel("Tent" .. index, folder)
	local yaw = math.atan2(def.faceX - def.x, def.faceZ - def.z)
	local probe: { Vector3 } = {}
	for _, c in ipairs({ { -w / 2, -d / 2 }, { w / 2, -d / 2 }, { -w / 2, d / 2 }, { w / 2, d / 2 } }) do
		local p = CFrame.new(def.x, 0, def.z) * CFrame.Angles(0, yaw, 0) * Vector3.new(c[1], 0, c[2])
		probe[#probe + 1] = p
	end
	local base = CFrame.new(def.x, groundMax(probe), def.z) * CFrame.Angles(0, yaw, 0)
	local function at(x: number, y: number, z: number): CFrame
		return base * CFrame.new(x, y, z)
	end
	local theta = math.atan2(h, w / 2)
	local slabLength = math.sqrt((w / 2) ^ 2 + h * h)
	local fabric = Data.TentFabric
	-- floor and roof slabs
	block(model, "Floor", Vector3.new(w - 1, 0.2, d - 1), at(0, 0.1, 0), Data.TentInner, Enum.Material.SmoothPlastic, false, false)
	local leftSlab = at(-w / 4, h / 2, 0) * CFrame.Angles(0, 0, theta)
	local rightSlab = at(w / 4, h / 2, 0) * CFrame.Angles(0, 0, -theta)
	block(model, "RoofL", Vector3.new(slabLength, 0.3, d), leftSlab, fabric[1], Enum.Material.SmoothPlastic, false, true)
	block(model, "RoofR", Vector3.new(slabLength, 0.3, d), rightSlab, fabric[2], Enum.Material.SmoothPlastic, false, true)
	-- ridge pole
	mk(model, "Ridge", Enum.PartType.Cylinder, Vector3.new(d + 0.8, 0.5, 0.5), at(0, h + 0.1, 0) * CFrame.Angles(0, math.pi / 2, 0), Data.TentFrame, Enum.Material.Wood, false, false)
	-- gables of nine stair steps, the front one cut for the doorway
	local steps = 9
	local stepH = h / steps
	local doorW, doorH = Data.TentDoor[1], Data.TentDoor[2]
	for k = 0, steps - 1 do
		local top = (k + 1) * stepH
		local width = w * (1 - top / h)
		if width > 0.2 then
			local cy = k * stepH + stepH / 2
			block(model, "GableBack", Vector3.new(width, stepH, 0.3), at(0, cy, -d / 2 + 0.15), fabric[1], Enum.Material.SmoothPlastic, false, false)
			if k * stepH >= doorH then
				block(model, "GableFront", Vector3.new(width, stepH, 0.3), at(0, cy, d / 2 - 0.15), fabric[1], Enum.Material.SmoothPlastic, false, false)
			elseif width > doorW then
				local sideW = (width - doorW) / 2
				for _, sign in ipairs({ -1, 1 }) do
					block(model, "GableFront", Vector3.new(sideW, stepH, 0.3), at(sign * (doorW / 2 + sideW / 2), cy, d / 2 - 0.15), fabric[1], Enum.Material.SmoothPlastic, false, false)
				end
			end
		end
	end
	-- the dark doorway: back panel, frame posts and lintel
	block(model, "DoorDark", Vector3.new(doorW + 0.4, doorH, 0.2), at(0, doorH / 2, d / 2 - 3.2), Data.TentInner, Enum.Material.SmoothPlastic, false, false)
	for _, sign in ipairs({ -1, 1 }) do
		block(model, "DoorPost", Vector3.new(0.4, doorH, 0.4), at(sign * (doorW / 2 + 0.1), doorH / 2, d / 2), Data.TentFrame, Enum.Material.Wood, true, false)
	end
	block(model, "DoorLintel", Vector3.new(doorW + 0.9, 0.4, 0.4), at(0, doorH + 0.1, d / 2), Data.TentFrame, Enum.Material.Wood, false, false)
	-- the ringed-planet emblem on both slabs
	local e = Data.TentEmblem
	for _, slab in ipairs({ leftSlab, rightSlab }) do
		local onSlab = slab * CFrame.new(0, 0.2, d * 0.12)
		mk(model, "EmblemDisc", Enum.PartType.Cylinder, Vector3.new(0.08, e.discRadius * 2, e.discRadius * 2), onSlab * CFrame.Angles(0, 0, math.pi / 2), e.disc, Enum.Material.SmoothPlastic, false, false)
		block(model, "EmblemRing", Vector3.new(e.ringLength, 0.06, 0.45), onSlab * CFrame.new(0, 0.06, 0) * CFrame.Angles(0, math.rad(e.ringTilt), 0), e.ring, Enum.Material.SmoothPlastic, false, false)
	end
	-- guy ropes and stakes
	local reach = Data.TentStakeDistance
	for _, zEnd in ipairs({ d / 2, -d / 2 }) do
		local apex = at(0, h - 0.2, zEnd).Position
		for _, sign in ipairs({ -1, 1 }) do
			local stakeLocal = Vector3.new(sign * (w / 2 + reach), 0, zEnd + math.sign(zEnd) * 3)
			local stake = (base * CFrame.new(stakeLocal)).Position
			local stakeY = ground(stake.X, stake.Z)
			local stakePoint = Vector3.new(stake.X, stakeY + 0.5, stake.Z)
			ropeBetween(model, apex, stakePoint)
			block(model, "Stake", Vector3.new(0.35, 1.3, 0.35), CFrame.new(stake.X, stakeY + 0.3, stake.Z) * CFrame.Angles(math.rad(20), yaw, 0), Data.StakeColor, Enum.Material.Wood, false, false, true)
		end
	end
	return at(0, h - 0.2, d / 2).Position, at(0, 0, 0).Position
end

local function buildPole(folder: Instance, apexA: Vector3, apexB: Vector3)
	local p = Data.Pole
	local model = newModel("LanternPole", folder)
	local gy = ground(p.x, p.z)
	mk(model, "Pole", Enum.PartType.Cylinder, Vector3.new(p.height, p.width, p.width), CFrame.new(p.x, gy + p.height / 2, p.z) * CFrame.Angles(0, 0, math.pi / 2), p.color, Enum.Material.Wood, true, true)
	local top = Vector3.new(p.x, gy + p.height, p.z)
	local armEnd = top + Vector3.new(p.armLength, -0.2, 0)
	link(model, "Arm", top, armEnd, 0.3, p.color, Enum.Material.Wood, false)
	local lanternTop = armEnd - Vector3.new(0, 0.5, 0)
	link(model, "Chain", armEnd, lanternTop, 0.08, p.lanternFrame, Enum.Material.Metal, false, true)
	block(model, "LanternFrame", Vector3.new(1.1, 1.7, 1.1), CFrame.new(lanternTop - Vector3.new(0, 0.85, 0)), p.lanternFrame, Enum.Material.Metal, false, false)
	local core = block(model, "LanternCore", Vector3.new(0.7, 1.2, 0.7), CFrame.new(lanternTop - Vector3.new(0, 0.85, 0)), p.lanternColor, Enum.Material.Neon, false, false)
	addLight(core, p.light.color, p.light.range, p.light.brightness)
	ropeBetween(model, apexA, top)
	ropeBetween(model, apexB, top)
end

local function buildCrate(parent: Instance, x: number, z: number, y: number, yaw: number, size: { number }): number
	local w, h, d = size[1], size[2], size[3]
	local base = CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0)
	block(parent, "Crate", Vector3.new(w, h, d), base * CFrame.new(0, h / 2, 0), Data.CrateColor, Enum.Material.Metal, true, true)
	block(parent, "CrateLid", Vector3.new(w + 0.2, 0.3, d + 0.2), base * CFrame.new(0, h + 0.15, 0), Data.CrateLid, Enum.Material.Metal, false, false)
	for _, sign in ipairs({ -1, 1 }) do
		block(parent, "Clasp", Vector3.new(0.45, 0.7, 0.18), base * CFrame.new(sign * w * 0.28, h - 0.45, d / 2 + 0.06), Data.ClaspColor, Enum.Material.Metal, false, false, true)
	end
	return y + h + 0.3
end

local function buildSupplies(folder: Instance)
	local model = newModel("Supplies", folder)
	local lastTop = 0
	for _, c in ipairs(Data.Crates) do
		local y = if c.stack then lastTop else ground(c.x, c.z)
		lastTop = buildCrate(model, c.x, c.z, y, c.yaw, c.size)
	end
	local t = Data.Table
	local gy = ground(t.x, t.z)
	local base = CFrame.new(t.x, gy, t.z) * CFrame.Angles(0, math.rad(t.yaw), 0)
	local top = t.height
	block(model, "TableTop", Vector3.new(t.size[1], t.size[2], t.size[3]), base * CFrame.new(0, top, 0), t.color, Enum.Material.Wood, true, true)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			block(model, "TableLeg", Vector3.new(0.35, top, 0.35), base * CFrame.new(sx * (t.size[1] / 2 - 0.4), top / 2, sz * (t.size[3] / 2 - 0.4)), t.legColor, Enum.Material.Wood, false, false)
		end
	end
	local deck = top + t.size[2] / 2
	block(model, "MonitorBack", Vector3.new(1.9, 1.3, 0.25), base * CFrame.new(-0.5, deck + 0.95, -0.5), t.monitorColor, Enum.Material.Metal, false, false)
	block(model, "MonitorStand", Vector3.new(0.5, 0.4, 0.4), base * CFrame.new(-0.5, deck + 0.2, -0.5), t.monitorColor, Enum.Material.Metal, false, false)
	block(model, "Screen", Vector3.new(1.6, 1.0, 0.06), base * CFrame.new(-0.5, deck + 0.95, -0.34), t.screenColor, Enum.Material.Neon, false, false)
	block(model, "Keyboard", Vector3.new(1.5, 0.12, 0.6), base * CFrame.new(-0.5, deck + 0.06, 0.3), t.keyboardColor, Enum.Material.Metal, false, false, true)
end

local function boulder(parent: Instance, x: number, z: number, size: number, yaw: number)
	local gy = ground(x, z)
	local base = CFrame.new(x, gy - size * 0.12, z) * CFrame.Angles(0, math.rad(yaw), 0)
	local c = Data.BoulderColors
	block(parent, "Boulder", Vector3.new(size * 1.7, size * 1.15, size * 1.5), base * CFrame.new(0, size * 0.55, 0) * CFrame.Angles(0, 0, math.rad(4)), c[1], Enum.Material.Slate, true, true)
	block(parent, "Boulder", Vector3.new(size * 1.2, size * 0.95, size * 1.3), base * CFrame.new(size * 0.45, size * 0.5, size * 0.3) * CFrame.Angles(math.rad(8), math.rad(40), math.rad(-9)), c[2], Enum.Material.Slate, true, false)
	block(parent, "Boulder", Vector3.new(size * 0.8, size * 0.6, size * 0.8), base * CFrame.new(-size * 0.7, size * 0.3, -size * 0.35) * CFrame.Angles(math.rad(-6), math.rad(25), math.rad(11)), c[1], Enum.Material.Slate, true, false)
end

local function flowerClump(parent: Instance, x: number, z: number, colorIndex: number, rng: Random)
	local colors = Data.FlowerColors
	for i = 1, Data.FlowerPerClump do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = Data.FlowerRadius * math.sqrt(rng:NextNumber())
		local fx, fz = x + math.cos(a) * r, z + math.sin(a) * r
		local gy = ground(fx, fz)
		local height = rng:NextNumber(0.9, 2.0)
		block(parent, "Stem", Vector3.new(0.16, height, 0.16), CFrame.new(fx, gy + height / 2 - 0.05, fz), Data.FlowerStem, Enum.Material.SmoothPlastic, false, false, true)
		local headColor = colors[((colorIndex + (i % 2) * 2 - 1) % #colors) + 1]
		local head = CFrame.new(fx, gy + height + 0.2, fz) * CFrame.Angles(0, rng:NextNumber(0, 1.5), 0)
		if (Flags :: any).Round19C == true then
			-- Round 19C: no cube on a stick: three flat petals that droop round a small lit core (the drift recipes of the generated world, same idea)
			for k = 0, 2 do
				local petal = head * CFrame.Angles(0, k * 2.094, 0) * CFrame.new(0.28, 0.02, 0) * CFrame.Angles(0, 0, math.rad(-32))
				block(parent, "Petal", Vector3.new(0.55, 0.12, 0.4), petal, headColor, Enum.Material.SmoothPlastic, false, false, true)
			end
			block(parent, "BloomCore", Vector3.new(0.22, 0.22, 0.22), head * CFrame.new(0, 0.12, 0), Data.FlowerCentre, Enum.Material.SmoothPlastic, false, false, true)
		else
			block(parent, "Bloom", Vector3.new(0.65, 0.5, 0.65), head, headColor, Enum.Material.SmoothPlastic, false, false, true)
			if i % 2 == 0 then
				block(parent, "BloomCentre", Vector3.new(0.28, 0.28, 0.28), head * CFrame.new(0, 0.28, 0), Data.FlowerCentre, Enum.Material.SmoothPlastic, false, false, true)
			end
		end
	end
end

local function broadLeafPlant(parent: Instance, x: number, z: number, leaves: number, rng: Random)
	local gy = ground(x, z)
	local size = Data.PlantLeaf
	for i = 1, leaves do
		local a = (i - 1) / leaves * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
		local elevation = math.rad(rng:NextNumber(48, 68))
		local l1 = size[3] * 0.6
		local l2 = size[3] * 0.45
		local color = Data.PlantColors[1 + (i % #Data.PlantColors)]
		local cf1 = CFrame.new(x, gy - 0.05, z) * CFrame.Angles(0, a, 0) * CFrame.Angles(elevation, 0, 0)
		block(parent, "Leaf", Vector3.new(size[1], size[2], l1), cf1 * CFrame.new(0, 0, -l1 / 2), color, Enum.Material.SmoothPlastic, false, false, true)
		local cf2 = cf1 * CFrame.new(0, 0, -l1) * CFrame.Angles(math.rad(-42), 0, 0)
		block(parent, "LeafTip", Vector3.new(size[1] * 0.8, size[2], l2), cf2 * CFrame.new(0, 0, -l2 / 2), color, Enum.Material.SmoothPlastic, false, false, true)
	end
end

local function tealTree(parent: Instance, x: number, z: number, scale: number, rng: Random)
	local gy = ground(x, z)
	local model = newModel("TealTree", parent)
	block(model, "TealTrunk", Vector3.new(1.8 * scale, 5 * scale, 1.8 * scale), CFrame.new(x, gy + 2.2 * scale, z) * CFrame.Angles(0, rng:NextNumber(0, 1), math.rad(3)), Data.TealTrunk, Enum.Material.Wood, true, false)
	block(model, "TealTrunk", Vector3.new(1.3 * scale, 3 * scale, 1.3 * scale), CFrame.new(x + 0.3 * scale, gy + 5.6 * scale, z) * CFrame.Angles(0, 0.5, math.rad(-7)), Data.TealTrunk, Enum.Material.Wood, false, false)
	local c = Data.TealColors
	local top = gy + 7.4 * scale
	mk(model, "Canopy", Enum.PartType.Ball, Vector3.one * (9 * scale), CFrame.new(x, top, z), c[1], Enum.Material.SmoothPlastic, false, true)
	mk(model, "Canopy", Enum.PartType.Ball, Vector3.one * (7 * scale), CFrame.new(x + 3 * scale, top - 0.8 * scale, z + 1.2 * scale), c[2], Enum.Material.SmoothPlastic, false, false)
	mk(model, "Canopy", Enum.PartType.Ball, Vector3.one * (6.5 * scale), CFrame.new(x - 2.8 * scale, top - 0.5 * scale, z - 1.5 * scale), c[3], Enum.Material.SmoothPlastic, false, false)
	mk(model, "Canopy", Enum.PartType.Ball, Vector3.one * (5.5 * scale), CFrame.new(x + 0.5 * scale, top + 2.4 * scale, z - 0.6 * scale), c[2], Enum.Material.SmoothPlastic, false, false)
end

-- A flat painted strip of ground: a thin block between two points, lying on the highest ground under it.
local function flatStrip(parent: Instance, a: Vector3, b: Vector3, width: number, color: string, lift: number)
	local delta = b - a
	local length = delta.Magnitude + 0.6
	local mid = (a + b) / 2
	local gy = math.max(ground(a.X, a.Z), ground(b.X, b.Z), ground(mid.X, mid.Z))
	local thick = Data.Ground.Thickness
	local cf = CFrame.lookAt(Vector3.new(mid.X, gy + lift + thick / 2, mid.Z), Vector3.new(b.X, gy + lift + thick / 2, b.Z))
	block(parent, "Ground", Vector3.new(width, thick, length), cf, color, Enum.Material.Sand, false, false)
end

local function flatDisc(parent: Instance, x: number, z: number, radius: number, color: string, lift: number)
	local gy = ground(x, z)
	local thick = Data.Ground.Thickness
	mk(parent, "Ground", Enum.PartType.Cylinder, Vector3.new(thick, radius * 2, radius * 2), CFrame.new(x, gy + lift + thick / 2, z) * CFrame.Angles(0, 0, math.pi / 2), color, Enum.Material.Sand, false, false)
end

local function paintPolyline(parent: Instance, rows: { { number } }, width: number, color: string, edgeColor: string)
	local g = Data.Ground
	local pts: { Vector3 } = {}
	for _, r in ipairs(rows) do
		pts[#pts + 1] = Vector3.new(r[1], 0, r[2])
	end
	for i = 1, #pts - 1 do
		flatStrip(parent, pts[i], pts[i + 1], width + 1.2, edgeColor, g.Lift)
	end
	for i = 1, #pts - 1 do
		flatStrip(parent, pts[i], pts[i + 1], width, color, g.Lift + 0.04)
	end
	for _, p in ipairs(pts) do
		flatDisc(parent, p.X, p.Z, (width + 1.2) / 2, edgeColor, g.Lift)
		flatDisc(parent, p.X, p.Z, width / 2, color, g.Lift + 0.04)
	end
end

local function buildGround(folder: Instance)
	local g = Data.Ground
	local model = newModel("Ground", folder)
	local rng = Random.new(Data.Seed + 5)
	paintPolyline(model, g.PathPoints, g.PathWidth, g.PathColor, g.PathEdgeColor)
	paintPolyline(model, g.BranchPoints, g.BranchWidth, g.PathColor, g.PathEdgeColor)
	local m = Data.MoopPoint
	flatDisc(model, m.x, m.z, g.MoopPatchRingRadius, g.MoopPatchRingColor, g.Lift + 0.02)
	flatDisc(model, m.x, m.z, g.MoopPatchRadius, g.MoopPatchColor, g.Lift + 0.06)
	-- the shuttle's scar
	paintPolyline(model, g.ScarPoints, g.ScarWidth, g.ScarColor, g.ScarEdgeColor)
	for _, clod in ipairs(g.ScarClods) do
		local gy = ground(clod[1], clod[2])
		local s = clod[3]
		block(model, "Clod", Vector3.new(s, s * 0.7, s * 1.2), CFrame.new(clod[1], gy + s * 0.25, clod[2]) * CFrame.Angles(rng:NextNumber(-0.2, 0.2), rng:NextNumber(0, 3), rng:NextNumber(-0.2, 0.2)), g.ClodColor, Enum.Material.Ground, false, false, true)
	end
	for _, f in ipairs(g.Fragments) do
		local gy = ground(f[1], f[2])
		block(model, "HullFragment", Vector3.new(g.FragmentSize[1], g.FragmentSize[2], g.FragmentSize[3]), CFrame.new(f[1], gy + 0.18, f[2]) * CFrame.Angles(rng:NextNumber(-0.15, 0.15), math.rad(f[3]), rng:NextNumber(-0.15, 0.15)), g.FragmentColor, Enum.Material.SmoothPlastic, false, false, true)
	end
end

local function buildWreckSide(folder: Instance)
	local p = Data.TornPanel
	local model = newModel("WreckDebris", folder)
	local gy = math.max(ground(p.x, p.z), ground(p.x + 2, p.z + 1.5))
	local base = CFrame.new(p.x, gy + 0.4, p.z) * CFrame.Angles(0, math.rad(p.yaw), math.rad(p.tilt))
	block(model, "TornPanel", Vector3.new(p.size[1], p.size[2], p.size[3]), base, p.color, Enum.Material.SmoothPlastic, false, true)
	block(model, "TornStripe", Vector3.new(p.size[1] * 0.9, 0.06, 0.8), base * CFrame.new(0, p.size[2] / 2 + 0.02, 0.4), p.stripeColor, Enum.Material.SmoothPlastic, false, false)
	block(model, "TornEdge", Vector3.new(1.2, p.size[2] * 0.8, 0.9), base * CFrame.new(p.size[1] / 2 - 0.4, 0.05, -p.size[3] / 2 - 0.3) * CFrame.Angles(0, 0.5, 0.15), p.edgeColor, Enum.Material.SmoothPlastic, false, false, true)
	block(model, "TornEdge", Vector3.new(0.9, p.size[2] * 0.8, 1.3), base * CFrame.new(-p.size[1] / 2 + 0.3, 0, p.size[3] / 2 + 0.4) * CFrame.Angles(0, -0.4, 0.1), p.edgeColor, Enum.Material.SmoothPlastic, false, false, true)
	for _, cable in ipairs(Data.Cables) do
		local prev: Vector3? = nil
		for _, pt in ipairs(cable) do
			local at = Vector3.new(pt[1], ground(pt[1], pt[2]) + 0.2, pt[2])
			if prev then
				link(model, "Cable", prev, at, Data.CableThickness, Data.CableColor, Enum.Material.Metal, false, true)
			end
			prev = at
		end
	end
end

local function buildPlate(folder: Instance): Vector3
	local p = Data.Plate
	local model = newModel("WreckPlate", folder)
	local gy = math.max(ground(p.x, p.z), ground(p.x, p.rockZ))
	local tilt = math.rad(p.tilt)
	local halfD = p.size[3] / 2
	local centre = Vector3.new(p.x, gy + halfD * math.sin(tilt) + p.size[2] * 0.6, p.z)
	local base = CFrame.new(centre) * CFrame.Angles(0, math.rad(p.yaw), 0) * CFrame.Angles(tilt, 0, 0)
	-- the grey rock propping the high (back) edge
	block(model, "PlateRock", Vector3.new(p.rockSize[1], p.rockSize[2], p.rockSize[3]), CFrame.new(p.x, gy + p.rockSize[2] * 0.4, p.rockZ) * CFrame.Angles(0.1, 0.3, 0.05), p.rockColor, Enum.Material.Slate, true, true)
	block(model, "PlateRock", Vector3.new(p.rockSize[1] * 0.6, p.rockSize[2] * 0.7, p.rockSize[3] * 0.9), CFrame.new(p.x + 2.2, gy + p.rockSize[2] * 0.25, p.rockZ + 0.6) * CFrame.Angles(0, 0.9, 0.1), p.rockColor2, Enum.Material.Slate, true, false)
	block(model, "Plate", Vector3.new(p.size[1], p.size[2], p.size[3]), base, p.color, Enum.Material.SmoothPlastic, false, true)
	block(model, "PlateStripe", Vector3.new(p.stripeSize[1], p.stripeSize[2], p.stripeSize[3]), base * CFrame.new(0, p.size[2] / 2 + p.stripeSize[2] / 2, 0), p.stripeColor, Enum.Material.SmoothPlastic, false, false)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			block(model, "PlateBolt", Vector3.new(p.boltSize, p.boltSize * 0.5, p.boltSize), base * CFrame.new(sx * (p.size[1] / 2 - 0.45), p.size[2] / 2 + 0.1, sz * (halfD - 0.45)), p.boltColor, Enum.Material.Metal, false, false)
		end
	end
	return centre
end

function CrashSite.Init()
	if not Flags.Round18 or Place.WorldId() ~= Data.WorldId then
		return
	end
	local world = Workspace:FindFirstChild("World")
	if not world then
		return
	end
	local existing = world:FindFirstChild("CrashSite")
	if existing then
		existing:Destroy()
	end
	partCount = 0
	local folder = Instance.new("Folder")
	folder.Name = "CrashSite"
	folder.Parent = world

	buildGround(folder)
	buildTree(folder)
	local apexA, apexB = Vector3.zero, Vector3.zero
	for i, def in ipairs(Data.Tents) do
		local apex = buildTent(folder, i, def)
		if i == 1 then
			apexA = apex
		else
			apexB = apex
		end
	end
	buildPole(folder, apexA, apexB)
	buildSupplies(folder)
	local rng = Random.new(Data.Seed + 11)
	local decor = newModel("Boulders", folder)
	for _, b in ipairs(Data.Boulders) do
		boulder(decor, b[1], b[2], b[3], b[4])
	end
	local flowers = newModel("Flowers", folder)
	for _, f in ipairs(Data.Flowers) do
		flowerClump(flowers, f[1], f[2], f[3], rng)
	end
	if (Flags :: any).Round19C == true and Flags.Round19B then
		-- Round 19C: the clover patch Moop noses out of (data/CrashSite Round19C.Clover): low three-lobed clumps around the Moop point
		local clover = Data.Round19C.Clover
		local patch = newModel("Clover", folder)
		for i, offset in ipairs(clover.Offsets) do
			local cx, cz = Data.MoopPoint.x + offset[1], Data.MoopPoint.z + offset[2]
			local gy = ground(cx, cz)
			for k = 0, 2 do
				local lobe = CFrame.new(cx, gy + clover.StemHeight, cz) * CFrame.Angles(0, k * 2.094 + i, 0) * CFrame.new(0.3, 0, 0)
				block(patch, "CloverLobe", Vector3.new(clover.Leaf[1], clover.Leaf[2], clover.Leaf[3]), lobe, clover.LobeColors[(k % #clover.LobeColors) + 1], Enum.Material.SmoothPlastic, false, false, true)
			end
		end
	end
	local plants = newModel("Plants", folder)
	for _, pl in ipairs(Data.Plants) do
		broadLeafPlant(plants, pl[1], pl[2], pl[3], rng)
	end
	for _, tt in ipairs(Data.TealTrees) do
		tealTree(folder, tt[1], tt[2], tt[3], rng)
	end
	buildWreckSide(folder)
	local anchor = buildPlate(folder)
	Workspace:SetAttribute("PeekAnchor", anchor)
	print(("[%s] CrashSite: %d parts built (Round 18)"):format(Config.WorkingTitle, partCount))
end

return CrashSite
