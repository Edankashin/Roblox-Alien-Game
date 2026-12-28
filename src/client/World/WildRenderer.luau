--!strict
-- StarterPlayerScripts.Client.World.WildRenderer: presentation for every wild alien part under
-- Workspace.World.Wild. The server places a plain anchored part with attributes; this module adds the
-- nameplate (name + tier in its colour; only the nearest few wear one and the tier line shows only close: judgePlates, data/Hud
-- Plates), bobs the part locally
-- (the server never moves it, so a local CFrame does not fight replication), and renders species
-- the player has not caught as dark silhouettes until they walk within ShadowRevealDistance (only while
-- the Silhouettes preference is on, Prefs.Silhouettes; off, every alien shows in colour). A part
-- reserved for another player (ReservedFor, a summoned Warden) is hidden locally and never tracked.
-- A species with a mesh in ReplicatedStorage.Models (World.Models) is drawn as a clone of it under the
-- client-made Workspace.ClientWild folder, feet on the ground at the bob's low point, bobbing with the
-- part; the server part is then invisible locally but stays what Nearest and PartAtScreenPoint return.
-- Without a mesh the placeholder part shows exactly as before.
-- Per-frame work (one RenderStepped connection): a record that is `hidden` (the blizzard rule below) or whose
-- flat distance from the local character's root is beyond Config.SpawnCullDistance skips the bob, both PivotTo
-- calls and the reveal check, so aliens nobody can see cost nothing per frame (no root: every record is
-- worked, as before). The bob is a pure function of os.clock() and the record's phase, written absolutely
-- (never accumulated), so a skipped record resumes exactly in step when it is drawn again.
-- Sizes (data/Sizes): the server rolls a band per spawn and writes its id as the part's Size attribute
-- (missing means Sizes.Default). The alien is drawn at the band's `scale` on top of its own: the mesh
-- clone is built at Config.ModelWildScale * scale, and the server part (the placeholder, or the invisible
-- tap target behind a mesh) is resized locally by the same factor with its bottom held where it was, so the
-- tap target, the nameplate height and the visual always agree. A change of the attribute re-applies it.
-- The Heater rule (World 2): while State.GetConditions() holds "Blizzard", a tracked alien farther
-- (flat distance) than Config.BlizzardHideStuds from the player is hidden locally, unless it stands
-- within Radius of a lit Heater (a Part under Workspace.World.Heaters with the attributes Radius and
-- ExpiresAt, made by the server; the set of heater parts is kept from ChildAdded/ChildRemoved on that folder,
-- so an evaluation reads only their position and attributes and never calls GetChildren). Hidden means the
-- server part and the mesh clone get a LocalTransparencyModifier of 1 and the nameplate is disabled; a hidden
-- alien stays tracked, so Nearest still finds it (the catch distance is inside the hide distance, so a
-- catchable alien is always drawn). The state is computed in `evaluate`, on every visibility tick, on arrival
-- and on a clock change.
-- Tier aura (data/Tiers `aura` > 0, Rare and up): a PointLight on the part in the tier colour (Brightness =
-- aura) and, once Icons.Particles.Glow is uploaded, a glow sprite behind the alien that breathes over
-- Config.VfxAuraPulseSeconds (it holds its midpoint under Reduced Motion). Both follow the hide rule with
-- the nameplate (applyVisibility) and go with the record (untrack), so a reserved spawn never has one.
-- Species effects (data/Effects, World.SpeciesFx): each tracked alien is attached to SpeciesFx on arrival (the mesh clone, or
-- the part when there is no mesh) and released with its record. The tier aura above stays the base layer; the species layers
-- the tier allows (and its ground ring) come on top for the nearest few aliens, and the rest keep only the aura. The idle
-- motion cannot be an offset applied after this module's bob (the bob writes the pose absolutely every frame), so the bob
-- places the alien through SpeciesFx.Place, which writes the pose plus the idle offset. A hidden (blizzard) or silhouetted
-- alien shows no species effects (syncFx), and a change of size band rebuilds them (SpeciesFx.Refresh).
-- The Scanner Pulse (data/PowerUps ScannerPulse, effect "reveal"): since B52 it no longer unshadows anything in the world
-- (`pulseCovers` is false; the pulse only widens the radar column). Before B52 every tracked alien of the player's biome
-- counted as revealed while it ran: `applyPulse` unshadows the shadowed ones (the ordinary `reveal`, its
-- plate pop once) and a part that arrives meanwhile is never shadowed. `pulseRevealed` marks the records
-- the pulse covers; when the pulse ends, or the player leaves the biome, each marked record the shadow rule
-- would shadow (uncaught, Silhouettes on, beyond ShadowRevealDistance) is shadowed again by
-- `reshadowIfFar`, the rule the Silhouettes preference re-applies. Judged on `applyPulse`, from the
-- "buffs" topic and from every evaluate tick (the buff ends between server pushes; the client compares
-- the end time with State.Now()). Client-only: the server owns the buff and its timer.
-- The spectacle ladder (data/Spectacle, World.Spectacle): every tracked alien is handed to Spectacle.Track, which plays the tier's
-- arrival (veiling the alien until its pop: applyVisibility hides a veiled one like a blizzard-hidden one), stands its beacon,
-- dresses its presence and gives it a personality. Its pose (the leash walk, the idle, the turn to a player, the hops, a Cosmic's
-- descent) is composed here: Spectacle.PoseOf answers the offset and turn this module adds to its bob, on the server part (the tap
-- target walks with it) and the clone alike. When the server removes the part a catch is on, the clone is handed to
-- Spectacle.TakeOver for the catch's outro instead of being destroyed.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared:WaitForChild("types"):WaitForChild("Types"))
local Theme = require(Shared:WaitForChild("Theme"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local Species = require(Shared:WaitForChild("data"):WaitForChild("Species"))
local TutorialData = require(Shared:WaitForChild("data"):WaitForChild("Tutorial"))
local Tiers = require(Shared:WaitForChild("data"):WaitForChild("Tiers"))
local Icons = require(Shared:WaitForChild("data"):WaitForChild("Icons"))
local Sizes = require(Shared:WaitForChild("data"):WaitForChild("Sizes"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local GreetData = require(Shared:WaitForChild("data"):WaitForChild("Greet"))
local GreetMath = require(Shared:WaitForChild("GreetMath"))
local PlateMath = require(Shared:WaitForChild("PlateMath"))
local HudData = require(Shared:WaitForChild("data"):WaitForChild("Hud"))
local BehaviorData = require(Shared:WaitForChild("data"):WaitForChild("Behavior"))
local Builder = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Builder"))
local Models = require(script.Parent:WaitForChild("Models"))
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))
local State = require(script.Parent.Parent:WaitForChild("State"))
local SpeciesFx = require(script.Parent:WaitForChild("SpeciesFx"))
local RigAnimator = require(script.Parent:WaitForChild("RigAnimator"))
local Spectacle = require(script.Parent:WaitForChild("Spectacle"))
local WildBehavior = require(script.Parent:WaitForChild("WildBehavior")) -- Round 18 behaviour layer (Flags.Round18)
local StateFx = require(script.Parent:WaitForChild("StateFx"))
local LabelGate = require(script.Parent:WaitForChild("LabelGate"))

local WildRenderer = {}

local VISUAL_FOLDER = "ClientWild" -- client-made Workspace folder for the mesh clones; nothing in it replicates
local PLATE_LIFT = Config.NameplateLiftStuds -- studs between the top of the alien (plus its bob) and the centre of its nameplate
local PLATE_STUDS_W = 7 -- the nameplate's size in studs at range; near the camera it is scaled down (Shared/PlateMath)
local PLATE_STUDS_H = Config.NameplateStudsH
local EVALUATE_SECONDS = 0.25 -- how often the blizzard hide rule is re-judged for every tracked alien
local BLIZZARD = "Blizzard" -- the condition (the world's special weather) under which the hide rule runs
local SCANNER_PULSE = "ScannerPulse" -- the power-up id (data/PowerUps) whose buff reveals every alien in the biome
local HEATER_FOLDER = "Heaters" -- Workspace.World.Heaters, made by the server's Heaters service
local AURA_LIGHT_RANGE = 14 -- studs the tier light reaches (its Brightness is the tier's aura)
local AURA_GLOW_STUDS = 6 -- the glow sprite's width and height in the world
local AURA_GLOW_DIM = 0.75 -- the glow's most transparent point in its breath
local AURA_GLOW_BRIGHT = 0.35 -- and its least; under Reduced Motion it holds the midpoint

type Record = {
	part: Part,
	species: string,
	tier: string,
	base: CFrame,
	phase: number,
	realColor: Color3,
	shadowed: boolean,
	pulseRevealed: boolean, -- the Scanner Pulse covers this alien (or unshadowed it); re-judged when the pulse ends
	hidden: boolean, -- the blizzard hide rule: out of sight beyond BlizzardHideStuds and outside every Heater
	plate: BillboardGui,
	plateScale: number, -- the factor on the plate's stud size now (PlateMath: 1 at range, less with the camera close)
	plateLift: number, -- studs the plate stands above its own height so a neighbour's plate is not under it (judgePlates)
	order: number, -- the order the alien appeared in; the stack's first alien keeps its plate where it was
	nameLabel: TextLabel,
	tierLabel: TextLabel, -- the plate's second line; only within data/Hud Plates.TierStuds
	plateOn: boolean, -- the plate budget (judgePlates): the nearest MaxShown in range, and not past the stack depth
	model: Model?, -- the mesh clone when the species has one; the server part is then hidden locally
	modelBase: CFrame?, -- the clone's rest pivot: feet where the placeholder's bottom sits
	baseSize: Vector3, -- the part's Size as the server made it, before the size band
	restBase: CFrame, -- the part's CFrame as the server placed it; `base` is this raised for the band
	sizeFactor: number, -- the band scale currently applied to the part and the clone
	light: PointLight?, -- the tier aura's light (tier aura > 0)
	glow: BillboardGui?, -- the aura's glow sprite; absent until Icons.Particles.Glow is uploaded
	glowImage: ImageLabel?,
	glowTween: Tween?, -- the breathing loop; nil while still (Reduced Motion) or without a glow
	fxTarget: BasePart | Model, -- what SpeciesFx is attached to: the mesh clone, else the part
	fxCleanup: () -> (), -- releases the species effects
	greet: GreetMath.State?, -- Round 16 (Flags.FieldHud): the tutorial alien's notice and idle decisions; nil for every other alien
	plateNear: boolean, -- Round 16: false while the tutorial alien is past data/Greet Markers.PlateStuds (the waypoint arrow carries the far view)
	bubbleConn: RBXScriptConnection?, -- Round 16: keeps Spectacle's "!" bubble off the tutorial alien (one marker only)
}

local facingOverride: { species: string, near: Vector3, radius: number, target: Vector3, yawOffset: number }? = nil -- Round 19C: see WildRenderer.SetFacing
local records: { [Part]: Record } = {}
local nextOrder = 0 -- counts the aliens tracked, for Record.order
local known: { [string]: boolean } = {}
local rng = Random.new()
local wildFolder: Instance? = nil
local visualFolder: Folder? = nil
local renderConn: RBXScriptConnection? = nil
local prefsConn: RBXScriptConnection? = nil
local clockConn: RBXScriptConnection? = nil
local buffsConn: RBXScriptConnection? = nil
local biomeConn: RBXScriptConnection? = nil
local blizzard = false -- State.GetConditions() holds "Blizzard"
local heaterSpots: { { x: number, z: number, radius: number } } = {} -- lit heaters as of the last evaluate; the first heaterSpotCount rows are live, the rest kept for reuse
local heaterSpotCount = 0
local heaterParts: { [BasePart]: boolean } = {} -- every part now under Workspace.World.Heaters, kept by ChildAdded/ChildRemoved
local heaterFolder: Instance? = nil -- the folder heaterParts follows; it may appear (or be replaced) at any time
local heaterFolderConns: { RBXScriptConnection } = {}
local heaterWorldConns: { RBXScriptConnection } = {}
local lastEvaluate = 0
local localPlayer = Players.LocalPlayer

local function rootPosition(): Vector3?
	local character = localPlayer.Character
	if not character then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position
	end
	return nil
end

-- Where the nameplate floats above its adornee, from the distance up to the top of what the player sees.
local function plateOffset(topOffset: number): Vector3
	return Vector3.new(0, topOffset + Config.WildBobStuds + PLATE_LIFT, 0)
end

-- `topOffset` is the distance from the part's centre up to the top of what the player sees: half the
-- part for a placeholder, the mesh's top for a model (both after the size band).
local function buildPlate(part: Part, name: string, tier: string, topOffset: number): (BillboardGui, TextLabel, TextLabel)
	local plate = Instance.new("BillboardGui")
	plate.Name = "Nameplate"
	plate.Adornee = part
	plate.Size = UDim2.fromScale(PLATE_STUDS_W, PLATE_STUDS_H) -- studs; scaled down near the camera (clampPlate)
	plate.StudsOffsetWorldSpace = plateOffset(topOffset)
	plate.MaxDistance = Config.NameplateDistance
	plate.AlwaysOnTop = false
	plate.LightInfluence = 0
	plate.ResetOnSpawn = false
	local scale = Instance.new("UIScale")
	scale.Parent = plate
	local nameLabel = Builder.label({
		parent = plate,
		name = "Name",
		text = name,
		textSize = Theme.TextSize.Label,
		size = UDim2.fromScale(1, 0.55),
	})
	local tierLabel = Builder.label({
		parent = plate,
		name = "Tier",
		text = Builder.text("TIER_" .. tier),
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0, 0.55),
		size = UDim2.fromScale(1, 0.45),
		color = Builder.tierColor(tier),
	})
	plate.Parent = part
	return plate, nameLabel, tierLabel
end

-- The band for a wild part's Size attribute; a missing or unknown id is the default band.
local function bandOf(part: Part): Sizes.Band
	local id = part:GetAttribute("Size")
	local band = if type(id) == "string" then Sizes.ById[id] else nil
	return band or Sizes.ById[Sizes.Default]
end

-- The mesh clone for a wild part, at the species' wild scale times the size band's, stood where the
-- placeholder's bottom sits. The Spawner centres the part Size.Y / 2 above WildHoverStuds over the
-- surface, so `feet` is the part's centre minus half its (unscaled) height; the facing is a random yaw
-- so a field of one species does not stand in formation.
local function buildModel(def: Types.SpeciesDef, feet: Vector3, factor: number): (Model?, CFrame?)
	local parent = visualFolder
	if not parent then
		return nil, nil
	end
	local clone = Models.Clone(def, Config.ModelWildScale * factor)
	if not clone then
		return nil, nil
	end
	local base = CFrame.new(feet) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
	clone:PivotTo(base)
	clone.Parent = parent
	RigAnimator.Attach(clone, def.id) -- the B46 idle (data/Rigs); released when the clone is destroyed, a no-op on an old blockout
	return clone, base
end

-- The aura of a spawn whose tier has `aura` > 0: a shadowless point light in the tier colour on the part,
-- and (sprite uploaded) a glow billboard on it. Returns nothing for a tier without an aura.
local function buildAura(part: Part, tier: string): (PointLight?, BillboardGui?, ImageLabel?)
	local def = Tiers.Tiers[tier]
	if not def or def.aura <= 0 then
		return nil, nil, nil
	end
	local color = Builder.tierColor(tier)
	local light = Instance.new("PointLight")
	light.Name = "Aura"
	light.Color = color
	light.Brightness = def.aura
	light.Range = AURA_LIGHT_RANGE
	light.Shadows = false
	light.Parent = part
	local sprite = Icons.Particles.Glow
	if sprite == 0 then
		return light, nil, nil
	end
	local glow = Instance.new("BillboardGui")
	glow.Name = "AuraGlow"
	glow.Adornee = part
	glow.Size = UDim2.fromScale(AURA_GLOW_STUDS, AURA_GLOW_STUDS) -- studs
	glow.AlwaysOnTop = false
	glow.LightInfluence = 0
	glow.ResetOnSpawn = false
	local image = Instance.new("ImageLabel")
	image.Name = "Glow"
	image.BackgroundTransparency = 1
	image.BorderSizePixel = 0
	image.Image = "rbxassetid://" .. sprite
	image.ImageColor3 = color
	image.ImageTransparency = (AURA_GLOW_DIM + AURA_GLOW_BRIGHT) / 2
	image.ScaleType = Enum.ScaleType.Fit
	image.Size = UDim2.fromScale(1, 1)
	image.Parent = glow
	glow.Parent = part
	return light, glow, image
end

-- Starts the glow's breathing loop, or holds its midpoint under Reduced Motion. Safe to call again: a
-- loop that should keep running is left alone, so a settings change does not restart every glow.
local function setPulse(record: Record)
	local image = record.glowImage
	if not image then
		return
	end
	local still = Prefs.ReducedMotion()
	local running = record.glowTween
	if running then
		if not still then
			return
		end
		running:Cancel()
		record.glowTween = nil
	end
	if still then
		image.ImageTransparency = (AURA_GLOW_DIM + AURA_GLOW_BRIGHT) / 2
		return
	end
	image.ImageTransparency = AURA_GLOW_DIM
	-- One breath is out and back, so each way takes half the pulse.
	local info = TweenInfo.new(Config.VfxAuraPulseSeconds / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local tween = TweenService:Create(image, info, { ImageTransparency = AURA_GLOW_BRIGHT })
	record.glowTween = tween
	tween:Play()
end

-- The Reduced Motion setting may have changed: every glow follows it.
local function applyAuraMotion()
	for _, record in pairs(records) do
		setPulse(record)
	end
end

-- The species effects show only while the alien itself does: not hidden by the blizzard rule and not still a silhouette
-- (lightning off a dark shape would give the species away).
local function syncFx(record: Record)
	local shown = not record.hidden and not record.shadowed and not Spectacle.IsVeiled(record.part)
	SpeciesFx.SetShown(record.fxTarget, shown)
	Spectacle.SetShown(record.part, not record.hidden and not record.shadowed, not record.hidden)
end

local function applyShadow(record: Record)
	if record.part:GetAttribute("ReservedFor") == localPlayer.UserId then
		return -- an alien reserved for this player (the tutorial trainee, a summoned Warden) is never a dark silhouette: the player must see what to catch
	end
	record.shadowed = true
	record.part.Color = Theme.Shadow
	record.part.Material = Enum.Material.SmoothPlastic
	local model = record.model
	if model then
		Models.SetShadow(model, true)
	end
	record.nameLabel.Text = Strings.UNKNOWN_NAME
	syncFx(record)
end

local function reveal(record: Record)
	if not record.shadowed then
		return
	end
	record.shadowed = false
	syncFx(record)
	local def = Species.ById[record.species]
	record.nameLabel.Text = if def then def.name else record.species
	local model = record.model
	if model then
		Models.SetShadow(model, false)
	else
		TweenService:Create(record.part, TweenInfo.new(Theme.Tween.Open * 2, Enum.EasingStyle.Quad), { Color = record.realColor }):Play()
	end
	local scale = record.plate:FindFirstChildOfClass("UIScale")
	if scale then
		scale.Scale = 1.35
		TweenService:Create(scale, TweenInfo.new(Theme.Tween.Open, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
end

-- Shadows an uncaught alien again when the Silhouettes preference is on and it stands beyond the reveal
-- distance (no character counts as beyond): the shadow rule, shared by the Silhouettes preference and the
-- end of the Scanner Pulse. A caught species, an already shadowed one, or one in reach is left alone.
local function reshadowIfFar(record: Record, at: Vector3?)
	if known[record.species] or record.shadowed or not Prefs.Silhouettes() then
		return
	end
	local far = at == nil or (record.base.Position - at).Magnitude > Config.ShadowRevealDistance
	if far then
		applyShadow(record)
	end
end

-- Scanner Pulse -------------------------------------------------------------

-- True while the player's Scanner Pulse runs: State holds the buff as an end time on the server wall clock.
local function pulseRunning(): boolean
	local endsAt = State.GetBuffs()[SCANNER_PULSE]
	return endsAt ~= nil and endsAt > State.Now()
end

-- Whether the pulse unshadows this alien in the world. Never since B52 (Ethan, 2026-10-22: no shortcut that shows an
-- undiscovered alien): the pulse only widens the radar column (UI/RadarColumn), which keeps its shadows, so a pulsed alien
-- stays under the ordinary shadow rule. The plumbing stays so a marked record from an older pulse is re-judged.
local function pulseCovers(_record: Record, _running: boolean): boolean
	return false
end

local pulseEndToken = 0 -- bumped per scheduled end check, so only the latest one runs
local PULSE_END_GRACE = 0.2 -- seconds after the buff's end time before the end is judged (clock skew)

-- Judges the Scanner Pulse for every tracked alien: a covered alien is unshadowed (and marked), a marked
-- one no longer covered (the pulse ended, or the player left the biome) goes back under the shadow rule.
-- Runs on every buffs push and every biome change, and once more right after the pulse's end time: the
-- server pushes nothing when a buff simply runs out, and the distance loop only revisits aliens near the
-- player, so without this the farthest revealed aliens stayed in colour after the pulse (the Mac's run).
local function applyPulse()
	local running = pulseRunning()
	local at = rootPosition()
	for _, record in pairs(records) do
		if pulseCovers(record, running) then
			if record.shadowed then
				record.pulseRevealed = true
				reveal(record)
			end
		elseif record.pulseRevealed then
			record.pulseRevealed = false
			reshadowIfFar(record, at)
		end
	end
	local endsAt = State.GetBuffs()[SCANNER_PULSE]
	if running and endsAt then
		pulseEndToken += 1
		local token = pulseEndToken
		task.delay(math.max(0, endsAt - State.Now()) + PULSE_END_GRACE, function()
			if token == pulseEndToken then
				applyPulse()
			end
		end)
	end
end

-- Blizzard hide rule ---------------------------------------------------------

local function refreshBlizzard()
	local on = false
	for _, condition in ipairs(State.GetConditions()) do
		if condition == BLIZZARD then
			on = true
			break
		end
	end
	blizzard = on
end

-- Follows the Heaters folder's children: every part in it now and every one added or removed later, so no
-- evaluation has to list the folder. Dropping a folder (replaced or removed) forgets its parts.
local function unwatchHeaterFolder()
	for _, connection in ipairs(heaterFolderConns) do
		connection:Disconnect()
	end
	table.clear(heaterFolderConns)
	table.clear(heaterParts)
	heaterFolder = nil
end

local function addHeater(child: Instance)
	if child:IsA("BasePart") then
		heaterParts[child] = true
	end
end

local function removeHeater(child: Instance)
	heaterParts[child :: any] = nil
end

local function watchHeaterFolder(folder: Instance)
	unwatchHeaterFolder()
	heaterFolder = folder
	for _, child in ipairs(folder:GetChildren()) do
		addHeater(child)
	end
	table.insert(heaterFolderConns, folder.ChildAdded:Connect(addHeater))
	table.insert(heaterFolderConns, folder.ChildRemoved:Connect(removeHeater))
end

-- Finds Workspace.World.Heaters now or whenever the server makes it, and drops it if it goes. Safe to call again.
local function watchHeaters(world: Instance)
	for _, connection in ipairs(heaterWorldConns) do
		connection:Disconnect()
	end
	table.clear(heaterWorldConns)
	unwatchHeaterFolder()
	local existing = world:FindFirstChild(HEATER_FOLDER)
	if existing then
		watchHeaterFolder(existing)
	end
	table.insert(heaterWorldConns, world.ChildAdded:Connect(function(child: Instance)
		if child.Name == HEATER_FOLDER then
			watchHeaterFolder(child)
		end
	end))
	table.insert(heaterWorldConns, world.ChildRemoved:Connect(function(child: Instance)
		if child == heaterFolder then
			unwatchHeaterFolder()
		end
	end))
end

-- The lit heaters among the cached parts as flat spots, in place (rows are reused, so a steady heater count
-- allocates nothing); a heater past its ExpiresAt (server wall clock) is ignored even if its part has not been
-- removed yet. Position and attributes are read live, so a heater whose attributes arrive late is still seen.
local function readHeaters()
	local now = State.Now()
	local count = 0
	for part in pairs(heaterParts) do
		local radius = part:GetAttribute("Radius")
		local expires = part:GetAttribute("ExpiresAt")
		if type(radius) ~= "number" or (type(expires) == "number" and expires < now) then
			continue
		end
		count += 1
		local position = part.Position
		local spot = heaterSpots[count]
		if spot then
			spot.x, spot.z, spot.radius = position.X, position.Z, radius
		else
			heaterSpots[count] = { x = position.X, z = position.Z, radius = radius }
		end
	end
	heaterSpotCount = count
end

-- Whether a point is out of sight under the current rule: during a blizzard, farther than
-- BlizzardHideStuds from the player (flat distance) and outside every lit heater's radius.
local function hiddenAt(point: Vector3, at: Vector3): boolean
	if not blizzard then
		return false
	end
	local dx, dz = point.X - at.X, point.Z - at.Z
	if math.sqrt(dx * dx + dz * dz) <= Config.BlizzardHideStuds then
		return false
	end
	for index = 1, heaterSpotCount do
		local spot = heaterSpots[index]
		local hx, hz = point.X - spot.x, point.Z - spot.z
		if math.sqrt(hx * hx + hz * hz) <= spot.radius then
			return false
		end
	end
	return true
end

-- Draws or hides one record from its `hidden` flag: the server part (always invisible locally when a
-- mesh clone stands in for it), every part of the clone, the nameplate and the aura.
local function applyVisibility(record: Record)
	local hide = record.hidden or Spectacle.IsVeiled(record.part) -- an arrival veils the alien until its pop
	record.part.LocalTransparencyModifier = if hide or record.model then 1 else 0
	local model = record.model
	if model then
		local value = if hide then 1 else 0
		for _, descendant in ipairs(model:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.LocalTransparencyModifier = value
			end
		end
	end
	if record.plate.Parent then
		LabelGate.Set(record.plate, not hide and record.plateOn)
	end
	local light, glow = record.light, record.glow
	if light then
		light.Enabled = not hide
	end
	if glow then
		glow.Enabled = not hide
	end
	WildBehavior.SetShown(record.part, not hide)
	syncFx(record)
end

local judgePlates: (Vector3?) -> () -- defined after topOffsetOf; evaluate calls it
local platesSuppressed = false -- Round 19A: WildRenderer.SetPlatesSuppressed (a catch, a reveal or a discovery card is open)

-- Re-judges the hide rule for every tracked alien (and the Scanner Pulse's reveal, via applyPulse). Without
-- a blizzard everything is shown; with no character yet the hide rule changes nothing.
local function evaluate()
	lastEvaluate = os.clock()
	applyPulse()
	local at = rootPosition()
	if blizzard then
		if not at then
			return
		end
		readHeaters()
	end
	for _, record in pairs(records) do
		local hide = if at then hiddenAt(record.base.Position, at) else false
		if hide ~= record.hidden then
			record.hidden = hide
			applyVisibility(record)
		end
	end
	judgePlates(at)
end

-- Distance from a part's centre up to the top of what the player sees: half the part for a placeholder,
-- the mesh's top for a model (its feet are the part's bottom, which the band never moves).
local function topOffsetOf(part: Part, model: Model?): number
	if model then
		return Models.Height(model) - part.Size.Y / 2
	end
	return part.Size.Y / 2
end

-- The plate budget (Clean-UI-Pass, "World labels"; data/Hud Plates, Shared/PlateMath): of the aliens in range only the nearest MaxShown
-- wear a plate (a hard cap: six aliens 8 studs off draw five, Mac job 65), and the tier line shows only within TierStuds (farther, the
-- name alone). Of those, aliens within Config.NameplateStackRadiusStuds of each other form a stack: the one that appeared first keeps its
-- plate, each later one's stands Config.NameplateStackStepStuds higher (PlateMath.Stack), and past Plates.StackMaxDepth the plate is
-- dropped, so a crowd never climbs into the compass strip. A hidden alien (the blizzard rule, a veiled arrival) takes no place. Judged
-- with the hide rule, four times a second; a plate is written only when its state or lift changes. Without a character every plate shows.
function judgePlates(at: Vector3?)
	local plates = HudData.Plates
	local live: { Record } = {}
	local distances: { number } = {}
	for _, record in pairs(records) do
		if record.part.Parent then
			table.insert(live, record)
			if record.hidden then
				distances[#live] = math.huge
			elseif at then
				distances[#live] = (record.base.Position - at).Magnitude
			else
				distances[#live] = 0
			end
		end
	end
	local capped: { boolean }
	if Flags.Round19A then
		-- Round 19A: no world plates while the catch UI or a reveal is open; during the tutorial's first catch only the guided alien's plate;
		-- otherwise aliens of one species close together collapse to the nearest one before the cap is applied (PlateMath.Collapse).
		local rules = BehaviorData.plates
		if platesSuppressed then
			capped = PlateMath.OnlyGuided(#live, 0)
		elseif State.GetTutorial() <= rules.guidedStepMax then
			local guided = 0
			for index, record in ipairs(live) do
				if record.part:GetAttribute("ReservedFor") == localPlayer.UserId then
					guided = index
				end
			end
			capped = PlateMath.OnlyGuided(#live, guided)
		else
			local names: { string } = {}
			local cxs: { number } = {}
			local czs: { number } = {}
			for index, record in ipairs(live) do
				names[index] = record.species
				cxs[index], czs[index] = record.base.Position.X, record.base.Position.Z
			end
			local keeps = PlateMath.Collapse(names, cxs, czs, distances, rules.collapseStuds)
			local judged: { number } = {}
			for index, distance in ipairs(distances) do
				judged[index] = if keeps[index] then distance else math.huge
			end
			capped = PlateMath.Shown(judged, math.min(plates.MaxShown, rules.maxShown), Config.NameplateDistance)
		end
	else
		capped = PlateMath.Shown(distances, plates.MaxShown, Config.NameplateDistance)
	end
	-- The stack: only the aliens that made the cap, in the order they appeared in.
	local stacked: { Record } = {}
	for index, record in ipairs(live) do
		if capped[index] then
			table.insert(stacked, record)
		end
	end
	table.sort(stacked, function(a: Record, b: Record): boolean
		return a.order < b.order
	end)
	local xs: { number } = {}
	local zs: { number } = {}
	for index, record in ipairs(stacked) do
		local position = record.base.Position
		xs[index], zs[index] = position.X, position.Z
	end
	local lifts, keeps = PlateMath.Stack(xs, zs, Config.NameplateStackRadiusStuds, Config.NameplateStackStepStuds, plates.StackMaxDepth)
	local liftOf: { [Record]: number } = {}
	local keptSet: { [Record]: boolean } = {}
	for index, record in ipairs(stacked) do
		liftOf[record] = lifts[index]
		keptSet[record] = keeps[index]
	end
	for index, record in ipairs(live) do
		local on = capped[index] and keptSet[record] == true and record.plateNear
		local lift = liftOf[record] or 0
		local tierOn = on and PlateMath.TierShown(distances[index], plates.TierStuds)
		if tierOn ~= record.tierLabel.Visible then
			record.tierLabel.Visible = tierOn
		end
		if math.abs(lift - record.plateLift) > 1e-6 then
			record.plateLift = lift
			record.plate.StudsOffsetWorldSpace = plateOffset(topOffsetOf(record.part, record.model)) + Vector3.new(0, lift, 0)
		end
		if on ~= record.plateOn then
			record.plateOn = on
			applyVisibility(record)
		end
	end
end

-- Re-reads the part's Size attribute for a tracked alien (the server may set it after the part
-- appears) and moves the part, the clone and the plate to the new band, bottom unchanged.
local function applySize(record: Record)
	local factor = bandOf(record.part).scale
	if factor == record.sizeFactor then
		return
	end
	local ratio = factor / record.sizeFactor
	record.sizeFactor = factor
	local part = record.part
	part.Size = record.baseSize * factor
	record.base = record.restBase + Vector3.new(0, (part.Size.Y - record.baseSize.Y) / 2, 0)
	part.CFrame = record.base -- a record the render loop skips (hidden or far) still stands on its band's base
	local model = record.model
	if model then
		model:ScaleTo(model:GetScale() * ratio)
	end
	record.plate.StudsOffsetWorldSpace = plateOffset(topOffsetOf(part, model)) + Vector3.new(0, record.plateLift, 0)
	SpeciesFx.Refresh(record.fxTarget, factor) -- measured again at the new size
end

-- The tutorial trainee (round 5 FTUE: it read as a dark shape next to the dark avatar): a part reserved for this player while the
-- tutorial runs. It is never shadowed as an unknown species, and wears a bright Featured outline (Highlight, AlwaysOnTop so
-- trees and the rim of the hill do not hide it) that goes when it is caught or leaves. Presentation only.
local TRAINEE_OUTLINE_TRANSPARENCY = 0.1
local TRAINEE_FILL_TRANSPARENCY = 0.85
local traineeHighlights: { [Instance]: Highlight } = {}

local function isTrainee(part: Instance): boolean
	return part:GetAttribute("ReservedFor") == localPlayer.UserId and State.GetTutorial() <= #TutorialData.Steps
end

local function dressTrainee(part: Instance, adornee: Instance)
	local old = traineeHighlights[part]
	if old then
		old:Destroy()
	end
	local highlight = Instance.new("Highlight")
	highlight.Name = "TraineeOutline"
	highlight.Adornee = adornee
	highlight.FillColor = Theme.Colors.Featured
	highlight.FillTransparency = TRAINEE_FILL_TRANSPARENCY
	highlight.OutlineColor = Theme.Colors.Featured
	highlight.OutlineTransparency = TRAINEE_OUTLINE_TRANSPARENCY
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = adornee
	traineeHighlights[part] = highlight
end

local function track(instance: Instance)
	if not instance:IsA("Part") or records[instance] then
		return
	end
	local species = instance:GetAttribute("SpeciesId")
	local tier = instance:GetAttribute("Tier")
	if type(species) ~= "string" or type(tier) ~= "string" then
		return
	end
	local def: Types.SpeciesDef? = Species.ById[species]
	local displayName = if def then def.name else species
	local model: Model? = nil
	local modelBase: CFrame? = nil
	-- The band scales the server part itself (the placeholder, or the tap target behind a mesh) with its
	-- bottom held at the same height, so the part's top, the clone's top and the plate all follow.
	local baseSize = instance.Size
	local restBase = instance.CFrame
	-- The server part floats WildHoverStuds over the ground and the bob swings WildBobStuds either way, so a
	-- mesh whose feet sat at the part's bottom hovered (Studio 2026-10-06: 0.7 studs at the low point). The
	-- mesh stands WildHoverStuds minus WildBobStuds lower: its feet touch the ground at the bob's low point
	-- and lift a little at the top, a hop rather than a float.
	local feet = restBase.Position - Vector3.new(0, baseSize.Y / 2 + Config.WildHoverStuds - Config.WildBobStuds, 0)
	local factor = bandOf(instance).scale
	instance.Size = baseSize * factor
	local base = restBase + Vector3.new(0, (instance.Size.Y - baseSize.Y) / 2, 0)
	if def then
		model, modelBase = buildModel(def, feet, factor)
	end
	local plate, nameLabel, tierLabel = buildPlate(instance, displayName, tier, topOffsetOf(instance, model))
	local light, glow, glowImage = buildAura(instance, tier)
	local fxTarget: BasePart | Model = model or instance
	nextOrder += 1
	local record: Record = {
		part = instance,
		species = species,
		tier = tier,
		base = base,
		baseSize = baseSize,
		restBase = restBase,
		sizeFactor = factor,
		phase = rng:NextNumber(0, math.pi * 2),
		realColor = instance.Color,
		shadowed = false,
		pulseRevealed = false,
		hidden = false,
		plate = plate,
		plateScale = 1,
		plateLift = 0,
		order = nextOrder,
		nameLabel = nameLabel,
		tierLabel = tierLabel,
		plateOn = true,
		model = model,
		modelBase = modelBase,
		light = light,
		glow = glow,
		glowImage = glowImage,
		glowTween = nil,
		fxTarget = fxTarget,
		fxCleanup = SpeciesFx.Attach(fxTarget, species, tier, { scale = factor, arrival = instance :: Instance }), -- a Cosmic or Secret arrival plays its spawn moment once
		greet = nil,
		plateNear = true,
		bubbleConn = nil,
	}
	records[instance] = record
	instance.CFrame = base -- a record the render loop skips (hidden or far) still stands on its band's base
	Spectacle.Track(instance, {
		fxTarget = fxTarget,
		model = model,
		species = species,
		tier = tier,
		height = topOffsetOf(instance, model) + instance.Size.Y / 2,
		feet = modelBase or CFrame.new(feet),
		setVeil = function(_veiled: boolean)
			if records[instance] == record then
				applyVisibility(record)
			end
		end,
	})
	WildBehavior.Register(instance, species, modelBase, model) -- no-op with Flags.Round18 off
	if Flags.Round19A and model and modelBase then
		-- Round 19A: stand on the ground from the first frame, so a far alien (never posed) is not left at the old half-stud lift
		local offset, rot = WildBehavior.Rest(instance)
		if offset and rot then
			SpeciesFx.Place(model, (modelBase + offset) * rot)
		end
	end
	setPulse(record)
	local trainee = isTrainee(instance)
	if trainee then
		dressTrainee(instance, model or instance)
		if Flags.FieldHud then
			-- One marker for the tutorial alien (Round 16): Spectacle's "!" or heart bubble is switched off as it is made (it is parented
			-- last, so Enabled is false before it draws), the nameplate shows only close and the waypoint hands over to it (World/Waypoint).
			record.greet = GreetMath.New(rng:NextNumber())
			record.plateNear = false
			record.bubbleConn = instance.ChildAdded:Connect(function(child: Instance)
				if child:IsA("BillboardGui") and (child.Name == "SpectacleAlert" or child.Name == "SpectacleHeart") then
					child.Enabled = false
				end
			end)
		end
	end
	if not trainee and not known[species] and Prefs.Silhouettes() then
		if pulseCovers(record, pulseRunning()) then
			record.pulseRevealed = true -- an arrival in the pulsed biome is never shadowed; it is judged when the pulse ends
		else
			applyShadow(record)
		end
	end
end

-- The Silhouettes preference changed: off un-shadows everything at once; on re-shadows the uncaught
-- species standing beyond the reveal distance (the nearer ones would reveal on the next frame anyway),
-- except those the Scanner Pulse covers, which stay revealed until it ends.
local function applySilhouettes()
	local on = Prefs.Silhouettes()
	local running = pulseRunning()
	local at = rootPosition()
	for _, record in pairs(records) do
		if not on then
			reveal(record)
		elseif pulseCovers(record, running) then
			record.pulseRevealed = true
		else
			reshadowIfFar(record, at)
		end
	end
end

local function untrack(instance: Instance)
	local record = records[instance :: any]
	if record then
		records[instance :: any] = nil
		WildBehavior.Unregister(instance)
		local outline = traineeHighlights[instance]
		if outline then
			traineeHighlights[instance] = nil
			outline:Destroy()
		end
		local bubbleConn = record.bubbleConn
		if bubbleConn then
			bubbleConn:Disconnect()
		end
		if record.plate.Parent then
			record.plate:Destroy()
		end
		local pulse = record.glowTween
		if pulse then
			pulse:Cancel()
		end
		if record.light then
			record.light:Destroy()
		end
		if record.glow then
			record.glow:Destroy()
		end
		record.fxCleanup()
		local model = record.model
		-- the alien a catch is on goes to Spectacle for the outro (a spiral into the device, or a hop away)
		local handed = Spectacle.TakeOver(instance :: Part, model)
		Spectacle.Untrack(instance :: Part)
		if model and not handed then
			model:Destroy()
		end
	end
end

-- Reserved spawns -----------------------------------------------------------
-- A summoned Warden for one player carries the number attribute ReservedFor (their UserId). Everyone
-- else never tracks it: no plate, no bob, out of Nearest and PartAtScreenPoint, and locally invisible.

local reservedConns: { [Part]: RBXScriptConnection } = {}
local sizeConns: { [Part]: RBXScriptConnection } = {}

local function reservedForOther(part: Part): boolean
	local reservedFor = part:GetAttribute("ReservedFor")
	return type(reservedFor) == "number" and reservedFor ~= localPlayer.UserId
end

-- Tracks or hides a wild part by its reservation; runs on arrival and whenever ReservedFor changes.
-- A tracked part stays invisible when a mesh clone stands in for it.
local function consider(instance: Instance)
	if not instance:IsA("Part") then
		return
	end
	if reservedForOther(instance) then
		local record = records[instance]
		if record then
			instance.CFrame = record.restBase -- park it so a later reveal starts from rest,
			instance.Size = record.baseSize -- at the server's size, so the band is not applied twice
			untrack(instance)
		end
		instance.LocalTransparencyModifier = 1
		return
	end
	track(instance)
	local record = records[instance]
	if record then
		local at = rootPosition()
		record.hidden = if at then hiddenAt(record.base.Position, at) else false -- a new arrival never flashes into view
		applyVisibility(record)
	else
		instance.LocalTransparencyModifier = 0
	end
end

local function watch(instance: Instance)
	if not instance:IsA("Part") then
		return
	end
	if not reservedConns[instance] then
		reservedConns[instance] = instance:GetAttributeChangedSignal("ReservedFor"):Connect(function()
			consider(instance)
		end)
	end
	if not sizeConns[instance] then
		sizeConns[instance] = instance:GetAttributeChangedSignal("Size"):Connect(function()
			local record = records[instance]
			if record then
				applySize(record)
			end
		end)
	end
	consider(instance)
end

local function unwatch(instance: Instance)
	untrack(instance)
	local connection = reservedConns[instance :: any]
	if connection then
		connection:Disconnect()
		reservedConns[instance :: any] = nil
	end
	local sizeConnection = sizeConns[instance :: any]
	if sizeConnection then
		sizeConnection:Disconnect()
		sizeConns[instance :: any] = nil
	end
end

-- Holds a nameplate's height on the screen at Config.NameplateMaxScreenShare as the camera comes close (Shared/PlateMath): a
-- stud-sized billboard grows as 1 / distance, and within a few studs it covered the screen and its neighbours (Studio
-- 2026-10-22). Beyond the clamp (about 14 studs at the default field of view) the plate is exactly its stud size, as before.
-- Writes Size only when the factor moves more than NameplateRescaleStep, and only inside NameplateDistance (it is not drawn
-- farther).
local function clampPlate(record: Record, cameraPosition: Vector3, fov: number)
	local plate = record.plate
	local distance = (record.part.Position + plate.StudsOffsetWorldSpace - cameraPosition).Magnitude
	if distance > Config.NameplateDistance then
		return
	end
	local scale = PlateMath.Scale(distance, PLATE_STUDS_H, fov, Config.NameplateMaxScreenShare, Config.NameplateMinScale)
	if math.abs(scale / record.plateScale - 1) <= Config.NameplateRescaleStep and (scale < 1 or record.plateScale == 1) then
		return
	end
	record.plateScale = scale
	plate.Size = UDim2.fromScale(PLATE_STUDS_W * scale, PLATE_STUDS_H * scale)
end

-- The tutorial alien's charm (Round 16, Flags.FieldHud; decisions in Shared/GreetMath, numbers in data/Greet). Called from the render loop
-- only for a record already inside SpawnCullDistance, and only the one alien that has a `greet` state, so far aliens cost nothing. A notice
-- is a hop and a small puff; an idle beat is a hop, a look about or a wiggle; both ask the rig for a presentation state (AlienStates).
-- Reduced Motion: no hop, no puff, no beat. The plate hand-over runs regardless (it is not motion).
local function greetStep(record: Record, at: Vector3, now: number)
	local greet = record.greet
	if not greet then
		return
	end
	if not isTrainee(record.part) then
		record.greet = nil -- the tutorial is over (or the alien is not the player's): back to the ordinary plate
		record.plateNear = true
		local conn = record.bubbleConn
		if conn then
			conn:Disconnect()
			record.bubbleConn = nil
		end
		return
	end
	local dx, dz = record.base.Position.X - at.X, record.base.Position.Z - at.Z
	local distance = math.sqrt(dx * dx + dz * dz)
	local markers = GreetData.Markers
	record.plateNear = GreetMath.Within(record.plateNear, distance, markers.PlateStuds, markers.PlateExitStuds)
	local model = record.model
	if not model or Prefs.ReducedMotion() then
		return
	end
	if GreetMath.Step(greet, distance, now) == "Notice" then
		if RigAnimator.SetState(model, GreetData.Notice.State) then
			StateFx.Burst(model, record.species, GreetData.Notice.Recipe)
		end
		return
	end
	local beat = GreetMath.IdleDue(greet, distance, now)
	if beat then
		RigAnimator.SetState(model, beat)
	end
end

-- Round 17 (Flags.FieldHud): contextual interaction highlight. One Highlight, moved to the wild alien nearest the player inside
-- data/Hud WildFocus.Studs: white out of catch range, Confirm green inside it (the alien the Catch! button will take). The
-- tutorial alien keeps its own outline. Presentation only.
local focusHighlight: Highlight? = nil

local function focusNearest(at: Vector3?)
	local best: Record? = nil
	local bestDistance = HudData.WildFocus.Studs
	if at then
		for part, record in pairs(records) do
			if part.Parent and not record.hidden and not traineeHighlights[part] then
				local distance = (record.base.Position - at).Magnitude
				if distance <= bestDistance then
					best = record
					bestDistance = distance
				end
			end
		end
	end
	if not best then
		if focusHighlight then
			focusHighlight.Enabled = false
			focusHighlight.Adornee = nil
		end
		return
	end
	local highlight: Highlight
	if focusHighlight then
		highlight = focusHighlight
	else
		highlight = Instance.new("Highlight")
		highlight.Name = "FocusOutline"
		highlight.FillTransparency = 1
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.Parent = Workspace
		focusHighlight = highlight
	end
	local near = bestDistance <= Config.CaptureInteractDistance
	highlight.Adornee = best.model or best.part
	highlight.OutlineColor = if near then Theme.Colors.Confirm else Theme.Colors.White
	highlight.OutlineTransparency = if near then HudData.WildFocus.NearTransparency else HudData.WildFocus.FarTransparency
	highlight.Enabled = true
end

local function onRender()
	local now = os.clock()
	local at = rootPosition()
	local omega = math.pi * 2 * Config.WildBobHz
	if now - lastEvaluate >= EVALUATE_SECONDS then
		evaluate()
		if Flags.FieldHud then
			focusNearest(at)
		end
	end
	local camera = Workspace.CurrentCamera
	local cameraPosition = if camera then camera.CFrame.Position else nil
	local fov = if camera then camera.FieldOfView else 0 -- read only with a camera
	local cullSquared = Config.SpawnCullDistance * Config.SpawnCullDistance
	for part, record in pairs(records) do
		if not part.Parent then
			continue
		end
		local position = record.base.Position
		if at then
			-- Nobody can see a blizzard-hidden alien, and one beyond SpawnCullDistance (flat, as the server
			-- measures it) is another player's: no bob, no PivotTo, no reveal. No character root: nothing skipped.
			local dx, dz = position.X - at.X, position.Z - at.Z
			if record.hidden or dx * dx + dz * dz > cullSquared then
				continue
			end
		end
		local lift = Vector3.new(0, math.sin(now * omega + record.phase) * Config.WildBobStuds, 0)
		local offset, yaw, pitch, roll = Spectacle.PoseOf(part) -- the walk, the idle, the turn, the hops (World.Spectacle)
		local model, modelBase = record.model, record.modelBase
		local facing = facingOverride
		if model and modelBase and facing and record.species == facing.species and (record.restBase.Position - facing.near).Magnitude <= facing.radius then
			-- Round 19C: the scripted introduction turns this alien to face `target` (feet planted, no walk): the crash cinematic's Moop beat.
			part.CFrame = record.base + lift + offset
			local at3 = (modelBase + lift + offset).Position
			SpeciesFx.Place(model, CFrame.lookAt(at3, Vector3.new(facing.target.X, at3.Y, facing.target.Z)) * CFrame.Angles(0, math.rad(facing.yawOffset), 0))
		elseif model and modelBase then
			part.CFrame = record.base + lift + offset
			local behave, behaveRot = WildBehavior.Pose(part, modelBase, now, at, record.part.Size.Y) -- Round 18: grounded locomotion replaces the bob
			if behave and behaveRot then
				SpeciesFx.Place(model, (modelBase + behave + offset) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, roll) * behaveRot)
			else
				SpeciesFx.Place(model, (modelBase + lift + offset) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, roll))
			end
		else
			SpeciesFx.Place(part, record.base + lift + offset)
		end
		if at and record.greet then
			greetStep(record, at, now)
		end
		if at and record.shadowed and (position - at).Magnitude <= Config.ShadowRevealDistance then
			reveal(record)
		end
		if cameraPosition then
			clampPlate(record, cameraPosition, fov)
		end
	end
end

-- Public API -------------------------------------------------------------

-- `knownSpecies` is the set of species the player has caught (from the profile's codex).
function WildRenderer.Start(knownSpecies: { [string]: boolean })
	known = knownSpecies
	if not visualFolder then
		local created = Instance.new("Folder")
		created.Name = VISUAL_FOLDER
		created.Parent = Workspace
		visualFolder = created
	end
	if not Models.Available() then
		warn(("[%s] WildRenderer: ReplicatedStorage.%s is missing; placeholder shapes in use"):format(Config.WorkingTitle, Config.ModelFolderName))
	end
	Spectacle.Start(known)
	local world = Workspace:WaitForChild("World")
	local wild = world:WaitForChild("Wild") -- a Persistent Model (Shared/WorldContainer): every spawn part arrives, whatever the streaming radius
	wildFolder = wild
	watchHeaters(world)
	for _, child in ipairs(wild:GetChildren()) do
		watch(child)
	end
	wild.ChildAdded:Connect(watch)
	wild.ChildRemoved:Connect(unwatch)
	if not prefsConn then
		prefsConn = Prefs.OnChanged(function()
			applySilhouettes()
			applyAuraMotion()
		end)
	end
	if not clockConn then
		clockConn = State.OnChanged("clock", function()
			refreshBlizzard()
			evaluate()
		end)
	end
	if not buffsConn then
		buffsConn = State.OnChanged("buffs", applyPulse)
	end
	if not biomeConn then
		biomeConn = State.OnChanged("biome", applyPulse) -- leaving the biome uncovers what the pulse revealed there
	end
	refreshBlizzard()
	if renderConn then
		renderConn:Disconnect()
	end
	renderConn = RunService.RenderStepped:Connect(onRender)
end

-- A species was just caught: it is no longer a silhouette anywhere.
-- Round 19A: true hides every world nameplate (the catch UI, a reveal or a discovery card is open); false lets the budget decide again.
-- The bootstrap (client/init) and the card screens call it; it judges at once so the plates go the same frame.
function WildRenderer.SetPlatesSuppressed(on: boolean)
	if platesSuppressed == on then
		return
	end
	platesSuppressed = on
	judgePlates(rootPosition())
end

function WildRenderer.MarkKnown(species: string)
	known[species] = true
	for _, record in pairs(records) do
		if record.species == species then
			reveal(record)
		end
	end
end

-- Round 19C: turn the alien of `species` standing within `radius` of `near` to face `target` (nil clears it). Presentation only; the cinematic sets
-- it for the Moop beat and always clears it in its cleanup.
type FacingOverride = { species: string, near: Vector3, radius: number, target: Vector3, yawOffset: number }
function WildRenderer.SetFacing(species: string?, near: Vector3?, radius: number?, target: Vector3?, yawOffsetDegrees: number?)
	if species and near and target then
		facingOverride = { species = species, near = near, radius = radius or 8, target = target, yawOffset = yawOffsetDegrees or 0 }
	else
		facingOverride = nil
	end
end

-- Round 19C: how tall the rendered alien of `species` nearest `near` is (its model's extents; nil when it has none), so a camera can frame it by its real size.
function WildRenderer.RenderedHeight(species: string, near: Vector3, radius: number): number?
	for part, record in pairs(records) do
		if part.Parent and record.species == species and record.model and (record.restBase.Position - near).Magnitude <= radius then
			return record.model:GetExtentsSize().Y
		end
	end
	return nil
end

-- Round 19B: where the nearest live, shown alien of `species` stands (its feet, the resting pose) within maxDistance of `at`, or nil when
-- none is tracked there. The crash cinematic frames it; it never invents one.
function WildRenderer.NearestSpeciesPosition(species: string, at: Vector3, maxDistance: number): Vector3?
	local best: Vector3? = nil
	local bestDistance = maxDistance
	for part, record in pairs(records) do
		if part.Parent and record.species == species and not record.hidden then
			local position = record.restBase.Position
			local distance = (position - at).Magnitude
			if distance <= bestDistance then
				best = position
				bestDistance = distance
			end
		end
	end
	return best
end

-- Round 19C closeout: the same alien as NearestSpeciesPosition (chosen by where the server placed it), but answered with where it is SHOWN: its rest
-- point plus the walk it has done since (WildBehavior's last offset, flat). A camera that must keep the alien apart from the avatar needs this one:
-- measured 2026-12-28, the first-encounter view was solved against the rest point while the walking Moop stood studs away, right behind the avatar.
function WildRenderer.NearestSpeciesShownPosition(species: string, at: Vector3, maxDistance: number): Vector3?
	local best: Vector3? = nil
	local bestDistance = maxDistance
	for part, record in pairs(records) do
		if part.Parent and record.species == species and not record.hidden then
			local position = record.restBase.Position
			local distance = (position - at).Magnitude
			if distance <= bestDistance then
				bestDistance = distance
				local walked = if record.model and record.modelBase then WildBehavior.Rest(part) else nil
				best = if walked then position + Vector3.new(walked.X, 0, walked.Z) else position
			end
		end
	end
	return best
end

-- The nearest wild part within maxDistance of the player, with its distance.
function WildRenderer.Nearest(maxDistance: number): (Part?, number)
	local at = rootPosition()
	if not at then
		return nil, math.huge
	end
	local best: Part? = nil
	local bestDistance = maxDistance
	for part, record in pairs(records) do
		if part.Parent then
			local distance = (record.base.Position - at).Magnitude
			if distance <= bestDistance then
				best = part
				bestDistance = distance
			end
		end
	end
	return best, bestDistance
end

-- True while the player's Scanner Pulse runs (the buff's end time on the server clock is still ahead).
-- The radar reads it too, so both draw the same pulse.
function WildRenderer.ScannerPulseActive(): boolean
	return pulseRunning()
end

-- True while the blizzard hide rule has this alien out of sight (the radar skips it). An untracked part
-- is not hidden by this rule.
function WildRenderer.IsHidden(part: Part): boolean
	local record = records[part]
	return record ~= nil and record.hidden
end

-- The wild part under a screen point, if any (tap-to-catch on the alien itself). Mesh clones have
-- CanQuery off, so the ray only ever meets the server parts, visible or not.
function WildRenderer.PartAtScreenPoint(x: number, y: number): Part?
	local camera = Workspace.CurrentCamera
	local wild = wildFolder
	if not camera or not wild then
		return nil
	end
	-- Only tracked parts are candidates, so an invisible reserved spawn never shadows the alien behind it.
	local tracked: { Instance } = {}
	for part, record in pairs(records) do
		if part.Parent == wild and not record.hidden then
			table.insert(tracked, part)
		end
	end
	if #tracked == 0 then
		return nil
	end
	local ray = camera:ScreenPointToRay(x, y) -- input positions include the GUI inset
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = tracked
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * 200, params)
	if hit and hit.Instance:IsA("Part") and records[hit.Instance] then
		return hit.Instance
	end
	return nil
end

return WildRenderer
