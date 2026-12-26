--!strict
-- StarterPlayerScripts.Client.World.Waypoint: one floating marker over whatever the caller points at
-- (the tutorial's next target). A client-only invisible anchored part under Workspace.ClientWaypoint
-- (made with Instance.new on the client, so nothing here replicates) carries a BillboardGui that is
-- always on top and never culled by distance: the glyph in the Featured colour bobbing gently, the
-- label beneath in white outlined text, and under it the distance to the player's HumanoidRootPart.
-- The part follows the caller's getPosition closure every FOLLOW_SECONDS and hides while it answers
-- nil, so a target that is collected, caught or not yet spawned hands the marker on without the
-- caller doing anything. Target() hands the compass strip (UI/Compass) the position the marker last
-- followed and its label. Pure presentation: nothing here decides what is pointed at.
-- Playtest 1 (2026-11-05, "put arrows pointing where to go"; numbers in data/Hud Waypoint): through the
-- loud tutorial steps (Show's `loud`, HudStages.Loud) the billboard is LoudScale bigger; and whenever the
-- target is off the screen (behind the camera, or outside the Edge rectangle) a screen arrow at the edge
-- of that rectangle turns toward it with the distance under it, so the way to go is always on screen.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local HudData = require(Shared:WaitForChild("data"):WaitForChild("Hud"))
local HudStages = require(Shared:WaitForChild("HudStages"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local GreetData = require(Shared:WaitForChild("data"):WaitForChild("Greet"))
local GreetMath = require(Shared:WaitForChild("GreetMath"))
local Builder = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Builder"))
local LabelGate = require(script.Parent:WaitForChild("LabelGate"))

local Waypoint = {}

local FOLLOW_SECONDS = 0.25 -- the marker re-reads its target and the distance this often
local FOLDER_NAME = "ClientWaypoint"
local BOB_SECONDS = 0.6 -- half a bob (down or up)
local BOB_SCALE = 0.1 -- the glyph bobs this far, in billboard height
local GLYPH_H = 0.42 -- of the billboard; the label and the distance share the rest
local LABEL_Y = 0.46
local LABEL_H = 0.32
local DISTANCE_Y = 0.78
local DISTANCE_H = 0.22
local EDGE_DISPLAY_ORDER = 15 -- the screen arrow: over the HUD (10), under the modal screens (20)
local EDGE_GLYPH_H = 0.7 -- of the arrow's box; the distance line under it

local localPlayer = Players.LocalPlayer

local part: Part? = nil
local billboard: BillboardGui? = nil
local glyph: TextLabel? = nil
local bob: Tween? = nil
local labelText: TextLabel? = nil
local distanceText: TextLabel? = nil
local shown = false
local followed: Vector3? = nil -- where the marker last stood (nil while the target answers nil)
local shownLabel: string? = nil -- the label of the current Show
local generation = 0 -- each Show starts a new follow loop; Clear and a later Show retire the old one
local loudNow = false -- the current Show is a loud step's
local handedOff = false -- Round 16 (Flags.FieldHud): the billboard is hidden because the player is close to the alien it points at (its nameplate takes over)

local edgeGui: ScreenGui? = nil
local DISTANCE_WIDTH = 1.6 -- the edge arrow's distance line, as a multiple of the arrow box's width
local edgeBox: Frame? = nil
local edgeGlyph: TextLabel? = nil
local edgeDistance: TextLabel? = nil

local function rootPosition(): Vector3?
	local character = localPlayer.Character
	if not character then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position
	end
	return nil
end

-- The billboard's size in studs for the current Show (data/Hud Waypoint; LoudScale bigger through the loud steps).
local function billboardSize(): UDim2
	local data = HudData.Waypoint
	local scale = if loudNow then data.LoudScale else 1
	return UDim2.fromScale(data.WidthStuds * scale, data.HeightStuds * scale)
end

-- Builds the part and its billboard once; later Shows reuse them.
local function ensureBuilt(): (Part, BillboardGui)
	local existingPart, existingBillboard = part, billboard
	if existingPart and existingBillboard then
		return existingPart, existingBillboard
	end

	local created = Instance.new("Folder")
	created.Name = FOLDER_NAME
	created.Parent = Workspace

	local marker = Instance.new("Part")
	marker.Name = "Marker"
	marker.Anchored = true
	marker.CanCollide = false
	marker.CanQuery = false
	marker.CanTouch = false
	marker.CastShadow = false
	marker.Transparency = 1
	marker.Size = Vector3.one
	marker.Parent = created
	part = marker

	local gui = Instance.new("BillboardGui")
	gui.Name = "Waypoint"
	gui.Adornee = marker
	gui.Size = billboardSize()
	gui.StudsOffsetWorldSpace = Vector3.new(0, HudData.Waypoint.LiftStuds, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = math.huge -- visible from anywhere on the floor
	gui.LightInfluence = 0
	gui.ResetOnSpawn = false
	gui.Enabled = false

	local arrow = Builder.label({
		parent = gui,
		name = "Glyph",
		text = Strings.UI_WAYPOINT_GLYPH,
		textSize = Theme.TextSize.Reveal,
		color = Theme.Colors.Featured,
		position = UDim2.fromScale(0.5, 0),
		size = UDim2.fromScale(1, GLYPH_H),
		anchor = Vector2.new(0.5, 0),
	})
	glyph = arrow
	bob = TweenService:Create(
		arrow,
		TweenInfo.new(BOB_SECONDS, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Position = UDim2.fromScale(0.5, BOB_SCALE) }
	)
	labelText = Builder.label({
		parent = gui,
		name = "Label",
		text = "",
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(0, LABEL_Y),
		size = UDim2.fromScale(1, LABEL_H),
	})
	distanceText = Builder.label({
		parent = gui,
		name = "Distance",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0, DISTANCE_Y),
		size = UDim2.fromScale(1, DISTANCE_H),
	})
	gui.Parent = marker
	billboard = gui

	-- The screen-edge arrow: a square box (the glyph, turned toward the target) with the distance line under it, hidden until the
	-- target leaves the screen. Scale only; the box keeps its size through an aspect constraint.
	local edge = HudData.Waypoint.Edge
	local screen = Builder.screen("WaypointEdge", EDGE_DISPLAY_ORDER)
	screen.Enabled = false
	edgeGui = screen
	local box = Builder.frame({
		parent = screen,
		name = "Arrow",
		position = UDim2.fromScale(0.5, edge.Top),
		size = UDim2.fromScale(edge.Size, edge.Size + edge.DistanceHeight),
		anchor = Vector2.new(0.5, 0.5),
	})
	edgeBox = box
	edgeGlyph = Builder.label({
		parent = box,
		name = "Glyph",
		text = Strings.UI_WAYPOINT_GLYPH,
		textSize = Theme.TextSize.Reveal,
		color = Theme.Colors.Featured,
		position = UDim2.fromScale(0.5, 0),
		size = UDim2.fromScale(1, EDGE_GLYPH_H),
		anchor = Vector2.new(0.5, 0),
	})
	edgeDistance = Builder.label({
		parent = box,
		name = "Distance",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, EDGE_GLYPH_H),
		size = UDim2.fromScale(DISTANCE_WIDTH, 1 - EDGE_GLYPH_H),
		anchor = Vector2.new(0.5, 0),
	})
	return marker, gui
end

-- Round 16 (Flags.FieldHud): one marker for the tutorial alien. Whether `target` is where a wild part reserved for the local player stands
-- (the tutorial's trainee), so the billboard can give way to that alien's nameplate once the player is close (data/Greet Markers).
local function targetsTrainee(target: Vector3): boolean
	local world = Workspace:FindFirstChild("World")
	local wild = if world then world:FindFirstChild("Wild") else nil
	if not wild then
		return false
	end
	local tolerance = GreetData.Markers.TargetTolerance
	for _, child in ipairs(wild:GetChildren()) do
		if child:IsA("BasePart") and child:GetAttribute("ReservedFor") == localPlayer.UserId and (child.Position - target).Magnitude <= tolerance then
			return true
		end
	end
	return false
end

-- Moves the marker to the target (or hides it while there is none) and refreshes the distance line.
local function follow(getPosition: () -> Vector3?)
	local marker, gui = part, billboard
	if not marker or not gui then
		return
	end
	local target = getPosition()
	followed = target
	if not target then
		LabelGate.Set(gui, false)
		return
	end
	marker.CFrame = CFrame.new(target)
	local at = rootPosition()
	local near = false
	if Flags.FieldHud and at then
		local dx, dz = target.X - at.X, target.Z - at.Z
		local flat = math.sqrt(dx * dx + dz * dz)
		local markers = GreetData.Markers
		if flat > markers.ReturnStuds then
			handedOff = false -- far: no scan at all
		else
			handedOff = GreetMath.Within(handedOff, flat, markers.HandoffStuds, markers.ReturnStuds) and targetsTrainee(target)
		end
		near = handedOff
	else
		handedOff = false
	end
	LabelGate.Set(gui, not near)
	local distance = distanceText
	if distance then
		if at then
			distance.Text = Strings.WAYPOINT_DISTANCE:format(math.floor((target - at).Magnitude))
			distance.Visible = true
		else
			distance.Visible = false
		end
	end
end

-- The screen arrow: where the target projects on the screen, and whether that is on it. Off screen (or behind the camera) the
-- arrow stands where the ray from the screen's centre toward the target meets the Edge rectangle, turned to point along it; on
-- screen it hides (the billboard is in view). Camera and gui pixels agree because the gui ignores the inset.
local function placeEdge()
	local screen, box, arrow, distanceLabel = edgeGui, edgeBox, edgeGlyph, edgeDistance
	if not screen or not box or not arrow or not distanceLabel then
		return
	end
	local target = followed
	local camera = Workspace.CurrentCamera
	local size = screen.AbsoluteSize
	if not shown or not target or not camera or size.X <= 0 or size.Y <= 0 then
		screen.Enabled = false
		return
	end
	local edge = HudData.Waypoint.Edge
	-- WorldToViewportPoint's second result is "on screen", not "in front": the depth (Z) says which side of the camera it is.
	-- Reading it as "in front" mirrored the arrow for a target ahead but off to a side (job 81, 2026-12-01).
	local point = camera:WorldToViewportPoint(target)
	local inFront = point.Z > 0
	local px, py = point.X / size.X, point.Y / size.Y
	-- the rectangle is not centred: its left side stands further in, clear of the left column of buttons
	-- The box is centred on the rectangle's edge, and its distance line is wider than the glyph (DISTANCE_WIDTH of it), so the
	-- left side stands half that line further in: the arrow clears the left column (phone pass 2026-12-19: it drew over Shop,
	-- Starter and Aliens on an iPhone SE and a 16 Pro Max).
	local boxH = HudStages.AtLeast(edge.Size, edge.MinPx, size.Y)
	local boxW = boxH * size.Y / size.X
	local left, right = edge.InsetLeft + boxW * DISTANCE_WIDTH / 2, 1 - edge.Inset - boxW / 2
	if inFront and px >= left and px <= right and py >= edge.Top and py <= edge.Bottom then
		screen.Enabled = false
		return
	end
	-- Round 16, seen in Studio: with the tutorial alien 10 studs away and low on the screen (outside the Edge rectangle, but in view)
	-- the arrow stood on top of the alien it pointed at. While the billboard has handed off to the alien's own nameplate and the
	-- alien is anywhere in view, the arrow has nothing to add.
	if handedOff and inFront and px >= 0 and px <= 1 and py >= 0 and py <= 1 then
		screen.Enabled = false
		return
	end
	-- the direction from the rectangle's centre, in pixels (a target behind the camera projects mirrored: flip it)
	local centreX, centreY = (left + right) / 2, (edge.Top + edge.Bottom) / 2
	local dx, dy = point.X - centreX * size.X, point.Y - centreY * size.Y
	if not inFront then
		dx, dy = -dx, -dy
	end
	if dx * dx + dy * dy < 1e-6 then
		dy = 1
	end
	-- the ray meets the rectangle: the smaller of the two scales that reach a side
	local sx, sy = dx / size.X, dy / size.Y
	local halfW, halfH = (right - left) / 2, (edge.Bottom - edge.Top) / 2
	local t = math.huge
	if math.abs(sx) > 1e-9 then
		t = math.min(t, halfW / math.abs(sx))
	end
	if math.abs(sy) > 1e-9 then
		t = math.min(t, halfH / math.abs(sy))
	end
	if t == math.huge then
		screen.Enabled = false
		return
	end
	box.Position = UDim2.fromScale(centreX + sx * t, centreY + sy * t)
	box.Size = UDim2.fromScale(boxW, boxH + edge.DistanceHeight)
	-- the glyph points down at rest; turn it so it points along the direction (clockwise degrees)
	arrow.Rotation = math.deg(math.atan2(-dx, dy))
	local at = rootPosition()
	if at then
		distanceLabel.Text = Strings.WAYPOINT_DISTANCE:format(math.floor((target - at).Magnitude))
		distanceLabel.Visible = true
	else
		distanceLabel.Visible = false
	end
	screen.Enabled = true
end

-- Public API -------------------------------------------------------------

-- Points the marker at whatever getPosition answers, re-read every FOLLOW_SECONDS (nil hides it),
-- with `label` under the glyph. A second Show replaces the first. `loud` (HudStages.Loud: the first
-- tutorial steps) makes the billboard LoudScale bigger.
local lastGet: (() -> Vector3?)? = nil -- the current Show's arguments, kept so Pulse can hand the marker back
local lastLabel: string? = nil
local lastLoud = false

function Waypoint.Show(getPosition: () -> Vector3?, label: string, loud: boolean?)
	lastGet, lastLabel, lastLoud = getPosition, label, loud == true
	loudNow = loud == true
	local _, gui = ensureBuilt()
	gui.Size = billboardSize()
	generation += 1
	local mine = generation
	shown = true
	shownLabel = label
	local text = labelText
	if text then
		text.Text = label
	end
	local arrow = glyph
	if arrow then
		arrow.Position = UDim2.fromScale(0.5, 0)
	end
	local tween = bob
	if tween then
		tween:Play()
	end
	follow(getPosition)
	placeEdge()
	task.spawn(function()
		while generation == mine and shown do
			task.wait(FOLLOW_SECONDS)
			if generation == mine and shown then
				follow(getPosition)
			end
		end
	end)
	task.spawn(function()
		local edge = HudData.Waypoint.Edge
		while generation == mine and shown do
			placeEdge()
			task.wait(edge.Seconds)
		end
	end)
end

function Waypoint.Clear()
	lastGet, lastLabel, lastLoud = nil, nil, false
	generation += 1
	shown = false
	followed = nil
	shownLabel = nil
	handedOff = false
	local gui = billboard
	if gui then
		LabelGate.Set(gui, false)
	end
	local screen = edgeGui
	if screen then
		screen.Enabled = false
	end
	local tween = bob
	if tween then
		tween:Cancel()
	end
end

-- Round 19A: points the marker (and its edge arrow) at `getPosition` for `seconds`, loud, then hands it back to whatever it pointed at before
-- (or clears it). A Show or Clear from anyone else in between wins: the pulse then does not touch the marker when it ends.
function Waypoint.Pulse(getPosition: () -> Vector3?, label: string, seconds: number)
	local before, beforeLabel, beforeLoud = lastGet, lastLabel, lastLoud
	Waypoint.Show(getPosition, label, true)
	local mine = generation
	task.delay(seconds, function()
		if generation ~= mine then
			return
		end
		if before and beforeLabel then
			Waypoint.Show(before, beforeLabel, beforeLoud)
		else
			Waypoint.Clear()
		end
	end)
end

function Waypoint.IsShown(): boolean
	return shown
end

-- The position the marker last followed and its label while a marker is shown and its target stands
-- somewhere; nil, nil otherwise (cleared, or the target answered nil on the last follow).
function Waypoint.Target(): (Vector3?, string?)
	local at = followed
	if shown and at then
		return at, shownLabel
	end
	return nil, nil
end

-- World lookups ------------------------------------------------------------
-- Attribute scans over the server's folders, so callers need no renderer. Non-yielding: a folder that
-- has not arrived yet simply answers nil.

-- The wild part the server reserved for the local player (ReservedFor = UserId) of the given species,
-- or nil while none stands. The tutorial's trainee aliens are placed this way.
function Waypoint.FindReservedSpawn(species: string): Part?
	local world = Workspace:FindFirstChild("World")
	local wild = if world then world:FindFirstChild("Wild") else nil
	if not wild then
		return nil
	end
	local userId = localPlayer.UserId
	for _, child in ipairs(wild:GetChildren()) do
		if child:IsA("Part") and child:GetAttribute("SpeciesId") == species and child:GetAttribute("ReservedFor") == userId then
			return child
		end
	end
	return nil
end

-- The nearest available node part (Available ~= false) yielding the given material, measured from
-- the local character, or the first one found without a character. Nil while none stands.
function Waypoint.FindNearestNode(materialId: string): Part?
	local world = Workspace:FindFirstChild("World")
	local materials = if world then world:FindFirstChild("Materials") else nil
	if not materials then
		return nil
	end
	local at = rootPosition()
	local best: Part? = nil
	local bestDistance = math.huge
	for _, child in ipairs(materials:GetChildren()) do
		if not child:IsA("Part") or child:GetAttribute("MaterialId") ~= materialId or child:GetAttribute("Available") == false then
			continue
		end
		if not at then
			return child
		end
		local distance = (child.Position - at).Magnitude
		if Flags.FieldHud then
			-- A node up a cliff is the worse choice when another stands on level ground: a climb counts as extra distance.
			distance += math.max(0, child.Position.Y - at.Y) * HudData.Waypoint.WildClimbPenalty
		end
		if distance < bestDistance then
			best = child
			bestDistance = distance
		end
	end
	return best
end

-- The nearest wild alien the local player may catch (unreserved, or reserved for them), measured from the local character;
-- nil while none stands. The tutorial's "catch a few more" step points here (playtest round 4: that step had no marker).
function Waypoint.FindNearestWild(): Part?
	local world = Workspace:FindFirstChild("World")
	local wild = if world then world:FindFirstChild("Wild") else nil
	if not wild then
		return nil
	end
	local at = rootPosition()
	local userId = localPlayer.UserId
	local best: Part? = nil
	local bestDistance = math.huge
	for _, child in ipairs(wild:GetChildren()) do
		if not child:IsA("Part") or child:GetAttribute("SpeciesId") == nil then
			continue
		end
		local reservedFor = child:GetAttribute("ReservedFor")
		if reservedFor ~= nil and reservedFor ~= userId then
			continue
		end
		if not at then
			return child
		end
		local distance = (child.Position - at).Magnitude
		if Flags.FieldHud then
			-- Round 17 run 2: the "catch 3 more" arrow chose a Puffpuff on a cliff top with no route. A climb counts as extra distance.
			distance += math.max(0, child.Position.Y - at.Y) * HudData.Waypoint.WildClimbPenalty
		end
		if distance < bestDistance then
			best = child
			bestDistance = distance
		end
	end
	return best
end

-- The top surface of Workspace.World.MeadowFloor, or nil until the floor exists.
function Waypoint.FloorTop(): number?
	local world = Workspace:FindFirstChild("World")
	local floor = if world then world:FindFirstChild("MeadowFloor") else nil
	if floor and floor:IsA("BasePart") then
		return floor.Position.Y + floor.Size.Y / 2
	end
	return nil
end

return Waypoint
