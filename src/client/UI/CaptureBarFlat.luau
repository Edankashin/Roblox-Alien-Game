--!strict
-- StarterPlayerScripts.Client.UI.CaptureBarFlat: the pieces of the Round 19A catch bar (UI/CaptureBar behind Flags.Round19A with Round18):
-- a cream console panel low on the screen holding one name line with a rarity chip, one timing instruction and a flat track (a muted
-- miss tint, one mint Good band, a gold Perfect band with a diamond, a plum pointer), with Leave as a secondary pill under it. All
-- positions come from data/CatchLayout19A (the rectangle maths and their overlap checks are Shared/CatchLayoutMath). Builds and returns
-- the pieces; CaptureBar keeps the zones, the marker's motion, the results and the input. Presentation only.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local CatchLayoutMath = require(Shared:WaitForChild("CatchLayoutMath"))
local Layout19A = require(Shared:WaitForChild("data"):WaitForChild("CatchLayout19A"))
local Builder = require(script.Parent.Builder)
local ConsoleKit = require(script.Parent.ConsoleKit)

local CaptureBarFlat = {}

export type Pieces = {
	nameLabel: TextLabel,
	tierLabel: TextLabel,
	chipGround: Frame,
	instruction: TextLabel,
	bar: Frame,
	goodZone: { Frame },
	perfectZone: { Frame },
	ticker: Frame,
	lureChip: Frame,
	lureLabel: TextLabel,
	countdownChip: Frame,
	countdownLabel: TextLabel,
	feedback: TextLabel,
	dots: { Frame },
	roundLabel: TextLabel,
	leavePill: ConsoleKit.Pill,
}

-- Centres the name and its rarity chip as one pair on the panel's middle, once the name's text is set (CaptureBar calls it per catch).
function CaptureBarFlat.CentreGroup(nameLabel: TextLabel, chip: Frame)
	local camera = workspace.CurrentCamera
	local screen = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	if screen.X <= 0 or screen.Y <= 0 then
		return
	end
	local rects = Layout19A.Rects
	local panel = rects.Panel
	local boxH = (rects.Name.y1 - rects.Name.y0) * screen.Y
	local px = math.max(Theme.TextSize.Min, math.floor(boxH * Theme.TextScale.OneLineFill))
	local widthPx = TextService:GetTextSize(nameLabel.Text, px, nameLabel.Font, Vector2.new(10000, 10000)).X
	local maxName = (rects.Round.x1 - 0.005) -- name never reaches the Round label
	local chipW = rects.Chip.x1 - rects.Chip.x0
	local gap = Layout19A.GroupGapShare
	local centre = (panel.x0 + panel.x1) / 2
	local widest = 2 * (centre - maxName) - gap - chipW
	local textW = math.min(widthPx / screen.X * 1.04, math.max(widest, 0.05))
	local nameX, chipX = CatchLayoutMath.GroupSpan(textW, chipW, gap, centre)
	nameLabel.Position = UDim2.fromScale(nameX, rects.Name.y0)
	nameLabel.Size = UDim2.fromScale(textW, rects.Name.y1 - rects.Name.y0)
	nameLabel.TextXAlignment = Enum.TextXAlignment.Center
	chip.Position = UDim2.fromScale(chipX, rects.Chip.y0)
end

function CaptureBarFlat.Build(root: ScreenGui, onLeave: () -> ()): Pieces
	local C = Theme.Console
	local rects = Layout19A.Rects
	local function at(name: string): (UDim2, UDim2)
		local r = rects[name]
		return UDim2.fromScale(r.x0, r.y0), UDim2.fromScale(r.x1 - r.x0, r.y1 - r.y0)
	end
	local panelPos, panelSize = at("Panel")
	ConsoleKit.panel({ parent = root, name = "CatchPanel", position = panelPos, size = panelSize, zIndex = 2 })

	local namePos, nameSize = at("Name")
	local nameLabel = ConsoleKit.text({ parent = root, name = "Species", text = "", position = namePos, size = nameSize, xAlign = Enum.TextXAlignment.Center, zIndex = 8, textSize = Theme.TextSize.Title })
	local chipPos, chipSize = at("Chip")
	local ground = Builder.frame({ parent = root, name = "RarityChip", position = chipPos, size = chipSize, color = C.PlumSoft, corner = Theme.Corner.Pill, stroke = 2, strokeColor = C.Plum, zIndex = 8 })
	local chipLabel = Builder.label({ parent = ground, name = "Tier", text = "", textSize = Theme.TextSize.Label, color = Theme.Colors.White, strokeColor = C.Plum, stroke = 2, position = UDim2.fromScale(0.08, 0.08), size = UDim2.fromScale(0.84, 0.84), zIndex = 9 })
	Builder.oneLine(chipLabel)
	local instPos, instSize = at("Instruction")
	local instruction = ConsoleKit.text({ parent = root, name = "Instruction", text = "", position = instPos, size = instSize, color = C.Ink, zIndex = 8, textSize = Theme.TextSize.Body })

	-- The track: the miss area is a muted plum-cream tint; the Good band mint, the Perfect band gold, each edged in plum.
	local barPos, barSize = at("Bar")
	local track = Builder.frame({ parent = root, name = "Bar", position = barPos, size = barSize, color = C.PlumSoft:Lerp(C.Cream, Layout19A.MissTint), corner = 4, stroke = Layout19A.TrackStrokePx, strokeColor = C.Plum, zIndex = 6 })
	local function band(name: string, color: Color3, z: number, count: number): { Frame }
		local frames: { Frame } = {}
		for index = 1, count do
			local frame = Builder.frame({ parent = track, name = name, color = color, size = UDim2.fromScale(0, 1), zIndex = z })
			frame.Visible = false
			Builder.stroke(frame, Layout19A.ZoneStrokePx, C.Plum, Enum.ApplyStrokeMode.Border)
			frames[index] = frame
		end
		return frames
	end
	local goodZone = band("Good", C.Mint, 7, 4) -- 1 and 3 are drawn (either side of the Perfect band), as placeBand's `first` expects
	local perfectZone = band("Perfect", C.Stamp, 8, 2)
	-- A shape cue that works without colour: a cream diamond in the gold centre (and the plum edges round both bands).
	local gem = Builder.frame({ parent = perfectZone[1], name = "Gem", position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(0.5, 0.5), anchor = Vector2.new(0.5, 0.5), color = C.Cream, stroke = 2, strokeColor = C.Plum, aspect = 1, zIndex = 9 })
	gem.Rotation = 45
	-- The marker: a plum pointer (a T head over a stem), one colour that reads on mint, gold and tint alike.
	local total = Layout19A.MarkerAbove + 1 + Layout19A.MarkerBelow
	local marker = Builder.frame({ parent = track, name = "Ticker", position = UDim2.fromScale(0, -Layout19A.MarkerAbove), size = UDim2.fromScale(Layout19A.MarkerStem, total), anchor = Vector2.new(0.5, 0), zIndex = 10 })
	Builder.frame({ parent = marker, name = "Head", size = UDim2.fromScale(1, Layout19A.MarkerHeadShare), color = C.Plum, corner = 3, zIndex = 11 })
	Builder.frame({ parent = marker, name = "Stem", position = UDim2.fromScale(0.5, 0), size = UDim2.fromScale(Layout19A.MarkerStemShare, 1), anchor = Vector2.new(0.5, 0), color = C.Plum, zIndex = 11 })

	-- Chips over the panel's ends and the verdict word.
	local lurePos, lureSize = at("Lure")
	local lureChipFrame = Builder.frame({ parent = root, name = "Lure", position = lurePos, size = lureSize, color = C.Cream, corner = Theme.Corner.Pill, stroke = 2, strokeColor = C.Plum, zIndex = 8 })
	lureChipFrame.Visible = false
	local lureLabel = ConsoleKit.text({ parent = lureChipFrame, name = "Text", text = "", position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(0.86, 0.75), anchor = Vector2.new(0.5, 0.5), zIndex = 9, textSize = Theme.TextSize.Body })
	local timerPos, timerSize = at("Countdown")
	local timerFrame = Builder.frame({ parent = root, name = "Countdown", position = timerPos, size = timerSize, color = C.Cream, corner = Theme.Corner.Pill, stroke = 2, strokeColor = C.Plum, zIndex = 8 })
	timerFrame.Visible = false
	local countdownLabel = ConsoleKit.text({ parent = timerFrame, name = "Text", text = "", position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(0.86, 0.75), anchor = Vector2.new(0.5, 0.5), zIndex = 9, textSize = Theme.TextSize.Body })
	local feedPos, feedSize = at("Feedback")
	local feedbackLabel = Builder.label({ parent = root, name = "Feedback", text = "", textSize = Theme.TextSize.Reveal, position = feedPos, size = feedSize, zIndex = 12 })
	feedbackLabel.Visible = false

	-- Sweeps left (round plum-edged dots) and the round line, beside Leave.
	local sweepPos, sweepSize = at("Sweeps")
	local dotRow = Builder.frame({ parent = root, name = "Sweeps", position = sweepPos, size = sweepSize, zIndex = 8 })
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Right -- the right end of the name row, inside the panel
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0.12, 0)
	layout.Parent = dotRow
	local dots: { Frame } = {}
	for i = 1, Config.CaptureSweepsPerEncounter do
		local dot = Builder.frame({ parent = dotRow, name = "Dot" .. i, size = UDim2.fromScale(Layout19A.SweepDotWidth, 0.8), color = C.Mint, corner = Theme.Corner.Pill, stroke = 2, strokeColor = C.Plum, aspect = 1, zIndex = 9 })
		dot.LayoutOrder = i
		-- A zero Width scale under the aspect constraint left the dots with no size at all (measured 0 by 0 in Studio, 2026-12-26: only
		-- their outlines drew, as three specks). The dot takes a share of the row's width and the constraint squares it on its height.
		local constraint = dot:FindFirstChildWhichIsA("UIAspectRatioConstraint")
		if constraint then
			constraint.DominantAxis = Enum.DominantAxis.Height
		end
		table.insert(dots, dot)
	end
	local roundPos, roundSize = at("Round")
	local round = ConsoleKit.text({ parent = root, name = "Round", text = "", position = roundPos, size = roundSize, color = C.Ink, zIndex = 8, textSize = Theme.TextSize.Body })
	round.TextXAlignment = Enum.TextXAlignment.Left -- inside the panel at the left end of the name row

	-- Leave: the cream secondary pill with its key hint (set per input in Begin), always reachable.
	local leavePos, leaveSize = at("Leave")
	local leavePill = ConsoleKit.secondaryPill({
		parent = root,
		name = "LeaveButton",
		text = Strings.CATCH_LEAVE,
		position = leavePos,
		size = leaveSize,
		zIndex = 12,
		hit = true, -- the 44 px touch floor
		onClick = onLeave,
	})
	return {
		nameLabel = nameLabel,
		tierLabel = chipLabel,
		chipGround = ground,
		instruction = instruction,
		bar = track,
		goodZone = goodZone,
		perfectZone = perfectZone,
		ticker = marker,
		lureChip = lureChipFrame,
		lureLabel = lureLabel,
		countdownChip = timerFrame,
		countdownLabel = countdownLabel,
		feedback = feedbackLabel,
		dots = dots,
		roundLabel = round,
		leavePill = leavePill,
	}
end

return CaptureBarFlat
