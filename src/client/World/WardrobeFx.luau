--!strict
-- StarterPlayerScripts.Client.World.WardrobeFx: the client's mirror of the Ship Wardrobe (data/Wardrobe) and what it draws on the camp
-- ship. The server owns the state (Services/Wardrobe: GetWardrobe seeds it, WardrobeChanged pushes the whole thing); nothing here
-- decides anything. CampRenderer calls ApplyShip after it builds the ship and when the state changes, StartLaunch when the lift
-- begins and StopLaunch when the ship is put back. Drawn today: hull Paint (the hull parts' colours lean toward the paint; the
-- original colours are kept in an attribute), the Flag (a pole and a pennant on the hull's top), the Trail (a Trail behind the
-- lifting ship) and the Fanfare (a coloured burst at lift-off). Every part is anchored, uncollidable and unqueryable, and a child
-- of the landing slab, so the lift carries it. Decal, Pose and WindowLight are owned and equipped but not drawn yet.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("Wardrobe"))
local Theme = require(Shared:WaitForChild("Theme"))

local WardrobeFx = {}

export type Snapshot = { unlocked: boolean, scrap: number, owned: { [string]: boolean }, equipped: { [string]: string } }

local FLAG_NAME = "WardrobeFlag"
local TRAIL_NAME = "WardrobeTrail"
local BASE_ATTRIBUTE = "WardrobeBaseColor"
local RETRY_SECONDS = 2
local MAX_TRIES = 10

local snapshot: Snapshot = { unlocked = false, scrap = 0, owned = {}, equipped = {} }
local listeners: { (Snapshot) -> () } = {}
local started = false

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

local function hullParts(slab: BasePart): { BasePart }
	local out: { BasePart } = {}
	for _, descendant in ipairs(slab:GetDescendants()) do
		if descendant:IsA("BasePart") and not descendant:FindFirstAncestor(FLAG_NAME) and not descendant:FindFirstAncestor(TRAIL_NAME) then
			table.insert(out, descendant)
		end
	end
	return out
end

local function applyPaint(slab: BasePart)
	local item = itemFor("Paint")
	for _, part in ipairs(hullParts(slab)) do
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
	for _, part in ipairs(hullParts(slab)) do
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
	if item.color2 then
		-- a second colour band on the lower half (rainbow and the like)
		newPart("Band", Vector3.new(Data.FlagWidth, Data.FlagHeight / 2, Data.FlagPoleThickness * 1.1), CFrame.new(clothAt - Vector3.new(0, Data.FlagHeight / 4, 0)), colorOf(item.color2, clothColor), model)
	end
	pole.Name = "Pole"
	cloth.Name = "Cloth"
	model.Parent = slab
end

-- Draws the equipped Paint and Flag on the landing slab. Call after the ship is built and after any change while it is landed.
function WardrobeFx.ApplyShip(slab: BasePart?)
	if not slab or not slab.Parent then
		return
	end
	applyPaint(slab)
	applyFlag(slab)
end

-- The lift begins: the equipped Trail follows the slab and the equipped Fanfare bursts from it.
function WardrobeFx.StartLaunch(slab: BasePart?)
	if not slab or not slab.Parent then
		return
	end
	WardrobeFx.StopLaunch(slab)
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
		local first = colorOf(trailItem.color, Theme.Colors.White)
		local second = colorOf(trailItem.color2, first)
		local a0 = Instance.new("Attachment")
		a0.Name = "TrailA0"
		a0.Position = Vector3.new(-Data.TrailWidth / 2, -half, 0)
		a0.Parent = slab
		local a1 = Instance.new("Attachment")
		a1.Name = "TrailA1"
		a1.Position = Vector3.new(Data.TrailWidth / 2, -half, 0)
		a1.Parent = slab
		local trail = Instance.new("Trail")
		trail.Attachment0 = a0
		trail.Attachment1 = a1
		trail.Lifetime = Data.TrailLifetime
		trail.LightEmission = 1
		trail.Color = ColorSequence.new(first, second)
		trail.Transparency = NumberSequence.new(0, 1)
		trail.Parent = holder
	end
	if fanfareItem then
		local first = colorOf(fanfareItem.color, Theme.Colors.White)
		local second = colorOf(fanfareItem.color2, first)
		local emitter = Instance.new("ParticleEmitter")
		emitter.Rate = 0
		emitter.Lifetime = NumberRange.new(Data.BurstLifetime * Data.BurstShortShare, Data.BurstLifetime)
		emitter.Speed = NumberRange.new(Data.BurstSpeedMin, Data.BurstSpeedMax)
		emitter.SpreadAngle = Vector2.new(Data.BurstSpread, Data.BurstSpread)
		emitter.Size = NumberSequence.new(Data.BurstSize, 0)
		emitter.LightEmission = 0.6
		emitter.Color = ColorSequence.new(first, second)
		local at = Instance.new("Attachment")
		at.Name = "BurstAt"
		at.Position = Vector3.new(0, half, 0)
		at.Parent = slab
		emitter.Parent = at
		emitter:Emit(Data.BurstCount)
	end
end

-- The ship is back (or no ship): remove the trail, its attachments and the burst.
function WardrobeFx.StopLaunch(slab: BasePart?)
	if not slab then
		return
	end
	for _, name in ipairs({ TRAIL_NAME, "TrailA0", "TrailA1", "BurstAt" }) do
		local found = slab:FindFirstChild(name)
		while found do
			found:Destroy()
			found = slab:FindFirstChild(name)
		end
	end
end

return WardrobeFx
