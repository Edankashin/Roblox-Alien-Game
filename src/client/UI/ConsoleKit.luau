--!strict
-- StarterPlayerScripts.Client.UI.ConsoleKit: the Round 18 toy-space-console look as reusable builders (docs/production/ROUND_18_DIRECTIVE.md,
-- Art direction; owner boards A1 + A4, E and F). Cream beveled panels with a plum edge, a mint primary pill, a cream secondary pill, a
-- cream keycap, amber lamps and the gold Scrap token. Colours come only from Theme.Console, numbers from data/ConsoleHud, the font is
-- Theme.Font, sizes are Scale (strokes go through Builder.stroke). Used only behind Flags.Round18; later rounds reuse it for menus.
--
-- API (every builder returns instances you parent content into; none connects game logic):
--   ConsoleKit.panel({ parent, name?, position?, size?, anchor?, aspect?, zIndex?, lamps? }) -> Frame
--       The holder; content goes into it (give children a zIndex of 3 or more). Children: "Lip" (darker lower lip, carries the plum
--       edge), "Face" (cream), "Bevel" (lighter strip along the top), and "Lamp1"/"Lamp2" when `lamps` is true.
--   ConsoleKit.primaryPill(props) / ConsoleKit.secondaryPill(props) -> Pill
--       props = { parent, name?, text, position?, size?, anchor?, zIndex?, key? (keycap glyph), glyph? ("menu": three plum lines),
--                 hit? (adds the 44 px tap floor), onClick? }
--       Pill = { root: Frame, face: Frame, label: TextLabel, button: TextButton, setText(string), setKey(string?),
--                setState("normal" | "disabled" | "selected"), setPressed(boolean) }. A press collapses the lip one step; a gamepad
--       selection (the button is Selectable) shows a Scan-coloured thick edge; disabled fades the pill and ignores clicks.
--   ConsoleKit.keycap(parent, glyph, heightScale, position?, anchor?, zIndex?) -> Frame   (cream rounded square, plum edge and glyph)
--   ConsoleKit.scrapToken(parent, sizeScale, position?, anchor?, zIndex?) -> Frame
--       The Scrap token at HUD size: gold face, orange rim, plum hex bolt hole, two notch marks, a lighter top highlight. `sizeScale` is
--       its height as a share of the parent's height (it keeps a square). Reuse it in shops and prices.
--   ConsoleKit.text(props) -> TextLabel   (plum Fredoka label, no outline; `px` fixes the size, otherwise it scales to its box)
--   ConsoleKit.sproutIcon(parent) -> Frame  (the Verdant tile icon: a soil mound and two leaves; the illustrated "Verdant" picture
--       under Flags.Round19A, drawn by UI/Art)
-- Under Flags.Round19A the scrap token, the Menu glyph and the sprout are illustrated pictures (UI/Art, UI/art/*.luau) and the
-- panels, pills and keycaps gain UIGradient shading from data/ConsoleHud Shade. Signatures are unchanged.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("ConsoleHud"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Builder = require(script.Parent.Builder)
local Art = require(script.Parent.Art)
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags")) :: { [string]: any }
local TweenService = game:GetService("TweenService")

local C = Theme.Console

local ConsoleKit = {}

-- Round 19A: native finish for faces and strips. The frame turns white so a UIGradient's own colours show (a gradient multiplies the
-- background colour). `top`, `mid`, `bottom` are colours made with Color3:Lerp from Theme.Console.
local function polished(): boolean
	return Flags.Round19A == true
end

local function shadeFace(frame: Frame, top: Color3, mid: Color3, bottom: Color3)
	frame.BackgroundColor3 = Theme.Colors.White
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, top),
		ColorSequenceKeypoint.new(Data.Shade.Mid, mid),
		ColorSequenceKeypoint.new(1, bottom),
	})
	gradient.Parent = frame
end

-- A highlight strip that fades out at both ends instead of ending square.
local function softenStrip(strip: Frame)
	local gradient = Instance.new("UIGradient")
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, Data.Shade.SheenEnds),
		NumberSequenceKeypoint.new(0.5, 0.15),
		NumberSequenceKeypoint.new(1, Data.Shade.SheenEnds),
	})
	gradient.Parent = strip
end

export type PillState = "normal" | "disabled" | "selected"
export type Pill = {
	root: Frame,
	face: Frame,
	label: TextLabel,
	button: TextButton,
	setText: (string) -> (),
	setKey: (string?) -> (),
	setState: (PillState) -> (),
	setPressed: (boolean) -> (),
}
export type PillProps = {
	parent: Instance?,
	name: string?,
	text: string,
	position: UDim2?,
	size: UDim2?,
	anchor: Vector2?,
	zIndex: number?,
	key: string?,
	glyph: string?,
	hit: boolean?,
	onClick: (() -> ())?,
}

local function child(parent: Instance, props: Builder.FrameProps): Frame
	local copy = table.clone(props)
	copy.parent = parent
	return Builder.frame(copy)
end

-- A plum label on a console face: no outline. `px` fixes the text size (a plate line measured by its caller); without it the word scales
-- to its box, one line, never under the 14 px floor.
function ConsoleKit.text(props: {
	parent: Instance?,
	name: string?,
	text: string,
	position: UDim2?,
	size: UDim2?,
	anchor: Vector2?,
	color: Color3?,
	xAlign: Enum.TextXAlignment?,
	zIndex: number?,
	px: number?,
	textSize: number?,
}): TextLabel
	local label = Builder.label({
		parent = props.parent,
		name = props.name,
		text = props.text,
		textSize = props.textSize or Theme.TextSize.Label,
		color = props.color or C.Plum,
		position = props.position,
		size = props.size,
		anchor = props.anchor,
		stroke = 0,
		xAlign = props.xAlign,
		zIndex = props.zIndex,
	})
	if props.px then
		local sizes = label:FindFirstChildOfClass("UITextSizeConstraint")
		if sizes then
			sizes:Destroy()
		end
		label.TextScaled = false
		label.TextSize = props.px
		label.TextWrapped = true
		label.TextYAlignment = Enum.TextYAlignment.Center
	else
		Builder.oneLine(label, false)
	end
	return label
end

-- Panel ------------------------------------------------------------------------------

function ConsoleKit.panel(props: {
	parent: Instance?,
	name: string?,
	position: UDim2?,
	size: UDim2?,
	anchor: Vector2?,
	aspect: number?,
	zIndex: number?,
	lamps: boolean?,
}): Frame
	local data = Data.Panel
	local z = props.zIndex or 1
	local holder = Builder.frame({
		parent = props.parent,
		name = props.name or "ConsolePanel",
		position = props.position,
		size = props.size,
		anchor = props.anchor,
		aspect = props.aspect,
		zIndex = z,
	})
	local lip = child(holder, { name = "Lip", color = C.CreamShade, corner = data.Corner, stroke = data.Stroke, strokeColor = C.Plum, zIndex = z })
	local face = child(holder, { name = "Face", size = UDim2.fromScale(1, 1 - data.LipShare), color = C.Cream, corner = data.Corner, zIndex = z + 1 })
	if polished() then
		shadeFace(face, C.Cream:Lerp(C.CreamLight, Data.Shade.PanelTop), C.Cream, C.Cream:Lerp(C.CreamShade, Data.Shade.PanelBottom))
		shadeFace(lip, C.CreamShade, C.CreamShade, C.CreamShade:Lerp(C.Plum, Data.Shade.LipBottom))
	end
	local bevel = child(face, {
		name = "Bevel",
		position = UDim2.fromScale(data.BevelInset, 0.05),
		size = UDim2.fromScale(1 - 2 * data.BevelInset, data.BevelShare),
		color = C.CreamLight,
		corner = Theme.Corner.Pill,
		zIndex = z + 2,
	})
	if polished() then
		softenStrip(bevel)
	end
	if props.lamps then
		for index, x in ipairs({ 0.03, 0.065 }) do
			local lamp = child(holder, {
				name = "Lamp" .. index,
				position = UDim2.fromScale(x, 0.1),
				size = UDim2.fromScale(data.LampSize, data.LampSize),
				aspect = 1,
				color = if index == 1 then C.Lamp else C.LampGlow,
				corner = Theme.Corner.Pill,
				zIndex = z + 3,
			})
			lamp.AnchorPoint = Vector2.new(0.5, 0.5)
		end
	end
	return holder
end

-- Keycap and glyphs ------------------------------------------------------------------

function ConsoleKit.keycap(parent: Instance, glyph: string, heightScale: number, position: UDim2?, anchor: Vector2?, zIndex: number?): Frame
	local z = zIndex or 5
	local cap = Builder.frame({
		parent = parent,
		name = "Keycap",
		position = position or UDim2.fromScale(0.08, 0.5),
		size = UDim2.fromScale(heightScale, heightScale),
		anchor = anchor or Vector2.new(0, 0.5),
		aspect = 1,
		color = C.Cream,
		corner = 8,
		stroke = 2,
		strokeColor = C.Plum,
		zIndex = z,
	})
	child(cap, { name = "Lip", position = UDim2.fromScale(0.1, 0.8), size = UDim2.fromScale(0.8, 0.12), color = C.CreamShade, corner = Theme.Corner.Pill, zIndex = z + 1 })
	if polished() then
		shadeFace(cap, C.Cream:Lerp(C.CreamLight, Data.Shade.KeycapTop), C.Cream, C.Cream:Lerp(C.CreamShade, Data.Shade.KeycapBottom))
	end
	ConsoleKit.text({
		parent = cap,
		name = "Glyph",
		text = glyph,
		position = UDim2.fromScale(0.5, 0.46),
		size = UDim2.fromScale(0.8, 0.62),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = z + 2,
		textSize = Theme.TextSize.Label,
	})
	return cap
end

local function menuGlyph(parent: Instance, zIndex: number): Frame
	if Art.Has("Menu") then
		-- Round 19A: the illustrated three-bar picture, a square centred on the face's middle line, left edge from data.
		local art = Data.Art
		local holder = Builder.frame({
			parent = parent,
			name = "MenuGlyph",
			position = UDim2.fromScale(art.MenuLeft, art.MenuCentreY),
			size = UDim2.fromScale(art.MenuShare, art.MenuShare),
			anchor = Vector2.new(0, 0.5),
			aspect = 1,
			zIndex = zIndex,
		})
		Art.label(holder, "Menu", UDim2.fromScale(1, 1)).ZIndex = zIndex
		return holder
	end
	local holder = Builder.frame({
		parent = parent,
		name = "MenuGlyph",
		position = UDim2.fromScale(0.1, 0.5),
		size = UDim2.fromScale(0.5, 0.5),
		anchor = Vector2.new(0, 0.5),
		aspect = 1,
		zIndex = zIndex,
	})
	local lines = Data.Menu.GlyphLines
	for index = 1, lines do
		child(holder, {
			name = "Line" .. index,
			position = UDim2.fromScale(0, (index - 1) / lines + 0.04),
			size = UDim2.fromScale(1, 0.17),
			color = C.Plum,
			corner = Theme.Corner.Pill,
			zIndex = zIndex,
		})
	end
	return holder
end

-- Pills ------------------------------------------------------------------------------

local function buildPill(props: PillProps, primary: boolean): Pill
	local data = Data.Pill
	local faceColor = if primary then C.Mint else C.Cream
	local lipColor = if primary then C.MintShade else C.CreamShade
	local z = props.zIndex or 1
	local root = Builder.frame({
		parent = props.parent,
		name = props.name or if primary then "PrimaryPill" else "SecondaryPill",
		position = props.position,
		size = props.size,
		anchor = props.anchor,
		zIndex = z,
	})
	local lip = child(root, { name = "Lip", color = lipColor, corner = Theme.Corner.Pill, stroke = data.Stroke, strokeColor = C.Plum, zIndex = z })
	local restSize = UDim2.fromScale(1, 1 - data.LipShare)
	local pressedSize = UDim2.fromScale(1, 1 - data.PressedLipShare)
	local face = child(root, { name = "Face", size = restSize, color = faceColor, corner = Theme.Corner.Pill, stroke = 2, strokeColor = C.Plum, zIndex = z + 1 })
	local sheen = child(face, {
		name = "Highlight",
		position = UDim2.fromScale(0.12, 0.08),
		size = UDim2.fromScale(0.76, 0.16),
		color = if primary then C.MintLight else C.CreamLight,
		corner = Theme.Corner.Pill,
		zIndex = z + 2,
	})
	if polished() then
		local shade = Data.Shade
		local top = if primary then C.MintLight else C.CreamLight
		shadeFace(face, faceColor:Lerp(top, shade.PillTop), faceColor, faceColor:Lerp(lipColor, shade.PillBottom))
		shadeFace(lip, lipColor, lipColor, lipColor:Lerp(C.Plum, shade.LipBottom))
		softenStrip(sheen)
	end
	local label = ConsoleKit.text({
		parent = face,
		name = "Label",
		text = props.text,
		position = UDim2.fromScale(0.58, 0.52),
		size = UDim2.fromScale(0.62, data.TextShare + 0.12),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = z + 4,
		textSize = Theme.TextSize.Title,
	})
	local keycap: Frame? = nil
	local function placeLabel()
		local hasKey = keycap ~= nil
		local hasGlyph = face:FindFirstChild("MenuGlyph") ~= nil
		if hasKey then
			label.Position = UDim2.fromScale(0.6, 0.52)
			label.Size = UDim2.fromScale(0.6, data.TextShare + 0.12)
		elseif hasGlyph then
			label.Position = UDim2.fromScale(0.6, 0.52)
			label.Size = UDim2.fromScale(0.5, data.TextShare + 0.12)
		else
			label.Position = UDim2.fromScale(0.5, 0.52)
			label.Size = UDim2.fromScale(0.84, data.TextShare + 0.12)
		end
	end
	local function setKey(glyph: string?)
		local existing = face:FindFirstChild("Keycap")
		if existing then
			existing:Destroy()
		end
		keycap = nil
		if glyph and glyph ~= "" then
			local cap = ConsoleKit.keycap(face, glyph, data.KeycapShare, UDim2.fromScale(0.07, 0.52), Vector2.new(0, 0.5), z + 4)
			keycap = cap
		end
		placeLabel()
	end
	if props.glyph == "menu" then
		menuGlyph(face, z + 4)
	end
	if props.key then
		setKey(props.key)
	end
	placeLabel()

	local button = Instance.new("TextButton")
	button.Name = "Button"
	button.Text = ""
	button.AutoButtonColor = false
	button.BackgroundTransparency = 1
	button.BorderSizePixel = 0
	button.Size = UDim2.fromScale(1, 1)
	button.ZIndex = z + 8
	button.Selectable = true
	button.Parent = root
	if props.hit then
		Builder.growTap(button, 0.5)
	end

	local state: PillState = "normal"
	local pressed = false
	local selectedStroke: UIStroke? = nil
	local tweenInfo = TweenInfo.new(Theme.Tween.Press, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local function setPressed(on: boolean)
		if state == "disabled" then
			on = false
		end
		pressed = on
		TweenService:Create(face, tweenInfo, { Size = if on then pressedSize else restSize, Position = UDim2.fromScale(0, if on then data.LipShare - data.PressedLipShare else 0) }):Play()
	end
	local function setState(next: PillState)
		state = next
		local faded = next == "disabled"
		for _, object in ipairs(root:GetDescendants()) do
			if object:IsA("Frame") then
				if object.BackgroundTransparency < 1 then
					object:SetAttribute("BaseAlpha", object:GetAttribute("BaseAlpha") or object.BackgroundTransparency)
					object.BackgroundTransparency = if faded then data.DisabledAlpha else (object:GetAttribute("BaseAlpha") :: number)
				end
			elseif object:IsA("TextLabel") then
				object.TextTransparency = if faded then data.DisabledAlpha else 0
			end
		end
		if next == "selected" then
			if not selectedStroke then
				selectedStroke = Builder.stroke(face, data.SelectedStroke, C.Scan)
			end
			(selectedStroke :: UIStroke).Enabled = true
		elseif selectedStroke then
			selectedStroke.Enabled = false
		end
		if faded then
			setPressed(false)
		end
	end
	button.MouseButton1Down:Connect(function()
		setPressed(true)
	end)
	button.MouseButton1Up:Connect(function()
		setPressed(false)
	end)
	button.MouseLeave:Connect(function()
		if pressed then
			setPressed(false)
		end
	end)
	button.SelectionGained:Connect(function()
		if state ~= "disabled" then
			setState("selected")
		end
	end)
	button.SelectionLost:Connect(function()
		if state == "selected" then
			setState("normal")
		end
	end)
	button.Activated:Connect(function()
		if state == "disabled" then
			return
		end
		Builder.playSound(Sounds.Click)
		local onClick = props.onClick
		if onClick then
			onClick()
		end
	end)

	local pill: Pill = {
		root = root,
		face = face,
		label = label,
		button = button,
		setText = function(text: string)
			label.Text = text
		end,
		setKey = setKey,
		setState = setState,
		setPressed = setPressed,
	}
	local _ = lip
	return pill
end

function ConsoleKit.primaryPill(props: PillProps): Pill
	return buildPill(props, true)
end

function ConsoleKit.secondaryPill(props: PillProps): Pill
	return buildPill(props, false)
end

-- The Scrap token -------------------------------------------------------------------

function ConsoleKit.scrapToken(parent: Instance, sizeScale: number, position: UDim2?, anchor: Vector2?, zIndex: number?): Frame
	local data = Data.Token
	local z = zIndex or 5
	if Art.Has("Scrap") then
		-- Round 19A: the illustrated gold hex-nut coin in a square holder; the label is a little larger than the holder because the
		-- picture keeps its own margin, and stays centred on it.
		local holder = Builder.frame({
			parent = parent,
			name = "ScrapToken",
			position = position or UDim2.fromScale(0.08, 0.5),
			size = UDim2.fromScale(sizeScale, sizeScale),
			anchor = anchor or Vector2.new(0, 0.5),
			aspect = 1,
			zIndex = z,
		})
		local grow = Data.Art.TokenGrow
		Art.label(holder, "Scrap", UDim2.fromScale(grow, grow), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = z + 1
		return holder
	end
	local token = Builder.frame({
		parent = parent,
		name = "ScrapToken",
		position = position or UDim2.fromScale(0.08, 0.5),
		size = UDim2.fromScale(sizeScale, sizeScale),
		anchor = anchor or Vector2.new(0, 0.5),
		aspect = 1,
		color = C.LampGlow, -- the orange rim
		corner = Theme.Corner.Pill,
		stroke = 2,
		strokeColor = C.Plum,
		zIndex = z,
	})
	local face = child(token, {
		name = "Face",
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(1 - 2 * data.Rim, 1 - 2 * data.Rim),
		anchor = Vector2.new(0.5, 0.5),
		color = C.Stamp,
		corner = Theme.Corner.Pill,
		zIndex = z + 1,
	})
	child(face, {
		name = "Highlight",
		position = UDim2.fromScale(0.22, 0.1),
		size = UDim2.fromScale(0.56, 0.2),
		color = C.CreamLight,
		transparency = 0.35,
		corner = Theme.Corner.Pill,
		zIndex = z + 2,
	})
	-- the bolt hole: a plum hexagon made of three overlapping bars turned 0, 60 and 120 degrees
	local hole = child(face, {
		name = "BoltHole",
		position = UDim2.fromScale(0.5, 0.52),
		size = UDim2.fromScale(data.Hole / (1 - 2 * data.Rim), data.Hole / (1 - 2 * data.Rim)),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = z + 2,
	})
	for index, rotation in ipairs({ 0, 60, 120 }) do
		local bar = child(hole, {
			name = "Hex" .. index,
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(1, 0.577),
			anchor = Vector2.new(0.5, 0.5),
			color = C.Plum,
			zIndex = z + 3,
		})
		bar.Rotation = rotation
	end
	for index, x in ipairs({ 0.5 - 0.3, 0.5 + 0.3 }) do
		child(face, {
			name = "Notch" .. index,
			position = UDim2.fromScale(x, 0.88),
			size = UDim2.fromScale(data.NotchWidth, data.NotchLength),
			anchor = Vector2.new(0.5, 0.5),
			color = C.StampShade,
			corner = 2,
			zIndex = z + 2,
		})
	end
	return token
end

-- The Verdant tile icon: a brown soil mound and two green leaves, drawn from frames. The leaves take the standard rarity green.
function ConsoleKit.sproutIcon(parent: Instance): Frame
	local holder = Builder.frame({ parent = parent, name = "Sprout", size = UDim2.fromScale(1, 1), zIndex = 4 })
	if Art.Has("Verdant") then
		-- Round 19A: the illustrated sprout in its soil mound, inset evenly on every side.
		local inset = Data.Art.SproutPad
		Art.label(holder, "Verdant", UDim2.fromScale(1 - 2 * inset, 1 - 2 * inset), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = 5
		return holder
	end
	local soil = Builder.darker(C.StampShade) -- a brown from the console palette
	local leaf = Theme.Rarity.Uncommon
	child(holder, { name = "Soil", position = UDim2.fromScale(0.5, 0.86), size = UDim2.fromScale(0.8, 0.24), anchor = Vector2.new(0.5, 0.5), color = soil, corner = Theme.Corner.Pill, stroke = 2, strokeColor = C.Plum, zIndex = 5 })
	child(holder, { name = "Stem", position = UDim2.fromScale(0.5, 0.56), size = UDim2.fromScale(0.09, 0.42), anchor = Vector2.new(0.5, 0.5), color = Theme.Colors.Confirm, zIndex = 5 })
	for index, side in ipairs({ -1, 1 }) do
		local piece = child(holder, {
			name = "Leaf" .. index,
			position = UDim2.fromScale(0.5 + side * 0.2, 0.27),
			size = UDim2.fromScale(0.46, 0.2),
			anchor = Vector2.new(0.5, 0.5),
			color = leaf,
			corner = Theme.Corner.Pill,
			stroke = 2,
			strokeColor = C.Plum,
			zIndex = 6,
		})
		piece.Rotation = -side * 42
	end
	return holder
end

return ConsoleKit
