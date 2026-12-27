--!strict
-- StarterPlayerScripts.Client.World.DiscoveryClues: Round 19C (Flags.Round19C) environmental clues for Uncommon-and-rarer wild aliens: a short
-- trail of footprints, rustling grass, ripples on water, or settled feathers near where the alien stands, visible from a distance band before the
-- alien is (and fading as the player arrives). Cosmetic: it reads the wild parts the server placed (SpeciesId, Tier, Habitat, ReservedFor
-- attributes) and the habitat rows (HabitatMath.For); it decides nothing and writes nothing but its own parts. Which clue and how visible is
-- Shared/DiscoveryCluesMath over data/DiscoveryClues. Pooled parts (data PoolParts) under Workspace.ClientClues, anchored, no collision, no
-- query, no shadows; a pool that runs dry skips a clue. Reduced Motion (Prefs.ReducedMotion): nothing sways, drifts or expands, the clues stand
-- still. Start() once from the client bootstrap behind Flags.Round19C.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Data = require(Shared:WaitForChild("data"):WaitForChild("DiscoveryClues"))
local Behavior = require(Shared:WaitForChild("data"):WaitForChild("Behavior"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local Math = require(Shared:WaitForChild("DiscoveryCluesMath"))
local HabitatMath = require(Shared:WaitForChild("HabitatMath"))
local Place = require(Shared:WaitForChild("Place"))
local Theme = require(Shared:WaitForChild("Theme"))
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))

local DiscoveryClues = {}

type Piece = { part: Part, base: CFrame, phase: number, extra: number }
type ClueSet = { id: string, source: BasePart, kind: string, pieces: { Piece }, groundY: number }

local localPlayer = Players.LocalPlayer
local FOLDER = "ClientClues"
local folder: Folder? = nil
local free: { Part } = {}
local active: { [string]: ClueSet } = {}
local habitatKinds: { [string]: string } = {} -- habitat id -> kind
local started = false
local scanClock = 0

local function rootPosition(): Vector3?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root.Position else nil
end

local function flat(a: Vector3, b: Vector3): number
	return math.sqrt((a.X - b.X) ^ 2 + (a.Z - b.Z) ^ 2)
end

local function takePart(): Part?
	local part = table.remove(free)
	if part then
		return part
	end
	return nil
end

local function release(set: ClueSet)
	for _, piece in ipairs(set.pieces) do
		piece.part.Parent = nil
		table.insert(free, piece.part)
	end
	active[set.id] = nil
end

-- The ground under a point: a ray down that ignores the aliens, the clues and characters; the water surface counts (ripples sit on it).
local function groundAt(x: number, z: number, fromY: number): number
	local exclude: { Instance } = {}
	local world = Workspace:FindFirstChild("World")
	local wild = if world then world:FindFirstChild("Wild") else nil
	for _, instance in ipairs({ wild, Workspace:FindFirstChild("ClientWild"), folder, localPlayer.Character }) do
		if instance then
			table.insert(exclude, instance)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	local hit = Workspace:Raycast(Vector3.new(x, fromY + 6, z), Vector3.new(0, -60, 0), params)
	return if hit then hit.Position.Y else fromY - 2
end

local function color(hex: string): Color3
	return Theme.Hex(hex)
end

-- Builds the pieces of one clue set at the alien's place, or nil when the pool cannot cover it.
local function build(id: string, source: BasePart, kind: string, species: string): ClueSet?
	local origin = source.Position
	local gy = groundAt(origin.X, origin.Z, origin.Y)
	local pieces: { Piece } = {}
	local function piece(size: Vector3, c: Color3, cf: CFrame, phase: number, extra: number, shape: Enum.PartType?): Piece?
		local part = takePart()
		if part == nil then
			return nil
		end
		part.Shape = shape or Enum.PartType.Block
		part.Size = size
		part.Color = c
		part.Transparency = 1
		part.CFrame = cf
		local made: Piece = { part = part, base = cf, phase = phase, extra = extra }
		table.insert(pieces, made)
		return made
	end
	local ok = true
	if kind == "footprints" then
		local f = Data.Footprints
		local trailLength = (f.Count - 1) * f.SpacingStuds + f.TrailEndShort
		local toward = Vector3.new(-origin.X, 0, -origin.Z) -- from the camp's side: where a player coming out of camp meets the trail
		toward = if toward.Magnitude > 1e-3 then toward.Unit else Vector3.new(1, 0, 0)
		local startX, startZ = origin.X + toward.X * trailLength, origin.Z + toward.Z * trailLength
		for _, p in ipairs(Math.Trail(startX, startZ, origin.X, origin.Z, f.Count, f.SpacingStuds, f.TrailEndShort, f.SideStuds, f.JitterStuds, id)) do
			local made = piece(Vector3.new(f.Size[1], f.Size[2], f.Size[3]), color(f.Color), CFrame.new(p.x, gy + 0.04, p.z) * CFrame.Angles(0, p.yaw, 0), 0, f.Transparency)
			ok = ok and made ~= nil
		end
	elseif kind == "vegetation" then
		local v = Data.Vegetation
		for t = 1, v.Tufts do
			local angle = Math.Unit(id, t) * math.pi * 2
			local radius = (0.4 + 0.6 * Math.Unit(id, t + 20)) * v.RadiusStuds
			local tx, tz = origin.X + math.cos(angle) * radius, origin.Z + math.sin(angle) * radius
			for b = 1, v.Blades do
				local lean = (Math.Unit(id, t * 10 + b) - 0.5) * 0.5
				local cf = CFrame.new(tx + (b - 2) * 0.22, gy + v.BladeSize[2] / 2, tz) * CFrame.Angles(lean, Math.Unit(id, t + b) * math.pi, lean)
				local made = piece(Vector3.new(v.BladeSize[1], v.BladeSize[2], v.BladeSize[3]), color(if b % 2 == 0 then v.Color2 else v.Color), cf, Math.Unit(id, t) * math.pi * 2, 0)
				ok = ok and made ~= nil
			end
		end
	elseif kind == "ripples" then
		local r = Data.Ripples
		for i = 1, r.Rings do
			local cf = CFrame.new(origin.X, gy + 0.06, origin.Z) * CFrame.Angles(0, 0, math.rad(90))
			local made = piece(Vector3.new(r.Thickness, r.StartStuds * 2, r.StartStuds * 2), color(r.Color), cf, (i - 1) / r.Rings, r.Transparency, Enum.PartType.Cylinder)
			ok = ok and made ~= nil
		end
	else -- feathers
		local fe = Data.Feathers
		for i = 1, fe.Count do
			local angle = Math.Unit(id, i) * math.pi * 2
			local radius = (0.3 + 0.7 * Math.Unit(id, i + 30)) * fe.RadiusStuds
			local cf = CFrame.new(origin.X + math.cos(angle) * radius, gy + 0.05, origin.Z + math.sin(angle) * radius)
				* CFrame.Angles((Math.Unit(id, i + 60) - 0.5) * 0.2, Math.Unit(id, i + 90) * math.pi * 2, (Math.Unit(id, i + 120) - 0.5) * 0.3)
			local made = piece(Vector3.new(fe.Size[1], fe.Size[2], fe.Size[3]), color(fe.Colors[(i - 1) % #fe.Colors + 1]), cf, Math.Unit(id, i) * math.pi * 2, 0)
			ok = ok and made ~= nil
		end
	end
	if not ok then
		for _, p in ipairs(pieces) do
			table.insert(free, p.part)
		end
		return nil
	end
	local parent = folder
	for _, p in ipairs(pieces) do
		p.part.Parent = parent
	end
	local set: ClueSet = { id = id, source = source, kind = kind, pieces = pieces, groundY = gy }
	active[id] = set
	return set
end

-- One frame of one set: visibility from the distance, and the motion unless Reduced Motion.
local function animate(set: ClueSet, alpha: number, now: number, at: Vector3?, reduced: boolean)
	local kind = set.kind
	for _, p in ipairs(set.pieces) do
		local part = p.part
		if kind == "footprints" then
			part.Transparency = 1 - alpha * (1 - p.extra)
		elseif kind == "vegetation" then
			local v = Data.Vegetation
			local near = if at then math.clamp(1 - (flat(at, set.source.Position) - 8) / math.max(v.NearStuds - 8, 1), 0, 1) else 0
			local sway = if reduced then 0 else math.sin(now * math.pi * 2 / v.SwaySeconds + p.phase) * math.rad(v.SwayDegrees) * (0.3 + 0.7 * near)
			part.CFrame = p.base * CFrame.Angles(0, 0, sway)
			part.Transparency = 1 - alpha
		elseif kind == "ripples" then
			local r = Data.Ripples
			local phase = if reduced then (p.phase + 0.5 / r.Rings) % 1 else (now / r.PeriodSeconds + p.phase) % 1
			local diameter = (r.StartStuds + (r.EndStuds - r.StartStuds) * phase) * 2
			part.Size = Vector3.new(r.Thickness, diameter, diameter)
			part.Transparency = 1 - alpha * (1 - (p.extra + (1 - p.extra) * phase))
		else
			local fe = Data.Feathers
			local drift = if reduced then 0 else math.sin(now * math.pi * 2 / fe.DriftSeconds + p.phase) * fe.DriftStuds
			part.CFrame = p.base + Vector3.new(drift, 0, drift * 0.6)
			part.Transparency = 1 - alpha
		end
	end
end

local function scan()
	local world = Workspace:FindFirstChild("World")
	local wild = if world then world:FindFirstChild("Wild") else nil
	local at = rootPosition()
	if wild == nil or at == nil then
		for _, set in pairs(active) do
			release(set)
		end
		return
	end
	local candidates: { Math.Candidate } = {}
	local byId: { [string]: BasePart } = {}
	for _, child in ipairs(wild:GetChildren()) do
		if child:IsA("BasePart") then
			local tier = child:GetAttribute("Tier")
			local species = child:GetAttribute("SpeciesId")
			local spawnId = child:GetAttribute("SpawnId")
			if type(tier) == "string" and type(species) == "string" and type(spawnId) == "string" and child:GetAttribute("ReservedFor") == nil and Math.Eligible(tier, Data) then
				table.insert(candidates, { id = spawnId, distance = flat(at, child.Position) })
				byId[spawnId] = child
			end
		end
	end
	local chosen: { [string]: boolean } = {}
	for _, id in ipairs(Math.Select(candidates, Data.Band, Data.MaxActive)) do
		chosen[id] = true
	end
	for id, set in pairs(active) do
		if not chosen[id] or set.source.Parent == nil then
			release(set)
		end
	end
	for id in pairs(chosen) do
		if active[id] == nil then
			local source = byId[id]
			local species = tostring(source:GetAttribute("SpeciesId"))
			local habitat = source:GetAttribute("Habitat")
			local kind = Math.KindFor(species, if type(habitat) == "string" then habitatKinds[habitat] else nil, (Behavior.locomotion :: any)[species], Data)
			build(id, source, kind, species)
		end
	end
end

local function step()
	local now = os.clock()
	local at = rootPosition()
	if now - scanClock >= Data.ScanSeconds then
		scanClock = now
		scan()
	end
	if at == nil then
		return
	end
	local reduced = Prefs.ReducedMotion()
	for _, set in pairs(active) do
		local alpha = Math.Alpha(flat(at, set.source.Position), Data.Band)
		animate(set, alpha, now, at, reduced)
	end
end

function DiscoveryClues.Start()
	if started or not Flags.Round19C or Place.IsHome() then
		return
	end
	started = true
	local made = Instance.new("Folder")
	made.Name = FOLDER
	made.Parent = Workspace
	folder = made
	for _ = 1, Data.PoolParts do
		local part = Instance.new("Part")
		part.Name = "Clue"
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Material = Enum.Material.SmoothPlastic
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		table.insert(free, part)
	end
	for _, row in ipairs(HabitatMath.For(Place.WorldId()) or {}) do
		habitatKinds[row.id] = row.kind
	end
	RunService.Heartbeat:Connect(step)
end

return DiscoveryClues
