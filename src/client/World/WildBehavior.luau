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
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))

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
}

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

-- A soft shadow disc on the ground under a hover type, so the hover reads as intended.
local function makeShadow(): Part
	local disc = Instance.new("Part")
	disc.Name = "HoverShadow"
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

-- Called when a wild alien is tracked: `modelBase` is the clone's pivot as WildRenderer placed it (server floor plus the old bob's
-- mean), `part` the server part. Does nothing with the flag off.
function WildBehavior.Register(part: Instance, speciesId: string, modelBase: CFrame?)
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
	}
	entries[part] = entry
end

function WildBehavior.Unregister(part: Instance)
	local entry = entries[part]
	if not entry then
		return
	end
	if entry.shadow then
		entry.shadow:Destroy()
	end
	entries[part] = nil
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
	-- Far records answer from their cached pose at a low rate.
	if distance > Behavior.FarStuds and now < entry.nextAt then
		return entry.offset, entry.rot
	end
	entry.nextAt = now + (if distance > Behavior.FarStuds then Behavior.FarSeconds else 0)
	local dt = math.min(0.25, math.max(0, now - entry.lastAt))
	entry.lastAt = now
	trackPlayer(now, at)

	if entry.groundY == nil and now >= entry.nextGround and distance <= Behavior.FarStuds + 20 then
		entry.groundY = findGround(entry, position)
		entry.nextGround = now + 2
	end
	local groundY = entry.groundY or entry.fallbackY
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
