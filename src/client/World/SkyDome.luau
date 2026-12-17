--!strict
-- StarterPlayerScripts.Client.World.SkyDome: the blocky sky of a world that has a row in data/Skies (its board's sky: Starhaven's lilac
-- evening, Emberfall's burning dusk, the Eclipse's violet space). Rings of flat colour, square-celled clouds and stars and pixel planets,
-- all handle adornments on one invisible client-only part at the world's middle: they take no light, need no uploaded skybox, and are
-- drawn at every graphics level (a far part or a SurfaceGui is culled at the low ones; seen in Studio 2026-12-16). The colours follow
-- Lighting.ClockTime and the Atmosphere's haze; the part turns slowly so the clouds drift (still under Reduced Motion). Pure presentation.

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Skies = require(Shared:WaitForChild("data"):WaitForChild("Skies"))
local Place = require(Shared:WaitForChild("Place"))
local Theme = require(Shared:WaitForChild("Theme"))
local SkyMath = require(Shared:WaitForChild("SkyMath"))
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))

local SkyDome = {}

local Build = Skies.Build
local Detail = if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then Build.Light else Build.Full

type Piece = { shape: HandleAdornment, day: Color3, night: Color3, star: boolean }

local started = false
local pieces: { Piece } = {}
local lastNight, lastHaze = -1, -1
local lastHazeColor = Theme.Hex("FFFFFF")

local function add(shape: HandleAdornment, holder: BasePart, day: Color3, night: Color3, star: boolean)
	shape.Adornee = holder
	shape.AlwaysOnTop = false
	shape.ZIndex = 0
	shape.Color3 = day
	shape.Parent = holder
	table.insert(pieces, { shape = shape, day = day, night = night, star = star })
end

-- A frame at a yaw and a pitch on the dome, looking at the world's middle; `inward` studs nearer than the rings.
local function onDome(yaw: number, pitch: number, inward: number): CFrame
	local direction = CFrame.Angles(0, math.rad(yaw), 0) * CFrame.Angles(math.rad(pitch), 0, 0)
	return direction * CFrame.new(0, 0, -(Build.Radius - inward))
end

local function box(holder: BasePart, size: Vector3, at: CFrame, day: Color3, night: Color3, star: boolean)
	local shape = Instance.new("BoxHandleAdornment")
	shape.Size = size
	shape.CFrame = at
	add(shape, holder, day, night, star)
end

local function buildRings(holder: BasePart, sky: Skies.Sky)
	local step = (90 - Build.LowestDegrees) / Detail.Rings
	for i = 0, Detail.Rings - 1 do
		local low, high = math.rad(Build.LowestDegrees + step * i), math.rad(Build.LowestDegrees + step * (i + 1))
		local bottom, top = math.sin(low) * Build.Radius, math.sin(high) * Build.Radius
		local inner = math.max(1, math.cos(high) * Build.Radius)
		local outer = math.cos(low) * Build.Radius + 40
		local share = math.clamp((Build.LowestDegrees + step * (i + 0.5)) / Build.ZenithDegrees, 0, 1)
		local shape = Instance.new("CylinderHandleAdornment")
		-- each ring reaches a little under the next one, so no line of the engine's sky shows between them
		shape.Height = top - bottom + 8
		shape.InnerRadius = inner
		shape.Radius = outer
		shape.CFrame = CFrame.new(0, (bottom + top) / 2, 0) * CFrame.Angles(math.rad(90), 0, 0)
		local day = SkyMath.Gradient(sky.day, share)
		add(shape, holder, day, if sky.night then SkyMath.Gradient(sky.night, share) else day, false)
	end
end

local function buildClouds(holder: BasePart, sky: Skies.Sky, rng: Random)
	local clouds = sky.clouds
	if clouds == nil then
		return
	end
	local cell = Build.CellStuds
	local light, shade = Theme.Hex(clouds.color), Theme.Hex(clouds.shade)
	local count = math.ceil(clouds.count * Detail.CloudShare)
	for index = 1, count do
		local at = onDome((index + rng:NextNumber(-0.35, 0.35)) * 360 / count, rng:NextNumber(clouds.low, clouds.high), 30 + index % 5 * 4)
		local widest = rng:NextInteger(8, 18)
		for row = 1, Detail.CloudRows do
			local width = math.max(2, math.floor(widest * (0.3 + 0.7 * row / Detail.CloudRows)))
			local colour = if row < Detail.CloudRows then light else shade
			local night = colour:Lerp(SkyMath.Gradient(sky.night or sky.day, 0.5), if sky.night then 0.6 else 0)
			box(holder, Vector3.new(width * cell, cell, 2), at * CFrame.new(rng:NextInteger(-2, 2) * cell, (2 - row) * cell, row * 0.5), colour, night, false)
		end
	end
end

local function buildStars(holder: BasePart, sky: Skies.Sky, rng: Random)
	for _ = 1, math.ceil(sky.stars * Detail.StarShare) do
		local size = Build.StarStuds * (if rng:NextNumber() < 0.15 then 1.8 else rng:NextNumber(0.6, 1.1))
		local colour = Theme.Hex(sky.starColors[rng:NextInteger(1, #sky.starColors)])
		box(holder, Vector3.new(size, size, 1), onDome(rng:NextNumber(0, 360), math.deg(math.asin(rng:NextNumber(0.06, 1))), 12), colour, colour, true)
	end
end

-- A planet in pixel rows: the lit face, the shaded rim on one side, and a ring of cells behind and before it.
local function buildPlanet(holder: BasePart, planet: Skies.Planet)
	local at = onDome(planet.yaw, planet.pitch, 60)
	local cell = Build.CellStuds * 0.75
	local light, shade = Theme.Hex(planet.color), Theme.Hex(planet.shade)
	local rows = math.max(3, math.floor(planet.radius / cell))
	for row = -rows, rows do
		local half = math.floor(math.sqrt(math.max(0, (rows + 0.4) ^ 2 - row * row)) + 0.5)
		if half > 0 then
			local y = row * cell
			if planet.glow then
				local glow = Theme.Hex(planet.glow)
				box(holder, Vector3.new((half * 2 + 2) * cell, cell, 1), at * CFrame.new(0, y, -3), glow, glow, false)
			end
			box(holder, Vector3.new(half * 2 * cell, cell, 1), at * CFrame.new(0, y, 0), shade, shade, false)
			local lit = math.max(1, half * 2 - math.max(1, math.floor(half * 0.6)))
			box(holder, Vector3.new(lit * cell, cell, 1), at * CFrame.new((half * 2 - lit) / 2 * cell, y, 2), light, light, false)
		end
	end
	local ring = planet.ring
	if ring then
		local colour = Theme.Hex(ring)
		local tilt = CFrame.Angles(0, 0, math.rad(16))
		for k = 0, 47 do
			local angle = math.rad(k * 7.5)
			local x, y = math.cos(angle) * planet.radius * 1.75, math.sin(angle) * planet.radius * 0.34
			box(holder, Vector3.new(planet.radius * 0.24, cell * 0.8, 1), at * tilt * CFrame.new(x, y, if y < 0 then 5 else -5), colour, colour, false)
		end
	end
end

-- Aurora curtains: rows of upright cells along a wandering line, fading up into the sky. Opaque cells in a colour already mixed with the
-- sky behind them: a see-through handle adornment is drawn before the opaque rings and vanishes behind them (seen 2026-12-16).
local function buildAurora(holder: BasePart, sky: Skies.Sky, aurora: Skies.Aurora)
	local cell = Build.CellStuds
	for _, band in ipairs(aurora.bands) do
		local low, high = Theme.Hex(band.low), Theme.Hex(band.high)
		for column = 0, Detail.AuroraColumns - 1 do
			local along = column / (Detail.AuroraColumns - 1)
			local yaw = band.yaw + (along - 0.5) * band.wide
			local pitch = band.pitch + math.sin(along * math.pi * 2 * band.waves) * band.sway
			local at = onDome(yaw, pitch, Build.AuroraInward)
			local reach = Build.Radius - Build.AuroraInward
			local tall = band.tall * (0.8 + 0.2 * math.sin(along * 14)) * (0.15 + 0.85 * math.sin(math.pi * along) ^ 0.6) -- a ribbon: smooth, thin at both ends
			for row = 1, Detail.AuroraRows do
				local share = (row - 0.5) / Detail.AuroraRows
				local height = tall / Detail.AuroraRows
				local colour = low:Lerp(high, share)
				local width = 2 * math.pi * reach * math.cos(math.rad(pitch)) * band.wide / 360 / Detail.AuroraColumns
				local strength = aurora.strength * (1 - share ^ 1.4)
				local behind = math.clamp((pitch + math.deg(((row - 0.5) * height + cell) / reach)) / Build.ZenithDegrees, 0, 1)
				local day = SkyMath.Gradient(sky.day, behind):Lerp(colour, strength * aurora.dayShare)
				local night = SkyMath.Gradient(sky.night or sky.day, behind):Lerp(colour, strength)
				box(holder, Vector3.new(width, height + 1, 1), at * CFrame.new(0, (row - 1) * height + cell, 0), day, night, false)
			end
		end
	end
end

local function recolour()
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	local haze = 0
	local hazeColor = Theme.Hex("FFFFFF")
	if atmosphere then
		haze = math.clamp((atmosphere.Haze - Build.HazeFrom) / (Build.HazeFull - Build.HazeFrom), 0, 1) * Build.HazeMost
		hazeColor = atmosphere.Color
	end
	local night = SkyMath.Night(Lighting.ClockTime, Build.Dawn, Build.Dusk)
	if math.abs(night - lastNight) < 0.02 and math.abs(haze - lastHaze) < 0.02 and (haze == 0 or hazeColor == lastHazeColor) then
		return
	end
	lastNight, lastHaze, lastHazeColor = night, haze, hazeColor
	local sky = Skies.Worlds[Place.WorldId()]
	local starlight = if sky.night then night else 1
	for _, piece in ipairs(pieces) do
		piece.shape.Color3 = piece.day:Lerp(piece.night, night):Lerp(hazeColor, haze)
		if piece.star then
			piece.shape.Visible = starlight > 0.3 and haze < 0.3
		end
	end
end

-- Public API -------------------------------------------------------------

-- Draws this world's sky, if data/Skies has one. Safe to call once.
function SkyDome.Start()
	local sky = Skies.Worlds[Place.WorldId()]
	if started or sky == nil then
		return
	end
	started = true
	local holder = Instance.new("Part")
	holder.Name = "SkyDome"
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.CanTouch = false
	holder.CastShadow = false
	holder.Transparency = 1
	holder.Size = Vector3.one
	local rng = Random.new(Place.WorldId() + 11)
	buildRings(holder, sky)
	buildClouds(holder, sky, rng)
	buildStars(holder, sky, rng)
	if sky.aurora then
		buildAurora(holder, sky, sky.aurora)
	end
	for _, planet in ipairs(sky.planets) do
		buildPlanet(holder, planet)
	end
	holder.Parent = Workspace
	recolour()
	local since, angle = 0, 0
	RunService.Heartbeat:Connect(function(dt: number)
		since += dt
		if since < Build.CheckSeconds then
			return
		end
		recolour()
		if not Prefs.ReducedMotion() then
			angle = (angle + Build.TurnDegreesPerSecond * since) % 360
			holder.CFrame = CFrame.Angles(0, math.rad(angle), 0)
		end
		since = 0
	end)
end

return SkyDome
