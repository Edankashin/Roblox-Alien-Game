--!strict
-- StarterPlayerScripts.Client.World.CityAliveRenderer: the Neon Nexus "city comes alive" prototype (data/CityAlive, shared/CityAliveMath), behind
-- Flags.CityAlive. This client builds a few dozen dark block props under Workspace.CityAliveLocal (street lamps, two fans, a scroll sign, a tower
-- of windows, a roof beacon) and wakes them by STAGE, read from this player's own saved progress: World 3 modules finished, Field Notes steps done
-- and the Gadget Nook's crew, plus the repairs announced this session (TinkerRepair). Per player and client-only: another player at another
-- stage sees their own city. Stage changes toggle lights, materials and looping tweens; there is no per-frame code. Turning the flag off builds
-- nothing, so the city is as it was built. DEV ART: block-built placeholders until real art exists.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Place = require(Shared:WaitForChild("Place"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Theme = require(Shared:WaitForChild("Theme"))
local WorldGrid = require(Shared:WaitForChild("WorldGrid"))
local CityAliveMath = require(Shared:WaitForChild("CityAliveMath"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("CityAlive"))
local Modules = require(Shared:WaitForChild("data"):WaitForChild("Modules"))
local Quests = require(Shared:WaitForChild("data"):WaitForChild("Quests"))
local State = require(script.Parent.Parent:WaitForChild("State"))

local CityAliveRenderer = {}

local FOLDER_NAME = "CityAliveLocal"
local WORLD_KEY = tostring(Data.WorldId)

type Prop = {
	element: Data.Element,
	lit: { Part }, -- the parts that go neon when awake
	dark: { [Part]: string }, -- each lit part's dark colour
	light: PointLight?,
	tweens: { Tween },
	spin: Part?, -- Fan: the blade that turns
	scrollLabel: TextLabel?, -- Scroll: the text that runs
	awake: boolean,
}

local started = false
local folder: Folder? = nil
local grid: WorldGrid.Grid? = nil
local floorTop = 0
local props: { Prop } = {}
local sessionRepairs = 0
local shownStage = -1

local function groundAt(x: number, z: number): number
	return floorTop + (if grid then WorldGrid.SurfaceAt(grid, x, z) else 0)
end

local function newPart(name: string, shape: Enum.PartType, size: Vector3, cframe: CFrame, hex: string): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	part.Size = size
	part.CFrame = cframe
	part.Color = Theme.Hex(hex)
	part.Material = Enum.Material.Metal
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = folder
	return part
end

-- Builders: each makes the element dark; Wake / Sleep switch it -------------------------------------

local function makeLit(prop: Prop, part: Part, darkHex: string)
	table.insert(prop.lit, part)
	prop.dark[part] = darkHex
end

local function buildLamp(prop: Prop, foot: Vector3)
	local spec = Data.Lamp
	newPart(prop.element.id .. "Pole", Enum.PartType.Block, Vector3.new(0.5, spec.PoleHeight, 0.5), CFrame.new(foot + Vector3.new(0, spec.PoleHeight / 2, 0)), "363B72")
	local bulb = newPart(prop.element.id .. "Bulb", Enum.PartType.Ball, Vector3.one * 1.4, CFrame.new(foot + Vector3.new(0, spec.PoleHeight + 0.4, 0)), spec.DarkColor)
	makeLit(prop, bulb, spec.DarkColor)
	local light = Instance.new("PointLight")
	light.Color = Theme.Hex(prop.element.color)
	light.Brightness = spec.Brightness
	light.Range = spec.Range
	light.Enabled = false
	light.Parent = bulb
	prop.light = light
end

local function buildFan(prop: Prop, foot: Vector3)
	local spec = Data.Fan
	newPart(prop.element.id .. "Vent", Enum.PartType.Block, Vector3.new(spec.Radius * 2 + 1, spec.Height, 1.2), CFrame.new(foot + Vector3.new(0, spec.Height / 2, 0)), "363B72")
	local blade = newPart(prop.element.id .. "Blade", Enum.PartType.Block, Vector3.new(spec.Radius * 2, 0.5, 0.3), CFrame.new(foot + Vector3.new(0, spec.Height / 2, 0.8)), "2A2F5C")
	makeLit(prop, blade, "2A2F5C")
	prop.spin = blade
end

local function buildScroll(prop: Prop, foot: Vector3)
	local spec = Data.Scroll
	local size = Vector3.new(spec.Size[1], spec.Size[2], spec.Size[3])
	local panel = newPart(prop.element.id .. "Panel", Enum.PartType.Block, size, CFrame.new(foot + Vector3.new(0, spec.Height + size.Y / 2, 0)), "1B1F3B")
	newPart(prop.element.id .. "Post", Enum.PartType.Block, Vector3.new(0.5, spec.Height, 0.5), CFrame.new(foot + Vector3.new(0, spec.Height / 2, 0)), "363B72")
	makeLit(prop, panel, "1B1F3B")
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.ClipsDescendants = true
	gui.Enabled = false
	gui.Parent = panel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Position = UDim2.fromScale(1, 0)
	label.Text = Strings.CITY_ALIVE_SCROLL
	label.Font = Theme.Font
	label.TextScaled = true
	label.TextColor3 = Theme.Hex(prop.element.color)
	label.TextStrokeColor3 = Theme.Hex("1B1F3B")
	label.TextStrokeTransparency = 0
	label.Parent = gui
	prop.scrollLabel = label
end

local function buildWindow(prop: Prop)
	local spec = Data.Window
	local tower = Data.Tower
	local element = prop.element
	local ground = groundAt(tower.Foot.x, tower.Foot.z)
	local row = element.row or 1
	local y = ground + 2 + (row - 0.5) * spec.Pitch[2]
	local z = tower.Foot.z + tower.Size[3] / 2 + spec.Size[3] / 2
	local pane = newPart(element.id, Enum.PartType.Block, Vector3.new(spec.Size[1], spec.Size[2], spec.Size[3]), CFrame.new(element.pos.x, y, z), spec.DarkColor)
	makeLit(prop, pane, spec.DarkColor)
end

local function buildBeacon(prop: Prop, foot: Vector3)
	local tower = Data.Tower
	local top = foot.Y + tower.Size[2]
	local orb = newPart(prop.element.id .. "Orb", Enum.PartType.Ball, Vector3.one * 2, CFrame.new(foot.X, top + 1.4, foot.Z), "2A2F5C")
	makeLit(prop, orb, "2A2F5C")
	local light = Instance.new("PointLight")
	light.Color = Theme.Hex(prop.element.color)
	light.Brightness = Data.Beacon.Brightness
	light.Range = Data.Beacon.Range
	light.Enabled = false
	light.Parent = orb
	prop.light = light
end

local function buildTower()
	local tower = Data.Tower
	local ground = groundAt(tower.Foot.x, tower.Foot.z)
	newPart("Tower", Enum.PartType.Block, Vector3.new(tower.Size[1], tower.Size[2], tower.Size[3]), CFrame.new(tower.Foot.x, ground + tower.Size[2] / 2, tower.Foot.z), tower.Color)
end

local function build()
	buildTower()
	for _, element in ipairs(Data.Elements) do
		local prop: Prop = { element = element, lit = {}, dark = {}, light = nil, tweens = {}, spin = nil, scrollLabel = nil, awake = false }
		local foot = Vector3.new(element.pos.x, groundAt(element.pos.x, element.pos.z), element.pos.z)
		if element.kind == "Lamp" then
			buildLamp(prop, foot)
		elseif element.kind == "Fan" then
			buildFan(prop, foot)
		elseif element.kind == "Scroll" then
			buildScroll(prop, foot)
		elseif element.kind == "Window" then
			buildWindow(prop)
		elseif element.kind == "Beacon" then
			buildBeacon(prop, foot)
		end
		table.insert(props, prop)
	end
end

-- Wake / sleep ----------------------------------------------------------------------------------

local function stopTweens(prop: Prop)
	for _, tween in ipairs(prop.tweens) do
		tween:Cancel()
	end
	table.clear(prop.tweens)
end

local function setAwake(prop: Prop, awake: boolean)
	if prop.awake == awake then
		return
	end
	prop.awake = awake
	for _, part in ipairs(prop.lit) do
		part.Color = Theme.Hex(if awake then prop.element.color else prop.dark[part])
		part.Material = if awake then Enum.Material.Neon else Enum.Material.Metal
	end
	if prop.light then
		prop.light.Enabled = awake
	end
	stopTweens(prop)
	local spin = prop.spin
	if spin then
		if awake then
			-- half a turn is the same picture for a symmetric blade, so a linear looping half turn is a seamless spin
			local tween = TweenService:Create(spin, TweenInfo.new(Data.Fan.SecondsPerHalfTurn, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { CFrame = spin.CFrame * CFrame.Angles(0, 0, math.pi) })
			tween:Play()
			table.insert(prop.tweens, tween)
		else
			spin.CFrame = spin.CFrame -- the cancelled tween leaves it where it stopped, which reads as spinning down
		end
	end
	local label = prop.scrollLabel
	if label then
		local gui = label.Parent :: SurfaceGui
		gui.Enabled = awake
		if awake then
			label.Position = UDim2.fromScale(1, 0)
			local tween = TweenService:Create(label, TweenInfo.new(Data.Scroll.CycleSeconds, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Position = UDim2.fromScale(-1, 0) })
			tween:Play()
			table.insert(prop.tweens, tween)
		end
	end
end

local function applyStage(stage: number)
	if stage == shownStage then
		return
	end
	shownStage = stage
	for _, prop in ipairs(props) do
		setAwake(prop, CityAliveMath.IsAwake(prop.element.wake, stage))
	end
end

-- Progress --------------------------------------------------------------------------------------

local function forcedStage(): number?
	local value = Players.LocalPlayer:GetAttribute(Data.StudioAttribute)
	if type(value) == "number" then
		return value
	end
	return nil
end

local function progressStage(): number
	local profile = State.Has() and State.Get() or nil
	local done = 0
	local notes = 0
	local crew = false
	local gridLit = false
	if profile then
		-- (R12: this read `Modules[Data.WorldId]`, a nil, so no module ever counted; the rows live under Modules.Worlds.)
		for _, module in ipairs(Modules.Worlds[Data.WorldId] or {}) do
			local row = profile.modules[WORLD_KEY] and profile.modules[WORLD_KEY][module.id]
			if row and row.completedAt ~= nil then
				done += 1
				if module.id == Data.Score.GridModule then
					gridLit = true
				end
			end
		end
		local chain = Quests.FieldNotes and Quests.FieldNotes[Data.WorldId]
		notes = CityAliveMath.NotesDone(profile.quests.fieldNotes[WORLD_KEY], if chain then #chain else 5)
		local station = profile.stations.Tinker
		crew = station ~= nil and #station.assigned > 0
	end
	local score = CityAliveMath.Score({ modules = done, notes = notes, repairs = sessionRepairs, crew = crew, gridLit = gridLit }, Data.Score)
	return CityAliveMath.StageFor(score, Data.Stages, not gridLit)
end

local function refresh()
	applyStage(CityAliveMath.Effective(progressStage(), forcedStage(), #Data.Stages))
end

-- Start -----------------------------------------------------------------------------------------

function CityAliveRenderer.Start()
	if started or not Flags.CityAlive or Place.WorldId() ~= Data.WorldId then
		return
	end
	started = true
	require(script.Parent:WaitForChild("CityBlackout")).Start() -- R13: the restoration blackout of the city's own neon (data/CityAlive Blackout)
	grid = WorldGrid.For(Place.WorldId())
	floorTop = Place.Layout().FloorThickness / 2
	local made = Workspace:FindFirstChild(FOLDER_NAME) or Instance.new("Folder")
	made.Name = FOLDER_NAME
	made.Parent = Workspace
	folder = made :: Folder
	build()
	State.OnChanged("modules", refresh)
	State.OnChanged("quests", refresh)
	State.OnChanged("stations", refresh)
	Net.event("TinkerRepair").OnClientEvent:Connect(function()
		sessionRepairs += 1
		refresh()
	end)
	Players.LocalPlayer:GetAttributeChangedSignal(Data.StudioAttribute):Connect(refresh)
	task.spawn(function()
		while not State.Has() do
			task.wait(0.5)
		end
		refresh()
	end)
end

return CityAliveRenderer
