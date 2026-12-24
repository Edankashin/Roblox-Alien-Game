--!strict
-- StarterPlayerScripts.Client.World.FxLayers: the white-layer effect library (data/FxLayers, Shared/FxLayerMath). Five layer kinds
-- (ring, sparks, glow, motes, energy beam) are drawn white and tinted per play, combined by the recipe of a rarity tier ("Bob" has
-- its own plain one). FxLayers.Play(recipeOrTier, target, tint?) resolves the recipe under the player's Particles, Reduced Motion
-- and Flashes settings and the particle budgets, then draws it on a pooled stage part under Workspace.ClientVfx that recycles
-- itself when the last layer ends. target is a CFrame, a BasePart or an Attachment. Pure presentation: callers hold the real
-- result (a catch, a reveal) and only ask for the look. Not wired to the game yet (see the Round 16 audio/vfx review for the
-- call sites). Studio only: the Workspace attribute DevFxPreview (a tier or recipe name) plays that recipe 12 studs in front of
-- the camera, then clears itself.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Data = Shared:WaitForChild("data")
local FxLayerMath = require(Shared:WaitForChild("FxLayerMath"))
local FxData = require(Data:WaitForChild("FxLayers"))
local Icons = require(Data:WaitForChild("Icons"))
local TierData = require(Data:WaitForChild("Tiers"))
local Theme = require(Shared:WaitForChild("Theme"))
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))
local SpriteGuard = require(script.Parent:WaitForChild("SpriteGuard"))

local FxLayers = {}

type Stage = {
	part: Part,
	emitters: { ParticleEmitter }, -- one per layer slot, made on first use
	beam: Beam,
	particles: number,
}

local FOLDER_NAME = "ClientVfx"
local PREVIEW_DISTANCE = 12
local ATTRIBUTE = "DevFxPreview"
local WHITE = Theme.Colors.White -- the layers are drawn white; the tint multiplies it

local pool: { Stage } = {}
local liveCount = 0
local liveParticles = 0

local function folder(): Folder
	local existing = Workspace:FindFirstChild(FOLDER_NAME)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local created = Instance.new("Folder")
	created.Name = FOLDER_NAME
	created.Parent = Workspace
	return created
end

local function newStage(): Stage
	local part = Instance.new("Part")
	part.Name = "FxLayers"
	part.Size = Vector3.one
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	local top = Instance.new("Attachment")
	top.Name = "Top"
	top.Position = Vector3.new(0, 7, 0)
	top.Parent = part
	local base = Instance.new("Attachment")
	base.Name = "Base"
	base.Parent = part
	local beam = Instance.new("Beam")
	beam.Attachment0 = base
	beam.Attachment1 = top
	beam.FaceCamera = true
	beam.Segments = 12
	beam.Color = ColorSequence.new(WHITE)
	beam.LightEmission = 1
	beam.Enabled = false
	beam.Parent = part
	return { part = part, emitters = {}, beam = beam, particles = 0 }
end

local function takeStage(): Stage?
	if liveCount >= FxData.Budget.MaxLive then
		return nil
	end
	local stage = table.remove(pool) or newStage()
	liveCount += 1
	return stage
end

local function release(stage: Stage)
	for _, e in stage.emitters do
		e.Enabled = false
		e:Clear()
	end
	stage.beam.Enabled = false
	stage.part.Parent = nil
	liveCount = math.max(0, liveCount - 1)
	liveParticles = math.max(0, liveParticles - stage.particles)
	stage.particles = 0
	if #pool < FxData.Budget.Pool then
		table.insert(pool, stage)
	else
		stage.part:Destroy()
	end
end

local function fade(start: number): NumberSequence
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, start), NumberSequenceKeypoint.new(1, 1) })
end

local function emitterFor(stage: Stage, slot: number): ParticleEmitter
	local existing = stage.emitters[slot]
	if existing then
		return existing
	end
	local e = Instance.new("ParticleEmitter")
	e.Enabled = false
	e.Rate = 0
	e.EmissionDirection = Enum.NormalId.Top
	e.Parent = stage.part
	stage.emitters[slot] = e
	return e
end

local function tintOf(mix: number, tint: Color3): Color3
	return WHITE:Lerp(tint, mix)
end

-- Draws one resolved layer on the stage: configures the slot's emitter (or the beam) and fires it at `layer.delay`.
local function drawLayer(stage: Stage, slot: number, layer: FxLayerMath.Resolved, tint: Color3)
	local spec = FxData.Kinds[layer.form]
	local color = tintOf(layer.tintMix, tint)
	if layer.form == "energy" then
		local beam = stage.beam
		beam.Color = ColorSequence.new(color)
		beam.Transparency = fade(spec.transparencyStart)
		beam.Width0 = layer.size * 0.12
		beam.Width1 = 0
		beam.CurveSize0 = 2
		beam.CurveSize1 = -2
		task.delay(layer.delay, function()
			if stage.part.Parent == nil then
				return
			end
			beam.Enabled = true
			TweenService:Create(beam, TweenInfo.new(layer.life, Enum.EasingStyle.Sine), { CurveSize0 = -2, CurveSize1 = 2, Width0 = 0 }):Play()
			task.delay(layer.life, function()
				beam.Enabled = false
			end)
		end)
		return
	end
	local e = emitterFor(stage, slot)
	e.Color = ColorSequence.new(color)
	e.Lifetime = NumberRange.new(layer.life)
	e.LightEmission = spec.lightEmission
	e.Orientation = Enum.ParticleOrientation.FacingCamera
	e.Acceleration = Vector3.zero
	e.Drag = 0
	e.Speed = NumberRange.new(0)
	e.SpreadAngle = Vector2.zero
	e.Rotation = NumberRange.new(0)
	local transparencyStart = spec.transparencyStart
	if layer.form == "ring" then
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, layer.size) })
	elseif layer.form == "sparks" then
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, layer.size), NumberSequenceKeypoint.new(1, 0) })
		e.Speed = NumberRange.new(layer.speed * 0.6, layer.speed)
		e.SpreadAngle = Vector2.new(360, 360)
		e.Drag = 2
		e.Rotation = NumberRange.new(0, 360)
	elseif layer.form == "glow" then
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, layer.size * 0.5), NumberSequenceKeypoint.new(1, layer.size) })
		if layer.soft then
			transparencyStart = 1 - (1 - transparencyStart) * FxData.Budget.GlowSoftFactor
		end
	else -- motes
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, layer.size), NumberSequenceKeypoint.new(1, 0) })
		e.Speed = NumberRange.new(0.5, 1.5)
		e.SpreadAngle = Vector2.new(60, 60)
		e.Acceleration = Vector3.new(0, layer.speed, 0)
	end
	e.Transparency = fade(transparencyStart)
	local id = Icons.Particles[spec.sprite] or 0
	SpriteGuard.Apply(e, id)
	task.delay(layer.delay, function()
		if stage.part.Parent == nil then
			return
		end
		if layer.form == "motes" then
			local window = layer.life * 0.5
			e.Rate = layer.count / window
			e.Enabled = true
			task.delay(window, function()
				e.Enabled = false
			end)
		else
			e:Emit(layer.count)
		end
	end)
end

local function frameOf(target: CFrame | BasePart | Attachment): CFrame
	if typeof(target) == "CFrame" then
		return target
	elseif typeof(target) == "Instance" and target:IsA("Attachment") then
		return target.WorldCFrame
	end
	return (target :: BasePart).CFrame
end

-- The recipe key for a tier or recipe name (also accepts a species id with its own recipe, e.g. "Bob").
local function recipeKey(recipeOrTier: string): string
	if FxData.Recipes[recipeOrTier] ~= nil then
		return recipeOrTier
	end
	return FxLayerMath.RecipeName(recipeOrTier, nil)
end

-- Plays `recipeOrTier` at `target` tinted `tint` (the tier colour when nil; white-ish for Bob). Answers whether anything started.
function FxLayers.Play(recipeOrTier: string, target: CFrame | BasePart | Attachment, tint: Color3?): boolean
	local name = recipeKey(recipeOrTier)
	local resolved = FxLayerMath.Resolve(name, {
		particleScale = Prefs.ParticleScale(),
		reducedMotion = Prefs.ReducedMotion(),
		flashes = Prefs.Flashes(),
		liveParticles = liveParticles,
	})
	if #resolved.layers == 0 then
		return false
	end
	local stage = takeStage()
	if stage == nil then
		return false
	end
	local tier = TierData.Tiers[name]
	local color: Color3 = tint or (if tier then Theme.Hex(tier.color) else WHITE)
	stage.particles = resolved.particles
	liveParticles += resolved.particles
	stage.part.CFrame = frameOf(target)
	stage.part.Parent = folder()
	for slot, layer in resolved.layers do
		drawLayer(stage, slot, layer, color)
	end
	task.delay(resolved.seconds + FxData.Budget.Slack, function()
		release(stage)
	end)
	return true
end

if RunService:IsStudio() then
	Workspace:GetAttributeChangedSignal(ATTRIBUTE):Connect(function()
		local name = Workspace:GetAttribute(ATTRIBUTE)
		local camera = Workspace.CurrentCamera
		if type(name) == "string" and name ~= "" and camera then
			Workspace:SetAttribute(ATTRIBUTE, "")
			FxLayers.Play(name, camera.CFrame * CFrame.new(0, 0, -PREVIEW_DISTANCE))
		end
	end)
end

return FxLayers
