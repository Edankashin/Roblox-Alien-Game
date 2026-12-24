--!strict
-- StarterPlayerScripts.Client.World.ShipArtBuilder: builds the Part-ship prototypes of data/ShipArt (Round 14, task T-R14-SHIPART) from data,
-- only behind Flags.ShipArt. Build makes a Model of anchored, non-colliding Parts at a CFrame for N installed modules; SetModules adds or
-- removes only the pieces that changed (a short pop-in scale tween, skipped under reduced motion). StartPreview is the Studio-only preview:
-- Workspace attributes DevShipArt ("SproutHopper", "Icebreaker" or "HaloSkiff"), DevShipArtStep (0..N, default all) and DevShipArtYaw
-- (degrees, default 0) build that ship on a pad beside the live camp ship, so every step can be captured from one camera. The live camp
-- ship is NOT replaced: World/LaunchSequence and CampRenderer lift and snap the existing ShipBase and module parts by instance and by
-- name (shipParts, WardrobeFx.ApplyShip), so a swap needs its own pass.
-- Round 16: the model holds a Pad folder (never moves) and a Hull model whose PrimaryPart is the invisible ShipRoot; every ship part is
-- positioned from the root's CFrame, so Lift/SetRoot (or Hull:PivotTo) moves the whole ship, pieces added later included. All parts are
-- Anchored (no welds needed); only the HullCollider collides. A piece's `name` (data) names its Part ("Window" takes the Wardrobe tint).
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Data = require(Shared:WaitForChild("data"):WaitForChild("ShipArt"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local ShipArtMath = require(Shared:WaitForChild("ShipArtMath"))
local Theme = require(Shared:WaitForChild("Theme"))
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))

local ShipArtBuilder = {}

local FOLDER_NAME = "ShipArtPreview"
local POP_SECONDS = 0.22

export type Handle = {
	model: Model,
	hull: Model, -- every ship part (not the pad); PrimaryPart = root
	root: BasePart, -- invisible anchored part at the ship's origin: the one CFrame every piece is placed from
	collider: BasePart,
	ship: ShipArtMath.ShipData,
	cframe: CFrame,
	modules: number,
	parts: { [number]: BasePart },
	pad: { BasePart },
}

local MATERIALS: { [string]: Enum.Material } = {
	SmoothPlastic = Enum.Material.SmoothPlastic,
	Neon = Enum.Material.Neon,
	Metal = Enum.Material.Metal,
	Glass = Enum.Material.Glass,
}
local PART_TYPES: { [string]: Enum.PartType } = {
	Block = Enum.PartType.Block,
	Cylinder = Enum.PartType.Cylinder,
	Ball = Enum.PartType.Ball,
}

local function makePart(piece: ShipArtMath.Piece, cframe: CFrame): BasePart
	local part: BasePart
	if piece.shape == "Wedge" then
		part = Instance.new("WedgePart")
	elseif piece.shape == "CornerWedge" then
		part = Instance.new("CornerWedgePart")
	else
		local plain = Instance.new("Part")
		plain.Shape = PART_TYPES[piece.shape] or Enum.PartType.Block
		part = plain
	end
	local size = Vector3.new(piece.size[1], piece.size[2], piece.size[3])
	part.Size = size
	part.CFrame = cframe
		* CFrame.new(piece.offset[1], piece.offset[2], piece.offset[3])
		* CFrame.fromOrientation(math.rad(piece.rotation[1]), math.rad(piece.rotation[2]), math.rad(piece.rotation[3]))
	part.Color = Theme.Hex(piece.color)
	part.Material = MATERIALS[piece.material] or Enum.Material.SmoothPlastic
	part.Transparency = piece.transparency or 0
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = ShipArtMath.CastsShadow(piece)
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	return part
end

local function pieceName(piece: ShipArtMath.Piece, index: number): string
	return piece.name or ("Piece" .. index)
end

local function popIn(part: BasePart)
	if Prefs.ReducedMotion() then
		return
	end
	local full = part.Size
	part.Size = full * 0.2
	TweenService:Create(part, TweenInfo.new(POP_SECONDS, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = full }):Play()
end

local function popOut(part: BasePart)
	if Prefs.ReducedMotion() then
		part:Destroy()
		return
	end
	local tween = TweenService:Create(part, TweenInfo.new(POP_SECONDS * 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = part.Size * 0.2 })
	tween.Completed:Once(function()
		part:Destroy()
	end)
	tween:Play()
end

-- Builds `shipName` standing on the pad centred at `cframe` (its nose toward the CFrame's -Z) with `modules` installed. Nil for an unknown
-- name. The pad is built whole and is never touched again.
function ShipArtBuilder.Build(shipName: string, cframe: CFrame, modules: number, parent: Instance): Handle?
	local ship = (Data.Ships :: any)[shipName] :: ShipArtMath.ShipData?
	if ship == nil then
		return nil
	end
	local model = Instance.new("Model")
	model.Name = ship.name
	local padFolder = Instance.new("Folder")
	padFolder.Name = "Pad"
	padFolder.Parent = model
	local hull = Instance.new("Model")
	hull.Name = "Hull"
	local root = Instance.new("Part")
	root.Name = "ShipRoot"
	root.Size = Vector3.new(0.2, 0.2, 0.2)
	root.CFrame = cframe
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CastShadow = false
	root.Parent = hull
	hull.PrimaryPart = root
	local box = Instance.new("Part")
	box.Name = "HullCollider"
	box.Size = Vector3.new(ship.collider.size[1], ship.collider.size[2], ship.collider.size[3])
	box.CFrame = cframe * CFrame.new(ship.collider.offset[1], ship.collider.offset[2], ship.collider.offset[3])
	box.Transparency = 1
	box.Anchored = true
	box.CanCollide = true
	box.CanQuery = false
	box.CanTouch = false
	box.CastShadow = false
	box.Parent = hull
	local handle: Handle = { model = model, hull = hull, root = root, collider = box, ship = ship, cframe = cframe, modules = modules, parts = {}, pad = {} }
	for index, piece in ipairs(ship.pad) do
		local part = makePart(piece, cframe)
		part.Name = "Pad" .. index
		part.Parent = padFolder
		table.insert(handle.pad, part)
	end
	for _, index in ipairs(ShipArtMath.VisibleIndices(ship, modules)) do
		local part = makePart(ship.pieces[index], cframe)
		part.Name = pieceName(ship.pieces[index], index)
		part.Parent = hull
		handle.parts[index] = part
	end
	hull.Parent = model
	model.Parent = parent
	return handle
end

-- Moves the whole ship (not the pad) to a new root CFrame: for the launch sequence and the Pose sway. Anchored parts move together with the
-- hull model's pivot, and SetModules places later pieces from the root's CFrame, so a ship that is mid-lift still grows correctly.
function ShipArtBuilder.SetRoot(handle: Handle, cframe: CFrame)
	handle.hull:PivotTo(cframe)
end

-- The ship's root is `studs` above where it was built: the lift-off pose the launch sequence tweens through (the pad stays).
function ShipArtBuilder.Lift(handle: Handle, studs: number)
	handle.hull:PivotTo(handle.cframe + Vector3.new(0, studs, 0))
end

-- Changes the installed module count: only the changed pieces are added (popping in) or removed.
function ShipArtBuilder.SetModules(handle: Handle, modules: number)
	local clamped = math.clamp(math.floor(modules), 0, #handle.ship.steps)
	if clamped == handle.modules then
		return
	end
	local added, removed = ShipArtMath.Delta(handle.ship, handle.modules, clamped)
	handle.modules = clamped
	for _, index in ipairs(removed) do
		local part = handle.parts[index]
		handle.parts[index] = nil
		if part then
			popOut(part)
		end
	end
	for _, index in ipairs(added) do
		local part = makePart(handle.ship.pieces[index], handle.root.CFrame)
		part.Name = pieceName(handle.ship.pieces[index], index)
		part.Parent = handle.hull
		handle.parts[index] = part
		popIn(part)
	end
end

-- The world position of a named decal anchor and the direction it faces, or nil.
function ShipArtBuilder.AnchorCFrame(handle: Handle, anchorName: string): CFrame?
	for _, anchor in ipairs(handle.ship.decalAnchors) do
		if anchor.name == anchorName then
			local at = handle.cframe:PointToWorldSpace(Vector3.new(anchor.offset[1], anchor.offset[2], anchor.offset[3]))
			local facing = handle.cframe:VectorToWorldSpace(Vector3.new(anchor.facing[1], anchor.facing[2], anchor.facing[3]))
			return CFrame.lookAt(at, at + facing)
		end
	end
	return nil
end

function ShipArtBuilder.Destroy(handle: Handle)
	handle.model:Destroy()
end

-- Live ship (Flags.ShipArt): the Part-built ship that replaces the camp's plain ship stages on the landing pad. The module keeps the one
-- live handle, so CampRenderer holds no state for it. `ground` is the pad centre on the ground (the slab's bottom centre).
local live: Handle? = nil

function ShipArtBuilder.LiveActive(): boolean
	return live ~= nil
end

-- Builds the world's ship (data ShipArt.world, not experimental) on `ground` with `installed` modules. False (nothing built) with the flag
-- off or for a world without a ship.
function ShipArtBuilder.LiveBuild(world: number, ground: Vector3, installed: number, parent: Instance): boolean
	ShipArtBuilder.LiveClear()
	if not Flags.ShipArt then
		return false
	end
	local name = ShipArtMath.ShipForWorld(Data.Ships :: any, Data.Names, world)
	if name == nil then
		return false
	end
	local ship = (Data.Ships :: any)[name] :: ShipArtMath.ShipData
	live = ShipArtBuilder.Build(name, CFrame.new(ground), ShipArtMath.Stage(ship, installed), parent)
	return live ~= nil
end

-- Moves the live ship to the stage of `installed` modules (pieces pop in or out).
function ShipArtBuilder.LiveSet(installed: number)
	local handle = live
	if handle and handle.model.Parent then
		ShipArtBuilder.SetModules(handle, ShipArtMath.Stage(handle.ship, installed))
	end
end

-- Raises the live ship `studs` over `seconds` (Quad In, as the camp's lift); the tween, or nil without a live ship.
function ShipArtBuilder.LiveLift(studs: number, seconds: number): Tween?
	local handle = live
	if handle == nil or not handle.model.Parent then
		return nil
	end
	local value = Instance.new("NumberValue")
	value.Value = 0
	value.Changed:Connect(function(height: number)
		if handle.model.Parent then
			ShipArtBuilder.Lift(handle, height)
		end
	end)
	local tween = TweenService:Create(value, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Value = studs })
	tween.Completed:Once(function()
		value:Destroy()
	end)
	tween:Play()
	return tween
end

-- Back on the pad (after a launch).
function ShipArtBuilder.LiveReset()
	local handle = live
	if handle and handle.model.Parent then
		ShipArtBuilder.Lift(handle, 0)
	end
end

function ShipArtBuilder.LiveClear()
	local handle = live
	live = nil
	if handle then
		ShipArtBuilder.Destroy(handle)
	end
end

-- Studio-only preview, started by CampRenderer once the floor is known (only when Flags.ShipArt). `groundY` is the floor top and
-- `shipOffset` the live ship's offset from the camp pad centre (data/Camp.ShipOffset); the preview pad stands Data.PreviewOffset beside it.
local previewStarted = false
function ShipArtBuilder.StartPreview(groundY: number, shipOffset: Vector3)
	if previewStarted or not Flags.ShipArt or not RunService:IsStudio() then
		return
	end
	previewStarted = true
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	folder.Parent = Workspace
	local handle: Handle? = nil
	local shown = ""
	local at = Vector3.new(shipOffset.X + Data.PreviewOffset[1], groundY + Data.PreviewOffset[2], shipOffset.Z + Data.PreviewOffset[3])

	local function refresh()
		local name = Workspace:GetAttribute("DevShipArt")
		local ship = if type(name) == "string" then (Data.Ships :: any)[name] :: ShipArtMath.ShipData? else nil
		if ship == nil then
			if handle then
				ShipArtBuilder.Destroy(handle)
				handle = nil
				shown = ""
			end
			return
		end
		local stepAttr = Workspace:GetAttribute("DevShipArtStep")
		local step = if type(stepAttr) == "number" then math.clamp(math.floor(stepAttr), 0, #ship.steps) else #ship.steps
		local yawAttr = Workspace:GetAttribute("DevShipArtYaw")
		local yaw = if type(yawAttr) == "number" then yawAttr else 0
		local key = ship.name .. ":" .. tostring(yaw)
		if handle == nil or shown ~= key then
			if handle then
				ShipArtBuilder.Destroy(handle)
			end
			handle = ShipArtBuilder.Build(ship.name, CFrame.new(at) * CFrame.Angles(0, math.rad(yaw), 0), step, folder)
			shown = key
		elseif handle then
			ShipArtBuilder.SetModules(handle, step)
		end
	end

	Workspace:GetAttributeChangedSignal("DevShipArt"):Connect(refresh)
	Workspace:GetAttributeChangedSignal("DevShipArtStep"):Connect(refresh)
	Workspace:GetAttributeChangedSignal("DevShipArtYaw"):Connect(refresh)
	refresh()
end

return ShipArtBuilder
