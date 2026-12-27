--!strict
-- StarterPlayerScripts.Client.World.RigAnimator: plays a species' B46 rig (data/Rigs, written by tools/blocky/rigs.py from its spec
-- note) on a cloned model: each moving part's looping clips about its pivot, the clips of the whole body about its feet (`root`), the
-- face plate's blink, glint and iris cycle, and the flourish on its timer. Pure presentation: the clock and the data decide every pose,
-- nothing here touches an outcome. The math is Shared/RigMath (absolute functions of os.clock(), never accumulated), so a skipped
-- frame or an alien that comes back on screen is exactly in step.
-- How a pose lands: every animated part is written absolutely from the model's pivot each frame (pivot * root pose * part pose * rest),
-- with its rest captured against the pivot when it was attached, so the renderers' own PivotTo (WildRenderer's bob, SpeciesFx.Place)
-- carries it rigidly and the two never fight. A ScaleTo since the capture scales the rests and pivots (as SpeciesFx's wings do). Parts
-- that SpeciesFx swings (data/Effects `idle.parts`) are left to it.
-- The face plate (a part named data/Rigs face.part): once its flipbook is uploaded (face.image ~= 0) the plate's own texture is hidden and
-- a SurfaceGui on its front shows the frames (ImageRectOffset, nearest filtering); until then the blink squashes the plate's height
-- (Budget.FallbackHalf, FallbackClosed) and the other frames are skipped. A model shadowed by Models.SetShadow (its "Shadowed"
-- attribute) hides the flipbook so a silhouette never shows lit eyes.
-- Old blockouts: a model in which no moving part and no face plate is found by name is not animated at all (Attach returns a no-op).
-- Phone budgets: the nearest Budget.MaxAnimated (Budget.PhoneMaxAnimated on a touch screen) on-screen aliens within Budget.Distance of the
-- camera animate, re-ranked every Budget.RecheckSeconds; the rest hold their rest pose. A model shown in a viewport (the reveal) is
-- attached with `always`, outside the ranking. Reduced Motion (Prefs): every clip and the flourish hold still; the blink stays.
-- When an animated alien's flourish begins, SpeciesFx.Flourish(model, speciesId) plays the species' flourish effects on the same beat
-- (a model SpeciesFx does not know, like the reveal's, is ignored there), and OnFlourish(callback) hears (model, speciesId) too.
-- Alien states (behind data/Flags.AlienStates, off: SetState and GetState then answer false and nil and nothing below runs): each attached
-- model owns one Shared/AlienStateMath machine (data/AlienStates). In `step`, after the root pose of the clips, the state's overlay (a
-- small hop, squash, nod or turn by the species' locomotion family) is composed onto the root pose, so the parts' own clips keep playing
-- beneath it. A model outside the animation budget records its state changes and does no overlay work; Reduced Motion holds the overlay
-- still (the state and its markers carry on). OnMarker(callback) hears (model, speciesId, marker) for Footstep, WorkContact, Signature,
-- CapturePeak and CaptureEnd. The machine dies with the handle on release.
-- Perk(model, degrees): the notice (World.Spectacle): every moving part whose name starts with one of data/Spectacle PerkParts
-- (ears, antennae, crest, tail ...) flares out and back over Spectacle.Look.PerkSeconds on the axis of its own first clip, mirrored
-- with it, on top of its clips. Nothing under Reduced Motion (the rig holds still there anyway).

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared:WaitForChild("types"):WaitForChild("Types"))
local Rigs = require(Shared:WaitForChild("data"):WaitForChild("Rigs")) -- the Budget; rows come through RigSource
local RigSource = require(Shared:WaitForChild("RigSource"))
local Effects = require(Shared:WaitForChild("data"):WaitForChild("Effects"))
local SpectacleData = require(Shared:WaitForChild("data"):WaitForChild("Spectacle"))
local RigMath = require(Shared:WaitForChild("RigMath"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local Theme = require(Shared:WaitForChild("Theme"))
local BlinkCube = require(Shared:WaitForChild("data"):WaitForChild("BlinkCube"))
local Rigs19B = require(Shared:WaitForChild("data"):WaitForChild("Rigs19B"))
local Rigs19C = require(Shared:WaitForChild("data"):WaitForChild("Rigs19C"))
local MoopCurious = require(Shared:WaitForChild("data"):WaitForChild("MoopCurious"))
local EffectsCube = require(Shared:WaitForChild("data"):WaitForChild("EffectsCube"))
local StatesData = require(Shared:WaitForChild("data"):WaitForChild("AlienStates"))
local AlienStateMath = require(Shared:WaitForChild("AlienStateMath"))
local Net = require(Shared:WaitForChild("Net"))
local Players = game:GetService("Players")
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))
local SpeciesFx = require(script.Parent:WaitForChild("SpeciesFx"))

local RigAnimator = {}

local SHADOWED = "Shadowed" -- the model attribute Models.SetShadow keeps
local FX_ANCHOR = "FxAnchor" -- SpeciesFx's invisible anchor part: never posed here
local FACE_GUI = "RigFace"
local CUBE_MODEL = "CubeModel" -- the attribute Services/Models sets on an installed cube model (a cube model has no face plate: row.face is nil; it blinks with lids, data/BlinkCube)
local LID_NAME = "BlinkLid"
local CUBE_PART_TURN = CFrame.Angles(0, math.rad(EffectsCube.PartYawDegrees), 0) -- an imported cube part against the model's axes

export type Options = {
	always: boolean?, -- animate whatever the distance or the count cap (a model in a viewport)
}

type Joint = { part: BasePart, rest: CFrame, size: Vector3 } -- the rest against the pivot at the attach scale
-- A cube model's blink lid: a thin client part over one eye, shown while the blink is shut. `at` is its centre and `w`, `h` its size
-- as fractions of the host's box, in the host's own axes.
type Lid = { host: BasePart, part: Part, at: Vector3, w: number, h: number }
type Mover = { name: string, pivot: Vector3, clips: { Types.RigClip }, joints: { Joint }, pose: Types.RigPose, perk: Types.RigMove? }
type Handle = {
	model: Model,
	speciesId: string,
	row: Types.RigRow,
	always: boolean,
	offset: number, -- a share of a period, so a crowd of one species is not in step
	scale0: number, -- model:GetScale() at the capture
	studs: number, -- model studs per data stud at the capture
	movers: { Mover },
	body: { Joint }, -- every other part, posed only when the whole body moves (root clips or root flourish moves)
	rootMoves: boolean,
	rootPose: Types.RigPose,
	face: Joint?,
	faceImage: ImageLabel?,
	faceGui: SurfaceGui?,
	faceFrame: number,
	lids: { Lid },
	lidShare: number,
	active: boolean,
	atRest: boolean,
	inFlourish: boolean,
	forcedAt: number?, -- os.clock() when PlayFlourish started a flourish off the timer
	perkAt: number?, -- os.clock() when Perk started the notice's flare
	destroying: RBXScriptConnection?,
	machine: AlienStateMath.Machine?, -- Flags.AlienStates only
	family: string,
	offset3: AlienStateMath.Offset, -- the overlay, reused each frame
}

local handles: { Handle } = {}
local byModel: { [Model]: Handle } = {}
local listeners: { (Model, string) -> () } = {}
local markerListeners: { (Model, string, string) -> () } = {}
local devConn: RBXScriptConnection? = nil
local renderConn: RBXScriptConnection? = nil
local lastRecheck = -math.huge
local distances: { number } = {}
local picked: { boolean } = {}
local order: { number } = {}
local rng = Random.new()

local function noop() end

local function budgetCap(): number
	return if UserInputService.TouchEnabled then Rigs.Budget.PhoneMaxAnimated else Rigs.Budget.MaxAnimated
end

-- Every BasePart of the model named `name`, or under a child named `name` (an import may split one object into several parts).
local function partsNamed(model: Model, name: string): { BasePart }
	local found: { BasePart } = {}
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BasePart") then
			local node: Instance? = descendant
			while node and node ~= model do
				if node.Name == name then
					table.insert(found, descendant)
					break
				end
				node = node.Parent
			end
		end
	end
	return found
end

local function joint(pivot: CFrame, part: BasePart): Joint
	return { part = part, rest = pivot:ToObjectSpace(part.CFrame), size = part.Size }
end

-- The face of `part` that looks most along `direction` (world space): where the flipbook goes.
local function faceToward(part: BasePart, direction: Vector3): Enum.NormalId
	local cf = part.CFrame
	local best, bestDot = Enum.NormalId.Front, -math.huge
	local candidates: { { Enum.NormalId | Vector3 } } = {
		{ Enum.NormalId.Front, cf.LookVector },
		{ Enum.NormalId.Back, -cf.LookVector },
		{ Enum.NormalId.Right, cf.RightVector },
		{ Enum.NormalId.Left, -cf.RightVector },
		{ Enum.NormalId.Top, cf.UpVector },
		{ Enum.NormalId.Bottom, -cf.UpVector },
	}
	for _, pair in ipairs(candidates) do
		local normal = pair[2] :: Vector3
		local dot = normal:Dot(direction)
		if dot > bestDot then
			best, bestDot = pair[1] :: Enum.NormalId, dot
		end
	end
	return best
end

local function buildFlipbook(handle: Handle, face: Types.RigFace, plate: BasePart)
	if face.image == 0 then
		return
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = FACE_GUI
	gui.Face = faceToward(plate, handle.model:GetPivot().LookVector) -- the alien faces its pivot's look
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(face.frameWidth, face.frameHeight)
	gui.LightInfluence = 1
	gui.Adornee = plate
	local image = Instance.new("ImageLabel")
	image.Name = "Frames"
	image.BackgroundTransparency = 1
	image.BorderSizePixel = 0
	image.Size = UDim2.fromScale(1, 1)
	image.Image = "rbxassetid://" .. face.image
	image.ImageRectSize = Vector2.new(face.frameWidth, face.frameHeight)
	image.ResampleMode = Enum.ResamplerMode.Pixelated
	image.Parent = gui
	gui.Parent = plate
	plate.Transparency = 1 -- the flipbook draws the face; the baked open frame underneath would double it
	handle.faceGui = gui
	handle.faceImage = image
end

-- Applies `pose` about the point `around` (pivot space, model studs) to a pivot-space frame and size: offset, turn, then scale.
local function applyPose(pose: Types.RigPose, around: Vector3, studs: number, frame: CFrame, size: Vector3): (CFrame, Vector3)
	local s = Vector3.new(pose.sx, pose.sy, pose.sz)
	local rel = (frame.Position - around) * s
	local moved = CFrame.new(around + Vector3.new(pose.px, pose.py, pose.pz) * studs)
		* CFrame.Angles(pose.rx, pose.ry, pose.rz)
		* CFrame.new(rel)
		* frame.Rotation
	return moved, size * s
end

local function scaled(rest: CFrame, k: number): CFrame
	return CFrame.new(rest.Position * k) * rest.Rotation
end

local function setPart(part: BasePart, cf: CFrame, size: Vector3)
	if part.Size ~= size then
		part.Size = size
	end
	part.CFrame = cf
end

-- Puts every captured part back at its rest (an alien leaving the budget, Reduced Motion, a release).
local function restPose(handle: Handle)
	if handle.atRest then
		return
	end
	handle.atRest = true
	local pivot = handle.model:GetPivot()
	local k = handle.model:GetScale() / handle.scale0
	local function back(j: Joint)
		setPart(j.part, pivot * scaled(j.rest, k), j.size * k)
	end
	for _, mover in ipairs(handle.movers) do
		for _, j in ipairs(mover.joints) do
			back(j)
		end
	end
	for _, j in ipairs(handle.body) do
		back(j)
	end
	local face = handle.face
	if face then
		back(face)
	end
end

-- Cube models: one lid an eye from data/BlinkCube, made hidden. Called after the body's parts are captured, so a lid is never posed
-- as part of the rig.
local function buildLids(handle: Handle)
	local rows = BlinkCube.Lids[handle.speciesId]
	if handle.model:GetAttribute(Rigs19B.Attribute) == true then
		rows = Rigs19B.Lids[handle.speciesId]
	end
	if handle.model:GetAttribute(Rigs19C.Attribute) == true and Rigs19C.Lids[handle.speciesId] ~= nil then
		rows = Rigs19C.Lids[handle.speciesId] -- Round 19C
	end
	if not rows then
		return
	end
	for _, row in ipairs(rows) do
		local host = partsNamed(handle.model, row.part)[1]
		if host then
			local part = Instance.new("Part")
			part.Name = LID_NAME
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Material = Enum.Material.SmoothPlastic
			part.Color = Theme.Hex(row.color)
			part.Transparency = 1
			part.Size = Vector3.new(BlinkCube.Thick, BlinkCube.Thick, BlinkCube.Thick)
			-- An open lid waits inside its host: left at the origin it stretched the model's bounding box by tens of studs, and
			-- SpeciesFx hangs its body regions on those bounds (feet and motes stood 3 studs off the alien, 2026-12-15).
			part.CFrame = host.CFrame
			part.Parent = handle.model -- not under the host: a part's children count as that part by name (partsNamed here and in SpeciesFx)
			local at = CUBE_PART_TURN:VectorToObjectSpace(Vector3.new(row.spot[1], row.spot[2], row.spot[3]))
			table.insert(handle.lids, { host = host, part = part, at = at, w = row.size[1], h = row.size[2] })
		end
	end
end

local function hideLids(handle: Handle)
	if handle.lidShare ~= 0 then
		handle.lidShare = 0
		local thick = BlinkCube.Thick
		for _, lid in ipairs(handle.lids) do
			lid.part.Transparency = 1
			lid.part.Size = Vector3.new(thick, thick, thick)
			lid.part.CFrame = lid.host.CFrame -- back inside the host, so the model's bounds are the alien's
		end
	end
end

-- Shuts the lids on the blink's clock: each lid drops from the eye's top edge (half, then whole, then half), following its host
-- part's CFrame and size as posed this frame. Hidden on a silhouette and with its host.
local function lidStep(handle: Handle, now: number)
	local lids = handle.lids
	if #lids == 0 then
		return
	end
	local share = RigMath.LidShare(now, handle.offset, BlinkCube.Every, BlinkCube.Length, BlinkCube.Half)
	if Flags.Round19C and MoopCurious.species[handle.speciesId] then
		-- two quick blinks when it notices the player (WildBehavior stamps CuriousAt)
		local at = handle.model:GetAttribute("CuriousAt")
		local share2 = handle.model:GetAttribute("CuriousShare")
		if typeof(at) == "number" and typeof(share2) == "number" and share2 > 0 then
			for _, offsetSeconds in ipairs(MoopCurious.rig.blinkAt) do
				local e = (now - at - offsetSeconds) / MoopCurious.rig.blinkSeconds
				if e >= 0 and e <= 1 then
					share = math.max(share, math.sin(e * math.pi))
				end
			end
		end
	end
	if share <= 0 or handle.model:GetAttribute(SHADOWED) == true then
		hideLids(handle)
		return
	end
	handle.lidShare = share
	local k = handle.model:GetScale() / handle.scale0
	local thick = BlinkCube.Thick * k
	for _, lid in ipairs(lids) do
		local size = lid.host.Size
		local height = lid.h * size.Y
		-- toward the face is the host's own +Z (the half turn): out by Proud, and up so the lid's top stays on the eye's top
		local offset = Vector3.new(lid.at.X * size.X, lid.at.Y * size.Y + height * (1 - share) / 2, lid.at.Z * size.Z + BlinkCube.Proud * k + thick / 2)
		lid.part.Size = Vector3.new(lid.w * size.X, height * share, thick)
		lid.part.CFrame = lid.host.CFrame * CFrame.new(offset)
		lid.part.Transparency = lid.host.Transparency
	end
end

local function fireFlourish(handle: Handle)
	-- the species' effects play their flourish on the rig's beat (SpeciesFx then stands its own timer down, so the two never double)
	SpeciesFx.Flourish(handle.model, handle.speciesId)
	for _, callback in ipairs(listeners) do
		task.spawn(callback, handle.model, handle.speciesId)
	end
end

local function faceStep(handle: Handle, now: number, still: boolean, pivot: CFrame, k: number, rootCF: CFrame?, rootPose: Types.RigPose)
	local face = handle.row.face
	local plate = handle.face
	if not face or not plate then
		return
	end
	local frame = RigMath.FaceFrame(face, now, handle.offset)
	if still and frame ~= face.half and frame ~= face.closed then
		frame = face.open
	end
	local image = handle.faceImage
	if image then
		local gui = handle.faceGui
		if gui then
			gui.Enabled = handle.model:GetAttribute(SHADOWED) ~= true
		end
		if frame ~= handle.faceFrame then
			handle.faceFrame = frame
			local x, y = RigMath.FrameOffset(face, frame)
			image.ImageRectOffset = Vector2.new(x, y)
		end
		if rootCF then
			local cf, size = applyPose(rootPose, Vector3.zero, handle.studs * k, scaled(plate.rest, k), plate.size * k)
			setPart(plate.part, pivot * cf, size)
		end
		return
	end
	-- no flipbook yet: the blink squashes the plate's height
	local share = RigMath.FallbackShare(face, frame, Rigs.Budget.FallbackHalf, Rigs.Budget.FallbackClosed)
	local rest, size = scaled(plate.rest, k), plate.size * k
	local cf = rest
	if rootCF then
		cf, size = applyPose(rootPose, Vector3.zero, handle.studs * k, rest, size)
	end
	setPart(plate.part, pivot * cf, Vector3.new(size.X, size.Y * share, size.Z))
end

local function step(handle: Handle, now: number, still: boolean)
	local row = handle.row
	local model = handle.model
	local pivot = model:GetPivot()
	local k = model:GetScale() / handle.scale0
	local studs = handle.studs * k
	if still then
		restPose(handle)
		faceStep(handle, now, true, pivot, k, nil, handle.rootPose)
		lidStep(handle, now) -- the blink stays under Reduced Motion, as the face plate's does
		handle.inFlourish = false
		return
	end
	handle.atRest = false
	local flourish = row.flourish
	local elapsed = if flourish then RigMath.FlourishElapsed(flourish, now, handle.offset) else -1
	local forcedAt = handle.forcedAt
	if flourish and forcedAt then
		if now - forcedAt < flourish.length then
			elapsed = now - forcedAt -- a flourish asked for by PlayFlourish runs its whole length from that moment
		else
			handle.forcedAt = nil
		end
	end
	if elapsed >= 0 and not handle.inFlourish then
		fireFlourish(handle)
	end
	handle.inFlourish = elapsed >= 0
	local rootPose = handle.rootPose
	RigMath.Reset(rootPose)
	for _, clip in ipairs(row.root) do
		RigMath.Accumulate(rootPose, clip, now, handle.offset)
	end
	if flourish and elapsed >= 0 then
		for _, move in ipairs(flourish.moves) do
			if move.part == "root" then
				RigMath.AccumulateMove(rootPose, move, elapsed)
			end
		end
	end
	local machine = handle.machine
	if machine then
		local state, t01 = machine.Current(now)
		local o = AlienStateMath.Overlay(state, t01, handle.family, handle.offset3)
		local rise = o.dy * row.height -- studs of height to data studs
		rootPose.py += rise
		rootPose.sy *= 1 + o.squash
		rootPose.sx *= 1 - o.squash * 0.5
		rootPose.sz *= 1 - o.squash * 0.5
		rootPose.rx += math.rad(o.pitch)
		rootPose.rz += math.rad(o.roll)
		rootPose.ry += math.rad(o.yaw)
	end
	-- Round 19C: a curious Moop (WildBehavior writes the model attribute CuriousShare, 0 to 1, and CuriousAt, the os.clock() it noticed):
	-- a quick stretch up about its feet when it notices and a head tilt; the leaves lean in the movers below, the blinks in lidStep.
	local curious = 0
	local curiousAt = 0
	if Flags.Round19C and MoopCurious.species[handle.speciesId] then
		local share = model:GetAttribute("CuriousShare")
		if typeof(share) == "number" and share > 0 then
			curious = share
			local at = model:GetAttribute("CuriousAt")
			curiousAt = if typeof(at) == "number" then at else now
			local rig = MoopCurious.rig
			local t = math.clamp((now - curiousAt) / MoopCurious.body.hopSeconds, 0, 1)
			rootPose.sy *= 1 + rig.squashShare * math.sin(t * math.pi) * curious
			rootPose.sx *= 1 - rig.squashShare * 0.5 * math.sin(t * math.pi) * curious
			rootPose.sz *= 1 - rig.squashShare * 0.5 * math.sin(t * math.pi) * curious
		end
	end
	local rootCF: CFrame? = if handle.rootMoves then CFrame.identity else nil
	for _, mover in ipairs(handle.movers) do
		local pose = mover.pose
		RigMath.Reset(pose)
		for _, clip in ipairs(mover.clips) do
			RigMath.Accumulate(pose, clip, now, handle.offset)
		end
		if curious > 0 then
			local rig = MoopCurious.rig
			if mover.name == "leafL" then
				pose.rz += math.rad(rig.leafTiltDegrees) * curious
			elseif mover.name == "leafR" then
				pose.rz += math.rad(rig.leafTiltDegrees * rig.leafRatio) * curious
			end
		end
		if flourish and elapsed >= 0 then
			for _, move in ipairs(flourish.moves) do
				if move.part == mover.name then
					RigMath.AccumulateMove(pose, move, elapsed)
				end
			end
		end
		local perk, perkAt = mover.perk, handle.perkAt
		if perk and perkAt then
			RigMath.AccumulateMove(pose, perk, now - perkAt)
		end
		local around = mover.pivot * studs
		for _, j in ipairs(mover.joints) do
			local cf, size = applyPose(pose, around, studs, scaled(j.rest, k), j.size * k)
			if rootCF then
				cf, size = applyPose(rootPose, Vector3.zero, studs, cf, size)
			end
			setPart(j.part, pivot * cf, size)
		end
	end
	if rootCF then
		for _, j in ipairs(handle.body) do
			local cf, size = applyPose(rootPose, Vector3.zero, studs, scaled(j.rest, k), j.size * k)
			setPart(j.part, pivot * cf, size)
		end
	end
	faceStep(handle, now, false, pivot, k, rootCF, rootPose)
	lidStep(handle, now)
end

-- Ranks the ranked handles nearest first (on screen, within the distance) and switches the rest to their rest pose.
local function recheck()
	local camera = Workspace.CurrentCamera
	table.clear(distances)
	for i, handle in ipairs(handles) do
		local d = math.huge
		if not handle.always and camera and handle.model.Parent then
			local at = handle.model:GetPivot().Position
			local _, onScreen = camera:WorldToViewportPoint(at)
			if onScreen then
				d = (at - camera.CFrame.Position).Magnitude
			end
		end
		distances[i] = d
	end
	RigMath.PickNearest(distances, budgetCap(), Rigs.Budget.Distance, picked, order)
	for i, handle in ipairs(handles) do
		local on = handle.always or picked[i] == true
		if handle.active and not on then
			restPose(handle)
			hideLids(handle)
			handle.inFlourish = false
		end
		local machine = handle.machine
		if machine and on and not handle.active then
			machine.Markers(os.clock()) -- beats that fell while it was off screen are not replayed
		end
		handle.active = on
	end
end

local function onRender()
	local now = os.clock()
	if now - lastRecheck >= Rigs.Budget.RecheckSeconds then
		lastRecheck = now
		recheck()
	end
	local still = Prefs.ReducedMotion()
	for _, handle in ipairs(handles) do
		if handle.active and handle.model.Parent then
			local machine = handle.machine
			if machine and #markerListeners > 0 then
				for _, marker in ipairs(machine.Markers(now)) do
					for _, callback in ipairs(markerListeners) do
						task.spawn(callback, handle.model, handle.speciesId, marker)
					end
				end
			end
			step(handle, now, still)
		end
	end
end

local function release(handle: Handle)
	if byModel[handle.model] ~= handle then
		return
	end
	byModel[handle.model] = nil
	local at = table.find(handles, handle)
	if at then
		table.remove(handles, at)
	end
	local conn = handle.destroying
	if conn then
		conn:Disconnect()
	end
	handle.machine = nil -- the state machine and its pending beats go with the model
	for _, lid in ipairs(handle.lids) do
		lid.part:Destroy()
	end
	table.clear(handle.lids)
	if handle.model.Parent then
		restPose(handle)
	end
	if #handles == 0 and renderConn then
		renderConn:Disconnect()
		renderConn = nil
	end
end

-- Plays `speciesId`'s rig on `model` (a fresh clone from Models.Clone, at its rest pose) until the model is destroyed or the returned
-- cleanup is called. A species with no row, or a model in which no moving part and no face plate is found (an old blockout), gets a
-- no-op. Attaching the same model again replaces the first.
function RigAnimator.Attach(model: Model, speciesId: string, opts: Options?): () -> ()
	local candidateVariant = model:GetAttribute("CandidateModel")
	local row: Types.RigRow? = RigSource.Row(speciesId, model:GetAttribute(CUBE_MODEL) == true, if typeof(candidateVariant) == "string" then candidateVariant else nil) -- the cube row only for a model the server marked as a cube one
	if model:GetAttribute(Rigs19B.Attribute) == true and Rigs19B.Species[speciesId] ~= nil then
		row = Rigs19B.Species[speciesId] -- a Round 19B model (tools/alien3d): its own groups and pivots
	end
	if model:GetAttribute(Rigs19C.Attribute) == true and Rigs19C.Species[speciesId] ~= nil then
		row = Rigs19C.Species[speciesId] -- a Round 19C model: the revised rows
	end
	if row and Flags.Round19C and MoopCurious.groundedIdle.enabled and MoopCurious.species[speciesId] == true and model:GetAttribute(Rigs19C.Attribute) ~= true then
		-- the 19C behaviour on the 19B geometry: same groups (leafL, leafR, legs, EyeR/EyeL lids), but a grounded idle (the 19C root squash
		-- instead of the 19B root bob, which lifts the feet). The 19B look is untouched.
		local grounded = Rigs19C.Species[speciesId]
		if grounded then
			local copy = table.clone(row)
			copy.root = grounded.root
			row = copy
		end
	end
	if not row then
		return noop
	end
	local previous = byModel[model]
	if previous then
		release(previous)
	end
	local pivot = model:GetPivot()
	local fx = Effects.Species[speciesId]
	local leave: { [BasePart]: boolean } = {}
	if fx and fx.idle.parts then
		for _, name in ipairs(fx.idle.parts) do
			for _, part in ipairs(partsNamed(model, name)) do
				leave[part] = true -- SpeciesFx swings these
			end
		end
	end
	local taken: { [BasePart]: boolean } = {}
	local movers: { Mover } = {}
	local height = model:GetExtentsSize().Y
	local studs = if row.height > 0 then height / row.height else 1
	for _, def in ipairs(row.parts) do
		local joints: { Joint } = {}
		for _, part in ipairs(partsNamed(model, def.name)) do
			if not leave[part] and not taken[part] then
				taken[part] = true
				table.insert(joints, joint(pivot, part))
			end
		end
		if #joints > 0 then
			table.insert(movers, {
				name = def.name,
				pivot = Vector3.new(def.pivot[1], def.pivot[2], def.pivot[3]),
				clips = def.clips,
				joints = joints,
				pose = RigMath.NewPose(),
				perk = nil,
			})
		end
	end
	local face: Joint? = nil
	local rowFace = row.face
	if rowFace then
		local plates = partsNamed(model, rowFace.part)
		if #plates > 0 then
			face = joint(pivot, plates[1])
			taken[plates[1]] = true
		end
	end
	if #movers == 0 and not face then
		return noop -- an old blockout: none of the rig's parts are there
	end
	local rootMoves = #row.root > 0 or Flags.AlienStates -- states move the whole body
	local flourish = row.flourish
	if flourish then
		for _, move in ipairs(flourish.moves) do
			if move.part == "root" then
				rootMoves = true
			end
		end
	end
	local body: { Joint } = {}
	if rootMoves then
		for _, descendant in ipairs(model:GetDescendants()) do
			if descendant:IsA("BasePart") and not taken[descendant] and not leave[descendant] and descendant.Name ~= FX_ANCHOR then
				table.insert(body, joint(pivot, descendant))
			end
		end
	end
	local handle: Handle = {
		model = model,
		speciesId = speciesId,
		row = row,
		always = opts ~= nil and opts.always == true,
		offset = rng:NextNumber(),
		scale0 = model:GetScale(),
		studs = studs,
		movers = movers,
		body = body,
		rootMoves = rootMoves,
		rootPose = RigMath.NewPose(),
		face = face,
		faceImage = nil,
		faceGui = nil,
		faceFrame = -1,
		lids = {},
		lidShare = 0,
		active = false,
		atRest = true,
		inFlourish = false,
		forcedAt = nil,
		perkAt = nil,
		destroying = nil,
		machine = nil,
		family = StatesData.Family[speciesId] or StatesData.DefaultFamily,
		offset3 = { dy = 0, squash = 0, pitch = 0, roll = 0, yaw = 0 },
	}
	if Flags.AlienStates then
		handle.machine = AlienStateMath.New(handle.family)
	end
	if face and rowFace then
		buildFlipbook(handle, rowFace, face.part)
	end
	if model:GetAttribute(CUBE_MODEL) == true then
		buildLids(handle)
	end
	byModel[model] = handle
	table.insert(handles, handle)
	handle.destroying = model.Destroying:Connect(function()
		release(handle)
	end)
	lastRecheck = -math.huge -- rank on the next frame
	if not renderConn then
		renderConn = RunService.RenderStepped:Connect(onRender)
	end
	return function()
		release(handle)
	end
end

-- Starts `model`'s flourish now, off its timer (the reveal's hero beat). Returns false when the model is not animated or its
-- species has no flourish (Commons and Uncommons). The rig's own timer carries on afterwards; a timed flourish that falls inside
-- this one is absorbed by it.
function RigAnimator.PlayFlourish(model: Model): boolean
	local handle = byModel[model]
	if not handle or not handle.row.flourish then
		return false
	end
	handle.forcedAt = os.clock()
	handle.inFlourish = false -- so the effects fire on this beat
	return true
end

-- Whether a moving part's name is one that perks (data/Spectacle PerkParts, by prefix, any case).
local function perks(name: string): boolean
	local lower = string.lower(name)
	for _, prefix in ipairs(SpectacleData.PerkParts) do
		if string.sub(lower, 1, #prefix) == prefix then
			return true
		end
	end
	return false
end

-- The notice: `model`'s ears, antennae, crest and tail (data/Spectacle PerkParts) flare out by `degrees` and back over
-- Spectacle.Look.PerkSeconds, each on the axis of its own first clip and mirrored with it (a left ear the other way). Returns false
-- when the model is not animated or has no such part.
function RigAnimator.Perk(model: Model, degrees: number): boolean
	local handle = byModel[model]
	if not handle or degrees == 0 then
		return false
	end
	local any = false
	for _, mover in ipairs(handle.movers) do
		if perks(mover.name) then
			local clip = mover.clips[1]
			local axis: Types.RigAxis = if clip then clip.axis else "z"
			local sign = if clip and clip.amp < 0 then -1 elseif string.sub(mover.name, -1) == "L" then -1 else 1
			mover.perk = { part = mover.name, kind = "flare", amp = degrees * sign, axis = axis, at = 0, length = SpectacleData.Look.PerkSeconds }
			any = true
		end
	end
	if any then
		handle.perkAt = os.clock()
	end
	return any
end

-- Asks for presentation state `state` on `model` (data/AlienStates). True when the machine took it (priority and interruption rules in
-- AlienStateMath); false for a model that is not animated, an unknown state, a lower priority than the current one, or the flag off.
function RigAnimator.SetState(model: Model, state: string): boolean
	if not Flags.AlienStates then
		return false
	end
	local handle = byModel[model]
	local machine = handle and handle.machine
	if not machine then
		return false
	end
	return machine.Request(state, os.clock())
end

-- The state `model` is in now, or nil (flag off, or the model is not animated).
function RigAnimator.GetState(model: Model): string?
	if not Flags.AlienStates then
		return nil
	end
	local handle = byModel[model]
	local machine = handle and handle.machine
	if not machine then
		return nil
	end
	return (machine.Current(os.clock()))
end

-- Calls `callback(model, speciesId, marker)` for each beat (Footstep, WorkContact, Signature, CapturePeak, CaptureEnd) an animated
-- alien's state crosses. Returns the disconnect. Nothing fires with the flag off.
function RigAnimator.OnMarker(callback: (Model, string, string) -> ()): () -> ()
	table.insert(markerListeners, callback)
	return function()
		local at = table.find(markerListeners, callback)
		if at then
			table.remove(markerListeners, at)
		end
	end
end

-- Dev aid (Studio chat /state <name>; flag on only): every animated alien within StatesData.DevRadius studs of the local character
-- is asked for the state the server's dev command named. The remote exists only with the flag on and carries no outcome.
function RigAnimator.StartDev()
	if not Flags.AlienStates or devConn then
		return
	end
	task.spawn(function()
		local event = Net.event("DevAlienState")
		devConn = event.OnClientEvent:Connect(function(state: any)
			local character = Players.LocalPlayer.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if type(state) ~= "string" or not root or not root:IsA("BasePart") then
				return
			end
			for _, handle in ipairs(handles) do
				local machine = handle.machine
				if machine and handle.model.Parent and (handle.model:GetPivot().Position - root.Position).Magnitude <= StatesData.DevRadius then
					machine.Cancel(os.clock()) -- the dev aid shows any state after any other, whatever their priorities
					machine.Request(state, os.clock())
				end
			end
		end)
	end)
end

-- Read-only counts for the Studio /perf command: aliens attached, and of those how many are animating now.
function RigAnimator.Counts(): (number, number)
	local active = 0
	for _, handle in ipairs(handles) do
		if handle.active then
			active += 1
		end
	end
	return #handles, active
end

-- Calls `callback(model, speciesId)` whenever an animated alien's flourish begins (the hook effects hang a burst on). Returns the
-- disconnect.
function RigAnimator.OnFlourish(callback: (Model, string) -> ()): () -> ()
	table.insert(listeners, callback)
	return function()
		local at = table.find(listeners, callback)
		if at then
			table.remove(listeners, at)
		end
	end
end

return RigAnimator
