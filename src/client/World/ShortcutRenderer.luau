--!strict
-- StarterPlayerScripts.Client.World.ShortcutRenderer: the Power Node shortcuts of Neon Nexus (decision B67) as this player sees them.
-- Every shortcut in the generated world's Shortcuts (CoolantBridge, FarmLift, SkyBridge, SpireLift) is drawn here, on the client, from its
-- prop's block recipe (data/WorldKit): CLOSED it is a see-through, non-colliding ghost; OPEN (this player switched its node on, or a Power
-- Surge lights them all) it firms into the solid prop over Shortcuts.PowerUpSeconds and its collidable boxes collide, for this player only
-- (the parts exist only on this client). The server keeps who has opened what (Services/Shortcuts); this module asks it, hears it, and draws.
-- A lift, once open, shuttles between its foot and `toY` studs up, stepped from a pure function of time (Shared/ShortcutMath.LiftOffset),
-- and its pad reports its real velocity every frame, the rule the hover train needed (an anchored part moved by CFrame carries nobody;
-- its AssemblyLinearVelocity is what the engine reads, as on a conveyor).
-- The node itself is the generated world's PowerNode prop; this module only finds it (Nearest, for the contextual Power up button) and
-- pulses a ring over it when it is switched on.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Place = require(Shared:WaitForChild("Place"))
local Props = require(Shared:WaitForChild("Props"))
local ShortcutMath = require(Shared:WaitForChild("ShortcutMath"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Theme = require(Shared:WaitForChild("Theme"))
local Types = require(Shared:WaitForChild("types"):WaitForChild("Types"))
local WorldGrid = require(Shared:WaitForChild("WorldGrid"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("Shortcuts"))
local Markers = require(Shared:WaitForChild("data"):WaitForChild("WorldMarkers"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local WorldKit = require(Shared:WaitForChild("data"):WaitForChild("WorldKit"))
local Worlds = require(Shared:WaitForChild("data"):WaitForChild("Worlds"))
local Builder = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Builder"))
local Toast = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Toast"))
local State = require(script.Parent.Parent:WaitForChild("State"))

local ShortcutRenderer = {}

local FOLDER_NAME = "ShortcutsLocal"
local SURGE_POLL_SECONDS = 0.5

type Piece = { part: Part, collide: boolean, neon: boolean }
type Entry = {
	row: Types.WorldShortcut,
	model: Model,
	origin: CFrame,
	pieces: { Piece },
	node: Vector3,
	open: boolean,
	openedAt: number, -- os.clock() when it last opened (a lift's cycle starts then)
	pad: Part?, -- a lift's walkable pad
	lastPad: Vector3?,
	tween: { Tween },
}

local entries: { [string]: Entry } = {}
local order: { string } = {}
local ownOpen: { [string]: boolean } = {}
local surge = false
local started = false
local asking = false

local function material(name: string, neon: boolean): Enum.Material
	if neon then
		return Enum.Material.Neon
	end
	return (Enum.Material :: any)[name] or Enum.Material.Metal
end

local function buildEntry(row: Types.WorldShortcut, floorTop: number, groundTop: number, folder: Instance): Entry?
	local recipe = WorldKit.Recipes[row.prop]
	if recipe == nil then
		return nil
	end
	local origin = CFrame.new(row.x, floorTop + row.y, row.z) * CFrame.Angles(0, math.rad(row.yaw), 0)
	local model = Instance.new("Model")
	model.Name = row.id
	model.WorldPivot = origin -- a lift is moved by PivotTo about its foot
	local pieces: { Piece } = {}
	local pad: Part? = nil
	for index, box in ipairs(recipe.boxes) do
		local part = Instance.new("Part")
		part.Name = "Piece" .. index
		part.Size = Vector3.new(box.size[1], box.size[2], box.size[3])
		part.CFrame = origin * CFrame.new(box.at[1], box.at[2], box.at[3])
		part.Color = Props.Colour(box.color)
		part.Material = material(box.material, box.neon == true)
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Transparency = Markers.GhostTransparency
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Parent = model
		table.insert(pieces, { part = part, collide = box.collide == true, neon = box.neon == true })
		if pad == nil and box.collide == true then
			pad = part
		end
	end
	model.Parent = folder
	return {
		row = row,
		model = model,
		origin = origin,
		pieces = pieces,
		node = Vector3.new(row.nodeX, floorTop + groundTop + 0.5, row.nodeZ),
		open = false,
		openedAt = 0,
		pad = if row.kind == "lift" then pad else nil,
		lastPad = nil,
		tween = {},
	}
end

local function pulseRing(at: Vector3)
	local ring = Instance.new("Part")
	ring.Name = "PowerPulse"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(Data.PulseThicknessStuds, 1, 1)
	ring.CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.rad(90))
	ring.Color = Props.Colour(Data.PulseColor)
	ring.Material = Enum.Material.Neon
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.CastShadow = false
	ring.Parent = Workspace
	local diameter = Data.PulseRadiusStuds * 2
	local tween = TweenService:Create(ring, TweenInfo.new(Data.PowerUpSeconds, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Size = Vector3.new(Data.PulseThicknessStuds, diameter, diameter),
		Transparency = 1,
	})
	tween.Completed:Once(function()
		ring:Destroy()
	end)
	tween:Play()
end

-- Sets one entry open or closed: open firms the ghost into the solid prop (a short tween) and turns its collision on; closed returns it to
-- the ghost at once.
local function apply(entry: Entry, open: boolean, animate: boolean)
	if entry.open == open then
		return
	end
	entry.open = open
	for _, tween in ipairs(entry.tween) do
		tween:Cancel()
	end
	entry.tween = {}
	if open then
		entry.openedAt = os.clock()
	end
	for _, piece in ipairs(entry.pieces) do
		piece.part.CanCollide = open and piece.collide
		piece.part.CanQuery = open and piece.collide
		local goal = if open then 0 else Markers.GhostTransparency
		if animate then
			local tween = TweenService:Create(piece.part, TweenInfo.new(Data.PowerUpSeconds, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Transparency = goal })
			table.insert(entry.tween, tween)
			tween:Play()
		else
			piece.part.Transparency = goal
		end
	end
	if not open then
		entry.model:PivotTo(entry.origin) -- a lift that closed (a surge ended) goes back to its foot
		entry.lastPad = nil
	end
end

-- The state every entry should be in: its player switched it on, or a Power Surge lights it.
local function reconcile(animate: boolean)
	for _, id in ipairs(order) do
		local entry = entries[id]
		apply(entry, ShortcutMath.IsOpen(ownOpen, id, surge, Data.SurgeOpensAll), animate)
	end
end

local function surgeNow(): boolean
	local world = Worlds[Place.WorldId()]
	return world ~= nil and State.GetClock().weather == world.weather.special.id
end

local function rootPosition(): Vector3?
	local character = Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root.Position else nil
end

-- The nearest closed shortcut's node within `maxDistance` flat studs: (id, distance), or (nil, math.huge) when none.
function ShortcutRenderer.Nearest(maxDistance: number): (string?, number)
	local at = rootPosition()
	if at == nil then
		return nil, math.huge
	end
	local best: string? = nil
	local bestDistance = math.huge
	for _, id in ipairs(order) do
		local entry = entries[id]
		if not entry.open then
			local distance = ShortcutMath.FlatDistance(at.X, at.Z, entry.node.X, entry.node.Z)
			if distance <= maxDistance and distance < bestDistance then
				best, bestDistance = id, distance
			end
		end
	end
	return best, bestDistance
end

-- Asks the server to switch the nearest node on (the contextual Power up button). The server judges distance and state; a refusal for
-- distance says so, anything else is silent (the next poll decides the button again).
function ShortcutRenderer.Request()
	if asking then
		return
	end
	local id = ShortcutRenderer.Nearest(Data.NodeRadiusStuds)
	if id == nil then
		return
	end
	asking = true
	task.spawn(function()
		local ok, reason = Net.func("OpenShortcut"):InvokeServer(id)
		asking = false
		if ok ~= true and reason == "TooFar" then
			Toast.Show(Strings.TOAST_SHORTCUT_TOO_FAR, Theme.Colors.Select)
		end
	end)
end

local function onOpened(id: string)
	local entry = entries[id]
	if entry == nil then
		return
	end
	ownOpen[id] = true
	pulseRing(entry.node)
	reconcile(true)
	Builder.playSound(Sounds.ShortcutPowerUp)
	Toast.Show(Strings.TOAST_SHORTCUT_OPENED:format(Builder.text("SHORTCUT_" .. id)), Theme.Colors.Confirm)
end

function ShortcutRenderer.Start()
	if started then
		return
	end
	started = true
	local grid = WorldGrid.For(Place.WorldId())
	local rows = if grid then grid.gen.Shortcuts else nil
	if rows == nil or #rows == 0 then
		return
	end
	local floorTop = Place.Layout().FloorThickness / 2
	local folder = Workspace:FindFirstChild(FOLDER_NAME) or Instance.new("Folder")
	folder.Name = FOLDER_NAME
	folder.Parent = Workspace
	for _, row in ipairs(rows) do
		local entry = buildEntry(row, floorTop, if grid then WorldGrid.SurfaceAt(grid, row.nodeX, row.nodeZ) else 0, folder)
		if entry then
			entries[row.id] = entry
			table.insert(order, row.id)
		end
	end
	Net.event("ShortcutOpened").OnClientEvent:Connect(onOpened)
	task.spawn(function()
		local ids = Net.func("GetShortcuts"):InvokeServer() :: { string }?
		for _, id in ipairs(ids or {}) do
			ownOpen[id] = true
		end
		reconcile(false)
	end)
	local sinceSurge = 0
	RunService.PreSimulation:Connect(function(dt: number)
		sinceSurge += dt
		if sinceSurge >= SURGE_POLL_SECONDS then
			sinceSurge = 0
			local now = surgeNow()
			if now ~= surge then
				surge = now
				reconcile(true)
			end
		end
		for _, id in ipairs(order) do
			local entry = entries[id]
			local pad = entry.pad
			if entry.open and pad then
				local offset = ShortcutMath.LiftOffset(os.clock() - entry.openedAt, entry.row.toY, Data.LiftSpeedStudsPerSecond, Data.LiftDwellSeconds)
				entry.model:PivotTo(CFrame.new(0, offset, 0) * entry.origin)
				local at = pad.Position
				local previous = entry.lastPad
				pad.AssemblyLinearVelocity = if previous and dt > 0 then (at - previous) / dt else Vector3.zero
				entry.lastPad = at
			end
		end
	end)
end

return ShortcutRenderer
