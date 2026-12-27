--!strict
-- StarterPlayerScripts.Client.World.WildBehavior: the wild aliens' behaviour layer (Round 18, behind data/Flags.Round18; owner
-- feedback O16, directive C1 to C4). Grounds every wild alien on the ground found under it, gives it a locomotion that fits its
-- anatomy (hop, trot, scuttle, deliberate hover, walk), and gives Moop a personality (peek with "!" ticks, head tilt, joy hop).
-- Visual only: the server part stays where the server put it, every offset stays within data/Behavior.MaxDriftStuds of it, and the
-- layer eases to nothing inside catch range or when SetEncounter is called, so the catch target is steady and reachable.
-- WildRenderer calls Register on a spawn, Unregister on a despawn and Pose per record per frame (the maths is Shared/BehaviorMath,
-- the numbers data/Behavior). Flag off: nothing is registered and Pose answers nil.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Props = require(Shared:WaitForChild("Props"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local Behavior = require(Shared:WaitForChild("data"):WaitForChild("Behavior"))
local Species = require(Shared:WaitForChild("data"):WaitForChild("Species"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local BehaviorMath = require(Shared:WaitForChild("BehaviorMath"))
local GroundMath = require(Shared:WaitForChild("GroundMath")) -- Round 19A
local HabitatMath = require(Shared:WaitForChild("HabitatMath")) -- Round 19B: the soft home radius
local HabitatData = require(Shared:WaitForChild("data"):WaitForChild("HabitatSpawns"))
local Tiers = require(Shared:WaitForChild("data"):WaitForChild("Tiers"))
local MoopCurious = require(Shared:WaitForChild("data"):WaitForChild("MoopCurious")) -- Round 19C: the curious approach and grounded idle
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))
local WorldGrid = require(Shared:WaitForChild("WorldGrid")) -- Round 19A: the column floor under a creature, and the water over it
local Place = require(Shared:WaitForChild("Place"))

local WildBehavior = {}

type Entry = {
	species: string,
	kind: string,
	phase: number,
	rest: number?,
	personality: boolean,
	groundY: number?,
	fallbackY: number,
	nextGround: number,
	weight: number,
	lastAt: number,
	nextAt: number,
	peekAt: number, -- os.clock() the peek began, or -math.huge
	lastPeek: number,
	ticked: boolean,
	joyAt: number,
	nextJoy: number,
	pose: BehaviorMath.Pose,
	offset: Vector3,
	rot: CFrame,
	shadow: Part?,
	chaseAt: number,
	tilt: number,
	-- Round 19A (Flags.Round19A): grounded motion, shadows and rarity cues
	r19: boolean,
	seed: number,
	style: Behavior.GroundStyle?,
	hover: Behavior.HoverRow?,
	cursor: GroundMath.Cursor,
	gpose: GroundMath.Pose,
	footDelta: number, -- studs the lowest visible part sits above the model pivot (an invisible part below it is ignored)
	width: number, -- the body's footprint in studs
	tier: string,
	cues: boolean, -- rarity cues apply (not a reserved or trainee alien)
	revealed: boolean, -- an Uncommon that has popped up
	popAt: number,
	back: number, -- 0..1 how far a skittish Rare has backed off
	backX: number,
	backZ: number,
	trail: { Part }?,
	shaft: Part?,
	cueOff: boolean,
	shown: boolean, -- false while the renderer hides the alien (a blizzard, an arrival veil): its shadow goes with it
	-- Round 19A ground rules (data/Behavior grounded.ground)
	seat: number, -- studs the resting body is lowered into the grass (grounded.seat)
	bodyHeight: number,
	groundTarget: number, -- the ground the smoothed groundY is heading for
	groundOk: boolean, -- false until a ray found the ground under the middle (a far spawn the world has not loaded yet)
	moving: boolean, -- the style walks (re-grounds as it goes)
	gaitX: number, -- the gait offset (without the nudge) of the last frame: where the ground is read from
	gaitZ: number,
	nudgeX: number, -- the rest nudge away from a step it straddles, eased
	nudgeZ: number,
	nudgeTX: number,
	nudgeTZ: number,
	gridOffset: number, -- world Y of grid height 0 (the server's floor minus the grid's surface at the spawn)
	floorGrid: boolean,
	-- Round 19C (Flags.Round19C, data/MoopCurious): the curious approach of a wild Moop, cosmetic only
	model: Model?,
	curious: number, -- 0..1, eased
	noticed: boolean, -- inside the notice radius (with hysteresis)
	lastNotice: number,
	hopAt: number,
	curiousSent: number, -- the CuriousShare last written to the model
}

local gridCache: WorldGrid.Grid? = nil
local gridTried = false
local function worldGrid(): WorldGrid.Grid?
	if not gridTried then
		gridTried = true
		local ok, grid = pcall(function(): WorldGrid.Grid?
			return WorldGrid.For(Place.WorldId())
		end)
		if ok then
			gridCache = grid
		end
	end
	return gridCache
end

local entries: { [Instance]: Entry } = {}
local encounter: Instance? = nil
local scratch = BehaviorMath.NewPose()
local rng = Random.new()

-- the player's stillness, sampled by one global tracker
local lastRoot: Vector3? = nil
local lastRootAt = 0
local stillSince = os.clock()

local function reduced(): boolean
	return Prefs.ReducedMotion()
end

local function rayParams(): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	local ignore: { Instance } = {}
	local visual = Workspace:FindFirstChild("ClientWild")
	if visual then
		table.insert(ignore, visual)
	end
	local world = Workspace:FindFirstChild("World")
	local wild = world and world:FindFirstChild("Wild")
	if wild then
		table.insert(ignore, wild)
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	local fx = Workspace:FindFirstChild("Effects")
	if fx then
		table.insert(ignore, fx)
	end
	params.FilterDescendantsInstances = ignore
	return params
end

-- The ground under (x, z): a ray from above the server floor, trusted only when it lands near the server's own floor (a roof or a
-- prop on the way is not the ground). Falls back to the server floor.
local function findGround(entry: Entry, position: Vector3): number
	local origin = Vector3.new(position.X, entry.fallbackY + Behavior.GroundTrustStuds + 6, position.Z)
	local hit = Workspace:Raycast(origin, Vector3.new(0, -(Behavior.GroundTrustStuds * 2 + 12), 0), rayParams())
	if hit and math.abs(hit.Position.Y - entry.fallbackY) <= Behavior.GroundTrustStuds then
		return hit.Position.Y
	end
	return entry.fallbackY
end

local RAY_X = { 0, 1, -1, 0, 0 } -- the middle, then four edges (times the body's reach)
local RAY_Z = { 0, 0, 0, 1, -1 }

-- Round 19A: the ground a creature stands on at flat point (x, z) (data/Behavior grounded.ground; maths Shared/GroundMath). Five rays, the
-- middle and four edges; it stands on its own column unless the body mostly overlaps a higher step (GroundMath.Stand), then on that one,
-- else it nudges to the side with room. Never below the grid's floor for its column (a ray through a den roof gap or off a ledge).
-- Water too deep for the body: the nearest bank within the drift limit, else the body breaks the surface. Returns the ground, the nudge
-- (flat) and whether the middle ray found it.
local function sampleGround19(entry: Entry, x: number, z: number): (number, number, number, boolean)
	local rules = Behavior.grounded.ground
	local params = rayParams()
	local reach = entry.width * 0.3
	local ys: { number } = {}
	local xs: { number } = {}
	local zs: { number } = {}
	local ok = false
	for i = 1, 5 do
		local ox, oz = RAY_X[i] * reach, RAY_Z[i] * reach
		local origin = Vector3.new(x + ox, entry.fallbackY + Behavior.GroundTrustStuds + 6, z + oz)
		local hit = Workspace:Raycast(origin, Vector3.new(0, -(Behavior.GroundTrustStuds * 2 + 12), 0), params)
		if hit and math.abs(hit.Position.Y - entry.fallbackY) <= Behavior.GroundTrustStuds then
			table.insert(ys, hit.Position.Y)
			table.insert(xs, ox)
			table.insert(zs, oz)
			if i == 1 then
				ok = true
			end
		elseif i == 1 then
			table.insert(ys, entry.fallbackY)
			table.insert(xs, 0)
			table.insert(zs, 0)
		end
	end
	local y, nx, nz = GroundMath.Stand(ys, xs, zs, rules.straddleTol, rules.highMajority, rules.nudgeStuds)
	local grid = worldGrid()
	if grid and entry.floorGrid then
		local c = WorldGrid.Index(grid, x, z)
		local bed = grid.heights[c] + entry.gridOffset
		y = math.max(y, bed - rules.floorSlackStuds)
		local water = grid.water[c]
		if water and water + entry.gridOffset > bed and GroundMath.TooDeep(water + entry.gridOffset - bed, entry.bodyHeight, rules.waterDepthShare) then
			local found = false
			for _, r in ipairs({ 0.5, 1, Behavior.MaxDriftStuds }) do
				for k = 0, 7 do
					local a = k * math.pi / 4
					local c2 = WorldGrid.Index(grid, x + math.cos(a) * r, z + math.sin(a) * r)
					local w2 = grid.water[c2]
					local bed2 = grid.heights[c2] + entry.gridOffset
					if not w2 or not GroundMath.TooDeep(w2 + entry.gridOffset - bed2, entry.bodyHeight, rules.waterDepthShare) then
						nx, nz, y, found = math.cos(a) * r, math.sin(a) * r, bed2, true
						break
					end
				end
				if found then
					break
				end
			end
			if not found then
				nx, nz = 0, 0
				y = GroundMath.SurfaceStand(bed, water + entry.gridOffset, entry.bodyHeight, rules.waterDepthShare)
			end
		end
	end
	return y, nx, nz, ok
end

-- A soft shadow disc on the ground under a hover type, so the hover reads as intended.
local function makeShadow(name: string?): Part
	local disc = Instance.new("Part")
	disc.Name = name or "HoverShadow"
	disc.Shape = Enum.PartType.Cylinder
	disc.Anchored = true
	disc.CanCollide = false
	disc.CanQuery = false
	disc.CanTouch = false
	disc.CastShadow = false
	disc.Material = Enum.Material.SmoothPlastic
	disc.Color = Props.Colour("000000")
	disc.Transparency = Behavior.hoverShadow.transparency
	disc.Size = Vector3.new(0.05, Behavior.hoverShadow.studs, Behavior.hoverShadow.studs)
	return disc
end

local function makeTicks(model: Instance?, part: Instance, topStuds: number)
	local host = (if model and model:IsA("Model") then model.PrimaryPart else nil) or (if part:IsA("BasePart") then part else nil)
	if not host then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "PeekTicks"
	gui.Size = UDim2.fromScale(1.6, 1.2)
	gui.StudsOffsetWorldSpace = Vector3.new(0, topStuds + Behavior.peek.tickLiftStuds, 0)
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.Adornee = host
	local angles = { -38, 0, 38 }
	local xs = { 0.28, 0.5, 0.72 }
	for i = 1, 3 do
		local tick = Instance.new("Frame")
		tick.AnchorPoint = Vector2.new(0.5, 0.5)
		tick.Position = UDim2.fromScale(xs[i], if i == 2 then 0.4 else 0.55)
		tick.Size = UDim2.fromScale(0.07, 0.4)
		tick.Rotation = angles[i]
		tick.BackgroundColor3 = Props.Colour("FFFFFF")
		tick.BorderSizePixel = 0
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = tick
		local stroke = Instance.new("UIStroke")
		stroke.Color = Props.Colour("283C1E")
		stroke.Thickness = 1.5
		stroke.Parent = tick
		tick.Parent = gui
	end
	gui.Parent = host
	task.delay(Behavior.peek.tickSeconds, function()
		gui:Destroy()
	end)
end

-- Lowest visible point of a model above its pivot: parts the player cannot see (a transparent hit box, an effect carrier) do not count, so
-- a model whose bounding box reaches below its visible feet is lowered onto the ground, not left hanging.
local function footDeltaOf(model: Model, pivotY: number): number
	local lowest = math.huge
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d.Transparency < Behavior.grounded.visibleBelow then
			local cf, h = d.CFrame, d.Size / 2
			local extentY = math.abs(cf.RightVector.Y) * h.X + math.abs(cf.UpVector.Y) * h.Y + math.abs(cf.LookVector.Y) * h.Z
			lowest = math.min(lowest, cf.Position.Y - extentY)
		end
	end
	if lowest == math.huge then
		return 0
	end
	local delta = lowest - pivotY
	return if delta > Behavior.grounded.footTolerance then math.min(delta, Behavior.MaxDriftStuds) else 0
end

local function tierColor(tier: string): Color3
	local row = Tiers.Tiers[tier]
	return Props.Colour(if row then row.color else "FFFFFF")
end

-- A vertical light shaft over an Epic or rarer alien's spot: a slow glow column seen from far, with a few sparkles rising in it.
local function makeShaft(entry: Entry, position: Vector3, groundY: number)
	local cfg = Behavior.rarity.Epic
	local shaft = Instance.new("Part")
	shaft.Name = "RarityShaft"
	shaft.Shape = Enum.PartType.Cylinder
	shaft.Anchored = true
	shaft.CanCollide = false
	shaft.CanQuery = false
	shaft.CanTouch = false
	shaft.CastShadow = false
	shaft.Material = Enum.Material.Neon
	shaft.Color = tierColor(entry.tier)
	shaft.Transparency = cfg.transparency
	shaft.Size = Vector3.new(cfg.heightStuds, cfg.radiusStuds * 2, cfg.radiusStuds * 2)
	shaft.CFrame = CFrame.new(position.X, groundY + cfg.heightStuds / 2, position.Z) * CFrame.Angles(0, 0, math.pi / 2)
	local sparkle = Instance.new("ParticleEmitter")
	sparkle.Name = "Sparkle"
	sparkle.Color = ColorSequence.new(tierColor(entry.tier))
	sparkle.LightEmission = 1
	sparkle.Rate = cfg.sparkleRate
	sparkle.Lifetime = NumberRange.new(2.5, 3.5)
	sparkle.Speed = NumberRange.new(3, 5)
	sparkle.Size = NumberSequence.new(0.5)
	sparkle.EmissionDirection = Enum.NormalId.Right -- the cylinder's axis is its X: up once stood on its end
	sparkle.Enabled = not reduced()
	sparkle.Parent = shaft
	shaft.Parent = Workspace:FindFirstChild("ClientWild")
	entry.shaft = shaft
end

-- A short trail of glowing prints from the camp side toward a Rare's spot, lying on the ground.
local function makeTrail(entry: Entry, position: Vector3, params: RaycastParams)
	local cfg = Behavior.rarity.Rare
	local toCamp = Vector3.new(-position.X, 0, -position.Z)
	if toCamp.Magnitude < 1 then
		toCamp = Vector3.new(0, 0, 1)
	end
	local dir = toCamp.Unit
	local side = Vector3.new(-dir.Z, 0, dir.X)
	local parts: { Part } = {}
	for i = 1, cfg.trailCount do
		local along = cfg.trailStartStuds + (i - 1) * cfg.trailSpacing
		local lateral = (if i % 2 == 0 then 1 else -1) * cfg.trailSide
		local at = position + dir * along + side * lateral
		local hit = Workspace:Raycast(Vector3.new(at.X, entry.fallbackY + Behavior.GroundTrustStuds + 6, at.Z), Vector3.new(0, -(Behavior.GroundTrustStuds * 2 + 12), 0), params)
		local y = if hit and math.abs(hit.Position.Y - entry.fallbackY) <= Behavior.GroundTrustStuds then hit.Position.Y else entry.groundY or entry.fallbackY
		local print_ = Instance.new("Part")
		print_.Name = "RareClue"
		print_.Anchored = true
		print_.CanCollide = false
		print_.CanQuery = false
		print_.CanTouch = false
		print_.CastShadow = false
		print_.Material = Enum.Material.Neon
		print_.Color = tierColor(entry.tier)
		print_.Transparency = cfg.trailTransparency + 0.4 * (i - 1) / cfg.trailCount -- fainter the farther from the alien
		print_.Size = Vector3.new(cfg.trailSizeStuds, 0.06, cfg.trailSizeStuds * 1.4)
		print_.CFrame = CFrame.lookAt(Vector3.new(at.X, y + 0.05, at.Z), Vector3.new(at.X, y + 0.05, at.Z) - dir)
		print_.Parent = Workspace:FindFirstChild("ClientWild")
		table.insert(parts, print_)
	end
	entry.trail = parts
end

-- The contact shadow: a soft disc on the ground under every creature, sized to its body, there from registration (a far alien has one
-- too, static). `lift` is the studs the body is off the ground now (it shrinks the disc a little at the top of a hop).
local function updateShadow(entry: Entry, part: Instance, x: number, z: number, groundY: number, lift: number)
	local g = Behavior.grounded
	local disc: Part = entry.shadow or makeShadow("ContactShadow")
	if not entry.shadow then
		entry.shadow = disc
		disc.Parent = if entry.shown then Workspace:FindFirstChild("ClientWild") else nil
		local fade = g.contact.biomeFade[tostring(part:GetAttribute("Biome"))] or 1
		disc.Transparency = 1 - (1 - (if entry.hover then Behavior.hoverShadow.transparency else g.contact.transparency)) * fade
	end
	local studs = if entry.hover
		then math.max(entry.hover.shadow, entry.width)
		else math.clamp(entry.width * g.contact.bodyShare, g.contact.minStuds, math.max(g.contact.maxStuds, entry.width * g.contact.minBodyShare))
	if not entry.hover and entry.style and entry.style.amp > 0 then
		studs *= 1 - g.contact.liftShrink * math.min(1, math.max(0, lift) / entry.style.amp)
	end
	disc.Size = Vector3.new(g.contact.thicknessStuds, studs, studs)
	disc.CFrame = CFrame.new(x, groundY + g.contact.groundLiftStuds, z) * CFrame.Angles(0, 0, math.pi / 2)
end

-- Round 19A set-up of one entry: its style, its seed from the SpawnId, the model's visible foot and footprint, and the rarity cues.
local function setupGrounded(entry: Entry, part: Instance, model: Model?, modelBase: CFrame)
	entry.r19 = true
	entry.seed = GroundMath.SeedOf(tostring(part:GetAttribute("SpawnId") or part.Name))
	local tier = part:GetAttribute("Tier")
	entry.tier = if type(tier) == "string" then tier else "Common"
	if entry.kind == "hover" then
		local row: Behavior.HoverRow = GroundMath.HoverOf(entry.species) or {
			rest = Behavior.styles.hover.rest,
			amp = Behavior.styles.hover.amp,
			period = Behavior.styles.hover.period,
			flutter = 1,
			flutterHz = 4,
			shadow = Behavior.hoverShadow.studs,
			why = "unreviewed",
		}
		entry.hover = row
		entry.rest = row.rest
	else
		local style = GroundMath.StyleOf(entry.species, entry.kind) or Behavior.grounded.styles.walk
		entry.style = style
		entry.cursor = GroundMath.NewCursor(style, entry.seed, entry.lastAt)
	end
	if model then
		entry.footDelta = footDeltaOf(model, modelBase.Position.Y)
		local size = model:GetExtentsSize()
		entry.width = math.max(size.X, size.Z)
		entry.bodyHeight = size.Y
	end
	entry.seat = if entry.hover then 0 else GroundMath.Seat(entry.species)
	entry.moving = entry.style ~= nil and entry.style.axis ~= "none"
	local grid = worldGrid()
	if grid then
		local x, z = modelBase.Position.X, modelBase.Position.Z
		if WorldGrid.Inside(grid, x, z) then
			entry.gridOffset = entry.fallbackY - WorldGrid.SurfaceAt(grid, x, z)
			entry.floorGrid = true
		end
	end
	entry.cues = part:GetAttribute("ReservedFor") == nil
	entry.revealed = not (entry.cues and entry.tier == "Uncommon")
	if entry.cues and Behavior.rarity.Epic.tiers[entry.tier] then
		makeShaft(entry, modelBase.Position, entry.fallbackY)
	end
	-- Placed on the ground once, at registration (lift 0 on the surface): a record the renderer never poses (beyond the cull distance)
	-- still stands on the ground with its shadow under it. A ground that did not load yet leaves groundOk false and is read again near.
	local y, nx, nz, ok = sampleGround19(entry, modelBase.Position.X, modelBase.Position.Z)
	entry.groundY, entry.groundTarget, entry.groundOk = y, y, ok
	entry.nudgeX, entry.nudgeZ, entry.nudgeTX, entry.nudgeTZ = nx, nz, nx, nz
	entry.nextGround = entry.lastAt + 2
	local standing = if entry.hover then entry.hover.rest else 0
	entry.offset = Vector3.new(nx, y - modelBase.Position.Y - entry.footDelta + standing - entry.seat, nz)
	entry.rot = CFrame.identity
	if model then
		updateShadow(entry, part, modelBase.Position.X + nx, modelBase.Position.Z + nz, y, 0)
	end
end

-- Called when a wild alien is tracked: `modelBase` is the clone's pivot as WildRenderer placed it (server floor plus the old bob's
-- mean), `part` the server part. Does nothing with the flag off.
function WildBehavior.Register(part: Instance, speciesId: string, modelBase: CFrame?, model: Model?)
	if not Flags.Round18 or not modelBase or entries[part] then
		return
	end
	local def = Species.ById[speciesId]
	local kind = BehaviorMath.LocomotionOf(speciesId, if def then def.concept else "")
	local now = os.clock()
	local rest: number? = Behavior.hoverRest[speciesId]
	local entry: Entry = {
		species = speciesId,
		kind = kind,
		phase = rng:NextNumber(0, 10),
		rest = rest,
		personality = Behavior.personality[speciesId] == true,
		groundY = nil,
		fallbackY = modelBase.Position.Y - Config.WildBobStuds, -- the old placement stood feet at floor + the bob amplitude
		nextGround = 0,
		weight = 0,
		lastAt = now,
		nextAt = 0,
		peekAt = -math.huge,
		lastPeek = -math.huge,
		ticked = false,
		joyAt = -math.huge,
		nextJoy = now + rng:NextNumber(Behavior.joy.everyMin, Behavior.joy.everyMax),
		pose = BehaviorMath.NewPose(),
		offset = Vector3.zero,
		rot = CFrame.identity,
		shadow = nil,
		chaseAt = -math.huge,
		tilt = 0,
		r19 = false,
		seed = 0,
		style = nil,
		hover = nil,
		cursor = { index = 0, start = math.huge, lastEnd = 0 },
		gpose = GroundMath.NewPose(),
		footDelta = 0,
		width = 2,
		tier = "Common",
		cues = false,
		revealed = true,
		popAt = -math.huge,
		back = 0,
		backX = 0,
		backZ = 0,
		trail = nil,
		shaft = nil,
		cueOff = false,
		shown = true,
		seat = 0,
		bodyHeight = 2,
		groundTarget = 0,
		groundOk = false,
		moving = false,
		gaitX = 0,
		gaitZ = 0,
		nudgeX = 0,
		nudgeZ = 0,
		nudgeTX = 0,
		nudgeTZ = 0,
		gridOffset = 0,
		floorGrid = false,
		model = model,
		curious = 0,
		noticed = false,
		lastNotice = -math.huge,
		hopAt = -math.huge,
		curiousSent = 0,
	}
	entries[part] = entry
	if Flags.Round19A then
		setupGrounded(entry, part, model, modelBase)
	end
end

-- Round 19A: the offset and rotation of a registered alien standing at rest on the ground (what Register worked out), so the renderer can
-- place a model that it will never pose (beyond the cull distance) on the ground from the first frame. nil with the flag off.
function WildBehavior.Rest(part: Instance): (Vector3?, CFrame?)
	local entry = entries[part]
	if not entry or not entry.r19 then
		return nil, nil
	end
	return entry.offset, entry.rot
end

function WildBehavior.Unregister(part: Instance)
	local entry = entries[part]
	if not entry then
		return
	end
	if entry.shadow then
		entry.shadow:Destroy()
	end
	if entry.shaft then
		entry.shaft:Destroy()
	end
	if entry.trail then
		for _, clue in ipairs(entry.trail) do
			clue:Destroy()
		end
	end
	entries[part] = nil
end

-- The renderer hides or shows an alien (blizzard, arrival veil): its contact shadow follows.
function WildBehavior.SetShown(part: Instance, shown: boolean)
	local entry = entries[part]
	if not entry or entry.shown == shown then
		return
	end
	entry.shown = shown
	if entry.shadow then
		entry.shadow.Parent = if shown then Workspace:FindFirstChild("ClientWild") else nil
	end
end

-- An encounter has started on `part` (or ended, nil): the whole layer eases off at once for that alien and holds off.
function WildBehavior.SetEncounter(part: Instance?)
	encounter = part
end

local function trackPlayer(now: number, at: Vector3?)
	if not at then
		return
	end
	if lastRoot and now > lastRootAt then
		local speed = (at - lastRoot).Magnitude / (now - lastRootAt)
		if speed > Behavior.tilt.stillSpeed then
			stillSince = now
		end
	end
	lastRoot = at
	lastRootAt = now
end

-- Round 19A: the grounded pose of one alien this frame (see data/Behavior grounded and rarity). The ground correction is full weight
-- always; the action, the shimmer and every rarity offset fade with the layer's weight, so a catch target is steady and on the ground.
local function poseGrounded(entry: Entry, part: Instance, modelBase: CFrame, now: number, at: Vector3?, topStuds: number, distance: number, dt: number, groundY: number): (Vector3?, CFrame?)
	local g = Behavior.grounded
	local drift = Behavior.MaxDriftStuds
	local position = modelBase.Position
	local isEncounter = encounter == part
	local frozen = BehaviorMath.Frozen(distance, isEncounter)
	entry.weight = BehaviorMath.Weight(entry.weight, frozen, dt, isEncounter)
	local w = entry.weight
	local rm = reduced()

	-- the ground under a walker is read again as it goes (the ground may be a step lower or higher a stride away), and moves under a
	-- creature by at most one block per stepSeconds (twice as fast while it walks), so a stray ray can never snap it into the ground
	local rules = g.ground
	if entry.moving and now >= entry.nextGround and distance <= Behavior.FarStuds then
		entry.nextGround = now + rules.regroundSeconds
		local y, nx, nz = sampleGround19(entry, position.X + entry.gaitX, position.Z + entry.gaitZ)
		entry.groundTarget, entry.nudgeTX, entry.nudgeTZ = y, nx, nz
	end
	local rate = rules.stepStuds / rules.stepSeconds * (if entry.moving then rules.movingRate else 1)
	entry.groundY = GroundMath.StepToward(groundY, entry.groundTarget, rate * dt)
	groundY = entry.groundY :: number
	local ease = math.min(1, dt / rules.nudgeSeconds)
	entry.nudgeX += (entry.nudgeTX - entry.nudgeX) * ease
	entry.nudgeZ += (entry.nudgeTZ - entry.nudgeZ) * ease

	local gp = entry.gpose
	local standing = 0
	if entry.hover then
		GroundMath.Hover(gp, entry.hover, entry.seed, now)
		standing = entry.hover.rest
		gp.dy -= standing
	elseif entry.style then
		GroundMath.Advance(entry.cursor, entry.style, entry.seed, now)
		GroundMath.Pose(gp, entry.style, entry.cursor, entry.seed, now)
	end
	local dy, side, fwd, pitch, roll, yaw = gp.dy, gp.side, gp.fwd, gp.pitch, gp.roll, gp.yaw
	if rm then
		dy, side, fwd, roll, yaw = 0, 0, 0, 0, 0
		pitch = 0
	end
	-- an Uncommon ducks until the player is close, then pops up
	local hideDy, hidePitch, popLift = 0, 0, 0
	if entry.cues and entry.tier == "Uncommon" then
		local cfg = Behavior.rarity.Uncommon
		if not entry.revealed and (isEncounter or distance <= cfg.popStuds) then
			entry.revealed = true
			entry.popAt = now
		end
		local hf = 1
		if entry.revealed then
			local e = (now - entry.popAt) / cfg.popSeconds
			hf = if rm then 0 else 1 - math.min(1, math.max(0, e))
			if not rm and e >= 0 and e < 1 then
				popLift = cfg.popHop * math.sin(e * math.pi)
			end
		end
		hideDy = -math.min(cfg.sinkStuds, drift, topStuds * cfg.sinkShare) * hf
		hidePitch = -math.rad(cfg.duckPitch) * hf
	end
	-- a Rare is skittish: it backs off a few studs from a player who comes near, within the drift limit, and settles afterwards
	if entry.cues and entry.tier == "Rare" and at then
		local cfg = Behavior.rarity.Rare
		local near = distance <= cfg.skittishStuds and distance > Behavior.FreezeStuds and not rm
		if near then
			local dx, dz = position.X - at.X, position.Z - at.Z
			local len = math.max(1e-3, math.sqrt(dx * dx + dz * dz))
			entry.backX, entry.backZ = dx / len, dz / len
			entry.back = math.min(1, entry.back + dt / cfg.backSeconds)
		else
			entry.back = math.max(0, entry.back - dt / cfg.settleSeconds)
		end
	end
	-- the trail of clues, once the player is within the clue range; gone for the encounter
	if entry.cues and entry.tier == "Rare" and not entry.trail and not isEncounter and not entry.cueOff and distance <= Behavior.rarity.Rare.clueStuds then
		makeTrail(entry, position, rayParams())
	end
	if isEncounter and not entry.cueOff then
		entry.cueOff = true
		if entry.trail then
			for _, clue in ipairs(entry.trail) do
				clue:Destroy()
			end
			entry.trail = nil
		end
	end

	-- Round 19C: a wild Moop is grounded when idle (no bob: its feet stay on the ground) and curious about a player who comes near: it turns
	-- toward them, leans and tilts, takes one small hop and a half-step their way, and blinks (the leaves and blinks are RigAnimator's, told
	-- by the model attributes CuriousShare and CuriousAt). Every offset is cosmetic and far inside Behavior.MaxDriftStuds.
	local cx, cz, cPitch, cRoll, cYaw, cHop = 0, 0, 0, 0, 0, 0
	if Flags.Round19C and MoopCurious.species[entry.species] == true then
		local cfg = MoopCurious
		if cfg.groundedIdle.enabled and not entry.moving then
			dy = 0 -- feet planted
		end
		local target = 0
		if at and not isEncounter and not rm then
			local limit = if entry.noticed then cfg.notice.releaseStuds else cfg.notice.radiusStuds
			if distance <= limit and distance > cfg.notice.minStuds then
				target = 1
				if not entry.noticed then
					entry.noticed = true
					if now - entry.lastNotice >= cfg.notice.cooldownSeconds then
						entry.lastNotice = now
						entry.hopAt = now
						if entry.model then
							entry.model:SetAttribute("CuriousAt", now)
						end
					end
				end
			elseif distance > limit then
				entry.noticed = false
			end
		end
		local ease19c = if target > entry.curious then dt / cfg.notice.easeInSeconds else -dt / cfg.notice.easeOutSeconds
		entry.curious = BehaviorMath.Clamp(entry.curious + ease19c, 0, 1)
		local share = entry.curious * w
		local model = entry.model
		if model and math.abs(share - entry.curiousSent) > 0.02 or (share == 0 and entry.curiousSent ~= 0) then
			entry.curiousSent = share
			if model then
				model:SetAttribute("CuriousShare", share)
			end
		end
		if at and share > 0 then
			local dx, dz = at.X - position.X, at.Z - position.Z
			local len = math.max(1e-3, math.sqrt(dx * dx + dz * dz))
			local rightV, backV = modelBase.RightVector, modelBase.LookVector * -1
			local body = cfg.body
			cYaw = BehaviorMath.Turn(dx, dz, rightV.X, rightV.Z, backV.X, backV.Z, math.rad(body.turnMaxDegrees)) * entry.curious
			local lp, lr = BehaviorMath.Lean(dx, dz, rightV.X, rightV.Z, backV.X, backV.Z, math.rad(body.leanDegrees) * entry.curious)
			local _, tr = BehaviorMath.Lean(dx, dz, rightV.X, rightV.Z, backV.X, backV.Z, math.rad(body.tiltDegrees) * entry.curious)
			cPitch, cRoll = lp, lr + tr
			local step = math.min(body.approachStuds, drift) * entry.curious
			cx, cz = dx / len * step, dz / len * step
			local e = (now - entry.hopAt) / body.hopSeconds
			if e >= 0 and e < 1 then
				cHop = body.hopStuds * math.sin(e * math.pi)
			end
		end
	end

	-- horizontal offset: along the body (fwd, side) and the skittish back-off, held within the drift limit
	local forward = Vector3.new(modelBase.LookVector.X, 0, modelBase.LookVector.Z)
	forward = if forward.Magnitude > 1e-3 then forward.Unit else Vector3.new(0, 0, 1)
	local right = Vector3.new(modelBase.RightVector.X, 0, modelBase.RightVector.Z)
	local ox = (forward.X * fwd + right.X * side) * w + entry.backX * entry.back * Behavior.rarity.Rare.backStuds * w
	local oz = (forward.Z * fwd + right.Z * side) * w + entry.backZ * entry.back * Behavior.rarity.Rare.backStuds * w
	ox += cx * w -- Round 19C: the curious half-step (zero otherwise)
	oz += cz * w
	entry.gaitX, entry.gaitZ = ox, oz
	ox += entry.nudgeX -- the step nudge is part of where it stands at every weight
	oz += entry.nudgeZ
	local flat = math.sqrt(ox * ox + oz * oz)
	if flat > drift then
		ox, oz = ox / flat * drift, oz / flat * drift
	end
	if Flags.Round19B and not isEncounter then
		-- Round 19B: a soft home radius (data/HabitatSpawns round19B roamHomeStuds): wanderers ease back toward their anchor and never
		-- pass it, so neighbours do not converge. An alien in the encounter keeps its steady catch pose (weight w already eases to 0).
		local home = HabitatData.round19B
		local roamHome = home.roamHomeStuds
		if Flags.Round19C then
			local own = part:GetAttribute("RoamHome") -- the server clamps it to half the slack to the nearest same-species neighbour (Spawner.refreshRoam)
			if type(own) == "number" then
				roamHome = math.min(roamHome, own)
			end
		end
		ox, oz = HabitatMath.SoftHome(ox, oz, math.min(drift, roamHome), home.roamSoftShare)
	end
	local lift = groundY - modelBase.Position.Y - entry.footDelta + standing - entry.seat + dy * w + hideDy + popLift * w + cHop * w
	local rot = CFrame.Angles(pitch * w + hidePitch + cPitch * w, yaw * w + cYaw * w, roll * w + cRoll * w)
	local offset = Vector3.new(ox, lift, oz)
	entry.offset, entry.rot = offset, rot

	updateShadow(entry, part, position.X + ox, position.Z + oz, groundY, dy * w)
	return offset, rot
end

-- The behaviour pose for one wild alien this frame: a world offset to add to the pivot the renderer would have used (replacing its
-- old sine bob) and a rotation to compose after its own. nil = flag off or not registered: the caller keeps today's bob.
-- `modelBase` is the clone's rest pivot, `at` the local player's root (nil: no character), `topStuds` the alien's height.
function WildBehavior.Pose(part: Instance, modelBase: CFrame, now: number, at: Vector3?, topStuds: number): (Vector3?, CFrame?)
	local entry = entries[part]
	if not entry then
		return nil, nil
	end
	local position = modelBase.Position
	local distance = if at then math.sqrt((position.X - at.X) ^ 2 + (position.Z - at.Z) ^ 2) else math.huge
	if entry.shaft then
		local cfg = Behavior.rarity.Epic
		entry.shaft.Transparency = if encounter == part then 1 else cfg.transparency + (if reduced() then 0 else cfg.pulseSwing * math.sin(now / cfg.pulseSeconds * math.pi * 2))
		local sparkle = entry.shaft:FindFirstChild("Sparkle")
		if sparkle and sparkle:IsA("ParticleEmitter") then
			sparkle.Enabled = encounter ~= part and not reduced()
		end
	end
	-- Far records answer from their cached pose at a low rate.
	if distance > Behavior.FarStuds and now < entry.nextAt then
		return entry.offset, entry.rot
	end
	entry.nextAt = now + (if distance > Behavior.FarStuds then Behavior.FarSeconds else 0)
	local dt = math.min(0.25, math.max(0, now - entry.lastAt))
	entry.lastAt = now
	trackPlayer(now, at)

	if not entry.r19 and entry.groundY == nil and now >= entry.nextGround and distance <= Behavior.FarStuds + 20 then
		entry.groundY = findGround(entry, position)
		entry.nextGround = now + 2
	end
	if entry.r19 and not entry.groundOk and now >= entry.nextGround and distance <= Behavior.FarStuds + 20 then
		-- the ground under the middle was not there at registration: read it again, twice a second at most
		entry.nextGround = now + 0.5
		local y, nx, nz, ok = sampleGround19(entry, position.X, position.Z)
		entry.groundTarget, entry.nudgeTX, entry.nudgeTZ, entry.groundOk = y, nx, nz, ok
		if ok then
			entry.groundY = y
		end
	end
	local groundY = entry.groundY or entry.fallbackY
	if entry.r19 then
		return poseGrounded(entry, part, modelBase, now, at, topStuds, distance, dt, groundY)
	end
	-- Standing: the pivot sits at the ground; the old placement already held it at fallbackY + the bob mean, so the correction is this.
	local base = groundY - position.Y

	local isEncounter = encounter == part
	local frozen = BehaviorMath.Frozen(distance, isEncounter)
	entry.weight = BehaviorMath.Weight(entry.weight, frozen, dt, isEncounter)
	local w = entry.weight

	local pose = scratch
	BehaviorMath.Locomote(pose, entry.kind, now, entry.phase, entry.rest)
	local dy, side, roll, pitch, yaw = pose.dy, pose.side, pose.roll, pose.pitch, 0
	-- A hover type's rest height is part of where it stands (steady, so the catch target does not move); only the bob rides the weight.
	local standing = 0
	if entry.kind == "hover" then
		standing = entry.rest or Behavior.styles.hover.rest
		dy -= standing
	end
	if reduced() then
		dy, side, roll, pitch = 0, 0, 0, 0 -- idles only: no hops, bobs, peeks
	end

	-- Moop's personality
	if entry.personality and not reduced() and at and w > 0 and not isEncounter then
		local dx, dz = at.X - position.X, at.Z - position.Z
		local right, back = modelBase.RightVector, modelBase.LookVector * -1
		local running = entry.peekAt > -math.huge and (now - entry.peekAt) < BehaviorMath.PeekTotal()
		if BehaviorMath.ShouldPeek(distance, now - entry.lastPeek, running) then
			entry.peekAt = now
			entry.lastPeek = now
			if not entry.ticked then
				entry.ticked = true
				makeTicks(nil, part, topStuds)
			end
			running = true
		end
		local lean, bow = 0, 0
		if running then
			local alive: boolean
			alive, lean, bow = BehaviorMath.Peek(now - entry.peekAt)
			if not alive then
				entry.peekAt = -math.huge
				lean, bow = 0, 0
			end
		end
		local anchor = part:GetAttribute("PeekAnchor") or Workspace:GetAttribute("PeekAnchor")
		local lp, lr = BehaviorMath.Lean(dx, dz, right.X, right.Z, back.X, back.Z, math.rad(Behavior.peek.leanDegrees) * lean)
		pitch += lp - math.rad(Behavior.peek.duckPitch) * bow
		roll += lr
		yaw += BehaviorMath.Turn(dx, dz, right.X, right.Z, back.X, back.Z, math.rad(Behavior.peek.turnDegrees)) * lean
		if typeof(anchor) == "Vector3" and lean > 0 then
			local ax, az = position.X - (anchor :: Vector3).X, position.Z - (anchor :: Vector3).Z
			local len = math.sqrt(ax * ax + az * az)
			if len > 1e-3 then
				-- Leans out from behind the prop: the body slides away from the anchor along the anchor-to-alien line.
				side += (ax * right.X + az * right.Z) / len * Behavior.peek.leanStuds * lean
			end
		end
		local wantTilt = not running and lean == 0 and BehaviorMath.ShouldTilt(distance, now - stillSince)
		entry.tilt += (if wantTilt then 1 else -1) * dt / 0.5
		entry.tilt = BehaviorMath.Clamp(entry.tilt, 0, 1)
		if entry.tilt > 0 then
			local _, tiltRoll = BehaviorMath.Lean(dx, dz, right.X, right.Z, back.X, back.Z, math.rad(Behavior.tilt.degrees) * entry.tilt)
			roll += tiltRoll
		end
		-- the joy hop
		if now >= entry.nextJoy and not running then
			entry.joyAt = now
			entry.nextJoy = now + rng:NextNumber(Behavior.joy.everyMin, Behavior.joy.everyMax)
		end
		local joy = BehaviorMath.Joy(now - entry.joyAt)
		if joy then
			dy += joy
		end
	end

	-- hover shadow
	if entry.kind == "hover" then
		local shadow: Part = entry.shadow or makeShadow()
		if not entry.shadow then
			entry.shadow = shadow
			shadow.Parent = Workspace:FindFirstChild("ClientWild")
		end
		shadow.CFrame = CFrame.new(position.X, groundY + 0.04, position.Z) * CFrame.Angles(0, 0, math.pi / 2)
	end

	local drift = Behavior.MaxDriftStuds
	local sideVec = modelBase.RightVector * BehaviorMath.Clamp(side * w, -drift, drift)
	-- Ground correction is full weight always (the alien stands on the ground at every weight); the layer's lift and lean fade with w.
	local lift = base + standing + dy * w
	local offset = Vector3.new(sideVec.X, lift, sideVec.Z)
	local rot = CFrame.Angles(pitch * w, yaw * w, roll * w)
	entry.offset, entry.rot = offset, rot
	return offset, rot
end

return WildBehavior
