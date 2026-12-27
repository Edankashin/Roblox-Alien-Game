--!strict
-- StarterPlayerScripts.Client.UI.SettingsScreen: the Settings panel. One row per data/Settings entry,
-- in its order: the label on the left, the control on the right. A "level" key shows one chunky
-- button per level (Off / Low / Mid / High, or the words of the row's `levelKeys`: the HomeLock row reads
-- Only me / Friends / Anyone, three buttons a row) with the active one green and the rest grey; a "toggle"
-- key shows one button that reads On (green) or Off (grey) and flips. Every tap asks the server
-- (SetSetting, one request in flight); the server stores the value and pushes SettingsChanged, State
-- mirrors it and the rows redraw from the mirror. Nothing here decides anything: the buttons show
-- what the server said last, and a refusal is printed. The hint at the bottom is the one place the
-- body font is allowed (a long sentence, UI Playbook). The last row is the promo-code field: a text box
-- and a Redeem button (tap or Enter) that ask the server (RedeemCode, one request in flight); the server
-- decides and pays, the toast names what the code paid or why it did not.
-- The look is block cells (UI Playbook "Block cells" and "Screens after the HUD", Decisions B44): the panel a cream block plate at
-- the panel cell with the header band and close (Builder.panelHeader), each row a fitted edged white block, every control a flat block button
-- (green on, grey off, recoloured in place), the code box a flat block (Builder.textBox). Layout, bindings and keys as before.
-- The clean pass (docs/vault/05-ui-design/Clean-UI-Pass.md, package C): the list has two section headings, "Sound and motion" and
-- "Home" (data/Panels.SettingsSections maps each data/Settings key to one; Shared/PanelQuiet.SettingsItems builds the list, so a
-- setting added to the data shows by itself, under the first heading if nobody mapped it), then the promo-code row.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Net = require(Shared:WaitForChild("Net"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local Codes = require(Shared:WaitForChild("data"):WaitForChild("Codes"))
local Settings = require(Shared:WaitForChild("data"):WaitForChild("Settings"))
local Panels = require(Shared:WaitForChild("data"):WaitForChild("Panels"))
local PanelQuiet = require(Shared:WaitForChild("PanelQuiet"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Builder = require(script.Parent.Builder)
local Toast = require(script.Parent.Toast)
local QuestsScreen = require(script.Parent.QuestsScreen)
local State = require(script.Parent.Parent.State)

local SettingsScreen = {}

-- One row: its definition, the level buttons by level (level rows) or the single toggle button.
type Row = { def: Settings.SettingDef, levelButtons: { Frame }, toggle: Frame? }

-- Panel layout, as fractions of the panel. The header band (Builder.panelHeader, UI richness pass) fills the top 0.149 of it, so
-- the rows start under it; the hint takes the bottom (one line at the 14 px floor). The rows frame
-- shares its height between the settings, the promo-code row and the two headings (eight rows and two headings once the
-- Announcements row is in): a row is 23 px and a button 20 px at iPhone SE height, a heading 16 px. tests/PanelQuiet.spec.luau
-- ("Settings list") checks that a button's text box, inside its ink and padding, keeps the 14 px floor there, with and without it.
local PANEL_W = 0.64
local PANEL_H = Panels.Shell.Height
local ROWS_Y = 0.16
local ROWS_H = 0.772 -- ends at the top of the panel's bottom lip (0.825 put the hint on the lip, cut by the frame at 1080p, 2026-12-14); the scrolling list, the footer hint its last item; PanelQuiet.SettingsPlan keeps each row at Panels.SettingsMinRowPx
local ROW_GAP = Panels.SettingsGap -- of the rows frame, between two items
local LABEL_X = 0.03 -- of a row
local LABEL_W = 0.35
local CONTROLS_X = 0.39
local CONTROLS_W = 0.59
local CONTROL_H = 0.86 -- of a row: inside the card's face (a six-row card's ink is 0.12 of it, both edges together)
local LEVEL_GAP = 0.03 -- of the controls frame, between level buttons; three buttons are 0.31 of the frame each, about 67 px at iPhone SE size, enough for "Friends" at the minimum text size
local TOGGLE_W = 0.4 -- of the controls frame
local CODE_BOX_W = 0.62 -- of the controls frame: the text box; the Redeem button takes the rest after the gap
local CODE_GAP = 0.03

local PANEL_ASPECT = 1.3
-- A card and a control button are flat blocks of six rows, not three: the ink and the one-cell lip are a share of the rows, so
-- six rows give the text more of a 20 px button (at three rows its text box was 9.5 px at iPhone SE, under the 14 px floor; at
-- six it is 14.1). The cells are small (2.6 px on a button at SE), which a flat block can take: it has no grout to blur.
local CARD_ROWS = 6
local CONTROL_ROWS = 6

local ACTIVE = if Builder.console19C() then Theme.Console.Mint else Theme.Colors.Confirm -- 19C: the mint role, not a brighter green
local INACTIVE = Theme.Rarity.Common

local gui: ScreenGui? = nil
local panel: Frame? = nil
local rows: { Row } = {}
local open = false
local pending = false -- one SetSetting in flight at a time
local redeeming = false -- one RedeemCode in flight at a time
local codeBox: TextBox? = nil
local scroller: ScrollingFrame? = nil
local listItems: { { frame: GuiObject, heading: boolean } } = {} -- the list's items in order: a row (full height) or a heading / the hint
local listLayout: UIListLayout? = nil

-- Helpers ----------------------------------------------------------------

-- Recolours a block button in place (its face and lip), keeping its text.
local function recolorButton(container: Frame, color: Color3)
	Builder.recolorBlockButton(container, color)
end

local function faceOf(container: Frame): TextButton?
	local face = container:FindFirstChild("Face")
	return if face and face:IsA("TextButton") then face else nil
end

-- The value the server holds for `def` (the mirror), or the data default while nothing has arrived.
local function currentValue(def: Settings.SettingDef): number
	local value = State.GetSettings()[def.key]
	return if type(value) == "number" then value else def.default
end

-- Refresh ----------------------------------------------------------------

local function refreshRow(row: Row)
	local value = currentValue(row.def)
	for index, button in ipairs(row.levelButtons) do
		recolorButton(button, if index - 1 == value then ACTIVE else INACTIVE)
		if Builder.consoleOn() then
			Builder.setButtonMark(button, if index - 1 == value then "Check" else nil) -- the chosen level reads without colour
		end
	end
	local toggle = row.toggle
	if toggle then
		local on = value == 1
		recolorButton(toggle, if on then ACTIVE else INACTIVE)
		local face = faceOf(toggle)
		if face then
			face.Text = if on then Strings.SETTINGS_ON else Strings.SETTINGS_OFF
		end
	end
end

local function refresh()
	if not open then
		return
	end
	for _, row in ipairs(rows) do
		refreshRow(row)
	end
end

-- Server calls -------------------------------------------------------------

-- Asks the server to store `value` for `key`. Runs in its own thread: callers are taps. On ok nothing
-- else happens here: the SettingsChanged push updates State and the rows redraw from it.
local function send(key: string, value: number)
	if pending then
		return
	end
	pending = true
	task.spawn(function()
		local ok, reason = Net.func("SetSetting"):InvokeServer(key, value)
		pending = false
		if ok ~= true then
			print(("[%s] SetSetting refused: %s"):format(Config.WorkingTitle, tostring(reason)))
			refresh()
		end
	end)
end

-- The code as the server reads it: spaces dropped, upper case (Services/Codes does the same before its lookup).
local function normalizedCode(text: string): string
	return string.upper((string.gsub(text, "%s+", "")))
end

-- Sends the box text to the server. Runs in its own thread: callers are taps and Enter. The server has
-- already granted on ok; the toast names the rewards from the shared data table, and the box is emptied.
local function redeem()
	local box = codeBox
	if redeeming or not box then
		return
	end
	local typed = box.Text
	redeeming = true
	task.spawn(function()
		local ok, reason = Net.func("RedeemCode"):InvokeServer(typed)
		redeeming = false
		if ok == true then
			local def = Codes.Codes[normalizedCode(typed)]
			local summary = if def then QuestsScreen.RewardsText(def.rewards) else ""
			Toast.Show(Strings.TOAST_CODE_OK:format(summary), Theme.Colors.Confirm)
			if box.Text == typed then
				box.Text = ""
			end
		elseif reason == "Unknown" or reason == "TooLong" then
			Toast.Show(Strings.TOAST_CODE_UNKNOWN, Theme.Colors.Select)
		elseif reason == "Used" then
			Toast.Show(Strings.TOAST_CODE_USED, Theme.Colors.Select)
		elseif reason == "Expired" then
			Toast.Show(Strings.TOAST_CODE_EXPIRED, Theme.Colors.Select)
		else
			print(("[%s] RedeemCode refused: %s"):format(Config.WorkingTitle, tostring(reason)))
		end
	end)
end

-- Rows -------------------------------------------------------------------

-- One chunky button per level, laid out right to left inside the controls frame.
local function buildLevelControls(controls: Frame, row: Row)
	local def = row.def
	local levels = def.levels
	local count = if levels then #levels else 0
	if count == 0 then
		return
	end
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(LEVEL_GAP, 0)
	layout.Parent = controls
	local width = (1 - LEVEL_GAP * (count - 1)) / count
	for index = 1, count do
		local level = index - 1
		local button = Builder.blockButton({
			parent = controls,
			name = "Level" .. level,
			text = if def.levelKeys then Builder.text(def.levelKeys[index]) else Builder.text("SETTINGS_LEVEL_" .. level),
			color = INACTIVE,
			size = UDim2.fromScale(width, 1),
			textSize = Theme.TextSize.Body,
			rows = CONTROL_ROWS,
			cells = false, -- a row of them on every setting: flat faces (UI Playbook "Frames")
			hit = true,
			zIndex = 4,
		}, function()
			if currentValue(def) ~= level then
				send(def.key, level)
			end
		end)
		button.LayoutOrder = index
		table.insert(row.levelButtons, button)
	end
end

-- One chunky button on the right that reads On or Off and asks for the other value.
local function buildToggleControl(controls: Frame, row: Row)
	local def = row.def
	row.toggle = Builder.blockButton({
		parent = controls,
		name = "Toggle",
		text = Strings.SETTINGS_OFF,
		color = INACTIVE,
		position = UDim2.fromScale(1, 0.5),
		size = UDim2.fromScale(TOGGLE_W, 1),
		anchor = Vector2.new(1, 0.5),
		textSize = Theme.TextSize.Body,
		rows = CONTROL_ROWS,
		cells = false,
		hit = true,
		zIndex = 4,
	}, function()
		send(def.key, if currentValue(def) == 1 then 0 else 1)
	end)
end

-- A white card (a fitted edged block in grey ink): a name on the left and an empty controls frame on the right. Returns the
-- controls frame.
local function buildCard(parent: GuiObject, name: string, index: number, share: number, labelText: string): (Frame, Frame)
	local card = Builder.blockPlate({
		parent = parent,
		name = name,
		color = Theme.Colors.White,
		ink = Theme.Rarity.Common,
		rows = CARD_ROWS,
		cells = false,
		edges = true,
		size = UDim2.fromScale(1, share),
		zIndex = 3,
	})
	card.LayoutOrder = index
	local top = Builder.blockTop(card)
	Builder.label({
		parent = card,
		name = "Label",
		text = labelText,
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(LABEL_X, 0.5),
		size = UDim2.fromScale(LABEL_W, 0.84),
		anchor = Vector2.new(0, 0.5),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = top,
	})
	local controls = Builder.frame({
		parent = card,
		name = "Controls",
		position = UDim2.fromScale(CONTROLS_X, 0.5),
		size = UDim2.fromScale(CONTROLS_W, CONTROL_H),
		anchor = Vector2.new(0, 0.5),
		zIndex = top,
	})
	return controls, card
end

-- One setting: its name on the left, its control on the right.
local function buildRow(parent: GuiObject, index: number, def: Settings.SettingDef, share: number): (Row, Frame)
	local controls, card = buildCard(parent, "Row_" .. def.key, index, share, Builder.text("SETTINGS_" .. def.key))
	local row: Row = { def = def, levelButtons = {}, toggle = nil }
	if def.kind == "level" then
		buildLevelControls(controls, row)
	else
		buildToggleControl(controls, row)
	end
	return row, card
end

-- The promo-code row: the text box on the left of the controls, the green Redeem button on the right.
-- Enter in the box does what the button does.
local function buildCodesRow(parent: GuiObject, index: number, share: number): Frame
	local controls, card = buildCard(parent, "Row_Codes", index, share, Strings.CODES_LABEL)
	local box = Builder.textBox({
		parent = controls,
		name = "Code",
		placeholder = Strings.CODES_PLACEHOLDER,
		position = UDim2.fromScale(0, 0.5),
		size = UDim2.fromScale(CODE_BOX_W, 1),
		anchor = Vector2.new(0, 0.5),
		textSize = Theme.TextSize.Body,
		zIndex = 4,
	})
	codeBox = box
	box.FocusLost:Connect(function(enterPressed: boolean)
		if enterPressed then
			redeem()
		end
	end)
	Builder.blockButton({
		parent = controls,
		name = "Redeem",
		text = Strings.CODES_REDEEM,
		color = ACTIVE,
		position = UDim2.fromScale(1, 0.5),
		size = UDim2.fromScale(1 - CODE_BOX_W - CODE_GAP, 1),
		anchor = Vector2.new(1, 0.5),
		textSize = Theme.TextSize.Body,
		rows = CONTROL_ROWS,
		cells = false,
		hit = true,
		zIndex = 4,
	}, redeem)
	return card
end

-- A section heading in the list: a section strip (UI richness pass: a plain flat plate in the band's colour a step darker, the
-- label in caps), the height the share gives it.
local function buildHeading(parent: GuiObject, index: number, title: string, share: number): Frame
	local strip = Builder.sectionStrip(parent, title)
	strip.Size = UDim2.fromScale(1, share)
	strip.LayoutOrder = index
	return strip
end

-- Sizes the scrolling list from its measured window: every item's height is its pixels over the canvas's (children of a
-- ScrollingFrame scale against the canvas), the canvas the plan's pixels over the panel's (CanvasSize scales against the parent).
-- A window tall enough for every row at Panels.SettingsMinRowPx gets the old shared-out heights and no scrolling.
local function layoutList()
	local frame, layout, body = scroller, listLayout, panel
	if not frame or not layout or not body then
		return
	end
	local windowPx, bodyPx = frame.AbsoluteSize.Y, body.AbsoluteSize.Y
	if windowPx <= 0 or bodyPx <= 0 then
		return
	end
	local rowCount, headingCount = 0, 0
	for _, item in ipairs(listItems) do
		if item.heading then
			headingCount += 1
		else
			rowCount += 1
		end
	end
	local plan = PanelQuiet.SettingsPlan(windowPx, rowCount, headingCount, Panels.SettingsHeadingWeight, ROW_GAP, Panels.SettingsMinRowPx, Panels.SettingsFitRowPx)
	frame.CanvasSize = UDim2.fromScale(0, plan.canvasPx / bodyPx)
	frame.ScrollingEnabled = plan.scrolls
	frame.ScrollBarThickness = if plan.scrolls then Panels.SettingsBarPx else 0
	layout.Padding = UDim.new(plan.gapPx / plan.canvasPx, 0)
	for _, item in ipairs(listItems) do
		local px = if item.heading then plan.headingPx else plan.rowPx
		item.frame.Size = UDim2.fromScale(1, px / plan.canvasPx)
	end
end

-- Build ----------------------------------------------------------------------

local function build()
	if gui then
		return
	end
	local root = Builder.screen("SettingsScreen", 20)
	root.Enabled = false
	gui = root

	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Dim"
	backdrop.AutoButtonColor = false
	backdrop.Text = ""
	backdrop.BorderSizePixel = 0
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Theme.Colors.Black
	backdrop.BackgroundTransparency = 1 - Theme.Backdrop
	backdrop.ZIndex = 1
	backdrop.Parent = root
	backdrop.Activated:Connect(function()
		if Builder.strayTap() then
			return -- the tail of a mash on a button that just moved or vanished, not a tap on the dim
		end
		Builder.playSound(Sounds.Click)
		SettingsScreen.Close()
	end)

	-- The panel: a cream block plate at the panel cell.
	local body = Builder.blockPlate({
		parent = root,
		name = "Panel",
		color = Theme.Colors.Panel,
		aspect = PANEL_ASPECT,
		rows = Builder.blockPanelRows(PANEL_H),
		quiet = true, -- one cream surface behind the text (Clean UI pass)
		position = UDim2.fromScale(0.5, Panels.Shell.Top), -- below the Scrap pill, which ends at Top; the band is inside the panel
		size = UDim2.fromScale(PANEL_W, PANEL_H),
		anchor = Vector2.new(0.5, 0),
		zIndex = 2,
	})
	panel = body
	local top = Builder.blockTop(body)

	-- The header band: icon, title and the red X (no pills on Settings), the body leaning toward its blue.
	Builder.panelHeader(body, { panelId = "Settings", panelAspect = PANEL_ASPECT, panelHeight = PANEL_H }, function()
		SettingsScreen.Close()
	end)

	-- The rows: a scrolling list (layoutList sizes it from the measured window; the heights below are placeholders). A row is never
	-- under Panels.SettingsMinRowPx, so on a small phone the list scrolls, with a bar; where everything fits it does not.
	local holder = Instance.new("ScrollingFrame")
	holder.Name = "Rows"
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.Position = UDim2.fromScale(Theme.Margin, ROWS_Y)
	holder.Size = UDim2.fromScale(1 - 2 * Theme.Margin, ROWS_H)
	holder.ZIndex = top
	holder.ScrollingDirection = Enum.ScrollingDirection.Y
	holder.AutomaticCanvasSize = Enum.AutomaticSize.None
	holder.CanvasSize = UDim2.fromScale(0, ROWS_H)
	holder.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	holder.ScrollBarThickness = Panels.SettingsBarPx
	holder.ScrollBarImageColor3 = Theme.Colors.Trough
	holder.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	holder.Parent = body
	scroller = holder
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	layout.Padding = UDim.new(ROW_GAP, 0)
	layout.Parent = holder
	listLayout = layout
	-- The headings and the settings under them (data/Panels), the promo-code row, then the hint.
	local keys: { string } = {}
	for _, def in ipairs(Settings.Order) do
		table.insert(keys, def.key)
	end
	local items = PanelQuiet.SettingsItems(keys, Panels.SettingsSections)
	rows = {}
	listItems = {}
	local order = 0
	for _, item in ipairs(items) do
		order += 1
		if item.kind == "heading" then
			table.insert(listItems, { frame = buildHeading(holder, order, item.title, 0.1) :: GuiObject, heading = true })
		else
			local def = Settings.ById[item.key]
			if def then
				local row, card = buildRow(holder, order, def, 0.1)
				table.insert(rows, row)
				table.insert(listItems, { frame = card :: GuiObject, heading = false })
			end
		end
	end
	table.insert(listItems, { frame = buildCodesRow(holder, order + 1, 0.1) :: GuiObject, heading = false })

	-- The hint, the list's last item: Fredoka like every other label (the playbook's one font), navy, no stroke.
	local hint = Builder.label({
		parent = holder,
		name = "Hint",
		text = Strings.SETTINGS_HINT,
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Outline,
		stroke = 0,
		size = UDim2.fromScale(1, 0.1),
		zIndex = top,
	})
	hint.LayoutOrder = order + 2
	table.insert(listItems, { frame = hint :: GuiObject, heading = true })
	holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutList)
	layoutList()

	-- Server pushes: redraw whenever the mirror changes (cheap while closed: refresh returns early).
	State.OnChanged("settings", refresh)
end

-- Public API -------------------------------------------------------------

function SettingsScreen.IsOpen(): boolean
	return open
end

function SettingsScreen.Open()
	build()
	local root, body = gui, panel
	if open or not root or not body then
		return
	end
	open = true
	refresh()
	layoutList()
	root.Enabled = true
	Builder.open(body)
end

function SettingsScreen.Close()
	if not open then
		return
	end
	open = false
	local root, body = gui, panel
	if root and body then
		Builder.close(body, function()
			if not open then
				root.Enabled = false
			end
		end)
	elseif root then
		root.Enabled = false
	end
end

function SettingsScreen.Toggle()
	if open then
		SettingsScreen.Close()
	else
		SettingsScreen.Open()
	end
end

return SettingsScreen
