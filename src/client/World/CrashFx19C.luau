--!strict
-- StarterPlayerScripts.Client.World.CrashFx19C (Round 19C, Flags.Round19C): the cheap, pooled effects of the staged crash cinematic that go beyond 19B's:
-- furrow blocks pushed up along the skid path that settle into mounds, the thin smoke that lingers from the engines, nearby ground cover that shakes,
-- birds and fireflies that scatter, and the stand-in Moop for a world where none has spawned yet. Presentation only; every number is in
-- data/CrashArrival.Round19C. Everything made here is added to the caller's `props` list (CrashArrival's finish destroys it on any path), uses
-- anchored, collision-free Parts, and honours Reduced Motion (none of the motion runs: the caller does not call it) and the Particles level.
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Props = require(Shared:WaitForChild("Props"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("CrashArrival"))
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))

local CrashFx19C = {}

local cfg = Data.Round19C
local random = Random.new(1919)

local function block(parent: Instance, name: string, size: Vector3, cframe: CFrame, colorHex: string, material: Enum.Material, shadow: boolean): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = shadow
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Size = size
	part.Color = Props.Colour(colorHex)
	part.Material = material
	part.CFrame = cframe
	part.Parent = parent
	return part
end

-- Furrow blocks -------------------------------------------------------------------------

export type DirtPool = {
	folder: Folder,
	blocks: { Part },
	next: number,
	floorY: number,
}

-- A pool of dirt blocks (count scaled by the Particles level) parked out of sight until pushed.
function CrashFx19C.NewDirtPool(props: { Instance }, floorY: number): DirtPool
	local folder = Instance.new("Folder")
	folder.Name = "CrashArrivalDirt"
	folder.Parent = Workspace
	table.insert(props, folder)
	local d = cfg.Dirt
	local pool: DirtPool = { folder = folder, blocks = {}, next = 1, floorY = floorY }
	local count = math.max(Prefs.ParticleCount(d.Blocks, true), 3)
	for index = 1, count do
		local color = d.Colors[(index - 1) % #d.Colors + 1]
		local part = block(folder, "Furrow", Vector3.new(d.BlockSize.x, d.BlockSize.y, d.BlockSize.z), CFrame.new(0, -500, 0), color, Enum.Material.Ground, false)
		part.Transparency = 1
		table.insert(pool.blocks, part)
	end
	return pool
end

-- Pushes the next block up beside the track at `at` (the ship's ground point) moving along `heading`: it rises, tilts and settles to a low mound.
function CrashFx19C.PushDirt(pool: DirtPool, at: Vector3, heading: Vector3)
	if #pool.blocks == 0 then
		return
	end
	local d = cfg.Dirt
	local across = Vector3.new(-heading.Z, 0, heading.X)
	across = if across.Magnitude > 1e-3 then across.Unit else Vector3.new(0, 0, 1)
	for _, side in ipairs({ -1, 1 }) do
	local part = pool.blocks[pool.next]
	pool.next = pool.next % #pool.blocks + 1
	local spot = Vector3.new(at.X, pool.floorY, at.Z) + across * side * random:NextNumber(d.Spread * 0.55, d.Spread)
	local yaw = math.atan2(-heading.X, -heading.Z)
	local lift = random:NextNumber(d.Lift[1], d.Lift[2])
	local rest = CFrame.new(spot + Vector3.new(0, d.MoundHeight * 0.5, 0)) * CFrame.Angles(0, yaw + random:NextNumber(-0.4, 0.4), 0)
	local pushed = CFrame.new(spot + Vector3.new(0, d.BlockSize.y / 2 + lift * 0.5, 0)) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(math.rad(side * random:NextNumber(10, 24)), 0, math.rad(random:NextNumber(-12, 12)))
	part.Transparency = 0
	part.Size = Vector3.new(d.BlockSize.x, d.BlockSize.y, d.BlockSize.z)
	part.CFrame = pushed * CFrame.new(0, -d.BlockSize.y, 0)
	TweenService:Create(part, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = pushed }):Play()
	task.delay(0.16, function()
		if part.Parent then
			TweenService:Create(part, TweenInfo.new(d.Settle, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = rest, Size = Vector3.new(d.BlockSize.x * 1.15, d.MoundHeight, d.BlockSize.z * 1.15) }):Play()
		end
	end)
	end
end

-- Fades the mounds away (the caller's cleanup removes them anyway).
function CrashFx19C.FadeDirt(pool: DirtPool, seconds: number)
	for _, part in ipairs(pool.blocks) do
		if part.Parent and part.Transparency < 1 then
			TweenService:Create(part, TweenInfo.new(seconds), { Transparency = 1 }):Play()
		end
	end
end

-- Lingering engine smoke ----------------------------------------------------------------

-- A thin dark smoke column standing at `at` (the failed engine's nozzle on the grounded wreck) for cfg.Engine.LingerSeconds, then it thins out.
function CrashFx19C.LingerSmoke(props: { Instance }, at: Vector3)
	local anchor = Instance.new("Part")
	anchor.Name = "CrashArrivalLinger"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.CastShadow = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.CFrame = CFrame.new(at)
	anchor.Parent = Workspace
	table.insert(props, anchor)
	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "Linger"
	smoke.Texture = Data.Smoke.Texture
	local look = cfg.Engine.Smoke
	smoke.Color = ColorSequence.new(Props.Colour(look.Color), Props.Colour("6A6A72"))
	smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, look.LingerFrom), NumberSequenceKeypoint.new(1, look.LingerTo) })
	smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, look.LingerTransparency), NumberSequenceKeypoint.new(1, 1) })
	smoke.Lifetime = NumberRange.new(3.6, 5)
	smoke.Speed = NumberRange.new(6, 9)
	smoke.SpreadAngle = Vector2.new(12, 12)
	smoke.Rotation = NumberRange.new(0, 360)
	smoke.Acceleration = Vector3.new(0.8, 1.4, 0.3)
	smoke.EmissionDirection = Enum.NormalId.Top
	smoke.LockedToPart = false
	smoke.Rate = math.min(Prefs.ParticleRate(cfg.Engine.LingerRate), Data.ParticleCap)
	smoke.Parent = anchor
	task.delay(cfg.Engine.LingerSeconds, function()
		if smoke.Parent then
			smoke.Rate = smoke.Rate * 0.3
		end
	end)
end

-- Environmental reactions ---------------------------------------------------------------

local function isGroundCover(part: BasePart): boolean
	-- Greenish, low parts of the world's props (grass, ferns, bushes, flowers): the dressing the wing and skid would brush.
	local color = part.Color
	return part.Size.Y <= 6 and color.G > color.R * 0.95 and color.G >= color.B * 0.85 and part.Size.Magnitude < 14
end

-- Shakes ground cover within cfg.Reactions.Radius of `centre` (a quick rotate-and-return, client side only), throws birds and fireflies aloft.
-- `ignore` holds what must not move (the ship, the props, the character). Not called under Reduced Motion.
function CrashFx19C.React(props: { Instance }, centre: Vector3, ignore: { Instance })
	local r = cfg.Reactions
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.MaxParts = r.Shake.MaxParts * 4
	local moved = 0
	for _, part in ipairs(Workspace:GetPartBoundsInRadius(centre, r.Radius, params)) do
		if moved >= r.Shake.MaxParts then
			break
		end
		if part.Anchored and part.Parent ~= Workspace.Terrain and isGroundCover(part) and part:GetAttribute("MaterialId") == nil then
			moved += 1
			local home = part.CFrame
			local sign = if random:NextNumber() < 0.5 then -1 else 1
			local tilt = CFrame.Angles(math.rad(sign * r.Shake.Degrees * random:NextNumber(0.5, 1)), 0, math.rad(-sign * r.Shake.Degrees * random:NextNumber(0.4, 1)))
			local base = home * CFrame.new(0, -part.Size.Y / 2, 0)
			local pivoted = base * tilt * CFrame.new(0, part.Size.Y / 2, 0)
			task.delay(random:NextNumber(0, 0.25), function()
				if part.Parent then
					local out = TweenService:Create(part, TweenInfo.new(r.Shake.Seconds * 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { CFrame = pivoted })
					out.Completed:Once(function()
						if part.Parent then
							TweenService:Create(part, TweenInfo.new(r.Shake.Seconds * 0.7, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { CFrame = home }):Play()
						end
					end)
					out:Play()
				end
			end)
		end
	end
	local function flyer(name: string, size: number, colorHex: string, material: Enum.Material, seconds: number, rise: number, spread: number, glow: boolean)
		local part = block(Workspace, name, Vector3.one * size, CFrame.new(centre + Vector3.new(random:NextNumber(-spread, spread) * 0.5, random:NextNumber(0.5, 2), random:NextNumber(-spread, spread) * 0.5)), colorHex, material, false)
		table.insert(props, part)
		local goal = part.Position + Vector3.new(random:NextNumber(-spread, spread), rise * random:NextNumber(0.6, 1), random:NextNumber(-spread, spread))
		TweenService:Create(part, TweenInfo.new(seconds, if glow then Enum.EasingStyle.Sine else Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = goal, Transparency = 1 }):Play()
		task.delay(seconds + 0.1, function()
			if part.Parent then
				part:Destroy()
			end
		end)
	end
	for _ = 1, Prefs.ParticleCount(r.Birds.Count, false) do
		flyer("CrashBird", r.Birds.Size, r.Birds.Color, Enum.Material.SmoothPlastic, r.Birds.Seconds, r.Birds.Up, r.Birds.Out, false)
	end
	for _ = 1, Prefs.ParticleCount(r.Fireflies.Count, false) do
		flyer("CrashFirefly", r.Fireflies.Size, r.Fireflies.Color, Enum.Material.Neon, r.Fireflies.Seconds, 6, 10, true)
	end
end


-- Leaf blocks that fall from the trees near the skid, a snapped branch, and a ring of upturned soil around the touchdown.
function CrashFx19C.Leaves(props: { Instance }, centre: Vector3)
	local l = cfg.Reactions.Leaves
	for _ = 1, Prefs.ParticleCount(l.Count, false) do
		local side = random:NextNumber(l.Size[1], l.Size[2])
		local from = centre + Vector3.new(random:NextNumber(-9, 9), random:NextNumber(l.Height[1], l.Height[2]), random:NextNumber(-9, 9))
		local part = block(Workspace, "CrashLeaf", Vector3.new(side, side * 0.4, side), CFrame.new(from) * CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0), l.Colors[random:NextInteger(1, #l.Colors)], Enum.Material.SmoothPlastic, false)
		table.insert(props, part)
		local goal = CFrame.new(Vector3.new(from.X + random:NextNumber(-3, 3), centre.Y + 0.2, from.Z + random:NextNumber(-3, 3))) * CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), random:NextNumber(0, 6))
		local fall = TweenService:Create(part, TweenInfo.new(l.Seconds * random:NextNumber(0.8, 1.2), Enum.EasingStyle.Sine, Enum.EasingDirection.In), { CFrame = goal })
		fall:Play()
	end
end

function CrashFx19C.SnapBranch(props: { Instance }, at: Vector3, ground: number)
	local snap = cfg.Reactions.Snap
	local piece = block(Workspace, "CrashSnappedBranch", Vector3.new(snap.Thickness, snap.Thickness, snap.Length), CFrame.new(at) * CFrame.Angles(0, random:NextNumber(0, 6), 0), snap.Color, Enum.Material.Wood, false)
	table.insert(props, piece)
	local goal = CFrame.new(at.X + random:NextNumber(-2, 2), ground + snap.Thickness / 2, at.Z + random:NextNumber(-2, 2)) * CFrame.Angles(random:NextNumber(-0.3, 0.3), random:NextNumber(0, 6), random:NextNumber(-0.3, 0.3))
	TweenService:Create(piece, TweenInfo.new(snap.Seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = goal }):Play()
end

-- The upturned soil ring: blocks around `centre` pushed up and tilted outward; `still` builds the settled ring with no motion (Reduced Motion).
function CrashFx19C.SoilRing(props: { Instance }, centre: Vector3, ground: number, still: boolean)
	local r = cfg.Reactions.SoilRing
	local count = math.max(Prefs.ParticleCount(r.Count, true), 4)
	for index = 1, count do
		local angle = (index / count) * math.pi * 2 + random:NextNumber(-0.15, 0.15)
		local at = Vector3.new(centre.X + math.cos(angle) * r.Radius, ground, centre.Z + math.sin(angle) * r.Radius)
		local color = r.Colors[(index - 1) % #r.Colors + 1]
		local size = Vector3.new(r.Size.x, r.Size.y, r.Size.z)
		local tilt = CFrame.Angles(0, -angle, 0) * CFrame.Angles(0, 0, math.rad(random:NextNumber(12, 28)))
		local up = CFrame.new(at + Vector3.new(0, r.Lift * 0.5, 0)) * tilt
		local part = block(Workspace, "CrashSoil", size, if still then up else CFrame.new(at - Vector3.new(0, r.Size.y, 0)) * tilt, color, Enum.Material.Ground, false)
		table.insert(props, part)
		if not still then
			TweenService:Create(part, TweenInfo.new(r.Seconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { CFrame = up }):Play()
		end
	end
end

-- Stand-in Moop -------------------------------------------------------------------------

export type StandIn = { model: Model, home: CFrame, hidden: CFrame }

-- A small green Mossbop-like blob (body, belly, two eyes) standing at `ground`, facing `toward`, built when no real Moop has spawned yet. It is
-- hidden behind the clover (pushed `Peek.Hide` away from the camera and sunk) until `Peek`.
function CrashFx19C.BuildStandIn(props: { Instance }, ground: Vector3, toward: Vector3): StandIn
	local s = cfg.Moop.StandIn
	local model = Instance.new("Model")
	model.Name = "CrashArrivalMoop"
	local face = Vector3.new(toward.X - ground.X, 0, toward.Z - ground.Z)
	face = if face.Magnitude > 1e-3 then face.Unit else Vector3.new(0, 0, 1)
	local home = CFrame.lookAt(ground + Vector3.new(0, s.Size.y / 2, 0), ground + Vector3.new(0, s.Size.y / 2, 0) + face)
	local body = Instance.new("Part")
	body.Name = "Body"
	body.Shape = Enum.PartType.Ball
	body.Size = Vector3.new(s.Size.x, s.Size.y, s.Size.z)
	body.Color = Props.Colour(s.Color)
	body.Material = Enum.Material.SmoothPlastic
	body.Anchored = true
	body.CanCollide = false
	body.CanQuery = false
	body.CanTouch = false
	body.CFrame = home
	body.Parent = model
	model.PrimaryPart = body
	local function bit(name: string, size: Vector3, offset: CFrame, color: string, shape: Enum.PartType)
		local part = block(model, name, size, home * offset, color, Enum.Material.SmoothPlastic, false)
		part.Shape = shape
	end
	bit("Belly", Vector3.new(s.Size.x * 0.6, s.Size.y * 0.5, 0.5), CFrame.new(0, -s.Size.y * 0.15, -s.Size.z * 0.42), s.Belly, Enum.PartType.Ball)
	bit("EyeL", Vector3.new(0.42, 0.55, 0.3), CFrame.new(-s.Size.x * 0.22, s.Size.y * 0.15, -s.Size.z * 0.46), s.Eye, Enum.PartType.Ball)
	bit("EyeR", Vector3.new(0.42, 0.55, 0.3), CFrame.new(s.Size.x * 0.22, s.Size.y * 0.15, -s.Size.z * 0.46), s.Eye, Enum.PartType.Ball)
	model.Parent = Workspace
	table.insert(props, model)
	local hidden = home * CFrame.new(0, -s.Size.y * 0.35, cfg.Moop.Peek.Hide)
	model:PivotTo(hidden)
	return { model = model, home = home, hidden = hidden }
end

-- The stand-in's pose `progress` (0..1) through the hold: hidden, then peeking out, then stepping out a few studs toward the camera.
function CrashFx19C.PoseStandIn(standIn: StandIn, progress: number)
	local m = cfg.Moop
	local function ease(u: number): number
		local k = math.clamp(u, 0, 1)
		return k * k * (3 - 2 * k)
	end
	local peek = ease((progress - m.Peek.At) / m.Peek.Seconds)
	local step = ease((progress - m.StepOut.At) / m.StepOut.Seconds)
	local pose = standIn.hidden:Lerp(standIn.home, peek)
	standIn.model:PivotTo(pose * CFrame.new(0, 0, -m.StepOut.Studs * step))
end

return CrashFx19C
