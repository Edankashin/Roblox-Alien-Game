--!strict
-- StarterPlayerScripts.Client.World.WreckShip (Round 18, Flags.Round18): builds the wrecked shuttle of data/WreckShip from anchored Parts, the
-- ship the player repairs on the camp's build pad in World 1. CampRenderer builds it under the (invisible) landing slab, so the launch lift
-- (which tweens every descendant of the slab) carries it. Stage = modules installed (0 wreck .. 5 complete); SetStage adds, removes and
-- re-skins only the pieces that changed (a short pop-in, none under Reduced Motion), eases the hull level, and sets the smoke. `assembling`
-- (1..5, or nil) shows the scaffold outline of that module's place, breathing. Hop sends one real gold bit into the ship fund crate.
-- Presentation only: nothing here decides anything; every call is driven by CampRenderer from the server's profile.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Props = require(Shared:WaitForChild("Props"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("WreckShip"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local WreckShipModel = require(Shared:WaitForChild("WreckShipModel"))
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))

local WreckShip = {}

type Piece = Data.Piece

-- Round 19C (Flags.Round19C, needs Round19B): the modelled ship. One piece list for the wreck, every repair stage, the launch lift and the crash flight.
local MODELLED = Flags.Round19B and Flags.Round19C
local PIECES: { Piece } = if MODELLED then WreckShipModel.Pieces() else Data.Pieces
local SMALL = Data.Round19C.SmallPartMagnitude

function WreckShip.Modelled(): boolean
	return MODELLED
end

type Entry = {
	piece: Piece,
	part: BasePart,
	localCF: CFrame, -- relative to the group's frame
	group: string,
	light: PointLight?,
	loop: Tween?,
	emitter: ParticleEmitter?,
}

export type Handle = {
	model: Folder,
	base: CFrame, -- the ship-local origin in the world
	stage: number,
	assembling: number?,
	entries: { [number]: Entry },
	tilt: { roll: number, pitch: number, sink: number }, -- what the hull is posed at now (eases to the stage's)
	tiltTween: Tween?,
	pulse: NumberValue,
	pulseTween: Tween?,
	alive: boolean,
	built: boolean, -- false while Build adds the first pieces (no pop)
	fundCount: number,
	fundBits: { Part },
	rng: Random,
}

local MATERIALS: { [string]: Enum.Material } = {
	SmoothPlastic = Enum.Material.SmoothPlastic,
	Neon = Enum.Material.Neon,
	Metal = Enum.Material.Metal,
	Glass = Enum.Material.Glass,
	WoodPlanks = Enum.Material.WoodPlanks,
}
local FACE_YAW: { [string]: number } = { ["+Z"] = 0, ["+X"] = 90, ["-Z"] = 180, ["-X"] = 270 }

local function stageIndex(stage: number): number
	return math.clamp(math.floor(stage), 0, #Data.Stages - 1) + 1
end

-- The group frames -------------------------------------------------------------

local function tiltCFrame(tilt: { roll: number, pitch: number, sink: number }): CFrame
	return CFrame.new(0, tilt.sink, 0) * CFrame.Angles(0, 0, math.rad(tilt.pitch)) * CFrame.Angles(math.rad(tilt.roll), 0, 0)
end

local function groupCFrame(handle: Handle, group: string): CFrame
	if group == "hull" then
		return tiltCFrame(handle.tilt)
	end
	local loose = Data.Groups[group]
	if loose then
		return CFrame.new(loose.at[1], loose.at[2], loose.at[3]) * CFrame.fromOrientation(math.rad(loose.rot[1]), math.rad(loose.rot[2]), math.rad(loose.rot[3]))
	end
	return CFrame.identity
end

local function worldCFrame(handle: Handle, entry: Entry): CFrame
	return handle.base * groupCFrame(handle, entry.group) * entry.localCF
end

-- Pieces -------------------------------------------------------------------------

local function effective(piece: Piece, stage: number): (string, string, number)
	local color, material, transparency = piece.color, piece.material, piece.transparency or 0
	if piece.variants then
		for _, variant in ipairs(piece.variants) do
			if variant.from <= stage then
				color = variant.color or color
				material = variant.material or material
				transparency = variant.transparency or transparency
			end
		end
	end
	return color, material, transparency
end

local function shown(piece: Piece, stage: number, assembling: number?, flying: boolean?): boolean
	if piece.role == "scaffold" then
		return assembling ~= nil and piece.module == assembling
	end
	if piece.role == "plate" and flying ~= true then
		return false -- the hull plate rides only on the flying ship; on the wreck it is the real pickup
	end
	local to = piece.to
	return (piece.from or 0) <= stage and (to == nil or stage < to)
end

local function localFrame(piece: Piece): (Vector3, CFrame)
	local size = Vector3.new(piece.size[1], piece.size[2], piece.size[3])
	local rot = piece.rot or { 0, 0, 0 }
	local frame = CFrame.new(piece.at[1], piece.at[2], piece.at[3]) * CFrame.fromOrientation(math.rad(rot[1]), math.rad(rot[2]), math.rad(rot[3]))
	if piece.shape == "Wedge" or piece.shape == "CornerWedge" then
		local yaw = FACE_YAW[piece.face or "+Z"] or 0
		if Data.WedgeTallEdgeIsBack == false then
			yaw += 180
		end
		frame = frame * CFrame.Angles(0, math.rad(yaw), 0)
		if yaw % 180 == 90 then
			size = Vector3.new(size.Z, size.Y, size.X)
		end
	elseif piece.shape == "Cylinder" and piece.axis == "Y" then
		frame = frame * CFrame.Angles(0, 0, math.rad(90))
	end
	return size, frame
end

local function smokeEmitter(part: BasePart, stage: number): ParticleEmitter
	local cfg = Data.Smoke
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "Smoke"
	emitter.Texture = cfg.Texture
	emitter.Color = ColorSequence.new(Props.Colour(cfg.ColorLow), Props.Colour(cfg.ColorHigh))
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, cfg.SizeFrom), NumberSequenceKeypoint.new(1, cfg.SizeTo) })
	emitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, cfg.TransparencyFrom), NumberSequenceKeypoint.new(1, 1) })
	emitter.Lifetime = NumberRange.new(cfg.Lifetime[1], cfg.Lifetime[2])
	emitter.Speed = NumberRange.new(cfg.Speed[1], cfg.Speed[2])
	emitter.SpreadAngle = Vector2.new(10, 10)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-20, 20)
	emitter.Acceleration = Vector3.new(cfg.Drift[1], cfg.Drift[2], cfg.Drift[3])
	emitter.LightEmission = 0
	emitter.LightInfluence = 1
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Rate = cfg.Rates[stageIndex(stage)]
	emitter.Enabled = emitter.Rate > 0
	emitter.Parent = part
	return emitter
end

local function lightBrightness(light: Data.Light, stage: number): number
	local value = light.brightness
	if light.boost then
		for _, step in ipairs(light.boost) do
			if step.from <= stage then
				value = step.brightness
			end
		end
	end
	return value
end

local function startLoop(handle: Handle, entry: Entry)
	local loop = entry.piece.loop
	if loop == nil or loop.kind ~= "blink" or Prefs.ReducedMotion() then
		return
	end
	local info = TweenInfo.new(loop.seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local tween = TweenService:Create(entry.part, info, { Transparency = loop.transparency })
	entry.loop = tween
	tween:Play()
end

local function newPart(piece: Piece): BasePart
	if piece.shape == "Wedge" then
		return Instance.new("WedgePart")
	elseif piece.shape == "CornerWedge" then
		return Instance.new("CornerWedgePart")
	end
	local plain = Instance.new("Part")
	plain.Shape = if piece.shape == "Cylinder" then Enum.PartType.Cylinder elseif piece.shape == "Ball" then Enum.PartType.Ball else Enum.PartType.Block
	return plain
end

local function castsShadow(piece: Piece, transparency: number, size: Vector3): boolean
	if transparency >= 0.5 then
		return false
	end
	return size.Magnitude > (if MODELLED then SMALL else 1.2)
end

local function createEntry(handle: Handle, index: number, popped: boolean)
	local piece = PIECES[index]
	local part = newPart(piece)
	local size, frame = localFrame(piece)
	local color, material, transparency = effective(piece, handle.stage)
	part.Name = piece.name
	part.Size = size
	part.Color = Props.Colour(color)
	part.Material = MATERIALS[material] or Enum.Material.SmoothPlastic
	part.Transparency = if piece.role == "scaffold" then handle.pulse.Value else transparency
	part.Anchored = true
	part.CanCollide = piece.collide == true
	part.CanQuery = piece.collide == true
	part.CanTouch = false
	part.CastShadow = piece.role == nil and castsShadow(piece, transparency, size)
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	local entry: Entry = { piece = piece, part = part, localCF = frame, group = piece.group or "hull", light = nil, loop = nil, emitter = nil }
	part.CFrame = worldCFrame(handle, entry)
	if piece.light then
		local light = Instance.new("PointLight")
		light.Color = Props.Colour(piece.light.color)
		light.Range = piece.light.range
		light.Brightness = lightBrightness(piece.light, handle.stage)
		light.Shadows = false
		if piece.light.at then
			-- a light that sits off its piece (the door's glow reaches outside): carried by its own small invisible part
			local carrier = Instance.new("Part")
			carrier.Name = piece.name .. "Light"
			carrier.Size = Vector3.one * 0.2
			carrier.Transparency = 1
			carrier.Anchored = true
			carrier.CanCollide = false
			carrier.CanQuery = false
			carrier.CanTouch = false
			carrier.CastShadow = false
			carrier.CFrame = handle.base * groupCFrame(handle, entry.group) * CFrame.new(piece.light.at[1], piece.light.at[2], piece.light.at[3])
			carrier.Parent = part
			light.Parent = carrier
		else
			light.Parent = part
		end
		entry.light = light
	end
	if piece.role == "smoke" then
		entry.emitter = smokeEmitter(part, handle.stage)
	elseif piece.role == "sparks" then
		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = "Sparks"
		emitter.Texture = Data.Sparks.Texture
		emitter.Color = ColorSequence.new(Props.Colour(Data.Sparks.Color))
		emitter.LightEmission = 1
		emitter.Rate = 0
		emitter.Lifetime = NumberRange.new(0.4, 0.8)
		emitter.Speed = NumberRange.new(6, 12)
		emitter.SpreadAngle = Vector2.new(60, 60)
		emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
		emitter.Acceleration = Vector3.new(0, -20, 0)
		emitter.EmissionDirection = Enum.NormalId.Front
		emitter.Parent = part
		entry.emitter = emitter
	end
	part.Parent = handle.model
	handle.entries[index] = entry
	startLoop(handle, entry)
	if popped and not Prefs.ReducedMotion() and piece.role ~= "scaffold" and transparency < 1 then
		part.Size = size * Data.PopFrom
		TweenService:Create(part, TweenInfo.new(Data.PopSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = size }):Play()
	end
end

local function removeEntry(handle: Handle, index: number)
	local entry = handle.entries[index]
	if entry == nil then
		return
	end
	handle.entries[index] = nil
	local loop = entry.loop
	if loop then
		loop:Cancel()
	end
	local part = entry.part
	if Prefs.ReducedMotion() or entry.piece.role ~= nil or part.Transparency >= 1 then
		part:Destroy()
		return
	end
	local tween = TweenService:Create(part, TweenInfo.new(Data.PopSeconds * 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = part.Size * Data.PopFrom, Transparency = 1 })
	tween.Completed:Once(function()
		part:Destroy()
	end)
	tween:Play()
end

local function reskin(handle: Handle, entry: Entry)
	local piece = entry.piece
	local color, material, transparency = effective(piece, handle.stage)
	local part = entry.part
	local target = Props.Colour(color)
	local materialValue = MATERIALS[material] or Enum.Material.SmoothPlastic
	if part.Material ~= materialValue then
		part.Material = materialValue
	end
	if part.Color ~= target then
		if Prefs.ReducedMotion() then
			part.Color = target
		else
			TweenService:Create(part, TweenInfo.new(Data.ColorSeconds), { Color = target }):Play()
		end
	end
	if piece.role == nil and entry.loop == nil and part.Transparency ~= transparency then
		if Prefs.ReducedMotion() then
			part.Transparency = transparency
		else
			TweenService:Create(part, TweenInfo.new(Data.ColorSeconds), { Transparency = transparency }):Play()
		end
	end
	local light = entry.light
	if light and piece.light then
		light.Brightness = lightBrightness(piece.light, handle.stage)
	end
	local emitter = entry.emitter
	if emitter and piece.role == "smoke" then
		local rate = Data.Smoke.Rates[stageIndex(handle.stage)]
		emitter.Rate = rate
		emitter.Enabled = rate > 0
	end
end

local function applyTilt(handle: Handle)
	for _, entry in pairs(handle.entries) do
		if entry.group == "hull" then
			entry.part.CFrame = worldCFrame(handle, entry)
			local at = if entry.piece.light then entry.piece.light.at else nil
			local carrier = if at then entry.part:FindFirstChild(entry.piece.name .. "Light") else nil
			if at and carrier and carrier:IsA("BasePart") then
				carrier.CFrame = handle.base * groupCFrame(handle, entry.group) * CFrame.new(at[1], at[2], at[3])
			end
		end
	end
end

local function easeTilt(handle: Handle, stage: number)
	local target = Data.Stages[stageIndex(stage)]
	local from = { roll = handle.tilt.roll, pitch = handle.tilt.pitch, sink = handle.tilt.sink }
	local running = handle.tiltTween
	if running then
		running:Cancel()
		handle.tiltTween = nil
	end
	if from.roll == target.roll and from.pitch == target.pitch and from.sink == target.sink then
		return
	end
	if Prefs.ReducedMotion() or not handle.built then
		handle.tilt = { roll = target.roll, pitch = target.pitch, sink = target.sink }
		applyTilt(handle)
		return
	end
	local driver = Instance.new("NumberValue")
	driver.Value = 0
	driver.Changed:Connect(function(t: number)
		if not handle.alive then
			return
		end
		handle.tilt = {
			roll = from.roll + (target.roll - from.roll) * t,
			pitch = from.pitch + (target.pitch - from.pitch) * t,
			sink = from.sink + (target.sink - from.sink) * t,
		}
		applyTilt(handle)
	end)
	local tween = TweenService:Create(driver, TweenInfo.new(Data.TiltSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), { Value = 1 })
	handle.tiltTween = tween
	tween.Completed:Once(function()
		driver:Destroy()
	end)
	tween:Play()
end

local function sync(handle: Handle, stage: number, assembling: number?)
	handle.stage = stage
	handle.assembling = assembling
	for index, piece in ipairs(PIECES) do
		local want = shown(piece, stage, assembling)
		local entry = handle.entries[index]
		if want and entry == nil then
			createEntry(handle, index, handle.built)
		elseif not want and entry ~= nil then
			removeEntry(handle, index)
		elseif entry ~= nil then
			reskin(handle, entry)
		end
	end
	easeTilt(handle, stage)
end

local function sparkLoop(handle: Handle)
	task.spawn(function()
		while handle.alive do
			task.wait(handle.rng:NextNumber(Data.Sparks.MinGap, Data.Sparks.MaxGap))
			if not handle.alive then
				return
			end
			if handle.stage == 0 and not Prefs.ReducedMotion() then
				for _, entry in pairs(handle.entries) do
					local emitter = entry.emitter
					if emitter and entry.piece.role == "sparks" then
						emitter:Emit(Data.Sparks.Count)
					end
				end
			end
		end
	end)
end

-- Public ---------------------------------------------------------------------------

-- Builds the ship with its ship-local origin on `ground` (a world position on the grass) under `parent`, posed for `stage` with the
-- scaffold of module `assembling` (or none). Returns the handle; Destroy it with the camp.
function WreckShip.Build(parent: Instance, ground: Vector3, stage: number, assembling: number?): Handle
	local model = Instance.new("Folder")
	model.Name = "WreckShip"
	local target = Data.Stages[stageIndex(stage)]
	local pulse = Instance.new("NumberValue")
	pulse.Value = Data.ScaffoldPulse.high
	local handle: Handle = {
		model = model,
		base = CFrame.new(ground) * CFrame.Angles(0, math.rad(Data.Yaw), 0),
		stage = stage,
		assembling = assembling,
		entries = {},
		tilt = { roll = target.roll, pitch = target.pitch, sink = target.sink },
		tiltTween = nil,
		pulse = pulse,
		pulseTween = nil,
		alive = true,
		built = false,
		fundCount = 0,
		fundBits = {},
		rng = Random.new(),
	}
	pulse.Changed:Connect(function(value: number)
		for _, entry in pairs(handle.entries) do
			if entry.piece.role == "scaffold" then
				entry.part.Transparency = value
			end
		end
	end)
	if not Prefs.ReducedMotion() then
		local tween = TweenService:Create(pulse, TweenInfo.new(Data.ScaffoldPulse.seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Value = Data.ScaffoldPulse.low })
		handle.pulseTween = tween
		tween:Play()
	else
		pulse.Value = (Data.ScaffoldPulse.low + Data.ScaffoldPulse.high) / 2
	end
	-- The crash arrival (World/CrashArrival) sets Workspace.ArrivalWreckHidden while its shuttle is still in the air: the wreck
	-- waits out of the world until the impact, so the cut lands on a ship that was not there a moment before.
	local function place()
		if handle.alive then
			model.Parent = if Workspace:GetAttribute("ArrivalWreckHidden") == true then nil else parent
		end
	end
	place()
	Workspace:GetAttributeChangedSignal("ArrivalWreckHidden"):Connect(place)
	sync(handle, stage, assembling)
	handle.built = true
	sparkLoop(handle)
	return handle
end

-- Poses the ship for `stage` (modules installed, 0..5) and the scaffold of the module being assembled. A repeat call changes nothing.
function WreckShip.SetStage(handle: Handle, stage: number, assembling: number?)
	if not handle.alive then
		return
	end
	local clamped = math.clamp(math.floor(stage), 0, #Data.Stages - 1)
	if clamped == handle.stage and assembling == handle.assembling then
		return
	end
	sync(handle, clamped, assembling)
end

function WreckShip.Stage(handle: Handle): number
	return handle.stage
end

-- The hull's frame in the world (the ship-local origin, tilted as the stage poses it): the crash cinematic hands its flying model to the
-- wreck at exactly this frame composed with the model's pivot.
function WreckShip.HullFrame(handle: Handle): CFrame
	return handle.base * tiltCFrame(handle.tilt)
end

-- World position over the fund crate where a hop lands.
function WreckShip.FundPosition(handle: Handle): Vector3
	local top = Data.Fund.Top
	return handle.base:PointToWorldSpace(Vector3.new(top[1], top[2], top[3]))
end

local function dropBit(handle: Handle)
	if handle.fundCount >= #Data.Fund.Slots then
		return
	end
	handle.fundCount += 1
	local slot = Data.Fund.Slots[handle.fundCount]
	local bit = Instance.new("Part")
	bit.Name = "FundBit" .. handle.fundCount
	bit.Size = Vector3.one * Data.Fund.BitSize
	bit.Color = Props.Colour(Data.Fund.BitColor)
	bit.Material = Enum.Material.Neon
	bit.Anchored = true
	bit.CanCollide = false
	bit.CanQuery = false
	bit.CanTouch = false
	bit.CastShadow = false
	bit.CFrame = handle.base * CFrame.new(slot[1], slot[2], slot[3]) * CFrame.Angles(0, handle.rng:NextNumber(0, math.pi), 0)
	bit.Parent = handle.model
	table.insert(handle.fundBits, bit)
end

local function bumpCrate(handle: Handle)
	if Prefs.ReducedMotion() then
		return
	end
	for _, entry in pairs(handle.entries) do
		if entry.piece.role == "fund" then
			local part = entry.part
			local rest = part.Size
			part.Size = rest * Data.Fund.BumpScale
			TweenService:Create(part, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = rest }):Play()
		end
	end
end

-- One gold scrap bit hops from `from` (a world position: the station that was paid) into the fund crate; `onLand` runs when it arrives
-- (the sound cue). Under Reduced Motion the bit just appears in the crate. The caller decides when a real payout earns a hop.
function WreckShip.Hop(handle: Handle, from: Vector3, onLand: (() -> ())?)
	if not handle.alive then
		return
	end
	local function land()
		if not handle.alive then
			return
		end
		dropBit(handle)
		bumpCrate(handle)
		if onLand then
			onLand()
		end
	end
	if Prefs.ReducedMotion() then
		land()
		return
	end
	local goal = WreckShip.FundPosition(handle)
	local flying = Instance.new("Part")
	flying.Name = "HoppingScrap"
	flying.Size = Vector3.one * Data.Fund.BitSize * 1.4
	flying.Color = Props.Colour(Data.Fund.BitColor)
	flying.Material = Enum.Material.Neon
	flying.Anchored = true
	flying.CanCollide = false
	flying.CanQuery = false
	flying.CanTouch = false
	flying.CastShadow = false
	flying.CFrame = CFrame.new(from)
	flying.Parent = handle.model
	local driver = Instance.new("NumberValue")
	driver.Changed:Connect(function(t: number)
		flying.CFrame = CFrame.new(from:Lerp(goal, t) + Vector3.new(0, Data.Fund.HopHeight * 4 * t * (1 - t), 0)) * CFrame.Angles(t * 9, t * 6, 0)
	end)
	local tween = TweenService:Create(driver, TweenInfo.new(Data.Fund.HopSeconds, Enum.EasingStyle.Linear), { Value = 1 })
	tween.Completed:Once(function()
		driver:Destroy()
		flying:Destroy()
		land()
	end)
	tween:Play()
end

function WreckShip.Destroy(handle: Handle)
	handle.alive = false
	local running = handle.tiltTween
	if running then
		running:Cancel()
	end
	local pulse = handle.pulseTween
	if pulse then
		pulse:Cancel()
	end
	handle.pulse:Destroy()
	handle.model:Destroy()
end

-- The Studio preview knob: Workspace attribute DevWreckStage (0..5) forces the stage, DevWreckAssemble (1..5) shows that module's scaffold.
function WreckShip.PreviewStage(): (number?, number?)
	if not RunService:IsStudio() then
		return nil, nil
	end
	local workspace = game:GetService("Workspace")
	local stage = workspace:GetAttribute("DevWreckStage")
	local assemble = workspace:GetAttribute("DevWreckAssemble")
	return if type(stage) == "number" then math.clamp(math.floor(stage), 0, #Data.Stages - 1) else nil, if type(assemble) == "number" then math.floor(assemble) else nil
end

-- Round 19B (Flags.Round19B): the same ship as a single Model for the crash cinematic (World/CrashArrival) to move with PivotTo.
-- Built from the same data rows as the wreck, in ship-local coordinates around `pivotLocal` (a tiny invisible PrimaryPart sits
-- there), as the pieces look at `stage` (5 = fully repaired). Left out: scaffold, collider, fund, smoke and spark roles, the
-- ground and loose-panel groups and the wreck tilt. Anchored, no collision, query or touch. Nose toward -X; the caller turns it.
function WreckShip.BuildFlightModel(stage: number, pivotLocal: Vector3): Model
	local model = Instance.new("Model")
	model.Name = "FlightShip"
	local pivot = Instance.new("Part")
	pivot.Name = "Pivot"
	pivot.Size = Vector3.one * 0.2
	pivot.Transparency = 1
	pivot.Anchored = true
	pivot.CanCollide = false
	pivot.CanQuery = false
	pivot.CanTouch = false
	pivot.CastShadow = false
	pivot.CFrame = CFrame.new(pivotLocal)
	pivot.Parent = model
	model.PrimaryPart = pivot
	local subModels: { [string]: Model } = {}
	for _, piece in ipairs(PIECES) do
		local group = piece.group or "hull"
		if (piece.role == nil or (MODELLED and piece.role == "plate")) and group == "hull" and shown(piece, stage, nil, MODELLED) then
			-- The flying ship's engines are lit (stage 2 look) whatever the wreck's stage: they are running.
			local eff = if MODELLED and (piece.part == "EngineL" or piece.part == "EngineR") then math.max(stage, 2) else stage
			local color, material, transparency = effective(piece, eff)
			if transparency < 1 then
				local part = newPart(piece)
				local size, frame = localFrame(piece)
				part.Name = piece.name
				part.Size = size
				part.Color = Props.Colour(color)
				part.Material = MATERIALS[material] or Enum.Material.SmoothPlastic
				part.Transparency = transparency
				part.Anchored = true
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
				part.CastShadow = castsShadow(piece, transparency, size)
				part.TopSurface = Enum.SurfaceType.Smooth
				part.BottomSurface = Enum.SurfaceType.Smooth
				part.CFrame = frame
				if piece.light then
					local light = Instance.new("PointLight")
					light.Color = Props.Colour(piece.light.color)
					light.Range = piece.light.range
					light.Brightness = lightBrightness(piece.light, eff)
					light.Shadows = false
					light.Parent = part
				end
				local holder: Instance = model
				if MODELLED and (piece.part == "HullPlate" or piece.part == "HullHole") and (piece.role == "plate" or piece.part == "HullHole") then
					local named = piece.part :: string
					local existing = subModels[named]
					local sub: Model
					if existing then
						sub = existing
					else
						sub = Instance.new("Model")
						sub.Name = named
						sub.Parent = model
						subModels[named] = sub
					end
					holder = sub
					if piece.part == "HullHole" then
						part:SetAttribute("OpenTransparency", transparency)
						part.Transparency = 1 -- the plate covers the bay until it comes away (RevealHole)
					end
				end
				part.Parent = holder
				if piece.name == "HullPlateSlab" then
					(holder :: Model).PrimaryPart = part
				end
			end
		end
	end
	return model
end

-- Round 19C: the striped hull plate of a flying ship as its own Model (PrimaryPart the slab), or nil when there is none (not modelled, or the
-- ship is built at a stage that has the plate bolted on). Parent it elsewhere and PivotTo it to throw it.
function WreckShip.PlateModel(flight: Model): Model?
	local plate = flight:FindFirstChild("HullPlate")
	if plate and plate:IsA("Model") and plate.PrimaryPart then
		return plate
	end
	return nil
end

-- Round 19C: shows the open bay the plate came away from (the hole parts were built invisible).
function WreckShip.RevealHole(flight: Model)
	local hole = flight:FindFirstChild("HullHole")
	if hole then
		for _, descendant in ipairs(hole:GetDescendants()) do
			if descendant:IsA("BasePart") then
				local open = descendant:GetAttribute("OpenTransparency")
				descendant.Transparency = if type(open) == "number" then open else 0
			end
		end
	end
end

-- Round 19C: the glow of one engine of a flying ship ("EngineL" or "EngineR"), 0 dead .. 1 running: the core's colour, material and light.
function WreckShip.SetEngineGlow(flight: Model, engine: string, level: number)
	local tag = if engine == "EngineL" then "L" else "R"
	local core = flight:FindFirstChild("EngineCore" .. tag)
	if core == nil or not core:IsA("BasePart") then
		return
	end
	local cold = Props.Colour(Data.Round19C.EngineCold.Color)
	local hot = Props.Colour("FF8A2B")
	core.Color = cold:Lerp(hot, math.clamp(level, 0, 1))
	core.Material = if level > 0.25 then Enum.Material.Neon else Enum.Material.Metal
	local light = core:FindFirstChildOfClass("PointLight")
	if light then
		light.Brightness = 1.6 * math.clamp(level, 0, 1)
	end
end

-- Round 19C: how many parts the modelled ship has on the wreck at `stage` and in flight (for the part-budget spec and the report).
function WreckShip.CountParts(stage: number, flying: boolean): number
	local count = 0
	for _, piece in ipairs(PIECES) do
		if piece.role ~= "scaffold" and (piece.group or "hull") == "hull" and piece.role ~= "collider" and shown(piece, stage, nil, flying) and select(3, effective(piece, stage)) < 1 then
			count += 1
		end
	end
	return count
end

return WreckShip
