--!strict
-- StarterPlayerScripts.Client.UI.Builder: the only place UI instances are created. Every screen
-- builds from these helpers so the look (Theme) is applied once and consistently: Scale-only
-- positions and sizes, Fredoka One, outlined text, chunky buttons with a lip and a gloss band, a click on every tap.
-- The block-cell look (Decisions B44) is the "Block cells" section: blockPlate, blockButton, pixelIcon and their kin; the HUD is
-- built from them, and each other screen moves over in its own change.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local TextService = game:GetService("TextService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UserInputService = game:GetService("UserInputService")
local Theme = require(Shared:WaitForChild("Theme"))
local BadgeFit = require(Shared:WaitForChild("BadgeFit"))
local BlockMath = require(Shared:WaitForChild("BlockMath"))
local PixelIcons = require(Shared:WaitForChild("data"):WaitForChild("PixelIcons"))
local StrokeMath = require(Shared:WaitForChild("StrokeMath"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Icons = require(Shared:WaitForChild("data"):WaitForChild("Icons"))
local Overlays = require(Shared:WaitForChild("data"):WaitForChild("Overlays"))
local Panels = require(Shared:WaitForChild("data"):WaitForChild("Panels"))
local PanelHeaderMath = require(Shared:WaitForChild("PanelHeaderMath"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Art = require(script.Parent.Art)
local ConsoleStyleMath = require(Shared:WaitForChild("ConsoleStyleMath"))
local Skin = require(Shared:WaitForChild("data"):WaitForChild("ConsoleSkin"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags")) :: { [string]: any }

local Builder = {}

-- Round 19B: the console skin on every panel. True when Flags.Round18, Round19A and Round19B are all on; every restyle below is
-- behind it, so with any of them off each plate, button and strip is drawn exactly as before.
function Builder.consoleOn(): boolean
	return Flags.Round18 == true and Flags.Round19A == true and Flags.Round19B == true
end

-- Round 19B: the ink for a word on a cream card. With the console skin on it is `accent` (default plum, or a darker mint for a done
-- state); with it off it is `color`, the colour the screen always used. Screens call it where they set a state colour.
function Builder.consoleInk(color: Color3, accent: Color3?): Color3
	if not Builder.consoleOn() then
		return color
	end
	return accent or Theme.Console.Plum
end

-- Round 19B: makes a label plum with no outline on a cream card (nothing with the skin off).
function Builder.consolePlain(label: TextLabel)
	if not Builder.consoleOn() then
		return
	end
	label.TextColor3 = Theme.Console.Plum
	for _, child in ipairs(label:GetChildren()) do
		if child:IsA("UIStroke") then
			child.Enabled = false
		end
	end
end

-- Round 19C: the remaining screens and the circular spin wheel. True when the console skin is on and Flags.Round19C is too;
-- with it false every screen is drawn exactly as Round 19B left it.
function Builder.console19C(): boolean
	return Builder.consoleOn() and Flags.Round19C == true
end

-- Round 19C only: plum, outline-free type (Builder.consolePlain with the 19C gate, so a 19B screen is unchanged with 19C off).
function Builder.plain19C(label: TextLabel)
	if Builder.console19C() then
		Builder.consolePlain(label)
	end
end

local function near(a: Color3, b: Color3): boolean
	return ConsoleStyleMath.Distance(a.R, a.G, a.B, b.R, b.G, b.B) <= Skin.MatchEps
end

-- The skin's ground for a plate colour: the old cream panel becomes the console cream; every other colour stays.
local function skinSurface(color: Color3): Color3
	local C = Theme.Console
	if near(color, Theme.Colors.Panel) then
		return C.Cream
	elseif near(color, Theme.Colors.White) then
		return C.CreamLight -- a white card
	elseif near(color, Theme.Block.Trough) or near(color, Theme.Colors.Outline) then
		return C.Plum -- a dark navy info pill or bar trough
	elseif near(color, Theme.Colors.Select) then
		return C.PlumSoft -- the bright info blue
	end
	local high, low = math.max(color.R, color.G, color.B), math.min(color.R, color.G, color.B)
	if high - low <= Skin.GreySpread and ConsoleStyleMath.Luminance(color.R, color.G, color.B) >= Skin.GreyLow then
		return C.CreamShade -- the old pale grey locked or disabled plate
	end
	return color
end

-- The skin's edge: the navy ink becomes the console plum; a rarity ring or any other ink stays.
local function skinInk(ink: Color3): Color3
	if near(ink, Theme.Colors.Outline) then
		return Theme.Console.Plum
	end
	return ink
end

export type ButtonSkin = { face: Color3, lip: Color3, text: Color3, outlined: boolean, dim: boolean }

-- What a button colour becomes: the green and mint "main" colours turn the mint pill, red stays red, the gold, orange and purple
-- meaning colours stay, and the blue and navy ones turn the cream secondary pill and the grey one a shaded cream. Text is plum with no outline on mint and
-- cream, white outlined on the colours that stay. `dim` is for a greyed word (no colour sets it now: a disabled button is dimmed by its `enabled` flag in restyleBlockButton and restyleButton).
function Builder.buttonSkin(color: Color3): ButtonSkin
	local C = Theme.Console
	local colors = Theme.Colors
	if near(color, colors.Confirm) or near(color, colors.Progress) or near(color, C.Mint) then
		return { face = C.Mint, lip = C.MintShade, text = C.Plum, outlined = false, dim = false }
	end
	if near(color, colors.Select) or near(color, C.Cream) or near(color, colors.Panel) or near(color, colors.Outline) or near(color, Theme.Block.Trough) then
		return { face = C.Cream, lip = C.CreamShade, text = C.Plum, outlined = false, dim = false }
	end
	if near(color, Theme.Rarity.Common) then
		return { face = C.CreamShade, lip = Builder.darker(C.CreamShade, 0.18), text = C.Plum, outlined = false, dim = false }
	end
	return { face = color, lip = Builder.darker(color), text = Theme.Colors.White, outlined = true, dim = false }
end

local EMPTY_SOUND = "rbxassetid://0"
local BUTTON_ICON_SCALE = 0.7 -- a button's icon fills this fraction of its face, centred

export type FrameProps = {
	parent: Instance?,
	name: string?,
	position: UDim2?,
	size: UDim2?,
	anchor: Vector2?,
	color: Color3?,
	transparency: number?,
	corner: number?, -- px radius from Theme.Corner; Theme.Corner.Pill means a full pill
	stroke: number?,
	strokeColor: Color3?,
	zIndex: number?,
	aspect: number?, -- width / height, keeps the shape across screens
	gloss: boolean?, -- true adds the Builder.gloss highlight band; off by default (frames and pills are plain containers)
}

export type LabelProps = {
	parent: Instance?,
	name: string?,
	text: string,
	textSize: number?, -- max px from Theme.TextSize; scales down to Theme.TextSize.Min
	color: Color3?,
	position: UDim2?,
	size: UDim2?,
	anchor: Vector2?,
	stroke: number?, -- 0 for none
	strokeColor: Color3?,
	xAlign: Enum.TextXAlignment?,
	zIndex: number?,
	font: Enum.Font?,
}

export type ButtonProps = {
	parent: Instance?,
	name: string?,
	text: string,
	color: Color3,
	position: UDim2?,
	size: UDim2?,
	anchor: Vector2?,
	textSize: number?,
	zIndex: number?,
	aspect: number?,
	icon: string?, -- an Icons key: shown on the face instead of `text` once its image is uploaded (id not 0)
	hit: boolean?, -- true adds an invisible hit area the face's size, grown to at least Theme.TapMin px each way and centred on it (the UI Playbook's 44 px floor for a small face)
	rows: number?, -- Builder.blockButton only: the face's cell rows (default from size.Y as a Scale of the screen, less the one-cell lip)
	cells: boolean?, -- Builder.blockButton only: false draws the face as a flat block (a button repeated down a list: UI Playbook "Frames")
}

export type RibbonProps = {
	parent: Instance?,
	name: string?,
	text: string,
	color: Color3,
	aspect: number, -- the holder's width over its height in px, so the swallowtail diamonds come out square
	position: UDim2?,
	size: UDim2?,
	anchor: Vector2?,
	zIndex: number?,
}

export type SealProps = {
	parent: Instance?,
	name: string?,
	text: string,
	color: Color3,
	position: UDim2?,
	size: UDim2?, -- the caller makes it square (the seal draws squares inside it and keeps no aspect of its own)
	anchor: Vector2?,
	rotation: number?,
	zIndex: number?,
}

export type BlockProps = {
	parent: Instance?,
	name: string?,
	color: Color3, -- the face colour; the shading is white and black overlays, so Builder.setBlockColor recolours it
	aspect: number?, -- the plate's width over its height in px: the plate keeps it, so its cells stay square. Nil makes a fitted
	-- plate: no aspect constraint, it takes the box its Size gives (a row in a list, a band as wide as the screen) and draws the
	-- whole number of columns nearest square cells for the box it measures, again when that box changes shape
	rows: number?, -- cell rows across the face; default from size.Y (Builder.blockRows), so a cell is about Theme.Block.Cell of the screen
	-- (a fitted plate with no rows picks them once from its measured height, again when the screen changes)
	cells: boolean?, -- false: a flat block (ink, face and stepped corners, no bands, grout or jitter), for a badge or an icon square
	edges: boolean?, -- with cells false: an edged block, the flat block plus the C3 lit top row and shaded edges (no grout, no
	-- jitter): a card repeated down a list or across a grid, so it reads as a block at eight frames, not fifty (UI Playbook "Frames")
	position: UDim2?,
	size: UDim2?,
	anchor: Vector2?,
	zIndex: number?,
	seed: number?, -- the jitter hash's seed (Theme.Block.Seed by default); a neighbour can take another so two plates differ
	ink: Color3?, -- the border colour (the navy Outline by default)
	quiet: boolean?, -- a modal panel's body (Clean UI pass, package C): the cells without the noise, the grout at Theme.Block.QuietGroutAlpha
	-- and no jittered cells, so the cream face reads as one surface behind text. The lit top row and the shaded edges stay.
}

export type IconProps = {
	parent: Instance?,
	name: string?,
	key: string, -- an Icons key or a data id with an alias (Gear "Boots" -> SpeedBoots)
	position: UDim2?,
	size: UDim2?,
	anchor: Vector2?,
	zIndex: number?,
}

export type TextBoxProps = {
	parent: Instance?,
	name: string?,
	placeholder: string,
	position: UDim2?,
	size: UDim2?,
	anchor: Vector2?,
	textSize: number?, -- max px from Theme.TextSize; scales down to Theme.TextSize.Min
	zIndex: number?,
}

-- Strings lookup by key for dynamic names (tiers, weather). Falls back to the key so nothing is blank.
local stringsByKey: { [string]: string } = {}
for key, value in pairs(Strings) do
	stringsByKey[key] = value
end

function Builder.text(key: string): string
	return stringsByKey[key] or key
end

function Builder.darker(color: Color3, amount: number?): Color3
	return color:Lerp(Theme.Colors.Black, amount or Theme.Darken)
end

function Builder.lighter(color: Color3, amount: number?): Color3
	return color:Lerp(Theme.Colors.White, amount or Theme.Lighten)
end

function Builder.tierColor(tier: string): Color3
	local colors: { [string]: Color3 } = Theme.Rarity
	return colors[tier] or Theme.Rarity.Common
end

-- The tint an overlay's badge wears when its data row names one (`tint`, a Theme.Colors key: Launch Gold is gold), else nil.
function Builder.overlayTint(overlay: string): Color3?
	local row = Overlays.Overlays[overlay]
	local colors: { [string]: Color3 } = Theme.Colors
	return if row and row.tint then colors[row.tint] else nil
end

-- The colour of an overlay's badge: its tint, else the Codex purple every plain overlay wears.
function Builder.overlayColor(overlay: string): Color3
	return Builder.overlayTint(overlay) or Theme.Colors.Codex
end

-- Overlay badge fitting. The label in a badge is TextScaled at no less than the 14 px floor, so it wraps and cuts when it is
-- narrower than its text at that size ("Launch Gold" read "Launch" on the Reveal and "Launc" on an Aliens card). The names
-- are measured once with TextService at the floor size (Fredoka One, as drawn) and Shared/BadgeFit turns the widths into
-- Scale sizes against the parent's pixels; a screen asks for a fit and sets it, once per change of window.
Builder.BadgeTextFraction = 0.9 -- the label's width over its badge's (the UI Playbook's chip text fraction)
local BADGE_SLACK_PX = 2 -- rounding room on top of a measured width
local BADGE_FALLBACK_EM = 0.58 -- px per glyph per px of text size when TextService cannot answer (8.1 px at 14 px, the widest run on record)
local overlayNames: { [string]: BadgeFit.Name } = {}
local longestOverlay: BadgeFit.Name? = nil

local function floorTextPx(text: string): number
	local ok, width = pcall(function(): number
		return TextService:GetTextSize(text, Theme.TextSize.Min, Theme.Font, Vector2.new(10000, 10000)).X
	end)
	if ok then
		return width
	end
	return #text * Theme.TextSize.Min * BADGE_FALLBACK_EM
end

-- An overlay's name (strings key OVERLAY_<id>) as measured: the whole string and each word, in px at the floor size.
function Builder.overlayName(overlay: string): BadgeFit.Name
	local cached = overlayNames[overlay]
	if cached then
		return cached
	end
	local text = Builder.text("OVERLAY_" .. overlay)
	local words: { BadgeFit.Line } = {}
	for word in text:gmatch("%S+") do
		table.insert(words, { text = word, px = floorTextPx(word) })
	end
	local name: BadgeFit.Name = { whole = { text = text, px = floorTextPx(text) }, words = words }
	overlayNames[overlay] = name
	return name
end

-- The widest overlay name in data/Overlays (Order lists every overlay that shows a badge), measured once.
function Builder.longestOverlayName(): BadgeFit.Name
	local cached = longestOverlay
	if cached then
		return cached
	end
	local best: BadgeFit.Name? = nil
	for _, overlay in ipairs(Overlays.Order) do
		local name = Builder.overlayName(overlay)
		if best == nil or name.whole.px > best.whole.px then
			best = name
		end
	end
	local found = best or Builder.overlayName("None")
	longestOverlay = found
	return found
end

-- The fit parameters of a badge that is `minWidth` wide before it is fitted and at most `maxWidth` (and, on a card,
-- `besideMax` while it shares its row with the speed chip), as Scales of its parent.
function Builder.badgeParams(minWidth: number, maxWidth: number, besideMax: number?): BadgeFit.Params
	return {
		textFraction = Builder.BadgeTextFraction,
		slackPx = BADGE_SLACK_PX,
		minWidth = minWidth,
		maxWidth = maxWidth,
		besideMax = besideMax,
	}
end

function Builder.formatNumber(n: number): string
	local whole = tostring(math.floor(math.abs(n) + 0.5))
	local out = whole:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if out:sub(1, 1) == "," then
		out = out:sub(2)
	end
	return if n < 0 then "-" .. out else out
end

function Builder.corner(parent: GuiObject, radius: number): UICorner
	local corner = Instance.new("UICorner")
	corner.CornerRadius = if radius >= Theme.Corner.Pill then UDim.new(0.5, 0) else UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

-- Strokes ------------------------------------------------------------------
-- UIStroke.Thickness is pixels and takes no Scale, so Builder.stroke sizes it from the screen height (Shared/StrokeMath, the
-- numbers in Theme.Stroke): the thickness a caller passes (Theme.Stroke.Text, Button, Panel...) is its pixels at
-- Theme.Stroke.ReferenceHeight. Each stroke carries that reference as the STROKE_PX attribute and a tag, and one listener on the
-- camera's ViewportSize sets every tagged stroke again when the window changes (a rotation, a resize, an emulator switch).
-- A caller that compares a stroke's thickness reads Builder.strokePx, not .Thickness, which is a scaled number.

local STROKE_TAG = "ScaledStroke"
local STROKE_PX = "StrokePx"
local STROKE_SCALE: StrokeMath.Params = {
	referenceHeight = Theme.Stroke.ReferenceHeight,
	minScale = Theme.Stroke.MinScale,
	maxScale = Theme.Stroke.MaxScale,
}
local strokeWatching = false

local function viewportHeight(): number
	local camera = workspace.CurrentCamera
	return if camera then camera.ViewportSize.Y else 0
end

-- The thickness in px for a stroke that is `referencePx` thick at the reference height, on this screen.
function Builder.strokeThickness(referencePx: number): number
	return StrokeMath.Thickness(referencePx, viewportHeight(), STROKE_SCALE)
end

-- Text ceilings follow the screen height the same way (Theme.TextScale): a UITextSizeConstraint's MaxTextSize is pixels, so a
-- 24 px title that fills its band on a phone is a third of the band on a tablet, where Scale made the band twice as tall.
-- Builder.setTextCap writes the ceiling for this screen and tags the constraint; the listener below sets it again on a resize.
local TEXT_TAG = "ScaledTextCap"
local TEXT_PX = "TextCapPx"
local TEXT_SCALE: StrokeMath.Params = {
	referenceHeight = Theme.TextScale.BaseHeight,
	minScale = Theme.TextScale.Smallest,
	maxScale = Theme.TextScale.Largest,
}

-- The px on this screen of a text size that is `referencePx` on a phone (Theme.TextSize.Body, Label...): for a label that sets
-- its own TextSize (a one-line label has no TextScaled) or clamps to a ceiling.
function Builder.textPx(referencePx: number): number
	return math.floor(referencePx * StrokeMath.Scale(viewportHeight(), TEXT_SCALE) + 0.5)
end

local function resizeStrokes()
	for _, instance in ipairs(CollectionService:GetTagged(STROKE_TAG)) do
		local referencePx = instance:GetAttribute(STROKE_PX)
		if instance:IsA("UIStroke") and type(referencePx) == "number" then
			instance.Thickness = Builder.strokeThickness(referencePx)
		end
	end
	for _, instance in ipairs(CollectionService:GetTagged(TEXT_TAG)) do
		local referencePx = instance:GetAttribute(TEXT_PX)
		if instance:IsA("UITextSizeConstraint") and type(referencePx) == "number" then
			instance.MaxTextSize = math.max(instance.MinTextSize, Builder.textPx(referencePx))
		end
	end
end

-- Connects the one ViewportSize listener, and follows the camera when Workspace swaps it (a respawn or a cutscene camera).
local function watchViewport()
	if strokeWatching then
		return
	end
	strokeWatching = true
	local viewportConnection: RBXScriptConnection? = nil
	local function follow()
		if viewportConnection then
			viewportConnection:Disconnect()
			viewportConnection = nil
		end
		local camera = workspace.CurrentCamera
		if camera then
			viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(resizeStrokes)
		end
		resizeStrokes()
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(follow)
	follow()
end

-- Sets a text ceiling, in px on a phone (Theme.TextSize): screens call this, never `sizes.MaxTextSize = ...`, so the ceiling
-- follows the screen.
function Builder.setTextCap(sizes: UITextSizeConstraint, referencePx: number)
	CollectionService:AddTag(sizes, TEXT_TAG)
	sizes:SetAttribute(TEXT_PX, referencePx)
	sizes.MaxTextSize = math.max(sizes.MinTextSize, Builder.textPx(referencePx))
	watchViewport()
end

-- The pixels a stroke was asked for (its thickness at the reference height): the attribute Builder.stroke wrote, else the
-- Thickness of a stroke Builder did not make.
function Builder.strokePx(stroke: UIStroke): number
	local referencePx = stroke:GetAttribute(STROKE_PX)
	return if type(referencePx) == "number" then referencePx else stroke.Thickness
end

-- Gives a stroke a new thickness, in px at the reference height (a selected card's thicker ring): the attribute the viewport
-- listener reads moves with it, so a resize keeps the new value. Screens call this, never `stroke.Thickness = ...`.
function Builder.setStrokePx(stroke: UIStroke, referencePx: number)
	CollectionService:AddTag(stroke, STROKE_TAG)
	stroke:SetAttribute(STROKE_PX, referencePx)
	stroke.Thickness = Builder.strokeThickness(referencePx)
end

-- Outlines `parent`: round the text of a TextLabel or TextButton (Contextual), else its border. `mode` picks the other one
-- (a button's border and an input's border are Border strokes on text objects). The join is Theme.Stroke.TextJoin on a text
-- outline and Theme.Stroke.ShapeJoin on a border.
function Builder.stroke(parent: GuiObject, thickness: number, color: Color3?, mode: Enum.ApplyStrokeMode?): UIStroke
	local isText = parent:IsA("TextLabel") or parent:IsA("TextButton")
	local applied = mode or (if isText then Enum.ApplyStrokeMode.Contextual else Enum.ApplyStrokeMode.Border)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or Theme.Colors.Outline
	stroke.ApplyStrokeMode = applied
	stroke.LineJoinMode = if isText and applied == Enum.ApplyStrokeMode.Contextual then Theme.Stroke.TextJoin else Theme.Stroke.ShapeJoin
	if color == Theme.Console.Plum and not (isText and applied == Enum.ApplyStrokeMode.Contextual) then
		stroke.LineJoinMode = Enum.LineJoinMode.Round -- Round 18: a console edge follows its rounded corner (a mitred join squares it off)
	end
	Builder.setStrokePx(stroke, thickness)
	watchViewport()
	stroke.Parent = parent
	return stroke
end

-- Vertical gradient, lighter at the top, from a single base colour.
function Builder.gradient(parent: GuiObject, color: Color3): UIGradient
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(Builder.lighter(color), color)
	gradient.Parent = parent
	return gradient
end

-- Finish ------------------------------------------------------------------

local GLOSS_FADE_AT = 0.7 -- where down the gloss band its transparency reaches EdgeAlpha; it is clear by the bottom

-- The corner radius a highlight on `target` takes: the given Theme.Corner px value, else the target's own
-- UICorner, else nil (square corners).
local function matchingRadius(target: GuiObject, px: number?): UDim?
	if px then
		return if px >= Theme.Corner.Pill then UDim.new(0.5, 0) else UDim.new(0, px)
	end
	local existing = target:FindFirstChildOfClass("UICorner")
	return if existing then existing.CornerRadius else nil
end

local function roundLike(frame: Frame, radius: UDim?)
	if radius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = radius
		corner.Parent = frame
	end
end

-- A decorative overlay frame filling `position`/`size` of `target`, one ZIndex above it, that never
-- catches input (Active false): a tap goes through to the button underneath.
local function overlay(target: GuiObject, name: string, color: Color3, position: UDim2, size: UDim2): Frame
	local band = Instance.new("Frame")
	band.Name = name
	band.Active = false
	band.BorderSizePixel = 0
	band.BackgroundColor3 = color
	band.BackgroundTransparency = 0 -- the UIGradient carries the transparency: it combines with the frame's own, so setting both would count it twice
	band.Position = position
	band.Size = size
	band.ZIndex = target.ZIndex + 1
	return band
end

-- A white highlight band across the top Theme.Gloss.Top of `target`, fading out downward (the glossy
-- cartoon finish). Its corners are `corner` (a Theme.Corner px value), else the target's own UICorner.
-- It is a child, so it moves and scales with the target. Anything else on a glossed frame needs a ZIndex
-- above the target's + 1, or the highlight washes over it. Returns the "Gloss" frame.
function Builder.gloss(target: GuiObject, corner: number?): Frame
	local band = overlay(target, "Gloss", Theme.Colors.White, UDim2.fromScale(0, 0), UDim2.fromScale(1, Theme.Gloss.Top))
	roundLike(band, matchingRadius(target, corner))
	local fade = Instance.new("UIGradient")
	fade.Rotation = 90
	fade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, Theme.Gloss.Alpha),
		NumberSequenceKeypoint.new(GLOSS_FADE_AT, Theme.Gloss.EdgeAlpha),
		NumberSequenceKeypoint.new(1, 1),
	})
	fade.Parent = band
	band.Parent = target
	return band
end

-- A soft black inner shadow across the bottom Theme.Gloss.Shadow of `target`, clear at its top edge and
-- Theme.Gloss.ShadowAlpha transparent at the bottom, with the target's own corners. Returns the "InnerShadow" frame.

function Builder.aspect(parent: GuiObject, ratio: number): UIAspectRatioConstraint
	local constraint = Instance.new("UIAspectRatioConstraint")
	constraint.AspectRatio = ratio
	constraint.DominantAxis = Enum.DominantAxis.Height
	constraint.Parent = parent
	return constraint
end

-- The right edge, in screen Scale, of the HUD's left icon column on a screen of this size (Theme.Menu): the column
-- sits above every panel (display order 25), so a panel or tray whose left edge is less than this plus Theme.Menu.Gap
-- has its first letters hidden under it. Wide screens give a slot Aspect * SlotH of the height; a tall narrow one only SlotW of the width.
function Builder.menuRight(screen: Vector2): number
	if screen.X <= 0 or screen.Y <= 0 then
		return Theme.Menu.Left + Theme.Menu.SlotW
	end
	return Theme.Menu.Left + math.min(Theme.Menu.SlotW, Theme.Menu.Aspect * Theme.Menu.SlotH * screen.Y / screen.X)
end

function Builder.screen(name: string, displayOrder: number): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = displayOrder
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui
end

function Builder.frame(props: FrameProps): Frame
	local frame = Instance.new("Frame")
	frame.Name = props.name or "Frame"
	frame.Position = props.position or UDim2.fromScale(0, 0)
	frame.Size = props.size or UDim2.fromScale(1, 1)
	frame.AnchorPoint = props.anchor or Vector2.zero
	frame.BorderSizePixel = 0
	frame.ZIndex = props.zIndex or 1
	if props.color then
		-- Round 19C: a plain frame in the old cream panel, navy or blue ground is drawn in the console cream and plum at the source
		-- (the plates and buttons were already mapped in 19B), so no remaining screen keeps a legacy blue or navy surface.
		frame.BackgroundColor3 = if Builder.console19C() then skinSurface(props.color) else props.color
		frame.BackgroundTransparency = props.transparency or 0
	else
		frame.BackgroundTransparency = 1
	end
	if props.corner then
		Builder.corner(frame, props.corner)
	end
	if props.stroke and props.stroke > 0 then
		Builder.stroke(frame, props.stroke, props.strokeColor)
	end
	if props.aspect then
		Builder.aspect(frame, props.aspect)
	end
	if props.gloss then
		Builder.gloss(frame, props.corner)
	end
	frame.Parent = props.parent
	return frame
end

function Builder.pill(props: FrameProps): Frame
	local copy = table.clone(props)
	copy.corner = Theme.Corner.Pill
	return Builder.frame(copy)
end

local measureText: (text: string, size: number) -> number

function Builder.label(props: LabelProps): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = props.name or "Label"
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Position = props.position or UDim2.fromScale(0, 0)
	label.Size = props.size or UDim2.fromScale(1, 1)
	label.AnchorPoint = props.anchor or Vector2.zero
	label.FontFace = Font.fromEnum(props.font or Theme.Font)
	label.Text = props.text
	label.TextColor3 = if props.color and Builder.console19C() then skinInk(props.color) else (props.color or Theme.Colors.White)
	label.TextScaled = true
	label.TextXAlignment = props.xAlign or Enum.TextXAlignment.Center
	label.ZIndex = props.zIndex or 1
	local sizes = Instance.new("UITextSizeConstraint")
	sizes.MinTextSize = Theme.TextSize.Min
	Builder.setTextCap(sizes, math.max(Theme.TextSize.Min, props.textSize or Theme.TextSize.Body))
	sizes.Parent = label
	local strokeWidth = if props.stroke ~= nil then props.stroke else Theme.Stroke.Text
	if Builder.console19C() and (near(label.TextColor3, Theme.Console.Plum) or near(label.TextColor3, Theme.Console.Ink)) then
		strokeWidth = 0 -- Round 19C: plum or ink type sits on cream and never carries an outline (outlines are for light type over the world)
	end
	if strokeWidth > 0 then
		Builder.stroke(label, strokeWidth, props.strokeColor)
	end
	label.Parent = props.parent
	return label
end

-- Makes a Builder.label one line that never wraps. The engine switches TextScaled off with TextWrapped (the two are coupled), and
-- the label then draws at the 14 px floor on every screen (seen 2026-12-15: a 14 px name in a 42 px box on iPad). So the size is
-- set here: Theme.TextScale.OneLineFill of the box's height, between the floor and the label's own ceiling, then shrunk until the
-- text's width fits the box. `truncate` keeps the height's size and ends an over-long line in an ellipsis instead of shrinking it.
-- It follows the box, the text and the ceiling (which grows with the viewport).
-- `wrapAtFloor`: when the text is still wider than the box at the text floor, it wraps at its spaces at the floor size instead of being
-- cut off ("How to Play" in the two-column phone menu read "How to Pl" at 568x320, Studio 2026-12-26). A single long word still clips.
function Builder.oneLine(label: TextLabel, truncate: boolean?, wrapAtFloor: boolean?)
	label.TextWrapped = false
	if truncate then
		label.TextTruncate = Enum.TextTruncate.AtEnd
	end
	local sizes = label:FindFirstChildOfClass("UITextSizeConstraint")
	local function fit()
		local box = label.AbsoluteSize
		if box.X <= 0 or box.Y <= 0 then
			return
		end
		local floor = Theme.TextSize.Min
		local ceiling = if sizes then sizes.MaxTextSize else Builder.textPx(Theme.TextSize.Body)
		local size = math.clamp(math.floor(box.Y * Theme.TextScale.OneLineFill), floor, math.max(floor, ceiling))
		if not truncate and label.Text ~= "" then
			local width = measureText(label.Text, size)
			local wrap = false
			if width > box.X then
				local shrunk = math.floor(size * box.X / width)
				size = math.max(floor, shrunk)
				if wrapAtFloor == true and shrunk < floor then
					-- At the floor the text still does not fit. It may wrap at a space, and a single word too wide for the box shrinks a
					-- little further (Theme.TextScale.WordFloor) instead: Roblox breaks a word that cannot fit ("Ques/ts", "Code/x" in
					-- the phone menu at 568x320, seen in Studio 2026-12-26).
					wrap = string.find(label.Text, "%s") ~= nil
					local longest = 0
					for word in string.gmatch(label.Text, "%S+") do
						longest = math.max(longest, measureText(word, floor))
					end
					local room = box.X - 1
					if not wrap then
						longest = measureText(label.Text, floor)
					end
					if longest > room then
						size = math.max(math.floor(floor * Theme.TextScale.WordFloor), math.floor(floor * room / longest))
					end
				end
			end
			label.TextWrapped = wrap
		end
		label.TextSize = size
	end
	label:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	label:GetPropertyChangedSignal("Text"):Connect(fit)
	if sizes then
		sizes:GetPropertyChangedSignal("MaxTextSize"):Connect(fit)
	end
	fit()
end

-- The image asset id for an icon key (aliases first), or nil while it is unknown or not uploaded (id 0).
local function resolveIcon(key: string): number?
	local id: number? = Icons.Icons[Icons.Aliases[key] or key]
	if id == nil or id == 0 then
		return nil
	end
	return id
end

-- An icon from the pack as an ImageLabel, or nil (and nothing created) while its id is 0 or the key is
-- unknown: callers keep their text glyph or placeholder shape then, so the UI works with or without the pack.
function Builder.icon(props: IconProps): ImageLabel?
	local id = resolveIcon(props.key)
	if not id then
		return nil
	end
	local image = Instance.new("ImageLabel")
	image.Name = props.name or "Icon"
	image.BackgroundTransparency = 1
	image.BorderSizePixel = 0
	image.Image = "rbxassetid://" .. id
	image.ScaleType = Enum.ScaleType.Fit
	image.Position = props.position or UDim2.fromScale(0, 0)
	image.Size = props.size or UDim2.fromScale(1, 1)
	image.AnchorPoint = props.anchor or Vector2.zero
	image.ZIndex = props.zIndex or 1
	image.Parent = props.parent
	return image
end

-- A chunky block button: a darker lip underneath, a gradient face with a stroke and a gloss band, outlined
-- white text. Returns the container; the TextButton is its "Face" child. Press scales down and sinks the
-- face, and the gloss (a child of the face) goes with it.
-- With props.icon set and uploaded, the face shows the icon (centred, BUTTON_ICON_SCALE of the face, a child
-- of the face so it presses with it, above the gloss) and no text; otherwise it shows props.text.
function Builder.button(props: ButtonProps, onClick: () -> ()): Frame
	local container = Builder.frame({
		parent = props.parent,
		name = props.name or "Button",
		position = props.position,
		size = props.size,
		anchor = props.anchor,
		zIndex = props.zIndex,
		aspect = props.aspect,
	})
	local scale = Instance.new("UIScale")
	scale.Parent = container

	local look: ButtonSkin? = if Builder.consoleOn() then Builder.buttonSkin(props.color) else nil
	local faceColor = if look then look.face else props.color
	local lipColor = if look then look.lip else Builder.darker(props.color)
	Builder.frame({
		parent = container,
		name = "Lip",
		color = lipColor,
		corner = Theme.Corner.Button,
		zIndex = props.zIndex,
	})

	local face = Instance.new("TextButton")
	face.Name = "Face"
	face.AutoButtonColor = false
	face.BorderSizePixel = 0
	face.Position = UDim2.fromScale(0, 0)
	face.Size = UDim2.fromScale(1, 1 - Theme.ButtonLip)
	face.BackgroundColor3 = faceColor
	face.FontFace = Font.fromEnum(Theme.Font)
	face.Text = props.text
	face.TextColor3 = if look then look.text else Theme.Colors.White
	face.TextScaled = true
	face.ZIndex = (props.zIndex or 1) + 1
	Builder.corner(face, Theme.Corner.Button)
	Builder.stroke(face, Theme.Stroke.Button, lipColor, Enum.ApplyStrokeMode.Border) -- the border; the text outline follows below
	Builder.gradient(face, faceColor)
	local sizes = Instance.new("UITextSizeConstraint")
	sizes.MinTextSize = Theme.TextSize.Min
	Builder.setTextCap(sizes, props.textSize or Theme.TextSize.Label)
	sizes.Parent = face
	if not look then
		Builder.stroke(face, Theme.Stroke.Text, Theme.Colors.Outline)
	elseif look.outlined then
		Builder.stroke(face, Theme.Stroke.Text, Theme.Console.Plum)
	end
	Builder.gloss(face, Theme.Corner.Button)
	if props.icon then
		local image = Builder.icon({
			parent = face,
			name = "Icon",
			key = props.icon,
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(BUTTON_ICON_SCALE, BUTTON_ICON_SCALE),
			anchor = Vector2.new(0.5, 0.5),
			zIndex = face.ZIndex + 2, -- above the gloss band (face + 1)
		})
		if image then
			face.Text = ""
		end
	end
	face.Parent = container

	local pressInfo = TweenInfo.new(Theme.Tween.Press, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local function press()
		TweenService:Create(scale, pressInfo, { Scale = Theme.Scale.PressDown }):Play()
		TweenService:Create(face, pressInfo, { Position = UDim2.fromScale(0, Theme.ButtonLip) }):Play()
	end
	local function release()
		TweenService:Create(scale, pressInfo, { Scale = 1 }):Play()
		TweenService:Create(face, pressInfo, { Position = UDim2.fromScale(0, 0) }):Play()
	end
	face.MouseButton1Down:Connect(press)
	face.MouseButton1Up:Connect(release)
	face.MouseLeave:Connect(release)
	face.MouseEnter:Connect(function()
		TweenService:Create(scale, pressInfo, { Scale = Theme.Scale.Hover }):Play()
	end)
	face.Activated:Connect(function()
		Builder.playSound(Sounds.Click)
		onClick()
	end)
	if props.hit then
		-- A face under Theme.TapMin gets an invisible button over it: the face's own size, floored at TapMin px each way
		-- (UISizeConstraint grows it around its centre), a ZIndex above anything the face overlaps. It drives the same press,
		-- hover and click, so the face still looks pressed; the face itself never sees a tap.
		local hit = Instance.new("TextButton")
		hit.Name = "Hit"
		hit.Text = ""
		hit.AutoButtonColor = false
		hit.BackgroundTransparency = 1
		hit.BorderSizePixel = 0
		hit.AnchorPoint = Vector2.new(0.5, 0.5)
		hit.Position = UDim2.fromScale(0.5, (1 - Theme.ButtonLip) / 2)
		hit.Size = UDim2.fromScale(1, 1 - Theme.ButtonLip)
		hit.ZIndex = face.ZIndex + 6
		local floor = Instance.new("UISizeConstraint")
		floor.MinSize = Vector2.new(Theme.TapMin, Theme.TapMin)
		floor.Parent = hit
		hit.Parent = container
		hit.MouseButton1Down:Connect(press)
		hit.MouseButton1Up:Connect(release)
		hit.MouseLeave:Connect(release)
		hit.MouseEnter:Connect(function()
			TweenService:Create(scale, pressInfo, { Scale = Theme.Scale.Hover }):Play()
		end)
		hit.Activated:Connect(function()
			Builder.playSound(Sounds.Click)
			onClick()
		end)
	end
	return container
end

-- A folded ribbon for a status word (BEST DEAL, NEW!), in block cells (UI Playbook "Screens after the HUD", the Shop): a flat block
-- plate in `color` with white outlined text at the 14 px floor, over a darker flat square at each end dropped below it for the
-- folded tail. The holder is the size given (`aspect` is its width over its height in px), the plate fills most of it
-- (Theme.Ribbon), and nothing in it takes taps. Returns the holder.
function Builder.ribbon(props: RibbonProps): Frame
	local z = props.zIndex or 1
	local holder = Builder.frame({
		parent = props.parent,
		name = props.name or "Ribbon",
		position = props.position,
		size = props.size,
		anchor = props.anchor,
		zIndex = z,
	})
	local dark = Builder.darker(props.color)
	local plateH = 1 - Theme.Ribbon.Tail / 4
	for side = 0, 1 do
		Builder.blockPlate({
			parent = holder,
			name = "Tail",
			color = dark,
			aspect = 1,
			rows = Theme.Block.MinRows,
			cells = false,
			position = UDim2.fromScale(0.05 + side * 0.9, 0.5 + Theme.Ribbon.Tail / 4),
			size = UDim2.fromScale(Theme.Ribbon.Tail / props.aspect, Theme.Ribbon.Tail),
			anchor = Vector2.new(0.5, 0.5),
			zIndex = z,
		})
	end
	local plate = Builder.blockPlate({
		parent = holder,
		name = "Plate",
		color = props.color,
		aspect = 0.9 * props.aspect / plateH,
		rows = Theme.Block.MinRows,
		cells = false,
		position = UDim2.fromScale(0.05, 0),
		size = UDim2.fromScale(0.9, plateH),
		zIndex = z + Theme.Block.Layer.Fill + 1, -- over both tails' ink and face
	})
	Builder.label({
		parent = plate,
		name = "Text",
		text = props.text,
		textSize = Theme.TextSize.Min,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.94, 0.8),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(plate),
	})
	return holder
end

-- The stepped pixel octagon on an 8 by 8 grid (Theme.Block.PixelGrid) as overlapping bars { x, y, w, h }: the ink, then the colour
-- one unit inside it all round (the ink keeps one thickness round every step, like the compass diamond); a thick ring insets the
-- colour two units (a plus of two bars; the third bar hides).
local OCTAGON_INK = { { 2, 0, 4, 8 }, { 1, 1, 6, 6 }, { 0, 2, 8, 4 } }
local OCTAGON_FILL = { { 3, 1, 2, 6 }, { 2, 2, 4, 4 }, { 1, 3, 6, 2 } }
local OCTAGON_THICK = { { 3, 2, 2, 4 }, { 2, 3, 4, 2 }, { 4, 4, 0, 0 } }

-- A pixel octagon: the round thing of a block screen (a seal, a planet, the Star Chart's star and glow, a ready dot), frames only.
export type OctagonProps = {
	parent: Instance?,
	name: string?,
	color: Color3, -- the face
	ink: Color3?, -- the ring (navy by default)
	position: UDim2?,
	size: UDim2?, -- the holder keeps a 1:1 aspect inside it
	anchor: Vector2?,
	zIndex: number?, -- the ink takes this, the face one more; content goes at two more (Builder.octagonTop)
}
export type Octagon = { holder: Frame, ink: { Frame }, fill: { Frame } }

local function octagonRect(frame: Frame, bar: { number })
	local grid = Theme.Block.PixelGrid
	frame.Position = UDim2.fromScale(bar[1] / grid, bar[2] / grid)
	frame.Size = UDim2.fromScale(bar[3] / grid, bar[4] / grid)
	frame.Visible = bar[3] > 0 and bar[4] > 0
end

-- Builds a pixel octagon in a square holder; nothing in it takes taps. Returns its holder and its bars (for paintOctagon).
function Builder.pixelOctagon(props: OctagonProps): Octagon
	local z = props.zIndex or 1
	local holder = Builder.frame({
		name = props.name or "Octagon",
		position = props.position,
		size = props.size,
		anchor = props.anchor,
		aspect = 1,
		zIndex = z,
	})
	local out: Octagon = { holder = holder, ink = {}, fill = {} }
	for layer, bars in ipairs({ OCTAGON_INK, OCTAGON_FILL }) do
		for _, bar in ipairs(bars) do
			local frame = Builder.frame({
				parent = holder,
				name = if layer == 1 then "Ink" else "Fill",
				color = if layer == 1 then props.ink or Theme.Colors.Outline else props.color,
				zIndex = z + layer - 1,
			})
			octagonRect(frame, bar)
			table.insert(if layer == 1 then out.ink else out.fill, frame)
		end
	end
	holder.Parent = props.parent
	return out
end

-- The ZIndex content on a pixel octagon takes (a planet's number, a seal's word).
function Builder.octagonTop(octagon: Octagon): number
	return octagon.holder.ZIndex + 2
end

-- Repaints a pixel octagon: its face and ring colours and see-through, and whether the ring is thick (two units: a selected
-- planet).
function Builder.paintOctagon(octagon: Octagon, fill: Color3, fillAlpha: number, ink: Color3, inkAlpha: number, thick: boolean)
	for index, frame in ipairs(octagon.fill) do
		frame.BackgroundColor3 = fill
		frame.BackgroundTransparency = fillAlpha
		octagonRect(frame, (if thick then OCTAGON_THICK else OCTAGON_FILL)[index])
	end
	for _, frame in ipairs(octagon.ink) do
		frame.BackgroundColor3 = ink
		frame.BackgroundTransparency = inkAlpha
	end
end

-- A seal for a value claim (BEST VALUE), in block cells: a pixel octagon in `color` inside a navy ink, frames only (no stroke, no
-- turned squares). The label is white outlined text over the middle. The caller sizes the holder square and may turn it
-- (`rotation`, the stamp's tilt); nothing in it takes taps. Returns the holder.
function Builder.seal(props: SealProps): Frame
	local octagon = Builder.pixelOctagon({
		parent = props.parent,
		name = props.name or "Seal",
		color = props.color,
		position = props.position,
		size = props.size,
		anchor = props.anchor,
		zIndex = props.zIndex,
	})
	local holder = octagon.holder
	holder.Rotation = props.rotation or 0
	Builder.label({
		parent = holder,
		name = "Text",
		text = props.text,
		textSize = Theme.TextSize.Min,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(Theme.Seal.Text, Theme.Seal.Text * 0.7),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.octagonTop(octagon),
	})
	return holder
end

-- Recolours a block button's face and lip, keeping its text and whether it takes taps (a Shop tab going dark when another is
-- active, a Settings level button turning green): the block twin of the screens' old in-place recolour.
function Builder.recolorBlockButton(container: Instance?, color: Color3)
	if not container then
		return
	end
	local plate, lip = container:FindFirstChild("Plate"), container:FindFirstChild("Lip")
	if plate then
		Builder.setBlockColor(plate, color)
	end
	if lip then
		Builder.setBlockColor(lip, Builder.darker(color))
	end
	if Builder.consoleOn() and plate then
		Builder.setBlockColor(plate, color) -- the console look: the plate call also sets the lip and the word
	end
end

-- Restyles a button made by Builder.button: the face, lip, border and gradient take a new colour, the face a new label, and
-- `enabled` decides whether its face takes taps (Active). ReleasePanel and AliensScreen grey a button this way and say why.
function Builder.restyleButton(container: Frame?, text: string, color: Color3, enabled: boolean)
	if not container then
		return
	end
	local look: ButtonSkin? = if Builder.consoleOn() then Builder.buttonSkin(color) else nil
	if look then
		color = look.face
	end
	local dark = if look then look.lip else Builder.darker(color)
	local lip = container:FindFirstChild("Lip")
	if lip and lip:IsA("Frame") then
		lip.BackgroundColor3 = dark
	end
	local face = container:FindFirstChild("Face")
	if face and face:IsA("TextButton") then
		face.BackgroundColor3 = color
		face.Text = text
		face.Active = enabled
		if look then
			face.TextColor3 = look.text
			face.TextTransparency = if look.dim or not enabled then Skin.DisabledTextAlpha else 0
		end
		for _, child in ipairs(face:GetChildren()) do
			if child:IsA("UIStroke") and look and Builder.strokePx(child) == Theme.Stroke.Text then
				child.Enabled = look.outlined
			elseif child:IsA("UIStroke") and Builder.strokePx(child) == Theme.Stroke.Button then
				child.Color = dark
			elseif child:IsA("UIGradient") then
				child.Color = ColorSequence.new(Builder.lighter(color), color)
			end
		end
	end
end

-- Block cells ------------------------------------------------------------------
-- The block-cell look (UI Playbook "Block cells", Decisions B44): every plate and button is a whole number of square cells with
-- its corner cells cut (a stepped pixel corner), a navy ink border, a lit top row, darker side and bottom cells, a grout line on
-- each cell and a few cells a shade off. Frames only (no image to upload, nothing at an id of 0), Scale only (Shared/BlockMath
-- gives every rectangle as a fraction of the plate, and the plate keeps its aspect so the cells stay square), and the shading is
-- white and black overlays, so a plate recolours by its "Fill" frames alone (Builder.setBlockColor). No gradient, no gloss, no
-- round corner on a block. Inside a plate the layers are Theme.Block.Layer steps above the plate's ZIndex: content goes at
-- Builder.blockTop(plate) or higher.

local BLOCK_ASPECT = "BlockAspect" -- attributes a plate carries so a later call (blockBar, blockInner) can rebuild its grid
local BLOCK_ROWS = "BlockRows"
local BLOCK_COLS = "BlockCols"
local BLOCK_COLOR = "BlockColor" -- the face colour now (setBlockColor moves it), which a fitted plate's redraw keeps
local BLOCK_INK = "BlockInk" -- and the ink colour (setBlockInk)
local BLOCK_FADE = "BlockFade" -- and the fade (setBlockFade)
local BLOCK_QUIET = "BlockQuiet" -- and whether it is a quiet panel face (BlockProps.quiet)
local FIT_RESHAPE = 0.01 -- a fitted plate whose aspect moves more than this (not a uniform scale) picks its rows again
local BLOCK_ICON_SCALE = 0.8 -- a block button's icon, as a fraction of its face's padded box (about 0.6 of the face's height)
local BLOCK_TEXT_PAD_X = 0.5 -- a block button's text keeps this many cells clear of the ink at each side
local BLOCK_TEXT_PAD_Y = 0.25 -- and this many at the top and bottom

-- The ZIndex content on a block plate takes: above its ink, face, bar and cell overlays.
function Builder.blockTop(plate: GuiObject): number
	return plate.ZIndex + Theme.Block.Layer.Content
end

-- The cell rows of a plate `height` tall, as a Scale of the screen height: a cell is then about `cell` of the screen
-- (Theme.Block.Cell by default; a modal panel passes Theme.Block.PanelCell, the density rule for big plates).
function Builder.blockRows(height: number, cell: number?): number
	return BlockMath.Rows(height, cell or Theme.Block.Cell, Theme.Block.Ink, Theme.Block.MinRows)
end

-- The face rows of a block button `height` tall (a Scale of the screen height): one cell of it is the lip.
function Builder.blockButtonRows(height: number): number
	return Builder.blockRows(height - Theme.Block.Cell)
end

local function blockGrid(plate: Instance): BlockMath.Grid?
	local aspect, rows = plate:GetAttribute(BLOCK_ASPECT), plate:GetAttribute(BLOCK_ROWS)
	if type(aspect) ~= "number" or type(rows) ~= "number" then
		return nil
	end
	return BlockMath.Grid(aspect, rows, Theme.Block.Ink)
end

-- One rectangle of a plate (fractions of it) as a frame that never takes input.
local function rectFrame(parent: Instance, name: string, rect: BlockMath.Rect, color: Color3, transparency: number, z: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Active = false
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = transparency
	frame.Position = UDim2.fromScale(rect.x, rect.y)
	frame.Size = UDim2.fromScale(rect.w, rect.h)
	frame.ZIndex = z
	frame.Parent = parent
	return frame
end

-- What a plate drew (its ink, face and cell overlays), so a fitted plate can clear and redraw them without touching the content
-- a screen put in it, and what to run after a redraw (a bar re-placing its fill, a button its padding). Weak keys: a destroyed
-- plate drops out.
local drawnParts: { [Instance]: { Frame } } = setmetatable({}, { __mode = "k" }) :: any
local redrawHooks: { [Instance]: { () -> () } } = setmetatable({}, { __mode = "k" }) :: any

local function onRedraw(plate: Instance, hook: () -> ())
	local hooks = redrawHooks[plate]
	if not hooks then
		hooks = {}
		redrawHooks[plate] = hooks
	end
	table.insert(hooks, hook)
end

-- The grid a block plate drew last, or nil for a frame that is not a block plate: a screen that places its own pieces on a
-- plate's cells (the capture bar's zones, trail and marker) reads it. A fitted plate can redraw; Builder.onBlockRedraw hears it.
function Builder.blockGrid(plate: Instance): BlockMath.Grid?
	return blockGrid(plate)
end

-- Runs `hook` after every redraw of a fitted plate (its columns or rows changed), so pieces placed on its cells follow.
function Builder.onBlockRedraw(plate: Instance, hook: () -> ())
	onRedraw(plate, hook)
end

-- Draws a plate's grid: the ink border and the face as two overlapping bars each (the cut corners), then, with `cells`, the lit
-- top row and the shaded side and bottom cells (three cells or more both ways), the grout on every cell and the jittered cells.
-- The face, the ink and the fade come from the plate's attributes (setBlockColor, setBlockInk and setBlockFade keep them), so a
-- redraw keeps a recolour.
local function drawGrid(plate: Frame, grid: BlockMath.Grid, cells: boolean, edges: boolean, seed: number, quiet: boolean)
	local old = drawnParts[plate]
	if old then
		for _, part in ipairs(old) do
			part:Destroy()
		end
	end
	local parts: { Frame } = {}
	drawnParts[plate] = parts
	local z = plate.ZIndex
	local layers = Theme.Block.Layer
	local color, inkColor, fadeBy = plate:GetAttribute(BLOCK_COLOR), plate:GetAttribute(BLOCK_INK), plate:GetAttribute(BLOCK_FADE)
	local face: Color3 = if typeof(color) == "Color3" then color else Theme.Colors.Panel
	local ink: Color3 = if typeof(inkColor) == "Color3" then inkColor else Theme.Colors.Outline
	local fade: number = if type(fadeBy) == "number" then fadeBy else 0
	if cells and not BlockMath.WithinBudget(grid, Theme.Block.MaxCells) then
		cells, edges = false, true -- no screen makes a grid this big; draw it edged rather than spend seconds on its cells
	end
	local function add(name: string, rect: BlockMath.Rect, shade: Color3, transparency: number, layer: number): Frame
		local frame = rectFrame(plate, name, rect, shade, 1 - (1 - transparency) * (1 - fade), z + layer)
		table.insert(parts, frame)
		return frame
	end
	if Builder.consoleOn() then
		-- Round 19B: a rounded cream-style plate. A plum edge (the Ink frame), the face inset by the edge, a light bevel fading down from
		-- the top and a darker lower lip fading in at the foot. The parts keep the old names, so setBlockColor, setBlockInk and
		-- setBlockFade work on them as on the cell plate, and the grid attributes below still give a plate's inner box.
		local radius = ConsoleStyleMath.CornerScale(Skin.CornerCells, grid.rows, grid.cols)
		local inner = { x = grid.inkX, y = grid.inkY, w = 1 - 2 * grid.inkX, h = 1 - 2 * grid.inkY }
		local function round(frame: Frame, scale: number)
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(scale, 0)
			corner.Parent = frame
		end
		local edge = add("Ink", { x = 0, y = 0, w = 1, h = 1 }, skinInk(ink), 0, layers.Ink)
		round(edge, radius)
		local body = add("Fill", inner, skinSurface(face), 0, layers.Fill)
		round(body, radius)
		if cells or edges then
			local lit = add("Lit", inner, Theme.Colors.White, Theme.Block.TopAlpha, layers.Cells)
			round(lit, radius)
			local bevel = math.min(Skin.BevelMax, Skin.BevelCells / math.max(1, grid.rows))
			local lipShare = math.min(Skin.LipMax, Skin.LipCells / math.max(1, grid.rows))
			local litFade = Instance.new("UIGradient")
			litFade.Rotation = 90
			litFade.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(bevel, 0.35),
				NumberSequenceKeypoint.new(math.min(0.99, bevel * 2), 1),
				NumberSequenceKeypoint.new(1, 1),
			})
			litFade.Parent = lit
			local lip = add("Edge", inner, Theme.Colors.Black, Theme.Block.EdgeAlpha, layers.Cells)
			round(lip, radius)
			local lipFade = Instance.new("UIGradient")
			lipFade.Rotation = 90
			lipFade.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1 - lipShare * 1.4, 1),
				NumberSequenceKeypoint.new(1 - lipShare * 0.9, 0.3),
				NumberSequenceKeypoint.new(1, 0),
			})
			lipFade.Parent = lip
		end
		cells, edges = false, false
	else
		for _, rect in ipairs(BlockMath.Shape(grid, 0, 0)) do
			add("Ink", rect, ink, 0, layers.Ink)
		end
		for _, rect in ipairs(BlockMath.Face(grid)) do
			add("Fill", rect, face, 0, layers.Fill)
		end
	end
	if cells or edges then
		local bands = BlockMath.Bands(grid)
		if bands.top then
			add("Lit", bands.top, Theme.Colors.White, Theme.Block.TopAlpha, layers.Cells)
		end
		for _, rect in ipairs({ bands.bottom, bands.left, bands.right }) do
			if rect then
				add("Edge", rect, Theme.Colors.Black, Theme.Block.EdgeAlpha, layers.Cells)
			end
		end
	end
	if cells then
		for _, rect in ipairs(BlockMath.GroutCached(grid, Theme.Block.Grout)) do
			add("Grout", rect, Theme.Colors.Black, if quiet then Theme.Block.QuietGroutAlpha else Theme.Block.GroutAlpha, layers.Cells)
		end
		if not quiet then -- a quiet panel face has no jitter: one cream surface in cells, not graph paper
			for _, cell in ipairs(BlockMath.JitteredCached(grid, seed)) do
				local shade = if cell.level > 0 then Theme.Colors.White else Theme.Colors.Black
				add("Jitter", BlockMath.Cell(grid, cell.col, cell.row), shade, Theme.Block.JitterAlpha, layers.Cells)
			end
		end
	end
	plate:SetAttribute(BLOCK_ROWS, grid.rows)
	plate:SetAttribute(BLOCK_COLS, grid.cols)
	local hooks = redrawHooks[plate]
	if hooks then
		for _, hook in ipairs(hooks) do
			hook()
		end
	end
end

-- A fitted plate follows its box: it measures its px size, keeps `rows` (or picks them from its height as a share of the screen,
-- again when the screen height or the box's shape changes) and redraws only when the rows or the whole number of columns nearest
-- square cells change. A UIScale tween (a panel opening) scales both sides alike, so it never re-picks or redraws; a rotation, a
-- resize or a column growing shorter may. Before it is measured it draws from a guess (its Size as a share of the screen), so it
-- is never blank for a frame.
-- The fitted plates' measurements wait in one queue and run in batches of Theme.Block.FitBudget seconds a frame, yielding between
-- batches: a screen that builds or resizes a hundred fitted plates at once (the HUD at start, while the server loads) spreads
-- their redraws over a few frames instead of running them all in one go (Studio 2026-10-22: "Script timeout: exhausted allowed
-- execution time" in fitPlate's measure, then draw). Every plate drew its guess when it was built, so nothing is blank meanwhile.
local fitQueue: { () -> () } = {}
local fitQueued: { [() -> ()]: boolean } = {}
local fitDraining = false

local function drainFits()
	local started = os.clock()
	local head = 1
	while head <= #fitQueue do
		local measure = fitQueue[head]
		head += 1
		fitQueued[measure] = nil -- a change from here on queues it again
		local ok, problem = pcall(function(): string?
			measure()
			return nil
		end)
		if not ok then
			warn("[Builder] a fitted plate's measure failed: " .. tostring(problem))
		end
		if head <= #fitQueue and os.clock() - started > Theme.Block.FitBudget then
			task.wait() -- the rest wait a frame
			started = os.clock()
		end
	end
	table.clear(fitQueue)
	fitDraining = false
end

local function scheduleFit(measure: () -> ())
	if fitQueued[measure] then
		return
	end
	fitQueued[measure] = true
	table.insert(fitQueue, measure)
	if not fitDraining then
		fitDraining = true
		task.defer(drainFits)
	end
end

-- The height of the screen a plate is on: its ScreenGui's (Builder.screen ignores the inset, so it is the whole viewport, and it
-- is laid out with the plate, so the two always agree), else the camera's viewport.
local function screenHeight(plate: Instance): number
	local gui = plate:FindFirstAncestorWhichIsA("ScreenGui")
	if gui and gui.AbsoluteSize.Y > 0 then
		return gui.AbsoluteSize.Y
	end
	return viewportHeight()
end

local function fitPlate(plate: Frame, size: UDim2, rows: number?, draw: (number, number) -> ())
	local camera = workspace.CurrentCamera
	local screen = if camera then camera.ViewportSize else Vector2.new(16, 9)
	local guessRows = rows or Builder.blockRows(size.Y.Scale)
	local guessAspect = if size.Y.Scale > 0 and screen.Y > 0 then (size.X.Scale * screen.X) / (size.Y.Scale * screen.Y) else 1
	local shownRows, shownCols = guessRows, BlockMath.Grid(guessAspect, guessRows, Theme.Block.Ink).cols
	local pickedRows: number? = rows
	local pickedFor, pickedAspect = 0, 0
	draw(guessAspect, guessRows)
	local function measure()
		local box = plate.AbsoluteSize
		if box.X <= 0 or box.Y <= 0 then
			return
		end
		local height = screenHeight(plate)
		local aspect = box.X / box.Y
		local want = pickedRows
		local reshaped = pickedAspect <= 0 or math.abs(aspect / pickedAspect - 1) > FIT_RESHAPE
		if rows == nil and (want == nil or pickedFor ~= height or reshaped) then
			-- 0: not a screen's measurement yet (a 1 px viewport at start); keep what is drawn until a real one comes
			local fresh = BlockMath.ScreenRows(box.Y, height, Theme.Block.Cell, Theme.Block.Ink, Theme.Block.MinRows, 0)
			if fresh <= 0 then
				return
			end
			want = fresh
			pickedRows, pickedFor, pickedAspect = want, height, aspect
		end
		local wantRows = want or guessRows
		local cols = BlockMath.Grid(aspect, wantRows, Theme.Block.Ink).cols
		if cols ~= shownCols or wantRows ~= shownRows then
			shownRows, shownCols = wantRows, cols
			draw(aspect, wantRows)
		end
	end
	plate:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		scheduleFit(measure)
	end)
	scheduleFit(measure)
end

-- A block plate (UI Playbook "Block cells"): ink, face and, unless `cells` is false, the C3 bands, the grout and the C2 jitter
-- (BlockMath.Level: 1 in 8 a shade down, 1 in 8 a shade up). With `aspect` the plate keeps that shape (a UIAspectRatioConstraint)
-- and its grid is fixed; without it the plate is fitted (fitPlate) to whatever box its Size gives. Returns the plate, a
-- transparent frame; put labels and icons in it at Builder.blockTop(plate), and never a UIListLayout (it would stack the cells).
function Builder.blockPlate(props: BlockProps): Frame
	local size = props.size or UDim2.fromScale(1, 1)
	local plate = Builder.frame({
		name = props.name or "Plate",
		position = props.position,
		size = size,
		anchor = props.anchor,
		zIndex = props.zIndex or 1,
		aspect = props.aspect,
	})
	plate:SetAttribute(BLOCK_COLOR, props.color)
	plate:SetAttribute(BLOCK_INK, props.ink or Theme.Colors.Outline)
	local cells = props.cells ~= false
	local edges = props.edges == true
	local seed = props.seed or Theme.Block.Seed
	local quiet = props.quiet == true
	plate:SetAttribute(BLOCK_QUIET, quiet)
	local function draw(aspect: number, rows: number)
		plate:SetAttribute(BLOCK_ASPECT, aspect)
		drawGrid(plate, BlockMath.Grid(aspect, rows, Theme.Block.Ink), cells, edges, seed, quiet)
	end
	local aspect = props.aspect
	if aspect then
		draw(aspect, props.rows or Builder.blockRows(size.Y.Scale))
	else
		fitPlate(plate, size, props.rows, draw)
	end
	plate.Parent = props.parent
	return plate
end

-- Gives a plate (or a block button's Plate or Lip) a new face colour, at once or over `info`.
function Builder.setBlockColor(plate: Instance, color: Color3, info: TweenInfo?)
	plate:SetAttribute(BLOCK_COLOR, color)
	local shown = if Builder.consoleOn() then skinSurface(color) else color
	for _, part in ipairs(drawnParts[plate] or {}) do
		if part.Name == "Fill" then
			if info then
				TweenService:Create(part, info, { BackgroundColor3 = shown }):Play()
			else
				part.BackgroundColor3 = shown
			end
		end
	end
	-- Round 19B: a button's plate recoloured by a screen (a tab going dark, a level turning green) takes the console button look
	-- (mint, cream or the kept colour) and its word the matching plum or white, so no word is left white on a cream face.
	if Builder.consoleOn() and plate.Name == "Plate" and plate.Parent then
		local face = plate.Parent:FindFirstChild("Face")
		if face and face:IsA("TextButton") then
			local look = Builder.buttonSkin(color)
			for _, part in ipairs(drawnParts[plate] or {}) do
				if part.Name == "Fill" then
					part.BackgroundColor3 = look.face
				end
			end
			face.TextColor3 = look.text
			face.TextTransparency = if look.dim then Skin.DisabledTextAlpha else 0
			local stroke = face:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Enabled = look.outlined
			end
			local lip = plate.Parent:FindFirstChild("Lip")
			if lip then
				for _, part in ipairs(drawnParts[lip] or {}) do
					if part.Name == "Fill" then
						part.BackgroundColor3 = look.lip
					end
				end
			end
		end
	end
end

-- Gives a plate a new ink colour: a species icon's ring in its tier's colour (the rarity colours stay the rarity colours).
function Builder.setBlockInk(plate: Instance, color: Color3)
	plate:SetAttribute(BLOCK_INK, color)
	local shown = if Builder.consoleOn() then skinInk(color) else color
	for _, part in ipairs(drawnParts[plate] or {}) do
		if part.Name == "Ink" then
			part.BackgroundColor3 = shown
		end
	end
end

-- Fades a whole plate by `transparency` (0 as drawn, 1 gone): each of its frames keeps its own share of see-through (a lit row
-- stays lighter than the face), so a dimmed row reads as the same block, fainter. Its content (labels, icons) fades on its own.
function Builder.setBlockFade(plate: Instance, transparency: number)
	plate:SetAttribute(BLOCK_FADE, transparency)
	local base: { [string]: number } = {
		Lit = Theme.Block.TopAlpha,
		Edge = Theme.Block.EdgeAlpha,
		Grout = if plate:GetAttribute(BLOCK_QUIET) == true then Theme.Block.QuietGroutAlpha else Theme.Block.GroutAlpha,
		Jitter = Theme.Block.JitterAlpha,
	}
	for _, part in ipairs(drawnParts[plate] or {}) do
		part.BackgroundTransparency = 1 - (1 - (base[part.Name] or 0)) * (1 - transparency)
	end
end

-- The face's inner box of a plate (inside the ink, corners included) as a Position and a Size of the plate: a progress bar's span,
-- a row of tick marks. The whole plate when it is not a block plate.
function Builder.blockInner(plate: Instance): (UDim2, UDim2)
	local grid = blockGrid(plate)
	if not grid then
		return UDim2.fromScale(0, 0), UDim2.fromScale(1, 1)
	end
	local inner = BlockMath.Inner(grid)
	return UDim2.fromScale(inner.x, inner.y), UDim2.fromScale(inner.w, inner.h)
end

-- A progress fill in `color` across a plate's face from the left, under its cell overlays (so the fill shows the cells too) and
-- inside its stepped corners. Returns a setter for the fill, 0 to 1; it starts empty.
function Builder.blockBar(plate: Frame, color: Color3): (number) -> ()
	local first = blockGrid(plate)
	if not first then
		return function(_p: number) end
	end
	if Builder.consoleOn() then
		-- Round 19B: one rounded fill across the inner box instead of the stepped pieces, from the left, under the lip and bevel.
		local bar = rectFrame(plate, "Bar", { x = first.inkX, y = first.inkY, w = 0, h = 1 - 2 * first.inkY }, color, 0, plate.ZIndex + Theme.Block.Layer.Bar)
		bar.Visible = false
		local corner = Instance.new("UICorner")
		corner.Parent = bar
		local shownPart = 0
		local function setRound(p: number)
			shownPart = p
			local grid = blockGrid(plate) or first
			local span = 1 - 2 * grid.inkX
			bar.Position = UDim2.fromScale(grid.inkX, grid.inkY)
			bar.Size = UDim2.fromScale(span * math.clamp(p, 0, 1), 1 - 2 * grid.inkY)
			corner.CornerRadius = UDim.new(ConsoleStyleMath.CornerScale(Skin.CornerCells, grid.rows, grid.cols), 0)
			bar.Visible = p > 0
		end
		onRedraw(plate, function()
			setRound(shownPart)
		end)
		return setRound
	end
	local bars: { Frame } = {}
	for index, rect in ipairs(BlockMath.Fill(first, 0)) do
		local bar = rectFrame(plate, "Bar", rect, color, 0, plate.ZIndex + Theme.Block.Layer.Bar)
		bar.Visible = false
		bars[index] = bar
	end
	local shown = 0
	local function set(p: number)
		shown = p
		local grid = blockGrid(plate) or first
		for index, rect in ipairs(BlockMath.Fill(grid, p)) do
			local bar = bars[index]
			if bar then
				bar.Position = UDim2.fromScale(rect.x, rect.y)
				bar.Size = UDim2.fromScale(rect.w, rect.h)
				bar.Visible = rect.w > 0
			end
		end
	end
	onRedraw(plate, function()
		set(shown)
	end)
	return set
end

-- A pixel icon from data/PixelIcons (an 8 by 8 drawing, or the finer grid its key names) as frames in a square holder, or nil (nothing created) when the key has
-- none. The holder keeps a 1:1 aspect inside the size given; nothing in it takes taps.
function Builder.pixelIcon(props: IconProps): Frame?
	local key = if PixelIcons.Icons[props.key] then props.key else Icons.Aliases[props.key] or ""
	local pixels = PixelIcons.Icons[key]
	if not pixels then
		return nil
	end
	local z = props.zIndex or 1
	local holder = Builder.frame({
		name = props.name or "PixelIcon",
		position = props.position,
		size = props.size,
		anchor = props.anchor,
		zIndex = z,
		aspect = 1,
	})
	local grid = PixelIcons.GridOf(key) -- 8 by 8 unless the icon names a finer grid (the Menu's 16 by 16 icons)
	local colors: { [string]: Color3 } = Theme.Colors
	for index, pixel in ipairs(pixels) do
		local colorKey = pixel[5] :: string
		local rect: BlockMath.Rect = {
			x = (pixel[1] :: number) / grid,
			y = (pixel[2] :: number) / grid,
			w = (pixel[3] :: number) / grid,
			h = (pixel[4] :: number) / grid,
		}
		rectFrame(holder, "Pixel", rect, colors[colorKey] or Theme.Hex(colorKey), 0, z + index)
	end
	holder.Parent = props.parent
	return holder
end

-- The icon a block surface shows for a key: the pixel icon first while data/PixelIcons.PreferOverPack is on (one look, B44), else
-- the uploaded pack image; the other one when the first has nothing. Nil when neither exists (the caller keeps its glyph).
function Builder.blockIcon(props: IconProps): GuiObject?
	local pixel: GuiObject? = nil
	local image: GuiObject? = nil
	if PixelIcons.PreferOverPack then
		pixel = Builder.pixelIcon(props)
		if pixel then
			return pixel
		end
		image = Builder.icon(props)
		return image
	end
	image = Builder.icon(props)
	if image then
		return image
	end
	pixel = Builder.pixelIcon(props)
	return pixel
end

-- A chunky block button: a block plate face over a lip one cell deep in the colour darkened (a flat block, so the button reads as
-- a block standing on its own shadow), outlined white text or a pixel icon on the face. A press sinks the face exactly one cell
-- onto the lip (no squash: blocks do not squash); a hover on a mouse grows it to Theme.Block.Hover. Every tap clicks. `hit` adds
-- the invisible 44 px area as on Builder.button. Returns the container; "Face" is the TextButton (set its Text), "Plate" and "Lip"
-- the plates (Builder.restyleBlockButton recolours them). With no `aspect` the button is fitted (its plates fit the box a row or a
-- list gives it; pass `rows` when its size is a fraction of something other than the screen); `cells = false` makes its face flat.
function Builder.blockButton(props: ButtonProps, onClick: () -> ()): Frame
	local aspect = props.aspect -- nil: a fitted button (its plates fit the box a list or a parent frame gives it)
	local size = props.size or UDim2.fromScale(1, 1)
	local rows = props.rows or Builder.blockButtonRows(size.Y.Scale)
	local lip, faceAspect = BlockMath.Lip(aspect or 1, rows, Theme.Block.Ink)
	local z = props.zIndex or 1
	local container = Builder.frame({
		parent = props.parent,
		name = props.name or "Button",
		position = props.position,
		size = size,
		anchor = props.anchor,
		zIndex = z,
		aspect = aspect,
	})
	local scale = Instance.new("UIScale")
	scale.Parent = container
	local look: ButtonSkin? = if Builder.consoleOn() then Builder.buttonSkin(props.color) else nil
	Builder.blockPlate({
		parent = container,
		name = "Lip",
		color = if look then look.lip else Builder.darker(props.color),
		aspect = aspect,
		rows = rows + 1,
		cells = false,
		zIndex = z,
	})
	local plate = Builder.blockPlate({
		parent = container,
		name = "Plate",
		color = if look then look.face else props.color,
		aspect = if aspect then faceAspect else nil,
		rows = rows,
		cells = props.cells,
		size = UDim2.fromScale(1, 1 - lip),
		zIndex = z + 1,
	})
	local grid = blockGrid(plate) or BlockMath.Grid(faceAspect, rows, Theme.Block.Ink)

	local face = Instance.new("TextButton")
	face.Name = "Face"
	face.AutoButtonColor = false
	face.BackgroundTransparency = 1
	face.BorderSizePixel = 0
	face.Position = UDim2.fromScale(0, 0)
	face.Size = UDim2.fromScale(1, 1 - lip)
	face.FontFace = Font.fromEnum(Theme.Font)
	face.Text = props.text
	face.TextColor3 = if look then look.text else Theme.Colors.White
	if look and look.dim then
		face.TextTransparency = Skin.DisabledTextAlpha
	end
	face.TextScaled = true
	face.ZIndex = z + 2 -- over the Plate sibling and all of its layers
	local sizes = Instance.new("UITextSizeConstraint")
	sizes.MinTextSize = Theme.TextSize.Min
	Builder.setTextCap(sizes, props.textSize or Theme.TextSize.Label)
	sizes.Parent = face
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(grid.inkX + BLOCK_TEXT_PAD_X * grid.cellX, 0)
	padding.PaddingRight = UDim.new(grid.inkX + BLOCK_TEXT_PAD_X * grid.cellX, 0)
	padding.PaddingTop = UDim.new(grid.inkY + BLOCK_TEXT_PAD_Y * grid.cellY, 0)
	padding.PaddingBottom = UDim.new(grid.inkY + BLOCK_TEXT_PAD_Y * grid.cellY, 0)
	padding.Parent = face
	if not aspect then
		onRedraw(plate, function() -- a fitted face's columns can change: keep the text half a cell clear of the ink
			local now = blockGrid(plate)
			if now then
				padding.PaddingLeft = UDim.new(now.inkX + BLOCK_TEXT_PAD_X * now.cellX, 0)
				padding.PaddingRight = UDim.new(now.inkX + BLOCK_TEXT_PAD_X * now.cellX, 0)
			end
		end)
	end
	if not look then
		Builder.stroke(face, Theme.Stroke.Text, Theme.Colors.Outline)
	elseif look.outlined then
		Builder.stroke(face, Theme.Stroke.Text, Theme.Console.Plum)
	end
	if look then
		-- gamepad selection: the plate's edge turns the console scan colour while the face is selected (a mouse press never selects)
		face.SelectionGained:Connect(function()
			Builder.setBlockInk(plate, Theme.Console.Scan)
		end)
		face.SelectionLost:Connect(function()
			Builder.setBlockInk(plate, Theme.Colors.Outline)
		end)
	end
	if props.icon then
		local image = Builder.blockIcon({
			parent = face,
			name = "Icon",
			key = props.icon,
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(BLOCK_ICON_SCALE, BLOCK_ICON_SCALE),
			anchor = Vector2.new(0.5, 0.5),
			zIndex = face.ZIndex + 1,
		})
		if image then
			face.Text = ""
		end
	end
	face.Parent = container

	local pressInfo = TweenInfo.new(Theme.Tween.Press, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local function sink(y: number)
		TweenService:Create(plate, pressInfo, { Position = UDim2.fromScale(0, y) }):Play()
		TweenService:Create(face, pressInfo, { Position = UDim2.fromScale(0, y) }):Play()
	end
	local function press()
		sink(lip)
	end
	local function release()
		TweenService:Create(scale, pressInfo, { Scale = 1 }):Play()
		sink(0)
	end
	local function hover()
		TweenService:Create(scale, pressInfo, { Scale = Theme.Block.Hover }):Play()
	end
	face.MouseButton1Down:Connect(press)
	face.MouseButton1Up:Connect(release)
	face.MouseLeave:Connect(release)
	face.MouseEnter:Connect(hover)
	face.Activated:Connect(function()
		Builder.playSound(Sounds.Click)
		onClick()
	end)
	if props.hit then
		-- As on Builder.button: an invisible button the face's size, floored at Theme.TapMin px each way around its centre.
		local hit = Instance.new("TextButton")
		hit.Name = "Hit"
		hit.Text = ""
		hit.AutoButtonColor = false
		hit.BackgroundTransparency = 1
		hit.BorderSizePixel = 0
		hit.AnchorPoint = Vector2.new(0.5, 0.5)
		hit.Position = UDim2.fromScale(0.5, (1 - lip) / 2)
		hit.Size = UDim2.fromScale(1, 1 - lip)
		hit.ZIndex = face.ZIndex + 6
		local floor = Instance.new("UISizeConstraint")
		floor.MinSize = Vector2.new(Theme.TapMin, Theme.TapMin)
		floor.Parent = hit
		hit.Parent = container
		hit.MouseButton1Down:Connect(press)
		hit.MouseButton1Up:Connect(release)
		hit.MouseLeave:Connect(release)
		hit.MouseEnter:Connect(hover)
		hit.Activated:Connect(function()
			Builder.playSound(Sounds.Click)
			onClick()
		end)
	end
	return container
end

local MARK_ROOM = 0.24 -- the face's left share kept for a button's mark (the Check)

-- Puts a pixel icon (a data/PixelIcons key) at the left of a block button's face, beside its text, or takes it away when `key` is nil
-- or has no drawing: the Robux mark on a Robux price (UI richness pass, button colour roles), so an orange button is never orange
-- alone. The icon is a child of the face, so it sinks with the press.
function Builder.setButtonMark(container: Frame?, key: string?)
	if not container then
		return
	end
	local face = container:FindFirstChild("Face")
	if not face or not face:IsA("TextButton") then
		return
	end
	local old = face:FindFirstChild("Mark") or container:FindFirstChild("Mark")
	if old then
		old:Destroy()
	end
	-- The word stands in the room the mark leaves (Studio, iPhone SE, 2026-12-14: the Check lay over the "S" of "Saved" on a 72 px button).
	-- The face already carries one UIPadding (the Builder's own, left and right in Scale of the width, the label is TextScaled); a second
	-- UIPadding is ignored, so the room is added to that one (its left, remembered in the "BaseLeft" attribute) and taken off again with the mark.
	-- Seen on screen 2026-12-14 (round 2): a second "MarkPad" moved nothing, the mark stood 24 px outside the button's left edge.
	local pad: UIPadding? = face:FindFirstChildOfClass("UIPadding")
	if not pad and key then
		local made = Instance.new("UIPadding")
		made.Name = "MarkPad"
		made.Parent = face
		pad = made
	end
	if pad then
		local base = pad:GetAttribute("BaseLeft")
		if key then
			if base == nil then
				base = pad.PaddingLeft.Scale
				pad:SetAttribute("BaseLeft", base)
			end
			pad.PaddingLeft = UDim.new((base :: number) + MARK_ROOM, 0)
		elseif base ~= nil then
			pad.PaddingLeft = UDim.new(base :: number, 0)
			pad:SetAttribute("BaseLeft", nil)
		end
	end
	if key then
		-- A UIPadding insets the face's children too: the mark's Scale is worked against the room that is left of both paddings, and
		-- puts the mark at the face's old padding edge, just left of the word.
		local left = if pad then pad.PaddingLeft.Scale else 0
		local right = if pad then pad.PaddingRight.Scale else 0
		local basis = math.max(1 - left - right, 0.1)
		if Builder.consoleOn() then
			-- Round 19B, seen in Settings: on the console button the padded maths put the Check half outside the button, over its
			-- neighbour. The mark hangs on the unpadded container instead, inside the button's left edge.
			local mark = Builder.pixelIcon({
				parent = container,
				name = "Mark",
				key = key,
				position = UDim2.fromScale(if Builder.console19C() then Skin.Mark19C.X else Skin.Mark.X, if Builder.console19C() then Skin.Mark19C.Y else Skin.Mark.Y),
				size = UDim2.fromScale(Skin.Mark.W, if Builder.console19C() then Skin.Mark19C.H else Skin.Mark.H),
				anchor = Vector2.new(0, 0.5),
				zIndex = face.ZIndex + 2,
			})
			if mark and Builder.console19C() then
				-- a narrow button (a four-way choice at 568 px) has no room beside its word: the Check shrinks into its top-left corner
				local function fit()
					local box = container.AbsoluteSize
					if box.X <= 0 or box.Y <= 0 then
						return
					end
					local narrow = box.X < Skin.Mark19C.NarrowPx
					mark.Position = UDim2.fromScale(if narrow then 0.05 else Skin.Mark19C.X, if narrow then Skin.Mark19C.CornerY else Skin.Mark19C.Y)
					mark.Size = UDim2.fromScale(Skin.Mark.W, if narrow then Skin.Mark19C.CornerH else Skin.Mark19C.H)
				end
				container:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
				fit()
			end
			return
		end
		Builder.pixelIcon({
			parent = face,
			name = "Mark",
			key = key,
			position = UDim2.fromScale(-MARK_ROOM / basis, 0.5),
			size = UDim2.fromScale(0.22 / basis, 0.8),
			anchor = Vector2.new(0, 0.5),
			zIndex = face.ZIndex + 1,
		})
	end
end

-- Restyles a block button: the face and the lip take a new colour, the face a new label (kept blank while it shows an icon), and
-- `enabled` decides whether it takes taps. The block twin of Builder.restyleButton, for the screens rebuilt in block cells.
function Builder.restyleBlockButton(container: Frame?, text: string, color: Color3, enabled: boolean)
	if not container then
		return
	end
	local plate, lip = container:FindFirstChild("Plate"), container:FindFirstChild("Lip")
	if plate then
		Builder.setBlockColor(plate, color)
	end
	if lip then
		Builder.setBlockColor(lip, Builder.darker(color))
	end
	if Builder.consoleOn() and plate then
		Builder.setBlockColor(plate, color) -- the console look: face, lip and word together (see setBlockColor)
	end
	local face = container:FindFirstChild("Face")
	if face and face:IsA("TextButton") then
		face.Text = if face:FindFirstChild("Icon") then "" else text
		face.Active = enabled
		if Builder.consoleOn() and not enabled then
			face.TextTransparency = Skin.DisabledTextAlpha
		end
	end
end

local HEADER_SIZE = Vector2.new(0.42, 0.11) -- a panel's header tab, of the panel, straddling its top edge
local CLOSE_POSITION = UDim2.fromScale(0.985, 0.015) -- a panel's close button: top right, anchored at its top right corner
local CLOSE_SIZE = Vector2.new(0.11, 0.14)

-- The rows of a modal panel `height` tall (a Scale of the screen height): the panel cell, Theme.Block.PanelCell (the UI Playbook's
-- density rule: a big plate takes cells twice the HUD's, as the world's cell is twice a creature's, so a panel is about 19 rows).
function Builder.blockPanelRows(height: number): number
	return Builder.blockRows(height, Theme.Block.PanelCell)
end

-- The header tab a block panel wears straddling its top edge: a block plate in `color`, `size` of the panel (HEADER_SIZE by
-- default), three rows of cells, its shape from the panel's `panelAspect` so the cells stay square, the title in white outlined
-- Title text on top. Returns the tab and the title label.
function Builder.blockHeader(
	panel: Frame,
	panelAspect: number,
	title: string,
	color: Color3,
	size: Vector2?,
	position: UDim2?,
	zIndex: number?
): (Frame, TextLabel)
	local box = size or HEADER_SIZE
	local tab = Builder.blockPlate({
		parent = panel,
		name = "Header",
		color = color,
		aspect = box.X * panelAspect / box.Y,
		rows = Theme.Block.MinRows,
		position = position or UDim2.fromScale(0.5, 0),
		size = UDim2.fromScale(box.X, box.Y),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = zIndex or Builder.blockTop(panel),
	})
	local console = Builder.consoleOn()
	if console then
		Builder.setBlockColor(tab, Theme.Console.CreamShade)
	end
	local label = Builder.label({
		parent = tab,
		name = "Title",
		text = title,
		color = if console then Theme.Console.Plum else nil,
		stroke = if console then 0 else nil,
		textSize = Theme.TextSize.Title,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.9, 0.72),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(tab),
	})
	return tab, label
end

-- Round 19B console skin: a plum padlock for a locked row (a rounded body, a ring shackle, a cream keyhole) in place of the pixel
-- icon. Anchored at its left middle; `zIndex` is the row's top layer (Builder.blockTop).
function Builder.consolePadlock(parent: GuiObject, position: UDim2, size: UDim2, zIndex: number): Frame
	local holder = Builder.frame({ parent = parent, name = "Lock", position = position, size = size, anchor = Vector2.new(0, 0.5), aspect = 0.8, zIndex = zIndex })
	local shackle = Builder.frame({
		parent = holder,
		name = "Shackle",
		position = UDim2.fromScale(0.22, 0),
		size = UDim2.fromScale(0.56, 0.7),
		corner = Theme.Corner.Pill,
		stroke = 3,
		strokeColor = Theme.Console.Plum,
		zIndex = zIndex,
	})
	shackle.BackgroundTransparency = 1
	Builder.frame({ parent = holder, name = "Body", position = UDim2.fromScale(0, 0.4), size = UDim2.fromScale(1, 0.6), color = Theme.Console.Plum, corner = 6, zIndex = zIndex + 1 })
	Builder.frame({
		parent = holder,
		name = "Keyhole",
		position = UDim2.fromScale(0.5, 0.7),
		size = UDim2.fromScale(0.2, 0.2),
		anchor = Vector2.new(0.5, 0.5),
		color = Theme.Console.Cream,
		corner = Theme.Corner.Pill,
		zIndex = zIndex + 2,
	})
	return holder
end

-- The red close button a block panel wears at its top right: a square block button with the close glyph and the 44 px hit area.
-- `panelHeight` is the panel's height as a Scale of the screen (its rows come from it); position and size default to the
-- panels' common slot.
function Builder.blockClose(panel: Frame, panelHeight: number, onClose: () -> (), position: UDim2?, size: Vector2?, zIndex: number?): Frame
	local box = size or CLOSE_SIZE
	return Builder.blockButton({
		parent = panel,
		name = "Close",
		text = Strings.UI_CLOSE,
		color = if Builder.consoleOn() then Theme.Console.Cream else Theme.Colors.Close, -- the console keycap: cream with a plum X
		position = position or CLOSE_POSITION,
		size = UDim2.fromScale(box.X, box.Y),
		anchor = Vector2.new(1, 0),
		textSize = Theme.TextSize.Label,
		aspect = 1,
		rows = Builder.blockButtonRows(box.Y * panelHeight),
		hit = true,
		zIndex = zIndex or Builder.blockTop(panel),
	}, onClose)
end

-- Panel anatomy (UI richness pass, package A; docs/vault/05-ui-design/UI-Richness-Pass.md section 2) ---------------------------
-- A header band with icon, title, status pills and the X; section strips; tile stamps; tier frames; button colour roles. The numbers
-- are data/Panels (Shell, Headers, Roles, Stamps, TierFrames, Strip) and Theme.Block.Band; Shared/PanelHeaderMath does the arithmetic.
-- principle 8: pills and strips are plain flat shapes (a softly rounded rectangle, one thin navy edge), everything pressed or
-- collected keeps the block cells.

local ICON_ROWS = 5 -- the rows of the flat block behind a header's icon
local FITTED_CLOSE_BOX = 3 -- a fitted band's X is given a box this many times as wide as it is tall; its aspect constraint squares it

export type HeaderSpec = {
	panelId: string, -- a key of data/Panels.Headers
	panelAspect: number, -- the panel's width over its height (the aspect its plate keeps); 0 for a takeover with no plate of its own
	-- (the Shop): the band is then fitted to the screen's width and the X sits at the screen's edge (Panels.Shell.EdgeRight)
	panelHeight: number, -- the panel's height, a Scale of the screen (1 for a takeover)
}

export type PanelHeader = {
	band: Frame,
	title: TextLabel,
	setPills: ({ { any } }) -> (),
	close: Frame,
}

local textWidths: { [string]: number } = {}

-- A text's width in px at `size` in the theme's font (TextService), cached; a letter-count estimate when TextService cannot answer.
function measureText(text: string, size: number): number
	local key = tostring(size) .. "|" .. text
	local cached = textWidths[key]
	if cached then
		return cached
	end
	local ok, width = pcall(function(): number
		return TextService:GetTextSize(text, size, Theme.Font, Vector2.new(10000, 10000)).X
	end)
	local px = if ok then width else #text * size * BADGE_FALLBACK_EM
	textWidths[key] = px
	return px
end

-- A colour named in the data: a Theme.Colors key, else a Theme.Rarity key; the main green when it names neither.
local function namedColor(name: string): Color3
	local colors: { [string]: Color3 } = Theme.Colors
	local rarities: { [string]: Color3 } = Theme.Rarity
	return colors[name] or rarities[name] or Theme.Colors.Confirm
end

-- `base` leaning `amount` (0 to 1) toward `toward`: a panel body faintly tinted toward its band, a Legendary card's face.
function Builder.tint(base: Color3, toward: Color3, amount: number): Color3
	return base:Lerp(toward, amount)
end

-- The colour of a button role (data/Panels.Roles: main, robux, current, select, close, featured), so no screen picks its own.
function Builder.roleColor(role: string): Color3
	return namedColor(Panels.Roles[role] or Panels.Roles.main)
end

-- The band colour of the panel `node` sits in (panelHeader sets it on the panel), or the grey when it sits in none.
local function bandColorOf(node: Instance?): Color3
	local at = node
	while at do
		local value = at:GetAttribute("BandColor")
		if typeof(value) == "Color3" then
			return value
		end
		at = at.Parent
	end
	return Theme.Rarity.Common
end

-- Runs `place` now and again whenever `frame`'s size changes, through the fitted plates' queue (one batch a frame).
local function onResize(frame: GuiObject, place: () -> ())
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		scheduleFit(place)
	end)
	place()
end

-- A softly rounded plain rectangle with one thin navy edge (principle 8): a status pill, a section strip, the count on a strip.
local function plainPlate(parent: Instance, name: string, color: Color3, zIndex: number): Frame
	local frame = Builder.frame({ parent = parent, name = name, color = color, zIndex = zIndex })
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(Theme.Block.Band.PillCorner, 0)
	corner.Parent = frame
	Builder.stroke(frame, Theme.Stroke.Text, if Builder.consoleOn() then Theme.Console.Plum else Theme.Colors.Outline)
	return frame
end

-- The panel header band (section 2): a full-width block plate inside the panel's ink in the screen's colour, `Panels.Shell.BandHeight`
-- of the panel tall: the screen's pixel icon on a flat block, the title (white outlined Label text, never wrapped), the status pills
-- at the right (setPills; pill 1 plain, pill 2 the accent; the last drop first when they do not fit) and the red X overlapping the
-- band's right end. It also leans the panel's cream body toward the band's colour (Shell.BodyTint) and remembers the colour on the
-- panel for the section strips. Colour, icon, title and the pills' templates are the row `Panels.Headers[spec.panelId]`.
-- setPills({ { 34, 160 }, { 2, 4 } }) passes each pill's values (formatted by the row's template); an entry may carry `warn = true`
-- (a red face) or `onTap` (the pill is a button with the 44 px hit area), and a missing entry hides its pill.
function Builder.panelHeader(panel: Frame, spec: HeaderSpec, onClose: () -> ()): PanelHeader
	local row = Panels.Headers[spec.panelId] or Panels.Headers.Settings
	local shell = Panels.Shell
	local metrics = Theme.Block.Band
	local color = namedColor(row.color)
	local accent = namedColor(shell.Accent[row.color] or "Featured")
	if Builder.consoleOn() and near(accent, Theme.Colors.Select) then
		accent = Theme.Console.PlumSoft -- a bright blue info pill becomes the soft plum
	end
	local grid = blockGrid(panel)
	local inner: BlockMath.Rect = if grid then BlockMath.Inner(grid) else { x = 0, y = 0, w = 1, h = 1 }
	local fitted = spec.panelAspect <= 0
	local bandHeight = shell.BandHeight
	panel:SetAttribute("BandColor", color)
	local console = Builder.consoleOn()
	if console then
		Builder.setBlockColor(panel, Theme.Console.Cream) -- the console panel stays cream; the screen's colour lives in the icon tile and strips
	else
		Builder.setBlockColor(panel, Builder.tint(Theme.Colors.Panel, color, shell.BodyTint))
	end

	local z = Builder.blockTop(panel)
	local band = Builder.blockPlate({
		parent = panel,
		name = "Header",
		color = if console then Theme.Console.CreamShade else color,
		aspect = if fitted then nil else inner.w * spec.panelAspect / bandHeight,
		rows = Theme.Block.MinRows,
		position = UDim2.fromScale(inner.x, inner.y),
		size = UDim2.fromScale(inner.w, bandHeight),
		zIndex = z,
	})
	local top = Builder.blockTop(band)

	-- The icon: a flat block a share of the band tall, the pixel icon inside it.
	local iconBlock = Builder.blockPlate({
		parent = band,
		name = "IconBlock",
		color = if console then color else Builder.darker(color, 0.2),
		aspect = 1,
		rows = ICON_ROWS,
		cells = false,
		anchor = Vector2.new(0, 0.5),
		position = UDim2.fromScale(0, 0.5),
		size = UDim2.fromScale(0.1, metrics.Icon),
		zIndex = top,
	})
	local artKey = if Builder.consoleOn() then (Skin.Menu.Art :: { [string]: string })[spec.panelId] else nil
	if artKey and Art.Has(artKey) then
		-- Round 19B: the illustrated picture in place of the pixel icon (the Ship's rocket, the Aliens' face...)
		local picture = Art.label(iconBlock, artKey, UDim2.fromScale(Skin.Menu.ArtFill, Skin.Menu.ArtFill), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
		picture.ZIndex = Builder.blockTop(iconBlock)
	else
	Builder.pixelIcon({
		parent = iconBlock,
		name = "Icon",
		key = row.icon,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.74, 0.74),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(iconBlock),
	})
	end

	local title = Builder.label({
		parent = band,
		name = "Title",
		text = Builder.text(row.title),
		color = if console then Theme.Console.Plum else nil, -- plum on the cream band, no outline
		stroke = if console then 0 else nil,
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(0.15, 0.5),
		size = UDim2.fromScale(0.5, metrics.TitleStep),
		anchor = Vector2.new(0, 0.5),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = top,
	})
	title.TextWrapped = false

	-- The X: a square block button, `Close` of the band tall, its right end hanging `CloseOverlap` of its width past the band's (never
	-- past the panel), vertically centred on the band.
	local closeH = metrics.Close * bandHeight
	local bandRight = inner.x + inner.w
	local closeW = if fitted then closeH * FITTED_CLOSE_BOX else closeH / spec.panelAspect -- a fitted band gives the X a wide box; its aspect squares it
	local closeRight = if fitted then shell.EdgeRight else math.min(1, bandRight + metrics.CloseOverlap * closeW)
	local close = Builder.blockClose(
		panel,
		spec.panelHeight,
		onClose,
		UDim2.fromScale(closeRight, inner.y + (bandHeight - closeH) / 2),
		Vector2.new(closeW, closeH),
		z + 1
	)

	-- The pills: built once for the row's templates, filled and placed by setPills.
	type Pill = { frame: Frame, label: TextLabel, hit: TextButton, tap: (() -> ())?, text: string, shown: boolean, keep: boolean? }
	local pills: { Pill } = {}
	for index = 1, #row.pills do
		local frame = plainPlate(band, "Pill" .. index, if index == 1 then (if console then Theme.Console.Plum else Theme.Block.Trough) else accent, top)
		frame.Visible = false
		local label = Builder.label({
			parent = frame,
			name = "Text",
			text = "",
			textSize = Theme.TextSize.Body,
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(0.9, 0.84),
			anchor = Vector2.new(0.5, 0.5),
			stroke = if Builder.console19C() then 0 else nil, -- 19C: light type on the dark pill needs no heavy outline
			zIndex = top + 1,
		})
		label.TextWrapped = false
		local hit = Instance.new("TextButton")
		hit.Name = "Hit"
		hit.Text = ""
		hit.AutoButtonColor = false
		hit.BackgroundTransparency = 1
		hit.BorderSizePixel = 0
		hit.AnchorPoint = Vector2.new(0.5, 0.5)
		hit.Position = UDim2.fromScale(0.5, 0.5)
		hit.Size = UDim2.fromScale(1, 1)
		hit.ZIndex = top + 3
		hit.Visible = false
		local floor = Instance.new("UISizeConstraint")
		floor.MinSize = Vector2.new(Theme.TapMin, Theme.TapMin)
		floor.Parent = hit
		hit.Parent = frame
		local pill: Pill = { frame = frame, label = label, hit = hit, tap = nil, text = "", shown = false }
		hit.Activated:Connect(function()
			local tap = pill.tap
			if tap then
				Builder.playSound(Sounds.Click)
				tap()
			end
		end)
		pills[index] = pill
	end

	-- Places the icon, the title and the pills from the band's own px size (its UIScale taken out, so the open tween does not move
	-- a pill in and out). Pills drop from the last when the title and they do not fit (PanelHeaderMath.Fit); the title never wraps.
	local function place()
		local size = band.AbsoluteSize
		local scale = 1
		local uiScale = panel:FindFirstChildOfClass("UIScale")
		if uiScale and uiScale.Scale > 0 then
			scale = uiScale.Scale
		end
		local bandW, bandH = size.X / scale, size.Y / scale
		if bandW <= 0 or bandH <= 0 then
			local camera = workspace.CurrentCamera
			local screen = if camera then camera.ViewportSize else Vector2.new(1154, 663)
			bandH = bandHeight * spec.panelHeight * screen.Y
			bandW = if fitted then inner.w * screen.X else inner.w * spec.panelAspect * spec.panelHeight * screen.Y
		end
		local panelW = bandW / inner.w
		local pad = metrics.Pad * panelW
		local left = if fitted then shell.TakeoverLeft * panelW else pad -- a takeover keeps clear of Roblox's own buttons at the top left
		local iconPx = metrics.Icon * bandH
		iconBlock.Size = UDim2.fromScale(iconPx / bandW, metrics.Icon)
		iconBlock.Position = UDim2.fromScale(left / bandW, 0.5)
		local titleX = left + iconPx + metrics.TitleGap * panelW
		local closeLeft = closeRight * panelW - metrics.Close * bandH -- the X is a square of Close of the band's height
		local hang = math.max(0, bandRight * panelW - closeLeft) -- how much of the band's right end the X covers
		local pillsRight = bandW - hang - metrics.PillGap * panelW
		local pillH = metrics.Pill * bandH
		local pillText = math.clamp(0.7 * pillH, Theme.TextSize.Min, Builder.textPx(Theme.TextSize.Body))
		local titleText = math.clamp(0.6 * bandH, Theme.TextSize.Min, Builder.textPx(Theme.TextSize.Label))
		local titlePx = measureText(title.Text, titleText)
		local wanted: { number } = {}
		local indexes: { number } = {}
		for index, pill in ipairs(pills) do
			if pill.shown then
				table.insert(indexes, index)
				table.insert(wanted, PanelHeaderMath.PillWidth(measureText(pill.text, pillText), pillH, metrics.PillPad))
			end
		end
		local gap = metrics.PillGap * panelW
		local fits = PanelHeaderMath.Fit(pillsRight - titleX, titlePx, wanted, gap)
		local right = pillsRight
		-- a pill marked `keep` (the Codex's earned habitat stamp) is never the one dropped: the pills before it give way instead
		local hidden: { [number]: boolean } = {}
		for slot = 1, #indexes do
			hidden[slot] = slot > fits
		end
		for slot = 1, #indexes do
			if pills[indexes[slot]].keep == true and hidden[slot] then
				local drop = slot - 1
				while drop >= 1 and (hidden[slot] == true) do
					if pills[indexes[drop]].keep ~= true and not hidden[drop] then
						hidden[drop] = true
					end
					local list: { number } = {}
					for other = 1, #indexes do
						if not hidden[other] or other == slot then
							table.insert(list, wanted[other])
						end
					end
					if PanelHeaderMath.Fit(pillsRight - titleX, titlePx, list, gap) >= #list then
						hidden[slot] = false
					end
					drop -= 1
				end
			end
		end
		for slot = #indexes, 1, -1 do
			local pill = pills[indexes[slot]]
			if hidden[slot] then
				pill.frame.Visible = false
				continue
			end
			local width = wanted[slot]
			pill.frame.Visible = true
			pill.frame.AnchorPoint = Vector2.new(1, 0.5)
			pill.frame.Position = UDim2.fromScale(right / bandW, 0.5)
			pill.frame.Size = UDim2.fromScale(width / bandW, metrics.Pill)
			pill.label.Size = UDim2.fromScale(1 - metrics.PillPad * pillH / width, 0.84)
			pill.label.TextSize = pillText
			right -= width + gap
		end
		for _, pill in ipairs(pills) do
			if not pill.shown then
				pill.frame.Visible = false
			end
		end
		-- TextWrapped = false switches TextScaled off (the engine couples the two), so a one-line label draws at its TextSize: set it
		-- to the size the widths above were measured at. Without this the title and the pills stood at the 14 px default on every
		-- screen size (seen on iPad, 2026-12-14: a 66 px band with a 14 px title).
		title.TextSize = titleText
		title.Position = UDim2.fromScale(titleX / bandW, 0.5)
		title.Size = UDim2.fromScale(math.max(0.1, (right - titleX) / bandW), metrics.TitleStep)
	end
	onResize(band, place)

	local function setPills(values: { { any } })
		for index, pill in ipairs(pills) do
			local entry = values[index]
			if entry == nil then
				pill.shown = false
				pill.tap = nil
				continue
			end
			local fields = entry :: any
			local text = PanelHeaderMath.Format(Builder.text(row.pills[index]), entry)
			pill.shown = true
			pill.keep = fields.keep == true
			pill.text = text
			pill.label.Text = text
			pill.frame.BackgroundColor3 = if fields.warn == true then Theme.Colors.Close elseif index == 1 then (if console then Theme.Console.Plum else Theme.Block.Trough) else accent
			local tap = fields.onTap
			pill.tap = if type(tap) == "function" then tap :: () -> () else nil
			pill.hit.Visible = pill.tap ~= nil
		end
		scheduleFit(place)
	end

	return { band = band, title = title, setPills = setPills, close = close }
end

-- A section strip (section 2): a plain flat plate, full width, in the band's colour a step darker, the label in outlined caps at the
-- left and an optional count pill ("7 / 7 owned", "Rare 3 / 4") at the right. It replaces the centred "- FEATURED -" headings. The
-- caller sets Position (or LayoutOrder) and, in a list, Size; the default is the full width at `Panels.Strip.Height` of the body.
-- The band's colour is read from the panel it sits in (panelHeader), or `color` when given.
function Builder.sectionStrip(body: Instance, text: string, count: string?, color: Color3?): Frame
	local strip = Panels.Strip
	local console = Builder.consoleOn()
	local face = if console
		then Builder.tint(Theme.Console.CreamShade, color or bandColorOf(body), Skin.Strip.TintToward)
		else Builder.darker(color or bandColorOf(body), strip.Darken)
	local frame = plainPlate(body, "Strip_" .. text, face, 2)
	frame.Size = UDim2.fromScale(1, strip.Height)
	local label = Builder.label({
		parent = frame,
		name = "Label",
		text = string.upper(Builder.text(text)),
		color = if console then Theme.Console.Plum else nil,
		stroke = if console then 0 else nil,
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(strip.Pad, 0.5),
		size = UDim2.fromScale(0.6, 0.84),
		anchor = Vector2.new(0, 0.5),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = 4,
	})
	label.TextWrapped = false
	-- One line means no TextScaled (see panelHeader's place): the size comes from the strip's height.
	onResize(frame, function()
		local h = frame.AbsoluteSize.Y
		if h > 0 then
			label.TextSize = math.clamp(strip.LabelText * h, Theme.TextSize.Min, Builder.textPx(Theme.TextSize.Body))
		end
	end)
	if count and count ~= "" then
		local pill = plainPlate(frame, "Count", if console then Theme.Console.Plum else Theme.Block.Trough, 4)
		pill.AnchorPoint = Vector2.new(1, 0.5)
		local countLabel = Builder.label({
			parent = pill,
			name = "Text",
			text = count,
			textSize = Theme.TextSize.Body,
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(0.9, 0.84),
			anchor = Vector2.new(0.5, 0.5),
			zIndex = 5,
		})
		countLabel.TextWrapped = false
		onResize(frame, function()
			local size = frame.AbsoluteSize
			if size.X <= 0 or size.Y <= 0 then
				pill.Position = UDim2.fromScale(1 - strip.Pad, 0.5)
				pill.Size = UDim2.fromScale(0.25, strip.CountHeight)
				return
			end
			local pillH = strip.CountHeight * size.Y
			local countText = math.clamp(0.7 * pillH, Theme.TextSize.Min, Builder.textPx(Theme.TextSize.Body))
			countLabel.TextSize = countText
			local textPx = measureText(count, countText)
			local width = PanelHeaderMath.PillWidth(textPx, pillH, strip.CountPad)
			pill.Position = UDim2.fromScale(1 - strip.Pad, 0.5)
			pill.Size = UDim2.fromScale(width / size.X, strip.CountHeight)
		end)
	end
	return frame
end

-- A tile's state stamp (section 2 "Tile states"): a flat block chip across the card's bottom edge, `Panels.StampHeight` of its height,
-- 14 px caps, the word with its pixel icon, one at a time (a new kind replaces the old one; nil or an unknown kind clears it).
-- Returns the chip, or nil when there is none. `kind` is a key of data/Panels.Stamps.
function Builder.stamp(card: Frame, kind: string?): Frame?
	local old = card:FindFirstChild("Stamp")
	if old then
		old:Destroy()
	end
	local row = if kind then Panels.Stamps[kind] else nil
	if not row then
		return nil
	end
	local grid = blockGrid(card)
	local inkX = if grid then grid.inkX else 0
	local inkY = if grid then grid.inkY else 0
	local chip = Builder.blockPlate({
		parent = card,
		name = "Stamp",
		color = namedColor(row.color),
		cells = false,
		anchor = Vector2.new(0.5, 1),
		position = UDim2.fromScale(0.5, 1 - inkY),
		size = UDim2.fromScale(1 - 2 * (inkX + Panels.StampInset), Panels.StampHeight),
		zIndex = Builder.blockTop(card) + 2,
	})
	local top = Builder.blockTop(chip)
	local textLeft = 0.06
	if row.icon ~= "" then
		local icon = Builder.pixelIcon({
			parent = chip,
			name = "Icon",
			key = row.icon,
			position = UDim2.fromScale(0.05, 0.5),
			size = UDim2.fromScale(0.25, 0.8),
			anchor = Vector2.new(0, 0.5),
			zIndex = top,
		})
		if icon then
			textLeft = 0.3
		end
	end
	local label = Builder.label({
		parent = chip,
		name = "Text",
		text = Builder.text(row.word),
		textSize = Theme.TextSize.Min,
		position = UDim2.fromScale(textLeft, 0.5),
		size = UDim2.fromScale(0.96 - textLeft, 0.84),
		anchor = Vector2.new(0, 0.5),
		zIndex = top,
	})
	label.TextWrapped = false
	return chip
end

local STUD_NAME = "Stud"
local STUD_HOOKED = "TierHooked"
local TIER_BASE = "TierBase"

-- Puts each stud of a card on its corner notch (a cell wide and tall, from the card's current grid).
local function placeStuds(card: Frame)
	local grid = blockGrid(card)
	if not grid then
		return
	end
	for _, stud in ipairs(card:GetChildren()) do
		if stud.Name == STUD_NAME and stud:IsA("Frame") then
			local corner = stud:GetAttribute("Corner")
			local right = corner == "TopRight" or corner == "BottomRight"
			local bottom = corner == "BottomLeft" or corner == "BottomRight"
			stud.Position = UDim2.fromScale(if right then 1 - grid.cellX else 0, if bottom then 1 - grid.cellY else 0)
			stud.Size = UDim2.fromScale(grid.cellX, grid.cellY)
		end
	end
end

-- The tier ladder on a block card (section 2 "Tier frames"): the ink is the tier colour already; this adds the studs (a flat cell
-- in the tier colour a step lighter filling a corner notch, none for Common and Uncommon, one Rare, two Epic, four from Legendary)
-- and the face tint (Legendary 0.12, Cosmic and Secret 0.18). Calling it again re-dresses the card (a recycled tile). A fitted card
-- keeps its studs on its notches when its cells redraw.
function Builder.tierFrame(card: Frame, tier: string)
	local row = Panels.TierFrames[tier] or Panels.TierFrames.Common
	local tierColor = Builder.tierColor(tier)
	for _, child in ipairs(card:GetChildren()) do
		if child.Name == STUD_NAME then
			child:Destroy()
		end
	end
	local base: Color3 = Theme.Colors.White
	local saved = card:GetAttribute(TIER_BASE)
	if typeof(saved) == "Color3" then
		base = saved
	else
		local now = card:GetAttribute(BLOCK_COLOR)
		if typeof(now) == "Color3" then
			base = now
		end
		card:SetAttribute(TIER_BASE, base)
	end
	Builder.setBlockColor(card, if row.tint > 0 then Builder.tint(base, tierColor, row.tint) else base)
	local studColor = Builder.lighter(tierColor, Panels.StudLighten)
	for index = 1, if Builder.consoleOn() then 0 else math.min(row.studs, #Panels.StudOrder) do -- the console corners are round: no corner studs, the rarity ring carries the tier
		local stud = Instance.new("Frame")
		stud.Name = STUD_NAME
		stud.Active = false
		stud.BorderSizePixel = 0
		stud.BackgroundColor3 = studColor
		stud.ZIndex = card.ZIndex + Theme.Block.Layer.Cells
		stud:SetAttribute("Corner", Panels.StudOrder[index])
		stud.Parent = card
	end
	placeStuds(card)
	if card:GetAttribute(STUD_HOOKED) ~= true then
		card:SetAttribute(STUD_HOOKED, true)
		onRedraw(card, function()
			placeStuds(card)
		end)
	end
end

-- A one-line input in the theme's look: panel-coloured box with a navy ink, Fredoka text with the
-- no text stroke (navy on cream), left-aligned inside a scale padding. The text is kept when it gains focus (typing
-- edits it); the caller reads .Text and listens to FocusLost for Enter.
-- In block cells (the Settings change): the box sits in a fitted flat block plate in the panel cream with the navy ink (the
-- plate takes the position, size and anchor; the box fills its face, clear, so it is the plate that shows). The box's Parent is
-- that plate; a caller reads .Text and FocusLost as before.
function Builder.textBox(props: TextBoxProps): TextBox
	local holder = Builder.blockPlate({
		parent = props.parent,
		name = (props.name or "TextBox") .. "Plate",
		color = if Builder.consoleOn() then Theme.Console.CreamLight else Theme.Colors.Panel, -- the console input well: the lightest cream
		rows = Theme.Block.MinRows,
		cells = false,
		position = props.position,
		size = props.size,
		anchor = props.anchor,
		zIndex = props.zIndex,
	})
	local box = Instance.new("TextBox")
	box.Name = props.name or "TextBox"
	box.Position, box.Size = Builder.blockInner(holder)
	box.BorderSizePixel = 0
	box.BackgroundTransparency = 1
	box.ZIndex = Builder.blockTop(holder)
	box.FontFace = Font.fromEnum(Theme.Font)
	box.Text = ""
	box.PlaceholderText = props.placeholder
	box.PlaceholderColor3 = if Builder.consoleOn() then Theme.Console.PlumSoft else Theme.Rarity.Common
	box.TextColor3 = if Builder.consoleOn() then Theme.Console.Ink else Theme.Colors.Outline -- navy on the cream panel, no text stroke: an input field, not a title
	box.TextScaled = true
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.ClearTextOnFocus = false
	box.MultiLine = false
	box.ClipsDescendants = true
	local sizes = Instance.new("UITextSizeConstraint")
	sizes.MinTextSize = Theme.TextSize.Min
	Builder.setTextCap(sizes, math.max(Theme.TextSize.Min, props.textSize or Theme.TextSize.Body))
	sizes.Parent = box
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0.05, 0)
	padding.PaddingRight = UDim.new(0.05, 0) -- no top or bottom padding: the plate's ink is the margin, and the 14 px floor fits
	padding.Parent = box
	box.Parent = holder
	return box
end

-- Sounds -----------------------------------------------------------------

local soundCache: { [string]: Sound } = {}
local uiGroup: SoundGroup? = nil

-- The SoundGroup every UI cue plays through, at Sounds.Volume.UI (the Ambience module owns its own).
local function soundGroup(): SoundGroup
	local existing = uiGroup
	if existing then
		return existing
	end
	local created = Instance.new("SoundGroup")
	created.Name = "UI"
	created.Volume = Sounds.Volume.UI
	created.Parent = SoundService
	uiGroup = created
	return created
end

-- Concurrency per asset id (data/Sounds.Limits, keyed there by sound key): live copies and the time of the last start.
local soundLimits: { [string]: { MaxInstances: number, MinGap: number } } = {}
local soundActive: { [string]: number } = {}
local soundLastStart: { [string]: number } = {}
local soundLimitsBuilt = false

local function limitFor(id: string): { MaxInstances: number, MinGap: number }
	if not soundLimitsBuilt then
		soundLimitsBuilt = true
		for key, limit in Sounds.Limits.Overrides do
			local value = (Sounds :: any)[key]
			if type(value) == "string" then
				soundLimits[value] = limit
			end
		end
	end
	return soundLimits[id] or Sounds.Limits.Default
end

-- Plays a UI sound by asset id. Placeholder ids (rbxassetid://0) are skipped silently. A repeat that breaks the id's
-- limit (too many copies still sounding, or too soon after the last start) is dropped, so a cue never stacks.
-- playSoundShaped is the same with a PlaybackSpeed and a volume factor (1 = the default level) for the sound cues
-- (World/SoundCues, data/SoundCues): the copy still plays through the UI group, so the player's Sounds level and mute apply.
function Builder.playSoundShaped(id: string, speed: number, volume: number)
	if id == "" or id == EMPTY_SOUND then
		return
	end
	local limit = limitFor(id)
	local now = os.clock()
	if (soundActive[id] or 0) >= limit.MaxInstances or now - (soundLastStart[id] or -math.huge) < limit.MinGap then
		return
	end
	local template = soundCache[id]
	if not template then
		local created = Instance.new("Sound")
		created.Name = "UI"
		created.SoundId = id
		created.SoundGroup = soundGroup()
		soundCache[id] = created
		template = created
	end
	local copy = template:Clone()
	if speed ~= 1 then
		copy.PlaybackSpeed = math.clamp(speed, 0.25, 4)
	end
	if volume ~= 1 then
		copy.Volume = copy.Volume * math.clamp(volume, 0, 2)
	end
	copy.Parent = SoundService
	soundLastStart[id] = now
	soundActive[id] = (soundActive[id] or 0) + 1
	local function done()
		if copy.Parent ~= nil then
			soundActive[id] = math.max(0, (soundActive[id] or 1) - 1)
			copy:Destroy()
		end
	end
	copy.Ended:Once(done)
	task.delay(30, done) -- a sound that never loads
	SoundService:PlayLocalSound(copy)
end

function Builder.playSound(id: string)
	Builder.playSoundShaped(id, 1, 1)
end

-- Whether `id` is an empty placeholder (nothing plays, playSound skips it).
function Builder.isSilent(id: string): boolean
	return id == "" or id == EMPTY_SOUND
end

-- Live 3D one-shots per asset id and the time of the last start (data/Sounds.Limits.Positional).
local positionalActive: { [string]: number } = {}
local positionalLastStart: { [string]: number } = {}

-- Plays a one-shot by asset id as a 3D sound at `host` (a part; it follows the part): full volume within `minDistance` studs,
-- fading out by `maxDistance`. It plays through the same UI group as playSound, so the player's Sounds level applies, and
-- removes itself when it ends (at the latest after `maxSeconds`, for a sound that never loads). Answers whether it started
-- one; a placeholder id plays nothing, and a start that breaks the id's limit (too many copies sounding in the world, or too
-- soon after the last) is dropped.
function Builder.playSoundAt(id: string, host: BasePart, minDistance: number, maxDistance: number, maxSeconds: number): boolean
	if Builder.isSilent(id) then
		return false
	end
	local limit = Sounds.Limits.Positional
	local now = os.clock()
	if (positionalActive[id] or 0) >= limit.MaxInstances or now - (positionalLastStart[id] or -math.huge) < limit.MinGap then
		return false
	end
	positionalLastStart[id] = now
	positionalActive[id] = (positionalActive[id] or 0) + 1
	local sound = Instance.new("Sound")
	sound.Name = "Positional"
	sound.SoundId = id
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = minDistance
	sound.RollOffMaxDistance = maxDistance
	sound.SoundGroup = soundGroup()
	sound.Parent = host
	-- Destroying fires once however the sound goes (it ended, Debris took it, or its host was removed), so the count is exact.
	sound.Destroying:Once(function()
		positionalActive[id] = math.max(0, (positionalActive[id] or 1) - 1)
	end)
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	Debris:AddItem(sound, maxSeconds)
	sound:Play()
	return true
end

-- The player's Sounds level (Prefs applies it): the UI group's volume becomes Sounds.Volume.UI * scale.
function Builder.SetSoundVolume(scale: number)
	soundGroup().Volume = Sounds.Volume.UI * math.max(0, scale)
end

-- Motion -----------------------------------------------------------------

local function scaleOf(target: GuiObject): UIScale
	local existing = target:FindFirstChildOfClass("UIScale")
	if existing then
		return existing
	end
	local scale = Instance.new("UIScale")
	scale.Parent = target
	return scale
end

-- Window open: 0.85 -> 1 with a Back ease (Theme.Tween.Open).
function Builder.open(target: GuiObject)
	local scale = scaleOf(target)
	scale.Scale = 0.85
	target.Visible = true
	TweenService:Create(scale, TweenInfo.new(Theme.Tween.Open, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

-- Window close: 1 -> 0.85 (Theme.Tween.Close), then hidden and onDone.
function Builder.close(target: GuiObject, onDone: (() -> ())?)
	local scale = scaleOf(target)
	local tween = TweenService:Create(scale, TweenInfo.new(Theme.Tween.Close, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.85 })
	tween.Completed:Once(function(state: Enum.PlaybackState)
		if state ~= Enum.PlaybackState.Completed then
			return -- cancelled by a reopen (Builder.open tweens the same scale): the window stays up
		end
		target.Visible = false
		if onDone then
			onDone()
		end
	end)
	tween:Play()
end

-- A quick pop: scale to `peak` and spring back.
function Builder.pop(target: GuiObject, peak: number?)
	local scale = scaleOf(target)
	scale.Scale = peak or 1.3
	TweenService:Create(scale, TweenInfo.new(Theme.Tween.Open, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

-- Prefs.ScreenShake (the ScreenShake setting, off under Reduced Motion), read lazily like reducedMotion below (Prefs requires Builder);
-- true when it cannot be read.
local function shakeAllowed(): boolean
	local module = script.Parent.Parent:FindFirstChild("Prefs")
	if not module or not module:IsA("ModuleScript") then
		return true
	end
	local ok, value = pcall(function(): boolean
		local prefs = require(module) :: any
		return prefs.ScreenShake() == true
	end)
	return not ok or value
end

-- Horizontal shake around the current position, in Scale units. Skipped when the ScreenShake setting is off or Reduced Motion is on.
function Builder.shake(target: GuiObject, amount: number?)
	if not shakeAllowed() then
		return
	end
	local origin = target.Position
	local dx = amount or 0.012
	local step = TweenInfo.new(0.04, Enum.EasingStyle.Linear)
	task.spawn(function()
		for i = 1, 4 do
			local sign = if i % 2 == 0 then 1 else -1
			local tween = TweenService:Create(target, step, { Position = origin + UDim2.fromScale(dx * sign, 0) })
			tween:Play()
			tween.Completed:Wait()
		end
		TweenService:Create(target, step, { Position = origin }):Play()
	end)
end

local SHINE_ANGLE = 20 -- degrees the shine band leans
local SHINE_TALL = 2 -- band height as a multiple of the target's, so the lean never leaves a gap at the top or bottom
local SHINE_OVERSHOOT = 0.5 -- how far past each side (a fraction of the target's width) the band rests, fully hidden
local SHINE_LAYER = 3 -- shine ZIndex above the target's: over the gloss and an icon

-- Reduced Motion (the profile toggle or the system switch). Prefs requires Builder, so Builder reads it
-- lazily at call time instead of requiring it at load (a require cycle); false when it cannot be read.
local function reducedMotion(): boolean
	local module = script.Parent.Parent:FindFirstChild("Prefs")
	if not module or not module:IsA("ModuleScript") then
		return false
	end
	local ok, value = pcall(function(): boolean
		local prefs = require(module) :: any
		return prefs.ReducedMotion() == true
	end)
	return ok and value
end

-- A diagonal white band that sweeps left to right across `target` over Theme.Gloss.ShineSeconds, rests
-- Theme.Gloss.ShineEvery seconds, and repeats, for the one featured button on a screen. The band lives in a
-- "ShineClip" child frame that clips it to the target (and takes the target's corners). Does nothing while
-- Reduced Motion is on (re-read before every sweep). Runs until the target is destroyed or the returned
-- function is called, which also removes the clip.
function Builder.shine(target: GuiObject): () -> ()
	local clip = Instance.new("Frame")
	clip.Name = "ShineClip"
	clip.Active = false
	clip.BackgroundTransparency = 1
	clip.BorderSizePixel = 0
	clip.ClipsDescendants = true
	clip.Position = UDim2.fromScale(0, 0)
	clip.Size = UDim2.fromScale(1, 1)
	clip.ZIndex = target.ZIndex + SHINE_LAYER
	roundLike(clip, matchingRadius(target, nil))
	local block = blockGrid(target)
	if block then
		-- A block plate has no round corner to match: the sweep stays inside its face's wide bar (between the cut corner cells),
		-- under the plate's content layer.
		local wide = BlockMath.Face(block)[1]
		clip.Position = UDim2.fromScale(wide.x, wide.y)
		clip.Size = UDim2.fromScale(wide.w, wide.h)
		clip.ZIndex = target.ZIndex + Theme.Block.Layer.Cells
	end

	local restX = UDim2.fromScale(-SHINE_OVERSHOOT, 0.5)
	local band = Instance.new("Frame")
	band.Name = "Shine"
	band.Active = false
	band.BorderSizePixel = 0
	band.BackgroundColor3 = Theme.Colors.White
	band.BackgroundTransparency = 0 -- the UIGradient carries the transparency (see overlay)
	band.AnchorPoint = Vector2.new(0.5, 0.5)
	band.Position = restX
	band.Size = UDim2.fromScale(Theme.Gloss.ShineWidth, SHINE_TALL)
	band.Rotation = SHINE_ANGLE
	band.ZIndex = clip.ZIndex
	local fade = Instance.new("UIGradient") -- clear at both edges, ShineAlpha in the middle
	fade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, Theme.Gloss.ShineAlpha),
		NumberSequenceKeypoint.new(1, 1),
	})
	fade.Parent = band
	band.Parent = clip
	clip.Parent = target

	local stopped = false
	local sweep: Tween? = nil
	local function stop()
		if stopped then
			return
		end
		stopped = true
		if sweep then
			sweep:Cancel()
		end
		clip:Destroy()
	end
	target.Destroying:Once(stop)

	local info = TweenInfo.new(Theme.Gloss.ShineSeconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	task.spawn(function()
		while not stopped do
			if target:IsDescendantOf(game) and not reducedMotion() then
				band.Position = restX
				local tween = TweenService:Create(band, info, { Position = UDim2.fromScale(1 + SHINE_OVERSHOOT, 0.5) })
				sweep = tween
				tween:Play()
			end
			task.wait(Theme.Gloss.ShineSeconds + Theme.Gloss.ShineEvery)
		end
	end)
	return stop
end

-- Returns a setter that rolls the label's digits from the current value to the new one.
function Builder.rolling(label: TextLabel, format: ((number) -> string)?): (number) -> ()
	local value = Instance.new("NumberValue")
	value.Parent = label
	local fmt = format or Builder.formatNumber
	label.Text = fmt(0)
	value.Changed:Connect(function(v: number)
		label.Text = fmt(v)
	end)
	local info = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	return function(target: number)
		TweenService:Create(value, info, { Value = target }):Play()
	end
end

-- Keeps a full-size tap strip (`tap`, a child sized to its parent) at least Theme.TapMin px tall on a short screen, where a thin HUD
-- plate (the ship bar is 22 px at iPhone SE) is too small to hit. `anchorY` says which edge stays put: 0 grows it downward, 1 upward,
-- 0.5 both ways. The plate's look does not change; only the invisible strip does. Scale only, recomputed when the parent resizes.
-- True when the tap being handled came within Panels.StrayTapSeconds of the tap before it. A panel's dim asks this before it
-- closes: the second tap of a mash on Claim or Pay lands on the dim once the button has moved or gone, and the panel vanished
-- under a child's finger (the live kid, 2026-12-02). A lone, deliberate tap outside the panel still closes it.
local lastTapAt, previousTapAt = -math.huge, -math.huge
local lastTapPlace: { at: Vector2? } = { at = nil }
UserInputService.InputBegan:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		previousTapAt = lastTapAt
		lastTapAt = os.clock()
		lastTapPlace.at = Vector2.new(input.Position.X, input.Position.Y)
	end
end)
-- Round 16, seen in Studio: a tap on plain text inside a panel (a row's status line, a "Paid" chip) reached the dim behind the panel
-- and closed it, although the panel body is Active ("the Ship panel closed by itself", Round 14). The engine hands the dim its
-- Activated anyway, so the dim's own rule also asks where the tap landed: inside the body of an open panel (a ScreenGui with a
-- "Dim" and a "Panel") it is not a tap on the dim. Input positions include the top inset; AbsolutePosition does not unless the
-- ScreenGui ignores the inset.
local function tapInsidePanel(): boolean
	local at = lastTapPlace.at
	local playerGui = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if at == nil or playerGui == nil then
		return false
	end
	local inset = game:GetService("GuiService"):GetGuiInset()
	for _, screen in ipairs(playerGui:GetChildren()) do
		if screen:IsA("ScreenGui") and screen.Enabled and screen:FindFirstChild("Dim") then
			local body = screen:FindFirstChild("Panel")
			if body and body:IsA("GuiObject") and body.Visible then
				local point = if screen.IgnoreGuiInset then at else at - inset
				local from, size = body.AbsolutePosition, body.AbsoluteSize
				if point.X >= from.X and point.X <= from.X + size.X and point.Y >= from.Y and point.Y <= from.Y + size.Y then
					return true
				end
			end
		end
	end
	return false
end
function Builder.strayTap(): boolean
	return lastTapAt - previousTapAt < Panels.StrayTapSeconds or tapInsidePanel()
end

function Builder.growTap(tap: GuiObject, anchorY: number)
	local parent = tap.Parent
	if not parent or not parent:IsA("GuiObject") then
		return
	end
	local holder: GuiObject = parent
	local function fit()
		local h = holder.AbsoluteSize.Y
		local scale = if h > 0 then math.max(1, Theme.TapMin / h) else 1
		tap.AnchorPoint = Vector2.new(0, anchorY)
		tap.Position = UDim2.fromScale(0, anchorY)
		tap.Size = UDim2.fromScale(1, scale)
	end
	holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
end

-- Round 19C: the pieces of the circular spin wheel (UI/GiftsScreen). Corners and strokes live here so a block screen builds none.
-- A true circle: a square frame with a full-round corner, a cream face and a plum round-jointed rim. Children are placed by
-- fractions of the circle's square, so it turns with `Rotation` and keeps its shape at any size.
function Builder.wheelDisc(props: { parent: Instance?, name: string?, color: Color3?, position: UDim2?, size: UDim2?, anchor: Vector2?, zIndex: number?, rimPx: number? }): Frame
	local disc = Builder.frame({
		parent = props.parent,
		name = props.name or "Disc",
		position = props.position,
		size = props.size,
		anchor = props.anchor,
		color = props.color or Theme.Console.Cream,
		aspect = 1,
		zIndex = props.zIndex,
	})
	Builder.corner(disc, Theme.Corner.Pill)
	Builder.stroke(disc, props.rimPx or Skin.Wheel.RimPx, Theme.Console.Plum)
	return disc
end

-- A prize plaque on the wheel: a rounded tint plate with a plum edge, the prize word over its odds in plum with no outline.
-- Returns the plaque and its two labels.
function Builder.wheelPlaque(props: { parent: Instance, name: string, color: Color3, name_text: string, odds_text: string, position: UDim2, rotation: number, zIndex: number, band: Color3? }): (Frame, TextLabel, TextLabel, (boolean) -> (), { Frame })
	local W = Skin.Wheel
	-- One block per prize, turned with its segment: the name chip outermost (wide, the rarity colour as its edge) and the odds chip
	-- inside it. Each chip has its own line, 14 px high at the smallest screen, so neither word is ever dropped for room.
	local block = Builder.frame({
		parent = props.parent,
		name = props.name,
		position = props.position,
		size = UDim2.fromScale(W.PlaqueW, W.PlaqueH),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = props.zIndex,
	})
	block.BackgroundTransparency = 1
	block.Rotation = props.rotation
	local function chip(chipName: string, width: number, edge: Color3, text: string, textColor: Color3): (Frame, TextLabel)
		local frame = Builder.frame({
			parent = block,
			name = chipName,
			size = UDim2.fromScale(width / W.PlaqueW, 0.5),
			anchor = Vector2.new(0.5, 0),
			color = props.color,
			zIndex = props.zIndex,
		})
		Builder.corner(frame, Theme.Corner.Pill)
		Builder.stroke(frame, 2, edge)
		local label = Builder.label({
			parent = frame,
			name = "Text",
			text = text,
			textSize = Theme.TextSize.Min,
			color = textColor,
			stroke = 0,
			size = UDim2.fromScale(0.94, 1),
			position = UDim2.fromScale(0.03, 0),
			zIndex = props.zIndex + 1,
		})
		Builder.consolePlain(label)
		Builder.oneLine(label, false, false)
		label.TextTruncate = Enum.TextTruncate.None -- "12%" runs a pixel past the chip rather than reading "1..."
		label.Size = UDim2.fromScale(1.12, 1)
		label.Position = UDim2.fromScale(-0.06, 0)
		return frame, label
	end
	local nameChip, nameLabel = chip("NameChip", W.PlaqueW, props.band or Theme.Console.Plum, props.name_text, Theme.Console.Plum)
	local oddsChip, oddsLabel = chip("OddsChip", W.OddsW, Theme.Console.Plum, props.odds_text, Theme.Console.Plum)
	local function place(flipped: boolean)
		-- unturned the name is at the block's top (outermost); turned over (a block at the wheel's foot) the name takes the bottom
		-- so it is still outermost
		nameChip.Position = UDim2.fromScale(0.5, if flipped then 1 - W.NameLen / W.PlaqueH else 0)
		nameChip.AnchorPoint = Vector2.new(0.5, 0)
		nameChip.Size = UDim2.fromScale(W.PlaqueW / W.PlaqueW, W.NameLen / W.PlaqueH)
		oddsChip.Position = UDim2.fromScale(0.5, if flipped then 0 else 1 - W.OddsLen / W.PlaqueH)
		oddsChip.AnchorPoint = Vector2.new(0.5, 0)
		oddsChip.Size = UDim2.fromScale(W.OddsW / W.PlaqueW, W.OddsLen / W.PlaqueH)
	end
	place(false)
	return block, nameLabel, oddsLabel, place, { nameChip, oddsChip }
end

-- A radial separator on the wheel: a thin plum bar placed by its centre and turned to its angle.
function Builder.wheelSpoke(parent: Instance, name: string, x: number, y: number, length: number, rotation: number, zIndex: number): Frame
	local spoke = Builder.frame({
		parent = parent,
		name = name,
		position = UDim2.fromScale(x, y),
		size = UDim2.fromScale(Skin.Wheel.SpokeW, length),
		anchor = Vector2.new(0.5, 0.5),
		color = Theme.Console.Plum,
		transparency = 0.35,
		zIndex = zIndex,
	})
	spoke.Rotation = rotation
	return spoke
end

-- The wheel's fixed pointer: an amber diamond with a plum edge, over the rim at the top, pointing down into the wheel.
function Builder.wheelPointer(parent: Instance, zIndex: number): Frame
	local pointer = Builder.frame({
		parent = parent,
		name = "Pointer",
		position = UDim2.fromScale(0.5, Skin.Wheel.Pointer.Y),
		size = UDim2.fromScale(Skin.Wheel.Pointer.Size, Skin.Wheel.Pointer.Size),
		anchor = Vector2.new(0.5, 0.5),
		color = Theme.Console.Lamp,
		aspect = 1,
		zIndex = zIndex,
	})
	local rounded = Instance.new("UICorner")
	rounded.CornerRadius = UDim.new(0.18, 0)
	rounded.Parent = pointer
	Builder.stroke(pointer, Theme.Stroke.Button, Theme.Console.Plum)
	pointer.Rotation = 45
	return pointer
end

-- Round 19C: a cream card with a plum edge and rounded corners (the approved look of a Quests row or a Ship part card). Corners
-- belong here so a block screen never writes its own.
function Builder.consoleCard(props: { parent: Instance, name: string?, position: UDim2?, size: UDim2?, anchor: Vector2?, zIndex: number?, color: Color3?, edgePx: number?, radius: number? }): Frame
	local card = Builder.frame({
		parent = props.parent,
		name = props.name or "Card",
		position = props.position,
		size = props.size,
		anchor = props.anchor,
		color = props.color or Theme.Console.CreamLight,
		zIndex = props.zIndex,
	})
	Builder.corner(card, props.radius or Theme.Corner.Card)
	Builder.stroke(card, props.edgePx or Theme.Stroke.Button, Theme.Console.Plum)
	return card
end

-- Round 19C: the empty state of a list: a cream card with a picture, one plum line and one plum hint saying what to do next.
-- Every part carries its own keyed text (`title`, `hint` are already resolved strings). Returns the card.
function Builder.emptyState(props: { parent: Instance, name: string?, art: string?, title: string, hint: string, position: UDim2?, size: UDim2?, anchor: Vector2?, zIndex: number? }): Frame
	local z = props.zIndex or 1
	local card = Builder.consoleCard({
		parent = props.parent,
		name = props.name or "Empty",
		position = props.position,
		size = props.size,
		anchor = props.anchor,
		zIndex = z,
	})
	if props.art and Art.Has(props.art) then
		Art.label(card, props.art, UDim2.fromScale(0.34, 0.34), UDim2.fromScale(0.5, 0.06), Vector2.new(0.5, 0)).ZIndex = z + 1
	end
	local title = Builder.label({
		parent = card,
		name = "Title",
		text = props.title,
		textSize = Theme.TextSize.Label,
		color = Theme.Console.Plum,
		stroke = 0,
		position = UDim2.fromScale(0.05, 0.42),
		size = UDim2.fromScale(0.9, 0.24),
		zIndex = z + 1,
	})
	local hint = Builder.label({
		parent = card,
		name = "Hint",
		text = props.hint,
		textSize = Theme.TextSize.Body,
		color = Theme.Console.Ink,
		stroke = 0,
		position = UDim2.fromScale(0.07, 0.68),
		size = UDim2.fromScale(0.86, 0.26),
		zIndex = z + 1,
	})
	Builder.consolePlain(title)
	Builder.consolePlain(hint)
	return card
end

-- Round 19C: rarity that reads without colour. A row of plum pips (one for Common up to seven for Secret, the rest of the ladder faint) and,
-- when `word` is true, the tier's word beside them in plum with no outline. The pips are round shapes drawn in Builder (a block screen
-- never writes a UICorner). `size` is the row: the pip group is its left part, the word the rest. Returns the row.
function Builder.rarityPips(props: { parent: Instance, name: string?, tier: string, position: UDim2?, size: UDim2?, anchor: Vector2?, zIndex: number?, word: boolean?, textSize: number?, chip: boolean? }): Frame
	local P = Skin.Pips
	local z = props.zIndex or 1
	local row = Builder.frame({
		parent = props.parent,
		name = props.name or "Rarity",
		position = props.position,
		size = props.size,
		anchor = props.anchor,
		zIndex = z,
	})
	row.BackgroundTransparency = 1
	if props.chip == true then
		-- a small cream pill behind the pips, for a row that stands over a picture
		row.BackgroundColor3 = Theme.Console.CreamLight
		row.BackgroundTransparency = 0.1
		Builder.corner(row, Theme.Corner.Pill)
	end
	local count = (P.ByTier :: { [string]: number })[props.tier] or 1
	local withWord = props.word ~= false
	local group = Builder.frame({
		parent = row,
		name = "Pips",
		position = UDim2.fromScale(0, 0),
		size = UDim2.fromScale(if withWord then P.GroupShare else 1, 1),
		zIndex = z,
	})
	group.BackgroundTransparency = 1
	for slot = 1, P.Slots do
		local cell = Builder.frame({
			parent = group,
			name = "Slot" .. slot,
			position = UDim2.fromScale((slot - 1) / P.Slots, 0),
			size = UDim2.fromScale(1 / P.Slots, 1),
			zIndex = z,
		})
		cell.BackgroundTransparency = 1
		local pip = Builder.frame({
			parent = cell,
			name = "Pip",
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(P.PipShare, P.PipShare),
			anchor = Vector2.new(0.5, 0.5),
			color = Theme.Console.Plum,
			zIndex = z + 1,
		})
		local fit = Instance.new("UIAspectRatioConstraint")
		fit.AspectRatio = 1
		fit.AspectType = Enum.AspectType.FitWithinMaxSize
		fit.Parent = pip
		Builder.corner(pip, Theme.Corner.Pill)
		pip:SetAttribute("Filled", slot <= count)
		if slot > count then
			pip.BackgroundTransparency = P.EmptyTransparency
		end
	end
	if withWord then
		local word = Builder.label({
			parent = row,
			name = "Word",
			text = Builder.text("TIER_" .. props.tier),
			textSize = props.textSize or Theme.TextSize.Body,
			color = Theme.Console.Plum,
			stroke = 0,
			position = UDim2.fromScale(P.GroupShare + P.WordGap, 0),
			size = UDim2.fromScale(1 - P.GroupShare - P.WordGap, 1),
			xAlign = Enum.TextXAlignment.Left,
			zIndex = z + 1,
		})
		Builder.oneLine(word, false, true)
	end
	return row
end

-- Round 19C: floating result words (a miss, Perfect, Good, "It got away!") stand on a cream pill with plum type, a thin plum edge and
-- no text stroke; the colour is only a small band along the pill's foot. Idempotent: the first call dresses `label`, each call sets the
-- band to `accent` and the pill to hug the text (`maxWidth` of the label's parent at most, Scale).
function Builder.resultPill(label: TextLabel, accent: Color3, maxWidth: number?)
	label.BackgroundColor3 = Theme.Console.CreamLight
	label.BackgroundTransparency = 0
	label.TextColor3 = Theme.Console.Plum
	label.TextTransparency = 0
	for _, child in ipairs(label:GetChildren()) do
		if child:IsA("UIStroke") and child.Name ~= "PillEdge" then
			child:Destroy() -- no outline on the word
		end
	end
	if not label:FindFirstChild("PillEdge") then
		Builder.corner(label, Theme.Corner.Pill)
		local edge = Builder.stroke(label, Theme.Stroke.Button, Theme.Console.Plum)
		edge.Name = "PillEdge"
		edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		local band = Builder.frame({
			parent = label,
			name = "Accent",
			position = UDim2.fromScale(0.2, 0.84),
			size = UDim2.fromScale(0.6, 0.1),
			zIndex = label.ZIndex + 1,
		})
		Builder.corner(band, Theme.Corner.Pill)
	end
	local band = label:FindFirstChild("Accent") :: Frame?
	if band then
		band.BackgroundColor3 = accent
	end
	local parent = label.Parent
	local width = if parent and parent:IsA("GuiBase2d") and parent.AbsoluteSize.X > 0 then parent.AbsoluteSize.X else 0
	if width > 0 then
		label.Size = UDim2.new(math.min(maxWidth or 0.6, (label.TextBounds.X + 2 * Theme.TextSize.Label) / width), 0, label.Size.Y.Scale, 0)
	end
end

-- Round 19C: removes the outline from every plum or ink word under `root` (an outline belongs to light type over the world, never to dark type
-- on cream). Called once a screen is built, and again after a refresh that recolours words.
function Builder.stripDarkStrokes(root: Instance)
	if not Builder.console19C() then
		return
	end
	for _, item in ipairs(root:GetDescendants()) do
		if (item:IsA("TextLabel") or item:IsA("TextButton")) and (near(item.TextColor3, Theme.Console.Plum) or near(item.TextColor3, Theme.Console.Ink)) then
			for _, child in ipairs(item:GetChildren()) do
				if child:IsA("UIStroke") and child.Name ~= "PillEdge" then
					child:Destroy()
				end
			end
		end
	end
end

return Builder
