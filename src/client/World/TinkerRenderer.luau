--!strict
-- StarterPlayerScripts.Client.World.TinkerRenderer: World 3's traffic light, Dot's hop and the signs a Tinker repair lights (data/Tinker).
-- Everything here is drawn from what the server said: TinkerIntroHop (the player came near the light and has not met Dot: draw Dot hopping
-- down; the wild Dot the server places at the landing is drawn by the usual WildRenderer) and TinkerRepair (the server banked a real work
-- cycle at the Gadget Nook: draw the worker repairing at its slot, then light the Signs row one by one). The client decides nothing: no
-- timer here ever starts a repair. The traffic light and the signs are plain anchored, non-colliding block parts under Workspace.TinkerLocal,
-- created on this client only. DEV ART: block-built placeholders until real art exists.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Place = require(Shared:WaitForChild("Place"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Theme = require(Shared:WaitForChild("Theme"))
local TinkerMath = require(Shared:WaitForChild("TinkerMath"))
local WorldGrid = require(Shared:WaitForChild("WorldGrid"))
local Camp = require(Shared:WaitForChild("data"):WaitForChild("Camp"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("Tinker"))
local Species = require(Shared:WaitForChild("data"):WaitForChild("Species"))
local Toast = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Toast"))
local State = require(script.Parent.Parent:WaitForChild("State"))
local CampRenderer = require(script.Parent:WaitForChild("CampRenderer"))

local TinkerRenderer = {}

local FOLDER_NAME = "TinkerLocal"
local DARK_LENS = "2A2F5C"

local started = false
local folder: Folder? = nil
local grid: WorldGrid.Grid? = nil
local floorTop = 0
local lenses: { Part } = {}
local signs: { Part } = {}
local signStart: number? = nil -- os.clock() when the current repair began lighting the row

local function groundAt(x: number, z: number): number
	return floorTop + (if grid then WorldGrid.SurfaceAt(grid, x, z) else 0)
end

local function newPart(name: string, shape: Enum.PartType, size: Vector3, cframe: CFrame, hex: string, neon: boolean): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	part.Size = size
	part.CFrame = cframe
	part.Color = Theme.Hex(hex)
	part.Material = if neon then Enum.Material.Neon else Enum.Material.Metal
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = folder
	return part
end

-- Parts ---------------------------------------------------------------------------------

-- The traffic light: a pole, a housing and three lenses stacked at its top.
local function buildLight()
	local intro = Data.Intro
	local foot = Vector3.new(intro.TrafficLight.x, groundAt(intro.TrafficLight.x, intro.TrafficLight.z), intro.TrafficLight.z)
	local height = intro.LightHeight
	newPart("LightPole", Enum.PartType.Block, Vector3.new(0.6, height, 0.6), CFrame.new(foot + Vector3.new(0, height / 2, 0)), "363B72", false)
	local housingHeight = 4.2
	local housingY = height + housingHeight / 2 - 0.5
	newPart("LightHousing", Enum.PartType.Block, Vector3.new(1.6, housingHeight, 1.4), CFrame.new(foot + Vector3.new(0, housingY, 0)), "2A2F5C", false)
	for index, hex in ipairs(intro.LensColors) do
		local lens = newPart("Lens" .. index, Enum.PartType.Ball, Vector3.one * 1, CFrame.new(foot + Vector3.new(0, housingY + (2 - index) * 1.3, 0.7)), hex, true)
		lens:SetAttribute("Lit", hex)
		table.insert(lenses, lens)
	end
end

-- The signs: a pole and a dark panel each, in a row; a repair lights the panels.
local function buildSigns()
	local row = Data.Signs
	for index = 1, row.Count do
		local x = row.First.x + row.Step.x * (index - 1)
		local z = row.First.z + row.Step.z * (index - 1)
		local foot = Vector3.new(x, groundAt(x, z), z)
		newPart("SignPole" .. index, Enum.PartType.Block, Vector3.new(0.4, row.PoleHeight, 0.4), CFrame.new(foot + Vector3.new(0, row.PoleHeight / 2, 0)), "363B72", false)
		local size = Vector3.new(row.PanelSize[1], row.PanelSize[2], row.PanelSize[3])
		local panel = newPart("Sign" .. index, Enum.PartType.Block, size, CFrame.new(foot + Vector3.new(0, row.PoleHeight + size.Y / 2 - 0.2, 0)), row.DarkColor, false)
		table.insert(signs, panel)
	end
end

-- Per frame -----------------------------------------------------------------------------

-- The lenses blink out of rhythm: each has its own on and off seconds, so the three never settle into a pattern.
local function updateLenses(now: number)
	for index, lens in ipairs(lenses) do
		local pattern = Data.Intro.Blink[index]
		local period = pattern.on + pattern.off
		local lit = (now + index * 0.37) % period < pattern.on
		local hex = if lit then Data.Intro.LensColors[index] else DARK_LENS
		lens.Color = Theme.Hex(hex)
		lens.Material = if lit then Enum.Material.Neon else Enum.Material.Metal
	end
end

local function updateSigns(now: number)
	local started_ = signStart
	local lit = if started_ then TinkerMath.SignsLit(now - started_, #signs, Data.Signs.StepSeconds, Data.Signs.LitSeconds) else 0
	if started_ and lit == 0 and now - started_ > Data.Signs.StepSeconds * #signs then
		signStart = nil
	end
	for index, panel in ipairs(signs) do
		local on = index <= lit
		panel.Color = Theme.Hex(if on then Data.Signs.LitColors[((index - 1) % #Data.Signs.LitColors) + 1] else Data.Signs.DarkColor)
		panel.Material = if on then Enum.Material.Neon else Enum.Material.Metal
	end
end

-- Effects -------------------------------------------------------------------------------

local function fade(part: Part, seconds: number, goal: { [string]: any })
	goal.Transparency = 1
	local tween = TweenService:Create(part, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), goal)
	tween.Completed:Connect(function()
		part:Destroy()
	end)
	tween:Play()
end

-- Dot hops from the light's top to the catching spot along an arc; a plain ball in its placeholder colour until its model is shown by the wild spawn.
local function playHop()
	if not folder then
		return
	end
	local intro = Data.Intro
	local def = Species.ById[intro.Species]
	local from = Vector3.new(intro.TrafficLight.x, groundAt(intro.TrafficLight.x, intro.TrafficLight.z) + intro.LightHeight + 3, intro.TrafficLight.z)
	local to = Vector3.new(intro.CatchSpot.x, groundAt(intro.CatchSpot.x, intro.CatchSpot.z) + 1, intro.CatchSpot.z)
	local ball = newPart("DotHop", Enum.PartType.Ball, Vector3.one * 2 * (if def then def.placeholder.scale else 0.8), CFrame.new(from), if def then def.placeholder.color else "F5E27A", false)
	ball.Material = Enum.Material.SmoothPlastic
	Toast.Show(Strings.TOAST_DOT_HOP, Theme.Colors.Select)
	local began = os.clock()
	local connection: RBXScriptConnection? = nil
	connection = RunService.PreSimulation:Connect(function()
		local t = (os.clock() - began) / intro.HopSeconds
		local x, y, z = TinkerMath.HopPoint(from.X, from.Y, from.Z, to.X, to.Y, to.Z, intro.HopHeight, t)
		ball.Position = Vector3.new(x, y, z)
		if t >= 1 then
			if connection then
				connection:Disconnect()
			end
			ball:Destroy() -- the wild Dot the server placed takes over
		end
	end)
end

-- The worker repairs a circuit at its slot: a ring on the floor and sparks rising, then the signs light.
local function playRepair(speciesId: string, slot: number, first: boolean)
	if not folder then
		return
	end
	local station = CampRenderer.StationPosition("Tinker")
	local layout = Camp.Stations.Tinker
	if station and layout then
		local x, z = TinkerMath.SlotPoint(station.X, station.Z, layout.slotDirection.X, layout.slotDirection.Z, Camp.SlotOffsetFromStation, Camp.SlotSpacing, slot)
		local y = station.Y - layout.size.Y / 2
		local fx = Data.Repair
		local ring = newPart("RepairRing", Enum.PartType.Cylinder, Vector3.new(0.2, 1, 1), CFrame.new(x, y + 0.2, z) * CFrame.Angles(0, 0, math.rad(90)), fx.RingColor, true)
		ring.Transparency = 0.2
		fade(ring, fx.RingSeconds, { Size = Vector3.new(0.2, fx.RingRadius * 2, fx.RingRadius * 2) })
		for index = 1, fx.SparkCount do
			local angle = (index / fx.SparkCount) * math.pi * 2
			local spark = newPart("RepairSpark", Enum.PartType.Ball, Vector3.one * 0.5, CFrame.new(x + math.cos(angle) * 1.2, y + 1, z + math.sin(angle) * 1.2), fx.SparkColor, true)
			fade(spark, fx.SparkSeconds, { Position = spark.Position + Vector3.new(math.cos(angle) * 1.5, fx.SparkRise, math.sin(angle) * 1.5) })
		end
	end
	signStart = os.clock()
	if first then
		local def = Species.ById[speciesId]
		Toast.Show(Strings.TOAST_TINKER_REPAIR:format(if def then def.name else speciesId), Theme.Colors.Confirm)
	end
end

-- Start ---------------------------------------------------------------------------------

function TinkerRenderer.Start()
	if started or Place.WorldId() ~= Data.WorldId then
		return
	end
	started = true
	grid = WorldGrid.For(Place.WorldId())
	floorTop = Place.Layout().FloorThickness / 2
	local made = Workspace:FindFirstChild(FOLDER_NAME) or Instance.new("Folder")
	made.Name = FOLDER_NAME
	made.Parent = Workspace
	folder = made :: Folder
	buildLight()
	buildSigns()
	Net.event("TinkerIntroHop").OnClientEvent:Connect(playHop)
	Net.event("TinkerRepair").OnClientEvent:Connect(function(speciesId: any, slot: any, first: any)
		if type(speciesId) == "string" and type(slot) == "number" then
			playRepair(speciesId, slot, first == true)
		end
	end)
	RunService.PreSimulation:Connect(function()
		local now = os.clock()
		updateLenses(now)
		updateSigns(now)
	end)
	-- Until Dot is met, point the new player at the light once.
	task.spawn(function()
		while not State.Has() do
			task.wait(0.5)
		end
		local profile = State.Get()
		if profile.codex[Data.Intro.Species] == nil then
			Toast.Show(Strings.TOAST_TINKER_LIGHT, Theme.Colors.Select)
		end
	end)
end

return TinkerRenderer
