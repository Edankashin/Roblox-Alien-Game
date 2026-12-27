--!strict
-- StarterPlayerScripts.Client.World.CrashArrival: Round 18's first-visit crash arrival (reference D1 into D2). Only used behind
-- Flags.Round18, in the tutorial world, for a profile that has not seen Arrival_1 (init.client decides). A small shuttle (a few
-- Parts, built here) falls on an arc across the meadow trailing smoke and sparks, hits the wreck's spot (flash, dust, shake), the
-- screen dips to white and the camera is the usual third-person seat behind the player with the real wreck (World/CampRenderer's
-- ship) ahead. Controls come back at the cut; nothing forces the camera afterwards.
--   * Skip: the visible Skip button (UI/CinematicBars, bottom right), or a fresh press of E, Space, Enter, ButtonA or ButtonB.
--   * Reduced Motion: no flight; a calm fade from white straight into the D2 seat.
--   * One cleanup (`finish`), guarded against double calls, restores the camera type, subject and field of view, the controls,
--     the gamepad selection and the letterbox/Skip, removes the prop and fires Ended. It runs on completion, on Skip, when the
--     character dies or is removed, when the player leaves and when another camera claim cancels it (a catch).
--   * The signal the HUD listens to: `CrashArrival.Ended` (an RBXScriptSignal, fires once per run with `skipped: boolean`) and
--     `CrashArrival.HasEnded()` (true once any run has ended this session, for a listener that connects late).
-- Pure maths: Shared/CinematicMath (CrashPhase, Bezier, FallProgress); numbers: Shared/data/CrashArrival.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Props = require(Shared:WaitForChild("Props"))
local Theme = require(Shared:WaitForChild("Theme"))
local CinematicMath = require(Shared:WaitForChild("CinematicMath"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("CrashArrival"))
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))
local CinematicBars = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("CinematicBars"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Builder = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Builder"))
local WreckShip = require(script.Parent:WaitForChild("WreckShip"))
local CameraDirector = require(script.Parent:WaitForChild("CameraDirector"))
local CampRenderer = require(script.Parent:WaitForChild("CampRenderer"))
local WildRenderer = require(script.Parent:WaitForChild("WildRenderer"))
local TutorialData = require(Shared:WaitForChild("data"):WaitForChild("Tutorial"))

local CrashArrival = {}

local localPlayer = Players.LocalPlayer
local random = Random.new()
local endedEvent = Instance.new("BindableEvent")
CrashArrival.Ended = endedEvent.Event :: RBXScriptSignal
local hasEnded = false
local activeFinish: ((skipped: boolean) -> ())? = nil
local SKIP_ACTION = "CrashArrivalSkip"
local skipBinding = 0 -- which run owns the sunk skip keys (a later run keeps its own binding when an earlier guard window ends)

function CrashArrival.HasEnded(): boolean
	return hasEnded
end

function CrashArrival.IsPlaying(): boolean
	return activeFinish ~= nil
end

local function vec(o: { x: number, y: number, z: number }): Vector3
	return Vector3.new(o.x, o.y, o.z)
end

local function toTable(v: Vector3): CinematicMath.Vec
	return { x = v.X, y = v.Y, z = v.Z }
end

local function root(): BasePart?
	local character = localPlayer.Character
	local found = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if found and found:IsA("BasePart") then
		return found
	end
	return nil
end

local function humanoid(): Humanoid?
	local character = localPlayer.Character
	local found = if character then character:FindFirstChildOfClass("Humanoid") else nil
	return found
end

-- The player's movement controls (Roblox's PlayerModule), or nil; every use is pcall-guarded.
local function playerControls(): any?
	local scripts = localPlayer:FindFirstChild("PlayerScripts")
	local module = if scripts then scripts:FindFirstChild("PlayerModule") else nil
	if not module then
		return nil
	end
	local ok, result = pcall(function()
		return (require(module :: ModuleScript) :: any):GetControls()
	end)
	return if ok then result else nil
end

-- The prop -----------------------------------------------------------------------

local function newPart(model: Model, name: string, shape: Enum.PartType, size: Vector3, colorHex: string, offset: CFrame, material: Enum.Material?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	part.Size = size
	part.Color = Props.Colour(colorHex)
	part.Material = material or Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CFrame = offset
	part.Parent = model
	return part
end

-- The falling shuttle, nose toward -Z, centred on its Hull, about Data.LengthStuds long. Returns the model and the tail attachments.
local function buildShuttle(): Model
	local c, p = Data.Colors, Data.Parts
	local model = Instance.new("Model")
	model.Name = "CrashArrivalShuttle"
	local hull = newPart(model, "Hull", Enum.PartType.Block, vec(p.Hull), c.Hull, CFrame.new(), Enum.Material.Metal)
	model.PrimaryPart = hull
	local noseZ = -(p.Hull.z + p.Nose.z) / 2 + 1
	newPart(model, "Nose", Enum.PartType.Block, vec(p.Nose), c.Hull, CFrame.new(0, -0.3, noseZ), Enum.Material.Metal)
	newPart(model, "Canopy", Enum.PartType.Block, vec(p.Canopy), c.Canopy, CFrame.new(0, p.Hull.y / 2 + 0.2, -p.Hull.z / 4), Enum.Material.Glass)
	newPart(model, "Stripe", Enum.PartType.Block, vec(p.Stripe), c.Stripe, CFrame.new(0, -p.Hull.y / 4, 0.4))
	local tailZ = p.Hull.z / 2 + p.Engine.z / 2 - 0.3
	local ring = newPart(model, "EngineRing", Enum.PartType.Cylinder, vec(p.Engine), c.EngineRing, CFrame.new(0, 0, tailZ) * CFrame.Angles(0, math.rad(90), 0), Enum.Material.Neon)
	for _, side in ipairs({ -1, 1 }) do
		newPart(model, "Fin", Enum.PartType.Block, vec(p.Fin), c.Hull, CFrame.new(side * (p.Hull.x / 2 + 0.2), p.Hull.y / 4, p.Hull.z / 3) * CFrame.Angles(0, 0, math.rad(side * 14)), Enum.Material.Metal)
	end
	newPart(model, "Scorch", Enum.PartType.Block, Vector3.new(p.Hull.x + 0.2, p.Hull.y * 0.5, 3.5), c.Scorch, CFrame.new(0, 0, p.Hull.z / 2 - 1.8))

	local tail = Instance.new("Attachment")
	tail.Name = "Tail"
	tail.Position = Vector3.new(0, 0, tailZ + p.Engine.z / 2)
	tail.Parent = hull
	local flame = Instance.new("PointLight")
	flame.Color = Props.Colour(c.EngineRing)
	flame.Range = Data.Light.Range
	flame.Brightness = Data.Light.Brightness
	flame.Parent = ring

	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "Smoke"
	smoke.Texture = Data.Smoke.Texture
	smoke.Color = ColorSequence.new(Props.Colour(c.Smoke))
	smoke.Rate = Prefs.ParticleRate(Data.Smoke.Rate)
	smoke.Lifetime = NumberRange.new(Data.Smoke.Lifetime * 0.8, Data.Smoke.Lifetime)
	smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, Data.Smoke.SizeFrom), NumberSequenceKeypoint.new(1, Data.Smoke.SizeTo) })
	smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, Data.Smoke.Transparency), NumberSequenceKeypoint.new(1, 1) })
	smoke.Speed = NumberRange.new(Data.Smoke.Speed)
	smoke.SpreadAngle = Vector2.new(25, 25)
	smoke.Rotation = NumberRange.new(0, 360)
	smoke.LockedToPart = false -- the trail stays where the shuttle was
	smoke.Parent = tail
	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "Sparks"
	sparks.Texture = Data.Sparks.Texture
	sparks.Color = ColorSequence.new(Props.Colour(c.Spark))
	sparks.LightEmission = 1
	sparks.Rate = Prefs.ParticleRate(Data.Sparks.Rate)
	sparks.Lifetime = NumberRange.new(Data.Sparks.Lifetime)
	sparks.Speed = NumberRange.new(Data.Sparks.Speed * 0.5, Data.Sparks.Speed)
	sparks.Size = NumberSequence.new(Data.Sparks.Size)
	sparks.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	sparks.SpreadAngle = Vector2.new(40, 40)
	sparks.LockedToPart = false
	sparks.Parent = tail

	return model
end

-- A burst of dust and a white flash at the wreck's spot (only the flash is tracked for cleanup: the smoulder clears itself), then a slow smoulder that bridges to the wreck's own smoke.
local function impactEffects(at: Vector3): { Instance }
	local made: { Instance } = {}
	local c = Data.Colors
	local anchor = Instance.new("Part")
	anchor.Name = "CrashArrivalImpact"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.CFrame = CFrame.new(at)
	anchor.Parent = Workspace

	local dust = Instance.new("ParticleEmitter")
	dust.Texture = Data.Dust.Texture
	dust.Color = ColorSequence.new(Props.Colour(c.Dust))
	dust.Rate = 0
	dust.Lifetime = NumberRange.new(Data.Dust.Lifetime * 0.6, Data.Dust.Lifetime)
	dust.Speed = NumberRange.new(Data.Dust.Speed * 0.4, Data.Dust.Speed)
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, Data.Dust.SizeFrom), NumberSequenceKeypoint.new(1, Data.Dust.SizeTo) })
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	dust.Acceleration = Vector3.new(0, 4, 0)
	dust.Parent = anchor
	dust:Emit(math.min(Prefs.ParticleCount(Data.Dust.Count, true), Data.ParticleCap))

	local smoulder = Instance.new("ParticleEmitter")
	smoulder.Texture = Data.Smoke.Texture
	smoulder.Color = ColorSequence.new(Props.Colour(c.Smoke))
	smoulder.Rate = Prefs.ParticleRate(Data.Smoulder.Rate)
	smoulder.Lifetime = NumberRange.new(Data.Smoulder.Lifetime)
	smoulder.Speed = NumberRange.new(Data.Smoke.Speed, Data.Smoke.Speed * 2)
	smoulder.SpreadAngle = Vector2.new(15, 15)
	smoulder.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, Data.Smoulder.SizeFrom), NumberSequenceKeypoint.new(1, Data.Smoulder.SizeTo) })
	smoulder.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, Data.Smoke.Transparency), NumberSequenceKeypoint.new(1, 1) })
	smoulder.EmissionDirection = Enum.NormalId.Top
	smoulder.Parent = anchor
	anchor.CFrame = CFrame.new(at + Vector3.new(0, Data.Smoulder.HeightStuds, 0))
	task.delay(Data.Smoulder.Seconds, function()
		smoulder.Enabled = false
		task.delay(Data.Smoulder.Lifetime, function()
			anchor:Destroy()
		end)
	end)

	if Prefs.Flashes() then
		local flash = Instance.new("Part")
		flash.Name = "CrashArrivalFlash"
		flash.Shape = Enum.PartType.Ball
		flash.Anchored = true
		flash.CanCollide = false
		flash.CanQuery = false
		flash.CanTouch = false
		flash.CastShadow = false
		flash.Material = Enum.Material.Neon
		flash.Color = Props.Colour(c.Flash)
		flash.Size = Vector3.one * Data.Flash.StartSize
		flash.Transparency = Data.Flash.Transparency
		flash.CFrame = CFrame.new(at + Vector3.new(0, 2, 0))
		flash.Parent = Workspace
		table.insert(made, flash)
		local tween = TweenService:Create(flash, TweenInfo.new(Data.Flash.Seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.one * Data.Flash.EndSize,
			Transparency = 1,
		})
		tween:Play()
		task.delay(Data.Flash.Seconds, function()
			flash:Destroy()
		end)
	end
	return made
end

-- The white dip -----------------------------------------------------------------------

local function buildWhite(): (ScreenGui, Frame)
	local gui = Instance.new("ScreenGui")
	gui.Name = "CrashArrivalWhite"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = Data.FlashGuiOrder
	gui.Parent = localPlayer:WaitForChild("PlayerGui")
	local frame = Instance.new("Frame")
	frame.Name = "White"
	frame.BackgroundColor3 = Theme.Colors.White
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Active = false
	frame.Size = UDim2.fromScale(1, 1)
	frame.Parent = gui
	return gui, frame
end

-- Whether the loading screen is still up (src/first); the moment starts once it has gone.
local function loadingUp(): boolean
	local playerGui = localPlayer:FindFirstChild("PlayerGui")
	return playerGui ~= nil and playerGui:FindFirstChild("LoadingScreen") ~= nil
end

-- The yellow spawn pad has no use for a player (O01): hide it for this client. Collision stays, so the spawn still works.
local function hideSpawnPad()
	if not Data.HideSpawnPad then
		return
	end
	task.spawn(function()
		local world = Workspace:WaitForChild("World", Data.SpawnPadWaitSeconds)
		local pad = if world then world:WaitForChild(Data.SpawnPadName, Data.SpawnPadWaitSeconds) else nil
		if pad and pad:IsA("BasePart") then
			pad.Transparency = 1
			for _, child in ipairs(pad:GetChildren()) do
				if child:IsA("Decal") or child:IsA("Texture") then
					child.Transparency = 1
				end
			end
		end
	end)
end

CrashArrival.HideSpawnPad = hideSpawnPad

-- Round 19B: the staged sequence ---------------------------------------------------------

type StagedContext = {
	camera: Camera,
	wreck: Vector3,
	startFov: number,
	props: { Instance }, -- everything made here goes in; the caller's finish destroys it on any path
	isEnded: () -> boolean,
}

local function particleRate(rate: number): number
	return math.min(Prefs.ParticleRate(rate), Data.ParticleCap)
end

local function emitter(parent: Instance, name: string, texture: string, colorHex: string, rate: number, enabled: boolean): ParticleEmitter
	local made = Instance.new("ParticleEmitter")
	made.Name = name
	made.Texture = texture
	made.Color = ColorSequence.new(Props.Colour(colorHex))
	made.Rate = particleRate(rate)
	made.Enabled = enabled
	made.LockedToPart = false
	made.Parent = parent
	return made
end

local function buildCaption(): (ScreenGui, TextLabel)
	local cfg = Data.Round19B.Caption
	local gui = Builder.screen("CrashArrivalCaption", cfg.GuiOrder)
	local label = Builder.label({
		parent = gui,
		name = "Caption",
		text = "",
		textSize = cfg.TextSize,
		position = UDim2.fromScale(cfg.Position.x, cfg.Position.y),
		size = UDim2.fromScale(cfg.Size.x, cfg.Size.y),
		anchor = Vector2.new(0.5, 0.5),
	})
	return gui, label
end

local function toVector(v: CinematicMath.Vec): Vector3
	return Vector3.new(v.x, v.y, v.z)
end

local function poseToCFrame(pose: CinematicMath.Pose): CFrame
	return CFrame.lookAt(toVector(pose.eye), toVector(pose.focus))
end

-- An invisible, anchored, collision-free part (an effect anchor, or the base of a prop).
local function ghost(name: string, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.one
	part.Parent = parent
	return part
end

-- A solid prop block: anchored, no collision, no query.
local function chunk(name: string, parent: Instance, size: Vector3, cframe: CFrame, colorHex: string, material: Enum.Material, shadow: boolean): Part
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

-- A burst of dust at `at`, bounded by the particle level; the anchor is tracked for cleanup and clears itself.
local function dustPuff(props: { Instance }, at: Vector3, count: number)
	local anchor = ghost("CrashArrivalDust", Workspace)
	anchor.CFrame = CFrame.new(at)
	table.insert(props, anchor)
	local dust = emitter(anchor, "Dust", Data.Dust.Texture, Data.Colors.Dust, 0, false)
	dust.Lifetime = NumberRange.new(Data.Dust.Lifetime * 0.6, Data.Dust.Lifetime)
	dust.Speed = NumberRange.new(Data.Dust.Speed * 0.2, Data.Dust.Speed * 0.5)
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, Data.Dust.SizeFrom), NumberSequenceKeypoint.new(1, Data.Dust.SizeTo) })
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) })
	dust.Acceleration = Vector3.new(0, 3, 0)
	dust:Emit(math.min(Prefs.ParticleCount(count, false), Data.ParticleCap))
	task.delay(Data.Dust.Lifetime + 0.3, function()
		if anchor.Parent then
			anchor:Destroy()
		end
	end)
end

-- The first Wreck Plate collectible's resting place: the nearest live node of the plate material to the wreck (the replicated instance,
-- whose position only the server decided), else the tutorial's first plate point, else a spot beside the wreck. Ground height by ray.
local function plateTarget(wreck: Vector3, floorY: number, ignore: { Instance }): Vector3
	local cfg = Data.Round19B
	local world = Workspace:FindFirstChild("World")
	local folder = if world then world:FindFirstChild(cfg.Plate.NodeFolder) else nil
	local flat: Vector3? = nil
	local node: Instance? = nil
	if folder then
		local best = math.huge
		for _, child in ipairs(folder:GetChildren()) do
			if child:IsA("BasePart") and child:GetAttribute("MaterialId") == cfg.Plate.Material and child:GetAttribute("Available") ~= false then
				local distance = (child.Position - wreck).Magnitude
				if distance < best then
					best = distance
					flat = child.Position
					node = child
				end
			end
		end
	end
	if not flat then
		local point = TutorialData.PlatePoints[cfg.Plate.TutorialPoint]
		if point then
			flat = Vector3.new(point.x, wreck.Y, point.z)
		end
	end
	if not flat then
		return Vector3.new(wreck.X + cfg.Plate.FallbackLocal.x, floorY, wreck.Z + cfg.Plate.FallbackLocal.z)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local filter = table.clone(ignore)
	if node then
		table.insert(filter, node)
	end
	local character = localPlayer.Character
	if character then
		table.insert(filter, character)
	end
	params.FilterDescendantsInstances = filter
	local hit = Workspace:Raycast(flat + Vector3.new(0, cfg.GroundRayUp, 0), Vector3.new(0, -(cfg.GroundRayUp + cfg.GroundRayDown), 0), params)
	return Vector3.new(flat.X, if hit then hit.Position.Y else floorY, flat.Z)
end

local function groundAt(at: Vector3, fallback: number, ignore: { Instance }): number
	local cfg = Data.Round19B
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local filter = table.clone(ignore)
	local character = localPlayer.Character
	if character then
		table.insert(filter, character)
	end
	params.FilterDescendantsInstances = filter
	local hit = Workspace:Raycast(at + Vector3.new(0, cfg.GroundRayUp, 0), Vector3.new(0, -(cfg.GroundRayUp + cfg.GroundRayDown), 0), params)
	return if hit then hit.Position.Y else fallback
end

-- The small blossom tree the wing brushes: a trunk from the ground, a branch to the wing tip, pink cubes around the tip. Returns the
-- function that makes the branch dip where it is struck. Everything is tracked in `props`.
local function buildBranch(props: { Instance }, tip: Vector3, outward: Vector3, ground: number): () -> ()
	local b = Data.Round19B.Branch
	local model = Instance.new("Model")
	model.Name = "CrashArrivalBranch"
	table.insert(props, model)
	local top = tip + outward * b.TrunkOut
	local bottom = math.min(ground, top.Y - 4)
	local height = top.Y + 1.5 - bottom
	chunk("Trunk", model, Vector3.new(b.TrunkSize.x, height, b.TrunkSize.z), CFrame.new(top.X, bottom + height / 2, top.Z), b.TrunkColor, Enum.Material.Wood, true)
	local pivot = CFrame.new(top)
	local moving: { { part: Part, rel: CFrame } } = {}
	local length = (top - tip).Magnitude
	local arm = chunk("Branch", model, Vector3.new(b.BranchSize, b.BranchSize, length), CFrame.lookAt((top + tip) / 2, tip), b.TrunkColor, Enum.Material.Wood, true)
	table.insert(moving, { part = arm, rel = pivot:Inverse() * arm.CFrame })
	local rng = Random.new(Data.Round19B.Branch.BlossomCount)
	for index = 1, b.BlossomCount do
		local along = if index % 3 == 0 then rng:NextNumber(0.25, 0.7) else rng:NextNumber(0.85, 1)
		local centre = top:Lerp(tip, along)
		local jitter = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-0.6, 1), rng:NextNumber(-1, 1)) * b.BlossomSpread
		local side = rng:NextNumber(b.BlossomSize[1], b.BlossomSize[2])
		local colorHex = b.BlossomColors[rng:NextInteger(1, #b.BlossomColors)]
		local cube = chunk("Blossom", model, Vector3.new(side, side, side), CFrame.new(centre + jitter) * CFrame.Angles(rng:NextNumber(0, 1), rng:NextNumber(0, 1), rng:NextNumber(0, 1)), colorHex, Enum.Material.SmoothPlastic, false)
		table.insert(moving, { part = cube, rel = pivot:Inverse() * cube.CFrame })
	end
	model.Parent = Workspace
	local axis = outward:Cross(Vector3.yAxis)
	return function()
		if axis.Magnitude < 1e-3 then
			return
		end
		local driver = Instance.new("NumberValue")
		driver.Changed:Connect(function(value: number)
			local turn = pivot * CFrame.fromAxisAngle(axis.Unit, math.rad(b.SnapDegrees) * math.sin(value * math.pi))
			for _, item in ipairs(moving) do
				if item.part.Parent then
					item.part.CFrame = turn * item.rel
				end
			end
		end)
		local tween = TweenService:Create(driver, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Value = 1 })
		tween.Completed:Once(function()
			driver:Destroy()
		end)
		tween:Play()
	end
end

-- Where the seat view the player's camera hands back on is (behind the character, looking ahead); nil without a character.
local function seatView(): CinematicMath.Pose?
	local at = root()
	if not at then
		return nil
	end
	local look = at.CFrame.LookVector
	local back = Vector3.new(-look.X, 0, -look.Z)
	back = if back.Magnitude > 1e-3 then back.Unit else Vector3.new(0, 0, 1)
	local seat = at.Position + back * Data.SeatBehind + Vector3.new(0, Data.SeatAbove, 0)
	local focus = at.Position + look * Data.SeatLookAhead + Vector3.new(0, Data.SeatLookUp, 0)
	return { eye = toTable(seat), focus = toTable(focus) }
end

-- Reduced Motion (Flags.Round19B): one stable shot of the wreck already standing on the ground, no motion, shake or flash.
local function playReduced(ctx: StagedContext): string?
	local cfg = Data.Round19B
	local camera = ctx.camera
	local hullFrame = CampRenderer.WreckHull()
	local rest = if hullFrame then (hullFrame * CFrame.new(vec(cfg.PivotLocal))).Position else ctx.wreck
	local captionGui, caption = buildCaption()
	table.insert(ctx.props, captionGui)
	caption.Text = (Strings :: any)[cfg.Captions.hold]
	local wide = cfg.WideCamera
	local pose = CinematicMath.WideCamera(toTable(rest), toTable(rest), 0, wide)
	camera.FieldOfView = cfg.Reduced.Fov
	camera.CFrame = poseToCFrame(pose)
	local started = os.clock()
	while not ctx.isEnded() and os.clock() - started < cfg.Reduced.Seconds do
		RunService.RenderStepped:Wait()
	end
	return nil
end

-- Runs the four shots. Returns when the moment is over (or ended early); the caller finishes. Errors are the caller's to catch.
local function playStaged(ctx: StagedContext): string?
	local cfg = Data.Round19B
	local camera = ctx.camera
	local timeline: CinematicMath.StagedTimeline = cfg.Timeline
	local total = CinematicMath.StagedTotal(timeline)
	local pivotLocal = vec(cfg.PivotLocal)
	local colors = Data.Colors

	-- The one ship: the data/WreckShip pieces at the wreck's own stage, handed to the grounded wreck at its exact frame.
	local hullFrame, wreckStage = CampRenderer.WreckHull()
	local finalPivot = if hullFrame then hullFrame * CFrame.new(pivotLocal) else CFrame.new(ctx.wreck + pivotLocal + Vector3.new(0, 0.2, 0))
	local rest = finalPivot.Position
	local floorY = if hullFrame then hullFrame.Position.Y else rest.Y - pivotLocal.Y
	local path: CinematicMath.StagedPath = {
		Start = toTable(rest + vec(cfg.Path.Start)),
		ChaseEnd = toTable(rest + vec(cfg.Path.ChaseEnd)),
		BrushEnd = toTable(rest + vec(cfg.Path.BrushEnd)),
		Rest = toTable(rest),
		FinalHeading = cfg.Path.FinalHeading,
	}
	local ship = WreckShip.BuildFlightModel(wreckStage or cfg.StageShown, pivotLocal)
	table.insert(ctx.props, ship)

	local function poseAt(elapsed: number): CFrame
		local at = CinematicMath.StagedShipPosition(elapsed, timeline, path)
		local heading = CinematicMath.StagedShipHeading(elapsed, timeline, path)
		local position = toVector(at)
		local roll = CinematicMath.StagedShipRoll(elapsed, timeline, cfg.Bank)
		local flying = CFrame.lookAt(position, position + toVector(heading)) * CFrame.Angles(0, 0, math.rad(roll)) * CFrame.Angles(0, math.rad(cfg.NoseYawDegrees), 0)
		local settle = CinematicMath.StagedSettle(elapsed, timeline)
		if settle <= 0 then
			return flying
		end
		return CFrame.new(position) * flying.Rotation:Lerp(finalPivot.Rotation, settle)
	end

	-- Effect anchors that follow the ship but do not belong to it, so nothing vanishes when the flight model is handed over.
	local tailOffsets: { CFrame } = {}
	local exhausts: { ParticleEmitter } = {}
	local tailAnchors: { Part } = {}
	for index, tailLocal in ipairs(cfg.Tails) do
		tailOffsets[index] = CFrame.new(vec(tailLocal) - pivotLocal) * CFrame.Angles(0, 0, math.rad(-90))
		local anchor = ghost("CrashArrivalTail" .. index, Workspace)
		table.insert(ctx.props, anchor)
		tailAnchors[index] = anchor
		local exhaust = emitter(anchor, "Exhaust", Data.Sparks.Texture, cfg.Exhaust.Color, cfg.Exhaust.Rate, true)
		exhaust.LightEmission = 1
		exhaust.Lifetime = NumberRange.new(cfg.Exhaust.Lifetime)
		exhaust.Speed = NumberRange.new(cfg.Exhaust.Speed * 0.6, cfg.Exhaust.Speed)
		exhaust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, cfg.Exhaust.SizeFrom), NumberSequenceKeypoint.new(1, cfg.Exhaust.SizeTo) })
		exhaust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
		exhaust.SpreadAngle = Vector2.new(6, 6)
		exhaust.EmissionDirection = Enum.NormalId.Top
		exhausts[index] = exhaust
	end
	local failing = cfg.FailingTail
	local trail = emitter(tailAnchors[failing], "TrailSmoke", Data.Smoke.Texture, cfg.TrailSmoke.Color, cfg.TrailSmoke.Rate, false)
	trail.Lifetime = NumberRange.new(cfg.TrailSmoke.Lifetime * 0.8, cfg.TrailSmoke.Lifetime)
	trail.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, cfg.TrailSmoke.SizeFrom), NumberSequenceKeypoint.new(1, cfg.TrailSmoke.SizeTo) })
	trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	trail.Speed = NumberRange.new(Data.Smoke.Speed)
	trail.SpreadAngle = Vector2.new(20, 20)
	trail.Rotation = NumberRange.new(0, 360)
	trail.EmissionDirection = Enum.NormalId.Top
	local failSparks = emitter(tailAnchors[failing], "FailSparks", Data.Sparks.Texture, colors.Spark, 0, false)
	failSparks.LightEmission = 1
	failSparks.Lifetime = NumberRange.new(Data.Sparks.Lifetime)
	failSparks.Speed = NumberRange.new(Data.Sparks.Speed * 0.5, Data.Sparks.Speed)
	failSparks.Size = NumberSequence.new(Data.Sparks.Size)
	failSparks.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	failSparks.SpreadAngle = Vector2.new(40, 40)

	local wingOffset = CFrame.new(vec(cfg.WingTipLocal) - pivotLocal)
	local wingAnchor = ghost("CrashArrivalWing", Workspace)
	table.insert(ctx.props, wingAnchor)
	local petalColors = cfg.Petals.Colors
	local petals = emitter(wingAnchor, "Petals", Data.Sparks.Texture, petalColors[1], 0, false)
	petals.Color = ColorSequence.new(Props.Colour(petalColors[1]), Props.Colour(petalColors[2]))
	petals.Lifetime = NumberRange.new(cfg.Petals.Lifetime * 0.6, cfg.Petals.Lifetime)
	petals.Speed = NumberRange.new(cfg.Petals.Speed * 0.4, cfg.Petals.Speed)
	petals.SpreadAngle = Vector2.new(180, 180)
	petals.Size = NumberSequence.new(cfg.Petals.Size)
	petals.Rotation = NumberRange.new(0, 360)
	petals.RotSpeed = NumberRange.new(-120, 120)
	petals.Acceleration = Vector3.new(0, cfg.Petals.Gravity, 0)
	petals.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.1), NumberSequenceKeypoint.new(1, 1) })
	local wingSparks = emitter(wingAnchor, "WingSparks", Data.Sparks.Texture, colors.Spark, 0, false)
	wingSparks.LightEmission = 1
	wingSparks.Lifetime = NumberRange.new(Data.Sparks.Lifetime)
	wingSparks.Speed = NumberRange.new(Data.Sparks.Speed * 0.4, Data.Sparks.Speed * 0.9)
	wingSparks.Size = NumberSequence.new(Data.Sparks.Size)
	wingSparks.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	wingSparks.SpreadAngle = Vector2.new(60, 60)

	local bellyAnchor = ghost("CrashArrivalBelly", Workspace)
	table.insert(ctx.props, bellyAnchor)
	local bellyOffset = CFrame.new(Vector3.new(1.5, 1, 0) - pivotLocal)
	local dirt = emitter(bellyAnchor, "Dirt", Data.Smoke.Texture, cfg.Dirt.Color, cfg.Dirt.Rate, false)
	dirt.Lifetime = NumberRange.new(cfg.Dirt.Lifetime * 0.6, cfg.Dirt.Lifetime)
	dirt.Speed = NumberRange.new(cfg.Dirt.Speed * 0.5, cfg.Dirt.Speed)
	dirt.SpreadAngle = Vector2.new(cfg.Dirt.Spread, cfg.Dirt.Spread)
	dirt.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, cfg.Dirt.SizeFrom), NumberSequenceKeypoint.new(1, cfg.Dirt.SizeTo) })
	dirt.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1) })
	dirt.Acceleration = Vector3.new(0, -18, 0)
	dirt.EmissionDirection = Enum.NormalId.Top

	local function moveEffects(pose: CFrame)
		for index, anchor in ipairs(tailAnchors) do
			anchor.CFrame = pose * tailOffsets[index]
		end
		wingAnchor.CFrame = pose * wingOffset
		bellyAnchor.CFrame = CFrame.new((pose * bellyOffset).Position.X, floorY + 0.4, (pose * bellyOffset).Position.Z) * CFrame.Angles(0, 0, 0)
	end

	local startPose = poseAt(0)
	ship:PivotTo(startPose)
	moveEffects(startPose)
	ship.Parent = Workspace

	local captionGui, caption = buildCaption()
	table.insert(ctx.props, captionGui)

	-- The plate's pickup point and the wide shot's eye, fixed up front.
	local plateEnd = plateTarget(ctx.wreck, floorY, ctx.props)
	local wideRule = cfg.WideCamera
	local wideEye = CinematicMath.WideCamera(path.Rest, path.Rest, 1, wideRule).eye

	local shakeOn = Prefs.ScreenShake()
	local sputtering = false
	local sputterEnd = 0
	local sputtered = false
	local branched = false
	local branchStrike: (() -> ())? = nil
	local brushed = false
	local touched = false
	local furrow: Part? = nil
	local furrowFrom = Vector3.zero
	local turfLeft = Prefs.ParticleCount(cfg.Turf.Count, false)
	local turfSpawned = 0
	local turfTotal = turfLeft
	local turf: { { part: Part, origin: Vector3, velocity: Vector3, born: number } } = {}
	local plate: Model? = nil
	local plateYaw = 0
	local plateStart = 0
	local plateOrigin = Vector3.zero
	local plateFrom = CFrame.identity
	local plateLanded = false
	local plateSpin = 0
	local shipAlive = true
	local furrowFading = false
	local shownCaption = 0
	local subject: Vector3? = nil
	local subjectChosen = false
	local started = os.clock()

	local function shake(view: CFrame, amplitude: number): CFrame
		if not shakeOn or amplitude <= 0 then
			return view
		end
		return view * CFrame.new(random:NextNumber(-amplitude, amplitude), random:NextNumber(-amplitude, amplitude), 0)
	end

	while not ctx.isEnded() do
		local now = os.clock()
		local elapsed = now - started
		local phase, progress = CinematicMath.StagedPhase(elapsed, timeline)
		if phase == "done" or elapsed > total + cfg.MaxExtraSeconds then
			break
		end
		local captionIndex = CinematicMath.StagedCaption(phase)
		if (captionIndex or 0) ~= shownCaption then
			shownCaption = captionIndex or 0
			local key = if captionIndex then cfg.Captions[({ "chase", "hold" })[captionIndex]] else nil
			caption.Text = if key then (Strings :: any)[key] else ""
		end

		local view = camera.CFrame
		if phase ~= "hold" then
			local pose = poseAt(elapsed)
			ship:PivotTo(pose)
			moveEffects(pose)
			local at = CinematicMath.StagedShipPosition(elapsed, timeline, path)
			local heading = CinematicMath.StagedShipHeading(elapsed, timeline, path)

			-- One thruster stutters and dies.
			if phase == "chase" and not sputtered and progress >= cfg.Sputter.At then
				sputtered = true
				sputtering = true
				sputterEnd = elapsed + cfg.Sputter.Seconds
				trail.Enabled = true
				failSparks:Emit(math.min(Prefs.ParticleCount(10, false), Data.ParticleCap))
				Builder.playSoundShaped((Sounds :: any)[cfg.Sounds.Sputter], cfg.Sounds.SputterSpeed, 1)
			end
			if sputtering then
				if elapsed >= sputterEnd then
					sputtering = false
					exhausts[failing].Enabled = false
				else
					local on = math.sin((elapsed - sputterEnd + cfg.Sputter.Seconds) * cfg.Sputter.Hz * 2 * math.pi) > -0.2
					exhausts[failing].Enabled = on
					exhausts[failing].Rate = particleRate(cfg.Sputter.Rate)
				end
			end

			if phase == "chase" then
				local rule = cfg.ChaseCamera
				camera.FieldOfView = rule.Fov
				view = poseToCFrame(CinematicMath.ChaseCamera(at, heading, progress, rule))
				if sputtering then
					view = shake(view, cfg.ShakeStuds.Sputter)
				end
			elseif phase == "brush" then
				if not branched then
					-- The blossom branch stands where the wing tip will pass: placed from the pose at the contact.
					branched = true
					local contact = timeline.chase + timeline.brush * cfg.Branch.At
					local contactPose = poseAt(contact)
					local tip = (contactPose * wingOffset).Position
					local outward = (contactPose * CFrame.new(0, 0, 1)).Position - contactPose.Position
					outward = Vector3.new(outward.X, 0, outward.Z)
					outward = if outward.Magnitude > 1e-3 then outward.Unit else Vector3.new(0, 0, 1)
					branchStrike = buildBranch(ctx.props, tip, outward, groundAt(tip, floorY, ctx.props))
				end
				if not brushed and progress >= cfg.Branch.At then
					brushed = true
					petals:Emit(math.min(Prefs.ParticleCount(cfg.Petals.Count, true), Data.ParticleCap))
					wingSparks:Emit(math.min(Prefs.ParticleCount(cfg.WingSparks.Count, false), Data.ParticleCap))
					petals.Rate = particleRate(cfg.Petals.TrailRate)
					task.delay(cfg.Petals.TrailSeconds, function()
						petals.Rate = 0
					end)
					local strike = branchStrike
					if strike then
						strike()
					end
					task.delay(cfg.BrushSoundDelay, function()
						Builder.playSoundShaped((Sounds :: any)[cfg.Sounds.Brush], cfg.Sounds.BrushSpeed, 1)
					end)
				end
				local rule = cfg.SideCamera
				camera.FieldOfView = rule.Fov
				view = poseToCFrame(CinematicMath.SideCamera(at, heading, progress, rule))
				view = shake(view, cfg.ShakeStuds.Brush * math.max(0, 1 - math.abs(progress - cfg.Branch.At) / 0.18))
			else -- skid
				if not touched and progress >= cfg.TouchAt then
					touched = true
					Builder.playSoundShaped((Sounds :: any)[cfg.Impact.Sound], cfg.Impact.Speed, cfg.Impact.Volume)
					dirt.Enabled = true
					furrowFrom = Vector3.new(at.x, floorY + cfg.Furrow.Height, at.z)
					local made = chunk("CrashArrivalFurrow", Workspace, Vector3.new(cfg.Furrow.Width, cfg.Furrow.Height, 0.2), CFrame.new(furrowFrom), cfg.Furrow.Color, Enum.Material.Ground, false)
					furrow = made
					table.insert(ctx.props, made)
				end
				if touched then
					dirt.Rate = particleRate(cfg.Dirt.Rate) * (1 - progress)
				end
				if progress >= 0.9 then
					dirt.Enabled = false
					exhausts[1].Enabled = false
					exhausts[2].Enabled = false
					trail.Enabled = false
				end
				local strip = furrow
				if strip then
					local head = Vector3.new(at.x, floorY + cfg.Furrow.Height, at.z)
					local span = head - furrowFrom
					if span.Magnitude > 0.2 then
						strip.Size = Vector3.new(cfg.Furrow.Width, cfg.Furrow.Height, span.Magnitude)
						strip.CFrame = CFrame.lookAt(furrowFrom + span / 2, head)
					end
				end
				-- Lifted turf: a bounded number of clods thrown to the sides on a short arc, spread across the first stretch of the skid.
				while touched and turfSpawned < turfTotal and progress >= cfg.TouchAt + (turfSpawned / math.max(turfTotal, 1)) * 0.6 do
					turfSpawned += 1
					local side = if random:NextNumber() < 0.5 then -1 else 1
					local shipPos = toVector(at)
					local across = Vector3.new(-heading.z, 0, heading.x)
					across = if across.Magnitude > 1e-3 then across.Unit else Vector3.new(0, 0, 1)
					local velocity = across * side * random:NextNumber(cfg.Turf.Out[1], cfg.Turf.Out[2]) + Vector3.new(0, random:NextNumber(cfg.Turf.Up[1], cfg.Turf.Up[2]), 0) + Vector3.new(heading.x, 0, heading.z) * random:NextNumber(-3, 8)
					local colorHex = cfg.Turf.Colors[random:NextInteger(1, #cfg.Turf.Colors)]
					local side3 = random:NextNumber(cfg.Turf.Size[1], cfg.Turf.Size[2])
					local origin = Vector3.new(shipPos.X, floorY + 0.5, shipPos.Z) + across * side * 2.5
					local clod = chunk("CrashArrivalTurf", Workspace, Vector3.new(side3, side3 * 0.6, side3), CFrame.new(origin), colorHex, Enum.Material.Ground, false)
					table.insert(ctx.props, clod)
					table.insert(turf, { part = clod, origin = origin, velocity = velocity, born = now })
				end
				-- The plate comes free of the open bay and is thrown across to its pickup point.
				if not plate and progress >= cfg.Plate.DetachAt then
					local size = Vector3.new(cfg.Plate.Size.x, cfg.Plate.Size.y, cfg.Plate.Size.z)
					local made = Instance.new("Model")
					made.Name = "CrashArrivalPlate"
					local slab = chunk("Slab", made, size, pose, colors.Hull, Enum.Material.SmoothPlastic, true)
					made.PrimaryPart = slab
					chunk("Stripe", made, Vector3.new(cfg.Plate.StripeSize.x, cfg.Plate.StripeSize.y, cfg.Plate.StripeSize.z), slab.CFrame * CFrame.new(0, (size.Y + cfg.Plate.StripeSize.y) / 2, 0), colors.Stripe, Enum.Material.SmoothPlastic, false)
					made.Parent = Workspace
					plate = made
					table.insert(ctx.props, made)
					plateStart = now
					plateFrom = pose * CFrame.new(vec(cfg.BayLocal) - pivotLocal) * CFrame.Angles(math.rad(90), 0, 0)
					plateOrigin = plateFrom.Position
					plateSpin = random:NextNumber(cfg.Plate.Turns[1], cfg.Plate.Turns[2])
					plateYaw = random:NextNumber(-math.pi, math.pi)
					made:PivotTo(plateFrom)
				end
				local rule = cfg.WideCamera
				camera.FieldOfView = rule.Fov
				view = poseToCFrame(CinematicMath.WideCamera(at, path.Rest, progress, rule))
				view = shake(view, cfg.ShakeStuds.Skid * math.max(0, 1 - progress / 0.35))
			end
		else
			if shipAlive then
				-- The hand-off: the real wreck appears at the frame the flight model rests on, the model goes, the dust settles.
				shipAlive = false
				Workspace:SetAttribute("ArrivalWreckHidden", false)
				ship:Destroy()
				dirt.Enabled = false
				trail.Enabled = false
				dustPuff(ctx.props, rest - Vector3.new(0, pivotLocal.Y - 1, 0), cfg.Settle.Dust)
			end
			if not subjectChosen then
				subjectChosen = true
				subject = WildRenderer.NearestSpeciesPosition(cfg.MoopSpecies, rest, cfg.MoopSearchStuds)
			end
			local rule = cfg.HoldCamera
			local pose = CinematicMath.HoldCamera(path.Rest, wideEye, if subject then toTable(subject) else nil, progress, rule)
			local seat = seatView()
			local ease = CinematicMath.SeatEase(progress, rule.SeatFrom)
			if seat and ease > 0 then
				pose = CinematicMath.BlendPose(pose, seat, ease)
			end
			camera.FieldOfView = rule.Fov + (ctx.startFov - rule.Fov) * ease
			view = poseToCFrame(pose)
			local strip = furrow
			if strip and not furrowFading and progress > 0.3 then
				furrowFading = true
				TweenService:Create(strip, TweenInfo.new(cfg.Furrow.FadeSeconds), { Transparency = 1 }):Play()
			end
		end

		-- Clods in the air.
		for index = #turf, 1, -1 do
			local item = turf[index]
			local age = now - item.born
			if age >= cfg.Turf.Seconds or not item.part.Parent then
				item.part:Destroy()
				table.remove(turf, index)
			else
				local p = CinematicMath.Ballistic(toTable(item.origin), toTable(item.velocity), age, cfg.Turf.Gravity)
				item.part.CFrame = CFrame.new(p.x, math.max(p.y, floorY + 0.2), p.z) * CFrame.Angles(age * 5, age * 3, 0)
			end
		end
		-- The plate in flight, then at rest on its pickup point (it stays until the moment ends; the real node is under it).
		local flying = plate
		if flying and not plateLanded then
			local t = math.clamp((now - plateStart) / cfg.Plate.Seconds, 0, 1)
			local arc = cfg.Plate.Arc * 4 * t * (1 - t)
			local landing = plateEnd + Vector3.new(0, cfg.Plate.LiftOff * (1 - t) + cfg.Plate.Size.y / 2 + 0.05, 0)
			local position = plateOrigin:Lerp(landing, t) + Vector3.new(0, arc, 0)
			local restRotation = CFrame.Angles(math.rad(6), plateYaw, 0)
			local rotation = plateFrom.Rotation:Lerp(restRotation, t) * CFrame.Angles(plateSpin * 2 * math.pi * (1 - t), 0, 0)
			flying:PivotTo(CFrame.new(position) * rotation)
			if t >= 1 then
				plateLanded = true
				dustPuff(ctx.props, plateEnd, cfg.Settle.Dust)
				Builder.playSoundShaped((Sounds :: any)[cfg.Impact.Sound], cfg.Impact.Speed * 1.4, cfg.Impact.Volume * 0.6)
			end
		end
		camera.CFrame = view
		RunService.RenderStepped:Wait()
	end
	if shipAlive and ship.Parent then
		ship:Destroy()
	end
	if not ctx.isEnded() then
		-- The premise line stays up a little past the hold as a plain label (no panel), then fades; nothing blocks input.
		local index = table.find(ctx.props, captionGui)
		if index then
			table.remove(ctx.props, index)
		end
		task.delay(cfg.Caption.TailSeconds, function()
			if captionGui.Parent then
				TweenService:Create(caption, TweenInfo.new(cfg.Caption.FadeSeconds), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
				task.delay(cfg.Caption.FadeSeconds + 0.05, function()
					captionGui:Destroy()
				end)
			end
		end)
	end
	return nil
end

-- Play ---------------------------------------------------------------------------------

-- Plays the arrival. `onDone(skipped)` runs once when everything is restored (also on Skip, death, removal and cancel).
-- Answers false, with nothing changed and onDone not called, when another camera sequence is running.
function CrashArrival.Play(onDone: ((skipped: boolean) -> ())?): boolean
	if activeFinish ~= nil then
		return false
	end
	local ended = false
	local connections: { RBXScriptConnection } = {}
	local props: { Instance } = {}
	local cam: Camera? = nil
	local startFov: number? = nil
	local controls: any? = nil
	local controlsDisabled = false
	local previousSelection: GuiObject? = nil
	local claimed = false
	local whiteGui: ScreenGui? = nil
	local whiteFrame: Frame? = nil
	local skipBound = false

	-- The one cleanup. Safe to call any number of times from any path.
	local function finish(skipped: boolean)
		if ended then
			return
		end
		ended = true
		activeFinish = nil
		localPlayer:SetAttribute("ClientStarted", true) -- never leave the loading screen up (a skip or a cancel before the start)
		Workspace:SetAttribute("ArrivalWreckHidden", false) -- the real wreck is in the world from here on (WreckShip.Build listens)
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		table.clear(connections)
		for _, instance in ipairs(props) do
			if instance.Parent then
				instance:Destroy()
			end
		end
		table.clear(props)
		if controlsDisabled and controls then
			pcall(function()
				controls:Enable()
			end)
			controlsDisabled = false
		end
		if cam then
			local fov = startFov
			if fov then
				cam.FieldOfView = fov
			end
			-- Hand the camera back on the D2 seat when the character is there, else leave it to Roblox.
			local at = root()
			if at then
				local look = at.CFrame.LookVector
				local back = Vector3.new(-look.X, 0, -look.Z)
				back = if back.Magnitude > 1e-3 then back.Unit else Vector3.new(0, 0, 1)
				local seat = at.Position + back * Data.SeatBehind + Vector3.new(0, Data.SeatAbove, 0)
				cam.CFrame = CFrame.lookAt(seat, at.Position + look * Data.SeatLookAhead + Vector3.new(0, Data.SeatLookUp, 0))
			end
			cam.CameraType = Enum.CameraType.Custom
			local subject = humanoid()
			if subject then
				cam.CameraSubject = subject
			end
		end
		CinematicBars.Hide()
		pcall(function()
			local selected = GuiService.SelectedObject
			if selected and selected.Name == "Face" and selected:IsDescendantOf(localPlayer:WaitForChild("PlayerGui")) then
				GuiService.SelectedObject = previousSelection
			end
		end)
		local frame, gui = whiteFrame, whiteGui
		if frame and gui then
			-- The white clears on the gameplay camera (the dip's end is full white); the gui goes when it is clear.
			local out = if Prefs.ReducedMotion() then Data.ReducedOutSeconds else Data.OutSeconds
			local tween = TweenService:Create(frame, TweenInfo.new(out, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
			tween:Play()
			task.delay(out + 0.05, function()
				gui:Destroy()
			end)
		end
		if claimed then
			CameraDirector.Release()
			claimed = false
		end
		if skipBound then
			-- Round 19B: the keys that skipped stay sunk a moment longer, so the press that skipped can never start a catch.
			local owner = skipBinding
			task.delay(Data.Round19B.SkipGuardSeconds, function()
				if skipBinding == owner then
					ContextActionService:UnbindAction(SKIP_ACTION)
				end
			end)
		end
		hasEnded = true
		endedEvent:Fire(skipped)
		if onDone then
			onDone(skipped)
		end
	end

	local function claimedCancel()
		finish(true)
	end
	if not CameraDirector.Claim(claimedCancel) then
		return false
	end
	claimed = true
	activeFinish = finish

	task.spawn(function()
		-- Wait for the loading screen and the character.
		local deadline = os.clock() + Data.WaitForCharacterSeconds
		while not ended and not root() and os.clock() < deadline do
			task.wait(0.1)
		end
		-- The crash site streams in around the character: wait for it (bounded), so the shot opens on a built world.
		local siteDeadline = os.clock() + Data.WaitForSiteSeconds
		while not ended and os.clock() < siteDeadline do
			local world = Workspace:FindFirstChild("World")
			local site = if world then world:FindFirstChild(Data.SiteFolder) else nil
			if site and #site:GetDescendants() >= Data.SiteMinParts then
				break
			end
			task.wait(0.1)
		end
		-- Now let the loading screen go (init.client held ClientStarted for this), and wait for it to leave.
		localPlayer:SetAttribute("ClientStarted", true)
		local waited = 0
		while not ended and loadingUp() and waited < Data.WaitForLoadingSeconds do
			waited += task.wait(0.1)
		end
		if ended then
			return
		end
		local at = root()
		cam = Workspace.CurrentCamera
		local camera = cam
		if not at or not camera then
			finish(true)
			return
		end
		task.wait(Data.StartDelaySeconds)
		if ended then
			return
		end
		at = root()
		if not at then
			finish(true)
			return
		end
		local reduced = Prefs.ReducedMotion()
		startFov = camera.FieldOfView
		local wreck = CampRenderer.ShipPosition()
		local rootStart = at.Position
		whiteGui, whiteFrame = buildWhite()

		-- Interruptions: the character dying or leaving, the player leaving.
		local function watchCharacter(character: Model)
			local subject = character:FindFirstChildOfClass("Humanoid")
			if subject then
				table.insert(connections, subject.Died:Connect(function()
					finish(true)
				end))
			end
		end
		local character = localPlayer.Character
		if character then
			watchCharacter(character)
		end
		table.insert(connections, localPlayer.CharacterRemoving:Connect(function()
			finish(true)
		end))
		table.insert(connections, Players.PlayerRemoving:Connect(function(leaving)
			if leaving == localPlayer then
				finish(true)
			end
		end))
		-- Skip by key or pad: a fresh press that no text box is using.
		local skipCodes: { [Enum.KeyCode]: boolean } = {}
		local skipList: { Enum.KeyCode } = {}
		for _, name in ipairs(Data.SkipKeys) do
			local code = (Enum.KeyCode :: any)[name]
			if code then
				skipCodes[code] = true
				table.insert(skipList, code)
			end
		end
		if Flags.Round19B then
			-- The keys are bound at a priority over the catch prompt's and sunk, from here until a guard window after the run: the press
			-- that skips (E, Space, Enter, A, B) never reaches the Catch binding, whichever path ends the run.
			skipBinding += 1
			skipBound = true
			ContextActionService:BindActionAtPriority(SKIP_ACTION, function(_name: string, state: Enum.UserInputState): Enum.ContextActionResult
				if state == Enum.UserInputState.Begin and not ended then
					finish(true)
				end
				return Enum.ContextActionResult.Sink
			end, false, Data.Round19B.SkipPriority, table.unpack(skipList))
		else
			table.insert(connections, UserInputService.InputBegan:Connect(function(input: InputObject)
				if skipCodes[input.KeyCode] and UserInputService:GetFocusedTextBox() == nil then
					finish(true)
				end
			end))
		end

		-- Freeze the player's controls; the camera is ours.
		controls = playerControls()
		if controls then
			local ok = pcall(function()
				controls:Disable()
			end)
			controlsDisabled = ok
		end
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = Data.CameraFov
		previousSelection = GuiService.SelectedObject

		-- The Skip button is on from the first frame (the player must always see the way out).
		CinematicBars.Show(Flags.Round19B and not reduced, function() -- Round 19B: the letterbox bars frame the captions
			finish(true)
		end)
		CinematicBars.ShowSkip()

		if reduced and not Flags.Round19B then
			-- A calm cut straight to D2: white clears over the seat.
			local cover = whiteFrame
			if cover then
				cover.BackgroundTransparency = 0
			end
			finish(false)
			return
		end

		if Flags.Round19B then
			-- The staged sequence with the one spacecraft (Reduced Motion: one stable shot of the standing wreck). Any error ends the moment
			-- cleanly (camera, controls and effects restored).
			if not reduced then
				Workspace:SetAttribute("ArrivalWreckHidden", true) -- until the hand-off at the end of the skid
			end
			local ok, err = pcall(if reduced then playReduced else playStaged, {
				camera = camera,
				wreck = wreck,
				startFov = startFov or camera.FieldOfView,
				props = props,
				isEnded = function()
					return ended
				end,
			})
			if not ok then
				warn("CrashArrival: staged sequence failed: " .. tostring(err))
				finish(true)
				return
			end
			if not ended then
				finish(false)
			end
			return
		end

		Workspace:SetAttribute("ArrivalWreckHidden", true) -- until the impact
		local timeline = { flight = Data.FlightSeconds, impact = Data.ImpactSeconds, dip = Data.DipSeconds }
		local p0, p1, p2 = toTable(wreck + vec(Data.Start)), toTable(wreck + vec(Data.Control)), toTable(wreck + vec(Data.Rest))
		local cameraBase = rootStart + vec(Data.CameraOffset)
		local toWreck = wreck - cameraBase
		local dollyDir = if toWreck.Magnitude > 1e-3 then Vector3.new(toWreck.X, 0, toWreck.Z).Unit else Vector3.new(0, 0, -1)
		local shuttle = buildShuttle()
		table.insert(props, shuttle)
		shuttle.Parent = Workspace
		local impactFired = false
		local shakeOn = Prefs.ScreenShake()
		local started = os.clock()
		local lastPosition = wreck + vec(Data.Start)
		local shuttleAlive = true

		while not ended do
			local elapsed = os.clock() - started
			local phase, progress = CinematicMath.CrashPhase(elapsed, timeline)
			if phase == "done" then
				break
			end
			local view = camera.CFrame
			if phase == "flight" then
				local t = CinematicMath.FallProgress(progress, Data.FallPower)
				local point = CinematicMath.Bezier(p0, p1, p2, t)
				local position = Vector3.new(point.x, point.y, point.z)
				local heading = position - lastPosition
				if heading.Magnitude > 1e-3 then
					local pose = CFrame.lookAt(position, position + heading.Unit) * CFrame.Angles(0, 0, math.rad(Data.RollDegrees))
					shuttle:PivotTo(pose)
				else
					shuttle:PivotTo(CFrame.new(position))
				end
				lastPosition = position
				local eye = cameraBase + dollyDir * (Data.CameraDollyStuds * progress)
				local focus = (wreck + Vector3.new(0, Data.LookAtWreckLift, 0)):Lerp(position, Data.LookFollowShuttle)
				view = CFrame.lookAt(eye, focus)
			else
				if not impactFired then
					impactFired = true
					Workspace:SetAttribute("ArrivalWreckHidden", false)
					shuttleAlive = false
					shuttle:Destroy()
					for _, made in ipairs(impactEffects(wreck + vec(Data.Rest))) do
						table.insert(props, made)
					end
				end
				local eye = cameraBase + dollyDir * Data.CameraDollyStuds
				local focus = wreck + Vector3.new(0, Data.LookAtWreckLift * 0.5, 0)
				view = CFrame.lookAt(eye, focus)
				if phase == "impact" and shakeOn then
					local amplitude = Data.ShakeStuds * (1 - progress)
					view = view * CFrame.new(random:NextNumber(-amplitude, amplitude), random:NextNumber(-amplitude, amplitude), 0)
				end
				if phase == "dip" then
					local frame = whiteFrame
					if frame then
						frame.BackgroundTransparency = 1 - progress
					end
				end
			end
			camera.CFrame = view
			RunService.RenderStepped:Wait()
		end
		if shuttleAlive and shuttle.Parent then
			shuttle:Destroy()
		end
		if not ended then
			local frame = whiteFrame
			if frame then
				frame.BackgroundTransparency = 0
			end
			finish(false)
		end
	end)
	return true
end

return CrashArrival
