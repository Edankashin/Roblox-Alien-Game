--!strict
-- StarterPlayerScripts.Client.UI.DiscoveryCard: the first-discovery console card (Round 18, owner feedback O07, target board F in
-- reference/round18/Round18/art/F-Discovery-System.png). A cream toy-console tray with a plum well, two amber lamps and two bolts; the
-- species' real model (a ViewportFrame, the same view as the Aliens cards) standing in the well, left of centre; a tilted cream name
-- plate to the right with the gold NEW DISCOVERY! stamp, the name and the rarity pill; View crew and Continue in the tray.
-- One template (about 80 percent) plus a per-species row in data/Discovery (motif, framing, motion: about 20 percent).
-- A repeat catch gets a small self-dismissing toast instead, and never blocks movement.
-- Reveal.Present routes here behind Flags.Round18; everything the server pays (Scrap, the catch) is untouched, this is presentation.
-- Dev preview: require(game.Players.LocalPlayer.PlayerScripts.Client.UI.DiscoveryCard).Preview("Mossbop", true)

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Tiers = require(Shared:WaitForChild("data"):WaitForChild("Tiers"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Species = require(Shared:WaitForChild("data"):WaitForChild("Species"))
local Discovery = require(Shared:WaitForChild("data"):WaitForChild("Discovery"))
local DiscoveryMath = require(Shared:WaitForChild("DiscoveryMath"))
local FeaturedMath = require(Shared:WaitForChild("FeaturedMath"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Types = require(Shared:WaitForChild("types"):WaitForChild("Types"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local EconomyMath = require(Shared:WaitForChild("Economy"))
local Builder = require(script.Parent.Builder)
local ConsoleKit = require(script.Parent.ConsoleKit)
local State = require(script.Parent.Parent.State)
local SpeciesThumb = require(script.Parent.SpeciesThumb)
local Prefs = require(script.Parent.Parent.Prefs)
local RigAnimator = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("RigAnimator"))

local DiscoveryCard = {}

export type Info = {
	speciesName: string,
	speciesId: string?,
	tier: string,
	isNew: boolean,
	scrapGained: number,
}

local C = Theme.Console
local L = Discovery.Layout
local L19 = Discovery.Layout19A
-- Round 19A (with Round18, which routes every first discovery here): the cleaned card. false = the card exactly as Round 18 left it.
local R19 = Flags.Round19A == true and Flags.Round18 == true
local T = Discovery.Timing

local open = false
local earnsLineShown = false -- Round 19A: a card has said "<Name> earns Scrap" this session (init.client skips the duplicate first-crew toast)
local gui: ScreenGui? = nil
local token = 0 -- bumped per show and close: a delayed step drops out when it is stale
local openedAt = 0
local onClosed: (() -> ())? = nil
local HELD_GUIS = { "ConsoleObjective", "FieldNotice" } -- ScreenGuis hidden while the card is open
local heldGuis: { ScreenGui } = {}
local viewCrewHandler: (() -> ())? = nil
local previousSelection: GuiObject? = nil
local connections: { RBXScriptConnection } = {}
local toastGui: ScreenGui? = nil
local toastToken = 0

local ACTION = "DiscoveryContinue"

-- Small helpers ----------------------------------------------------------------

local function scaleCorner(target: GuiObject, scale: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(scale, 0)
	corner.Parent = target
end

-- A round-jointed outline for the pedestal's ellipses (Builder.stroke draws the pixel style's square mitred joins, which turned the
-- gold rim into an orange rectangle round the base: seen in Studio 2026-12-26).
local function roundStroke(target: GuiObject, px: number, color: Color3)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = px
	stroke.Color = color
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = target
end

local function box(parent: Instance, name: string, color: Color3, position: UDim2, size: UDim2, z: number, anchor: Vector2?): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = color
	frame.AnchorPoint = anchor or Vector2.zero
	frame.Position = position
	frame.Size = size
	frame.ZIndex = z
	frame.Parent = parent
	return frame
end

local function speciesFor(info: Info): Types.SpeciesDef?
	if info.speciesId then
		return Species.ById[info.speciesId]
	end
	for _, def in ipairs(Species.List) do
		if def.name == info.speciesName then
			return def
		end
	end
	return nil
end

-- The pill's ground: plum-violet for Common (and Secret, whose tier colour is near black), else the tier's own colour.
local function pillColor(tier: string): Color3
	if Discovery.PlumPillTiers[tier] then
		return C.PlumSoft
	end
	return Builder.tierColor(tier)
end

local function pill(parent: Instance, tier: string, position: UDim2, size: UDim2, z: number, withWord: boolean?): Frame
	if Builder.console19C() then
		-- Round 19C: a cream pill with a plum edge; the tier reads as a plum word and as many plum pips as its rung (no coloured ground,
		-- no outlined white type), so it holds without colour.
		local cream = box(parent, "RarityPill", C.CreamLight, position, size, z, Vector2.new(0.5, 0.5))
		scaleCorner(cream, 0.35)
		roundStroke(cream, 2.5, C.Plum)
		Builder.rarityPips({
			parent = cream,
			name = "Rarity",
			tier = tier,
			word = withWord ~= false,
			textSize = Theme.TextSize.Body,
			position = UDim2.fromScale(0.06, 0.12),
			size = UDim2.fromScale(0.88, 0.76),
			zIndex = z + 1,
		})
		return cream
	end
	local ground = box(parent, "RarityPill", pillColor(tier), position, size, z, Vector2.new(0.5, 0.5))
	scaleCorner(ground, 0.35)
	Builder.stroke(ground, 2.5, C.Plum)
	local label = Builder.label({
		parent = ground,
		name = "Rarity",
		text = string.upper(Builder.text("TIER_" .. tier)),
		color = Theme.Colors.White,
		strokeColor = C.Plum,
		stroke = 2,
		textSize = 30,
		zIndex = z + 1,
		size = UDim2.fromScale(0.9, 0.78),
		position = UDim2.fromScale(0.05, 0.11),
	})
	Builder.oneLine(label)
	return ground
end

local function disconnectAll()
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
end

-- Buttons ----------------------------------------------------------------------

-- A chunky console button: a plum outline, a lower lip, a face with a light top edge. Answers the face (the selectable part).
local function consoleButton(parent: Instance, name: string, text: string, face: Color3, lip: Color3, light: Color3, position: UDim2, size: UDim2, z: number, onTap: () -> ()): TextButton
	local holder = box(parent, name, lip, position, size, z)
	holder.BackgroundColor3 = lip
	scaleCorner(holder, 0.3)
	Builder.stroke(holder, 4, C.Plum)
	local button = Instance.new("TextButton")
	button.Name = "Face"
	button.AutoButtonColor = false
	button.Text = ""
	button.BorderSizePixel = 0
	button.BackgroundColor3 = face
	button.Position = UDim2.fromScale(0, 0)
	button.Size = UDim2.fromScale(1, 0.86)
	button.ZIndex = z + 1
	button.Selectable = true
	button.Parent = holder
	scaleCorner(button, 0.3)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(light, face)
	gradient.Parent = button
	local label = Builder.label({
		parent = button,
		name = "Text",
		text = text,
		color = C.Plum,
		stroke = 0,
		textSize = 40,
		zIndex = z + 2,
		size = UDim2.fromScale(0.86, 0.66),
		position = UDim2.fromScale(0.07, 0.17),
	})
	Builder.oneLine(label)
	button.Activated:Connect(function()
		Builder.playSound(Sounds.Click)
		onTap()
	end)
	return button
end

-- Motion helpers -----------------------------------------------------------------

local function tween(target: Instance, seconds: number, style: Enum.EasingStyle, direction: Enum.EasingDirection, goal: { [string]: any })
	TweenService:Create(target, TweenInfo.new(seconds, style, direction), goal):Play()
end

local function later(mine: number, seconds: number, step: () -> ())
	task.delay(seconds, function()
		if token == mine and open then
			step()
		end
	end)
end

local function applyFraming(thumb: SpeciesThumb.Thumb, framing: { distance: number, yaw: number, height: number })
	local center, size = thumb.center, thumb.size
	local offset = thumb.camera.CFrame.Position - center
	local turned = CFrame.Angles(0, math.rad(framing.yaw), 0):VectorToWorldSpace(offset) * framing.distance * Discovery.Camera.FarFactor
	local target = center + Vector3.new(0, framing.height * size.Y, 0)
	thumb.camera.CFrame = CFrame.lookAt(center + turned, target)
end

-- Motifs and motions ---------------------------------------------------------------

local function leaf(parent: Instance, side: number, z: number): Frame
	local piece = box(parent, "Leaf", C.Mint, UDim2.fromScale(0.5 + side * 0.3, 0.36), UDim2.fromScale(0.16, 0.075), z, Vector2.new(0.5, 0.5))
	scaleCorner(piece, 0.5)
	Builder.stroke(piece, 2.5, C.Plum)
	piece.Rotation = side * -32 -- tips up and outward, either side of the head
	local scale = Instance.new("UIScale")
	scale.Scale = 0
	scale.Parent = piece
	return piece
end

local function scanRing(parent: Instance, z: number): { Frame }
	local ring = box(parent, "ScanRing", C.Scan, UDim2.fromScale(0.5, 0.48), UDim2.fromScale(0.95, 0.95), z, Vector2.new(0.5, 0.5))
	ring.BackgroundTransparency = 1
	local aspect = Instance.new("UIAspectRatioConstraint")
	aspect.AspectRatio = 1
	aspect.Parent = ring
	local segments: { Frame } = {}
	local count = T.ScanSegments
	for i = 1, count do
		local x, y, rotation = DiscoveryMath.RingSegment(i, count)
		local segment = box(ring, "Segment", C.Scan, UDim2.fromScale(x, y), UDim2.fromScale(0.16, 0.03), z, Vector2.new(0.5, 0.5))
		segment.BackgroundTransparency = 1
		segment.Rotation = rotation
		scaleCorner(segment, 0.5)
		table.insert(segments, segment)
	end
	return segments
end

-- Runs the species' motion. `stage` is the clip frame, `viewHolder` the frame carrying the ViewportFrame (anchored bottom centre).
local function runMotion(mine: number, row: any, thumb: SpeciesThumb.Thumb, stage: Frame, viewHolder: Frame, reduced: boolean)
	local motion: string = row.motion
	if motion == "Orbit" then
		if reduced then
			return
		end
		local angle = 0
		local connection
		connection = RunService.Heartbeat:Connect(function(dt: number)
			if token ~= mine or not open then
				connection:Disconnect()
				return
			end
			angle += dt * T.OrbitRadiansPerSecond
			SpeciesThumb.Turn(thumb, angle, 0)
		end)
		table.insert(connections, connection)
	elseif motion == "Peek" then
		local leaves: { Frame } = if R19 then {} else { leaf(stage, -1, 6), leaf(stage, 1, 6) } -- Round 19A: the capsules floating beside Moop are gone
		if reduced then
			for _, piece in ipairs(leaves) do
				(piece:FindFirstChildOfClass("UIScale") :: UIScale).Scale = 1
			end
			return
		end
		viewHolder.Position = UDim2.fromScale(0.5, 1 + T.PeekDrop)
		tween(viewHolder, T.PeekSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Position = UDim2.fromScale(0.5, 1) })
		later(mine, T.LeafDelaySeconds, function()
			for _, piece in ipairs(leaves) do
				local scale = piece:FindFirstChildOfClass("UIScale")
				if scale then
					tween(scale, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
				end
			end
		end)
	elseif motion == "Scan" then
		if reduced then
			return
		end
		local segments = scanRing(stage, 1)
		local started = os.clock()
		local connection
		connection = RunService.Heartbeat:Connect(function()
			if token ~= mine or not open then
				connection:Disconnect()
				return
			end
			SpeciesThumb.Turn(thumb, math.rad(DiscoveryMath.Sweep(os.clock() - started, T.SweepSeconds, T.SweepFromDegrees, T.SweepToDegrees)), 0)
			if os.clock() - started > T.SweepSeconds then
				connection:Disconnect()
			end
		end)
		table.insert(connections, connection)
		for i, segment in ipairs(segments) do
			later(mine, (i - 1) / #segments * T.ScanLightSeconds, function()
				tween(segment, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { BackgroundTransparency = 0.05 })
			end)
		end
		later(mine, T.ScanLightSeconds + T.ScanHoldSeconds, function()
			for _, segment in ipairs(segments) do
				tween(segment, T.ScanFadeSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { BackgroundTransparency = 1 })
			end
		end)
	elseif motion == "Still" then
		if reduced then
			return
		end
		later(mine, T.StillSeconds, function()
			-- A quick vertical squash of the whole picture (the rig has no eyelid), then back.
			tween(viewHolder, T.BlinkSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Size = UDim2.fromScale(1, 1 - T.BlinkSquash) })
			task.delay(T.BlinkSeconds, function()
				if token == mine and open then
					tween(viewHolder, T.BlinkSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Size = UDim2.fromScale(1, 1) })
				end
			end)
		end)
		if row.motif == "Halo" then
			local halo = box(stage, "Halo", C.Lamp, UDim2.fromScale(0.5, 0.06), UDim2.fromScale(0.5, 0.07), 6, Vector2.new(0.5, 0.5))
			halo.BackgroundTransparency = 1
			scaleCorner(halo, 0.5)
			local stroke = Builder.stroke(halo, 2.5, C.Lamp)
			stroke.Transparency = 1
			later(mine, T.StillSeconds, function()
				tween(stroke, T.HaloInSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Transparency = 0 })
			end)
			later(mine, T.StillSeconds + T.HaloInSeconds + T.HaloHoldSeconds, function()
				tween(stroke, T.HaloOutSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Transparency = 1 })
				task.delay(T.HaloOutSeconds, function()
					halo:Destroy() -- a gag, never a permanent addition
				end)
			end)
		end
	end
end

-- Round 19A: what the newcomer really does, read from the profile mirror (the server seated it when it granted the catch). Assignment is
-- automatic (Services/Economy seatNewcomer): there is no "put to work" step, so the primary action is "See <name> at work", offered only
-- when the newcomer holds a station that is built in this camp; otherwise the card says it joins the crew and the button is Continue.
type WorkPlan = { uid: string?, job: string?, perMinute: number?, seated: boolean }

local function workPlan(info: Info): WorkPlan
	local none: WorkPlan = { uid = nil, job = nil, perMinute = nil, seated = false }
	local speciesId = info.speciesId
	if not R19 or not speciesId or not State.Has() then
		return none
	end
	local profile = State.Get()
	local uid, job = DiscoveryMath.NewestOf(profile.aliens, speciesId)
	if not uid or not job then
		return none
	end
	local record = profile.aliens[uid]
	local perMinute = DiscoveryMath.PerMinute(Config.BaseScrapPerSecond, EconomyMath.workSpeed(record), EconomyMath.campPassive(profile))
	return { uid = uid, job = job, perMinute = perMinute, seated = true }
end

-- The camp's renderer, looked up when needed (it is not a dependency of the card's first frame).
local function campRenderer(): any?
	local ok, camp = pcall(function(): any
		return require(script.Parent.Parent:WaitForChild("World"):WaitForChild("CampRenderer"))
	end)
	if ok then
		return camp
	end
	return nil
end

-- "See <name> at work": lights the worker in the camp for a few seconds (a Highlight through walls and a label over its head) without
-- moving the camera. When the worker is not drawn yet it waits briefly, then says which station it works at. Nothing here changes a seat.
local function showWorker(info: Info, plan: WorkPlan)
	local uid, job = plan.uid, plan.job
	if not uid or not job then
		return
	end
	task.spawn(function()
		local camp = campRenderer()
		local deadline = os.clock() + L19.FindSeconds
		local model: Model? = nil
		while camp and os.clock() < deadline and not model do
			local at = camp.StationPosition(job)
			if at then
				for _, found in ipairs(camp.WorkersNear(at, 400, 40)) do
					if found.Name == uid .. "Model" then
						model = found
						break
					end
				end
			end
			if not model then
				task.wait(0.25)
			end
		end
		if not model then
			local okToast, toast = pcall(function(): any
				return require(script.Parent:WaitForChild("Toast"))
			end)
			if okToast then
				toast.Show(Strings.DISCOVERY_R19_AT:format(info.speciesName, Builder.text("JOB_" .. job)), C.Mint)
			end
			return
		end
		local worker = model :: Model
		-- The cue (all numbers in data/Discovery Layout19A.Cue): a gold Highlight through walls with a soft fill, a console-style tag over the
		-- worker's head, and the objective waypoint (marker + screen-edge arrow) turned to the worker for the same seconds, so it is found even
		-- when the camp is behind the camera. Everything ends together after HighlightSeconds.
		local cue = L19.Cue
		local light = Instance.new("Highlight")
		light.Name = "DiscoveryWorkerLight"
		light.FillColor = C.Lamp
		light.FillTransparency = cue.FillTransparency
		light.OutlineColor = C.Lamp
		light.OutlineTransparency = 0
		light.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		light.Parent = worker
		local anchorPart: BasePart? = worker.PrimaryPart or worker:FindFirstChildWhichIsA("BasePart")
		local tag = Instance.new("BillboardGui")
		tag.Name = "DiscoveryWorkerTag"
		tag.AlwaysOnTop = true
		tag.Size = UDim2.fromScale(cue.TagStuds[1], cue.TagStuds[2]) -- studs (a world label)
		tag.StudsOffset = Vector3.new(0, cue.TagLiftStuds, 0)
		if anchorPart then
			tag.Adornee = anchorPart
		end
		tag.Parent = worker
		local pill = Builder.frame({ parent = tag, name = "Pill", size = UDim2.fromScale(1, 1), color = C.Cream, corner = Theme.Corner.Pill, stroke = 3, strokeColor = C.Plum, zIndex = 1 })
		ConsoleKit.text({ parent = pill, name = "Text", text = Strings.DISCOVERY_R19_HERE:format(info.speciesName), position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(0.9, 0.72), anchor = Vector2.new(0.5, 0.5), color = C.Ink, zIndex = 2, textSize = 24 })
		local wayOk, waypoint = pcall(function(): any
			return require(script.Parent.Parent:WaitForChild("World"):WaitForChild("Waypoint"))
		end)
		if wayOk then
			waypoint.Pulse(function(): Vector3?
				if worker.Parent then
					return worker:GetPivot().Position + Vector3.new(0, cue.WaypointLiftStuds, 0)
				end
				return nil
			end, Strings.DISCOVERY_R19_HERE:format(info.speciesName), L19.HighlightSeconds)
		end
		task.delay(L19.HighlightSeconds, function()
			light:Destroy()
			tag:Destroy()
		end)
	end)
end

-- Closing --------------------------------------------------------------------------

local function unbindInput()
	ContextActionService:UnbindAction(ACTION)
end

local function finish(then_: (() -> ())?)
	if not open then
		return
	end
	open = false
	token += 1
	unbindInput()
	disconnectAll()
	for _, other in ipairs(heldGuis) do
		if other.Parent then
			other.Enabled = true
		end
	end
	heldGuis = {}
	local root = gui
	gui = nil
	local selection = previousSelection
	previousSelection = nil
	if root then
		for _, descendant in ipairs(root:GetDescendants()) do
			if descendant:IsA("GuiButton") then
				descendant.Active = false
			end
		end
		local group = root:FindFirstChild("Everything")
		if group and group:IsA("CanvasGroup") then
			tween(group, T.CloseSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { GroupTransparency = 1 })
		end
		task.delay(T.CloseSeconds, function()
			root:Destroy()
		end)
	end
	GuiService.SelectedObject = if selection and selection.Parent then selection else nil
	local callback = onClosed
	onClosed = nil
	if callback then
		callback()
	end
	if then_ then
		then_()
	end
end

local function dismiss()
	Builder.playSound(Sounds.Click)
	finish(nil)
end

local function viewCrew()
	finish(function()
		local handler = viewCrewHandler
		if handler then
			handler()
		end
	end)
end

-- Whether the Round 19A card has already told the player this session that the newcomer earns Scrap (the line and the Pays chip).
function DiscoveryCard.ShowedEarnsLine(): boolean
	return earnsLineShown
end

-- The first-discovery card ----------------------------------------------------------

function DiscoveryCard.Show(info: Info, closed: (() -> ())?)
	if open then
		finish(nil)
	end
	open = true
	token += 1
	local mine = token
	openedAt = os.clock()
	onClosed = closed
	local reduced = Prefs.ReducedMotion()
	local def = speciesFor(info)
	local row = (if def then Discovery.Species[def.id] else nil) or Discovery.Default
	local camera = workspace.CurrentCamera
	local viewport = if camera then camera.ViewportSize else Vector2.new(1920, 1080)

	local root = Builder.screen("Discovery", 31)
	gui = root
	-- The objective plate and the field notices wait under the card (the stamp sits where the plate does); finish() puts them back.
	heldGuis = {}
	local playerGui = root.Parent
	if playerGui then
		for _, name in ipairs(HELD_GUIS) do
			local other = playerGui:FindFirstChild(name)
			if other and other:IsA("ScreenGui") and other.Enabled then
				other.Enabled = false
				table.insert(heldGuis, other)
			end
		end
	end
	previousSelection = GuiService.SelectedObject

	-- Plum-tinted dim over the world; it also swallows taps (a tap there does nothing: Continue is the way out).
	local dim = Instance.new("TextButton")
	dim.Name = "Dim"
	dim.Text = ""
	dim.AutoButtonColor = false
	dim.BorderSizePixel = 0
	dim.BackgroundColor3 = C.PlumDeep
	dim.BackgroundTransparency = L.DimTransparency
	dim.Size = UDim2.fromScale(1, 1)
	dim.Selectable = false
	dim.ZIndex = 1
	dim.Parent = root

	local everything = Instance.new("CanvasGroup")
	everything.Name = "Everything"
	everything.BackgroundTransparency = 1
	everything.BorderSizePixel = 0
	everything.Size = UDim2.fromScale(1, 1)
	everything.ZIndex = 2
	everything.Parent = root

	-- Tray: the well behind the model (z 3), the front body over its feet (z 8) with the lamps, bolts and buttons.
	local trayHeight = L.TrayBottom - L.TrayTop
	local tray = box(everything, "Tray", C.CreamShade, UDim2.fromScale(L.TrayX, L.TrayBottom), UDim2.fromScale(L.TrayWidth, trayHeight), 3, Vector2.new(0.5, 1))
	scaleCorner(tray, 0.2)
	Builder.stroke(tray, 5, C.Plum)
	local trayFace = box(tray, "Face", C.Cream, UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.93), 3)
	scaleCorner(trayFace, 0.2)
	local faceGradient = Instance.new("UIGradient")
	faceGradient.Rotation = 90
	faceGradient.Color = ColorSequence.new(C.CreamLight, C.Cream)
	faceGradient.Parent = trayFace
	if not R19 then -- Round 19A: the empty dark stripe is gone (its place holds the line, the chips and the buttons)
		local well = box(tray, "Well", C.PlumDeep, UDim2.fromScale(0.04, L.WellTop), UDim2.fromScale(0.92, L.WellHeight), 4)
		scaleCorner(well, 0.45)
		Builder.stroke(well, 3, C.Plum)
		local wellInset = box(well, "Floor", C.PlumSoft, UDim2.fromScale(0.03, 0.5), UDim2.fromScale(0.94, 0.45), 4)
		wellInset.BackgroundTransparency = 0.6
		scaleCorner(wellInset, 0.5)
	end

	-- The model's stage: a clip frame (Moop peeks up from below its bottom edge), the view inside a bottom-anchored holder.
	local stage = box(everything, "Stage", C.Cream, UDim2.fromScale(L.StageLeft, L.StageTop), UDim2.fromScale(L.StageRight - L.StageLeft, L.StageBottom - L.StageTop), 5)
	stage.BackgroundTransparency = 1
	stage.ClipsDescendants = true
	local viewHolder = box(stage, "ViewHolder", C.Cream, UDim2.fromScale(0.5, 1), UDim2.fromScale(1, 1), 5, Vector2.new(0.5, 1))
	viewHolder.BackgroundTransparency = 1
	local aspect = ((L.StageRight - L.StageLeft) * viewport.X) / math.max((L.StageBottom - L.StageTop) * viewport.Y, 1)
	local thumb = SpeciesThumb.New(viewHolder, 5, aspect)
	local shown = def ~= nil and SpeciesThumb.Show(thumb, def, false, row.motion == "Orbit" or row.motion == "Scan")
	if shown and def then
		applyFraming(thumb, row.framing)
		if thumb.model then
			RigAnimator.Attach(thumb.model, def.id, { always = true })
		end
	else
		local fallback = Builder.label({
			parent = viewHolder,
			name = "NameOnly",
			text = info.speciesName,
			color = C.Cream,
			strokeColor = C.Plum,
			zIndex = 6,
			textSize = 60,
		})
		Builder.oneLine(fallback)
	end

	if R19 then
		-- The alien stands on a round pedestal (ellipse, cream top, gold rim, darker side, soft glow), behind the model and under its feet.
		local cx, cy, bw, bh = DiscoveryMath.BaseRect(viewport.X, viewport.Y, L19.BaseX, L19.BaseY, L19.BaseWidth, L19.BaseHeightOfWidth, L19.BaseSideDrop, L19.BaseMaxBottom)
		local glow = box(everything, "BaseGlow", C.Lamp, UDim2.fromScale(cx, cy + bh * L19.BaseSideDrop / 2), UDim2.fromScale(bw * L19.GlowGrow, bh * (1 + L19.BaseSideDrop) * L19.GlowGrow), 4, Vector2.new(0.5, 0.5))
		glow.BackgroundTransparency = L19.GlowTransparency
		scaleCorner(glow, 0.5)
		local side = box(everything, "BaseSide", C.CreamShade, UDim2.fromScale(cx, cy + bh * L19.BaseSideDrop), UDim2.fromScale(bw, bh), 4, Vector2.new(0.5, 0.5))
		scaleCorner(side, 0.5)
		roundStroke(side, L19.BaseRimPx, C.Plum)
		local base = box(everything, "Base", C.CreamLight, UDim2.fromScale(cx, cy), UDim2.fromScale(bw, bh), 4, Vector2.new(0.5, 0.5))
		scaleCorner(base, 0.5)
		roundStroke(base, L19.BaseRimPx, C.Lamp)
		local inner = box(base, "Inner", C.Cream, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.78, 0.68), 4, Vector2.new(0.5, 0.5))
		scaleCorner(inner, 0.5)
		roundStroke(inner, L19.BaseRimPx - 1, C.CreamShade)
	end

	-- The tray's front: lip, lamps, bolts, buttons.
	local front = box(tray, "Front", C.Cream, UDim2.fromScale(0.02, 0.5), UDim2.fromScale(0.96, 0.44), 8)
	front.BackgroundTransparency = 1
	local sides: { number } = if R19 then {} else { 0, 1 }
	for _, side in ipairs(sides) do -- Round 19A: no decorative lamps or bolts
		local lampX = if side == 0 then 0.0 else 1.0
		local lamp = box(tray, "Lamp", C.Lamp, UDim2.fromScale(0.035 + side * 0.93, 0.52), UDim2.fromScale(0.07, 0.17), 9, Vector2.new(0.5, 0.5))
		scaleCorner(lamp, 0.3)
		Builder.stroke(lamp, 3, C.Plum)
		local glow = Instance.new("UIGradient")
		glow.Rotation = 90
		glow.Color = ColorSequence.new(C.LampGlow, C.Lamp)
		glow.Parent = lamp
		local bolt = box(tray, "Bolt", C.CreamShade, UDim2.fromScale(0.035 + lampX * 0.93, 0.84), UDim2.fromScale(0.026, 0.07), 9, Vector2.new(0.5, 0.5))
		scaleCorner(bolt, 0.5)
		Builder.stroke(bolt, 2, C.Plum)
	end
	local plan = workPlan(info)
	if R19 and plan.seated then
		earnsLineShown = true
	end
	local primaryLabel = if Builder.console19C() then Strings.DISCOVERY_NICE else Strings.DISCOVERY_CONTINUE
	local primaryAction: () -> () = dismiss
	local viewPos, viewSize = UDim2.fromScale(0.17, 0.56), UDim2.fromScale(0.27, 0.32)
	local contPos, contSize = UDim2.fromScale(0.47, 0.54), UDim2.fromScale(0.36, 0.36)
	if R19 then
		viewPos, viewSize = UDim2.fromScale(L19.ViewCrew[1], L19.ViewCrew[2]), UDim2.fromScale(L19.ViewCrew[3], L19.ViewCrew[4])
		contPos, contSize = UDim2.fromScale(L19.Primary[1], L19.Primary[2]), UDim2.fromScale(L19.Primary[3], L19.Primary[4])
		if plan.seated then
			primaryLabel = Strings.DISCOVERY_R19_SEE:format(info.speciesName)
			primaryAction = function()
				finish(function()
					showWorker(info, plan)
				end)
			end
		end
	end
	local viewButton = consoleButton(tray, "ViewCrew", Strings.DISCOVERY_VIEW_CREW, C.Cream, C.CreamShade, C.CreamLight, viewPos, viewSize, 9, viewCrew)
	local continueButton = consoleButton(tray, "Continue", primaryLabel, C.Mint, C.MintShade, C.MintLight, contPos, contSize, 9, primaryAction)
	if R19 and viewCrewHandler == nil then
		local holder = viewButton.Parent
		if holder and holder:IsA("GuiObject") then
			holder.Visible = false -- no handler, no button: nothing silent
		end
	end
	viewButton.NextSelectionRight = continueButton
	continueButton.NextSelectionLeft = viewButton
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = continueButton -- fixed focus: Continue (a controller needs a start point; keys and touch do not)
	end

	if R19 then
		-- The line and the two chips: what Moop does, the one-time catch reward, and the rate it keeps paying.
		local line = ConsoleKit.text({
			parent = tray,
			name = "WorkLine",
			text = if plan.seated then Strings.DISCOVERY_R19_LINE:format(info.speciesName) else Strings.DISCOVERY_R19_JOINS:format(info.speciesName),
			position = UDim2.fromScale(L19.Line[1], L19.Line[2]),
			size = UDim2.fromScale(L19.Line[3], L19.Line[4]),
			color = C.Ink,
			zIndex = 9,
			textSize = 26,
		})
		local _ = line
		local function chip(name: string, spec: { number }, face: Color3, text: string, token: boolean)
			local ground = box(tray, name, face, UDim2.fromScale(spec[1], spec[2]), UDim2.fromScale(spec[3], spec[4]), 9)
			scaleCorner(ground, 0.5)
			Builder.stroke(ground, 2.5, C.Plum)
			local textLeft = 0.06
			if token then
				ConsoleKit.scrapToken(ground, 0.8, UDim2.fromScale(0.04, 0.5), Vector2.new(0, 0.5), 10)
				textLeft = 0.2
			end
			ConsoleKit.text({
				parent = ground,
				name = "Text",
				text = text,
				position = UDim2.fromScale(textLeft, 0.1),
				size = UDim2.fromScale(0.95 - textLeft, 0.8),
				zIndex = 10,
				textSize = 24,
			})
		end
		if info.scrapGained > 0 then
			chip("RewardChip", L19.RewardChip, C.CreamLight, Strings.DISCOVERY_R19_REWARD:format(Builder.formatNumber(info.scrapGained)), true)
		end
		local perMinute = plan.perMinute
		if plan.seated and perMinute ~= nil then
			chip("RateChip", L19.RateChip, C.Mint, Strings.DISCOVERY_R19_RATE:format(DiscoveryMath.FormatRate(perMinute, L19.PerMinuteDecimals)), false)
		end
	end

	-- The name plate, tilted, with the stamp and the star badge overlapping its top edge.
	local plateGroup = box(everything, "PlateGroup", C.Cream, UDim2.fromScale(L.PlateX, L.PlateY), UDim2.fromScale(L.PlateWidth, L.PlateHeight), 6, Vector2.new(0.5, 0.5))
	plateGroup.BackgroundTransparency = 1
	plateGroup.Rotation = L.PlateTilt
	local plateShade = box(plateGroup, "Lip", C.CreamShade, UDim2.fromScale(0, 0.04), UDim2.fromScale(1, 1), 6)
	scaleCorner(plateShade, 0.24)
	Builder.stroke(plateShade, 5, C.Plum)
	local plate = box(plateGroup, "Plate", C.Cream, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 7)
	scaleCorner(plate, 0.24)
	Builder.stroke(plate, 5, C.Plum)
	local plateGradient = Instance.new("UIGradient")
	plateGradient.Rotation = 90
	plateGradient.Color = ColorSequence.new(C.CreamLight, C.Cream)
	plateGradient.Parent = plate
	local nameLabel = Builder.label({
		parent = plate,
		name = "SpeciesName",
		text = info.speciesName,
		color = C.Plum,
		stroke = 0,
		textSize = 110,
		zIndex = 8,
		position = if Builder.console19C() then UDim2.fromScale(0.06, 0.08) else UDim2.fromScale(0.06, 0.2),
		size = if Builder.console19C() then UDim2.fromScale(0.88, 0.28) else UDim2.fromScale(0.88, 0.38),
	})
	Builder.oneLine(nameLabel)
	if Builder.console19C() then
		-- the plate under 19C: big name, rarity word with pips, one line of flavour (wraps to two at the 14 px floor)
		pill(plate, info.tier, UDim2.fromScale(0.5, 0.48), UDim2.fromScale(0.86, 0.15), 8)
		local key = FeaturedMath.FlavourKey(info.speciesId or "", info.tier, function(k: string): boolean
			return (Strings :: any)[k] ~= nil
		end)
		local flavour = Builder.label({
			parent = plate,
			name = "Flavour",
			text = Builder.text(key),
			color = C.Ink,
			stroke = 0,
			textSize = Theme.TextSize.Body,
			zIndex = 8,
			position = UDim2.fromScale(0.06, 0.62),
			size = UDim2.fromScale(0.88, 0.3),
		})
		Builder.consolePlain(flavour)
	else
		pill(plate, info.tier, UDim2.fromScale(0.5, 0.7), UDim2.fromScale(0.5, 0.15), 8)
	end
	if info.scrapGained > 0 and not R19 then -- Round 19A: the reward is a chip in the tray now
		local reward = Builder.label({
			parent = plate,
			name = "Reward",
			text = Strings.REVEAL_SCRAP:format(Builder.formatNumber(info.scrapGained)),
			color = C.Plum,
			stroke = 0,
			textSize = 26,
			zIndex = 8,
			position = UDim2.fromScale(0.15, 0.82),
			size = UDim2.fromScale(0.7, 0.1),
		})
		Builder.oneLine(reward)
	end

	local stampScale = DiscoveryMath.StampScale(viewport.Y, L.TightHeightPx, L.StampTightScale)
	local stamp = box(everything, "Stamp", C.Stamp, UDim2.fromScale(L.PlateX, L.StampY), UDim2.fromScale(L.StampWidth * stampScale, L.StampHeight * stampScale), 10, Vector2.new(0.5, 0.5))
	stamp.BackgroundTransparency = 1
	stamp.Rotation = L.StampTilt
	local stampPop = Instance.new("UIScale")
	stampPop.Scale = if reduced then 1 else 0
	stampPop.Parent = stamp
	local function stampLine(name: string, text: string, y: number, h: number)
		local line = Builder.label({
			parent = stamp,
			name = name,
			text = text,
			color = C.Stamp,
			strokeColor = C.Plum,
			stroke = 5,
			textSize = 80,
			zIndex = 11,
			position = UDim2.fromScale(0.05, y),
			size = UDim2.fromScale(0.9, h),
		})
		Builder.oneLine(line)
		return line
	end
	stampLine("New", Strings.DISCOVERY_NEW, 0.12, 0.38)
	stampLine("Word", Strings.DISCOVERY_WORD, 0.5, 0.42)
	if not R19 then -- Round 19A: no isolated asterisk pill, no stray rays
		local badge = box(stamp, "Star", C.Stamp, UDim2.fromScale(0.5, -0.12), UDim2.fromScale(0.2, 0.34), 11, Vector2.new(0.5, 0.5))
		scaleCorner(badge, 0.5)
		Builder.stroke(badge, 3, C.Plum)
		local starText = Builder.label({
			parent = badge,
			name = "Glyph",
			text = "*",
			color = C.StampShade,
			stroke = 0,
			textSize = 60,
			zIndex = 12,
			position = UDim2.fromScale(0, 0.2),
			size = UDim2.fromScale(1, 0.8),
		})
		starText.TextColor3 = C.Plum
		for i = 1, 3 do
			local tick = box(stamp, "Ray" .. i, C.Stamp, UDim2.fromScale(0.97 + (i - 2) * 0.012, 0.02 + (i - 1) * 0.1), UDim2.fromScale(0.07, 0.035), 11, Vector2.new(0.5, 0.5))
			tick.Rotation = -55 + (i - 1) * 25
			scaleCorner(tick, 0.5)
			Builder.stroke(tick, 2, C.Plum)
		end
	end

	-- Entrance (Reduced Motion: the card simply appears).
	if not reduced then
		tray.Position = UDim2.fromScale(L.TrayX, L.TrayBottom + 0.5)
		tween(tray, T.RiseSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Position = UDim2.fromScale(L.TrayX, L.TrayBottom) })
		plateGroup.Position = UDim2.fromScale(L.PlateX + 0.25, L.PlateY)
		tween(plateGroup, T.RiseSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Position = UDim2.fromScale(L.PlateX, L.PlateY) })
		later(mine, T.PopSeconds, function()
			tween(stampPop, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
		end)
	end
	runMotion(mine, row, thumb, stage, viewHolder, reduced)

	-- The first-discovery cues, as the old reveal played them (the tier stinger and the new-species cue).
	task.spawn(function()
		local world = script.Parent.Parent:WaitForChild("World")
		local okMusic, music = pcall(function(): any
			return require(world:WaitForChild("MusicDirector"))
		end)
		if okMusic and open and token == mine then
			local key = if Sounds.Reveal[info.tier] ~= nil then "Reveal." .. info.tier else "Reveal.Common"
			pcall(function()
				music.Stinger(key)
			end)
		end
		if Flags.FieldHud and info.isNew then
			pcall(function()
				require(world:WaitForChild("SoundCues")).Play("NewSpecies")
			end)
		end
	end)

	-- Keys and the pad: Enter, E, Space, A. Only a fresh press after the guard counts (a key held from the catch never starts one).
	ContextActionService:BindActionAtPriority(ACTION, function(_, state: Enum.UserInputState)
		if state == Enum.UserInputState.Begin and open and DiscoveryMath.InputOpen(os.clock() - openedAt, T.InputGuardSeconds) then
			primaryAction() -- Continue, or "See <name> at work" under Round 19A
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Return, Enum.KeyCode.E, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
	-- A tap on a button within the guard window is ignored too: Activated runs the callback, so gate it here.
	for _, face in ipairs({ viewButton, continueButton }) do
		face.Active = false
		task.delay(T.InputGuardSeconds, function()
			if token == mine and open then
				face.Active = true
			end
		end)
	end
end

-- The repeat toast ---------------------------------------------------------------------

local function dropToast(immediate: boolean)
	toastToken += 1
	local root = toastGui
	toastGui = nil
	if not root then
		return
	end
	if immediate then
		root:Destroy()
		return
	end
	local group = root:FindFirstChild("Group")
	if group and group:IsA("CanvasGroup") then
		tween(group, T.ToastOutSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { GroupTransparency = 1 })
	end
	task.delay(T.ToastOutSeconds, function()
		root:Destroy()
	end)
end

function DiscoveryCard.Toast(info: Info)
	dropToast(true)
	toastToken += 1
	local mine = toastToken
	local reduced = Prefs.ReducedMotion()
	local root = Builder.screen("DiscoveryToast", 29)
	toastGui = root
	local group = Instance.new("CanvasGroup")
	group.Name = "Group"
	group.BackgroundTransparency = 1
	group.Size = UDim2.fromScale(1, 1)
	group.GroupTransparency = if reduced then 0 else 1
	group.Parent = root
	local card = box(group, "Card", C.Cream, UDim2.fromScale(0.5, L.ToastY), UDim2.fromScale(L.ToastWidth, L.ToastHeight), 2, Vector2.new(0.5, 0.5))
	scaleCorner(card, 0.3)
	Builder.stroke(card, 4, C.Plum)
	local name = Builder.label({
		parent = card,
		name = "SpeciesName",
		text = info.speciesName,
		color = C.Plum,
		stroke = 0,
		textSize = 40,
		zIndex = 3,
		xAlign = Enum.TextXAlignment.Left,
		position = UDim2.fromScale(0.05, 0.08),
		size = UDim2.fromScale(0.5, 0.52),
	})
	Builder.oneLine(name)
	local reward = if info.scrapGained > 0 then Strings.REVEAL_SCRAP:format(Builder.formatNumber(info.scrapGained)) else Strings.DISCOVERY_REPEAT_FOUND
	local line = Builder.label({
		parent = card,
		name = "Reward",
		text = reward,
		color = C.Ink,
		stroke = 0,
		textSize = 24,
		zIndex = 3,
		xAlign = Enum.TextXAlignment.Left,
		position = UDim2.fromScale(0.05, 0.62),
		size = UDim2.fromScale(0.5, 0.28),
	})
	Builder.oneLine(line)
	pill(card, info.tier, UDim2.fromScale(0.78, 0.5), UDim2.fromScale(0.38, 0.4), 3, false)
	if not reduced then
		tween(group, T.ToastInSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { GroupTransparency = 0 })
	end
	local connection: RBXScriptConnection
	connection = UserInputService.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.Keyboard or input.UserInputType == Enum.UserInputType.Gamepad1 then
			connection:Disconnect()
			if toastToken == mine then
				dropToast(false)
			end
		end
	end)
	task.delay(T.ToastSeconds, function()
		connection:Disconnect()
		if toastToken == mine then
			dropToast(false)
		end
	end)
end

-- Public API -----------------------------------------------------------------------------

function DiscoveryCard.IsOpen(): boolean
	return open
end

function DiscoveryCard.Close()
	finish(nil)
end

-- What View crew does (the bootstrap's Aliens screen, wired through Reveal.OnPlace).
function DiscoveryCard.SetViewCrew(handler: (() -> ())?)
	viewCrewHandler = handler
end

-- Reveal.Present's route under Flags.Round18: a first discovery gets the card, a repeat the toast. Answers whether it handled the catch.
function DiscoveryCard.Present(info: Info, closed: (() -> ())?)
	if info.isNew then
		DiscoveryCard.Show(info, closed)
	else
		DiscoveryCard.Toast(info)
		if closed then
			closed()
		end
	end
end

-- Dev preview, standalone (works from a fresh require in Studio's command bar): the card (first) or the toast (not first) for a species id.
function DiscoveryCard.Preview(speciesId: string, first: boolean)
	local def = Species.ById[speciesId]
	local info: Info = {
		speciesName = if def then def.name else speciesId,
		speciesId = speciesId,
		tier = if def then def.tier else "Common",
		isNew = first,
		scrapGained = if def then (Tiers.Tiers[def.tier].catchScrap) else 0,
	}
	DiscoveryCard.Present(info, nil)
end

return DiscoveryCard
