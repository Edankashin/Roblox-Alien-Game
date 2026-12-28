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
local SceneIndex = require(script.Parent:WaitForChild("SceneIndex")) -- Round 19C: boxes of the CanQuery-off scenery, for camera line of sight
local TutorialData = require(Shared:WaitForChild("data"):WaitForChild("Tutorial"))
local CrashSiteData = require(Shared:WaitForChild("data"):WaitForChild("CrashSite")) -- Round 19C: where Moop waits when no real one has spawned
local CrashFx = require(script.Parent:WaitForChild("CrashFx19C"))

local CrashArrival = {}

local MODELLED = Flags.Round19B and Flags.Round19C -- Round 19C: the modelled ship, plate throw, effects, Moop shot and recomposed first encounter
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
	reveal: () -> (), -- Round 19C: the cover that hides the pre-roll comes off once the first cinematic pose is on the camera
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
	local place = if MODELLED then Data.Round19C.Caption else cfg
	local gui = Builder.screen("CrashArrivalCaption", cfg.GuiOrder)
	local label = Builder.label({
		parent = gui,
		name = "Caption",
		text = "",
		textSize = cfg.TextSize,
		position = UDim2.fromScale(place.Position.x, place.Position.y),
		size = UDim2.fromScale(place.Size.x, place.Size.y),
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
local function dustPuff(props: { Instance }, at: Vector3, count: number, sizeTo: number?, seconds: number?)
	local anchor = ghost("CrashArrivalDust", Workspace)
	anchor.CFrame = CFrame.new(at)
	table.insert(props, anchor)
	local dust = emitter(anchor, "Dust", Data.Dust.Texture, Data.Colors.Dust, 0, false)
	local life = seconds or Data.Dust.Lifetime
	dust.Lifetime = NumberRange.new(life * 0.6, life)
	dust.Speed = NumberRange.new(Data.Dust.Speed * 0.2, Data.Dust.Speed * 0.5)
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, Data.Dust.SizeFrom), NumberSequenceKeypoint.new(1, sizeTo or Data.Dust.SizeTo) })
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) })
	dust.Acceleration = Vector3.new(0, 3, 0)
	dust:Emit(math.min(Prefs.ParticleCount(count, false), Data.ParticleCap))
	task.delay(life + 0.3, function()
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

-- World.Wild holds the aliens' plain server bodies. WildRenderer keeps them invisible (LocalTransparencyModifier 1) and draws the real alien over
-- them, so to a camera they are never ground, never in the way, and never to be shown again. (R-ASK-037: the ground ray stopped on top of Moop's,
-- which put the Moop shot 2.5 studs too high and its clearing line above the leaf in front; restoring "hidden" parts then made that body a green
-- ball over Moop's face that stayed in the world after the opening.)
local function addWildBodies(filter: { Instance }): { Instance }
	local world = Workspace:FindFirstChild("World")
	local wild = if world then world:FindFirstChild("Wild") else nil
	if wild then
		table.insert(filter, wild)
	end
	return filter
end

local function groundAt(at: Vector3, fallback: number, ignore: { Instance }): number
	local cfg = Data.Round19B
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local filter = addWildBodies(table.clone(ignore))
	local character = localPlayer.Character
	if character then
		table.insert(filter, character)
	end
	params.FilterDescendantsInstances = filter
	local hit = Workspace:Raycast(at + Vector3.new(0, cfg.GroundRayUp, 0), Vector3.new(0, -(cfg.GroundRayUp + cfg.GroundRayDown), 0), params)
	return if hit then hit.Position.Y else fallback
end

-- Round 19C: line of sight for scripted cameras ---------------------------------------------------------------------------------
-- A part blocks the view when it is opaque (Transparency under 0.5) and not tiny; terrain always blocks. `base` is what never blocks (the ship, the
-- plate, Moop's stand-in, the character, this run's props).
local function blocks(part: Instance): boolean
	if part:IsA("Terrain") then
		return true
	end
	if not part:IsA("BasePart") then
		return false
	end
	return part.Transparency < 0.5 and part.Size.Magnitude >= Data.Round19C.View.Tiny
end

local function inBase(part: BasePart, base: { Instance }): boolean
	for _, instance in ipairs(base) do
		if part == instance or part:IsDescendantOf(instance) then
			return true
		end
	end
	return false
end

-- A part whose top is under both ends of a line is the ground it runs over, not something in the way.
local function groundUnder(part: BasePart, a: Vector3, b: Vector3): boolean
	return part.Position.Y + part.Size.Y / 2 < math.min(a.Y, b.Y) - 0.3
end

local function rayBlocked(from: Vector3, to: Vector3, base: { Instance }, characterBlocks: boolean): boolean
	local rule = Data.Round19C.View
	-- Scenery marked CanQuery = false is invisible to raycasts: the index knows it (any box on the way blocks, grown by IndexPad).
	if SceneIndex.Ready() then
		local shortened = to - (to - from).Unit * rule.HitSlack
		if #SceneIndex.Along(from, shortened, rule.IndexPad, function(part: BasePart): boolean
			return inBase(part, base) or groundUnder(part, from, shortened)
		end) > 0 then
			return true
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local filter = addWildBodies(table.clone(base))
	local character = localPlayer.Character
	if character and not characterBlocks then
		table.insert(filter, character)
	end
	local distance = (to - from).Magnitude
	for _ = 1, 8 do
		params.FilterDescendantsInstances = filter
		local hit = Workspace:Raycast(from, to - from, params)
		if hit == nil or hit.Distance >= distance - rule.HitSlack then
			return false
		end
		if blocks(hit.Instance) or (characterBlocks and character ~= nil and hit.Instance:IsDescendantOf(character) and hit.Instance:IsA("BasePart") and hit.Instance.Transparency < 0.9) then
			return true
		end
		table.insert(filter, hit.Instance)
	end
	return false
end

local function roomAround(eye: Vector3, base: { Instance }): boolean
	local rule = Data.Round19C.View
	if SceneIndex.Ready() and SceneIndex.Near(eye, rule.EyePad, rule.EyeBelowSlack, function(part: BasePart): boolean
		return inBase(part, base)
	end) then
		return false -- the lens is never inside, or against, a part
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local filter = addWildBodies(table.clone(base))
	local character = localPlayer.Character
	if character then
		table.insert(filter, character)
	end
	params.FilterDescendantsInstances = filter
	params.MaxParts = 40
	for _, part in ipairs(Workspace:GetPartBoundsInRadius(eye, rule.NearClear, params)) do
		-- the ground under a low camera is not "geometry in the way"
		if blocks(part) and not part:IsA("Terrain") and part.Position.Y + part.Size.Y / 2 >= eye.Y - 0.8 then
			return false
		end
	end
	return true
end

-- `pose` if its eye sees every target and has room; else the nearest clear alternate around `subject` (CinematicMath.ClearView).
-- `opts.character`: the avatar counts as a blocker; `opts.avatar` (with fov and aspect): the eye must also keep that point out of the central 60% of the frame.
type SightOpts = { character: boolean, avatar: Vector3?, fov: number, aspect: number }

local function safeView(pose: CinematicMath.Pose, subject: CinematicMath.Vec, targets: { Vector3 }, base: { Instance }, opts: SightOpts?): CinematicMath.Pose
	local list: { CinematicMath.Vec } = {}
	for _, target in ipairs(targets) do
		table.insert(list, toTable(target))
	end
	local result = CinematicMath.ClearView(pose, subject, list, function(eye: CinematicMath.Vec, target: CinematicMath.Vec): boolean
		return not rayBlocked(toVector(eye), toVector(target), base, opts ~= nil and opts.character)
	end, function(eye: CinematicMath.Vec): boolean
		if not roomAround(toVector(eye), base) then
			return false
		end
		if opts and opts.avatar then
			local u, v = CinematicMath.Project(toTable(opts.avatar), eye, pose.focus, opts.fov, opts.aspect)
			if u ~= nil and v ~= nil and u > 0.2 and u < 0.8 and v > 0.05 and v < 1 then
				return false
			end
		end
		return true
	end, Data.Round19C.View)
	return result
end

-- Round 19C closeout: parts between the camera and its subject (and any within the near clearance of the eye) are hidden locally for as long as they
-- are in the way and shown again when they are not (the recording's foliage blocks and trunk crossing the ship). Continuous: nothing jumps.
local hiddenOccluders: { [BasePart]: number } = {} -- the part -> the LocalTransparencyModifier it had, which is what it gets back

local function restoreOccluders()
	for part, before in pairs(hiddenOccluders) do
		if part.Parent then
			part.LocalTransparencyModifier = before
		end
	end
	table.clear(hiddenOccluders)
end

-- The sight lines of a shot: each target, plus points to either side of it (across the view) and above it, so scenery at the frame's edges (a canopy
-- left, blossoms right) that is not on the centre line still goes. `spread` studs.
local function fanTargets(eye: Vector3, targets: { Vector3 }, spread: number): { Vector3 }
	local list: { Vector3 } = {}
	for _, target in ipairs(targets) do
		table.insert(list, target)
		local look = target - eye
		local across = Vector3.new(-look.Z, 0, look.X)
		across = if across.Magnitude > 1e-3 then across.Unit else Vector3.new(1, 0, 0)
		table.insert(list, target + across * spread)
		table.insert(list, target - across * spread)
		table.insert(list, target + Vector3.new(0, spread * 0.6, 0))
	end
	return list
end

local function fadeOccluders(eye: Vector3, targets: { Vector3 }, base: { Instance }, keep: Vector3?, padOverride: number?)
	local rule = Data.Round19C.View
	local now: { [BasePart]: boolean } = {}
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local character = localPlayer.Character
	for _, target in ipairs(targets) do
		local filter = addWildBodies(table.clone(base))
		if character then
			table.insert(filter, character)
		end
		local distance = (target - eye).Magnitude
		for _ = 1, 8 do
			params.FilterDescendantsInstances = filter
			local hit = Workspace:Raycast(eye, target - eye, params)
			if hit == nil or hit.Distance >= distance - rule.HitSlack then
				break
			end
			local instance = hit.Instance
			if instance:IsA("BasePart") and not instance:IsA("Terrain") and blocks(instance) then
				now[instance] = true
			end
			table.insert(filter, instance)
		end
	end
	-- Every indexed part (CanQuery on or off) the eye-to-target line passes through is hidden, except the subject's own (`keep`).
	local corridor = rule.Corridor
	for _, target in ipairs(targets) do
		for _, part in ipairs(SceneIndex.Along(eye, target, padOverride or corridor.Pad, function(part: BasePart): boolean
			return inBase(part, base) or groundUnder(part, eye, target) or (keep ~= nil and (part.Position - keep).Magnitude < corridor.KeepRadius)
		end)) do
			now[part] = true
		end
	end
	-- and anything the lens itself is in or against
	for _, part in ipairs(SceneIndex.Along(eye - Vector3.new(0, 1, 0), eye + Vector3.new(0, 1, 0), rule.EyePad + 0.5, function(part: BasePart): boolean
		return inBase(part, base) or part.Position.Y + part.Size.Y / 2 < eye.Y - 0.8
	end)) do
		now[part] = true
	end
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	local near = addWildBodies(table.clone(base))
	if character then
		table.insert(near, character)
	end
	overlap.FilterDescendantsInstances = near
	overlap.MaxParts = 40
	for _, part in ipairs(Workspace:GetPartBoundsInRadius(eye, rule.NearClear, overlap)) do
		if blocks(part) and not part:IsA("Terrain") and part.Position.Y + part.Size.Y / 2 >= eye.Y - 0.8 then
			now[part] = true
		end
	end
	for part, before in pairs(hiddenOccluders) do
		if not now[part] then
			if part.Parent then
				part.LocalTransparencyModifier = before
			end
			hiddenOccluders[part] = nil
		end
	end
	for part in pairs(now) do
		if hiddenOccluders[part] == nil then
			hiddenOccluders[part] = part.LocalTransparencyModifier
		end
		part.LocalTransparencyModifier = 1
	end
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

-- Round 19C: the local character is hidden for the Moop shot (so no avatar is in it) and shown again in finish, whatever path ends the run.
local characterHidden = false
local function setCharacterHidden(hidden: boolean)
	characterHidden = hidden
	local character = localPlayer.Character
	if character then
		for _, descendant in ipairs(character:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.LocalTransparencyModifier = if hidden then 1 else 0
			end
		end
	end
end

-- Round 19C: the first encounter's view. The avatar's feet, Moop's ground point (the real one's, else the crash site's Moop point), the wreck and the
-- first plate go through CinematicMath.EncounterSolve for the screen's aspect; the answer is the camera pose the player gets, the way the avatar
-- faces, and the vertical field of view. Returns nil when the character is not there.
type EndView = { pose: CinematicMath.Pose, dir: Vector3, fov: number, moop: Vector3, realMoop: boolean, plate: Vector3 }

local function moopGround(wreck: Vector3, floorY: number, ignore: { Instance }): (Vector3, boolean)
	-- Where Moop is shown (its walk included), not where the server first placed it: the view must separate the avatar from the Moop the player sees.
	local real = WildRenderer.NearestSpeciesShownPosition(Data.Round19B.MoopSpecies, wreck, Data.Round19B.MoopSearchStuds)
	if real then
		return Vector3.new(real.X, groundAt(real, real.Y - 1.5, ignore), real.Z), true
	end
	local point = CrashSiteData.MoopPoint
	local at = Vector3.new(point.x, floorY, point.z)
	return Vector3.new(at.X, groundAt(at, floorY, ignore), at.Z), false
end

local function computeEndView(wreck: Vector3, floorY: number, ignore: { Instance }, plate: Vector3?): EndView?
	local at = root()
	if not at then
		return nil
	end
	local camera = Workspace.CurrentCamera
	local moop, real = moopGround(wreck, floorY, ignore)
	local platePoint = plate or plateTarget(wreck, floorY, ignore)
	local cfg = Data.Round19C.Encounter
	local viewport = if camera then camera.ViewportSize else Vector2.new(16, 9)
	local aspect = viewport.X / math.max(viewport.Y, 1)
	local feet = Vector3.new(at.Position.X, at.Position.Y - 3, at.Position.Z)
	local points: CinematicMath.EncounterPoints = { avatar = toTable(feet), moop = toTable(moop), wreck = toTable(Vector3.new(wreck.X, floorY, wreck.Z)), plate = toTable(platePoint) }
	local _placement, solved, dir = CinematicMath.EncounterSolve(points, cfg, aspect)
	local pose = safeView(solved, points.moop, { moop + Vector3.new(0, Data.Round19C.View.MoopHead, 0), moop + Vector3.new(0, 0.6, 0), wreck + Vector3.new(0, 4, 0) }, ignore)
	local hand = Data.Round19C.Handover
	local axisSolved = Vector3.new(pose.focus.x - pose.eye.x, 0, pose.focus.z - pose.eye.z)
	local flatAxis: CinematicMath.Vec = if axisSolved.Magnitude > 1e-3 then toTable(axisSolved.Unit) else toTable(Vector3.new(dir.x, 0, dir.z))
	local avatarAt = toTable(at.Position)
	local moopOff = CinematicMath.OffAxisDegrees(avatarAt, flatAxis, points.moop)
	local wreckOff = CinematicMath.OffAxisDegrees(avatarAt, flatAxis, points.wreck)
	-- What the player sees after the hand-over is the follow camera behind the avatar along this axis, not the solver's eye: Moop must stand apart from the
	-- avatar from THAT eye (the same test for a watched ending, a skip, the watchdog and Reduced Motion: they all end here).
	local followEye = CinematicMath.FollowEye(avatarAt, flatAxis, hand.Behind, hand.Above)
	local separation = CinematicMath.EyeSeparationDegrees(followEye, avatarAt, points.moop)
	if moopOff < hand.MinOffDegrees or wreckOff > hand.MaxWreckDegrees or separation < hand.MinSeparationDegrees then
		-- Moop would hide behind the avatar (or the wreck be out of view) once the follow camera takes over: stand the camera on an axis that puts Moop
		-- to one side of the view, apart from the avatar, and keeps the wreck near it, behind and above the avatar.
		local axis = CinematicMath.SeparatedAxis(avatarAt, points.moop, points.wreck, hand.OffAxisDegrees, hand.StepDegrees, hand.MaxDegrees, hand.Behind, hand.Above, hand.MinSeparationDegrees)
		local axis3 = Vector3.new(axis.x, 0, axis.z)
		local eye = at.Position - axis3 * hand.Behind + Vector3.new(0, hand.Above, 0)
		local focus = at.Position + axis3 * hand.LookAhead
		pose = { eye = toTable(eye), focus = toTable(focus) }
		dir = toTable(axis3)
	end
	return { pose = pose, dir = Vector3.new(dir.x, 0, dir.z), fov = cfg.Fov, moop = moop, realMoop = real, plate = platePoint }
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
	caption.Text = (Strings :: any)[if camera.ViewportSize.Y <= Data.Round19C.Objective.PhoneMaxHeightPx then cfg.Captions.holdShort else cfg.Captions.hold]
	if MODELLED then
		-- Round 19C Reduced Motion: one calm still of the finished scene (wreck, plate at its pickup, Moop) from the player's first view; no motion.
		local floor = if hullFrame then hullFrame.Position.Y else rest.Y
		local view = computeEndView(ctx.wreck, floor, ctx.props, nil)
		if view then
			if not view.realMoop then
				CrashFx.PoseStandIn(CrashFx.BuildStandIn(ctx.props, view.moop, toVector(view.pose.eye)), 1)
			end
			CrashFx.SoilRing(ctx.props, Vector3.new(ctx.wreck.X, floor, ctx.wreck.Z) + Vector3.new(0, 0, 0), floor, true) -- the settled ring only; nothing moves
			if view.realMoop then
				WildRenderer.SetFacing(Data.Round19B.MoopSpecies, view.moop, Data.Round19C.Moop.Facing.Radius, toVector(view.pose.eye), Data.Round19C.Moop.Facing.YawOffsetDegrees)
			end
			camera.FieldOfView = view.fov
			camera.CFrame = poseToCFrame(view.pose)
			ctx.reveal()
			local still = os.clock()
			while not ctx.isEnded() and os.clock() - still < Data.Round19C.Reduced.Seconds do
				RunService.RenderStepped:Wait()
			end
			if ctx.isEnded() then
				return nil
			end
			-- One static cut to the Moop face view (the watched hold's framing: eye on the player's side of Moop, its face to the lens, avatar hidden), no motion.
			local mc = Data.Round19C.Moop
			local measured = WildRenderer.RenderedHeight(Data.Round19B.MoopSpecies, view.moop, mc.Facing.Radius)
			local mooHeight = math.clamp(measured or mc.Height, mc.MinHeight, mc.Height)
			local distance = CinematicMath.DistanceForFraction(mooHeight, mc.FrameFraction, Data.Round19B.HoldCamera.Fov)
			local player = root()
			local playerSide = if player then player.Position else toVector(view.pose.eye)
			local mirrored = Vector3.new(2 * view.moop.X - playerSide.X, view.moop.Y, 2 * view.moop.Z - playerSide.Z)
			local goal = CinematicMath.MoopHoldCamera(toTable(view.moop), toTable(mirrored), view.pose.eye, 1, distance, mooHeight * 0.5, mooHeight * 0.45, mc.Side)
			local body = { view.moop + Vector3.new(0, Data.Round19C.View.MoopHead, 0), view.moop + Vector3.new(0, 0.6, 0) }
			local face = safeView(goal, toTable(view.moop), body, ctx.props)
			setCharacterHidden(true) -- finish shows the avatar again on every path
			if view.realMoop then
				WildRenderer.SetFacing(Data.Round19B.MoopSpecies, view.moop, mc.Facing.Radius, toVector(face.eye), mc.Facing.YawOffsetDegrees)
			end
			fadeOccluders(toVector(face.eye), body, ctx.props, view.moop + Vector3.new(0, 1.2, 0), Data.Round19C.View.Corridor.MoopPad)
			camera.FieldOfView = Data.Round19B.HoldCamera.Fov
			camera.CFrame = poseToCFrame(face)
			local cut = os.clock()
			while not ctx.isEnded() and os.clock() - cut < Data.Round19C.Reduced.Seconds do
				RunService.RenderStepped:Wait()
			end
			return nil
		end
	end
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
	if MODELLED then
		timeline = { chase = cfg.Timeline.chase, brush = cfg.Timeline.brush, skid = Data.Round19C.SkidSeconds, hold = Data.Round19C.HoldSeconds }
	end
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
	if MODELLED then
		local look = Data.Round19C.Engine.Smoke
		trail.Color = ColorSequence.new(Props.Colour(look.Color))
		trail.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, look.SizeFrom), NumberSequenceKeypoint.new(1, look.SizeTo) })
		trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, look.Transparency), NumberSequenceKeypoint.new(1, 1) })
		trail.Acceleration = Vector3.new(0, 3, 0) -- it rises
	end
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

	local noseAnchor: Part? = nil
	local noseOffset = CFrame.new(vec(Data.Round19C.Contact.NoseLocal) - pivotLocal)
	local function moveEffects(pose: CFrame)
		for index, anchor in ipairs(tailAnchors) do
			anchor.CFrame = pose * tailOffsets[index]
		end
		wingAnchor.CFrame = pose * wingOffset
		local nose = noseAnchor
		if nose then
			nose.CFrame = pose * noseOffset
		end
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
	-- Round 19C: Moop's ground point (real or the crash site's), the stand-in when none has spawned, the dirt pool, the first-encounter view.
	local m19 = Data.Round19C
	local moopGroundPoint: Vector3? = nil
	local standIn: CrashFx.StandIn? = nil
	local dirtPool: CrashFx.DirtPool? = nil
	local endView: EndView? = nil
	local lastDirt = Vector3.zero
	local contactSparks: ParticleEmitter? = nil
	local plate19: Model? = nil
	local plate19Start = 0
	local plate19From = CFrame.identity
	local plate19Rest = Vector3.zero
	local plate19Spin = 0
	local plate19Yaw = 0
	local plate19Landed = false
	if MODELLED then
		endView = computeEndView(ctx.wreck, floorY, ctx.props, plateEnd)
		local view = endView
		if view then
			moopGroundPoint = view.moop
			if not view.realMoop then
				standIn = CrashFx.BuildStandIn(ctx.props, view.moop, (root() or Workspace.CurrentCamera :: any).Position)
			end
		end
		dirtPool = CrashFx.NewDirtPool(ctx.props, floorY)
		local noseMade = ghost("CrashArrivalNose", Workspace)
		table.insert(ctx.props, noseMade)
		noseAnchor = noseMade
		local belly = emitter(noseMade, "ContactSparks", Data.Sparks.Texture, colors.Spark, 0, false)
		belly.LightEmission = 1
		belly.Lifetime = NumberRange.new(0.3, 0.7)
		belly.Speed = NumberRange.new(8, 18)
		belly.Size = NumberSequence.new(Data.Sparks.Size)
		belly.SpreadAngle = Vector2.new(70, 70)
		belly.Acceleration = Vector3.new(0, -30, 0)
		belly.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
		belly.EmissionDirection = Enum.NormalId.Top
		contactSparks = belly
	end

	local shakeOn = Prefs.ScreenShake()
	local sputtering = false
	local sputterEnd = 0
	local sputtered = false
	local dieFrom: number? = nil
	local captionCleared = false
	local platePose: CinematicMath.Pose? = nil -- Round 19C: the plate beat's camera, chosen once when the plate tears loose
	local platePoseFrom: CinematicMath.Pose? = nil
	local plateTrailAt = 0
	local facingSet = false -- Round 19C: the real Moop has been told to face the locked Moop shot's eye
	local shotLocks: { [string]: CinematicMath.Vec } = {} -- Round 19C: each shot's camera choice, made once
	local dirtFaded = false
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

	-- Round 19C: what never blocks a camera ray, and the ship points a ship shot must see.
	local function sightBase(): { Instance }
		local base = table.clone(ctx.props)
		if ship.Parent then
			table.insert(base, ship)
		end
		return base
	end
	local function shipTargets(shipPose: CFrame): { Vector3 }
		local list: { Vector3 } = {}
		for _, point in ipairs(m19.View.ShipTargets) do
			table.insert(list, (shipPose * CFrame.new(Vector3.new(point[1], point[2], point[3]) - pivotLocal)).Position)
		end
		return list
	end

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
		if (captionIndex or 0) ~= shownCaption and not (captionCleared and captionIndex == 2) then
			shownCaption = captionIndex or 0
			local key = if captionIndex then cfg.Captions[({ "chase", "hold" })[captionIndex]] else nil
			if captionIndex == 2 and camera.ViewportSize.Y <= Data.Round19C.Objective.PhoneMaxHeightPx then
				key = cfg.Captions.holdShort -- one row on a short screen
			end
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
				failSparks:Emit(math.min(Prefs.ParticleCount(if MODELLED then Data.Round19C.Engine.BackfireCount + 10 else 10, false), Data.ParticleCap))
				if MODELLED then
					trail.Rate = particleRate(Data.Round19C.Engine.TrailRate)
				end
				Builder.playSoundShaped((Sounds :: any)[cfg.Sounds.Sputter], cfg.Sounds.SputterSpeed, 1)
			end
			if sputtering then
				if elapsed >= sputterEnd then
					sputtering = false
					exhausts[failing].Enabled = false
					dieFrom = elapsed
				else
					local flicker = Data.Round19C.Engine.FlickerHz
					local on = math.sin((elapsed - sputterEnd + cfg.Sputter.Seconds) * (if MODELLED then flicker else cfg.Sputter.Hz) * 2 * math.pi) > -0.2
					if MODELLED then
						WreckShip.SetEngineGlow(ship, "EngineL", if on then 1 else 0.35)
					end
					exhausts[failing].Enabled = on
					exhausts[failing].Rate = particleRate(cfg.Sputter.Rate)
				end
			end

			if MODELLED and dieFrom ~= nil and not sputtering then
				-- the dead engine's glow fades to its floor and stays there
				local engine = Data.Round19C.Engine
				local u = math.clamp((elapsed - dieFrom) / engine.DieSeconds, 0, 1)
				WreckShip.SetEngineGlow(ship, "EngineL", 0.35 + (engine.GlowFloor - 0.35) * u)
			end
			if phase == "chase" then
				local rule = if MODELLED then m19.ChaseCamera else cfg.ChaseCamera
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
					if MODELLED then
						local ignore = table.clone(ctx.props)
						table.insert(ignore, ship)
						local character = localPlayer.Character
						if character then
							table.insert(ignore, character)
						end
						local tipAt = (poseAt(elapsed) * wingOffset).Position
						CrashFx.React(ctx.props, tipAt, ignore)
						CrashFx.SnapBranch(ctx.props, tipAt + Vector3.new(0, 1, 0), groundAt(tipAt, floorY, ctx.props))
						CrashFx.Leaves(ctx.props, tipAt)
					end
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
				local sidePose = CinematicMath.SideCamera(at, heading, progress, rule)
				if MODELLED then
					local base = sightBase()
					local targets = shipTargets(pose)
					sidePose = CinematicMath.LockedPose(shotLocks, "side", sidePose, function(designed: CinematicMath.Pose): CinematicMath.Pose
						return safeView(designed, at, targets, base)
					end)
					fadeOccluders(toVector(sidePose.eye), fanTargets(toVector(sidePose.eye), targets, m19.View.Corridor.Fan), base, nil, m19.View.Corridor.FanPad)
				end
				view = poseToCFrame(sidePose)
				view = shake(view, cfg.ShakeStuds.Brush * math.max(0, 1 - math.abs(progress - cfg.Branch.At) / 0.18))
			else -- skid
				if not touched and progress >= cfg.TouchAt then
					touched = true
					Builder.playSoundShaped((Sounds :: any)[cfg.Impact.Sound], cfg.Impact.Speed, cfg.Impact.Volume)
					dirt.Enabled = true
					if MODELLED then
						local sparks = contactSparks
						if sparks then
							sparks.Rate = particleRate(m19.Contact.SparkRate)
							sparks:Emit(math.min(Prefs.ParticleCount(m19.Contact.Sparks, false), Data.ParticleCap))
							task.delay(m19.Contact.SparkSeconds, function()
								sparks.Rate = 0
							end)
						end
						for ring = 1, m19.DustCloud.Rings do
							task.delay((ring - 1) * 0.25, function()
								dustPuff(ctx.props, Vector3.new(at.x, floorY + 1, at.z), m19.DustCloud.Count, m19.DustCloud.SizeTo, m19.DustCloud.Seconds)
							end)
						end
						lastDirt = Vector3.new(at.x, floorY, at.z)
						CrashFx.SoilRing(ctx.props, Vector3.new(at.x, floorY, at.z), floorY, false)
						CrashFx.Leaves(ctx.props, Vector3.new(at.x, floorY, at.z))
					end
					furrowFrom = Vector3.new(at.x, floorY + cfg.Furrow.Height, at.z)
					local made = chunk("CrashArrivalFurrow", Workspace, Vector3.new(cfg.Furrow.Width, cfg.Furrow.Height, 0.2), CFrame.new(furrowFrom), cfg.Furrow.Color, Enum.Material.Ground, false)
					furrow = made
					table.insert(ctx.props, made)
				end
				if touched then
					dirt.Rate = particleRate(cfg.Dirt.Rate) * (1 - progress)
					local pool = dirtPool
					if MODELLED and pool and progress < 0.85 then
						local here = Vector3.new(at.x, floorY, at.z)
						if (here - lastDirt).Magnitude >= m19.Spacing then
							lastDirt = here
							CrashFx.PushDirt(pool, here, Vector3.new(heading.x, 0, heading.z))
						end
					end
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
				if MODELLED and plate19 == nil and not plate19Landed and progress >= m19.Plate.DetachAt then
					-- Round 19C: the striped HullPlate group of the flying ship itself comes away; the bay it covered shows.
					local piece = WreckShip.PlateModel(ship)
					if piece then
						WreckShip.RevealHole(ship)
						piece.Parent = Workspace
						table.insert(ctx.props, piece)
						plate19 = piece
						plate19Start = now
						plate19From = piece:GetPivot()
						plate19Rest = plateEnd + Vector3.new(0, m19.Plate.Rest, 0)
						plate19Spin = random:NextNumber(m19.Plate.Turns[1], m19.Plate.Turns[2])
						plate19Yaw = random:NextNumber(-math.pi, math.pi)
						Builder.playSoundShaped((Sounds :: any)[m19.Plate.Sound], 1.3, 1)
					else
						plate19Landed = true -- no plate on this ship (a later stage): nothing to throw
					end
				end
				if not MODELLED and not plate and progress >= cfg.Plate.DetachAt then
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
				local widePose = CinematicMath.WideCamera(at, path.Rest, progress, rule)
				if MODELLED then
					local base = sightBase()
					local targets = shipTargets(pose)
					for _, extra in ipairs({ plate19Rest }) do
						table.insert(targets, extra)
					end
					widePose = CinematicMath.LockedPose(shotLocks, "wide", widePose, function(designed: CinematicMath.Pose): CinematicMath.Pose
						return safeView(designed, at, targets, base)
					end)
					-- The plate beat: when the plate tears loose the camera moves (a short ease) to a framing out to the side of the line from the bay to the pickup,
					-- far enough back that both ends and the arc are in frame, chosen ONCE for clear sight and held until the Moop shot.
					if plate19 ~= nil then
						local ps = m19.PlateShot
						if platePose == nil then
							local from3 = plate19From.Position
							local mid = (from3 + plate19Rest) / 2
							local line = plate19Rest - from3
							local flat = Vector3.new(line.X, 0, line.Z)
							local span = flat.Magnitude
							local side = if span > 1e-3 then Vector3.new(-flat.Z, 0, flat.X).Unit else Vector3.new(0, 0, 1)
							-- the side of the line the player's camp is on (the cinematic's wide eye) is the first try
							if (toVector(widePose.eye) - mid):Dot(side) < 0 then
								side = -side
							end
							-- a close framing: the eye stands ps.Distance-ish studs from the middle of the bay-to-pickup line so both ends and the arc are in frame
							local distance = math.clamp(span * ps.Back, ps.MinBack, ps.MaxBack)
							local focus = mid + Vector3.new(0, 1.5, 0)
							local plateTargets: { Vector3 } = { from3, mid + Vector3.new(0, 3, 0), plate19Rest + Vector3.new(0, 1, 0) }
							local best: CinematicMath.Pose = { eye = toTable(mid + side * distance + Vector3.new(0, distance * ps.Up, 0)), focus = toTable(focus) }
							local bestScore = math.huge
							for order, yaw in ipairs({ 0, 20, -20, 40, -40, 70, -70, 110, -110, 150, 180 }) do
								for _, scale in ipairs({ 1, 0.85, 1.15 }) do
									for _, rise in ipairs({ ps.Up, ps.Up * 1.8 }) do
										local turn = math.rad(yaw)
										local c, sn = math.cos(turn), math.sin(turn)
										local out = Vector3.new(side.X * c - side.Z * sn, 0, side.X * sn + side.Z * c) * (distance * scale)
										local eye = mid + out + Vector3.new(0, distance * rise, 0)
										local score = order * 0.3 + math.abs(scale - 1) * 6
										if SceneIndex.Near(eye, m19.View.EyePad, m19.View.EyeBelowSlack, function(part: BasePart): boolean
											return inBase(part, base)
										end) then
											score += 1000
										end
										for _, point in ipairs(plateTargets) do
											if rayBlocked(eye, point, base, false) then
												score += 10
											end
										end
										if score < bestScore then
											bestScore = score
											best = { eye = toTable(eye), focus = toTable(focus) }
										end
									end
								end
							end
							platePose = best
							platePoseFrom = widePose
						end
						local locked = platePose :: CinematicMath.Pose
						local u = math.clamp((now - plate19Start) / ps.EaseSeconds, 0, 1)
						widePose = CinematicMath.BlendPose(platePoseFrom :: CinematicMath.Pose, locked, u)
						camera.FieldOfView = ps.Fov
						targets = { plate19From.Position, plate19Rest + Vector3.new(0, 1, 0), plate19Rest + Vector3.new(0, 3, 0) }
					end
					fadeOccluders(toVector(widePose.eye), fanTargets(toVector(widePose.eye), targets, m19.View.Corridor.Fan), base, nil, m19.View.Corridor.FanPad)
				end
				view = poseToCFrame(widePose)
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
				if MODELLED then
					-- thin smoke hangs on from the dead engine; the settling cloud is the wide one
					setCharacterHidden(true)
					CrashFx.LingerSmoke(ctx.props, (finalPivot * CFrame.new(vec(cfg.Tails[failing]) - pivotLocal)).Position)
					dustPuff(ctx.props, rest - Vector3.new(0, pivotLocal.Y - 1, 0), m19.DustCloud.Count, m19.DustCloud.SizeTo, m19.DustCloud.Seconds)
				end
			end
			if not subjectChosen then
				subjectChosen = true
				subject = WildRenderer.NearestSpeciesPosition(cfg.MoopSpecies, rest, cfg.MoopSearchStuds)
			end
			local rule = cfg.HoldCamera
			local pose = CinematicMath.HoldCamera(path.Rest, wideEye, if subject then toTable(subject) else nil, progress, rule)
			local seat = seatView()
			local ease = CinematicMath.SeatEase(progress, if MODELLED then m19.SeatFrom else rule.SeatFrom)
			local holdFov = rule.Fov
			local moopPoint = moopGroundPoint
			if MODELLED and moopPoint then
				-- Round 19C: Moop framed large, the wreck behind it. The shot's eye is chosen ONCE (the first hold frame) and locked; occluders are hidden locally.
				local mc = m19.Moop
				-- the real alien's rendered height frames it (a fixed 3.2 studs made it 12% of the frame, not 30%)
				local measured = WildRenderer.RenderedHeight(Data.Round19B.MoopSpecies, moopPoint, mc.Facing.Radius)
				local mooHeight = math.clamp(measured or mc.Height, mc.MinHeight, mc.Height)
				local distance = CinematicMath.DistanceForFraction(mooHeight, mc.FrameFraction, rule.Fov)
				local player = root()
				local playerSide: Vector3 = if player then player.Position else toVector(wideEye)
				local mirrored = Vector3.new(2 * moopPoint.X - playerSide.X, moopPoint.Y, 2 * moopPoint.Z - playerSide.Z)
				local beat = m19.PlateBeat / timeline.hold
				local lookFraction = mc.LookSeconds / timeline.hold
				local moveProgress = math.clamp((progress - beat) / math.max(lookFraction, 1e-3), 0, 1)
				local body: { Vector3 } = { moopPoint + Vector3.new(0, m19.View.MoopHead, 0), moopPoint + Vector3.new(0, 0.6, 0) }
				for _, corridor in ipairs({ { 1.1, 0 }, { -1.1, 0 }, { 0, 1.1 }, { 0, -1.1 } }) do
					table.insert(body, moopPoint + Vector3.new(corridor[1], 1.6, corridor[2]))
				end
				local goal = CinematicMath.MoopHoldCamera(toTable(moopPoint), toTable(mirrored), wideEye, 1, distance, mooHeight * 0.5, mooHeight * 0.45, mc.Side)
				local base = sightBase()
				local locked = CinematicMath.LockedPose(shotLocks, "moop", goal, function(designed: CinematicMath.Pose): CinematicMath.Pose
					-- Candidate eyes about Moop at this distance (a ring of azimuths, two distances, two heights) are scored on the scene index:
					-- blocked sight lines to Moop's body, an eye inside or against scenery. The clearest wins, nearest the design on a tie; chosen once.
					local best: CinematicMath.Pose = designed
					local bestScore = math.huge
					local dx, dz = designed.eye.x - moopPoint.X, designed.eye.z - moopPoint.Z
					local focus = moopPoint + Vector3.new(0, mooHeight * 0.45, 0)
					for order, yaw in ipairs({ 0, 15, -15, 30, -30, 50, -50, 75, -75, 110, -110, 150, 180 }) do
						for _, scale in ipairs({ 1, 1.25 }) do
							for _, rise in ipairs({ 0, 1.2 }) do
								local turn = math.rad(yaw)
								local c, sn = math.cos(turn), math.sin(turn)
								local eye = Vector3.new(moopPoint.X + (dx * c - dz * sn) * scale, designed.eye.y + rise, moopPoint.Z + (dx * sn + dz * c) * scale)
								local score = order * 0.2 + (scale - 1) * 4 + rise
								if SceneIndex.Near(eye, m19.View.EyePad, m19.View.EyeBelowSlack, function(part: BasePart): boolean
									return inBase(part, base)
								end) then
									score += 1000
								end
								for _, point in ipairs(body) do
									if rayBlocked(eye, point, base, false) then
										score += 10
									end
								end
								if score < bestScore then
									bestScore = score
									best = { eye = toTable(eye), focus = toTable(focus) }
								end
							end
						end
					end
					return best
				end)
				if not facingSet then
					facingSet = true
					WildRenderer.SetFacing(Data.Round19B.MoopSpecies, moopPoint, mc.Facing.Radius, toVector(locked.eye), mc.Facing.YawOffsetDegrees)
				end
				if progress < beat then
					-- the plate beat: hold the wide eye on the plate's resting place
					pose = platePose or { eye = wideEye, focus = toTable(plate19Rest) }
				else
					local fromPose: CinematicMath.Pose = platePose or { eye = wideEye, focus = toTable(plate19Rest) }
					pose = CinematicMath.BlendPose(fromPose, { eye = locked.eye, focus = toTable(moopPoint + Vector3.new(0, mooHeight * 0.45, 0)) }, moveProgress)
				end
				-- foliage, props and blossoms between the lens and Moop go (the whole hold, every frame); Moop's own parts never do
				fadeOccluders(toVector(pose.eye), body, base, moopPoint + Vector3.new(0, 1.2, 0), m19.View.Corridor.MoopPad)
				local standing = standIn
				if standing then
					CrashFx.PoseStandIn(standing, progress)
				end
				local finalView = endView
				seat = if finalView then finalView.pose else seat
				holdFov = rule.Fov
				if progress > m19.CaptionClearAt and not captionCleared then
					captionCleared = true
					caption.Text = ""
				end
			end
			if seat and ease > 0 then
				if MODELLED then
					-- Round 19C: a short smoothed arc into the player's view that rises over, and stays clear of, the avatar (never at ground level, never through it)
					local avatar = root()
					local hb = m19.Handback
					local avoid = if avatar then toTable(avatar.Position + Vector3.new(0, 2, 0)) else nil
					pose = CinematicMath.ArcBlend(pose, seat, ease, hb.Lift, avoid, hb.AvoidRadius)
					-- the lens is never inside or against a part on the way: lift it until it is clear, and hide what it still passes within a stud of
					local armBase = sightBase()
					local eye3 = toVector(pose.eye)
					for _ = 1, 6 do
						if not SceneIndex.Near(eye3, m19.View.EyePad, m19.View.EyeBelowSlack, function(part: BasePart): boolean
							return inBase(part, armBase)
						end) then
							break
						end
						eye3 += Vector3.new(0, 1.5, 0)
					end
					pose = { eye = toTable(eye3), focus = pose.focus }
					fadeOccluders(eye3, if avoid then { toVector(avoid), toVector(pose.focus) } else { toVector(pose.focus) }, armBase, nil, 1.0)
					-- the avatar returns only once the lens is clear of it (never filling the frame for a frame): at the arc's avoid radius, or at the very end
					if characterHidden and avoid ~= nil and (toVector(pose.eye) - toVector(avoid)).Magnitude >= hb.AvoidRadius - 0.05 then
						setCharacterHidden(false)
					elseif characterHidden and avoid == nil then
						setCharacterHidden(false)
					end
				else
					pose = CinematicMath.BlendPose(pose, seat, ease)
				end
			end
			local endFov = if MODELLED and endView then (endView :: EndView).fov else ctx.startFov
			camera.FieldOfView = holdFov + (endFov - holdFov) * ease
			view = poseToCFrame(pose)
			local pool = dirtPool
			if MODELLED and pool and progress > 0.5 and not dirtFaded then
				dirtFaded = true
				CrashFx.FadeDirt(pool, cfg.Furrow.FadeSeconds)
			end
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
		local thrown = plate19
		if thrown then
			-- Round 19C: a pure ballistic throw (CinematicMath.PlateAt) that is exactly on the pickup at the end, tumbling flat, then small hops.
			local pc = m19.Plate
			local t = now - plate19Start
			local p = CinematicMath.PlateAt(toTable(plate19From.Position), toTable(plate19Rest), pc.Seconds, pc.Gravity, t)
			local tumble = CinematicMath.PlateTumble(t, pc.Seconds, plate19Spin)
			local bounce = CinematicMath.PlateBounce(t - pc.Seconds, pc.Bounce.Seconds, pc.Bounce.Height)
			local restRotation = CFrame.Angles(0, plate19Yaw, 0) * CFrame.Angles(math.rad(-90), 0, 0)
			local spinRotation = CFrame.Angles(tumble, 0, 0) * restRotation
			local blend = math.clamp(t / (pc.Seconds * 0.2), 0, 1)
			local rotation = plate19From.Rotation:Lerp(spinRotation, blend)
			thrown:PivotTo(CFrame.new(p.x, p.y + bounce, p.z) * rotation)
			if t < pc.Seconds and now - plateTrailAt >= pc.Trail.Every then
				plateTrailAt = now
				dustPuff(ctx.props, Vector3.new(p.x, p.y, p.z), pc.Trail.Count, pc.Trail.SizeTo, pc.Trail.Seconds)
			end
			if t >= pc.Seconds and not plate19Landed then
				plate19Landed = true
				dustPuff(ctx.props, plateEnd, pc.LandDust)
				Builder.playSoundShaped((Sounds :: any)[cfg.Impact.Sound], cfg.Impact.Speed * 1.4, cfg.Impact.Volume * 0.6)
			end
		end
		camera.CFrame = view
		ctx.reveal()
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
	-- Round 19C closeout: once per session and only for this client (the module is client-local, so another player's arrival never reaches it); a respawn
	-- or a repeat call after the run ended never takes the camera back.
	if not CinematicMath.ArrivalMayStart(true, activeFinish ~= nil, MODELLED and hasEnded, true) then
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
	local highlightModes: { { highlight: Highlight, mode: Enum.HighlightDepthMode } } = {} -- Round 19C: outlines that drew through walls for the run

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
		for _, saved in ipairs(highlightModes) do
			if saved.highlight.Parent then
				saved.highlight.DepthMode = saved.mode
			end
		end
		table.clear(highlightModes)
		if characterHidden then
			setCharacterHidden(false)
		end
		restoreOccluders()
		SceneIndex.Clear()
		WildRenderer.SetFacing(nil, nil, nil, nil, nil)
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
			local view: EndView? = nil
			if MODELLED and at then
				-- Round 19C: every way out lands on the same first-encounter view: the avatar turned to its facing, the camera where the solver put it.
				local wreckAt = CampRenderer.ShipPosition()
				local hull = CampRenderer.WreckHull()
				view = computeEndView(wreckAt, if hull then hull.Position.Y else wreckAt.Y, {}, nil)
			end
			if view and at then
				at.CFrame = CFrame.lookAt(at.Position, at.Position + view.dir)
				cam.FieldOfView = view.fov
				cam.CFrame = poseToCFrame(view.pose)
			elseif at then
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
		-- Round 19C closeout: the objective card reads this (UI/TutorialHint): watched to the end shows the first action, a skip shows the premise.
		localPlayer:SetAttribute("ArrivalWatched", MODELLED and not skipped)
		endedEvent:Fire(skipped)
		if onDone then
			onDone(skipped)
		end
	end

	local function claimedCancel()
		if not ended then
			print("[AlienGame] CrashArrival: ended by a camera cancel (a catch, Leave or a launch took the camera)")
		end
		finish(true)
	end
	if not CameraDirector.Claim(claimedCancel) then
		return false
	end
	claimed = true
	activeFinish = finish
	local preShot = false -- true from the watchdog's start until the first shot begins

	if MODELLED then
		-- Round 19C watchdog: an interrupted arrival (character removed, window unfocused, frames stalled, a run that never ends) finishes at once on
		-- the same end state as a skip, so the camera is never left Scriptable (data/CrashArrival Round19C.Watchdog).
		local dog = Data.Round19C.Watchdog
		local lastFrame = os.clock()
		local startedAt = lastFrame
		local goneSince: number? = nil
		local seenRoot = false
		preShot = true
		table.insert(connections, RunService.RenderStepped:Connect(function()
			lastFrame = os.clock()
		end))
		task.spawn(function()
			while not ended do
				task.wait(0.25)
				local now = os.clock()
				-- "Removed" needs a character that was there: the arrival can start before the first spawn finishes.
				if root() ~= nil then
					seenRoot = true
					goneSince = nil
				elseif seenRoot and goneSince == nil and not preShot then
					-- Only once the shots run. Before them the character can be replaced while the avatar loads (the first Play after the place
					-- was opened: seen 2026-12-28, "character gone true ... 4s run" ended the arrival behind the loading screen, three runs lost
					-- their opening to this). The wait below handles a missing character there.
					goneSince = now
				end
				local gone = goneSince
				if not ended and ((gone ~= nil and now - gone > dog.NoCharacterSeconds) or now - lastFrame > dog.StallSeconds or now - startedAt > dog.MaxSeconds) then
					print(("[AlienGame] CrashArrival: watchdog ended the arrival (character gone %s, %.1fs since a frame, %.0fs run)"):format(tostring(gone ~= nil), now - lastFrame, now - startedAt))
					finish(true)
				end
			end
		end)
	end

	task.spawn(function()
		if MODELLED and whiteGui == nil then
			-- Round 19C: an opaque cover from the first moment (under the loading screen), so the plain camp view never flashes before the chase shot.
			-- It is the loading screen's own night colour (data CoverColor), never white: the loader fades (0.4 s) onto this and this fades (0.2 s) onto the
			-- first shot. The recorded 0.7 s of white was this cover when it was Theme.Colors.White.
			local gui, frame = buildWhite()
			frame.BackgroundColor3 = Theme.Block.Trough -- the loading screen's own night colour (Round19C.CoverColor names it)
			frame.BackgroundTransparency = 0
			whiteGui, whiteFrame = gui, frame
		end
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
		-- One-time index of the scenery's boxes (CanQuery-off parts are invisible to raycasts), built behind the cover before the first shot.
		if MODELLED then
			local centre = CampRenderer.ShipPosition()
			local view = Data.Round19C.View
			SceneIndex.Build(centre, view.IndexRadius, view.IndexChunk)
			if ended then
				SceneIndex.Clear()
			end
			-- scenery that streams in or moves after this is caught by the watcher and by a refresh every few seconds while the arrival runs
			task.spawn(function()
				while not ended do
					task.wait(view.IndexRefreshSeconds)
					if not ended then
						SceneIndex.Build(centre, view.IndexRadius, view.IndexChunk)
						if ended then
							SceneIndex.Clear()
						end
					end
				end
			end)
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
		-- the character can be between two spawns at this very moment (see the watchdog's note): give it a short second wait
		local again = os.clock() + Data.RewaitForCharacterSeconds
		while not ended and not at and os.clock() < again do
			task.wait(0.1)
			at = root()
		end
		if ended then
			return
		end
		cam = Workspace.CurrentCamera
		local camera = cam
		if not at or not camera then
			-- never silent: this path cost two runs their opening before it was found (see data WaitForCharacterSeconds)
			print(("[AlienGame] CrashArrival: not played (character %s, camera %s after the waits)"):format(tostring(at ~= nil), tostring(camera ~= nil)))
			finish(true)
			return
		end
		if not MODELLED then
			task.wait(Data.StartDelaySeconds)
		end
		if ended then
			return
		end
		at = root()
		if not at then
			print("[AlienGame] CrashArrival: not played (character gone after the start delay)")
			finish(true)
			return
		end
		preShot = false -- from here a missing character is an interruption (the watchdog's rule)
		local reduced = Prefs.ReducedMotion()
		startFov = camera.FieldOfView
		local wreck = CampRenderer.ShipPosition()
		local rootStart = at.Position
		if whiteGui == nil then
			whiteGui, whiteFrame = buildWhite()
		end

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

		if MODELLED then
			-- Outlines (the trainee Moop's) must not draw through occluders during the cinematic; finish restores them.
			for _, descendant in ipairs(Workspace:GetDescendants()) do
				if descendant:IsA("Highlight") and descendant.DepthMode == Enum.HighlightDepthMode.AlwaysOnTop then
					table.insert(highlightModes, { highlight = descendant, mode = descendant.DepthMode })
					descendant.DepthMode = Enum.HighlightDepthMode.Occluded
				end
			end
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
		-- A second camera writer, measured 2026-12-28: when the character had only just spawned, the engine put the camera back to Custom 0.09 s after the
		-- line above (its reset for a new character). The shots still showed (this module writes the frame every render step) but the default camera
		-- ran underneath all the way through, so the hand-over landed on ITS view (Moop straight behind the avatar) instead of the solved one. The
		-- arrival owns the camera until finish(): any change away from Scriptable is put back. finish() disconnects this before it hands over.
		table.insert(connections, camera:GetPropertyChangedSignal("CameraType"):Connect(function()
			if not ended and camera.CameraType ~= Enum.CameraType.Scriptable then
				camera.CameraType = Enum.CameraType.Scriptable
			end
		end))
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
			local revealed = false
			local ok, err = pcall(if reduced then playReduced else playStaged, {
				reveal = function()
					local cover = whiteFrame
					if MODELLED and cover and not revealed then
						revealed = true
						TweenService:Create(cover, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
					end
				end,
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
