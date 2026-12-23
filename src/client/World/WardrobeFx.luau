--!strict
-- StarterPlayerScripts.Client.World.WardrobeFx: the client's mirror of the Ship Wardrobe (data/Wardrobe) and what it draws on the camp
-- ship. The server owns the state (Services/Wardrobe: GetWardrobe seeds it, WardrobeChanged pushes the whole thing); nothing here
-- decides anything. CampRenderer calls ApplyShip after it builds the ship and when the state changes, StartLaunch when the lift
-- begins and StopLaunch when the ship is put back. CampRenderer also hands over its built module parts (SetShipParts): the ship's body is the
-- biggest built module, not the landing slab, whose mesh is a flat pad. All seven slots draw: hull Paint (the slab's and the body's colours lean
-- toward the paint; the original colours are kept in an attribute), the Decal (a pixel emblem of small parts on both long sides of the body,
-- from data/Wardrobe EmblemPatterns), the Flag (a pole and a pennant on the ship's top), the WindowLight (neon panes and a point light on both
-- sides of the body, and any ship part named "window" tinted), the Pose (the whole ship, slab, modules and drawn parts, sways, bobs, hovers or
-- leans at camp from data/Wardrobe PoseMotion; it stops while the ship lifts and resumes when it is put back), the Trail (a Trail behind the
-- lifting ship) and the Fanfare (a coloured burst at lift-off). Every part is anchored, uncollidable and unqueryable, and a child of the
-- landing slab, so the lift carries it. With no body built yet the emblem and windows fall back to the slab's +Z side.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("Wardrobe"))
local Theme = require(Shared:WaitForChild("Theme"))

local WardrobeFx = {}

export type Snapshot = { unlocked: boolean, scrap: number, owned: { [string]: boolean }, equipped: { [string]: string } }

local FLAG_NAME = "WardrobeFlag"
local TRAIL_NAME = "WardrobeTrail"
local EMBLEM_NAME = "WardrobeEmblem"
local WINDOW_NAME = "WardrobeWindows"
local BASE_ATTRIBUTE = "WardrobeBaseColor"
local WINDOW_COLOR_ATTRIBUTE = "WardrobeWindowColor"
local WINDOW_MATERIAL_ATTRIBUTE = "WardrobeWindowMaterial"
local RETRY_SECONDS = 2
local MAX_TRIES = 10

local snapshot: Snapshot = { unlocked = false, scrap = 0, owned = {}, equipped = {} }
local listeners: { (Snapshot) -> () } = {}
local started = false
local launching = false -- the ship is lifting: nothing is measured or posed until ResumePose
-- The launch fanfare waits for the camera (CameraReady, from the launch camera's settled shot) so it goes off on screen;
-- a fallback timer fires it if that signal never comes. cameraReady is true outside a launch sequence (a lift with no
-- camera move bursts at once, as before) and between ExpectCamera and CameraReady it is false.
local cameraReady = true
local pendingBurst: (() -> ())? = nil
local poseConnection: RBXScriptConnection? = nil
local poseBase: { [BasePart]: CFrame } = {} -- each posed part's rest CFrame, so the pose is always offset from it
local shipPartsSource: (() -> { BasePart })? = nil -- CampRenderer's built module parts (SetShipParts)

-- CampRenderer registers a getter for the ship's built module parts (they are siblings of the slab, not its children).
function WardrobeFx.SetShipParts(getter: () -> { BasePart })
	shipPartsSource = getter
end

function WardrobeFx.Get(): Snapshot
	return snapshot
end

-- cb runs after every change of the mirror (the seed, each push).
function WardrobeFx.OnChanged(cb: (Snapshot) -> ())
	table.insert(listeners, cb)
end

local function set(next: Snapshot)
	snapshot = next
	for _, cb in ipairs(listeners) do
		task.spawn(cb, next)
	end
end

-- Seeds from GetWardrobe (retried while the server is still loading the profile) and listens for pushes. Safe to call twice.
function WardrobeFx.Start()
	if started then
		return
	end
	started = true
	Net.event("WardrobeChanged").OnClientEvent:Connect(function(pushed: Snapshot)
		if type(pushed) == "table" then
			set(pushed)
		end
	end)
	task.spawn(function()
		for _ = 1, MAX_TRIES do
			local ok, answer = pcall(function()
				return Net.func("GetWardrobe"):InvokeServer()
			end)
			if ok and type(answer) == "table" then
				set(answer :: Snapshot)
				return
			end
			task.wait(RETRY_SECONDS)
		end
	end)
end

local function itemFor(slot: string): Data.Item?
	local id = snapshot.equipped[slot]
	return if id then Data.ById[id] else nil
end

local function colorOf(hex: string?, fallback: Color3): Color3
	return if hex then Theme.Hex(hex) else fallback
end

-- Whether a part is one the Wardrobe drew (flag, emblem, windows, trail), never the hull itself.
function WardrobeFx.IsOwnPart(part: Instance): boolean
	for _, name in ipairs({ FLAG_NAME, EMBLEM_NAME, WINDOW_NAME, TRAIL_NAME }) do
		if part:FindFirstAncestor(name) then
			return true
		end
	end
	return false
end

local function hullParts(slab: BasePart): { BasePart }
	local out: { BasePart } = {}
	for _, descendant in ipairs(slab:GetDescendants()) do
		if descendant:IsA("BasePart") and not WardrobeFx.IsOwnPart(descendant) then
			table.insert(out, descendant)
		end
	end
	return out
end

-- The ship's built modules that stand (ghost modules and parts gone from the world are left out).
local function moduleParts(): { BasePart }
	local out: { BasePart } = {}
	local getter = shipPartsSource
	if getter then
		for _, part in ipairs(getter()) do
			if part.Parent and part.Transparency < Data.ModuleBuiltBelow then
				table.insert(out, part)
			end
		end
	end
	return out
end

-- The ship's body: the biggest built module by volume, or nil before any is built.
local function bodyPart(): BasePart?
	local best: BasePart? = nil
	local bestVolume = 0
	for _, part in ipairs(moduleParts()) do
		local volume = part.Size.X * part.Size.Y * part.Size.Z
		if volume > bestVolume then
			best, bestVolume = part, volume
		end
	end
	return best
end

-- Every part the paint and flag measure: the slab's hull and the built modules.
local function shipParts(slab: BasePart): { BasePart }
	local out = hullParts(slab)
	for _, part in ipairs(moduleParts()) do
		table.insert(out, part)
	end
	return out
end

local function applyPaint(slab: BasePart)
	local item = itemFor("Paint")
	local painted = hullParts(slab)
	local body = bodyPart()
	if body then
		table.insert(painted, body)
	end
	for _, part in ipairs(painted) do
		local stored = part:GetAttribute(BASE_ATTRIBUTE)
		if typeof(stored) ~= "Color3" then
			stored = part.Color
			part:SetAttribute(BASE_ATTRIBUTE, part.Color)
		end
		local base = stored :: Color3
		part.Color = if item then base:Lerp(colorOf(item.color, base), Data.PaintStrength) else base
	end
end

local function newPart(name: string, size: Vector3, cframe: CFrame, color: Color3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

-- The highest point of the hull's parts (the slab's own top when it has none).
local function hullTop(slab: BasePart): Vector3
	local top = slab.Position + Vector3.new(0, slab.Size.Y / 2, 0)
	for _, part in ipairs(shipParts(slab)) do
		local y = part.Position.Y + part.Size.Y / 2
		if y > top.Y then
			top = Vector3.new(slab.Position.X, y, slab.Position.Z)
		end
	end
	return top
end

local function applyFlag(slab: BasePart)
	local old = slab:FindFirstChild(FLAG_NAME)
	if old then
		old:Destroy()
	end
	local item = itemFor("Flag")
	if not item then
		return
	end
	local model = Instance.new("Model")
	model.Name = FLAG_NAME
	local top = hullTop(slab)
	local pole = newPart("Pole", Vector3.new(Data.FlagPoleThickness, Data.FlagPoleHeight, Data.FlagPoleThickness), CFrame.new(top + Vector3.new(0, Data.FlagPoleHeight / 2, 0)), Theme.Colors.White, model)
	local clothColor = colorOf(item.color, Theme.Colors.White)
	local clothAt = top + Vector3.new(Data.FlagWidth / 2 + Data.FlagPoleThickness / 2, Data.FlagPoleHeight - Data.FlagHeight / 2, 0)
	local cloth = newPart("Cloth", Vector3.new(Data.FlagWidth, Data.FlagHeight, Data.FlagPoleThickness), CFrame.new(clothAt), clothColor, model)
	-- the style's symbol: small cells proud of both faces of the cloth (data/Wardrobe FlagPatterns); "o" is the second colour (white when none)
	local rows = if item.style then Data.FlagPatterns[item.style] else nil
	if rows then
		local second = colorOf(item.color2, Theme.Colors.White)
		local cellW, cellH = Data.FlagWidth / Data.FlagCols, Data.FlagHeight / #rows
		for r, row in ipairs(rows) do
			for c = 1, #row do
				local mark = row:sub(c, c)
				if mark ~= "." then
					local color = if mark == "o" then second elseif mark == "k" then colorOf(Data.FlagInk, Theme.Colors.Black) else Theme.Colors.White
					local at = clothAt + Vector3.new((c - (Data.FlagCols + 1) / 2) * cellW, ((#rows + 1) / 2 - r) * cellH, 0)
					for _, face in ipairs({ 1, -1 }) do
						newPart("Symbol", Vector3.new(cellW, cellH, Data.FlagSymbolDepth), CFrame.new(at + Vector3.new(0, 0, face * (Data.FlagPoleThickness + Data.FlagSymbolDepth) / 2)), color, model)
					end
				end
			end
		end
	end
	pole.Name = "Pole"
	cloth.Name = "Cloth"
	model.Parent = slab
end

-- The hull's box in world space: its parts' extents, or Data.HullFallback standing on the slab when it has none yet. Returns the centre of its
-- camp-facing (+Z) side at the base height, and its height.
local function hullFace(slab: BasePart): (Vector3, number)
	local minY, maxY, maxZ, sumX, n = math.huge, -math.huge, -math.huge, 0, 0
	for _, part in ipairs(hullParts(slab)) do
		local half = part.Size / 2
		minY = math.min(minY, part.Position.Y - half.Y)
		maxY = math.max(maxY, part.Position.Y + half.Y)
		maxZ = math.max(maxZ, part.Position.Z + half.Z)
		sumX += part.Position.X
		n += 1
	end
	if n == 0 then
		local fallback = Data.HullFallback
		local bottom = slab.Position.Y + slab.Size.Y / 2
		return Vector3.new(slab.Position.X, bottom, slab.Position.Z + fallback.z / 2), fallback.y
	end
	return Vector3.new(sumX / n, minY, maxZ), maxY - minY
end

local function clearFolder(slab: BasePart, name: string)
	local old = slab:FindFirstChild(name)
	while old do
		old:Destroy()
		old = slab:FindFirstChild(name)
	end
end

-- The places a side drawing goes: on each long (X) side of the body, along its length at `along` (a share of its depth from the centre) and
-- `heightShare` of its height up, each with the outward normal and the direction a column steps (so the picture reads the right way round
-- from both sides). Before a body is built: the slab's +Z side as one place.
type Side = { centre: Vector3, normal: Vector3, across: Vector3, height: number }
local function sidePlaces(slab: BasePart, along: number, heightShare: number, gap: number): { Side }
	local body = bodyPart()
	if body then
		local half = body.Size / 2
		local y = body.Position.Y - half.Y + body.Size.Y * heightShare
		local z = body.Position.Z + body.Size.Z * along
		local out: { Side } = {}
		for _, sign in ipairs({ 1, -1 }) do
			table.insert(out, {
				centre = Vector3.new(body.Position.X + sign * (half.X + gap), y, z),
				normal = Vector3.new(sign, 0, 0),
				across = Vector3.new(0, 0, -sign),
				height = body.Size.Y,
			})
		end
		return out
	end
	local face, height = hullFace(slab)
	return { { centre = face + Vector3.new(0, height * heightShare, gap), normal = Vector3.new(0, 0, 1), across = Vector3.new(1, 0, 0), height = height } }
end

-- A flat plate of `w` by `h` studs, `depth` thick, facing `normal`, its width along `across`.
local function plateSize(normal: Vector3, w: number, h: number, depth: number): Vector3
	return if math.abs(normal.X) > 0.5 then Vector3.new(depth, h, w) else Vector3.new(w, h, depth)
end

local function applyDecal(slab: BasePart)
	clearFolder(slab, EMBLEM_NAME)
	local item = itemFor("Decal")
	local rows = if item and item.style then Data.EmblemPatterns[item.style] else nil
	if not item or not rows then
		return
	end
	local first = colorOf(item.color, Theme.Colors.White)
	local second = colorOf(item.color2, first)
	local model = Instance.new("Model")
	model.Name = EMBLEM_NAME
	local width = #rows[1]
	for _, side in ipairs(sidePlaces(slab, Data.EmblemAlong, Data.EmblemHeightShare, Data.EmblemGap + Data.EmblemDepth / 2)) do
		local cell = math.min(Data.EmblemCell, side.height * Data.EmblemFill / #rows)
		for r, row in ipairs(rows) do
			for c = 1, #row do
				local mark = row:sub(c, c)
				if mark ~= "." then
					local offset = side.across * ((c - (width + 1) / 2) * cell) + Vector3.new(0, ((#rows + 1) / 2 - r) * cell, 0)
					newPart("Pixel", plateSize(side.normal, cell, cell, Data.EmblemDepth), CFrame.new(side.centre + offset), if mark == "o" then second else first, model)
				end
			end
		end
	end
	model.Parent = slab
end

local function restoreWindowTint(slab: BasePart)
	for _, descendant in ipairs(slab:GetDescendants()) do
		if descendant:IsA("BasePart") then
			local color, material = descendant:GetAttribute(WINDOW_COLOR_ATTRIBUTE), descendant:GetAttribute(WINDOW_MATERIAL_ATTRIBUTE)
			if typeof(color) == "Color3" then
				descendant.Color = color
				descendant:SetAttribute(WINDOW_COLOR_ATTRIBUTE, nil)
			end
			if typeof(material) == "EnumItem" then
				descendant.Material = material :: Enum.Material
				descendant:SetAttribute(WINDOW_MATERIAL_ATTRIBUTE, nil)
			end
		end
	end
end

local function applyWindows(slab: BasePart)
	clearFolder(slab, WINDOW_NAME)
	restoreWindowTint(slab)
	local item = itemFor("WindowLight")
	if not item then
		return
	end
	local glow = colorOf(item.color, Theme.Colors.White)
	for _, part in ipairs(shipParts(slab)) do
		if part.Name:lower():find(Data.WindowNameMatch, 1, true) then
			part:SetAttribute(WINDOW_COLOR_ATTRIBUTE, part.Color)
			part:SetAttribute(WINDOW_MATERIAL_ATTRIBUTE, part.Material)
			part.Color = glow
			part.Material = Enum.Material.Neon
		end
	end
	local model = Instance.new("Model")
	model.Name = WINDOW_NAME
	local count = Data.WindowCount
	local lamp: Part? = nil
	for _, side in ipairs(sidePlaces(slab, Data.WindowAlong, Data.WindowHeightShare, Data.WindowGap + Data.WindowSize.z / 2)) do
		for index = 1, count do
			local at = side.centre + side.across * ((index - (count + 1) / 2) * Data.WindowSpacing)
			local pane = newPart("Pane", plateSize(side.normal, Data.WindowSize.x, Data.WindowSize.y, Data.WindowSize.z), CFrame.new(at), glow, model)
			pane.Material = Enum.Material.Neon
			lamp = lamp or pane
		end
	end
	if lamp then
		local light = Instance.new("PointLight")
		light.Color = glow
		light.Range = Data.WindowLightRange
		light.Brightness = Data.WindowLightBrightness
		light.Parent = lamp
	end
	model.Parent = slab
end

-- Pose ---------------------------------------------------------------------------------------------------

local function stopPose()
	local connection = poseConnection
	if connection then
		connection:Disconnect()
		poseConnection = nil
	end
	for part, base in pairs(poseBase) do
		if part.Parent then
			part.CFrame = base
		end
	end
	poseBase = {}
end

local function startPose(slab: BasePart)
	stopPose()
	local item = itemFor("Pose")
	local motion = if item and item.style then Data.PoseMotion[item.style] else nil
	if not motion then
		return
	end
	-- the whole ship moves as one: the slab's hull and drawn parts and every built module (the slab itself stays, it is the landing pad)
	for _, descendant in ipairs(slab:GetDescendants()) do
		if descendant:IsA("BasePart") then
			poseBase[descendant] = descendant.CFrame
		end
	end
	for _, part in ipairs(moduleParts()) do
		poseBase[part] = part.CFrame
	end
	local pivot = Vector3.new(slab.Position.X, slab.Position.Y + slab.Size.Y / 2, slab.Position.Z)
	local started = os.clock()
	local function place()
		local t = os.clock() - started
		local roll = math.rad(motion.tiltZ + motion.sway * math.sin(t * math.pi * 2 * motion.swayHz))
		local lift = motion.hover + motion.bob * math.sin(t * math.pi * 2 * motion.bobHz)
		local move = CFrame.new(0, lift, 0) * CFrame.new(pivot) * CFrame.Angles(math.rad(motion.tiltX), 0, roll) * CFrame.new(-pivot)
		for part, base in pairs(poseBase) do
			if part.Parent then
				part.CFrame = move * base
			end
		end
	end
	place()
	if motion.swayHz > 0 or motion.bobHz > 0 then
		poseConnection = RunService.Heartbeat:Connect(function()
			if not slab.Parent then
				stopPose()
				return
			end
			place()
		end)
	end
end

-- Draws the equipped Paint, Decal, Flag, WindowLight and Pose on the landing slab. Call after the ship is built and after any change while it is landed.
function WardrobeFx.ApplyShip(slab: BasePart?)
	if not slab or not slab.Parent or launching then
		return
	end
	stopPose() -- the parts are measured and drawn from their rest CFrames, then posed again
	applyPaint(slab)
	applyDecal(slab)
	applyFlag(slab)
	applyWindows(slab)
	startPose(slab)
end

-- The lift begins: the equipped Trail follows the slab and the equipped Fanfare bursts from it.
function WardrobeFx.StartLaunch(slab: BasePart?)
	if not slab or not slab.Parent then
		return
	end
	-- StopLaunch clears a leftover trail and burst, and also forgets the camera wait: keep that across the call. LaunchSequence
	-- has already said ExpectCamera for THIS launch (R11: without this the fanfare fired at lift-off, behind the player's
	-- avatar, in every real launch; the R10 check on test rigs never went through LaunchSequence and missed it).
	local waiting = not cameraReady
	WardrobeFx.StopLaunch(slab)
	cameraReady = not waiting
	launching = true
	stopPose() -- the hull rests at its base CFrames before the lift records them
	local trailItem = itemFor("Trail")
	local fanfareItem = itemFor("Fanfare")
	if not trailItem and not fanfareItem then
		return
	end
	local holder = Instance.new("Folder")
	holder.Name = TRAIL_NAME
	holder.Parent = slab
	local half = slab.Size.Y / 2
	if trailItem then
		local style = if trailItem.style then Data.TrailStyles[trailItem.style] else nil
		local widthScale = if style then style.widthScale else 1
		local first = colorOf(trailItem.color, Theme.Colors.White)
		local second = colorOf(trailItem.color2, first)
		local a0 = Instance.new("Attachment")
		a0.Name = "TrailA0"
		a0.Position = Vector3.new(-Data.TrailWidth * widthScale / 2, -half, 0)
		a0.Parent = slab
		local a1 = Instance.new("Attachment")
		a1.Name = "TrailA1"
		a1.Position = Vector3.new(Data.TrailWidth * widthScale / 2, -half, 0)
		a1.Parent = slab
		local trail = Instance.new("Trail")
		trail.Attachment0 = a0
		trail.Attachment1 = a1
		trail.Lifetime = Data.TrailLifetime
		trail.LightEmission = (if style then style.lightEmission else 1) * Data.TrailLightScale
		if style and style.stops then
			local points: { ColorSequenceKeypoint } = {}
			for index, hex in ipairs(style.stops) do
				table.insert(points, ColorSequenceKeypoint.new((index - 1) / (#style.stops - 1), colorOf(hex, first)))
			end
			trail.Color = ColorSequence.new(points)
		else
			trail.Color = ColorSequence.new(first, second)
		end
		-- R11 (real launches in Studio): the ribbon faces the camera, so it never shows its edge and one ribbon is enough (R10's
		-- second, crossed ribbon doubled the glow); it is drawn unlit at its own colours, day or night (LightInfluence 0), stays
		-- solid for the first TrailSolidShare of its length, then fades, and narrows to TrailTailWidth of its width at the tail.
		trail.FaceCamera = true
		trail.LightInfluence = 0
		trail.Brightness = Data.TrailBrightness
		trail.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, Data.TrailHeadTransparency),
			NumberSequenceKeypoint.new(Data.TrailSolidShare, Data.TrailHeadTransparency),
			NumberSequenceKeypoint.new(1, 1),
		})
		trail.WidthScale = NumberSequence.new(1, Data.TrailTailWidth)
		trail.Parent = holder
		if style and style.rate > 0 then
			-- the sparks the style sheds behind the ship (rising embers, falling frost, bubbles, glitter)
			local sparks = Instance.new("ParticleEmitter")
			sparks.Name = "TrailSparks"
			sparks.Rate = style.rate
			sparks.Lifetime = NumberRange.new(style.life * Data.BurstShortShare, style.life)
			sparks.Speed = NumberRange.new(style.speed * Data.BurstShortShare, style.speed)
			sparks.SpreadAngle = Vector2.new(style.spread, style.spread)
			sparks.Acceleration = Vector3.new(0, style.accelY, 0)
			sparks.Size = NumberSequence.new(style.size * Data.TrailSparkSizeScale, 0)
			sparks.LightEmission = style.lightEmission
			sparks.Color = ColorSequence.new(first, second)
			local under = Instance.new("Attachment")
			under.Name = "TrailSparkAt"
			under.Position = Vector3.new(0, -half, 0)
			under.Parent = slab
			sparks.Parent = under
		end
	end
	if fanfareItem then
		local style = if fanfareItem.style then Data.FanfareStyles[fanfareItem.style] else nil
		local first = colorOf(fanfareItem.color, Theme.Colors.White)
		local second = colorOf(fanfareItem.color2, first)
		local emitter = Instance.new("ParticleEmitter")
		emitter.Rate = 0
		local life = if style then style.life else Data.BurstLifetime
		emitter.Lifetime = NumberRange.new(life * Data.BurstShortShare, life)
		-- R11 (real launches in Studio): from the launch camera a single burst of small fast particles spread over 70 studs and
		-- could not be seen. The cloud now stays near the ship (BurstSpeedScale), each particle swells to its full size and
		-- holds it before shrinking (BurstGrowShare, BurstHoldShare), it is drawn unlit at its own colours, and the burst
		-- repeats BurstWaves times, BurstWaveGapSeconds apart, following the rising ship.
		local speedMin = (if style then style.speedMin else Data.BurstSpeedMin) * Data.BurstSpeedScale
		local speedMax = (if style then style.speedMax else Data.BurstSpeedMax) * Data.BurstSpeedScale
		emitter.Speed = NumberRange.new(speedMin, speedMax)
		local spread = if style then style.spread else Data.BurstSpread
		emitter.SpreadAngle = Vector2.new(spread, spread)
		local full = (if style then style.size else Data.BurstSize) * Data.BurstSizeScale
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, full * Data.BurstBirthShare),
			NumberSequenceKeypoint.new(Data.BurstGrowShare, full),
			NumberSequenceKeypoint.new(Data.BurstHoldShare, full),
			NumberSequenceKeypoint.new(1, 0),
		})
		-- R12 (real launches in Studio): the cloud was left at the pad while the launch camera followed the ship up, so Streamers,
		-- Golden Rain and Star Burst were out of frame or a blob at the bottom edge. The particles now travel with the ship.
		emitter.LockedToPart = Data.BurstLockedToShip
		emitter.LightInfluence = 0
		emitter.Brightness = Data.BurstBrightness
		emitter.ZOffset = Data.BurstZOffset
		emitter.Acceleration = Vector3.new(0, if style then style.accelY else 0, 0)
		emitter.RotSpeed = NumberRange.new(0, if style then style.spin else 0)
		emitter.LightEmission = Data.BurstLightEmission
		emitter.Color = ColorSequence.new(first, second)
		local at = Instance.new("Attachment")
		at.Name = "BurstAt"
		at.Position = Vector3.new(0, half, 0)
		at.Parent = slab
		emitter.Parent = at
		local count = if style then style.count else Data.BurstCount
		local function burst()
			if pendingBurst ~= burst then
				return -- already fired, or a newer launch replaced it
			end
			pendingBurst = nil
			for wave = 1, Data.BurstWaves do
				task.delay((wave - 1) * Data.BurstWaveGapSeconds, function()
					if emitter.Parent and at.Parent then -- StopLaunch may have cleared it (a short or cancelled lift)
						emitter:Emit(count)
					end
				end)
			end
		end
		pendingBurst = burst
		if cameraReady then
			burst()
		else
			task.delay(Data.BurstFallbackSeconds, burst) -- the camera never reported in: fire anyway
		end
	end
end

-- The ship is back (or no ship): remove the trail, its attachments and the burst.
-- LaunchSequence calls this before the launch camera starts: the next StartLaunch holds its fanfare until CameraReady
-- (or the fallback timer).
function WardrobeFx.ExpectCamera()
	cameraReady = false
end

-- The launch camera is in place (CameraDirector.FollowShip's onSettled): fire a held fanfare now, or let the next
-- StartLaunch fire at once.
function WardrobeFx.CameraReady()
	cameraReady = true
	local burst = pendingBurst
	if burst then
		burst()
	end
end

function WardrobeFx.StopLaunch(slab: BasePart?)
	pendingBurst = nil
	cameraReady = true
	if not slab then
		return
	end
	for _, name in ipairs({ TRAIL_NAME, "TrailA0", "TrailA1", "TrailB0", "TrailB1", "TrailSparkAt", "BurstAt" }) do
		local found = slab:FindFirstChild(name)
		while found do
			found:Destroy()
			found = slab:FindFirstChild(name)
		end
	end
end

-- The ship is back on its rest frames (CampRenderer.ResetShip calls this after it restores them): the equipped Pose starts again.
function WardrobeFx.ResumePose(slab: BasePart?)
	launching = false
	if slab and slab.Parent then
		startPose(slab)
	end
end

return WardrobeFx
