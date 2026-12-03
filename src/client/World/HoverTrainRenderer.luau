--!strict
-- StarterPlayerScripts.Client.World.HoverTrainRenderer: draws and moves the hover train of the raised ring (decision B69) and labels its
-- four stops. Only runs where the world's generated data has a Ring (Neon Nexus); elsewhere Start returns at once.
--
-- The server publishes just the schedule's start time and loop length (Services/HoverTrain, attributes on Workspace.World.HoverTrain);
-- the position comes from Shared/HoverTrainMath, the same pure function on every client, stepped here on PreSimulation. The cars are
-- LOCAL parts: the deck of each car is an anchored, collidable slab the engine's floor tracking carries a standing character on, and
-- stepping it on the client that simulates the character keeps the ride smooth (see the Services/HoverTrain header for the reasons).
-- The rest of the car (canopy, pillars, lit windows, the neon strip, the end lamps) is built from blocks in the kit's style and never
-- collides. The hum and the arrival chime are keyed sound ids (data/Sounds) that are 0 until the sound pass: nothing plays, nothing errors.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Place = require(Shared:WaitForChild("Place"))
local Props = require(Shared:WaitForChild("Props"))
local WorldGrid = require(Shared:WaitForChild("WorldGrid"))
local HoverTrainMath = require(Shared:WaitForChild("HoverTrainMath"))
local HoverTrainData = require(Shared:WaitForChild("data"):WaitForChild("HoverTrain"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Builder = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Builder"))

local HoverTrainRenderer = {}

local FOLDER_NAME = "HoverTrainLocal"
local WAIT_SECONDS = 30 -- how long to wait for the server's anchor before giving up quietly

local started = false

local function part(parent: Instance, name: string, size: Vector3, at: Vector3, hex: string, material: Enum.Material, collide: boolean): Part
	local made = Instance.new("Part")
	made.Name = name
	made.Size = size
	made.CFrame = CFrame.new(at)
	made.Color = Props.Colour(hex)
	made.Material = material
	made.Anchored = true
	made.CanCollide = collide
	made.CanQuery = collide
	made.CanTouch = false
	made.CastShadow = false
	made.TopSurface = Enum.SurfaceType.Smooth
	made.BottomSurface = Enum.SurfaceType.Smooth
	made.Parent = parent
	return made
end

-- One car, built around the origin (deck centre) with its length along Z; the model is moved by PivotTo.
local function buildCar(parent: Instance, index: number): (Model, Part)
	local d = HoverTrainData
	local length, width, thick, canopy = d.CarLengthStuds, d.CarWidthStuds, d.DeckThicknessStuds, d.CanopyHeightStuds
	local model = Instance.new("Model")
	model.Name = "Car" .. index
	local deck = part(model, "Deck", Vector3.new(width, thick, length), Vector3.zero, d.DeckColor, Enum.Material.Metal, true)
	model.PrimaryPart = deck
	local top = thick / 2
	-- the neon strip along each side of the deck, and a lamp at each end
	for side = -1, 1, 2 do
		part(model, "Strip", Vector3.new(0.2, 0.2, length), Vector3.new(side * width / 2, 0, 0), d.StripColor, Enum.Material.Neon, false)
		part(model, "Pillar", Vector3.new(0.3, canopy, 0.3), Vector3.new(side * (width / 2 - 0.15), top + canopy / 2, -(length / 2 - 0.15)), d.BodyColor, Enum.Material.Metal, false)
		part(model, "Pillar", Vector3.new(0.3, canopy, 0.3), Vector3.new(side * (width / 2 - 0.15), top + canopy / 2, length / 2 - 0.15), d.BodyColor, Enum.Material.Metal, false)
		part(model, "Lamp", Vector3.new(width * 0.5, 0.4, 0.2), Vector3.new(0, top + 0.6, side * (length / 2)), d.NoseColor, Enum.Material.Neon, false)
	end
	part(model, "Canopy", Vector3.new(width, 0.3, length), Vector3.new(0, top + canopy + 0.15, 0), d.BodyColor, Enum.Material.Metal, false)
	-- lit windows along both sides of the canopy: a seeded pattern, the same on every client
	local rng = Random.new(d.WindowSeed + index * 31)
	local cell = length / d.WindowsPerSide
	for side = -1, 1, 2 do
		for w = 1, d.WindowsPerSide do
			if rng:NextNumber() < d.WindowLitFraction then
				local hex = d.WindowColors[rng:NextInteger(1, #d.WindowColors)]
				part(model, "Window", Vector3.new(0.1, 0.6, cell * 0.6), Vector3.new(side * (width / 2 + 0.05), top + canopy - 0.2, -length / 2 + (w - 0.5) * cell), hex, Enum.Material.Neon, false)
			end
		end
	end
	model.Parent = parent
	return model, deck
end

-- A small outlined label over each stop, Scale only (a billboard's scale is studs), named by the stop's string.
local function buildLabel(parent: Instance, stop: { id: string, x: number, z: number }, y: number)
	local d = HoverTrainData
	local anchor = part(parent, "StopLabel_" .. stop.id, Vector3.one, Vector3.new(stop.x, y + d.LabelLiftStuds, stop.z), "FFFFFF", Enum.Material.SmoothPlastic, false)
	anchor.Transparency = 1
	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Adornee = anchor
	gui.Size = UDim2.fromScale(d.LabelSizeStuds.w, d.LabelSizeStuds.h)
	gui.MaxDistance = d.LabelMaxDistanceStuds
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.ResetOnSpawn = false
	Builder.label({ parent = gui, name = "Name", text = Builder.text("HOVER_STOP_" .. stop.id), textSize = Theme.TextSize.Label })
	gui.Parent = anchor
end

local function localRoot(): BasePart?
	local character = Players.LocalPlayer.Character
	return if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

local function run(route: HoverTrainMath.Route, ring: { Height: number, Stops: { { id: string, x: number, z: number } } }, anchor: Instance)
	local d = HoverTrainData
	local floorTop = Place.Layout().FloorThickness / 2
	local folder = Workspace:FindFirstChild(FOLDER_NAME) or Instance.new("Folder")
	folder.Name = FOLDER_NAME
	folder.Parent = Workspace
	-- the deck floats over the rail's top: ring height, the rail's thickness, the lift, then half the slab
	local deckY = floorTop + ring.Height + d.RailThicknessStuds + d.DeckLiftStuds + d.DeckThicknessStuds / 2
	local cars: { Model } = {}
	local decks: { Part } = {}
	local lastAt: { Vector3 } = {}
	local firstDeck: Part? = nil
	for index = 1, d.CarCount do
		local model, deck = buildCar(folder, index)
		cars[index] = model
		decks[index] = deck
		if index == 1 then
			firstDeck = deck
		end
	end
	local stopsById: { [string]: { id: string, x: number, z: number } } = {}
	for _, stop in ipairs(ring.Stops) do
		stopsById[stop.id] = stop
		buildLabel(folder, stop, floorTop + ring.Height)
	end
	local host = firstDeck
	if host and not Builder.isSilent(Sounds.HoverTrainHum) then
		local hum = Instance.new("Sound")
		hum.Name = "Hum"
		hum.SoundId = Sounds.HoverTrainHum
		hum.Looped = true
		hum.RollOffMode = Enum.RollOffMode.InverseTapered
		hum.RollOffMinDistance = d.HumRangeStuds.min
		hum.RollOffMaxDistance = d.HumRangeStuds.max
		hum.Parent = host
		hum:Play()
	end
	local startTime = anchor:GetAttribute("StartTime") :: number
	local pitch = d.CarLengthStuds + d.CarGapStuds
	local lastStop: number? = nil
	RunService.PreSimulation:Connect(function(dt: number)
		local state = HoverTrainMath.At(route, Workspace:GetServerTimeNow() - startTime)
		for index, model in ipairs(cars) do
			local x, z, hx, hz = HoverTrainMath.Pose(route, state.distance + ((#cars + 1) / 2 - index) * pitch)
			local at = Vector3.new(x, deckY, z)
			model:PivotTo(CFrame.lookAt(at, at + Vector3.new(hx, 0, hz)))
			-- An anchored part moved by CFrame carries nobody (seen in Play, 2026-12-03: the rider stayed put and the car left). Its
			-- AssemblyLinearVelocity is what the engine's contact solver reads, as on a conveyor, so the deck reports the speed it
			-- is really moving at and a standing character rides along; zero while the train dwells at a stop.
			local previous = lastAt[index]
			decks[index].AssemblyLinearVelocity = if previous and dt > 0 then (at - previous) / dt else Vector3.zero
			lastAt[index] = at
		end
		-- the arrival chime: once as the train reaches a stop, for a player within the boarding radius of it
		if state.stopIndex ~= lastStop then
			lastStop = state.stopIndex
			local id = state.stopId
			local stop = if id then stopsById[id] else nil
			local root = localRoot()
			if stop and root and host then
				local dx, dz = root.Position.X - stop.x, root.Position.Z - stop.z
				if math.sqrt(dx * dx + dz * dz) <= d.BoardingRadiusStuds then
					Builder.playSoundAt(Sounds.HoverTrainChime, host, d.ChimeRangeStuds.min, d.ChimeRangeStuds.max, d.ChimeSeconds)
				end
			end
		end
	end)
end

function HoverTrainRenderer.Start()
	if started then
		return
	end
	started = true
	local grid = WorldGrid.For(Place.WorldId())
	local ring = if grid then grid.gen.Ring else nil
	if ring == nil then
		return
	end
	local d = HoverTrainData
	local route = HoverTrainMath.Build(ring.Points, ring.Stops, d.SpeedStudsPerSecond, d.DwellSeconds, d.CornerBlendStuds)
	task.spawn(function()
		local world = Workspace:WaitForChild("World", WAIT_SECONDS)
		local anchor = if world then world:WaitForChild("HoverTrain", WAIT_SECONDS) else nil
		if anchor == nil then
			return
		end
		while anchor:GetAttribute("StartTime") == nil do
			anchor:GetAttributeChangedSignal("StartTime"):Wait()
		end
		run(route, ring, anchor)
	end)
end

return HoverTrainRenderer
