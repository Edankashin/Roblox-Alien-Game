--!strict
-- StarterPlayerScripts.Client.UI.PowerUpBar: the power-up row bottom centre. One square slot per power-up the player holds or has running, in data order: a chunky button
-- with the power-up's icon (its initial until the icon is uploaded), an "xN" count badge bottom-right while some are held, and while one is
-- running a Select-coloured ring around the face plus a Select under-bar with the time left, counted
-- down each second from the end time State keeps between the server's BuffsChanged pushes. A tap asks
-- the server (UsePowerUp) and a refusal becomes a toast. The whole bar hides when there is nothing to
-- show. Nothing here decides anything: what is held and what is running are the server's.
-- The look is block cells (UI Playbook "Screens after the HUD", Decisions B44): a slot's button is a square block button with the
-- 44 px hit area (its face's ink turns Select while the power-up runs: the ring is the ink), the count badge and the timer
-- under-bar flat blocks.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Net = require(Shared:WaitForChild("Net"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local PowerUps = require(Shared:WaitForChild("data"):WaitForChild("PowerUps"))
local FieldData = require(Shared:WaitForChild("data"):WaitForChild("FieldHud"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Builder = require(script.Parent.Builder)
local Toast = require(script.Parent.Toast)
local State = require(script.Parent.Parent.State)

local PowerUpBar = {}

type PowerUpDef = { name: string, seconds: number, effect: string, value: number, sellable: boolean }
local defs: { [string]: PowerUpDef } = PowerUps

-- Display order (the data table is a dictionary; this is the order the design lists them in).
local ORDER = { "SpeedBurst", "SteadyHands", "ScannerPulse", "LuckyCharm", "ScrapMagnet", "DoubleShift" }

-- One slot. Children are built once and refreshed in place.
type Slot = {
	id: string,
	frame: Frame,
	button: Frame,
	ring: Frame?, -- the button's face plate: its ink is the ring, Select while the power-up runs
	badge: Frame,
	badgeLabel: TextLabel,
	bar: Frame,
	barLabel: TextLabel,
}

-- Screen layout. The bar sits in the bottom-left corner, under the left menu stack (which ends near
-- y 0.8) and clear of the action button bottom-right.
local CENTRE = 0.5 -- bottom centre, clear of the chat window (bottom-left) and the action button (bottom-right)
local BOTTOM = 0.975
local WIDTH = 0.6
local HEIGHT = 0.17 -- the slot row (the "Power-ups" caption it once had is gone: the icons and count badges say it, Clean-UI-Pass)
local ROW_Y = 0.2 -- the row keeps its place, so the slots did not move
local ROW_H = 0.8
local SLOT_GAP = 0.012 -- of the row width
local SLOT_ASPECT = 0.7 -- a square button with the under-bar beneath it
local BUTTON_H = 0.68 -- of the slot; the under-bar takes the rest
local BAR_H = 0.28
local TICK_SECONDS = 1 -- the running timers count down this often

local gui: ScreenGui? = nil
local slots: { Slot } = {}
local wanted = true -- the bootstrap's SetVisible; the bar also hides itself when empty
local hasAny = false
local pending = false -- one server request in flight at a time

-- Helpers ----------------------------------------------------------------

local function formatTime(seconds: number): string
	if seconds ~= seconds or seconds == math.huge then
		seconds = 0
	end
	local total = math.max(0, math.ceil(seconds))
	if total >= 3600 then
		return Strings.TIME_HM:format(total // 3600, (total % 3600) // 60)
	elseif total >= 60 then
		return Strings.TIME_MS:format(total // 60, total % 60)
	end
	return Strings.TIME_S:format(total)
end

local function powerUpName(id: string): string
	return Builder.text("POWERUP_" .. id)
end

local function applyVisible()
	local root = gui
	if root then
		root.Enabled = wanted and hasAny
	end
end

-- The ring: the face plate's ink, Select while running, the navy ink otherwise.
local function setRing(slot: Slot, active: boolean)
	local ring = slot.ring
	if not ring then
		return
	end
	Builder.setBlockInk(ring, if active then Theme.Colors.Select else Theme.Colors.Outline)
end

-- Server calls -------------------------------------------------------------

-- Asks the server to start a held power-up. Runs in its own thread: callers are taps. The server
-- pushes InventoryChanged and BuffsChanged itself; this only toasts the answer.
local function use(id: string)
	if pending then
		return
	end
	pending = true
	task.spawn(function()
		local ok, reason = Net.func("UsePowerUp"):InvokeServer(id)
		pending = false
		if ok == true then
			Toast.Show(Strings.TOAST_POWERUP_USED:format(powerUpName(id)), Theme.Colors.Select, id)
		elseif reason == "AlreadyActive" then
			Toast.Show(Strings.TOAST_POWERUP_ACTIVE:format(powerUpName(id)), Theme.Rarity.Common)
		else
			print(("[%s] UsePowerUp refused: %s"):format(Config.WorkingTitle, tostring(reason)))
		end
	end)
end

-- Slots ---------------------------------------------------------------------

local function buildSlot(parent: Frame, order: number, id: string): Slot
	local frame = Builder.frame({
		parent = parent,
		name = id,
		size = UDim2.fromScale(1, 1),
		aspect = SLOT_ASPECT,
	})
	frame.LayoutOrder = order
	frame.Visible = false

	local button = Builder.blockButton({
		parent = frame,
		name = "Button",
		text = string.upper(string.sub(powerUpName(id), 1, 1)),
		color = Theme.Colors.Featured,
		position = UDim2.fromScale(0.5, 0),
		size = UDim2.fromScale(1, BUTTON_H),
		anchor = Vector2.new(0.5, 0),
		textSize = Theme.TextSize.Title,
		aspect = 1,
		rows = Builder.blockButtonRows(BUTTON_H * ROW_H * HEIGHT), -- its size is a share of the slot: rows from its screen height
		icon = id, -- the power-up ids are the icon keys
		hit = true, -- about 35 px at iPhone SE: the 44 px floor
	}, function()
		use(id)
	end)
	local plate = button:FindFirstChild("Plate")
	local ring: Frame? = if plate and plate:IsA("Frame") then plate else nil

	-- "xN" count badge bottom-right of the button while some are held: a fitted flat block.
	local badge = Builder.blockPlate({
		parent = button,
		name = "Count",
		color = Theme.Block.Trough,
		rows = Theme.Block.MinRows,
		cells = false,
		position = UDim2.fromScale(1.08, 1.08),
		size = UDim2.fromScale(0.62, 0.38),
		anchor = Vector2.new(1, 1),
		zIndex = 5,
	})
	local badgeLabel = Builder.label({
		parent = badge,
		name = "Text",
		text = Strings.CODEX_COUNT_BADGE:format(0),
		textSize = Theme.TextSize.Min,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.9, 0.85),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(badge),
	})
	badge.Visible = false

	-- Under-bar with the time left while the power-up runs: a fitted flat block.
	local bar = Builder.blockPlate({
		parent = frame,
		name = "Timer",
		color = Theme.Colors.Select,
		rows = Theme.Block.MinRows,
		cells = false,
		position = UDim2.fromScale(0.5, 1),
		size = UDim2.fromScale(1, BAR_H),
		anchor = Vector2.new(0.5, 1),
		zIndex = 2,
	})
	local barLabel = Builder.label({
		parent = bar,
		name = "Text",
		text = "",
		textSize = Theme.TextSize.Min,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.9, 0.85),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(bar),
	})
	bar.Visible = false

	return {
		id = id,
		frame = frame,
		button = button,
		ring = ring,
		badge = badge,
		badgeLabel = badgeLabel,
		bar = bar,
		barLabel = barLabel,
	}
end

-- Refresh ----------------------------------------------------------------------

local function refresh()
	if not gui then
		return
	end
	local held: { [string]: number } = if State.Has() then State.Get().inventory.powerUps else {}
	local buffs = State.GetBuffs()
	local now = State.Now()
	local any = false
	for _, slot in ipairs(slots) do
		local count = held[slot.id] or 0
		local endsAt = buffs[slot.id]
		local active = endsAt ~= nil and endsAt > now
		local show = count > 0 or active
		slot.frame.Visible = show
		if not show then
			continue
		end
		any = true
		slot.badge.Visible = count > 0
		slot.badgeLabel.Text = Strings.CODEX_COUNT_BADGE:format(count)
		setRing(slot, active)
		slot.bar.Visible = active
		if active and endsAt then
			slot.barLabel.Text = formatTime(endsAt - now)
		end
	end
	hasAny = any
	applyVisible()
end

-- Public API -------------------------------------------------------------

local barFrame: Frame? = nil
local rowLayout: UIListLayout? = nil
local aside = false

-- Field HUD: with the action button at bottom centre the slots stand to its left (data/FieldHud PowerUps); otherwise bottom centre.
local function applyAside()
	local bar, layout = barFrame, rowLayout
	if not bar or not layout then
		return
	end
	if aside then
		bar.AnchorPoint = Vector2.new(1, 1)
		bar.Position = UDim2.fromScale(FieldData.PowerUps.AsideRight, BOTTOM)
		bar.Size = UDim2.fromScale(FieldData.PowerUps.AsideRight, HEIGHT)
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	else
		bar.AnchorPoint = Vector2.new(0.5, 1)
		bar.Position = UDim2.fromScale(CENTRE, BOTTOM)
		bar.Size = UDim2.fromScale(WIDTH, HEIGHT)
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	end
end

function PowerUpBar.SetAside(on: boolean)
	aside = on
	applyAside()
end

-- Creates the ScreenGui once and connects the pushes. Refreshes itself each second while any
-- power-up is running so the timers count down between the server's pushes.
function PowerUpBar.Build()
	if gui then
		return
	end
	local root = Builder.screen("PowerUps", 10)
	root.Enabled = false
	gui = root

	local bar = Builder.frame({
		parent = root,
		name = "Bar",
		position = UDim2.fromScale(CENTRE, BOTTOM),
		size = UDim2.fromScale(WIDTH, HEIGHT),
		anchor = Vector2.new(0.5, 1),
	})
	barFrame = bar
	local row = Builder.frame({
		parent = bar,
		name = "Slots",
		position = UDim2.fromScale(0, ROW_Y),
		size = UDim2.fromScale(1, ROW_H),
	})
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.Padding = UDim.new(SLOT_GAP, 0)
	layout.Parent = row
	rowLayout = layout
	applyAside()

	slots = {}
	for order, id in ipairs(ORDER) do
		if defs[id] then
			table.insert(slots, buildSlot(row, order, id))
		end
	end

	State.OnChanged("inventory", refresh)
	State.OnChanged("buffs", refresh)
	refresh()

	task.spawn(function()
		while gui do
			task.wait(TICK_SECONDS)
			if next(State.GetBuffs()) ~= nil then
				refresh()
			end
		end
	end)
end

-- The bootstrap hides the bar behind a catch or a modal; the bar also stays hidden while empty.
function PowerUpBar.SetVisible(visible: boolean)
	wanted = visible
	applyVisible()
end

return PowerUpBar
