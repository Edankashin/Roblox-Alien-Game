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

local CrashArrival = {}

local localPlayer = Players.LocalPlayer
local random = Random.new()
local endedEvent = Instance.new("BindableEvent")
CrashArrival.Ended = endedEvent.Event :: RBXScriptSignal
local hasEnded = false
local activeFinish: ((skipped: boolean) -> ())? = nil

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
	rootStart: Vector3,
	props: { Instance }, -- everything made here goes in; the caller's finish destroys it on any path
	isEnded: () -> boolean,
	setWhite: (alpha: number) -> (), -- 0 clear .. 1 full white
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

-- Red strips along the screen edges that fade inward; shown only through the failure shot.
local function buildWarning(): (ScreenGui, { Frame })
	local cfg = Data.Round19B.Warning
	local gui = Builder.screen("CrashArrivalWarning", cfg.GuiOrder)
	gui.Enabled = false
	local e = cfg.EdgeScale
	local strips: { Frame } = {}
	local layouts = {
		{ pos = UDim2.fromScale(0, 0), size = UDim2.fromScale(1, e), rot = 90 },
		{ pos = UDim2.fromScale(0, 1 - e), size = UDim2.fromScale(1, e), rot = 270 },
		{ pos = UDim2.fromScale(0, 0), size = UDim2.fromScale(e, 1), rot = 0 },
		{ pos = UDim2.fromScale(1 - e, 0), size = UDim2.fromScale(e, 1), rot = 180 },
	}
	for index, layout in ipairs(layouts) do
		local strip = Instance.new("Frame")
		strip.Name = "Edge" .. index
		strip.BackgroundColor3 = Theme.Colors.Close
		strip.BackgroundTransparency = cfg.High
		strip.BorderSizePixel = 0
		strip.Active = false
		strip.Position = layout.pos
		strip.Size = layout.size
		strip.Parent = gui
		local fade = Instance.new("UIGradient")
		fade.Rotation = layout.rot
		fade.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
		fade.Parent = strip
		table.insert(strips, strip)
	end
	return gui, strips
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

-- Runs the three shots and the impact. Returns when the moment is over (or ended early); the caller finishes. Errors are the caller's to catch.
local function playStaged(ctx: StagedContext): string?
	local cfg = Data.Round19B
	local camera, wreck = ctx.camera, ctx.wreck
	local timeline: CinematicMath.StagedTimeline = cfg.Timeline
	local total = CinematicMath.StagedTotal(timeline)
	local path: CinematicMath.StagedPath = {
		CruiseStart = toTable(wreck + vec(cfg.Path.CruiseStart)),
		CruiseEnd = toTable(wreck + vec(cfg.Path.CruiseEnd)),
		FailureControl = toTable(wreck + vec(cfg.Path.FailureControl)),
		FlightStart = toTable(wreck + vec(cfg.Path.FlightStart)),
		FlightControl = toTable(wreck + vec(cfg.Path.FlightControl)),
		Rest = toTable(wreck + vec(cfg.Path.Rest)),
		FailPower = cfg.FailPower,
		FlightPower = cfg.FlightPower,
	}
	local c = Data.Colors

	-- The one ship: the data/WreckShip pieces at the fully repaired stage, posed with PivotTo.
	local ship = WreckShip.BuildFlightModel(cfg.StageShown, vec(cfg.PivotLocal))
	table.insert(ctx.props, ship)
	local hull = ship.PrimaryPart :: BasePart
	local tail = Instance.new("Attachment")
	tail.Name = "Tail"
	tail.Position = vec(cfg.TailLocal) - vec(cfg.PivotLocal)
	tail.CFrame = CFrame.new(tail.Position) * CFrame.Angles(0, 0, math.rad(-90)) -- its Top faces the tail (+X)
	tail.Parent = hull
	local exhaust = emitter(tail, "Exhaust", Data.Sparks.Texture, cfg.Exhaust.Color, cfg.Exhaust.Rate, true)
	exhaust.LightEmission = 1
	exhaust.Lifetime = NumberRange.new(cfg.Exhaust.Lifetime)
	exhaust.Speed = NumberRange.new(cfg.Exhaust.Speed * 0.6, cfg.Exhaust.Speed)
	exhaust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, cfg.Exhaust.SizeFrom), NumberSequenceKeypoint.new(1, cfg.Exhaust.SizeTo) })
	exhaust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	exhaust.SpreadAngle = Vector2.new(6, 6)
	exhaust.EmissionDirection = Enum.NormalId.Top
	local trail = emitter(tail, "TrailSmoke", Data.Smoke.Texture, cfg.TrailSmoke.Color, cfg.TrailSmoke.Rate, false)
	trail.Lifetime = NumberRange.new(cfg.TrailSmoke.Lifetime * 0.8, cfg.TrailSmoke.Lifetime)
	trail.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, cfg.TrailSmoke.SizeFrom), NumberSequenceKeypoint.new(1, cfg.TrailSmoke.SizeTo) })
	trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	trail.Speed = NumberRange.new(Data.Smoke.Speed)
	trail.SpreadAngle = Vector2.new(20, 20)
	trail.Rotation = NumberRange.new(0, 360)
	local sparks = emitter(tail, "FailSparks", Data.Sparks.Texture, c.Spark, Data.Sparks.Rate, false)
	sparks.LightEmission = 1
	sparks.Lifetime = NumberRange.new(Data.Sparks.Lifetime)
	sparks.Speed = NumberRange.new(Data.Sparks.Speed * 0.5, Data.Sparks.Speed)
	sparks.Size = NumberSequence.new(Data.Sparks.Size)
	sparks.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	sparks.SpreadAngle = Vector2.new(40, 40)
	ship:PivotTo(CFrame.new(Vector3.new(path.CruiseStart.x, path.CruiseStart.y, path.CruiseStart.z)))
	ship.Parent = Workspace

	local warnGui, strips = buildWarning()
	table.insert(ctx.props, warnGui)
	local captionGui, caption = buildCaption()
	table.insert(ctx.props, captionGui)

	-- The ground camera of the flight and impact (the first version's, unchanged but for the follow weight).
	local cameraBase = ctx.rootStart + vec(Data.CameraOffset)
	local toWreck = wreck - cameraBase
	local dollyDir = if toWreck.Magnitude > 1e-3 then Vector3.new(toWreck.X, 0, toWreck.Z).Unit else Vector3.new(0, 0, -1)

	local shakeOn = Prefs.ScreenShake()
	local flashesOn = Prefs.Flashes()
	local bangFired = false
	local impactFired = false
	local shipAlive = true
	local shownCaption = 0
	local started = os.clock()

	while not ctx.isEnded() do
		local elapsed = os.clock() - started
		local phase, progress = CinematicMath.StagedPhase(elapsed, timeline)
		if phase == "done" or elapsed > total + cfg.MaxExtraSeconds then
			break
		end
		local captionIndex = CinematicMath.StagedCaption(phase)
		if (captionIndex or 0) ~= shownCaption then
			shownCaption = captionIndex or 0
			local key = if captionIndex then cfg.Captions[({ "cruise", "failure", "flight" })[captionIndex]] else nil
			caption.Text = if key then (Strings :: any)[key] else ""
		end

		local view = camera.CFrame
		if shipAlive and (phase == "cruise" or phase == "failure" or phase == "flight") then
			local at = CinematicMath.StagedShipPosition(elapsed, timeline, path)
			local heading = CinematicMath.StagedShipHeading(elapsed, timeline, path)
			local position = Vector3.new(at.x, at.y, at.z)
			local roll = CinematicMath.StagedShipRoll(elapsed, timeline, cfg.FailRollDegrees, cfg.RollDegrees)
			ship:PivotTo(CFrame.lookAt(position, position + Vector3.new(heading.x, heading.y, heading.z)) * CFrame.Angles(0, 0, math.rad(roll)) * CFrame.Angles(0, math.rad(cfg.NoseYawDegrees), 0))
			if phase == "cruise" then
				local pose = CinematicMath.CruiseCamera(at, heading, progress, cfg.CruiseCamera)
				camera.FieldOfView = cfg.CruiseCamera.Fov
				view = CFrame.lookAt(Vector3.new(pose.eye.x, pose.eye.y, pose.eye.z), Vector3.new(pose.focus.x, pose.focus.y, pose.focus.z))
			elseif phase == "failure" then
				if not bangFired then
					bangFired = true
					Builder.playSound((Sounds :: any)[cfg.Sounds.Bang])
					Builder.playSound((Sounds :: any)[cfg.Sounds.Alarm])
					trail.Enabled = true
					sparks.Enabled = true
					exhaust.Rate = particleRate(cfg.Exhaust.SputterRate)
					warnGui.Enabled = true
					if flashesOn then
						local bang = Instance.new("Part")
						bang.Name = "CrashArrivalBang"
						bang.Shape = Enum.PartType.Ball
						bang.Anchored = true
						bang.CanCollide = false
						bang.CanQuery = false
						bang.CanTouch = false
						bang.CastShadow = false
						bang.Material = Enum.Material.Neon
						bang.Color = Props.Colour(c.Flash)
						bang.Size = Vector3.one * cfg.BangFlash.StartSize
						bang.Transparency = Data.Flash.Transparency
						bang.CFrame = tail.WorldCFrame
						bang.Parent = Workspace
						table.insert(ctx.props, bang)
						TweenService:Create(bang, TweenInfo.new(cfg.BangFlash.Seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Size = Vector3.one * cfg.BangFlash.EndSize,
							Transparency = 1,
						}):Play()
						task.delay(cfg.BangFlash.Seconds, function()
							bang:Destroy()
						end)
					end
				end
				local pose = CinematicMath.FailureCamera(at, heading, toTable(wreck), progress, cfg.FailureCamera)
				camera.FieldOfView = cfg.FailureCamera.Fov
				view = CFrame.lookAt(Vector3.new(pose.eye.x, pose.eye.y, pose.eye.z), Vector3.new(pose.focus.x, pose.focus.y, pose.focus.z))
				if shakeOn then
					local amplitude = cfg.FailShakeStuds * progress
					view = view * CFrame.new(random:NextNumber(-amplitude, amplitude), random:NextNumber(-amplitude, amplitude), 0)
				end
				local alpha = if flashesOn then CinematicMath.WarningTransparency(elapsed - timeline.cruise, cfg.Warning.Hz, cfg.Warning.Low, cfg.Warning.High) else cfg.Warning.High
				for _, strip in ipairs(strips) do
					strip.BackgroundTransparency = alpha
				end
			else
				warnGui.Enabled = false
				camera.FieldOfView = Data.CameraFov
				local eye = cameraBase + dollyDir * (Data.CameraDollyStuds * progress)
				local focus = (wreck + Vector3.new(0, Data.LookAtWreckLift, 0)):Lerp(position, cfg.FlightLookFollowShuttle)
				view = CFrame.lookAt(eye, focus)
			end
		else
			warnGui.Enabled = false
			if not impactFired then
				impactFired = true
				Workspace:SetAttribute("ArrivalWreckHidden", false)
				shipAlive = false
				ship:Destroy()
				for _, made in ipairs(impactEffects(wreck + vec(Data.Rest))) do
					table.insert(ctx.props, made)
				end
			end
			camera.FieldOfView = Data.CameraFov
			local eye = cameraBase + dollyDir * Data.CameraDollyStuds
			local focus = wreck + Vector3.new(0, Data.LookAtWreckLift * 0.5, 0)
			view = CFrame.lookAt(eye, focus)
			if phase == "impact" and shakeOn then
				local amplitude = Data.ShakeStuds * (1 - progress)
				view = view * CFrame.new(random:NextNumber(-amplitude, amplitude), random:NextNumber(-amplitude, amplitude), 0)
			end
			if phase == "dip" then
				ctx.setWhite(progress)
			end
		end
		camera.CFrame = view
		RunService.RenderStepped:Wait()
	end
	if shipAlive and ship.Parent then
		ship:Destroy()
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
		for _, name in ipairs(Data.SkipKeys) do
			local code = (Enum.KeyCode :: any)[name]
			if code then
				skipCodes[code] = true
			end
		end
		table.insert(connections, UserInputService.InputBegan:Connect(function(input: InputObject)
			if skipCodes[input.KeyCode] and UserInputService:GetFocusedTextBox() == nil then
				finish(true)
			end
		end))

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

		if reduced then
			-- A calm cut straight to D2: white clears over the seat.
			local cover = whiteFrame
			if cover then
				cover.BackgroundTransparency = 0
			end
			finish(false)
			return
		end

		Workspace:SetAttribute("ArrivalWreckHidden", true) -- until the impact
		if Flags.Round19B then
			-- The staged sequence with the one spacecraft. Any error ends the moment cleanly (camera, controls and effects restored).
			local ok, err = pcall(playStaged, {
				camera = camera,
				wreck = wreck,
				rootStart = rootStart,
				props = props,
				isEnded = function()
					return ended
				end,
				setWhite = function(alpha: number)
					local frame = whiteFrame
					if frame then
						frame.BackgroundTransparency = 1 - alpha
					end
				end,
			})
			if not ok then
				warn("CrashArrival: staged sequence failed: " .. tostring(err))
				finish(true)
				return
			end
			if not ended then
				local frame = whiteFrame
				if frame then
					frame.BackgroundTransparency = 0
				end
				finish(false)
			end
			return
		end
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
