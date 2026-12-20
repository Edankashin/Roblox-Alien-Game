--!strict
-- ServerScriptService.Server.Services.Traversal: the rooftop verb of a world (World 3, Neon Nexus; worlds 4 to 7 add a generated
-- data/Traversal<N> and reuse it). What it builds under Workspace.World.Traversal and judges, all from data/Traversal<N> (generated from
-- tools/blocky/worlds/world<N>.json) and data/Traversal (the numbers):
--   * launch vents: a cyan pad; a player standing on it is launched along the arc to its magenta landing ring. The SERVER decides
--     (it samples roots every Vent.ScanSeconds), calls MoveGuard.Allow for the flight, then tells that one client the velocity
--     (VentLaunch): a client owns its own character's physics, so the impulse is applied there, but the client can neither choose a
--     vent nor a velocity. Nothing needs a button: walk onto the pad (one thumb on a phone).
--   * zip lines, one way from the start post to the far post: a ProximityPrompt on the start post (the tap button on phones). The server
--     carries the rider along the cable (anchored root, stepped each Heartbeat) under MoveGuard.Allow.
--   * Jet Boost (gear, Field Notes step 2): UseJetBoost() remote, a vertical burst on a cooldown, gated by profile.gear.jetBoost.
--   * the hidden arcade under the Undercity: a dim grate in the pit floor drops a player into a three-vent duct obby; the last vent
--     lands in the arcade room; the exit disc returns them to the pit. First arrival sets the Player attribute Hidden.Attribute and
--     calls the OnHiddenSpot hooks (there is no codex hidden-spot system to log into yet).
--   * falls: a character below the kill plane is set on the nearest respawn pad (nobody dies, nobody is stranded); inside the arcade
--     shaft a fall returns to the first duct.
-- A world with no traversal data (every world but 3 today) builds nothing and the loop does not run.
-- Registration: server/init.server.luau ORDER, after "MoveGuard" and "Meadow" (Init builds; Start runs the loop).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.data.Config)
local Data = require(Shared.data.Traversal)
local Net = require(Shared.Net)
local Place = require(Shared.Place)
local Props = require(Shared.Props)
local Strings = require(Shared.strings.en)
local WorldContainer = require(Shared.WorldContainer)
local Math = require(Shared.WorldRuleMath)
local Flight = require(script.Parent.Parent.Flight)
local MoveGuard = require(script.Parent.Parent.MoveGuard)
local Meadow = require(script.Parent.Meadow)
local PlayerData = require(script.Parent.PlayerData)

local Traversal = {}

local HIP = 3 -- a standing root is about this far above the surface
local layout = Data.ForWorld(Place.WorldId())

local lastVent: { [number]: number } = {} -- userId -> os.clock() of the last launch
local lastZip: { [number]: number } = {}
local lastJet: { [number]: number } = {}
local riding: { [number]: boolean } = {}
local inArcade: { [number]: string } = {} -- userId -> "shaft" | "room"
local hiddenHooks: { (Player, string) -> () } = {}
local floorTop = 0

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

local function disc(parent: Instance, name: string, x: number, topY: number, z: number, diameter: number, hex: string, transparency: number): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(Data.Vent.PadHeight, diameter, diameter)
	part.CFrame = CFrame.new(x, topY - Data.Vent.PadHeight / 2 + 0.08, z) * CFrame.Angles(0, 0, math.rad(90))
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = Props.Colour(hex)
	part.Transparency = transparency
	part.Parent = parent
	return part
end

local function block(parent: Instance, name: string, center: Vector3, size: Vector3, hex: string, neon: boolean, collide: boolean): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = center
	part.Anchored = true
	part.CanCollide = collide
	part.CanQuery = collide
	part.CanTouch = false
	part.Material = if neon then Enum.Material.Neon else Enum.Material.Metal
	part.Color = Props.Colour(hex)
	part.Parent = parent
	return part
end

-- Launch -----------------------------------------------------------------

local function launch(player: Player, v: Math.VentRow)
	local vx, vy, vz, seconds = Math.VentVelocity(v, Data.Limits.Gravity)
	MoveGuard.Allow(player, seconds + Data.Vent.AllowSlackSeconds) -- BEFORE the impulse
	lastVent[player.UserId] = os.clock()
	Net.event("VentLaunch"):FireClient(player, vx, vy, vz)
end

local function onUseJetBoost(player: Player): (boolean, string?)
	if not Net.allow(player, "UseJetBoost", 4) then
		return false, "RateLimited"
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return false, "NoProfile"
	end
	local flags: { [string]: any } = profile.gear :: any
	if flags.jetBoost ~= true then
		return false, "NotOwned"
	end
	local canAct, reason = MoveGuard.CanAct(player)
	if not canAct then
		return false, reason
	end
	if Flight.IsInFlight(player.UserId) or riding[player.UserId] then
		return false, "Busy"
	end
	local now = os.clock()
	if now - (lastJet[player.UserId] or -math.huge) < Data.JetBoost.CooldownSeconds then
		return false, "Cooldown"
	end
	lastJet[player.UserId] = now
	MoveGuard.Allow(player, Data.JetBoost.AllowSeconds)
	Net.event("VentLaunch"):FireClient(player, 0, Math.JetVelocity(Data.JetBoost.RiseStuds, Data.Limits.Gravity), 0)
	return true, nil
end

-- Zip --------------------------------------------------------------------

local function ride(player: Player, zip: Math.ZipRow)
	local root = rootOf(player)
	if not root then
		return
	end
	local userId = player.UserId
	riding[userId] = true
	lastZip[userId] = os.clock()
	local seconds = Math.ZipSeconds(zip, Data.Zip.SpeedStudsPerSecond)
	MoveGuard.Allow(player, seconds + Data.Zip.CooldownSeconds + 2)
	local direction = Vector3.new(zip.bx - zip.ax, 0, zip.bz - zip.az)
	local facing = if direction.Magnitude > 1e-3 then direction.Unit else Vector3.zAxis
	task.spawn(function()
		local character = player.Character
		root.Anchored = true
		local started = os.clock()
		while true do
			local u = (os.clock() - started) / seconds
			local x, y, z = Math.ZipPoint(zip, u)
			if not character or character ~= player.Character or not root.Parent or not MoveGuard.IsAlive(player) then
				break
			end
			character:PivotTo(CFrame.lookAt(Vector3.new(x, floorTop + y, z), Vector3.new(x, floorTop + y, z) + facing))
			if u >= 1 then
				break
			end
			RunService.Heartbeat:Wait()
		end
		root.Anchored = false
		root.AssemblyLinearVelocity = Vector3.zero
		riding[userId] = nil
		lastZip[userId] = os.clock()
	end)
end

local function onZipTriggered(player: Player, zip: Math.ZipRow)
	local root = rootOf(player)
	local distance: number? = nil
	if root then
		local dx, dz = root.Position.X - zip.ax, root.Position.Z - zip.az
		distance = math.sqrt(dx * dx + dz * dz)
	end
	local cool = Data.Zip.CooldownSeconds - (os.clock() - (lastZip[player.UserId] or -math.huge))
	local canAct = MoveGuard.CanAct(player)
	local ok = Math.CanZip(true, canAct, Flight.IsInFlight(player.UserId) or inArcade[player.UserId] ~= nil, riding[player.UserId] == true, cool, distance, Data.Zip.ReachStuds)
	if ok then
		ride(player, zip)
	end
end

-- Build ------------------------------------------------------------------

local function buildVent(folder: Instance, v: Math.VentRow & { id: string }, parentPad: Instance?)
	local padTop = floorTop + v.y
	local pad = disc(parentPad or folder, v.id, v.x, padTop, v.z, Data.Vent.PadDiameter, Data.Vent.PadColor, 0.15)
	pad:SetAttribute("VentId", v.id)
	local ring = disc(parentPad or folder, v.id .. "Landing", v.tx, floorTop + v.ty, v.tz, Data.Vent.LandingDiameter, Data.Vent.LandingColor, 0.4)
	ring:SetAttribute("LandingOf", v.id)
end

local function buildZip(folder: Instance, zip: { id: string, ax: number, az: number, ay: number, bx: number, bz: number, by: number })
	local a = Vector3.new(zip.ax, floorTop + zip.ay, zip.az)
	local b = Vector3.new(zip.bx, floorTop + zip.by, zip.bz)
	local model = Instance.new("Model")
	model.Name = zip.id
	local mid = (a + b) / 2
	local cable = Instance.new("Part")
	cable.Name = "Cable"
	cable.Size = Vector3.new(Data.Zip.CableThickness, Data.Zip.CableThickness, (b - a).Magnitude)
	cable.CFrame = CFrame.lookAt(mid, b)
	cable.Anchored = true
	cable.CanCollide = false
	cable.CanQuery = false
	cable.CanTouch = false
	cable.CastShadow = false
	cable.Material = Enum.Material.Neon
	cable.Color = Props.Colour(Data.Zip.CableColor)
	cable.Parent = model
	-- a post under each end down to the surface (the start post is the handle the prompt sits on)
	local handle = block(model, "Start", a - Vector3.new(0, 1.5, 0), Vector3.new(1.2, 3, 1.2), Data.Zip.HandleColor, true, false)
	block(model, "StartPost", a - Vector3.new(0, 3.5, 0), Vector3.new(0.8, 4, 0.8), Data.Zip.PostColor, false, false)
	block(model, "End", b - Vector3.new(0, 1.5, 0), Vector3.new(1.2, 3, 1.2), Data.Zip.HandleColor, true, false)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = Strings.ZIP_PROMPT
	prompt.ObjectText = Strings.ZIP_OBJECT
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = Data.Zip.PromptDistance
	prompt.RequiresLineOfSight = false
	prompt.Parent = handle
	prompt.Triggered:Connect(function(player: Player)
		onZipTriggered(player, zip)
	end)
	model.Parent = folder
end

local function buildArcade(folder: Instance)
	if not layout then
		return
	end
	local arcade = layout.Arcade
	local model = Instance.new("Model")
	model.Name = arcade.Id
	local pitTop = Meadow.GetSurfaceTop(Vector3.new(arcade.Grate.x, 0, arcade.Grate.z))
	local grate = disc(model, "Grate", arcade.Grate.x, pitTop, arcade.Grate.z, arcade.Grate.r * 2, Data.Arcade.GrateColor, 0.55)
	grate:SetAttribute("Hidden", true)
	local size = Data.Arcade.PlatformSize
	for _, stage in ipairs(arcade.Stages) do
		local top = floorTop + stage.y
		block(model, stage.id .. "Platform", Vector3.new(stage.x, top - 0.5, stage.z), Vector3.new(size, 1, size), Data.Arcade.DuctColor, false, true)
		block(model, stage.id .. "Trim", Vector3.new(stage.x, top + 0.02, stage.z), Vector3.new(size + 0.4, 0.1, 0.4), Data.Arcade.DuctTrim, true, false)
		buildVent(folder, stage, model)
	end
	local r = arcade.Room
	local top = floorTop + r.y
	block(model, "RoomFloor", Vector3.new(r.x, top - 0.5, r.z), Vector3.new(r.w, 1, r.d), Data.Arcade.RoomColor, false, true)
	-- Three walls: the west side (-x), where the last duct's arc comes in, stays open. A wall there stopped the arc at about
	-- y -20 (the wall reaches -15), so every run fell back to the shaft and looped (Studio, 2026-12-20).
	for _, side in ipairs({ { 1, 0 }, { 0, 1 }, { 0, -1 } }) do
		local wx, wz = side[1], side[2]
		local wide = if wx ~= 0 then Vector3.new(0.6, r.h, r.d) else Vector3.new(r.w, r.h, 0.6)
		block(model, "RoomWall", Vector3.new(r.x + wx * r.w / 2, top + r.h / 2, r.z + wz * r.d / 2), wide, Data.Arcade.RoomNeon, true, true).Transparency = 0.6
	end
	for i = 1, Data.Arcade.CabinetCount do
		local cx = r.x - r.w / 2 + 3 + (i - 1) * 4
		block(model, "Cabinet" .. i, Vector3.new(cx, top + 2.5, r.z + r.d / 2 - 2), Vector3.new(2.6, 5, 2), Data.Arcade.CabinetColor, false, true)
		block(model, "Screen" .. i, Vector3.new(cx, top + 3.4, r.z + r.d / 2 - 3.05), Vector3.new(2, 1.6, 0.1), Data.Arcade.DuctTrim, true, false)
	end
	disc(model, "Exit", arcade.Exit.x, floorTop + arcade.Exit.y, arcade.Exit.z, Data.Arcade.ExitDiameter, Data.Vent.PadColor, 0.15)
	model.Parent = folder
end

-- Loop -------------------------------------------------------------------

local function enterArcade(player: Player)
	if not layout then
		return
	end
	local first = layout.Arcade.Stages[1]
	MoveGuard.Allow(player, Data.Arcade.DropAllowSeconds)
	inArcade[player.UserId] = "shaft"
	lastVent[player.UserId] = os.clock()
	local character = player.Character
	if character then
		character:PivotTo(CFrame.new(first.x, floorTop + first.y + HIP + 0.5, first.z))
	end
end

local function leaveArcade(player: Player)
	if not layout then
		return
	end
	local grate = layout.Arcade.Grate
	MoveGuard.Allow(player, Data.Arcade.DropAllowSeconds)
	inArcade[player.UserId] = nil
	lastVent[player.UserId] = os.clock() + Data.Arcade.ReenterCooldownSeconds
	local character = player.Character
	if character then
		local top = Meadow.GetSurfaceTop(Vector3.new(grate.x + 5, 0, grate.z))
		character:PivotTo(CFrame.new(grate.x + 5, top + HIP + 0.5, grate.z))
	end
end

local function recover(player: Player, root: BasePart)
	if not layout then
		return
	end
	local userId = player.UserId
	local character = player.Character
	if not character then
		return
	end
	MoveGuard.Allow(player, Data.Fall.AllowSeconds)
	root.AssemblyLinearVelocity = Vector3.zero
	if inArcade[userId] ~= nil then
		local first = layout.Arcade.Stages[1]
		inArcade[userId] = "shaft"
		character:PivotTo(CFrame.new(first.x, floorTop + first.y + HIP + 0.5, first.z))
		return
	end
	local pad = Math.NearestPad(layout.RespawnPads, root.Position.X, root.Position.Z)
	if pad then
		character:PivotTo(CFrame.new(pad.x, floorTop + pad.y + HIP + 0.5, pad.z))
	end
end

local function scan(player: Player, fallCheck: boolean)
	local root = rootOf(player)
	if not root or not layout or not MoveGuard.IsAlive(player) or Flight.IsInFlight(player.UserId) or riding[player.UserId] then
		return
	end
	local userId = player.UserId
	local p = root.Position
	local now = os.clock()
	local state = inArcade[userId]
	if fallCheck then
		local limit = if state ~= nil then layout.Arcade.FallBelow else layout.KillBelow
		if Math.ShouldRecover(p.Y, floorTop, limit) then
			recover(player, root)
			return
		end
	end
	if now - (lastVent[userId] or -math.huge) >= Data.Vent.CooldownSeconds then
		local list = if state ~= nil then layout.Arcade.Stages else layout.Vents
		for _, v in ipairs(list) do
			if Math.OnPad(p.X, p.Y, p.Z, v.x, v.z, floorTop + v.y, Data.Vent.TriggerRadius, HIP, Data.Vent.TriggerHeight) then
				launch(player, v)
				return
			end
		end
	end
	if state == nil then
		local g = layout.Arcade.Grate
		local top = Meadow.GetSurfaceTop(Vector3.new(g.x, 0, g.z))
		if Math.OnPad(p.X, p.Y, p.Z, g.x, g.z, top, g.r, HIP, 1.5) and now >= (lastVent[userId] or 0) then
			enterArcade(player)
		end
		return
	end
	local room = layout.Arcade.Room
	local inRoom = math.abs(p.X - room.x) <= room.w / 2 and math.abs(p.Z - room.z) <= room.d / 2 and p.Y > floorTop + room.y - 2
	if inRoom and state ~= "room" then
		inArcade[userId] = "room"
		if player:GetAttribute(Data.Hidden.Attribute) ~= true then
			player:SetAttribute(Data.Hidden.Attribute, true)
			for _, hook in ipairs(hiddenHooks) do
				task.spawn(hook, player, layout.Arcade.Id)
			end
		end
	end
	if inArcade[userId] == "room" then
		local e = layout.Arcade.Exit
		if Math.OnPad(p.X, p.Y, p.Z, e.x, e.z, floorTop + e.y, Data.Arcade.ExitDiameter / 2, HIP, 2) then
			leaveArcade(player)
		end
	end
end

-- Public API -------------------------------------------------------------

-- Called with (player, arcadeId) the first time a player reaches the hidden arcade this session; the codex/analytics owner registers here.
function Traversal.OnHiddenSpot(callback: (Player, string) -> ())
	table.insert(hiddenHooks, callback)
end

function Traversal.Init()
	Net.event("VentLaunch")
	Net.func("UseJetBoost").OnServerInvoke = onUseJetBoost
	if not layout then
		return
	end
	floorTop = Meadow.GetFloorTop()
	local parent: Instance = Workspace:FindFirstChild("World") or Workspace
	local folder = WorldContainer.Get(parent, "Traversal")
	for _, v in ipairs(layout.Vents) do
		buildVent(folder, v, nil)
	end
	for _, zip in ipairs(layout.Zips) do
		buildZip(folder, zip)
	end
	buildArcade(folder)
	Players.PlayerRemoving:Connect(function(player: Player)
		local id = player.UserId
		lastVent[id], lastZip[id], lastJet[id], riding[id], inArcade[id] = nil, nil, nil, nil, nil
	end)
	local function watch(player: Player)
		player.CharacterAdded:Connect(function()
			inArcade[player.UserId] = nil
			riding[player.UserId] = nil
		end)
	end
	for _, player in ipairs(Players:GetPlayers()) do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
end

function Traversal.Start()
	if not layout then
		return
	end
	local elapsed, fallElapsed = 0, 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		fallElapsed += dt
		if elapsed < Data.Vent.ScanSeconds then
			return
		end
		elapsed = 0
		local fall = fallElapsed >= Data.Fall.CheckSeconds
		if fall then
			fallElapsed = 0
		end
		for _, player in ipairs(Players:GetPlayers()) do
			scan(player, fall)
		end
	end)
	print(("[%s] Traversal: %d vents, %d zip lines, the hidden arcade, %d respawn pads"):format(Config.WorkingTitle, #layout.Vents, #layout.Zips, #layout.RespawnPads))
end

return Traversal
