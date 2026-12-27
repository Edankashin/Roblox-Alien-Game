--!strict
-- StarterPlayerScripts.Client.World.CampRenderer: the player's own camp, drawn locally from the profile
-- mirror (State). The server never builds a camp; it only pushes stations, aliens and module progress,
-- and this module turns those into parts under a client-created Workspace.ClientCamp folder (made with
-- Instance.new on the client, so nothing here replicates). Layout numbers come from data.Camp, the
-- camp pad centre is the origin, and everything rests on Workspace.World.MeadowFloor.
--
-- Ship: a landing slab plus one part per module of the current world. Complete modules are solid;
-- the module being built pulses as a ghost; later modules sit as faint ghosts. Completion is judged
-- the same way the Ship screen does, by extrapolating progress with Economy.progressAt, so a module
-- snaps in the moment the clock says it is done, before the server's push arrives.
-- Stations: one block per unlocked job with a nameplate (station name, then what it is for until an alien works there, then its
-- Scrap per minute with the word Scrap in it: playtest 1, 2026-11-05, read "+540/min" as a 540-minute unlock).
-- Imported meshes (Shared/Props, named in Camp.Props): the ship's hull stands on the slab and each
-- station has its own model; the part-built slab and station blocks stay as invisible anchors under them
-- (nameplates, collision and the lift read the parts) and are the visible fallback when a mesh was never
-- imported. The module parts stay placeholders either way: their ghost, pulse and snap-pop visuals are
-- part-based. OnModuleSnapped tells the bootstrap each time one snaps in, so it can play Vfx.Assemble (Vfx requires
-- this module, so this module cannot require Vfx).
-- Workers: a small placeholder per assigned alien in the slot row beside its station, bobbing locally,
-- or the species mesh (World.Models) at Camp.WorkerScale stood on the slot pad when one exists. A worker is
-- drawn a growth step taller per stage (Shared.Growth.ScaleMultiplier) and pops when it grows.
-- Species effects (data/Effects, World.SpeciesFx): each worker is attached on arrival and released with it; its bob places it
-- through SpeciesFx.Place, which adds the idle motion (its facing stays the station's: keepFacing), and a finished growth pop
-- rebuilds its effects at the new size (SpeciesFx.Refresh). SpeciesFx does not require this module, only the other way round.
-- Lift-off (BeginLaunch, EndLaunch): the server moves the profile to the next world the moment a launch is accepted, and the
-- mirror's pushes (WorldChanged, ModulesChanged) would rebuild the camp for that world while the ship rises. LaunchSequence
-- closes a latch (Shared/LaunchLatch) before the lift; the camp pushes that arrive meanwhile are held, not drawn, and the one
-- redraw they ask for runs when the sequence opens the latch again, behind the black fade.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared:WaitForChild("types"):WaitForChild("Types"))
local Theme = require(Shared:WaitForChild("Theme"))
local Economy = require(Shared:WaitForChild("Economy"))
local Growth = require(Shared:WaitForChild("Growth"))
local Props = require(Shared:WaitForChild("Props"))
local Place = require(Shared:WaitForChild("Place"))
local StationNames = require(Shared:WaitForChild("StationNames"))
local LaunchLatch = require(Shared:WaitForChild("LaunchLatch"))
local Net = require(Shared:WaitForChild("Net"))
local CrewWorkMath = require(Shared:WaitForChild("CrewWorkMath"))
local CrewWorkData = require(Shared:WaitForChild("data"):WaitForChild("CrewWork"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Camp = require(Shared:WaitForChild("data"):WaitForChild("Camp"))
local NeonTone = require(Shared:WaitForChild("NeonTone"))
local StationSkins = require(Shared:WaitForChild("data"):WaitForChild("StationSkins"))
local Jobs = require(Shared:WaitForChild("data"):WaitForChild("Jobs"))
local Modules = require(Shared:WaitForChild("data"):WaitForChild("Modules"))
local Species = require(Shared:WaitForChild("data"):WaitForChild("Species"))
local Sizes = require(Shared:WaitForChild("data"):WaitForChild("Sizes"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local State = require(script.Parent.Parent:WaitForChild("State"))
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))
local Builder = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Builder"))
local Models = require(script.Parent:WaitForChild("Models"))
local SpeciesFx = require(script.Parent:WaitForChild("SpeciesFx"))
local WardrobeFx = require(script.Parent:WaitForChild("WardrobeFx")) -- the equipped Ship Wardrobe paint and flag (World/WardrobeFx)
local RigAnimator = require(script.Parent:WaitForChild("RigAnimator"))
local ShipArtBuilder = require(script.Parent:WaitForChild("ShipArtBuilder")) -- Flags.ShipArt: the Studio preview of the Part-built ships (the live ship is not replaced)
local WreckShip = require(script.Parent:WaitForChild("WreckShip")) -- Round 18 (Flags.Round18): the wrecked shuttle on the World 1 pad, repaired module by module
local ExpeditionStations = require(script.Parent:WaitForChild("ExpeditionStations")) -- Round 18: the World 1 stations' workplace looks and equipment

local CampRenderer = {}

local FOLDER_NAME = "ClientCamp"
local REFRESH_SECONDS = 0.5 -- module progress is re-read this often between server pushes
local PLATE_LIFT = 1.2 -- studs between the top of a part (plus its bob) and its nameplate

-- Cylinders point along X. Camp cylinders stand upright like Meadow's trees, except these, which are
-- antennas and keep their axis along X.
local HORIZONTAL_CYLINDERS: { [string]: boolean } = { NavArray = true, BeaconArray = true, LinkArray = true } -- each world's array slot

local SHAPES: { [string]: Enum.PartType } = {
	Ball = Enum.PartType.Ball,
	Block = Enum.PartType.Block,
	Cylinder = Enum.PartType.Cylinder,
}

type JobDef = { name: string, station: string, verb: string, commonsOnly: boolean, unlockWorld: number }
local jobDefs: { [string]: JobDef } = Jobs.Jobs

type ModuleVisual = "Complete" | "Active" | "Ghost"

type ModuleRecord = {
	id: string,
	part: Part,
	targetSize: Vector3,
	visual: ModuleVisual?, -- nil until the first evaluation
	pulse: Tween?,
}

type StationRecord = {
	job: string,
	part: Part,
	rateLabel: TextLabel,
}

type WorkerRecord = {
	uid: string,
	job: string,
	slot: number,
	species: string,
	size: string, -- the record's size band id the worker is drawn at (data/Sizes)
	stage: string, -- the record's growth stage id the worker is drawn at (data/Growth)
	part: Part, -- the placeholder, or an invisible anchor as tall as the mesh that carries the plate and the bob
	base: CFrame,
	phase: number,
	model: Model?, -- the mesh clone when the species has one
	modelBase: CFrame?, -- its rest pivot: feet on the slot pad, facing the station
	modelScale: number, -- the mesh's absolute scale as built, what a pop returns to
	restSize: Vector3, -- the placeholder's size as built (the pop's rest size when there is no mesh)
	pop: Tween?, -- the growth pop while it plays
	popValue: NumberValue?, -- the pop's factor, tweened from Camp.SnapPopScale to 1
	fxTarget: BasePart | Model, -- what SpeciesFx is attached to: the mesh clone, else the part
	fxCleanup: () -> (), -- releases the species effects
	introAt: number?, -- Round 16 (Flags.FieldHud): when the newly seated alien started its first sequence (cheer, walk, nod); nil once done or never
	introPhase: string?, -- the phase the sequence is in (Shared/CrewWorkMath)
	wantState: string?, -- the presentation state still to be taken (a request a higher priority refused is retried)
	arrival: Vector3, -- from the slot to the arrival point (the walk-in's start)
}

local localPlayer = Players.LocalPlayer
local rng = Random.new()

local folder: Folder? = nil
local floorTop: number? = nil
local builtWorld: number? = nil
local shipCentre: Vector3 = Camp.ShipOffset
local modules: { ModuleRecord } = {}
local shipBase: Part? = nil -- the landing slab; the module parts live in `modules`
local shipBeacon: Part? = nil -- the light column over the build pad until the first module is built (FTUE: the dead CrashShip must not read as "your ship")
local liftRest: { [BasePart]: CFrame }? = nil -- where each ship part rested before LiftShip; nil while landed
local liftTweens: { Tween } = {}
local stations: { [string]: StationRecord } = {}
local workers: { [string]: WorkerRecord } = {}
local connections: { RBXScriptConnection } = {}
local latch = LaunchLatch.new() :: LaunchLatch.Latch<string> -- closed while the ship lifts off; holds the camp pushes (the topic that carried the last)
local snapListeners: { (moduleId: string, part: BasePart) -> () } = {} -- see OnModuleSnapped
local running = false
local primed = false -- Round 16: the camp has drawn its seated aliens once, so a worker that appears later was just assigned (not a join)
local pops = CrewWorkMath.NewPops() -- the Scrap pops over the crew (a real income amount each; Shared/CrewWorkMath)
local popRotation = 0 -- which worker the next pop rises from
local incomeConn: RBXScriptConnection? = nil
local wreck: WreckShip.Handle? = nil -- Round 18: the wrecked shuttle standing in place of the plain ship stages (World 1)
local stationRigs: { [string]: ExpeditionStations.Rig } = {} -- Round 18: the expedition look of each World 1 station
local payoutCount = 0 -- Round 18: real server-confirmed crew payouts seen this session (the first few and then every Nth hop into the ship fund)
local hopRotation = 0
local firstPayoutEvent = Instance.new("BindableEvent") -- fires once per session at the first confirmed crew payout: (amount, job)
local payoutHopEvent = Instance.new("BindableEvent") -- fires at every payout that sends a scrap bit into the fund: (amount, job, payoutNumber)

-- Parts -------------------------------------------------------------------

local function newPart(name: string, shape: Enum.PartType, size: Vector3, cframe: CFrame, hex: string, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	part.Size = size
	part.CFrame = cframe
	part.Color = Color3.fromHex(hex)
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

-- Size and rotation for a placeholder so its world extents match the data's (width, height, depth).
-- An upright cylinder swaps X and Y and rolls 90 degrees, the way Meadow stands its trunks up.
local function orient(id: string, shape: string, size: Vector3): (Vector3, CFrame)
	if shape == "Cylinder" and not HORIZONTAL_CYLINDERS[id] then
		return Vector3.new(size.Y, size.X, size.Z), CFrame.Angles(0, 0, math.rad(90))
	end
	return size, CFrame.identity
end

local function groundY(): number
	return floorTop or 0
end

-- Nameplates ---------------------------------------------------------------

-- A two-line plate above a part, built with Builder so it is Fredoka One, outlined and Scale-only.
-- Returns the plate and the second line so callers can update or hide it.
local function buildPlate(part: Part, lift: number, line1: string, line2: string, line2Color: Color3): (BillboardGui, TextLabel)
	local plate = Instance.new("BillboardGui")
	plate.Name = "Nameplate"
	plate.Adornee = part
	plate.Size = UDim2.fromScale(7, 2) -- studs
	plate.StudsOffsetWorldSpace = Vector3.new(0, part.Size.Y / 2 + lift + PLATE_LIFT, 0)
	plate.MaxDistance = if Flags.Round18 then Camp.ConsolePlateDistance else Config.NameplateDistance
	plate.AlwaysOnTop = false
	plate.LightInfluence = 0
	plate.ResetOnSpawn = false
	Builder.label({
		parent = plate,
		name = "Name",
		text = line1,
		textSize = Theme.TextSize.Label,
		size = UDim2.fromScale(1, 0.55),
	})
	local second = Builder.label({
		parent = plate,
		name = "Detail",
		text = line2,
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0, 0.55),
		size = UDim2.fromScale(1, 0.45),
		color = line2Color,
	})
	plate.Parent = part
	return plate, second
end

-- Ship -----------------------------------------------------------------------

local function stopPulse(record: ModuleRecord)
	local pulse = record.pulse
	if pulse then
		pulse:Cancel()
		record.pulse = nil
	end
end

local function snapIn(record: ModuleRecord)
	record.part.Size = record.targetSize * Camp.SnapPopScale
	TweenService:Create(
		record.part,
		TweenInfo.new(Theme.Tween.Open, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Size = record.targetSize }
	):Play()
end

local function applyVisual(record: ModuleRecord, visual: ModuleVisual)
	local previous = record.visual
	if previous == visual then
		return
	end
	record.visual = visual
	stopPulse(record)
	local part = record.part
	if ShipArtBuilder.LiveActive() or wreck ~= nil then
		-- Flags.ShipArt or Flags.Round18: the Part-built ship shows the stages; this record only keeps the module's place for the snap listeners
		part.Transparency = 1
		part.CanCollide = false
		part.CanQuery = false
		if visual == "Complete" and previous ~= nil then
			for _, listener in ipairs(snapListeners) do
				task.spawn(listener, record.id, part)
			end
		end
		return
	end
	if visual == "Complete" then
		part.Transparency = 0
		part.CanCollide = true
		part.CanQuery = true
		-- a new module can be the ship's new body: redraw the Wardrobe once the snap has settled at its rest size
		task.delay(Theme.Tween.Open, function()
			local slab = shipBase
			if slab and slab.Parent and liftRest == nil then
				WardrobeFx.ApplyShip(slab)
			end
		end)
		if previous ~= nil then
			for _, listener in ipairs(snapListeners) do
				task.spawn(listener, record.id, part) -- before the pop sets its scale, so the listener sees the rest size
			end
			snapIn(record)
		end
	elseif visual == "Active" then
		part.CanCollide = false
		part.CanQuery = false
		part.Transparency = Camp.GhostTransparency
		local pulse = TweenService:Create(
			part,
			TweenInfo.new(Camp.ActivePulseSeconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Transparency = 0.5 }
		)
		record.pulse = pulse
		pulse:Play()
	else
		part.CanCollide = false
		part.CanQuery = false
		part.Transparency = Camp.GhostTransparency
	end
end

-- Progress as the Ship screen shows it: the server's last write extrapolated at the pushed assembly speed.
local function visuallyComplete(profile: Types.Profile, world: number, def: Modules.ModuleDef): boolean
	local state = Economy.moduleState(profile, world, def.id)
	if not state then
		return false
	end
	if Economy.isComplete(state) then
		return true
	end
	local speed = State.GetRate().assemblySpeed[def.job] or Config.AssemblyPlayerSpeed
	return Economy.progressAt(def, state, speed, State.Now()) >= 1
end

local function refreshModules()
	if not State.Has() or builtWorld == nil then
		return
	end
	local profile = State.Get()
	local world = builtWorld
	local activeSeen = false
	local anyComplete = false
	for _, record in ipairs(modules) do
		local def = Economy.moduleDef(world, record.id)
		if not def then
			continue
		end
		if visuallyComplete(profile, world, def) then
			anyComplete = true
			applyVisual(record, "Complete")
		elseif not activeSeen then
			activeSeen = true
			applyVisual(record, "Active")
		else
			applyVisual(record, "Ghost")
		end
	end
	if ShipArtBuilder.LiveActive() then
		local installed = 0
		for _, record in ipairs(modules) do
			if record.visual == "Complete" then
				installed += 1
			end
		end
		ShipArtBuilder.LiveSet(installed)
	end
	local ship = wreck
	if ship then
		-- Round 18: the wreck's repair stage is the number of installed modules; the module being assembled (started, not done) shows its scaffold
		local installed = 0
		local assembling: number? = nil
		for index, record in ipairs(modules) do
			if record.visual == "Complete" then
				installed += 1
			elseif record.visual == "Active" and assembling == nil then
				local state = Economy.moduleState(profile, world, record.id)
				if state ~= nil and state.started then
					assembling = index
				end
			end
		end
		local forced, forcedAssemble = WreckShip.PreviewStage() -- Studio knob: Workspace attributes DevWreckStage, DevWreckAssemble
		if forced ~= nil then
			installed, assembling = forced, forcedAssemble
		end
		WreckShip.SetStage(ship, installed, assembling)
	end
	local beacon = shipBeacon
	if beacon and anyComplete then
		shipBeacon = nil
		beacon:Destroy()
	end
end

-- The beacon over the real build pad (round 5 FTUE: playtesters walked to the dead CrashShip landmark, which looks like a
-- ship). A tall soft Neon column in the Featured colour with a "Your Ship" plate on top, seen from far; it goes once a module
-- stands, when the ship itself is the landmark. Client-only, from the Theme colour and the strings table.
local BEACON_WIDTH = 1.4 -- studs
local BEACON_HEIGHT = 46 -- studs: above the camp's trees, below the crash dive's start
local BEACON_TRANSPARENCY = 0.6
local BEACON_PLATE_DISTANCE = 220 -- studs: the label reads from the spawn and from the first plate walks

local function buildBeacon(parent: Folder, baseTop: Vector3)
	local column = newPart("ShipBeacon", Enum.PartType.Block, Vector3.new(BEACON_WIDTH, BEACON_HEIGHT, BEACON_WIDTH), CFrame.new(baseTop + Vector3.new(0, BEACON_HEIGHT / 2, 0)), "FFFFFF", parent)
	column.Color = Theme.Colors.Featured
	column.Material = Enum.Material.Neon
	column.Transparency = BEACON_TRANSPARENCY
	column.CanCollide = false
	column.CanQuery = false
	column.CanTouch = false
	local plate = Instance.new("BillboardGui")
	plate.Name = "ShipPlate"
	plate.Adornee = column
	plate.Size = UDim2.fromScale(9, 2.2) -- studs
	plate.StudsOffsetWorldSpace = Vector3.new(0, BEACON_HEIGHT / 2 + 2, 0)
	plate.MaxDistance = BEACON_PLATE_DISTANCE
	plate.AlwaysOnTop = true
	plate.LightInfluence = 0
	plate.ResetOnSpawn = false
	Builder.label({
		parent = plate,
		name = "Title",
		text = Strings.SHIP_TITLE,
		textSize = Theme.TextSize.Label,
		size = UDim2.fromScale(1, 1),
		color = Theme.Colors.Featured,
	})
	plate.Parent = column
	shipBeacon = column
	-- Round 16 (first impressions): one marker at a time. Until the first tutorial step (the first catch) is done the column and its
	-- plate stay dark, so the first screen points at the alien only; they light for the plates and the Build step as before.
	if Flags.FieldHud and State.GetTutorial() <= 1 then
		column.Transparency = 1
		plate.Enabled = false
		task.spawn(function()
			while column.Parent ~= nil and State.GetTutorial() <= 1 do
				task.wait(0.5)
			end
			if column.Parent ~= nil then
				column.Transparency = BEACON_TRANSPARENCY
				plate.Enabled = true
			end
		end)
	end
end

local function buildShip(parent: Folder, world: number)
	local base = Camp.ShipBaseSize
	local baseCentre = Vector3.new(Camp.ShipOffset.X, groundY() + Camp.ShipOffset.Y + base.Y / 2, Camp.ShipOffset.Z)
	shipCentre = baseCentre
	local slab = newPart("ShipBase", Enum.PartType.Block, base, CFrame.new(baseCentre), Camp.ShipBaseColor, parent)
	shipBase = slab
	-- Flags.ShipArt: the Part-built ship of this world (built with the stage the real installed modules give), standing where the hull would
	local installedNow = 0
	if Flags.ShipArt and State.Has() then
		local profile = State.Get()
		for _, def in ipairs(Economy.moduleDefs(world)) do
			if visuallyComplete(profile, world, def) then
				installedNow += 1
			end
		end
	end
	local artShip = Flags.ShipArt and ShipArtBuilder.LiveBuild(world, Vector3.new(baseCentre.X, baseCentre.Y - base.Y / 2, baseCentre.Z), installedNow, parent)
	-- The imported hull stands on the ground under the slab's centre; the slab stays as its invisible anchor.
	-- Modules stay placeholder parts below (their ghost and snap visuals are part-based).
	-- Round 18 (World 1): the wrecked shuttle IS the ship on the pad; the glassy slab and the plain module blocks are hidden. It is built under the
	-- slab so the launch lift carries it (shipParts takes the slab's descendants).
	if Flags.Round18 and artShip == false and world == 1 and Place.WorldId() == 1 then
		local installedWreck = 0
		local assemblingWreck: number? = nil
		if State.Has() then
			local profile = State.Get()
			for index, def in ipairs(Economy.moduleDefs(world)) do
				if visuallyComplete(profile, world, def) then
					installedWreck += 1
				elseif assemblingWreck == nil then
					local state = Economy.moduleState(profile, world, def.id)
					if state ~= nil and state.started then
						assemblingWreck = index
					end
				end
			end
		end
		wreck = WreckShip.Build(slab, Vector3.new(baseCentre.X, baseCentre.Y - base.Y / 2, baseCentre.Z), installedWreck, assemblingWreck)
		slab.CanCollide = false
	end
	if artShip or wreck then
		slab.Transparency = 1
	elseif Props.Place(Camp.Props.ship, CFrame.new(baseCentre.X, baseCentre.Y - base.Y / 2, baseCentre.Z), 1, slab, true) then
		slab.Transparency = 1
	end
	local baseTop = baseCentre + Vector3.new(0, base.Y / 2, 0)
	buildBeacon(parent, if wreck then baseTop + Vector3.new(0, Camp.WreckBeaconLift, 0) else baseTop)

	for _, def in ipairs(Economy.moduleDefs(world)) do
		local layout = Camp.Modules[def.id]
		if not layout then
			continue
		end
		local size, rotation = orient(def.id, layout.shape, layout.size)
		local part = newPart(def.id, SHAPES[layout.shape] or Enum.PartType.Block, size, CFrame.new(baseTop + layout.offset) * rotation, layout.color, parent)
		part.Transparency = Camp.GhostTransparency
		part.CanCollide = false
		part.CanQuery = false
		table.insert(modules, { id = def.id, part = part, targetSize = size, visual = nil, pulse = nil })
	end
	if not artShip and not wreck then
		WardrobeFx.ApplyShip(slab) -- the equipped hull paint and flag
	end
end

-- Lift-off ----------------------------------------------------------------------
-- The launch sequence raises the whole ship (the slab and every module part) and puts it back. The
-- rest CFrames are remembered on the first lift so a reset lands exactly where buildShip put them.

local function shipParts(): { BasePart }
	local parts: { BasePart } = {}
	local base = shipBase
	if base and base.Parent then
		table.insert(parts, base)
		-- the imported hull's meshes ride with the slab
		for _, descendant in ipairs(base:GetDescendants()) do
			if descendant:IsA("BasePart") then
				table.insert(parts, descendant)
			end
		end
	end
	for _, record in ipairs(modules) do
		if record.part.Parent then
			table.insert(parts, record.part)
		end
	end
	return parts
end

local function cancelLift()
	for _, tween in ipairs(liftTweens) do
		tween:Cancel()
	end
	liftTweens = {}
end

-- Stations ---------------------------------------------------------------------

-- The plate's second line: the station's hint (STATION_HINT_<job>, white) while it earns nothing, else its rate (gold).
local function detailText(profile: Types.Profile, job: string): (string, Color3)
	local perMinute = Economy.stationRate(profile, job) * 60
	if perMinute <= 0 then
		if Flags.Round18 then
			return Builder.text(StationNames.PlainHintKey(job)), Theme.Colors.White -- O10: what the crew here really does
		end
		return Builder.text("STATION_HINT_" .. StationNames.Variant(Place.WorldId(), job)), Theme.Colors.White
	end
	return Builder.text("STATION_RATE"):format(Builder.formatNumber(perMinute)), Theme.Colors.Featured
end

local function refreshStationRates()
	if not State.Has() then
		return
	end
	local profile = State.Get()
	for job, record in pairs(stations) do
		local text, color = detailText(profile, job)
		record.rateLabel.Text = text
		record.rateLabel.TextColor3 = color
		record.rateLabel.Visible = true
	end
end

-- A world's own station skin (data/StationSkins): its block recipe built over the invisible station block, feet on the ground, as
-- plain non-colliding parts (the block keeps the collision and the nameplate). Neon boxes glow; nothing here is replicated.
local function buildStationSkin(station: Part, skin: StationSkins.StationSkin, feet: Vector3)
	for index, box in ipairs(skin.boxes) do
		local part = newPart("Skin" .. index, Enum.PartType.Block, Vector3.new(box.size[1], box.size[2], box.size[3]),
			CFrame.new(feet.X + box.at[1], feet.Y + box.at[2], feet.Z + box.at[3]), box.color, station)
		part.Material = if box.neon then Enum.Material.Neon else (Enum.Material :: any)[box.material]
		if box.neon then
			part.Color = NeonTone.Color(part.Color)
		end
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
	end
end

local function buildStations(parent: Folder, world: number)
	for _, job in ipairs(Jobs.Order) do
		local jobDef = jobDefs[job]
		local layout = Camp.Stations[job]
		if not jobDef or not layout or jobDef.unlockWorld > world then
			continue
		end
		local centre = Vector3.new(layout.offset.X, groundY() + layout.offset.Y + layout.size.Y / 2, layout.offset.Z)
		local part = newPart(job .. "Station", Enum.PartType.Block, layout.size, CFrame.new(centre), layout.color, parent)
		part.CanCollide = true
		if job == "Spark" then
			part.Material = Enum.Material.Neon -- the Glow Flower glows
		end
		-- The imported model stands on the ground under the block's centre; the block stays as its invisible
		-- anchor (collision and nameplate), and is the visible placeholder when the mesh was never imported.
		local skins = StationSkins[Place.WorldId()]
		local skin = if skins then skins[job] else nil
		if skin == nil and job == "Tinker" then
			skin = Camp.TinkerLook -- the Gadget Nook has no imported mesh or world skin yet: its placeholder look is built from parts (data/Camp)
		end
		local propName = if skin then nil else Camp.Props.stations[job]
		local plateLift = 0
		local rig: ExpeditionStations.Rig? = nil
		if Flags.Round18 and ExpeditionStations.Has(Place.WorldId(), job) then
			-- Round 18: the World 1 expedition look: a workplace built from parts, its equipment switching on when a crew alien works there
			rig = ExpeditionStations.Build(part, Place.WorldId(), job, Vector3.new(centre.X, centre.Y - layout.size.Y / 2, centre.Z))
			if rig then
				stationRigs[job] = rig
				plateLift = rig.plateLift
				part.Transparency = 1
				skin = nil
				propName = nil
			end
		end
		if rig then
			-- built above
		elseif skin then
			buildStationSkin(part, skin, Vector3.new(centre.X, centre.Y - layout.size.Y / 2, centre.Z))
			part.Transparency = 1
		elseif propName and Props.Place(propName, CFrame.new(centre.X, centre.Y - layout.size.Y / 2, centre.Z), 1, part, false) then
			part.Transparency = 1
		end
		local _, rateLabel = buildPlate(part, plateLift, Builder.text(if Flags.Round18 then StationNames.PlainKey(job) else "STATION_" .. StationNames.Variant(Place.WorldId(), job)), Builder.text(if Flags.Round18 then StationNames.PlainHintKey(job) else "STATION_HINT_" .. StationNames.Variant(Place.WorldId(), job)), Theme.Colors.White)
		stations[job] = { job = job, part = part, rateLabel = rateLabel }
	end
	refreshStationRates()
end

-- Workers ----------------------------------------------------------------------

local function cancelPop(record: WorkerRecord)
	local tween = record.pop
	if tween then
		tween:Cancel()
		record.pop = nil
	end
	local value = record.popValue
	if value then
		value:Destroy()
		record.popValue = nil
	end
end

-- The growth pop: the worker springs from Camp.SnapPopScale of its size back to it with the Back-out tween
-- a snapped module uses. A mesh is rescaled about its pivot (the feet); a placeholder resizes its part.
local function popWorker(record: WorkerRecord)
	cancelPop(record)
	local model = record.model
	local part = record.part
	local value = Instance.new("NumberValue")
	value.Value = Camp.SnapPopScale
	local function apply(factor: number)
		if model then
			if model.Parent then
				model:ScaleTo(record.modelScale * factor)
			end
		else
			part.Size = record.restSize * factor
		end
	end
	apply(Camp.SnapPopScale)
	value.Changed:Connect(apply)
	local tween = TweenService:Create(
		value,
		TweenInfo.new(Theme.Tween.Open, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Value = 1 }
	)
	record.pop = tween
	record.popValue = value
	tween.Completed:Connect(function()
		if record.pop == tween then
			record.pop = nil
			record.popValue = nil
			SpeciesFx.Refresh(record.fxTarget) -- the effects were measured mid-pop: measure them at the final size
		end
		value:Destroy()
	end)
	tween:Play()
end

local function removeWorker(uid: string)
	local record = workers[uid]
	if record then
		workers[uid] = nil
		cancelPop(record)
		record.fxCleanup()
		record.part:Destroy()
		local model = record.model
		if model then
			model:Destroy()
		end
	end
end

local function addWorker(parent: Folder, uid: string, record: Types.AlienRecord, job: string, slot: number, fresh: boolean)
	local layout = Camp.Stations[job]
	local def = Species.ById[record.species]
	if not layout or not def then
		return
	end
	local along = Camp.SlotOffsetFromStation + (slot - 1) * Camp.SlotSpacing
	local at = layout.offset + layout.slotDirection * along
	local feet = Vector3.new(at.X, groundY(), at.Z) -- the slot pad; the placeholder's bottom rests here
	local part: Part
	local base: CFrame
	-- A worker is drawn at the band its record was caught at and the stage it has grown to, on top of the worker scale.
	local band = Sizes.ById[record.size] or Sizes.ById[Sizes.Default]
	local grown = Growth.ScaleMultiplier(record)
	local model: Model? = Models.Clone(def, Config.ModelWorkerScale * Camp.WorkerScale * band.scale * grown)
	local modelBase: CFrame? = nil
	if model then
		-- The mesh stands on the pad facing its station. An invisible anchor part as tall as the mesh
		-- carries the nameplate and the bob exactly as the placeholder part does.
		local height = Models.Height(model)
		base = CFrame.new(feet + Vector3.new(0, height / 2, 0))
		part = newPart(uid, Enum.PartType.Block, Vector3.one * height, base, def.placeholder.color, parent)
		part.Transparency = 1
		local facing = CFrame.lookAt(feet, feet - layout.slotDirection)
		model:PivotTo(facing)
		model.Name = uid .. "Model"
		model.Parent = parent
		modelBase = facing
	else
		local size = 2 * def.placeholder.scale * Camp.WorkerScale * band.scale * grown
		base = CFrame.new(feet + Vector3.new(0, size / 2, 0))
		if def.placeholder.shape == "Cylinder" then
			base = base * CFrame.Angles(0, 0, math.rad(90)) -- stand it upright
		end
		part = newPart(uid, SHAPES[def.placeholder.shape] or Enum.PartType.Ball, Vector3.one * size, base, def.placeholder.color, parent)
	end
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	buildPlate(part, Camp.WorkerBobStuds, def.name, Builder.text("TIER_" .. def.tier), Builder.tierColor(def.tier))
	local fxTarget: BasePart | Model = model or part
	workers[uid] = {
		uid = uid,
		job = job,
		slot = slot,
		species = record.species,
		size = record.size,
		stage = Growth.StageOf(record).id,
		part = part,
		base = base,
		phase = rng:NextNumber(0, math.pi * 2),
		model = model,
		modelBase = modelBase,
		modelScale = if model then model:GetScale() else 1,
		restSize = part.Size,
		pop = nil,
		popValue = nil,
		fxTarget = fxTarget,
		fxCleanup = SpeciesFx.Attach(fxTarget, record.species, def.tier, { scale = band.scale * grown, keepFacing = true }),
		introAt = nil,
		introPhase = nil,
		wantState = nil,
		arrival = layout.slotDirection * CrewWorkData.Intro.ArrivalStuds,
	}
	if Flags.FieldHud and fresh then
		require(script.Parent:WaitForChild("SoundCues")).Play("CrewAssign") -- Round 16: an alien taking a seat is heard (spaced by the policy)
	end
	local intro = Flags.FieldHud and Flags.AlienStates and fresh and model ~= nil and not Prefs.ReducedMotion()
	if intro then
		-- Round 16: a just-assigned alien plays its first sequence (cheer, walk to the slot, nod at the station) before it works; the states
		-- are asked for from onRender as the phases change. The rig is attached and left Idle until then.
		local worker = workers[uid]
		if worker then
			worker.introAt = os.clock()
		end
		RigAnimator.Attach(model :: Model, record.species)
	elseif Flags.AlienStates and model then
		-- Alien states (data/AlienStates): the worker gets its rig (released when the model is destroyed with the worker) and stands in
		-- Work while it holds its slot. A worker only exists while assigned; a resting alien has no model here and stays Idle by default.
		RigAnimator.Attach(model, record.species)
		RigAnimator.SetState(model, "Work")
	end
end

-- Workers that still stand where the profile says keep their part (and their bob phase); the rest
-- are rebuilt. A worker whose growth stage moved is rebuilt at its new scale and pops; the camp push
-- carries the record's workedSeconds, so a stage crossing arrives here even without the AlienGrew event.
local function refreshWorkers()
	local parent = folder
	if not parent or not State.Has() or builtWorld == nil then
		return
	end
	local profile = State.Get()
	local wanted: { [string]: boolean } = {}
	local wasPrimed = primed
	for job in pairs(stations) do
		local station = profile.stations[job]
		if not station then
			continue
		end
		for slot, uid in ipairs(station.assigned) do
			local record = profile.aliens[uid]
			if not record then
				continue
			end
			wanted[uid] = true
			local existing: WorkerRecord? = workers[uid]
			local stageId = Growth.StageOf(record).id
			local grew = false
			local seated = existing == nil -- Round 16: not drawn before, or moved to another seat: it was just assigned
			if existing then
				local sameSpot = existing.job == job and existing.slot == slot and existing.species == record.species and existing.size == record.size
				if not sameSpot or existing.stage ~= stageId then
					grew = sameSpot -- only the stage moved: the same alien grew where it stands
					seated = not sameSpot
					removeWorker(uid)
					existing = nil
				end
			end
			if not existing then
				addWorker(parent, uid, record, job, slot, primed and seated and not grew)
				local rebuilt = workers[uid]
				if rebuilt and ((grew) or (primed and seated and rebuilt.introAt ~= nil)) then
					popWorker(rebuilt)
				end
			end
		end
	end
	for uid in pairs(workers) do
		if not wanted[uid] then
			removeWorker(uid)
		end
	end
	primed = true
	for job, rig in pairs(stationRigs) do
		-- Round 18: a station's equipment is on while a crew alien is seated there; the change eases only for a worker who arrives or leaves
		-- after the camp was first drawn (a join or a world change draws it already switched on)
		local station = profile.stations[job]
		local seated = false
		if station then
			for _, uid in ipairs(station.assigned) do
				if profile.aliens[uid] then
					seated = true
					break
				end
			end
		end
		ExpeditionStations.SetActive(rig, seated, wasPrimed)
	end
end

-- Round 16: asks the rig for the state the sequence's phase calls for (Shared/CrewWorkMath); a refusal (a higher priority still plays) is retried
-- on the next frames until it is taken or the phase moves on.
local PHASE_STATE: { [string]: string } = { Cheer = "Celebrate", Walk = "Move", Nod = "Inspect", Done = "Work" }

local function introStep(record: WorkerRecord, now: number): Vector3
	local startedAt = record.introAt
	if not startedAt then
		return Vector3.zero
	end
	local phase, share = CrewWorkMath.Phase(now - startedAt)
	if phase ~= record.introPhase then
		record.introPhase = phase
		record.wantState = PHASE_STATE[phase]
	end
	local want, model = record.wantState, record.model
	if want and model and RigAnimator.SetState(model, want) then
		record.wantState = nil
	end
	if phase == "Done" and (record.wantState == nil or now - startedAt > CrewWorkMath.IntroSeconds() + 3) then
		record.introAt = nil
		record.introPhase = nil
	end
	return record.arrival * share
end

local function onRender()
	local now = os.clock()
	local omega = math.pi * 2 * Camp.WorkerBobHz
	local bobStuds = if Prefs.ReducedMotion() then 0 else Camp.WorkerBobStuds -- AQ-17: the comfort switch stills the bob too
	for _, record in pairs(workers) do
		local lift = Vector3.new(0, math.sin(now * omega + record.phase) * bobStuds, 0)
		if record.introAt then
			lift += introStep(record, now)
		end
		local model, modelBase = record.model, record.modelBase
		if model and modelBase then
			record.part.CFrame = record.base + lift
			SpeciesFx.Place(model, modelBase + lift)
		else
			SpeciesFx.Place(record.part, record.base + lift)
		end
	end
end

-- Scrap pops (Round 16) --------------------------------------------------------------

-- A "+N Scrap" that rises from one crew member and fades. N is the Scrap the server paid for crew work, never a made-up number.
local function popScrap(record: WorkerRecord, amount: number)
	local cfg = CrewWorkData.Pop
	local gui = Instance.new("BillboardGui")
	gui.Name = "CrewScrapPop"
	gui.Adornee = record.part
	gui.Size = UDim2.fromScale(cfg.WidthStuds, cfg.HeightStuds) -- studs
	local start = record.part.Size.Y / 2 + Camp.WorkerBobStuds + PLATE_LIFT + 2.2 + cfg.LiftStuds -- above the nameplate
	gui.StudsOffsetWorldSpace = Vector3.new(0, start, 0)
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.MaxDistance = cfg.MaxDistance
	gui.ResetOnSpawn = false
	local label = Builder.label({
		parent = gui,
		name = "Amount",
		text = Strings.CREW_SCRAP_POP:format(amount),
		textSize = Theme.TextSize.Label,
		color = Theme.Colors.Featured,
	})
	gui.Parent = record.part
	if Prefs.ReducedMotion() then
		task.delay(cfg.Seconds, function()
			gui:Destroy()
		end)
		return
	end
	local info = TweenInfo.new(cfg.Seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(gui, info, { StudsOffsetWorldSpace = Vector3.new(0, start + cfg.RiseStuds, 0) }):Play()
	local fade = TweenService:Create(label, TweenInfo.new(cfg.Seconds * 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, cfg.Seconds * 0.6), { TextTransparency = 1 })
	fade:Play()
	task.delay(cfg.Seconds + 0.1, function()
		gui:Destroy()
	end)
end

-- Lifecycle --------------------------------------------------------------------

local function teardownCamp()
	ShipArtBuilder.LiveClear()
	local ship = wreck
	if ship then
		wreck = nil
		WreckShip.Destroy(ship)
	end
	for _, rig in pairs(stationRigs) do
		ExpeditionStations.Destroy(rig)
	end
	stationRigs = {}
	primed = false -- the redraw (a new world) is not an assignment
	cancelLift()
	liftRest = nil
	shipBase = nil
	shipBeacon = nil
	for _, record in ipairs(modules) do
		stopPulse(record)
	end
	modules = {}
	stations = {}
	for _, worker in pairs(workers) do
		cancelPop(worker)
		worker.fxCleanup()
	end
	workers = {}
	builtWorld = nil
	local existing = folder
	if existing then
		existing:ClearAllChildren()
	end
end

-- Builds the whole camp for the profile's current world, replacing any earlier build of another world.
local function ensureBuilt()
	local parent = folder
	if not parent or floorTop == nil or not State.Has() then
		return
	end
	local world = State.Get().world.current
	if builtWorld == world then
		return
	end
	teardownCamp()
	builtWorld = world
	buildShip(parent, world)
	buildStations(parent, Economy.unlockWorld(State.Get())) -- the stations the ship has earned, at home too
	refreshModules()
	refreshWorkers()
end

-- Everything a camp push can ask for, from the mirror as it stands now.
local function redrawCamp()
	ensureBuilt()
	refreshModules()
	refreshStationRates()
	refreshWorkers()
end

local function onModulesChanged()
	if latch.Offer("modules") == nil then
		return -- the ship is lifting off: EndLaunch draws the camp once
	end
	ensureBuilt()
	refreshModules()
end

local function onStationsChanged()
	if latch.Offer("stations") == nil then
		return -- held with the module push; one redraw covers both
	end
	ensureBuilt()
	refreshStationRates()
	refreshWorkers()
end

-- Public API -------------------------------------------------------------

-- The server paid `amount` Scrap for crew work (Economy's income tick; the third argument of ScrapChanged, tagged "Crew"). Folds it into
-- the pop schedule (data/CrewWork Pop: the first at once, then a summed pop every EverySeconds) and, when one is due and the camp is within
-- MaxDistance of the camera, shows "+N Scrap" rising from a crew member (each pop from the next one in turn). Presentation only: the Scrap
-- is already in the profile. Needs Flags.FieldHud. Connected in Start; also callable by a caller that learns of crew income another way.
function CampRenderer.OnCrewIncome(amount: number)
	if not Flags.FieldHud or not running then
		return
	end
	local show = CrewWorkMath.Add(pops, amount, os.clock())
	if not show then
		return
	end
	local list: { WorkerRecord } = {}
	for _, record in pairs(workers) do
		if record.part.Parent then
			table.insert(list, record)
		end
	end
	if #list == 0 then
		return
	end
	table.sort(list, function(a: WorkerRecord, b: WorkerRecord): boolean
		return a.uid < b.uid
	end)
	popRotation = popRotation % #list + 1
	local record = list[popRotation]
	local camera = Workspace.CurrentCamera
	if camera and (record.part.Position - camera.CFrame.Position).Magnitude > CrewWorkData.Pop.MaxDistance then
		return
	end
	popScrap(record, math.floor(show + 0.5))
end

-- Round 18: a real, server-confirmed crew payout (ScrapChanged tagged "Crew"). The first few (data/Camp PayoutHops.First) and then every Nth
-- send one gold scrap bit from a working station into the ship fund crate beside the wreck's ramp, with the existing ScrapCollect cue when it
-- lands. Nothing is drawn unless the server paid it and a crew alien is seated at a station; the bit's station is the next working one in turn
-- (the server's tick pays the whole crew at once and does not say which station). Fires FirstPayout once and PayoutHop at each hop.
local function onCrewPayout(paid: number)
	local ship = wreck
	if ship == nil then
		return
	end
	payoutCount += 1
	local cfg = Camp.PayoutHops
	if payoutCount > cfg.First and payoutCount % cfg.Every ~= 0 then
		return
	end
	local working: { string } = {}
	for _, job in ipairs(Jobs.Order) do
		local rig = stationRigs[job]
		if rig and rig.active then
			table.insert(working, job)
		end
	end
	if #working == 0 then
		return
	end
	hopRotation = hopRotation % #working + 1
	local job = working[hopRotation]
	local rig = stationRigs[job]
	WreckShip.Hop(ship, rig.top, function()
		require(script.Parent:WaitForChild("SoundCues")).Play(cfg.Cue)
	end)
	if payoutCount == 1 then
		firstPayoutEvent:Fire(paid, job)
	end
	payoutHopEvent:Fire(paid, job, payoutCount)
end

-- Creates Workspace.ClientCamp and draws the camp once the floor and the profile are both known.
-- Returns at once; the floor wait runs in its own thread.
function CampRenderer.Start()
	if running then
		return
	end
	running = true

	local created = Instance.new("Folder")
	created.Name = FOLDER_NAME
	created.Parent = Workspace
	folder = created

	table.insert(connections, State.OnChanged("modules", onModulesChanged))
	table.insert(connections, State.OnChanged("stations", onStationsChanged))
	table.insert(connections, State.OnChanged("rate", refreshModules))
	table.insert(connections, RunService.RenderStepped:Connect(onRender))
	if Flags.Round18 then
		-- Studio preview knobs of the wreck's repair stage (Workspace attributes DevWreckStage and DevWreckAssemble)
		table.insert(connections, Workspace:GetAttributeChangedSignal("DevWreckStage"):Connect(refreshModules))
		table.insert(connections, Workspace:GetAttributeChangedSignal("DevWreckAssemble"):Connect(refreshModules))
	end
	if Flags.FieldHud or Flags.Round18 then
		-- The server tags the Scrap its income tick pays for crew work: ScrapChanged(scrap, "Crew", paid). Any other push carries no tag and
		-- makes no pop. (State.luau reads only the first argument, so the extra two change nothing there.)
		task.spawn(function()
			local remote = Net.event("ScrapChanged")
			if not running then
				return
			end
			incomeConn = remote.OnClientEvent:Connect(function(_scrap: any, tag: any, paid: any)
				if tag == CrewWorkData.ProducerTag and type(paid) == "number" then
					CampRenderer.OnCrewIncome(paid)
					if Flags.Round18 then
						onCrewPayout(paid)
					end
				end
			end)
		end)
	end

	task.spawn(function()
		local world = Workspace:WaitForChild("World")
		local floor = world:WaitForChild("MeadowFloor")
		if not running or not floor:IsA("BasePart") then
			return
		end
		floorTop = floor.Position.Y + floor.Size.Y / 2
		ensureBuilt()
		local floorY = floorTop
		if Flags.ShipArt and floorY then -- only draws while Workspace attribute DevShipArt names a ship
			ShipArtBuilder.StartPreview(floorY, Camp.ShipOffset)
		end
		-- Assembly keeps running between pushes, so poll the clock for modules that finish quietly.
		while running do
			task.wait(REFRESH_SECONDS)
			if running then
				refreshModules()
			end
		end
	end)
end

-- The server says an alien reached a new growth stage: stand its worker at the new scale (the camp push
-- already rebuilds a worker whose stage moved, so this only has work to do when the event lands first)
-- and pop it. A resting alien has no worker, so there is nothing to draw.
function CampRenderer.Grew(uid: string)
	refreshWorkers()
	local worker = workers[uid]
	if worker and not worker.pop then
		popWorker(worker)
	end
end

-- Runs `callback(moduleId, part)` each time a ship module snaps in: it turns Complete after being drawn as a ghost or
-- as the module under construction (never for a module already complete when the camp is drawn, as after a join or
-- a world change). It runs in its own thread just before the pop starts, so `part` still has its rest size and a
-- failing or yielding callback cannot hold up the pop. For presentation only (Vfx.Assemble).
function CampRenderer.OnModuleSnapped(callback: (moduleId: string, part: BasePart) -> ())
	table.insert(snapListeners, callback)
end

-- World position of the ship (the centre of its landing slab), for the Build button's distance check.
-- Up to `cap` rendered worker meshes whose pivot is within `radius` studs of `position`, nearest first (the ship-complete cheer).
-- Nothing is spawned; a worker drawn as a placeholder part has no mesh and is left out.
function CampRenderer.WorkersNear(position: Vector3, radius: number, cap: number): { Model }
	local found: { { model: Model, distance: number } } = {}
	for _, record in pairs(workers) do
		local model = record.model
		if model and model.Parent then
			local distance = (model:GetPivot().Position - position).Magnitude
			if distance <= radius then
				table.insert(found, { model = model, distance = distance })
			end
		end
	end
	table.sort(found, function(a, b)
		return a.distance < b.distance
	end)
	local result: { Model } = {}
	for i = 1, math.min(cap, #found) do
		table.insert(result, found[i].model)
	end
	return result
end

-- Round 18: fires once per session at the first server-confirmed crew payout, as (amount: number, job: string): the HUD can show one line
-- ("your first alien's work is in the ship fund"). Only while the wreck stands (World 1, Flags.Round18). Use CampRenderer.FirstPayout.Event:Connect.
CampRenderer.FirstPayout = firstPayoutEvent
-- Fires at every payout that sends a bit into the fund, as (amount: number, job: string, payoutNumber: number).
CampRenderer.PayoutHop = payoutHopEvent

-- Where a job's station block stands now (its centre), or nil when it is not built here (the Gadget Nook outside World 3).
function CampRenderer.StationPosition(job: string): Vector3?
	local record = stations[job]
	if record and record.part.Parent then
		return record.part.Position
	end
	return nil
end

function CampRenderer.ShipPosition(): Vector3
	return shipCentre
end

-- Round 19B: the wrecked shuttle's hull frame and repair stage as built, or nil when this world has no wreck (see WreckShip.HullFrame).
function CampRenderer.WreckHull(): (CFrame?, number?)
	local handle = wreck
	if handle and handle.alive then
		return WreckShip.HullFrame(handle), WreckShip.Stage(handle)
	end
	return nil, nil
end

-- Where the ship is this frame (the centre of its landing slab, which the lift raises with the hull and the modules); the
-- launch camera aims here, not at ShipPosition, because the ship rises and ShipPosition stays on the ground. Falls back
-- to ShipPosition while there is no slab.
function CampRenderer.ShipFocus(): Vector3
	local slab = shipBase
	if slab and slab.Parent then
		return slab.Position
	end
	return shipCentre
end

-- Raises every ship part (the slab and the module parts) by `studs` over `seconds`, Quad In, so the
-- take-off starts slow and leaves fast. onDone runs when the lift ends (at once with no ship built;
-- also when a rebuild cancels it, so a sequence never stalls). A lift while already lifted restarts
-- from the remembered rest frames; ResetShip puts the ship back.
function CampRenderer.LiftShip(studs: number, seconds: number, onDone: (() -> ())?)
	cancelLift()
	local rest = liftRest or {}
	liftRest = rest
	WardrobeFx.StartLaunch(shipBase) -- the equipped trail and fanfare
	local parts = shipParts()
	local artTween = ShipArtBuilder.LiveLift(studs, seconds)
	if artTween then
		table.insert(liftTweens, artTween)
	end
	if #parts == 0 then
		if onDone then
			task.spawn(onDone)
		end
		return
	end
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local lift = Vector3.new(0, studs, 0)
	local first: Tween? = nil
	for _, part in ipairs(parts) do
		local from = rest[part] or part.CFrame
		rest[part] = from
		part.CFrame = from
		local tween = TweenService:Create(part, info, { CFrame = from + lift })
		table.insert(liftTweens, tween)
		tween:Play()
		if not first then
			first = tween
		end
	end
	if first and onDone then
		-- Every tween shares the duration, so the first one's end is the lift's end, cancelled or not.
		-- Once: a Cancel (the reset behind the black screen cancels the finished tweens) raises Completed too, and a
		-- sequence told twice that its lift ended would run its whole return twice.
		first.Completed:Once(function()
			onDone()
		end)
	end
end

-- LaunchSequence calls this before LiftShip and never after: from now the camp pushes (modules, stations) are
-- stored, not drawn, so the server's reset for the next world cannot rebuild the camp under the rising ship. A second
-- call changes nothing. EndLaunch opens it again.
function CampRenderer.BeginLaunch()
	latch.Begin()
end

-- Opens the latch and draws the camp once from the mirror if any push was held (the next world's modules, stations and
-- workers). LaunchSequence calls it while the screen is black. Nothing to do when the latch is open or nothing arrived.
function CampRenderer.EndLaunch()
	if latch.Release() == nil or not running then
		return
	end
	redrawCamp()
end

-- Stops any lift and puts every ship part back on its rest CFrame. Nothing to do while landed.
function CampRenderer.ResetShip()
	cancelLift()
	WardrobeFx.StopLaunch(shipBase)
	ShipArtBuilder.LiveReset()
	local rest = liftRest
	liftRest = nil
	if rest then
		for part, cframe in pairs(rest) do
			if part.Parent then
				part.CFrame = cframe
			end
		end
	end
	WardrobeFx.ResumePose(shipBase) -- the equipped Pose starts again from the rest frames
end

-- Distance from the local character to the ship, or math.huge without a character.
function CampRenderer.DistanceToShip(): number
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root and root:IsA("BasePart") then
		return (root.Position - shipCentre).Magnitude
	end
	return math.huge
end

function CampRenderer.Stop()
	if not running then
		return
	end
	running = false
	latch.Release() -- a held push has nothing to draw into any more
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	connections = {}
	local income = incomeConn
	if income then
		income:Disconnect()
		incomeConn = nil
	end
	teardownCamp()
	floorTop = nil
	local existing = folder
	folder = nil
	if existing then
		existing:Destroy()
	end
end

-- A Wardrobe change (a buy, an equip, the first seed) redraws the paint and flag while the ship is landed; a lifted ship keeps what it
-- left with, and ResetShip's rest frames never include a part that did not exist at the lift.
WardrobeFx.SetShipParts(function()
	local out: { BasePart } = {}
	for _, record in ipairs(modules) do
		table.insert(out, record.part)
	end
	return out
end)

WardrobeFx.OnChanged(function()
	if shipBase and shipBase.Parent and liftRest == nil then
		WardrobeFx.ApplyShip(shipBase)
	end
end)

return CampRenderer
