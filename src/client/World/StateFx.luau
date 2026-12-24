--!strict
-- StarterPlayerScripts.Client.World.StateFx: the effects on the alien presentation-state markers (data/StateFx; started from init.client
-- only with Flags.AlienStates on). One subscription to RigAnimator.OnMarker. A marker becomes a short burst of the recipe for the
-- alien's locomotion family at a socket (a node named FX_Work / FX_Capture / FX_Root, else the SpeciesFx anchor, else the model's bounds;
-- Shared/StateFxMath), or, for Signature, the species' own flourish (SpeciesFx.Flourish, never repeated here).
-- Budget and comfort: a global per-frame and per-second gate and a distance limit (data/StateFx Budget, phone lower); particle counts
-- follow Settings Particles; with Flashes off a bright recipe plays unlit; under Reduced Motion only CapturePeak plays, one soft sparkle.
-- Pooling: the parts and emitters are made once in Start and parked below the world between plays; a play with no free part is dropped
-- (no Instance.new per marker). Stop destroys all of it. The marker callback never yields and never touches an outcome.

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("StateFx"))
local StatesData = require(Shared:WaitForChild("data"):WaitForChild("AlienStates"))
local SpeciesData = require(Shared:WaitForChild("data"):WaitForChild("Species"))
local Math = require(Shared:WaitForChild("StateFxMath"))
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))
local RigAnimator = require(script.Parent:WaitForChild("RigAnimator"))
local SpeciesFx = require(script.Parent:WaitForChild("SpeciesFx"))

local StateFx = {}

local FOLDER_NAME = "ClientStateFx"

-- `pending` particles wait until the Heartbeat count reaches `emitFrame`: a burst emitted in the frame its part was moved is spread
-- along the move (5,000 studs from the park) and all but lost (seen in Play 2026-12-15), so the part is rendered once in place first.
type Slot = { part: Part, emitter: ParticleEmitter, busyUntil: number, pending: number, emitFrame: number }

local EMIT_AFTER_FRAMES = 2 -- Heartbeats from the move to the burst: the rest of this frame, then one whole frame

local pool: { Slot } = {}
local folder: Folder? = nil
local gate: Math.Gate? = nil
local markerOff: (() -> ())? = nil
local beat: RBXScriptConnection? = nil
local frame = 0

local function budgetRow(): Data.BudgetRow
	return if UserInputService.TouchEnabled then Data.Budget.Phone else Data.Budget.Desktop
end

local function colourOf(recipe: Data.Recipe, speciesId: string): Color3
	if recipe.rarity then
		local def = SpeciesData.ById[speciesId]
		return (def and Theme.Rarity[def.tier]) or Math.Colour(recipe.color)
	end
	return Math.Colour(recipe.color)
end

local function park(slot: Slot)
	slot.emitter.Enabled = false
	slot.emitter:Clear()
	slot.pending = 0
	slot.part.CFrame = CFrame.new(0, Data.ParkY, 0)
	slot.busyUntil = 0
end

-- Where `socket` is on `model`: a named node, else the bounds offset from the box's centre, turned by the SpeciesFx anchor when there is one.
local function resolve(model: Model, socket: string): CFrame
	local node = model:FindFirstChild(socket, true)
	if node then
		if node:IsA("Attachment") then
			return CFrame.new(node.WorldPosition)
		elseif node:IsA("BasePart") then
			return node.CFrame
		end
	end
	local boxCF, size = model:GetBoundingBox()
	local anchor = model:FindFirstChild("FxAnchor", true)
	-- The anchor gives the facing only: it sits at the pivot (the feet of a cube model), and the offsets are from the box's centre.
	-- Taking its position too put every puff half a height low, FX_Root under the ground (seen in Play 2026-12-15).
	local base = if anchor and anchor:IsA("BasePart") then anchor.CFrame.Rotation + boxCF.Position else boxCF
	local ox, oy, oz = Math.Offset(socket, size.X, size.Y, size.Z)
	return base * CFrame.new(ox, oy, oz)
end

local function freeSlot(now: number): Slot?
	for _, slot in ipairs(pool) do
		if slot.busyUntil <= now then
			return slot
		end
	end
	return nil
end

-- Plays one burst of `recipe` on `model` through the pool and the gate; dropped when none is free, the gate says no or the comfort scale is 0.
local function playRecipe(model: Model, speciesId: string, recipe: Data.Recipe, reduced: boolean, now: number): boolean
	local g = gate
	local slot = freeSlot(now)
	if not g or not slot or not g.Try(now, frame) then
		return false
	end
	local count = if reduced then Data.ReducedCount else Math.Count(recipe.count, Prefs.ParticleScale(), recipe.cap)
	if count <= 0 then
		return false
	end
	local unlit = reduced or (recipe.flash and not Prefs.Flashes())
	local e = slot.emitter
	e.Lifetime = NumberRange.new(recipe.lifetime[1], recipe.lifetime[2])
	e.Speed = NumberRange.new(recipe.speed[1], recipe.speed[2])
	e.SpreadAngle = Vector2.new(recipe.spread, recipe.spread)
	e.Size = NumberSequence.new(recipe.size[1], recipe.size[2])
	e.Transparency = NumberSequence.new(recipe.alpha[1], recipe.alpha[2])
	e.Acceleration = Vector3.new(0, recipe.accel, 0)
	e.Color = ColorSequence.new(colourOf(recipe, speciesId))
	e.LightEmission = if unlit then 0 else recipe.light
	slot.part.CFrame = resolve(model, recipe.socket)
	slot.busyUntil = now + recipe.lifetime[2] + Data.Slack
	slot.pending = count
	slot.emitFrame = frame + EMIT_AFTER_FRAMES
	return true
end

local function onMarker(model: Model, speciesId: string, marker: string)
	local row = Data.Markers[marker]
	local g = gate
	if not row or not g or not model.Parent then
		return
	end
	local reduced = Prefs.ReducedMotion()
	if reduced and marker ~= "CapturePeak" then
		return
	end
	local now = os.clock()
	local camera = Workspace.CurrentCamera
	if camera and (model:GetPivot().Position - camera.CFrame.Position).Magnitude > budgetRow().Distance then
		return
	end
	if row.reuseFlourish then
		if g.Try(now, frame) then
			SpeciesFx.Flourish(model, speciesId)
		end
		return
	end
	local name = row.families[StatesData.Family[speciesId] or StatesData.DefaultFamily]
	local recipe = if name then Data.Recipes[name] else nil
	if recipe then
		playRecipe(model, speciesId, recipe, reduced, now)
	end
end

-- Builds the pool and subscribes to the markers. Nothing runs with the flag off.
function StateFx.Start()
	if not Flags.AlienStates or markerOff then
		return
	end
	local row = budgetRow()
	local root = Instance.new("Folder")
	root.Name = FOLDER_NAME
	root.Parent = Workspace
	folder = root
	for _ = 1, row.Pool do
		local part = Instance.new("Part")
		part.Name = "StateFxPart"
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Transparency = 1
		part.Size = Vector3.new(0.2, 0.2, 0.2)
		part.CFrame = CFrame.new(0, Data.ParkY, 0)
		local emitter = Instance.new("ParticleEmitter") -- Roblox's own soft sprite: no asset id
		emitter.Rate = 0
		emitter.Enabled = false
		emitter.LightInfluence = 0
		emitter.EmissionDirection = Enum.NormalId.Top
		emitter.Parent = part
		part.Parent = root
		table.insert(pool, { part = part, emitter = emitter, busyUntil = 0, pending = 0, emitFrame = 0 })
	end
	gate = Math.NewGate(row.PerFrame, row.PerSecond)
	beat = RunService.Heartbeat:Connect(function()
		frame += 1
		local now = os.clock()
		for _, slot in ipairs(pool) do
			if slot.pending > 0 and frame >= slot.emitFrame then
				slot.emitter:Emit(slot.pending)
				slot.pending = 0
			end
			if slot.busyUntil > 0 and slot.busyUntil <= now then
				park(slot)
			end
		end
	end)
	markerOff = RigAnimator.OnMarker(onMarker)
end

-- Plays the named recipe (data/StateFx Recipes) once on `model` outside any marker: the first Moop's perk-up puff (Round 16). Nothing under
-- Reduced Motion, nothing past the budget distance, nothing before Start or with the flag off; returns whether a burst was queued.
function StateFx.Burst(model: Model, speciesId: string, recipeName: string): boolean
	local recipe = Data.Recipes[recipeName]
	if not recipe or not gate or not model.Parent or Prefs.ReducedMotion() then
		return false
	end
	local camera = Workspace.CurrentCamera
	if camera and (model:GetPivot().Position - camera.CFrame.Position).Magnitude > budgetRow().Distance then
		return false
	end
	return playRecipe(model, speciesId, recipe, false, os.clock())
end

-- Unsubscribes and destroys the pool.
function StateFx.Stop()
	local off = markerOff
	if off then
		off()
	end
	markerOff = nil
	if beat then
		beat:Disconnect()
		beat = nil
	end
	if folder then
		folder:Destroy()
		folder = nil
	end
	table.clear(pool)
	gate = nil
end

return StateFx
