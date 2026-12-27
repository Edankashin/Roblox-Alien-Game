--!strict
-- StarterPlayerScripts.Client.UI.WardrobeScreen: the Ship Wardrobe (data/Wardrobe), registered with Screens as "Wardrobe" and opened by the
-- Menu row of the same name once the first ship is whole (the row stays hidden before that; the bootstrap reads WardrobeFx.Get().unlocked).
-- A centre panel with the usual header band (Owned n / N, Scrap). Under it one scrolling list: a section strip per slot (Hull Paint, Decals,
-- Flags, Trails, Fanfares, Pilot Poses, Window Light) and under it that slot's items, one white card each: a colour swatch, the name, the
-- price in Scrap and one button at the right. The button reads Buy (not owned), Equip (owned) or Take off (worn). A tap that cannot work
-- still answers (a toast: not enough Scrap yet), so no tap is silent.
-- Nothing here decides anything. WardrobeFx.Get() is the server's last word (GetWardrobe, WardrobeChanged); every Buy and Equip is a call
-- to Services/Wardrobe, which checks the price, the unlock and ownership, and pushes the new state this redraws from.
-- Phone: the list shows three cards at once; a card's button has the 44 px hit area (hit = true). Scale for every Position and Size.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Net = require(Shared:WaitForChild("Net"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("Wardrobe"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Panels = require(Shared:WaitForChild("data"):WaitForChild("Panels"))
local PanelHeaderMath = require(Shared:WaitForChild("PanelHeaderMath"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Builder = require(script.Parent.Builder)
local Toast = require(script.Parent.Toast)
local State = require(script.Parent.Parent.State)
local WardrobeFx = require(script.Parent.Parent.World.WardrobeFx)

local WardrobeScreen = {}

type Row = { id: string, price: TextLabel, button: Frame, swatch: Frame }

-- Panel layout, as fractions of the panel (the Mail screen's shell). Rows are sized in visible-list heights: one card plus its gap is PITCH.
local PANEL_W = 0.8
local PANEL_H = Panels.Shell.Height
local PANEL_ASPECT = PanelHeaderMath.ShellAspect(1.6, 0.78, PANEL_H)
local LIST_Y = Panels.Shell.BodyTop
local LIST_BOTTOM = 0.96
local SCROLLBAR_PX = 6
local ROWS_VISIBLE = 3
local PITCH = 1 / ROWS_VISIBLE
local ROW_H = PITCH * 0.9
local GAP = PITCH - ROW_H
local STRIP_H = PITCH * 0.5
-- Inside a card.
local SWATCH_X, SWATCH_H = 0.025, 0.7
local NAME_X, NAME_W = 0.16, 0.46
local NAME_Y, NAME_H = 0.1, 0.45
local PRICE_Y, PRICE_H = 0.55, 0.35
local BTN_X, BTN_W = 0.66, 0.32
local BTN_Y, BTN_H = 0.14, 0.72

local gui: ScreenGui? = nil
local panel: Frame? = nil
local header: Builder.PanelHeader? = nil
local scroller: ScrollingFrame? = nil
local lockedLabel: TextLabel? = nil
local rows: { Row } = {}
local open = false
local pending = false -- one call in flight at a time

local function scrapNow(): number
	if State.Has() then
		return State.Get().scrap
	end
	return WardrobeFx.Get().scrap
end

local function itemName(item: Data.Item): string
	return Builder.text(item.nameKey)
end

-- Server calls -------------------------------------------------------------

local function call(remote: string, ...: any): (boolean, string?)
	local args = { ... }
	local ok, result, reason = pcall(function()
		return Net.func(remote):InvokeServer(table.unpack(args))
	end)
	if not ok then
		return false, "Error"
	end
	return result == true, reason
end

local function refresh()
	if not open then
		return
	end
	local snap = WardrobeFx.Get()
	local scrap = scrapNow()
	local owned = 0
	for _, row in ipairs(rows) do
		local item = Data.ById[row.id]
		local own = snap.owned[row.id] == true
		local worn = snap.equipped[item.slot] == row.id
		if own then
			owned += 1
		end
		local setOnly = item.setOnly == true
		row.price.Text = if own then Strings.WARDROBE_OWNED elseif setOnly then Strings.WARDROBE_FROM_SET else Strings.WARDROBE_PRICE:format(Builder.formatNumber(item.scrap))
		local text, color
		if worn then
			text, color = Strings.WARDROBE_UNEQUIP, Builder.roleColor("select")
			row.price.Text = Strings.WARDROBE_EQUIPPED
		elseif own then
			text, color = Strings.WARDROBE_EQUIP, Builder.roleColor("main")
		elseif setOnly then
			text, color = Strings.WARDROBE_FROM_SET, Builder.roleColor("current") -- a Set reward (data/Mastery): no Buy, the tap says where it comes from
		elseif scrap >= item.scrap then
			text, color = Strings.WARDROBE_BUY, Builder.roleColor("main")
		else
			text, color = Strings.WARDROBE_BUY, Builder.roleColor("current") -- grey: not yet; the tap still answers
		end
		Builder.restyleBlockButton(row.button, text, color, true)
	end
	if header then
		header.setPills({ { owned, #rows }, { Builder.formatNumber(scrap) } })
	end
	local locked = lockedLabel
	if locked then
		locked.Visible = not snap.unlocked
	end
	local list = scroller
	if list then
		list.Visible = snap.unlocked
	end
end

local function onTap(id: string)
	if pending then
		return
	end
	local item = Data.ById[id]
	local snap = WardrobeFx.Get()
	if not snap.unlocked then
		Toast.Show(Strings.WARDROBE_LOCKED, Theme.Colors.Close)
		return
	end
	local own = snap.owned[id] == true
	if item.setOnly == true and not own then
		Builder.playSound(Sounds.Click)
		Toast.Show(Strings.WARDROBE_FROM_SET, Theme.Colors.Close)
		return
	end
	pending = true
	task.spawn(function()
		local ok, reason
		if not own then
			if scrapNow() < item.scrap then
				pending = false
				Builder.playSound(Sounds.Click)
				Toast.Show(Strings.WARDROBE_NOT_ENOUGH, Theme.Colors.Close)
				return
			end
			ok, reason = call("BuyWardrobe", id)
			if ok then
				Builder.playSound(Sounds.GiftClaim)
				Toast.Show(Strings.WARDROBE_BOUGHT:format(itemName(item)), Theme.Colors.Confirm)
			end
		elseif snap.equipped[item.slot] == id then
			ok, reason = call("EquipWardrobe", nil, item.slot)
		else
			ok, reason = call("EquipWardrobe", id)
		end
		pending = false
		if not ok then
			Toast.Show(if reason == "NotEnoughScrap" then Strings.WARDROBE_NOT_ENOUGH else Strings.WARDROBE_FAILED, Theme.Colors.Close)
		end
		refresh()
	end)
end

-- Build --------------------------------------------------------------------

local function buildRow(parent: ScrollingFrame, item: Data.Item, order: number, pages: number): Row
	local slot = Builder.frame({ parent = parent, name = "Row_" .. item.id, size = UDim2.fromScale(1, ROW_H / pages), zIndex = 3 })
	slot.LayoutOrder = order
	local card = Builder.blockPlate({
		parent = slot,
		name = "Card",
		color = Theme.Colors.White,
		ink = Theme.Rarity.Common,
		cells = false,
		edges = true,
		zIndex = 3,
	})
	local top = Builder.blockTop(card)
	local swatch = Builder.frame({
		parent = card,
		name = "Swatch",
		color = if item.color then Theme.Hex(item.color) else Theme.Block.Trough,
		position = UDim2.fromScale(SWATCH_X, 0.5),
		-- The box is wider than the square (the card is wide): the aspect constraint fits a square inside it, so its height sets
		-- the size. A 0 width fitted the square to 0 by 0 and the swatch vanished (Studio, 2026-12-20).
		size = UDim2.fromScale(0.5, SWATCH_H),
		anchor = Vector2.new(0, 0.5),
		aspect = 1,
		corner = Theme.Corner.Card,
		stroke = Theme.Stroke.Text,
		strokeColor = Theme.Colors.Outline,
		zIndex = top,
	})
	if item.color2 then
		Builder.frame({
			parent = swatch,
			name = "Second",
			color = Theme.Hex(item.color2),
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(0.4, 0.4),
			anchor = Vector2.new(0.5, 0.5),
			corner = Theme.Corner.Card,
			zIndex = top + 1,
		})
	end
	local name = Builder.label({
		parent = card,
		name = "Name",
		text = itemName(item),
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Outline,
		stroke = 0,
		xAlign = Enum.TextXAlignment.Left,
		position = UDim2.fromScale(NAME_X, NAME_Y),
		size = UDim2.fromScale(NAME_W, NAME_H),
		zIndex = top,
	})
	name.TextTruncate = Enum.TextTruncate.AtEnd
	local price = Builder.label({
		parent = card,
		name = "Price",
		text = "",
		textSize = Theme.TextSize.Body,
		color = Builder.consoleInk(Theme.Colors.Featured),
		stroke = if Builder.consoleOn() then 0 else nil,
		xAlign = Enum.TextXAlignment.Left,
		position = UDim2.fromScale(NAME_X, PRICE_Y),
		size = UDim2.fromScale(NAME_W, PRICE_H),
		zIndex = top,
	})
	price.TextTruncate = Enum.TextTruncate.AtEnd
	local id = item.id
	local button = Builder.blockButton({
		parent = card,
		name = "Action",
		text = Strings.WARDROBE_BUY,
		color = Builder.roleColor("main"),
		position = UDim2.fromScale(BTN_X, BTN_Y),
		size = UDim2.fromScale(BTN_W, BTN_H),
		textSize = Theme.TextSize.Label,
		rows = Theme.Block.MinRows,
		cells = false,
		hit = true,
		zIndex = top,
	}, function()
		onTap(id)
	end)
	return { id = id, price = price, button = button, swatch = swatch }
end

local function build()
	if gui then
		return
	end
	local root = Builder.screen("WardrobeScreen", 20)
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
			return
		end
		Builder.playSound(Sounds.Click)
		WardrobeScreen.Close()
	end)

	local body = Builder.blockPlate({
		parent = root,
		name = "Panel",
		color = Theme.Colors.Panel,
		aspect = PANEL_ASPECT,
		rows = Builder.blockPanelRows(PANEL_H),
		quiet = true,
		position = UDim2.fromScale(0.5, Panels.Shell.Top),
		size = UDim2.fromScale(PANEL_W, PANEL_H),
		anchor = Vector2.new(0.5, 0),
		zIndex = 2,
	})
	panel = body
	header = Builder.panelHeader(body, { panelId = "Wardrobe", panelAspect = PANEL_ASPECT, panelHeight = PANEL_H }, function()
		WardrobeScreen.Close()
	end)

	-- Count the strips and cards first: every height is a share of the whole canvas.
	local nSlots, nItems = 0, 0
	for _, slotName in ipairs(Data.Slots) do
		local any = false
		for _, item in ipairs(Data.Items) do
			if item.slot == slotName then
				any = true
				nItems += 1
			end
		end
		if any then
			nSlots += 1
		end
	end
	local pages = nItems * PITCH + nSlots * (STRIP_H + GAP)

	local frame = Instance.new("ScrollingFrame")
	frame.Name = "Items"
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Position = UDim2.fromScale(Theme.Margin, LIST_Y)
	frame.Size = UDim2.fromScale(1 - 2 * Theme.Margin, LIST_BOTTOM - LIST_Y)
	frame.ZIndex = Builder.blockTop(body)
	frame.ScrollingDirection = Enum.ScrollingDirection.Y
	frame.AutomaticCanvasSize = Enum.AutomaticSize.None
	frame.CanvasSize = UDim2.fromScale(0, pages * (LIST_BOTTOM - LIST_Y))
	frame.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	frame.ScrollBarThickness = SCROLLBAR_PX
	frame.ScrollBarImageColor3 = Theme.Colors.Trough
	frame.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	frame.Parent = body
	scroller = frame
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	layout.Padding = UDim.new(GAP / pages, 0)
	layout.Parent = frame

	rows = {}
	local order = 0
	for _, slotName in ipairs(Data.Slots) do
		local first = true
		for _, item in ipairs(Data.Items) do
			if item.slot ~= slotName then
				continue
			end
			if first then
				first = false
				order += 1
				local strip = Builder.sectionStrip(frame, Data.SlotNameKeys[slotName], nil, nil)
				strip.Size = UDim2.fromScale(1, STRIP_H / pages)
				strip.LayoutOrder = order
			end
			order += 1
			table.insert(rows, buildRow(frame, item, order, pages))
		end
	end

	local locked = Builder.label({
		parent = body,
		name = "Locked",
		text = Strings.WARDROBE_LOCKED,
		textSize = Theme.TextSize.Label,
		color = Theme.Colors.Outline,
		stroke = 0,
		position = UDim2.fromScale(0.5, (LIST_Y + LIST_BOTTOM) / 2),
		size = UDim2.fromScale(0.8, 0.2),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(body),
	})
	locked.TextWrapped = true
	locked.Visible = false
	lockedLabel = locked

	State.OnChanged("scrap", refresh)
	WardrobeFx.OnChanged(refresh)
end

-- Public API -------------------------------------------------------------

function WardrobeScreen.IsOpen(): boolean
	return open
end

function WardrobeScreen.Open()
	build()
	local root, body = gui, panel
	if open or not root or not body then
		return
	end
	open = true
	local list = scroller
	if list then
		list.CanvasPosition = Vector2.zero
	end
	refresh()
	root.Enabled = true
	Builder.open(body)
end

function WardrobeScreen.Close()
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

function WardrobeScreen.Toggle()
	if open then
		WardrobeScreen.Close()
	else
		WardrobeScreen.Open()
	end
end

return WardrobeScreen
