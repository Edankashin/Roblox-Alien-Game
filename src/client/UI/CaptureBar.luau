--!strict
-- StarterPlayerScripts.Client.UI.CaptureBar: the timing-bar minigame screen. Draws the zones the
-- server sent, animates the ticker with the shared Capture.position() from the server's startClock
-- (workspace:GetServerTimeNow() keeps both clocks aligned), and reports only the tap TIME. Every
-- outcome shown here came back from the server. A catch variant (data/CatchVariants) changes only what
-- is drawn and which input reports the time: the zones drift with the shared Capture.driftCenter() from
-- the server's driftPhase, the reel scores on the release of a hold, and the chase shows a countdown
-- and sends one last tap when it runs out so the server declares the loss.
-- The look is block cells (UI Playbook "Block cells", "The capture bar in block cells", Decisions B44): the trough a fitted dark
-- plate in cells; a trail of light that fills it cell by cell behind the sweep; the Good and Perfect zones lit bands under the
-- grout, so they read as cells, with their edges exactly where the server scores (never snapped to a cell); the marker a stepped
-- pixel arrow; the lure and countdown chips edged blocks; the sweep dots flat blocks. Timing, bindings and sounds as before.
-- The spectacle ladder (data/Spectacle Catch): a Good or Perfect the server scored flashes the zone bands in the alien's own colour
-- (BeginInfo.alienColor), more times up the tiers and once more on a Perfect (SpectacleMath.Flashes), each flash
-- Spectacle.Look.FlashPeriod long, so nothing flashes more than three times a second.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Types = require(Shared:WaitForChild("types"):WaitForChild("Types"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Capture = require(Shared:WaitForChild("Capture"))
local BlockMath = require(Shared:WaitForChild("BlockMath"))
local CatchVariants = require(Shared:WaitForChild("data"):WaitForChild("CatchVariants"))
local SpectacleData = require(Shared:WaitForChild("data"):WaitForChild("Spectacle"))
local SpectacleMath = require(Shared:WaitForChild("SpectacleMath"))
local Comfort = require(Shared:WaitForChild("data"):WaitForChild("Settings")).Comfort
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))
local Builder = require(script.Parent.Builder)
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local CatchCue = require(Shared:WaitForChild("CatchCue"))
local CatchTrial = require(Shared:WaitForChild("data"):WaitForChild("CatchTrial")) -- Round 18: the Leave exit and the tap grace
local SoundCues = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("SoundCues"))
local SoundCuesData = require(Shared:WaitForChild("data"):WaitForChild("SoundCues"))
local ConsoleKit = require(script.Parent.ConsoleKit) -- Round 19A: the Pill type of the Leave pill
local CaptureBarFlat = require(script.Parent.CaptureBarFlat)
local CatchLayoutMath = require(Shared:WaitForChild("CatchLayoutMath"))
local Layout19A = require(Shared:WaitForChild("data"):WaitForChild("CatchLayout19A"))
local Discovery = require(Shared:WaitForChild("data"):WaitForChild("Discovery"))

-- Round 16 (the eyes-closed rule): with the Field UI each catch outcome has a cue of its own (data/SoundCues: spacing, pitch, ceiling);
-- with the flag off the sound is the one it always was.
local function outcomeSound(cue: string, legacyId: string)
	if Flags.FieldHud then
		SoundCues.Play(cue)
	else
		Builder.playSound(legacyId)
	end
end

-- Round 19A (owner: "one name, one timing instruction, one obvious success band"): the bar rebuilt flat in the console style, low on the
-- screen. Gold is the Perfect zone (Capture.outcome: inside perfectZone/2 of the centre), mint the rest of the Good zone. With the flag off
-- nothing below runs and the bar is exactly Round 18's.
local FLAT = Flags.Round19A == true and Flags.Round18 == true
local FIELD = Flags.FieldHud -- Round 14 Field UI: the readable bar (hatching, outlines, one instruction line, hit and miss cues)
local Look = CatchVariants.FieldBar

local CaptureBar = {}

export type BeginInfo = {
	speciesName: string,
	tierName: string,
	tierColor: Color3,
	tier: string?, -- the alien's tier (how many times a hit flashes); nil is Common
	alienColor: Color3?, -- the alien's own colour, which a hit flashes the zone in; nil: no flash
	params: Types.CaptureStartResult,
	onTap: (tapTime: number) -> (),
	onLeave: (() -> ())?, -- Round 18 (Flags.Round18): the Leave button, Q / Backspace and gamepad B call this
}

local ACTION_NAME = "CaptureTap"
local LEAVE_ACTION_NAME = "CaptureLeave"
local ROUND_INTRO_DELAY = 0.3 -- seconds the hit's own feedback (Perfect! / Good!) shows before the round intro replaces it
local ROUND_INTRO_SHAKE = 0.006 -- half the miss shake, in Scale: a nudge, not a rebuke
local TRAIL_ALPHA = 0.78 -- the trail of light behind the sweep: white at this transparency over the cells it has passed
-- The marker: a stepped pixel arrow pointing down at the bar, on a 7 by 11 grid of square pixels, a pixel being a sixth of the
-- bar's height. The head sits over the bar (rows 0 to 3), the stem runs through it (rows 4 to 9) and one ink pixel below.
-- Bars { x, y, w, h }: the ink (the colour dilated by one pixel all round, so the ink keeps one thickness round every step),
-- then the colour.
local ARROW_W, ARROW_H = 7, 11
local ARROW_UNIT = 1 / 6 -- a pixel, in bar heights
local ARROW_TOP = 4 -- rows of the arrow above the bar's top edge
local ARROW_INK = { { 0, 0, 7, 3 }, { 1, 3, 5, 1 }, { 2, 4, 3, 7 } }
local ARROW_FILL = { { 1, 1, 5, 1 }, { 2, 2, 3, 1 }, { 3, 3, 1, 7 } }

local gui: ScreenGui? = nil
local nameLabel: TextLabel? = nil
local tierLabel: TextLabel? = nil
local roundLabel: TextLabel? = nil
local feedback: TextLabel? = nil
local hint: TextLabel? = nil
local bar: Frame? = nil -- the trough, a fitted block plate
local goodZone: { Frame } = {} -- the Good band: four frames, the face's two bars cut either side of the Perfect band
local perfectZone: { Frame } = {}
local trail: { Frame } = {} -- the light behind the sweep, a whole cell at a time
local ticker: Frame? = nil -- the marker's holder
local tickerFill: { Frame } = {} -- the marker's colour bars (the variant's ticker colour)
local tickerPos = 0 -- where the marker stands, 0 to 1 along the bar
local trailShown = -1 -- the cell step the trail last drew
local lureChip: Frame? = nil
local lureLabel: TextLabel? = nil
local countdownChip: Frame? = nil
local countdownLabel: TextLabel? = nil
local dots: { Frame } = {}
local hatches: { [Frame]: { Frame } } = {} -- Field UI: a Good piece's hatch lines
local trackStroke: UIStroke? = nil
local instruction: TextLabel? = nil -- Field UI: the one line above the bar
local cueFrame: Frame? = nil
local cueWord: TextLabel? = nil
local cueBars: { Frame } = {} -- the shape beside the word: an X or a tick
local cueToken = 0
local ghostTick: Frame? = nil -- Round 15 (Field UI): where the tap landed, left on the bar for the cue's life

local active = false
local openedAt = 0 -- os.clock() when the bar opened: the press that started the encounter never counts as a tap (CatchTrial.Start.TapGraceSeconds)
local onLeave: (() -> ())? = nil
local leaveButton: TextButton? = nil
local leavePill: ConsoleKit.Pill? = nil -- Round 19A: the Leave pill (its key hint follows the input)
local chipGround: Frame? = nil -- Round 19A: the rarity chip's ground
local awaiting = false -- a tap is in flight; ignore more until the server answers
local tickerSpeed = 1
local startClock = 0
local zoneCenter = 0.5 -- the centre the zones are drawn at right now
local baseCenter = 0.5 -- the sweep's rolled centre, before any drift
local goodWidth = 0.4
local perfectWidth = 0.12
local row: CatchVariants.Row = CatchVariants.Rows[CatchVariants.Default]
local driftPhase = 0
local deadline: number? = nil -- server clock the chase runs out at; nil without a time limit
local holding = false -- the reel's hold is down
local shownSeconds = -1 -- whole seconds the countdown chip last drew
local heldPos: number? = nil -- server-reported position shown while feedback plays
local heldCenter: number? = nil -- where the zone centre was at that tap; the zones sit here while feedback plays
local onTap: ((number) -> ())? = nil
local renderConn: RBXScriptConnection? = nil
local feedbackToken = 0
local alienColor: Color3? = nil
local alienTier = "Common"

local press: () -> () -- defined below; build() wires the backdrop to them
local release: () -> ()
local placeZones: (number) -> ()
local inputKind: () -> string

-- Field UI (Flags.FieldHud): hatching on the Good zone, dark outlines, the instruction line and the cue by the marker. Added to
-- the finished bar; nothing here moves a zone or reads a score.
local function buildField(root: ScreenGui, trough: Frame)
	local ink = Theme.Colors.Outline
	trackStroke = Builder.stroke(trough, Builder.strokeThickness(Look.TrackStrokePx), ink, Enum.ApplyStrokeMode.Border)
	for _, frame in ipairs(goodZone) do
		frame.ClipsDescendants = true
		Builder.stroke(frame, Builder.strokeThickness(Look.ZoneStrokePx), ink, Enum.ApplyStrokeMode.Border)
		local lines: { Frame } = {}
		for index = 1, Look.MaxStripes do
			local line = Builder.frame({
				parent = frame,
				name = "Hatch",
				color = ink,
				transparency = Look.StripeTransparency,
				anchor = Vector2.new(0.5, 0.5),
				zIndex = frame.ZIndex + 1,
			})
			line.Rotation = Look.StripeAngle
			line.Visible = false
			lines[index] = line
		end
		hatches[frame] = lines
	end
	for _, frame in ipairs(perfectZone) do
		Builder.stroke(frame, Builder.strokeThickness(Look.ZoneStrokePx), ink, Enum.ApplyStrokeMode.Border)
	end
	instruction = Builder.label({
		parent = root,
		name = "Instruction",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, Look.InstructionY),
		size = UDim2.fromScale(0.8, 0.04),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 3,
	})
	-- The cue: a dark pill by the marker with a shape (X or tick) and a word, shown after the server's verdict.
	local cue = Builder.frame({
		parent = trough,
		name = "Cue",
		color = ink,
		transparency = 0.15,
		position = UDim2.fromScale(0.5, Look.CueY),
		size = UDim2.fromScale(0.22, 0.9),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = trough.ZIndex + 20,
	})
	cue.Visible = false
	cueFrame = cue
	local tick = Builder.frame({
		parent = trough,
		name = "GhostTick",
		color = Theme.Colors.Close,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(Look.GhostTickWidth, 1),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = trough.ZIndex + 19,
	})
	tick.Visible = false
	ghostTick = tick
	local icon = Builder.frame({
		parent = cue,
		name = "Shape",
		position = UDim2.fromScale(0.04, 0.5),
		size = UDim2.fromScale(0.7, 0.7),
		anchor = Vector2.new(0, 0.5),
		aspect = 1,
		zIndex = cue.ZIndex + 1,
	})
	cueBars = {}
	for index = 1, 2 do
		cueBars[index] = Builder.frame({
			parent = icon,
			name = "Bar" .. index,
			color = Theme.Colors.White,
			anchor = Vector2.new(0.5, 0.5),
			zIndex = cue.ZIndex + 2,
		})
	end
	cueWord = Builder.label({
		parent = cue,
		name = "Word",
		text = "",
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(0.97, 0.5),
		size = UDim2.fromScale(0.62, 0.9),
		anchor = Vector2.new(1, 0.5),
		zIndex = cue.ZIndex + 1,
	})
end

-- Round 19A: the whole bar, flat, in the console style (UI/CaptureBarFlat builds the pieces); the rest of this module runs on them unchanged.
local function buildFlat(root: ScreenGui)
	local pieces = CaptureBarFlat.Build(root, function()
		local callback = onLeave
		if active and callback then
			callback()
		end
	end)
	nameLabel = pieces.nameLabel
	tierLabel = pieces.tierLabel
	chipGround = pieces.chipGround
	instruction = pieces.instruction
	bar = pieces.bar
	goodZone = pieces.goodZone
	perfectZone = pieces.perfectZone
	trail = {}
	ticker = pieces.ticker
	tickerFill = {}
	lureChip = pieces.lureChip
	lureLabel = pieces.lureLabel
	countdownChip = pieces.countdownChip
	countdownLabel = pieces.countdownLabel
	feedback = pieces.feedback
	dots = pieces.dots
	roundLabel = pieces.roundLabel
	leavePill = pieces.leavePill
end

local function build()
	if gui then
		return
	end
	local root = Builder.screen("CaptureBar", 20)
	root.Enabled = false
	gui = root

	-- Full-screen dim that also catches taps anywhere.
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Dim"
	backdrop.AutoButtonColor = false
	backdrop.Text = ""
	backdrop.BorderSizePixel = 0
	backdrop.Position = UDim2.fromScale(0, 0)
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Theme.Colors.Black
	backdrop.BackgroundTransparency = if FLAT then Layout19A.DimTransparency else 1 - Theme.Backdrop
	backdrop.ZIndex = 1
	backdrop.Parent = root
	backdrop.InputBegan:Connect(function(input: InputObject)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			press()
		end
	end)
	backdrop.InputEnded:Connect(function(input: InputObject)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			release()
		end
	end)

	if FLAT then
		buildFlat(root)
		return
	end
	nameLabel = Builder.label({
		parent = root,
		name = "Species",
		text = "",
		textSize = Theme.TextSize.Title,
		position = UDim2.fromScale(0.5, if FIELD then Look.NameY else 0.64),
		size = UDim2.fromScale(0.6, 0.08),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 2,
	})
	tierLabel = Builder.label({
		parent = root,
		name = "Tier",
		text = "",
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(0.5, if FIELD then Look.TierY else 0.705),
		size = UDim2.fromScale(0.4, 0.05),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 2,
	})
	local feedbackLabel = Builder.label({
		parent = root,
		name = "Feedback",
		text = "",
		textSize = Theme.TextSize.Reveal,
		position = UDim2.fromScale(0.5, 0.52),
		size = UDim2.fromScale(0.6, 0.1),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 3,
	})
	feedbackLabel.Visible = false
	feedback = feedbackLabel

	-- The bar: a fitted dark plate in cells (the trough), the Good and Perfect bands under its grout, the trail of light over its
	-- cells, the marker over all. Every piece is placed from the plate's grid (Builder.blockGrid), again when the plate redraws.
	local trough = Builder.blockPlate({
		parent = root,
		name = "Bar",
		color = Theme.Block.Trough,
		position = UDim2.fromScale(0.5, 0.8),
		size = UDim2.fromScale(0.6, 0.06),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 2,
	})
	bar = trough
	local layers = Theme.Block.Layer
	local function band(name: string, color: Color3, z: number, transparency: number): { Frame }
		local frames: { Frame } = {}
		for index = 1, 2 do
			local frame = Builder.frame({
				parent = trough,
				name = name,
				color = color,
				transparency = transparency,
				size = UDim2.fromScale(0, 0),
				zIndex = z,
			})
			frames[index] = frame
		end
		return frames
	end
	-- Under the grout (the Bar layer), so a band reads as lit cells. The Good band is two pieces, either side of the Perfect band,
	-- so no two bands overlap on the one layer (siblings at one ZIndex have no order to rely on).
	goodZone = band("Good", Theme.Colors.Confirm, trough.ZIndex + layers.Bar, 0)
	for _, frame in ipairs(band("Good", Theme.Colors.Confirm, trough.ZIndex + layers.Bar, 0)) do
		table.insert(goodZone, frame)
	end
	perfectZone = band("Perfect", Theme.Colors.Featured, trough.ZIndex + layers.Bar, 0)
	trail = band("Trail", Theme.Colors.White, Builder.blockTop(trough), TRAIL_ALPHA)
	local top = Builder.blockTop(trough) + 1
	local marker = Builder.frame({
		parent = trough,
		name = "Ticker",
		position = UDim2.fromScale(0, -ARROW_TOP * ARROW_UNIT),
		size = UDim2.fromScale(1, ARROW_H * ARROW_UNIT),
		anchor = Vector2.new(0.5, 0),
		aspect = ARROW_W / ARROW_H,
		zIndex = top,
	})
	tickerFill = {}
	for layer, bars in ipairs({ ARROW_INK, ARROW_FILL }) do
		for _, rect in ipairs(bars) do
			local piece = Builder.frame({
				parent = marker,
				name = if layer == 1 then "Ink" else "Fill",
				position = UDim2.fromScale(rect[1] / ARROW_W, rect[2] / ARROW_H),
				size = UDim2.fromScale(rect[3] / ARROW_W, rect[4] / ARROW_H),
				color = if layer == 1 then Theme.Colors.Outline else Theme.Colors.White,
				zIndex = top + layer,
			})
			if layer == 2 then
				table.insert(tickerFill, piece)
			end
		end
	end
	ticker = marker
	Builder.onBlockRedraw(trough, function()
		trailShown = -1
		placeZones(zoneCenter)
	end)

	-- Lure chip above the bar's left end, in the clear column beside the centred tier label. Shown only
	-- for an encounter the server says consumed a lure. An edged block (a transient: eight frames).
	local chip = Builder.blockPlate({
		parent = root,
		name = "Lure",
		color = Theme.Colors.Select,
		cells = false,
		edges = true,
		position = UDim2.fromScale(0.2, 0.74),
		size = UDim2.fromScale(0.2, 0.05),
		anchor = Vector2.new(0, 0.5),
		zIndex = 2,
	})
	chip.Visible = false
	lureChip = chip
	lureLabel = Builder.label({
		parent = chip,
		name = "Text",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.86, 0.75),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(chip),
	})

	-- Chase clock above the bar's right end, mirroring the lure chip. Shown only for an encounter with a deadline.
	local timer = Builder.blockPlate({
		parent = root,
		name = "Countdown",
		color = Theme.Block.Trough,
		cells = false,
		edges = true,
		position = UDim2.fromScale(0.8, 0.74),
		size = UDim2.fromScale(0.2, 0.05),
		anchor = Vector2.new(1, 0.5),
		zIndex = 2,
	})
	timer.Visible = false
	countdownChip = timer
	countdownLabel = Builder.label({
		parent = timer,
		name = "Text",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.86, 0.75),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(timer),
	})

	-- Sweeps left as three square flat blocks under the bar.
	local dotRow = Builder.frame({
		parent = root,
		name = "Sweeps",
		position = UDim2.fromScale(0.5, 0.87),
		size = UDim2.fromScale(0.12, 0.03),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 2,
	})
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0.08, 0)
	layout.Parent = dotRow
	dots = {}
	for i = 1, Config.CaptureSweepsPerEncounter do
		local dot = Builder.blockPlate({
			parent = dotRow,
			name = "Dot" .. i,
			color = Theme.Colors.White,
			size = UDim2.fromScale(0.2, 1),
			aspect = 1,
			rows = Theme.Block.MinRows,
			cells = false,
			zIndex = 2,
		})
		dot.LayoutOrder = i
		table.insert(dots, dot)
	end

	roundLabel = Builder.label({
		parent = root,
		name = "Round",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.915),
		size = UDim2.fromScale(0.3, 0.04),
		anchor = Vector2.new(0.5, 0.5),
		color = Theme.Colors.Heading,
		strokeColor = Theme.Colors.Black,
		zIndex = 2,
	})
	hint = Builder.label({
		parent = root,
		name = "Hint",
		text = Strings.CATCH_TAP_HINT,
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.96),
		size = UDim2.fromScale(0.3, 0.04),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 2,
	})
	if FIELD then
		buildField(root, trough)
	end
	if Flags.Round18 then
		-- Round 18 (O18, "no catch exit"): a visible Leave in the cream secondary console style, between the thumbstick and the jump
		-- button, taller than the touch floor, and the round line moves aside for it.
		local round = roundLabel
		if round then
			round.Position = UDim2.fromScale(CatchTrial.Leave.RoundLabelPosition[1], CatchTrial.Leave.RoundLabelPosition[2])
		end
		local console = Theme.Console
		local holder = Builder.blockButton({
			parent = root,
			name = "LeaveButton",
			text = Strings.CATCH_LEAVE,
			color = console.Cream,
			position = UDim2.fromScale(CatchTrial.Leave.ButtonPosition[1], CatchTrial.Leave.ButtonPosition[2]),
			size = UDim2.fromScale(CatchTrial.Leave.ButtonSize[1], CatchTrial.Leave.ButtonSize[2]),
			anchor = Vector2.new(0.5, 0.5),
			zIndex = 4,
			hit = true, -- the 44 px touch floor
		}, function()
			local callback = onLeave
			if active and callback then
				callback()
			end
		end)
		local leave = holder:FindFirstChild("Face") :: TextButton
		leave.TextColor3 = console.Plum
		for _, child in ipairs(leave:GetChildren()) do
			if child:IsA("UIStroke") then
				child.Color = console.Cream -- plum letters with a cream edge on the cream face
			end
		end
		leaveButton = leave
	end
end

-- Puts `frames` (a band's two bars) over `left` to `left + width` of the bar, cut to the trough's face.
local function placeBand(frames: { Frame }, grid: BlockMath.Grid?, left: number, width: number, first: number?)
	local from = (first or 1) - 1
	local rects = if grid then BlockMath.Span(grid, left, width) else CatchLayoutMath.FlatSpan(left, width) -- flat (Round 19A): no cells
	for index, rect in ipairs(rects) do
		local frame = frames[from + index]
		if frame then
			frame.Position = UDim2.fromScale(rect.x, rect.y)
			frame.Size = UDim2.fromScale(rect.w, rect.h)
			frame.Visible = rect.w > 0
			local lines = hatches[frame]
			if lines then
				local count = CatchCue.StripeCount(rect.w, Look.StripeStep, #lines)
				for k, line in ipairs(lines) do
					line.Visible = k <= count
					if k <= count then
						line.Position = UDim2.fromScale((k - 0.5) * Look.StripeStep / rect.w, 0.5)
						line.Size = UDim2.fromScale(Look.StripeThickness / rect.w, 3)
					end
				end
			end
		end
	end
end

-- Moves the marker to `pos` along the bar and lets the trail catch up a whole cell at a time (redrawn only when it steps).
local function placeTicker(pos: number)
	tickerPos = pos
	local plate, marker = bar, ticker
	if FLAT then
		if marker then
			marker.Position = UDim2.fromScale(math.clamp(pos, 0, 1), -Layout19A.MarkerAbove)
		end
		return
	end
	local grid = if plate then Builder.blockGrid(plate) else nil
	if not grid or not marker then
		return
	end
	marker.Position = UDim2.fromScale(BlockMath.Along(grid, pos), -ARROW_TOP * ARROW_UNIT)
	local step = BlockMath.CellStep(grid.cols, pos)
	if step ~= trailShown then
		trailShown = step
		placeBand(trail, grid, 0, step)
	end
end

-- Draw both zones centred on `center` at their current widths (the widths never drift, only the centre), exactly where the
-- server scores them, on the trough's face.
placeZones = function(center: number)
	zoneCenter = center
	local plate = bar
	local grid = if plate and not FLAT then Builder.blockGrid(plate) else nil
	if not grid and not FLAT then
		return
	end
	local goodLeft, goodSpan = Capture.zoneSpan(center, goodWidth)
	local perfectLeft, perfectSpan = Capture.zoneSpan(center, perfectWidth)
	placeBand(perfectZone, grid, perfectLeft, perfectSpan)
	-- The Good band either side of the Perfect one: together they cover exactly the Good span.
	placeBand(goodZone, grid, goodLeft, math.max(0, perfectLeft - goodLeft), 1)
	local perfectRight = perfectLeft + perfectSpan
	placeBand(goodZone, grid, perfectRight, math.max(0, goodLeft + goodSpan - perfectRight), 3)
	placeTicker(tickerPos)
end

local function setZones(center: number, good: number, perfect: number)
	baseCenter = center
	goodWidth = good
	perfectWidth = perfect
	placeZones(center)
end

-- Where the variant's drift has the zone centre at server time `now` (the rolled centre when it is still).
local function centerAt(now: number): number
	if row.driftAmplitude <= 0 then
		return baseCenter
	end
	return Capture.driftCenter(now - startClock, baseCenter, row.driftAmplitude, row.driftPeriodSeconds, driftPhase, row.driftClampMin, row.driftClampMax)
end

-- The player's current input family for the instruction line.
function inputKind(): string
	-- Round 19C: follow UserInputService.PreferredInput (what the device is mostly driven by), so a touch device shows tap wording and
	-- no key cap even after one scripted keyboard event; the last input type is the fallback where it cannot be read.
	local ok, preferred = pcall(function()
		return UserInputService.PreferredInput
	end)
	if ok and Builder.console19C() then
		if preferred == Enum.PreferredInput.Touch then
			return "Touch"
		elseif preferred == Enum.PreferredInput.Gamepad then
			return "Gamepad"
		elseif preferred == Enum.PreferredInput.KeyboardAndMouse then
			return "Keyboard"
		end
	end
	local last = UserInputService:GetLastInputType()
	if last == Enum.UserInputType.Gamepad1 or last == Enum.UserInputType.Gamepad2 then
		return "Gamepad"
	elseif last == Enum.UserInputType.Keyboard then
		return "Keyboard"
	end
	return "Touch"
end

-- The hint under the bar: the row's own, or the hold hint while the reel's hold is down.
local function setHolding(on: boolean)
	holding = on
	local label = hint
	if label then
		local holdKey = row.holdHintKey
		label.Text = Builder.text(if on and holdKey ~= nil then holdKey else row.hintKey)
	end
	local line = instruction
	if line then
		local key = row.hintKey
		if on and row.holdHintKey ~= nil then
			key = row.holdHintKey
		elseif key == "CATCH_TAP_HINT" then
			key = if FLAT then CatchLayoutMath.InstructionKey(inputKind()) else CatchCue.InstructionKey(inputKind())
		end
		line.Text = Builder.text(key)
	end
end

local function setSweeps(left: number)
	for i, dot in ipairs(dots) do
		if FLAT then
			dot.BackgroundColor3 = if i <= left then Theme.Console.Mint else Theme.Console.PlumSoft
		else
			Builder.setBlockColor(dot, if i <= left then Theme.Colors.White else Theme.Block.Trough)
		end
	end
end

local function setRound(round: number, total: number)
	if roundLabel then
		roundLabel.Text = if total > 1 then Strings.CATCH_ROUND:format(round, total) else ""
	end
end

local function showFeedback(text: string, color: Color3)
	local label = feedback
	if not label then
		return
	end
	feedbackToken += 1
	local token = feedbackToken
	label.Text = text
	label.TextColor3 = color
	if Builder.console19C() then
		-- Round 19C: cream pill, plum type, the verdict's colour only as a small band (amber perfect, mint caught, muted plum a miss)
		label.TextSize = Builder.textPx(Theme.TextSize.Label)
		local accent = if color == Theme.Colors.Close then Theme.Console.PlumSoft elseif color == Theme.Colors.Featured then Theme.Colors.Featured else Theme.Console.Mint
		Builder.resultPill(label, accent)
	end
	label.Visible = true
	Builder.pop(label, if Builder.console19C() then 1.15 else 1.4)
	task.delay(0.7, function()
		if feedbackToken == token and label then
			label.Visible = false
		end
	end)
end

local function flashZone()
	if not Prefs.Flashes() then
		return -- Flashes off: the bands do not blink white (the hit still reads from the sound, the result and the bar)
	end
	-- One out-and-back over Look.FlashPeriod (it was three in under half a second, more than three flashes a second as a burst).
	local info = TweenInfo.new(SpectacleData.Look.FlashPeriod / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true)
	for _, frame in ipairs(goodZone) do
		TweenService:Create(frame, info, { BackgroundColor3 = Theme.Colors.White }):Play()
	end
end

-- A scored hit flashes the zone bands in the alien's colour (a Perfect the Perfect band too): SpectacleMath.Flashes times, each one
-- out and back over Spectacle.Look.FlashPeriod; the bands end on their own colour.
local function flashAlien(hit: Types.HitOutcome?)
	local color = alienColor
	local count = SpectacleMath.Flashes(alienTier, hit)
	if not color or count <= 0 then
		return
	end
	-- Flashes off: one slow out-and-back fade of the zone colour instead of the quick repeats.
	local soft = not Prefs.Flashes()
	local info = if soft
		then TweenInfo.new(Comfort.SoftZoneFlashPeriod / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true)
		else TweenInfo.new(SpectacleData.Look.FlashPeriod / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, count - 1, true)
	for _, frame in ipairs(goodZone) do
		TweenService:Create(frame, info, { BackgroundColor3 = color }):Play()
	end
	if hit == "Perfect" then
		local bright = color:Lerp(Theme.Colors.White, 0.4)
		for _, frame in ipairs(perfectZone) do
			TweenService:Create(frame, info, { BackgroundColor3 = bright }):Play()
		end
	end
end

-- Field UI: the word and shape by the marker for the server's verdict, and the red track outline on a miss.
local function showCue(hit: string?, pos: number?, near: boolean?)
	local frame, word = cueFrame, cueWord
	if not frame or not word then
		return
	end
	local kind = CatchCue.CueFor(hit)
	local color = if kind == "miss" then Theme.Colors.Close elseif kind == "perfect" then Theme.Colors.Featured else Theme.Colors.Confirm
	word.Text = if kind == "miss" and near then Strings.CATCH_NEAR_MISS elseif kind == "miss" then Strings.CATCH_FIELD_MISS elseif kind == "perfect" then Strings.CATCH_FIELD_PERFECT else Strings.CATCH_FIELD_GOOD
	word.TextColor3 = color
	local a, b = cueBars[1], cueBars[2]
	if a and b then
		a.BackgroundColor3 = color
		b.BackgroundColor3 = color
		if kind == "miss" then
			a.Position = UDim2.fromScale(0.5, 0.5)
			a.Size = UDim2.fromScale(0.2, 0.95)
			a.Rotation = 45
			b.Position = UDim2.fromScale(0.5, 0.5)
			b.Size = UDim2.fromScale(0.2, 0.95)
			b.Rotation = -45
		else
			a.Position = UDim2.fromScale(0.3, 0.64)
			a.Size = UDim2.fromScale(0.2, 0.42)
			a.Rotation = -45
			b.Position = UDim2.fromScale(0.62, 0.46)
			b.Size = UDim2.fromScale(0.2, 0.9)
			b.Rotation = 45
		end
	end
	local plate = bar
	local grid = if plate then Builder.blockGrid(plate) else nil
	local along = if grid and pos ~= nil and pos >= 0 then BlockMath.Along(grid, pos) else tickerPos
	frame.Position = UDim2.fromScale(math.clamp(along, 0.12, 0.88), Look.CueY)
	frame.Visible = true
	-- Round 15: the marker keeps moving, so a tick stays where the tap landed (red for a miss, the hit colour for a hit), static.
	local tick = ghostTick
	if tick then
		if grid and pos ~= nil and pos >= 0 then
			tick.Position = UDim2.fromScale(along, 0.5)
			tick.BackgroundColor3 = color
			tick.Visible = true
		else
			tick.Visible = false
		end
	end
	-- The cue and the instruction share the strip above the bar (seen in Studio: "Miss" drew under "Tap before it bolts!"), so the
	-- instruction steps aside for the cue's short life.
	local line = instruction
	if line then
		line.TextTransparency = 1
		local lineStroke = line:FindFirstChildWhichIsA("UIStroke")
		if lineStroke then
			lineStroke.Transparency = 1
		end
	end
	cueToken += 1
	local token = cueToken
	task.delay(Look.CueSeconds, function()
		if cueToken == token and frame then
			frame.Visible = false
			if ghostTick then
				ghostTick.Visible = false
			end
			if line then
				line.TextTransparency = 0
				local lineStroke = line:FindFirstChildWhichIsA("UIStroke")
				if lineStroke then
					lineStroke.Transparency = 0
				end
			end
		end
	end)
	-- A miss turns the track outline red and back; reduced motion or flashes off keep the word and shape only.
	local stroke = trackStroke
	if kind == "miss" and stroke and Prefs.Flashes() and not Prefs.ReducedMotion() then
		stroke.Color = Theme.Colors.Close
		TweenService:Create(stroke, TweenInfo.new(Look.MissFlashSeconds, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { Color = Theme.Colors.Outline }):Play()
	end
end

local function tap()
	if not active or awaiting or not onTap then
		return
	end
	local tapTime = workspace:GetServerTimeNow()
	if tapTime < startClock then
		return -- the next sweep has not started yet; not a miss, just ignored
	end
	awaiting = true
	heldPos = Capture.position(tapTime - startClock, tickerSpeed)
	heldCenter = centerAt(tapTime)
	onTap(tapTime)
end

-- A press scores at once on tap control; on the reel it starts the hold and the release scores.
function press()
	if not active then
		return
	end
	if Flags.Round18 and os.clock() - openedAt < CatchTrial.Start.TapGraceSeconds then
		return -- Round 18: the press that started this encounter (or one still bouncing) is not a timing tap
	end
	if row.control ~= "release" then
		tap()
		return
	end
	if awaiting or holding then
		return
	end
	setHolding(true)
	if ticker then
		Builder.pop(ticker)
	end
end

-- The release is the reel's tap: tap() stamps the release time, so the server judges when the player let go.
function release()
	if not holding then
		return
	end
	setHolding(false)
	tap()
end

-- Redraw the countdown chip from the server clock; red and a pop each second for the last few.
local function updateCountdown(now: number)
	local limit = deadline
	local label = countdownLabel
	if limit == nil or not label then
		return
	end
	local left = math.max(0, math.ceil(limit - now))
	if left == shownSeconds then
		return
	end
	shownSeconds = left
	label.Text = Strings.CATCH_TIME_LEFT:format(left)
	if left <= CatchVariants.CountdownUrgentSeconds then
		label.TextColor3 = Theme.Colors.Close
		Builder.pop(label)
	else
		label.TextColor3 = Theme.Colors.White
	end
end

local function onRender()
	local t = ticker
	if not t then
		return
	end
	local now = workspace:GetServerTimeNow()
	local held = heldPos
	local pos: number = if held ~= nil then held else Capture.position(now - startClock, tickerSpeed)
	placeTicker(pos)
	local center = centerAt(now)
	if row.driftAmplitude > 0 then
		-- While a tap's feedback shows, the zones stay where that tap was scored.
		placeZones(if held ~= nil then heldCenter or zoneCenter else center)
	end
	updateCountdown(now)

	-- The chase ran out: freeze the bar where it is and send one last tap a beat later; the server declares the loss.
	local limit = deadline
	if limit ~= nil and now >= limit and active and not awaiting then
		awaiting = true
		heldPos = pos
		heldCenter = center
		local send = onTap
		task.delay(CatchVariants.DeadlineTapDelaySeconds, function()
			if active and send ~= nil and onTap == send then
				send(workspace:GetServerTimeNow())
			end
		end)
	end
end

local function bindInput()
	ContextActionService:BindAction(ACTION_NAME, function(_name: string, state: Enum.UserInputState, _input: InputObject)
		if state == Enum.UserInputState.Begin then
			press()
		elseif state == Enum.UserInputState.End then
			release()
		elseif state == Enum.UserInputState.Cancel then
			setHolding(false) -- the hold was interrupted (focus lost): drop it without scoring
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
	if Flags.Round18 then
		-- Round 18: the keyboard and controller exits. Not Escape (Roblox owns it).
		local codes: { Enum.KeyCode } = {}
		for _, name in ipairs(CatchTrial.Leave.CancelKeys) do
			table.insert(codes, (Enum.KeyCode :: any)[name])
		end
		for _, name in ipairs(CatchTrial.Leave.CancelButtons) do
			table.insert(codes, (Enum.KeyCode :: any)[name])
		end
		ContextActionService:BindAction(LEAVE_ACTION_NAME, function(_name: string, state: Enum.UserInputState, _input: InputObject)
			if state == Enum.UserInputState.Begin and active then
				local callback = onLeave
				if callback then
					callback()
				end
			end
			return Enum.ContextActionResult.Sink
		end, false, table.unpack(codes))
	end
end

local function unbindInput()
	ContextActionService:UnbindAction(ACTION_NAME)
	ContextActionService:UnbindAction(LEAVE_ACTION_NAME)
end

-- Public API -------------------------------------------------------------


function CaptureBar.Begin(info: BeginInfo)
	build()
	local root = gui
	if not root then
		return
	end
	local params = info.params
	active = true
	openedAt = os.clock()
	onLeave = info.onLeave
	awaiting = false
	heldPos = nil
	heldCenter = nil
	onTap = info.onTap
	tickerSpeed = params.tickerSpeed
	startClock = params.startClock
	row = CatchVariants.Rows[params.variant] or CatchVariants.Rows[CatchVariants.Default]
	driftPhase = params.driftPhase
	deadline = params.deadline
	alienColor = info.alienColor
	alienTier = info.tier or "Common"
	setZones(params.zoneCenter, params.goodZone, params.perfectZone)
	if not FLAT then -- Round 19A: the flat bar's colours are the console's, whatever the variant
		for _, frame in ipairs(goodZone) do
			frame.BackgroundColor3 = Theme.Colors[row.look.zone] or Theme.Colors.Confirm
		end
		for _, frame in ipairs(tickerFill) do
			frame.BackgroundColor3 = Theme.Colors[row.look.ticker] or Theme.Colors.White
		end
	end
	placeTicker(0)
	setSweeps(params.sweepsLeft)
	setRound(params.round, params.roundsTotal)
	if nameLabel then
		nameLabel.Text = info.speciesName
		if FLAT and chipGround then
			CaptureBarFlat.CentreGroup(nameLabel, chipGround) -- the name and its chip as one centred pair
		end
	end
	if tierLabel then
		tierLabel.Text = info.tierName
		if FLAT then
			-- A chip: plum-violet ground for Common and Secret (grey and near black do not read on cream), else the tier's colour.
			local ground = chipGround
			if ground then
				ground.BackgroundColor3 = if Discovery.PlumPillTiers[info.tier or "Common"] then Theme.Console.PlumSoft else info.tierColor
			end
			tierLabel.TextColor3 = Theme.Colors.White
		else
			tierLabel.TextColor3 = info.tierColor
		end
	end
	if feedback then
		feedback.Visible = false
		feedback.Text = "" -- a stale "Good!" from the last catch must not read as this one's
	end
	if hint then
		hint.Visible = true
	end
	setHolding(false)
	if FIELD then
		if hint then
			hint.Visible = false -- the one instruction line above the bar replaces the bottom line
		end
		if cueFrame then
			cueFrame.Visible = false
		end
		if ghostTick then
			ghostTick.Visible = false
		end
		for _, frame in ipairs(tickerFill) do
			frame.BackgroundColor3 = Theme.Colors.White -- light fill on every world and variant
		end
	end
	shownSeconds = -1
	local timer, timerLabel = countdownChip, countdownLabel
	if timer and timerLabel then
		timer.Visible = params.deadline ~= nil
		timerLabel.TextColor3 = Theme.Colors.White
		if params.deadline ~= nil then
			updateCountdown(workspace:GetServerTimeNow())
			Builder.pop(timer)
		end
	end
	local chip, chipLabel = lureChip, lureLabel
	if chip and chipLabel then
		local lure = params.lure
		chip.Visible = lure ~= nil
		if lure then
			chipLabel.Text = Strings.CATCH_LURE_USED:format(Builder.text("LURE_" .. lure))
			Builder.pop(chip)
		end
	end
	local pill = leavePill
	if FLAT and pill then
		pill.setKey(CatchLayoutMath.LeaveKey(inputKind())) -- Q, B or none (touch); the word is always Leave
	elseif Flags.Round18 and leaveButton then
		local kind = inputKind()
		leaveButton.Text = if kind == "Keyboard" then Strings.CATCH_LEAVE_KEY elseif kind == "Gamepad" then Strings.CATCH_LEAVE_PAD else Strings.CATCH_LEAVE
	end
	root.Enabled = true
	if bar then
		Builder.open(bar)
	end
	Builder.playSound(Sounds.BarOpen) -- once per catch: the bar's later rounds re-arm through ApplyResult, not Begin
	if Flags.FieldHud and info.tier ~= nil and SoundCuesData.RareEncounterTiers[info.tier] then
		SoundCues.Play("RareEncounter") -- Round 16: a Rare or better alien is heard before it is read
	end
	-- The variant's name lands as the bar opens ("Cast!", "Chase!").
	local nameKey = row.nameKey
	if nameKey ~= nil then
		task.delay(Theme.Tween.Open, function()
			if active then
				showFeedback(Builder.text(nameKey), Theme.Colors.Featured)
			end
		end)
	end
	bindInput()
	if renderConn then
		renderConn:Disconnect()
	end
	renderConn = RunService.RenderStepped:Connect(onRender)
end

-- Show the server's verdict and, for continued sweeps, re-arm the bar for the next one.
function CaptureBar.ApplyResult(result: Types.CaptureHitResult)
	if not active then
		return
	end
	setHolding(false)
	if result.pos ~= nil and result.pos >= 0 then
		heldPos = result.pos
	end
	if result.zoneAt ~= nil then
		heldCenter = result.zoneAt
	end
	local hit = result.hit
	if result.outcome == "Fled" then
		-- A chase whose clock ran out bolted; any other flight is the usual escape.
		local limit = deadline
		local bolted = limit ~= nil and workspace:GetServerTimeNow() >= limit
		showFeedback(if bolted then Strings.CATCH_BOLTED else Strings.CATCH_ESCAPED, Theme.Colors.Close)
		if FIELD then
			showCue("Miss", result.pos)
		end
		outcomeSound("Fled", Sounds.Fled)
		return
	end
	if hit == "Perfect" or hit == "Good" then
		flashAlien(hit)
	end
	if FIELD then
		local tapPos = result.pos
		local nearCue = hit ~= "Perfect" and hit ~= "Good" and tapPos ~= nil and tapPos >= 0
			and Capture.isNearMiss(tapPos, heldCenter or zoneCenter, goodWidth, Config.CaptureNearMissWidth)
		showCue(hit, result.pos, nearCue)
	end
	-- Field UI (Round 14, seen in Studio): the cue by the marker already says Perfect, Good or Miss, so the big centre word is
	-- kept only for what the cue does not say (a wiggle, a near miss, a flight). One verdict, said once.
	if hit == "Perfect" then
		if not FIELD or FLAT then
			showFeedback(Strings.CATCH_PERFECT, Theme.Colors.Featured)
		end
		outcomeSound("Perfect", Sounds.Perfect)
	elseif hit == "Good" then
		if result.outcome == "Wiggle" then
			showFeedback(Strings.CATCH_WIGGLE, Theme.Colors.Select)
			outcomeSound("Wiggle", Sounds.Wiggle)
		else
			if not FIELD or FLAT then
				showFeedback(Strings.CATCH_GOOD, Theme.Colors.Confirm)
			end
			outcomeSound("Catch", Sounds.CatchHit)
		end
	else
		local pos = result.pos
		local near = false
		if pos ~= nil and pos >= 0 then
			near = Capture.isNearMiss(pos, heldCenter or zoneCenter, goodWidth, Config.CaptureNearMissWidth)
		end
		if not FIELD or FLAT then -- Field UI: a near miss is said once, by the cue chip ("So close!")
			showFeedback(if near then Strings.CATCH_NEAR_MISS else Strings.CATCH_MISS, Theme.Colors.Close)
		end
		outcomeSound("Miss", Sounds.Miss)
		if near then
			flashZone()
		end
		if bar then
			Builder.shake(bar)
		end
	end
	if result.outcome == "Caught" then
		return
	end

	-- A won round of a multi-round catch: after the hit lands, name the next round and nudge the bar
	-- before its sweep starts (the server waits CaptureSweepLeadSeconds, so the intro fits in between).
	if result.outcome == "Round" and result.round then
		local nextRound = result.round
		task.delay(ROUND_INTRO_DELAY, function()
			if not active then
				return
			end
			showFeedback(Strings.CATCH_ROUND_INTRO:format(nextRound), Theme.Colors.Featured)
			if bar then
				Builder.shake(bar, ROUND_INTRO_SHAKE)
			end
		end)
	end

	-- continued sweeps: new zone (new round) or same zone, ticker restarts at nextStartClock
	if result.zoneCenter and result.goodZone and result.perfectZone then
		setZones(result.zoneCenter, result.goodZone, result.perfectZone)
	end
	if result.driftPhase ~= nil then
		driftPhase = result.driftPhase
	end
	if result.sweepsLeft then
		setSweeps(result.sweepsLeft)
	end
	if result.round and result.roundsTotal then
		setRound(result.round, result.roundsTotal)
	end
	if result.nextStartClock then
		startClock = result.nextStartClock
	end
	local wait = math.max(0, startClock - workspace:GetServerTimeNow())
	task.delay(wait, function()
		if active then
			heldPos = nil
			heldCenter = nil
			awaiting = false
		end
	end)
end

function CaptureBar.End()
	if not active then
		return
	end
	active = false
	awaiting = false
	deadline = nil
	setHolding(false)
	onTap = nil
	onLeave = nil
	unbindInput()
	if renderConn then
		renderConn:Disconnect()
		renderConn = nil
	end
	if lureChip then
		lureChip.Visible = false
	end
	if countdownChip then
		countdownChip.Visible = false
	end
	local root = gui
	if bar and root then
		Builder.close(bar, function()
			if not active then
				root.Enabled = false
			end
		end)
	elseif root then
		root.Enabled = false
	end
end

return CaptureBar
