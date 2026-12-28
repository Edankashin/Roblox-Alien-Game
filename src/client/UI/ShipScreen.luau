--!strict
-- StarterPlayerScripts.Client.UI.ShipScreen: the ship panel. Five module rows build in order: the
-- active one is expanded (Pay button, key-part count with an Add button, a live progress bar, the
-- time left and the crew speed); finished rows are compact with a full bar; later rows are compact
-- and dimmed. Every value shown is read from the profile mirror in State and extrapolated with the
-- shared Economy math; every tap asks the server (ModulePay, ModuleInsertKey, StationOptimize) and
-- a refusal becomes a toast. Nothing here decides an outcome.
-- The look is block cells (UI Playbook "Screens after the HUD", Decisions B44): the panel a cream plate at the panel cell with
-- the gold header and the close; a module card a fitted edged block (it re-picks its rows between compact and expanded) whose
-- face and ink follow its state, its badge and Paid chip flat blocks, Pay and Add flat block buttons, its progress bar a flat
-- dark block filled cell-true in gold; Star Chart and Optimize block buttons in cells.
-- The clean pass (docs/vault/05-ui-design/Clean-UI-Pass.md, package C): a locked row is its number, its name and a small padlock,
-- and the first locked row alone says "Finish the module above first"; the intro line shows only until the first module's Scrap is
-- paid; the active card has one green button, the next step (Pay, then Add while parts are missing), the other blue or grey
-- (Shared/PanelQuiet decides each).
-- The free queue (Round 11, Shared/ModuleQueue, Config.ModuleQueueSlots): while the active module assembles, the next one is open
-- too, drawn as a second card in blue with the same Pay and Add, so the player sees what it needs and can order it ahead; its
-- status says it starts after the one above. The list grows a little and scrolls (Shared/ShipMath.WithOpenRows).

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Net = require(Shared:WaitForChild("Net"))
local Economy = require(Shared:WaitForChild("Economy"))
local ModuleQueue = require(Shared:WaitForChild("ModuleQueue"))
local Place = require(Shared:WaitForChild("Place"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local Modules = require(Shared:WaitForChild("data"):WaitForChild("Modules"))
local KeyMaterials = require(Shared:WaitForChild("data"):WaitForChild("KeyMaterials"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local ShipProgress = require(Shared:WaitForChild("data"):WaitForChild("ShipProgress"))
local FieldPolicy = require(Shared:WaitForChild("FieldPolicy"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local PanelQuiet = require(Shared:WaitForChild("PanelQuiet"))
local ShipPartView = require(Shared:WaitForChild("ShipPartView"))
local Types = require(Shared:WaitForChild("types"):WaitForChild("Types"))
local PanelHeaderMath = require(Shared:WaitForChild("PanelHeaderMath"))
local WorldCardMath = require(Shared:WaitForChild("WorldCardMath"))
local ShipMath = require(Shared:WaitForChild("ShipMath"))
local ShipListMath = require(Shared:WaitForChild("ShipListMath"))
local TravelMath = require(Shared:WaitForChild("TravelMath"))
local Panels = require(Shared:WaitForChild("data"):WaitForChild("Panels"))
local WorldCards = require(Shared:WaitForChild("data"):WaitForChild("WorldCards"))
local Worlds = require(Shared:WaitForChild("data"):WaitForChild("Worlds"))
local Builder = require(script.Parent.Builder)
local Toast = require(script.Parent.Toast)
local ScrapGap = require(script.Parent.ScrapGap)
local State = require(script.Parent.Parent.State)
local Screens = require(script.Parent.Screens)
local WorldCard = require(script.Parent.WorldCard)
local StarChartScreen = require(script.Parent.StarChartScreen)

local ShipScreen = {}

local materials: { [string]: KeyMaterials.KeyMaterialDef } = KeyMaterials

-- One module row. Children are built once and re-laid-out for the compact or expanded shape.
type Row = {
	card: Frame,
	badge: Frame,
	badgeLabel: TextLabel,
	name: TextLabel,
	lock: GuiObject?, -- the padlock a locked row wears (absent if the pixel icon is missing)
	crew: TextLabel,
	pay: Frame,
	payFace: TextButton,
	paid: Frame,
	keyLabel: TextLabel,
	add: Frame,
	addFace: TextButton,
	bar: Frame, -- a flat dark block; setBar fills it cell-true (Builder.blockBar)
	setBar: (number) -> (),
	percent: TextLabel,
	status: TextLabel,
}

local REFRESH_SECONDS = 0.25 -- live progress and time-left refresh while open
local FOOTER_W = 0.24 -- of the panel: the width of the Star Chart and Optimize buttons
-- The panel: PANEL_W of the screen wide and PANEL_H (the shell's) tall at most, kept at PANEL_ASPECT (the width it had at the old
-- 0.78 height), its top at the shell's Top under the Scrap pill; the header band (Builder.panelHeader) is inside it.
local PANEL_W, PANEL_H = 0.8, Panels.Shell.Height
local PANEL_ASPECT = PanelHeaderMath.ShellAspect(1.35, 0.78, PANEL_H)
-- Down the panel, as shares of it: the intro line under the band (first payment only), the module list (which starts under the line
-- while it shows), the next-stop strip, the footer's buttons.
local HELP_Y, HELP_H = 0.165, 0.05
local HELP_W, HELP_W_SHORT = 0.84, 1 - 2 * Theme.Margin
local LIST_Y_BARE, LIST_Y_HELP = 0.17, 0.225
local SCROLLBAR_PX = 4 -- the list's thin scrollbar on a phone, a thickness like a stroke
-- (where the list ends, the strip starts and the footer sits depends on the panel's size: Shared/ShipMath, data/Panels.Ship)
local STRIP_H = WorldCards.Compact.Height
local STRIP_ASPECT = (1 - 2 * Theme.Margin) * PANEL_ASPECT / STRIP_H -- the strip's width over its height in px
local ROW_COMPACT = 0.125 -- of the list height
local ROW_EXPANDED = 0.425
local ROW_GAP = 0.0175
-- An open row's Pay, key count and Add, as shares of the card's width (the narrow set is data/Panels.Ship.CompactRow).
local PAY_X, PAY_W, KEY_X, KEY_W, ADD_X, ADD_W = 0.09, 0.23, 0.335, 0.305, 0.655, 0.335
-- A locked row: the name takes less of the card, the padlock stands after it and the one hint (first locked row only) after that.
local LOCK_X, LOCK_W, LOCK_H = 0.39, 0.045, 0.6
local LOCKED_NAME_W = 0.3
local LOCKED_STATUS_X, LOCKED_STATUS_W = 0.45, 0.54

-- A button's colour by its role in the active card: the one green button is the next step, the other blue while it can act.
local function roleColor(role: string): Color3
	if role == "primary" then
		return Theme.Colors.Confirm
	elseif role == "secondary" then
		return Theme.Colors.Select
	end
	return Theme.Rarity.Common
end

local gui: ScreenGui? = nil
local panel: Frame? = nil
local header: Builder.PanelHeader? = nil
local helpLabel: TextLabel? = nil
-- SUBTITLE HOOK (Round 19B onboarding): the line under the header. Set it with ShipScreen.SetSubtitle(text) and the panel shows it in
-- place of the progress readout whenever that line is visible (console skin only). nil keeps the readout.
local subtitleText: string? = nil
local list: ScrollingFrame? = nil

-- Round 14, seen in Studio: the armed Cancel's line ("You get back 800,000 Scrap") sat below the list's window, so the amount was
-- named but not shown. Scrolls the list just far enough to show that line.
local function revealInList(gui: GuiObject)
	local frame = list
	if not frame then
		return
	end
	task.defer(function()
		local bottom = gui.AbsolutePosition.Y + gui.AbsoluteSize.Y
		local limit = frame.AbsolutePosition.Y + frame.AbsoluteWindowSize.Y
		if bottom > limit then
			frame.CanvasPosition += Vector2.new(0, bottom - limit)
		end
	end)
end
local listLayout: UIListLayout? = nil
local starChartButton: Frame? = nil
local optimizeButton: Frame? = nil
local plan: ShipMath.Plan = ShipMath.Plan(0, 1000, LIST_Y_BARE, ROW_EXPANDED, ROW_COMPACT, ROW_GAP) -- replaced by layoutPlan at the first refresh
local scrolledFor = "" -- the list scroll as last set (the active row and the canvas), so a refresh does not undo the player's scroll
local stripSlot: Frame? = nil -- the next-stop strip's box (the card is built into it once, for the world the strip names)
local stripCard: WorldCard.Card? = nil
local stripWorld: number? = nil -- the world the strip's card was built for
local stripShort = false -- whether it was built with the short unlock line
local pillKey = "" -- the band's pills as last set, so a refresh that changes nothing sets nothing
local completeLabel: TextLabel? = nil
local rows: { Row } = {}
local open = false
local heartbeat: RBXScriptConnection? = nil
local accumulator = 0
-- Controls that have asked the server and are waiting for the answer: key "Remote|moduleId" to the os.clock() time the wait ends
-- (the answer clears it sooner; data/ShipProgress.RequestTimeoutSeconds). A pressed control ignores further presses and draws grey.
local pendingUntil: { [string]: number } = {}
local helpColor: Color3? = nil -- the intro line's own text colour (the progress readout borrows the line while FieldHud is on)
-- Round 16 (Flags.FieldHud): the one-line next-world strip, the list's whole-row window and the moment of the last tap on a control.
type Field = {
	line: Frame,
	thumb: ImageLabel,
	name: TextLabel,
	chip: Frame,
	chipLabel: TextLabel,
	window: ShipListMath.Window?,
	target: number?, -- the world the strip names
	openTarget: boolean, -- the ship can fly there now (its world is unlocked)
	cta: boolean, -- the ship is complete and the strip is the launch call to action
	key: string, -- what the strip shows now, so a refresh that changes nothing sets nothing
}
local field: Field? = nil
local lastActionAt = -math.huge -- os.clock() of the last Pay, Add, Cancel or Optimize tap or answer (the dim ignores a tap soon after)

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

-- Recolours a block button in place (its face and lip), keeping its text.
local function recolorButton(container: Frame, color: Color3)
	Builder.recolorBlockButton(container, color)
end

local function setFill(row: Row, progress: number)
	local p = math.clamp(progress, 0, 1)
	row.setBar(p)
	row.percent.Text = Strings.UI_PERCENT:format(math.floor(p * 100))
end

local function materialName(id: string): string
	return Builder.text("MATERIAL_" .. id)
end

-- Server calls -------------------------------------------------------------

local function handleRefusal(name: string, moduleId: string?, reason: any)
	if reason == "NotEnoughScrap" then
		-- How much more the module still needs, never a bare refusal (TikTok batch 9 lesson 3).
		local price: number? = nil
		local held = 0
		if moduleId and State.Has() then
			local profile = State.Get()
			held = profile.scrap
			local worldId = profile.world.current
			local def = Economy.moduleDef(worldId, moduleId)
			if def then
				local state = Economy.moduleState(profile, worldId, moduleId)
				price = def.scrap - (if state then state.scrapPaid else 0)
			end
		end
		ScrapGap.Show(price, held, Theme.Colors.Close)
		return
	end
	if reason == "InFlight" then
		Toast.Show(Strings.TOAST_IN_FLIGHT, Theme.Colors.Select) -- a launch or flight is in progress (Exploit-Review D4)
		return
	end
	if name == "ModuleCancel" then
		Toast.Show(if reason == "AlreadyStarted" then Strings.TOAST_CANCEL_STARTED else Strings.TOAST_CANCEL_REFUSED, Theme.Colors.Select)
		return
	end
	if reason == "NoMaterial" and moduleId and State.Has() then
		local def = Economy.moduleDef(State.Get().world.current, moduleId)
		if def then
			local material = materials[def.keyMaterial]
			local biome = if material then Builder.text("BIOME_" .. material.biome) else ""
			Toast.Show(Strings.TOAST_NO_MATERIAL:format(materialName(def.keyMaterial), biome), Theme.Colors.Select)
			return
		end
	end
	print(("[%s] %s refused: %s"):format(Config.WorkingTitle, name, tostring(reason)))
end

-- Invokes a RemoteFunction that answers (ok, reason). Runs in its own thread: callers are taps.
local function pendingKey(name: string, moduleId: string?): string
	return name .. "|" .. (moduleId or "")
end

local function isPending(name: string, moduleId: string?): boolean
	local untilTime = pendingUntil[pendingKey(name, moduleId)]
	return untilTime ~= nil and os.clock() < untilTime
end

local refreshRows: () -> () = function() end -- set to refresh below (buildRow comes first)

-- Round 19C: what a cancelled order gave back, held a few seconds so the card says it (set by noteCancel, below refundText).
local cancelNotes: { [string]: { text: string, untilTime: number } } = {}
local CANCEL_NOTE_SECONDS = 6
local noteCancel: (string) -> string? = function(_: string): string?
	return nil
end

local function ask(name: string, moduleId: string?)
	if isPending(name, moduleId) then
		return
	end
	local refundNote: string? = if name == "ModuleCancel" and moduleId and Builder.console19C() then noteCancel(moduleId) else nil
	local key = pendingKey(name, moduleId)
	pendingUntil[key] = os.clock() + ShipProgress.RequestTimeoutSeconds
	lastActionAt = os.clock()
	if open then
		refreshRows() -- the pressed state
	end
	task.spawn(function()
		local ok, reason
		if moduleId then
			ok, reason = Net.func(name):InvokeServer(moduleId)
		else
			ok, reason = Net.func(name):InvokeServer()
		end
		pendingUntil[key] = nil
		lastActionAt = os.clock()
		if open then
			refreshRows()
		end
		if ok ~= true then
			handleRefusal(name, moduleId, reason)
		elseif name == "ModuleCancel" then
			Builder.playSound(Sounds.Click)
			if refundNote and moduleId then
				cancelNotes[moduleId] = { text = refundNote, untilTime = os.clock() + CANCEL_NOTE_SECONDS }
				Toast.Show(Strings.SHIP_V_CANCELLED:format(refundNote), Theme.Colors.Confirm)
				if open then
					refreshRows()
				end
			else
				Toast.Show(Strings.TOAST_CANCEL_DONE, Theme.Colors.Confirm)
			end
		elseif name == "ModuleInsertKey" then
			if Flags.FieldHud then
				require(script.Parent.Parent:WaitForChild("World"):WaitForChild("SoundCues")).Play("PartStart") -- Round 16: its own cue
			else
				Builder.playSound(Sounds.PartSnap) -- the key part went in; the server's push redraws the row
			end
		end
	end)
end

local function moduleIdAt(index: number): string?
	if not State.Has() then
		return nil
	end
	local def = Economy.moduleDefs(State.Get().world.current)[index]
	return if def then def.id else nil
end

-- Cancelling a queued order: the id of the module whose Cancel button was tapped once (a second tap inside
-- CANCEL_ARM_SECONDS confirms). Local only; the server decides.
local armedCancel: string? = nil
local CANCEL_ARM_SECONDS = 4
-- Which button of a row's card is its Cancel this refresh: "pay" (the slot of the Paid chip), "add" or none. Set by refresh.
local cancelSlots: { [number]: string } = {}

-- "300 Scrap and 2 Glowroot": exactly what ModuleCancel gives back for this order (ModuleQueue.RefundPreview).
local function refundText(refund: ModuleQueue.Refund): string
	local scrap = if refund.scrap > 0 then Strings.SHIP_REFUND_SCRAP:format(Builder.formatNumber(refund.scrap)) else nil
	local parts = if refund.keyCount > 0 then Strings.SHIP_REFUND_PART:format(refund.keyCount, materialName(refund.keyMaterial)) else nil
	if scrap and parts then
		return Strings.SHIP_REFUND_AND:format(scrap, parts)
	end
	return scrap or parts or ""
end

noteCancel = function(moduleId: string): string?
	if not State.Has() then
		return nil
	end
	local profile = State.Get()
	local refund = ModuleQueue.RefundPreview(profile, profile.world.current, moduleId)
	return if refund then refundText(refund) else nil
end

-- Cancelling an order: the first tap arms it (the row then names the amounts that come back), the second inside the window asks.
local function tapCancel(index: number)
	local moduleId = moduleIdAt(index)
	if not moduleId then
		return
	end
	if armedCancel == moduleId then
		armedCancel = nil
		ask("ModuleCancel", moduleId)
	else
		armedCancel = moduleId
		local armedFor = moduleId
		task.delay(CANCEL_ARM_SECONDS, function()
			if armedCancel == armedFor then
				armedCancel = nil
				if open then
					refreshRows()
				end
			end
		end)
		refreshRows()
	end
end

-- Rows ---------------------------------------------------------------------

local function buildRow(parent: GuiObject, index: number): Row
	local card = Builder.blockPlate({
		parent = parent,
		name = "Module" .. index,
		size = UDim2.fromScale(1, ROW_COMPACT),
		color = Theme.Colors.White,
		ink = Theme.Rarity.Common,
		cells = false,
		edges = true,
		zIndex = 3,
	})
	card.LayoutOrder = index

	local badge = Builder.blockPlate({
		parent = card,
		name = "Badge",
		color = Theme.Rarity.Common,
		rows = Theme.Block.MinRows,
		cells = false,
		aspect = 1,
		zIndex = Builder.blockTop(card),
	})
	local badgeLabel = Builder.label({
		parent = badge,
		name = "Index",
		text = tostring(index),
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.9, 0.85),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(badge),
	})
	local name = Builder.label({
		parent = card,
		name = "Name",
		text = "",
		textSize = Theme.TextSize.Label,
		xAlign = Enum.TextXAlignment.Left,
		zIndex = Builder.blockTop(card),
	})
	local lock: GuiObject? = nil
	if Builder.consoleOn() then
		-- Round 19B: a plum padlock (rounded body, a ring shackle, a cream keyhole) instead of the pixel icon
		local holder = Builder.consolePadlock(card, UDim2.fromScale(LOCK_X, 0.5), UDim2.fromScale(LOCK_W, LOCK_H), Builder.blockTop(card))
		lock = holder
	else
		lock = Builder.pixelIcon({
			parent = card,
			name = "Lock",
			key = "Lock",
			position = UDim2.fromScale(LOCK_X, 0.5),
			size = UDim2.fromScale(LOCK_W, LOCK_H),
			anchor = Vector2.new(0, 0.5),
			zIndex = Builder.blockTop(card),
		})
	end
	if lock then
		lock.Visible = false
	end
	local crew = Builder.label({
		parent = card,
		name = "Crew",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.6, 0.03),
		size = UDim2.fromScale(0.37, 0.24), -- ends 0.03 inside the card's edge (0.39 touched it once text grew on big screens)
		xAlign = Enum.TextXAlignment.Right,
		zIndex = Builder.blockTop(card),
	})

	local pay = Builder.blockButton({
		parent = card,
		name = "Pay",
		text = Strings.SHIP_PAY:format("0"),
		color = Theme.Colors.Confirm,
		position = UDim2.fromScale(0.09, 0.31),
		size = UDim2.fromScale(0.23, 0.4),
		textSize = Theme.TextSize.Label,
		rows = Theme.Block.MinRows,
		cells = false, -- one on every module card: a flat face
		hit = true, -- a phone's face is under the 44 px tap floor
		zIndex = Builder.blockTop(card),
	}, function()
		if cancelSlots[index] == "pay" then
			tapCancel(index)
			return
		end
		local moduleId = moduleIdAt(index)
		if moduleId then
			ask("ModulePay", moduleId)
		end
	end)
	local payFace = pay:FindFirstChild("Face") :: TextButton
	local paid = Builder.blockPlate({
		parent = card,
		name = "Paid",
		position = UDim2.fromScale(0.09, 0.31),
		size = UDim2.fromScale(0.23, 0.36),
		color = if Builder.console19C() then Theme.Console.MintLight elseif Flags.FieldHud then Theme.Colors.Progress else Theme.Colors.Confirm, -- FieldHud: one green button a row, so the done chip is mint; 19C: the muted mint badge, never cyan
		rows = Theme.Block.MinRows,
		cells = false,
		zIndex = Builder.blockTop(card),
	})
	Builder.label({
		parent = paid,
		name = "Text",
		text = Strings.SHIP_PAID,
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.86, 0.75),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(paid),
	})
	local keyLabel = Builder.label({
		parent = card,
		name = "Key",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.335, 0.31),
		size = UDim2.fromScale(0.305, 0.4),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = Builder.blockTop(card),
	})
	local add = Builder.blockButton({
		parent = card,
		name = "Add",
		text = Strings.SHIP_ADD:format(""),
		color = Theme.Colors.Select,
		position = UDim2.fromScale(0.655, 0.31),
		size = UDim2.fromScale(0.335, 0.4),
		textSize = Theme.TextSize.Label,
		rows = Theme.Block.MinRows,
		cells = false, -- one on every module card: a flat face
		hit = true,
		zIndex = Builder.blockTop(card),
	}, function()
		if cancelSlots[index] == "add" then
			tapCancel(index)
			return
		end
		local moduleId = moduleIdAt(index)
		if not moduleId then
			return
		end
		ask("ModuleInsertKey", moduleId)
	end)
	local addFace = add:FindFirstChild("Face") :: TextButton

	-- The progress bar: a fitted flat dark block filled cell-true in gold (Builder.blockBar); layoutRow resizes it.
	local bar = Builder.blockPlate({
		parent = card,
		name = "Bar",
		color = Theme.Block.Trough,
		rows = Theme.Block.MinRows,
		cells = false,
		zIndex = Builder.blockTop(card),
	})
	local setBar = Builder.blockBar(bar, if Builder.console19C() then Theme.Console.Mint else Theme.Colors.Featured) -- 19C: progress is mint, never amber
	local percent = Builder.label({
		parent = if Builder.console19C() then card else bar, -- 19C: the figure stands right of the bar, never across the fill's edge
		name = "Percent",
		text = Strings.UI_PERCENT:format(0),
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.9, 0.8),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(bar),
	})
	local status = Builder.label({
		parent = card,
		name = "Status",
		text = "",
		textSize = Theme.TextSize.Body,
		xAlign = Enum.TextXAlignment.Left,
		zIndex = Builder.blockTop(card),
	})

	return {
		card = card,
		badge = badge,
		badgeLabel = badgeLabel,
		name = name,
		lock = lock,
		crew = crew,
		pay = pay,
		payFace = payFace,
		paid = paid,
		keyLabel = keyLabel,
		add = add,
		addFace = addFace,
		bar = bar,
		setBar = setBar,
		percent = percent,
		status = status,
	}
end

local function ensureRows(count: number)
	local parent = list
	if not parent then
		return
	end
	while #rows < count do
		table.insert(rows, buildRow(parent, #rows + 1))
	end
end

local function setCardStyle(row: Row, cardColor: Color3, accent: Color3)
	Builder.setBlockColor(row.card, cardColor)
	Builder.setBlockInk(row.card, accent)
	Builder.setBlockColor(row.badge, accent)
end

-- Positions the shared children for the expanded (active) or compact (done, locked) shape.
local function layoutRow(row: Row, expanded: boolean, showBar: boolean, locked: boolean?)
	local edge = if Flags.FieldHud then 1 - Panels.ShipField.PadX else 0.99 -- text never nearer the card's side than this (0.99 touched it)
	row.card.Size = UDim2.fromScale(1, if expanded then plan.expanded else plan.compactRow) -- shares of the canvas (taller than the list on a phone)
	if row.lock then
		row.lock.Visible = locked == true
	end
	row.crew.Visible = expanded
	row.keyLabel.Visible = expanded
	row.add.Visible = expanded
	row.bar.Visible = showBar
	if expanded then
		local payX, payW, keyX, keyW, addX, addW = PAY_X, PAY_W, KEY_X, KEY_W, ADD_X, ADD_W
		if plan.short then
			local narrow = Panels.Ship.CompactRow
			payX, payW, keyX, keyW, addX, addW = PAY_X, narrow.PayW, narrow.KeyX, narrow.KeyW, narrow.AddX, narrow.AddW
		end
		row.pay.Position = UDim2.fromScale(payX, 0.31)
		row.pay.Size = UDim2.fromScale(payW, 0.4)
		row.paid.Position = UDim2.fromScale(payX, 0.31)
		row.paid.Size = UDim2.fromScale(payW, 0.36)
		row.keyLabel.Position = UDim2.fromScale(keyX, 0.31)
		row.keyLabel.Size = UDim2.fromScale(keyW, 0.4)
		row.add.Position = UDim2.fromScale(addX, 0.31)
		if Flags.FieldHud and plan.short then
			-- Round 16: Add keeps a fixed share (its word and the box's edges fit) and the material text takes what is left
			addW = Panels.ShipField.NarrowAddW
			addX = edge - addW
			keyW = addX - keyX - 0.01
			row.keyLabel.Size = UDim2.fromScale(keyW, 0.4)
			row.add.Position = UDim2.fromScale(addX, 0.31)
		end
		row.add.Size = UDim2.fromScale(math.min(addW, edge - addX), 0.4) 
		row.badge.Position = UDim2.fromScale(0.012, 0.15)
		row.badge.AnchorPoint = Vector2.new(0, 0.5)
		row.badge.Size = UDim2.fromScale(0.08, 0.24)
		row.name.Position = UDim2.fromScale(if Builder.console19C() then 0.11 else 0.09, 0.03) -- 19C: clear of the number badge
		row.name.Size = UDim2.fromScale(0.5, 0.24)
		row.bar.Position = UDim2.fromScale(0.09, 0.86)
		row.bar.AnchorPoint = Vector2.new(0, 0.5)
		row.bar.Size = UDim2.fromScale(0.36, 0.2)
		row.status.Position = UDim2.fromScale(0.47, 0.75)
		row.status.Size = UDim2.fromScale(edge - 0.47, 0.22)
		if Builder.console19C() then
			-- Round 19C: the taller card is four lines: names, the two gates, the hint on its own line, then the bar with its figure to the right
			row.pay.Position = UDim2.fromScale(payX, 0.26)
			row.pay.Size = UDim2.fromScale(payW, 0.31)
			row.paid.Position = UDim2.fromScale(payX, 0.26)
			row.paid.Size = UDim2.fromScale(payW, 0.31)
			row.keyLabel.Position = UDim2.fromScale(keyX, 0.26)
			row.keyLabel.Size = UDim2.fromScale(keyW, 0.31)
			row.add.Position = UDim2.fromScale(addX, 0.26)
			row.add.Size = UDim2.fromScale(math.min(addW, edge - addX), 0.31)
			row.status.Position = UDim2.fromScale(0.09, 0.6)
			row.status.Size = UDim2.fromScale(edge - 0.09, 0.17)
			row.status.TextXAlignment = Enum.TextXAlignment.Left
			row.bar.Position = UDim2.fromScale(0.09, 0.89)
			row.bar.Size = UDim2.fromScale(0.58, 0.13)
			row.percent.Visible = true
			row.percent.Position = UDim2.fromScale(0.7, 0.89)
			row.percent.Size = UDim2.fromScale(0.2, 0.15)
			row.percent.AnchorPoint = Vector2.new(0, 0.5)
			row.percent.TextXAlignment = Enum.TextXAlignment.Left
			row.percent.TextColor3 = Theme.Console.Plum
		end
	else
		row.pay.Visible = false
		row.paid.Visible = false
		if Builder.console19C() then
			row.percent.Visible = false -- a compact row says "Installed" or its state in words; no figure across a bar
		end
		row.badge.Position = UDim2.fromScale(0.012, 0.5)
		row.badge.AnchorPoint = Vector2.new(0, 0.5)
		row.badge.Size = UDim2.fromScale(0.06, 0.78)
		row.name.Position = UDim2.fromScale(if Builder.console19C() then 0.095 else 0.08, 0.1)
		row.name.Size = UDim2.fromScale(if locked == true then LOCKED_NAME_W else 0.38, 0.8)
		if locked == true then
			row.status.Position = UDim2.fromScale(LOCKED_STATUS_X, 0.1)
			row.status.Size = UDim2.fromScale(if Flags.FieldHud then edge - LOCKED_STATUS_X else LOCKED_STATUS_W, 0.8)
		elseif showBar then
			row.bar.Position = UDim2.fromScale(0.47, 0.5)
			row.bar.AnchorPoint = Vector2.new(0, 0.5)
			row.bar.Size = UDim2.fromScale(0.28, 0.72)
			row.status.Position = UDim2.fromScale(0.77, 0.1)
			row.status.Size = UDim2.fromScale(edge - 0.77, 0.8)
		else
			row.status.Position = UDim2.fromScale(0.47, 0.1)
			row.status.Size = UDim2.fromScale(edge - 0.47, 0.8)
		end
	end
end

-- The band's pills: "Modules 3 / 5" (the finished ones over all of this world's) and "Crew x1.6" (the Build crew's speed, hidden
-- while there is none), read from the same Economy rows and rate as the cards.
local function refreshHeader(profile: Types.Profile, defs: { Modules.ModuleDef })
	local bar = header
	if not bar then
		return
	end
	local done = 0
	for _, def in ipairs(defs) do
		if Economy.isComplete(Economy.moduleState(profile, profile.world.current, def.id)) then
			done += 1
		end
	end
	local pills: { { any } } = { { done, #defs } }
	local speed = State.GetRate().assemblySpeed.Build
	if speed ~= nil then
		table.insert(pills, { ("%.1f"):format(speed) })
	end
	local key = ("%d/%d|%s"):format(done, #defs, if speed ~= nil then ("%.1f"):format(speed) else "")
	if key ~= pillKey then
		pillKey = key
		bar.setPills(pills)
	end
end

-- The next-stop strip: one compact world card (WorldCard, compact) above the footer for the first world past the one the ship stands
-- on (the way back at the last world); a tap on it or its button opens the Star Chart with that world selected. The card is built
-- once per world it names, and it redraws from the mirror when the world, the codex or an outpost changes.
local function refreshStrip()
	local slot = stripSlot
	if Flags.FieldHud or not slot or not State.Has() then -- (FieldHud: the one-line strip, setLine, replaces this card)
		return
	end
	local profile = State.Get()
	local ids = WorldCardMath.Order(#Worlds)
	local target = WorldCardMath.NextStop(ids, profile.world.current)
	slot.Visible = target ~= nil
	if not target then
		return
	end
	if stripWorld ~= target or stripShort ~= plan.short then
		stripShort = plan.short
		local old = stripCard
		if old then
			old.frame:Destroy()
		end
		local function openChart(worldId: number)
			StarChartScreen.Preselect(worldId)
			Screens.Open("StarChart") -- closes the Ship screen on the way; the chart asks the server to fly, this screen never does
		end
		stripCard = WorldCard.Build(slot, target, true, {
			aspect = STRIP_ASPECT,
			heightShare = STRIP_H * PANEL_H,
			shortLine = plan.short,
			onSelect = openChart,
			onAction = function(worldId: number, _kind: string)
				openChart(worldId)
			end,
		})
		stripWorld = target
	end
	local card = stripCard
	if card then
		local unlocked, highest = WorldCard.OpenWorlds(profile)
		local nextLocked = WorldCardMath.NextLocked(ids, unlocked, highest)
		card.Set(WorldCard.ViewFor(profile, target, unlocked, nextLocked, nil, os.time()))
		card.SetNear(true)
	end
end

-- The panel's px size from the viewport (the ScreenGui measures zero while disabled, and the open tween scales the panel, so neither
-- is read), and the plan for it: where the list, the strip and the footer sit, and how tall the list's canvas is.
local function layoutPlan(helpShown: boolean, rowCount: number, openRows: number)
	local view = Workspace.CurrentCamera
	local screen = if view then view.ViewportSize else Vector2.new(1920, 1080)
	local panelW, panelH = ShipMath.PanelPx(PANEL_W, PANEL_H, PANEL_ASPECT, screen.X, screen.Y)
	plan = ShipMath.Plan(panelW, panelH, if helpShown then LIST_Y_HELP else LIST_Y_BARE, ROW_EXPANDED, ROW_COMPACT, ROW_GAP)
	plan = ShipMath.WithOpenRows(plan, rowCount, openRows) -- a module that can be ordered ahead is a second open card
	local frame, layout = list, listLayout
	if frame and layout then
		frame.Position = UDim2.fromScale(Theme.Margin, plan.listY)
		frame.Size = UDim2.fromScale(1 - Theme.Margin * 2, plan.listBottom - plan.listY)
		-- CanvasSize scales against the PARENT (the panel body), not the list's own window, so the plan's canvas (in windows) is
		-- multiplied by the window's share of the body. Seen in Studio 2026-12-02: without it the open row was 257 px, not 104.
		frame.CanvasSize = UDim2.fromScale(0, plan.canvas * (plan.listBottom - plan.listY))
		frame.ScrollBarThickness = if plan.canvas > 1 then SCROLLBAR_PX else 0
		layout.Padding = UDim.new(plan.gap, 0)
	end
	local slot = stripSlot
	if slot then
		slot.Position = UDim2.fromScale(Theme.Margin, plan.stripY)
	end
	local footerY = UDim2.fromScale(0, 1 - plan.footerBottom)
	local star, optimize, complete = starChartButton, optimizeButton, completeLabel
	if star then
		star.Position = UDim2.fromScale(Theme.Margin, footerY.Y.Scale)
	end
	if optimize then
		optimize.Position = UDim2.fromScale(1 - Theme.Margin, footerY.Y.Scale)
	end
	if complete then
		complete.Position = UDim2.fromScale(FOOTER_W + 2 * Theme.Margin, footerY.Y.Scale)
		complete.Size = UDim2.fromScale(1 - 2 * FOOTER_W - 4 * Theme.Margin, plan.completeH)
	end
	local help = helpLabel
	if help then
		help.Size = UDim2.fromScale(if plan.short then HELP_W_SHORT else HELP_W, HELP_H)
	end
end

-- Shows the active row inside the list when the active row or the canvas changes (not on every refresh: the player may scroll).
local function scrollToActive(activeIndex: number?)
	local frame = list
	if not frame then
		return
	end
	local key = ("%s|%.3f"):format(tostring(activeIndex), plan.canvas)
	if key == scrolledFor or frame.AbsoluteSize.Y <= 0 then
		return -- unchanged, or not laid out yet (the next refresh tries again)
	end
	scrolledFor = key
	local share = if activeIndex then ShipMath.ScrollTo(plan, activeIndex) else 0
	frame.CanvasPosition = Vector2.new(0, share * frame.AbsoluteSize.Y * plan.canvas)
end

-- Round 16 (Flags.FieldHud) ---------------------------------------------------------------------------------------------------------
-- The next-world strip as one line (world name, "Next", the world's picture when it has one) in the footer row beside the Star Chart
-- button, until the ship is complete; then it grows into the launch call to action above the footer. A tap on it flies nowhere:
-- it opens the chart where the world is open, else says in one sentence what to do (Shared/TravelMath).

local function openChartFor(worldId: number)
	StarChartScreen.Preselect(worldId)
	Screens.Open("StarChart")
end

local function onLineTap()
	local parts = field
	local target = parts and parts.target
	if not parts or not target then
		return
	end
	if parts.openTarget then
		openChartFor(target)
	elseif parts.cta then
		Toast.Show(if plan.short then Strings.SHIP_COMPLETE_SHORT else Strings.SHIP_COMPLETE, Theme.Colors.Featured)
	else
		local message = TravelMath.StripBlocked(false, target)
		if message then
			Toast.Show(((Strings :: any)[message.key] :: string):format(WorldCard.WorldName(target)), Theme.Colors.Close)
		end
	end
end

-- Sets what the strip says and shows (not where it sits: layoutField). Answers whether it is the call to action.
local function setLine(profile: Types.Profile, complete: boolean, atHome: boolean): boolean
	local parts = field
	if not parts then
		return false
	end
	local target = WorldCardMath.NextStop(WorldCardMath.Order(#Worlds), profile.world.current)
	parts.target = target
	if not target or atHome then
		parts.line.Visible = false
		parts.cta = false
		return false
	end
	parts.line.Visible = true
	local unlocked = WorldCard.OpenWorlds(profile)
	local isOpen = unlocked[target] == true
	local ahead = target > profile.world.current
	local cta = complete and ahead and not isOpen
	parts.openTarget = isOpen
	parts.cta = cta
	local key = ("%d|%s|%s"):format(target, tostring(cta), tostring(ahead))
	if key == parts.key then
		return cta
	end
	parts.key = key
	local card = WorldCards.Cards[target]
	local worldName = WorldCard.WorldName(target)
	parts.name.Text = if cta then Strings.SHIP_STRIP_LAUNCH:format(worldName) else worldName
	parts.chipLabel.Text = if ahead then Strings.SHIP_STRIP_NEXT else Strings.SHIP_STRIP_BACK
	parts.chip.Visible = not cta
	Builder.setBlockColor(parts.line, if cta then Theme.Colors.Confirm else Theme.Block.Trough)
	Builder.setBlockInk(parts.line, if Builder.console19C() then Theme.Console.Plum elseif cta then Theme.Colors.Featured elseif card then Theme.Hex(card.color) else Theme.Rarity.Common) -- 19C: one plum outline, no world-coloured ring
	local image = if card then card.image else 0
	parts.thumb.Visible = image ~= 0
	if image ~= 0 then
		parts.thumb.Image = "rbxassetid://" .. tostring(image)
	end
	return cta
end

-- The plan under FieldHud: rows sized in px, the list cut on a row boundary, the footer row and the strip placed. Sets `plan` (the
-- row shares layoutRow reads) and the window the scroll follows.
local function layoutField(helpShown: boolean, rowCount: number, activeIndex: number?, lastOpen: number?, cta: boolean, showOptimize: boolean)
	-- The screen the panel really lives in (the device simulator's ScreenGui is smaller than the camera's viewport: seen 298 px tall
	-- at 568x320, so a plan from the viewport left a gap); the viewport only while the gui has not been measured.
	local view = Workspace.CurrentCamera
	local measured = if gui then gui.AbsoluteSize else Vector2.zero
	local screen = if measured.X > 0 and measured.Y > 0 then measured elseif view then view.ViewportSize else Vector2.new(1920, 1080)
	local panelW, panelH = ShipMath.PanelPx(PANEL_W, PANEL_H, PANEL_ASPECT, screen.X, screen.Y)
	panelH = math.max(1, panelH)
	local data = Panels.ShipField
	local base = ShipMath.Plan(panelW, panelH, LIST_Y_HELP, ROW_EXPANDED, ROW_COMPACT, ROW_GAP)
	local listTop = if helpShown then LIST_Y_HELP else LIST_Y_BARE
	local footerH = math.min(data.FooterMaxShare, math.max(data.FooterShare, data.FooterMinPx / panelH))
	local footerTop = 1 - base.footerBottom - footerH
	local ctaTop = footerTop - data.GapAbove - data.CtaShare
	local bottom = (if cta then ctaTop else footerTop) - data.GapAbove
	local open: { boolean } = {}
	for index = 1, rowCount do
		open[index] = activeIndex ~= nil and lastOpen ~= nil and index >= activeIndex and index <= lastOpen
	end
	local rowsPx = ShipListMath.RowHeights(panelH, open)
	local window = ShipListMath.Window(rowsPx, ShipListMath.StartRow(activeIndex), math.max(0, (bottom - listTop) * panelH))
	local canvasPx = math.max(1, window.canvasPx)
	local out = table.clone(base)
	out.listY = listTop
	out.listBottom = listTop + window.windowPx / panelH
	out.canvas = canvasPx / math.max(1, window.windowPx)
	out.expanded = rowsPx.expanded / canvasPx
	out.compactRow = rowsPx.compact / canvasPx
	out.gap = rowsPx.gap / canvasPx
	out.stripY = if cta then ctaTop else footerTop
	plan = out
	local parts = field
	if parts then
		parts.window = window
	end
	local frame, layout = list, listLayout
	if frame and layout then
		frame.Position = UDim2.fromScale(Theme.Margin, listTop)
		frame.Size = UDim2.fromScale(1 - Theme.Margin * 2, window.windowPx / panelH)
		frame.CanvasSize = UDim2.fromScale(0, canvasPx / panelH) -- scales against the panel body (see layoutPlan)
		frame.ScrollBarThickness = if window.scrolls then SCROLLBAR_PX else 0
		layout.Padding = UDim.new(out.gap, 0)
	end
	-- the footer row: the strip, Star Chart (smaller, blue) and Optimize (only when it can change something)
	local footer = ShipListMath.Footer(Theme.Margin, showOptimize)
	local footerY = 1 - base.footerBottom
	local star, optimize, complete = starChartButton, optimizeButton, completeLabel
	if star then
		star.Position = UDim2.fromScale(footer.starX, footerY)
		star.Size = UDim2.fromScale(footer.starW, footerH)
	end
	if optimize then
		optimize.Visible = showOptimize
		optimize.Position = UDim2.fromScale(footer.optX + footer.optW, footerY)
		optimize.Size = UDim2.fromScale(math.max(0.01, footer.optW), footerH)
	end
	if complete then
		complete.Position = UDim2.fromScale(footer.stripX, footerY)
		complete.Size = UDim2.fromScale(footer.stripW, footerH)
	end
	if parts then
		local width = if cta then 1 - 2 * Theme.Margin else footer.stripW
		local height = if cta then data.CtaShare else footerH
		parts.line.Position = UDim2.fromScale(if cta then Theme.Margin else footer.stripX, if cta then ctaTop else footerTop)
		parts.line.Size = UDim2.fromScale(width, height)
		local aspect = math.max(1, width * panelW / math.max(1, height * panelH))
		local nameX = 0.03
		if parts.thumb.Visible then
			local side = 0.78
			parts.thumb.AnchorPoint = Vector2.new(0, 0.5)
			parts.thumb.Position = UDim2.fromScale(0.02, 0.5)
			parts.thumb.Size = UDim2.fromScale(side / aspect, side)
			nameX = 0.04 + side / aspect
		end
		local right = if parts.chip.Visible then 0.74 else 1 - data.PadX - 0.01
		parts.name.Position = UDim2.fromScale(nameX, 0.12)
		parts.name.Size = UDim2.fromScale(math.max(0.1, right - nameX), 0.76)
	end
	local help = helpLabel
	if help then
		help.Size = UDim2.fromScale(if plan.short then HELP_W_SHORT else HELP_W, HELP_H)
	end
end

-- Shows the window's first row inside the list when the window or the canvas changes (not on every refresh: the player may scroll).
local function scrollField()
	local frame, parts = list, field
	local window = if parts then parts.window else nil
	if not frame or not window or frame.AbsoluteSize.Y <= 0 then
		return
	end
	local key = ("%d|%.0f|%.0f|%.0f"):format(window.firstRow, window.canvasPx, window.windowPx, frame.AbsoluteCanvasSize.Y / 2)
	if key == scrolledFor then
		return
	end
	scrolledFor = key
	local share = if window.canvasPx > 0 then window.scrollPx / window.canvasPx else 0
	frame.CanvasPosition = Vector2.new(0, share * frame.AbsoluteCanvasSize.Y) -- px, whatever size the open tween has the panel at
end

local function refresh()
	if not open or not State.Has() then
		return
	end
	local profile = State.Get()
	local worldId = profile.world.current
	local defs = Economy.moduleDefs(worldId)
	local activeIndex = Economy.activeModuleIndex(profile, worldId)
	local speeds = State.GetRate().assemblySpeed
	local now = State.Now()
	-- The intro line is for the very first payment only; after that the card says it all. Its visibility decides where the list starts.
	local activeDef = if activeIndex then defs[activeIndex] else nil
	local firstDef = defs[1]
	local firstState = if firstDef then Economy.moduleState(profile, worldId, firstDef.id) else nil
	local firstScrapPaid = firstDef ~= nil and firstState ~= nil and firstState.scrapPaid >= firstDef.scrap
	local introShown = activeDef ~= nil and PanelQuiet.ShipIntroShown(activeIndex, firstScrapPaid, Economy.isComplete(firstState))
	-- With FieldHud the line is always there: the intro first, then the ship's weighted progress.
	local helpShown = introShown or (Flags.FieldHud and #defs > 0)
	-- The last row that takes Scrap and parts: the active one, or the one after it while the active one assembles (Shared/ModuleQueue).
	local lastOpen = ModuleQueue.LastOpenIndex(profile, worldId)
	if Flags.FieldHud then
		local atHome = Place.IsHome()
		local complete = activeIndex == nil and #defs > 0
		local aliens = 0
		for _ in pairs(profile.aliens) do
			aliens += 1
		end
		local cta = setLine(profile, complete, atHome)
		layoutField(helpShown, #defs, activeIndex, lastOpen, cta, ShipListMath.OptimizeUseful(aliens))
	else
		layoutPlan(helpShown, #defs, if activeIndex and lastOpen then lastOpen - activeIndex + 1 else 1)
	end
	ensureRows(#defs)
	refreshHeader(profile, defs)

	for index, row in ipairs(rows) do
		local def: Modules.ModuleDef? = defs[index]
		if not def then
			row.card.Visible = false
			continue
		end
		row.card.Visible = true
		cancelSlots[index] = nil
		row.name.Text = Builder.text("MODULE_" .. def.id)
		local state = Economy.moduleState(profile, worldId, def.id)
		local speed = speeds[def.job] or Config.AssemblyPlayerSpeed

		local ahead = activeIndex ~= nil and lastOpen ~= nil and index > activeIndex and index <= lastOpen -- can be ordered ahead
		if activeIndex ~= nil and index > activeIndex and not ahead then
			-- Locked: dimmed, waiting on the module above. Number, name, padlock; only the first locked row says why.
			layoutRow(row, false, false, true)
			setCardStyle(row, Builder.lighter(Theme.Rarity.Common, 0.6), Theme.Rarity.Common)
			row.status.Text = if PanelQuiet.ShipLockedHint(index, lastOpen) then (if plan.short then Strings.SHIP_LOCKED_SHORT else Strings.SHIP_LOCKED) elseif Builder.consoleOn() then Strings.SHIP_STATE_LOCKED else "" -- the console says "Locked" on every locked row, not a padlock alone
			row.status.TextColor3 = Builder.consoleInk(Theme.Colors.White)
		elseif Economy.isComplete(state) then
			layoutRow(row, false, true)
			setCardStyle(row, Theme.Colors.White, Theme.Colors.Confirm)
			setFill(row, 1)
			row.status.Text = if Flags.FieldHud then Strings.SHIP_STATE_INSTALLED else Strings.SHIP_DONE
			row.status.TextColor3 = Builder.consoleInk(if Flags.FieldHud then Theme.Colors.Progress else Theme.Colors.Confirm)
		else
			-- Active: both gates, the live bar, the time left and the crew speed. A module that can be ordered ahead is the same
			-- card in blue: its gates take Scrap and parts now, its bar stays empty until the one above is done.
			layoutRow(row, true, true)
			setCardStyle(row, Theme.Colors.White, if ahead then Theme.Colors.Select else Theme.Colors.Featured)
			local scrapPaid = if state then state.scrapPaid else 0
			local keyPaid = if state then state.keyPaid else 0
			local scrapDone = scrapPaid >= def.scrap
			local partsMissing = keyPaid < def.keyCount
			local owned = profile.inventory.keyMaterials[def.keyMaterial] or 0
			local canAdd = owned > 0 and partsMissing
			local payRole, addRole = PanelQuiet.ShipRoles(scrapDone, partsMissing, canAdd)
			row.paid.Visible = scrapDone
			row.pay.Visible = not scrapDone
			if not scrapDone then
				row.payFace.Text = (if Builder.consoleOn() then (if plan.short then Strings.CON_PAY_SHORT else Strings.CON_PAY) else Strings.SHIP_PAY):format(Builder.formatNumber(def.scrap))
				recolorButton(row.pay, if isPending("ModulePay", def.id) then Theme.Rarity.Common else roleColor(payRole))
			end
			local material = materialName(def.keyMaterial)
			row.keyLabel.Text = Strings.SHIP_KEY_COUNT:format(keyPaid, def.keyCount, material)
			row.addFace.Text = if plan.short then Strings.SHIP_ADD_SHORT else Strings.SHIP_ADD:format(material)
			recolorButton(row.add, if isPending("ModuleInsertKey", def.id) then Theme.Rarity.Common else roleColor(addRole))
			-- A part already paid for, assembling or finished offers no material action (Round 14): Add only while parts are missing
			-- and the clock has not started.
			local started = state ~= nil and state.started
			row.add.Visible = partsMissing and not started
			-- An order ahead (paid in any amount, not started) can be cancelled, whatever it has paid: the Cancel takes the Add
			-- slot when Add has nothing to do, else the slot of the Paid chip.
			local ordered = ahead and ModuleQueue.IsOrdered(profile, worldId, index)
			local cancelSlot: string? = nil
			if ordered then
				if not row.add.Visible then
					cancelSlot = "add"
				elseif scrapDone then
					cancelSlot = "pay"
				end
			end
			if cancelSlot then
				cancelSlots[index] = cancelSlot
				local armed = armedCancel == def.id
				local slot = if cancelSlot == "add" then row.add else row.pay
				local face = if cancelSlot == "add" then row.addFace else row.payFace
				slot.Visible = true
				if cancelSlot == "pay" then
					row.paid.Visible = false
				end
				face.Text = if armed then (if plan.short then Strings.SHIP_CANCEL_SURE_SHORT else Strings.SHIP_CANCEL_SURE) else (if plan.short then Strings.SHIP_CANCEL_SHORT else Strings.SHIP_CANCEL)
				recolorButton(slot, if isPending("ModuleCancel", def.id) then Theme.Rarity.Common else Theme.Colors.Close)
			end

			local progress = if state then Economy.progressAt(def, state, speed, now) else 0
			setFill(row, progress)
			row.status.TextColor3 = Builder.consoleInk(Theme.Colors.White)
			if ahead then
				if ModuleQueue.IsQueued(profile, worldId, index) then
					row.status.Text = if plan.short then Strings.SHIP_QUEUED_SHORT else Strings.SHIP_QUEUED
				else
					row.status.Text = if plan.short then Strings.SHIP_QUEUE_OPEN_SHORT else Strings.SHIP_QUEUE_OPEN
				end
			elseif not state or not Economy.gatesPaid(def, state) then
				row.status.Text = if plan.short then Strings.SHIP_WAITING_SHORT else Strings.SHIP_WAITING
			elseif progress >= 1 then
				row.status.Text = Strings.SHIP_DONE
			else
				row.status.Text = Strings.SHIP_ASSEMBLING:format(formatTime(Economy.secondsLeft(def, state, speed, now)))
			end
			row.crew.Text = Strings.SHIP_CREW_SPEED:format(("%.1f"):format(speed))
			if Flags.FieldHud then
				-- Row status from the server-backed state (FieldPolicy.ModuleState); currency and parts stay separate above.
				local label, _, canCancel = FieldPolicy.ModuleState({
					done = false,
					building = state ~= nil and state.started,
					queued = ahead and ModuleQueue.IsQueued(profile, worldId, index),
					paid = scrapDone,
					canCancel = cancelSlot ~= nil,
					materialsFull = not partsMissing,
					locked = false,
				})
				local text: string
				if label == "Assembling" then
					text = row.status.Text -- keeps the live time left
				elseif label == "Queued" then
					text = Strings.SHIP_STATE_QUEUED .. (if plan.short then "" else ": " .. Strings.SHIP_QUEUED)
				elseif label == "Ready" then
					text = Strings.SHIP_STATE_READY
				else
					text = Strings.SHIP_STATE_COLLECT
					local missingNow = def.keyCount - keyPaid
					local held = ModuleQueue.HeldHint(owned, missingNow, scrapDone)
					if held == "all_paid" then
						text = Strings.SHIP_STATE_HELD_ALL:format(missingNow)
					elseif held == "all_unpaid" then
						text = Strings.SHIP_STATE_HELD_PAY:format(missingNow)
					elseif held == "some" then
						text = Strings.SHIP_STATE_HELD_SOME:format(owned, missingNow)
					end
				end
				if canCancel and armedCancel == def.id then
					local refund = ModuleQueue.RefundPreview(profile, worldId, def.id)
					if refund then
						text = (if plan.short then Strings.SHIP_CANCEL_REFUND_SHORT else Strings.SHIP_CANCEL_REFUND):format(refundText(refund))
						revealInList(row.status)
					end
				end
				row.status.Text = text
				row.status.TextColor3 = Builder.consoleInk(if label == "Assembling" or label == "Queued" then Theme.Colors.Progress else Theme.Colors.Action)
			elseif armedCancel == def.id then
				local refund = ModuleQueue.RefundPreview(profile, worldId, def.id)
				if refund then
					row.status.Text = (if plan.short then Strings.SHIP_CANCEL_REFUND_SHORT else Strings.SHIP_CANCEL_REFUND):format(refundText(refund))
					revealInList(row.status)
				end
			end
			if Builder.console19C() and armedCancel ~= def.id then
				-- Round 19C: each part state says its own thing (Shared/ShipPartView); parts already carried keep their hint above.
				local note = cancelNotes[def.id]
				local view = ShipPartView.Of({
					locked = false,
					done = false,
					building = started,
					queued = ahead and ModuleQueue.IsQueued(profile, worldId, index),
					scrapCost = def.scrap,
					scrapPaid = scrapPaid,
					keyCount = def.keyCount,
					keyPaid = keyPaid,
					keysHeld = owned,
					secondsLeft = if started and state then Economy.secondsLeft(def, state, speed, now) else nil,
					cancelledRefund = if note and os.clock() < note.untilTime then note.text else nil,
				}, Builder.formatNumber, formatTime)
				local carrying = owned > 0 and partsMissing and (view.state == "unpaid" or view.state == "waitingParts")
				if not carrying and (not ahead or view.state == "cancelled") then
					local template: string = (Strings :: any)[view.statusKey]
					row.status.Text = if view.statusArg then template:format(view.statusArg) else template
				end
			end
		end
	end

	local help = helpLabel
	if help then
		help.Visible = helpShown
		if introShown and activeDef then
			help.Text = (if plan.short then Strings.SHIP_HELP_SHORT else Strings.SHIP_HELP):format(Builder.text("JOB_" .. activeDef.job))
			help.TextColor3 = helpColor or help.TextColor3
		elseif helpShown then
			local done = 0
			for _, def in ipairs(defs) do
				if Economy.isComplete(Economy.moduleState(profile, worldId, def.id)) then
					done += 1
				end
			end
			local fraction = FieldPolicy.ShipFraction(done, #defs, (ShipProgress.Weights :: { [number]: { number } })[worldId])
			help.Text = Strings.SHIP_PROGRESS:format(math.floor(fraction * 100 + 0.5)) .. "  " .. Strings.SHIP_STEP_TODO:format(math.min(done + 1, #defs), #defs)
			help.TextColor3 = Theme.Colors.Progress
			if subtitleText ~= nil and Builder.consoleOn() then
				help.Text = subtitleText -- the onboarding line (ShipScreen.SetSubtitle): the repair fitting and the next destination
			end
			if Builder.console19C() and activeDef then
				-- Round 19C: the line is read live, so it names the NEXT unfinished module (never one just installed) and what it needs
				local activeState = Economy.moduleState(profile, worldId, activeDef.id)
				local scrapLeft = math.max(0, activeDef.scrap - (if activeState then activeState.scrapPaid else 0))
				local partsLeft = math.max(0, activeDef.keyCount - (if activeState then activeState.keyPaid else 0))
				local nextWorld = Worlds[worldId + 1]
				if plan.short then
					help.Text = Strings.SHIP_NEXT_NEEDS_SHORT:format(Builder.text("MODULE_" .. activeDef.id), Builder.formatNumber(scrapLeft), partsLeft, materialName(activeDef.keyMaterial))
				else
					help.Text = Strings.SHIP_NEXT_NEEDS:format(Builder.text("MODULE_" .. activeDef.id), Builder.formatNumber(scrapLeft), partsLeft, materialName(activeDef.keyMaterial))
						.. (if nextWorld then " " .. Strings.ONB_SHIP_DESTINATION:format(nextWorld.name) else "")
				end
			end
		end
		if Builder.consoleOn() and armedCancel == nil then
			help.TextColor3 = Theme.Console.Plum -- plum ink on the cream card, never green or white outlined type
			for _, child in ipairs(help:GetChildren()) do
				if child:IsA("UIStroke") then
					child.Enabled = false
				end
			end
		end
		-- Round 14, second Studio pass: the armed Cancel's amount on the row's own line still fell under the list's window on a short
		-- list, so the fixed line above the list says it too ("Tap again to cancel. You get back 2,000 Scrap") while the button is armed.
		local armedId = armedCancel
		if armedId then
			local refund = ModuleQueue.RefundPreview(profile, worldId, armedId)
			if refund then
				help.Visible = true
				help.Text = (if plan.short then Strings.SHIP_CANCEL_REFUND_SHORT else Strings.SHIP_CANCEL_REFUND):format(refundText(refund))
				help.TextColor3 = Theme.Colors.Action
			end
		end
	end
	if Flags.FieldHud then
		scrollField()
	else
		scrollToActive(activeIndex)
	end
	if stripSlot and stripShort ~= plan.short then
		refreshStrip() -- the strip's unlock line follows the panel's width
	end
	if completeLabel then
		-- "Walk to the ship and launch": never at home, where the server refuses a launch; the home has no modules,
		-- so its empty panel says where building happens instead
		local atHome = Place.IsHome()
		completeLabel.Text = if atHome then (if plan.short then Strings.SHIP_HOME_SHORT else Strings.SHIP_HOME) else (if plan.short then Strings.SHIP_COMPLETE_SHORT else Strings.SHIP_COMPLETE)
		completeLabel.Visible = atHome or (activeIndex == nil and #defs > 0 and not Flags.FieldHud) -- FieldHud: the strip is the complete-ship call
	end
end

refreshRows = refresh

-- Build ----------------------------------------------------------------------

-- In a tall narrow window the HUD's menu column reaches into the centred panel and hides the Star Chart button's left end:
-- the panel slides right by what the column covers, and never off the screen. Wide screens leave it centred.
local function clearMenu(root: ScreenGui, body: Frame)
	local screen = root.AbsoluteSize
	if screen.X <= 0 or screen.Y <= 0 then
		return
	end
	local half = math.min(PANEL_W, PANEL_H * PANEL_ASPECT * screen.Y / screen.X) / 2 -- the panel's half width, of the screen
	local covered = Builder.menuRight(screen) + Theme.Menu.Gap - (0.5 - half)
	local shift = math.clamp(covered, 0, math.max(0, 0.5 - half - Theme.Margin))
	body.Position = UDim2.fromScale(0.5 + shift, Panels.Shell.Top)
end

local function build()
	if gui then
		return
	end
	local root = Builder.screen("ShipScreen", 20)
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
	backdrop.Selectable = not Flags.FieldHud -- a gamepad's selection never lands on the whole-screen dim
	backdrop.Parent = root
	backdrop.Activated:Connect(function()
		if Builder.strayTap() then
			return -- the tail of a mash on a button that just moved or vanished, not a tap on the dim
		end
		if Flags.FieldHud and os.clock() - lastActionAt < Panels.ShipField.DimQuietSeconds then
			return -- Round 16: a tap this soon after Pay, Add or their answer is a second tap on a control that changed, not a wish to leave
		end
		Builder.playSound(Sounds.Click)
		ShipScreen.Close()
	end)

	local body = Builder.blockPlate({
		parent = root,
		name = "Panel",
		color = Theme.Colors.Panel,
		aspect = PANEL_ASPECT,
		rows = Builder.blockPanelRows(PANEL_H), -- a cream block plate at the panel cell (UI Playbook "Screens after the HUD")
		quiet = true, -- one cream surface behind the text (Clean UI pass)
		position = UDim2.fromScale(0.5, Panels.Shell.Top), -- below the Scrap pill, which ends at Top; the band is inside the panel
		size = UDim2.fromScale(PANEL_W, PANEL_H),
		anchor = Vector2.new(0.5, 0),
		zIndex = 2,
	})
	panel = body
	if Flags.FieldHud then
		-- Round 16: the plate is a plain Frame and a Frame that is not Active lets a tap fall through to the dim behind it, which closes
		-- the panel. A tap on a row's text, a Paid chip or the gap a Pay button left must stay on the panel.
		body.Active = true
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		clearMenu(root, body)
	end)

	-- The header band: gold, the Ship icon, "Modules n / m" and "Crew xn" pills (refresh), the red X.
	header = Builder.panelHeader(body, { panelId = "Ship", panelAspect = PANEL_ASPECT, panelHeight = PANEL_H }, function()
		ShipScreen.Close()
	end)

	helpLabel = Builder.label({
		parent = body,
		name = "Help",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(Theme.Margin, HELP_Y),
		size = UDim2.fromScale(HELP_W, HELP_H),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = Builder.blockTop(body),
	})
	if Builder.console19C() and helpLabel then
		local inset = Instance.new("UIPadding") -- the intro starts at the module rows' text margin, not at the panel's edge
		inset.PaddingLeft = UDim.new(Panels.ShipField.PadX, 0)
		inset.Parent = helpLabel
	end
	if helpLabel then
		helpColor = helpLabel.TextColor3
		helpLabel.TextTruncate = Enum.TextTruncate.AtEnd -- never a sentence that just stops
	end

	-- The next-stop strip's box, above the footer; refreshStrip builds the card into it.
	stripSlot = Builder.frame({
		parent = body,
		name = "NextStop",
		position = UDim2.fromScale(Theme.Margin, plan.stripY),
		size = UDim2.fromScale(1 - Theme.Margin * 2, STRIP_H),
		zIndex = Builder.blockTop(body),
	})
	if Flags.FieldHud and stripSlot then
		stripSlot.Visible = false -- the one-line strip below takes its place
	end

	-- The module list: a ScrollingFrame whose canvas is as tall as the rows' pixel floors need (layoutPlan; one frame tall at any size
	-- that fits them). Rows scale against the canvas.
	local rowsFrame = Instance.new("ScrollingFrame")
	rowsFrame.Name = "Modules"
	rowsFrame.BackgroundTransparency = 1
	rowsFrame.BorderSizePixel = 0
	rowsFrame.Position = UDim2.fromScale(Theme.Margin, LIST_Y_BARE)
	rowsFrame.Size = UDim2.fromScale(1 - Theme.Margin * 2, 0.5)
	rowsFrame.ZIndex = Builder.blockTop(body)
	rowsFrame.ScrollingDirection = Enum.ScrollingDirection.Y
	rowsFrame.CanvasSize = UDim2.fromScale(0, 1)
	rowsFrame.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	rowsFrame.ScrollBarThickness = 0
	rowsFrame.ScrollBarImageColor3 = Theme.Colors.Trough
	rowsFrame.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	rowsFrame.Parent = body
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(ROW_GAP, 0)
	layout.Parent = rowsFrame
	list = rowsFrame
	listLayout = layout

	local complete = Builder.label({
		parent = body,
		name = "Complete",
		text = Strings.SHIP_COMPLETE,
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(FOOTER_W + 2 * Theme.Margin, 1 - Theme.Margin), -- between the Star Chart and Optimize buttons
		size = UDim2.fromScale(1 - 2 * FOOTER_W - 4 * Theme.Margin, 0.1),
		anchor = Vector2.new(0, 1),
		color = Theme.Colors.Featured,
		xAlign = Enum.TextXAlignment.Left,
		zIndex = Builder.blockTop(body),
	})
	complete.Visible = false
	completeLabel = complete

	-- Star Chart, bottom left: closes this screen and opens the chart. Mirrors Optimize on the right.
	starChartButton = Builder.blockButton({
		parent = body,
		name = "StarChart",
		text = Strings.STARCHART_OPEN,
		color = if Flags.FieldHud then Theme.Colors.Select else Theme.Colors.Featured, -- FieldHud: a secondary button, blue
		position = UDim2.fromScale(Theme.Margin, 1 - Theme.Margin),
		size = UDim2.fromScale(FOOTER_W, 0.1),
		anchor = Vector2.new(0, 1),
		textSize = Theme.TextSize.Label,
		rows = Theme.Block.MinRows,
		hit = true, -- the 44 px tap floor; the two hit areas are a panel apart
		zIndex = Builder.blockTop(body) + 1,
	}, function()
		Screens.Open("StarChart") -- closes the Ship screen on the way
	end)

	optimizeButton = Builder.blockButton({
		parent = body,
		name = "Optimize",
		text = Strings.OPTIMIZE,
		color = Theme.Colors.Select,
		position = UDim2.fromScale(1 - Theme.Margin, 1 - Theme.Margin),
		size = UDim2.fromScale(FOOTER_W, 0.1),
		anchor = Vector2.new(1, 1),
		textSize = Theme.TextSize.Label,
		rows = Theme.Block.MinRows,
		hit = true,
		zIndex = Builder.blockTop(body) + 1,
	}, function()
		ask("StationOptimize", nil)
	end)

	if Flags.FieldHud then
		-- The next-world strip (setLine and layoutField fill and place it): a dark block inked in the world's colour.
		local line = Builder.blockPlate({
			parent = body,
			name = "NextLine",
			color = Theme.Block.Trough,
			ink = Theme.Rarity.Common,
			cells = false,
			edges = true,
			position = UDim2.fromScale(Theme.Margin, 0.85),
			size = UDim2.fromScale(0.5, Panels.ShipField.FooterShare),
			zIndex = Builder.blockTop(body),
		})
		local top = Builder.blockTop(line)
		local thumb = Instance.new("ImageLabel")
		thumb.Name = "Thumb"
		thumb.BackgroundTransparency = 1
		thumb.BorderSizePixel = 0
		thumb.ScaleType = Enum.ScaleType.Crop
		thumb.ZIndex = top
		thumb.Visible = false
		thumb.Parent = line
		local nameLabel = Builder.label({
			parent = line,
			name = "Name",
			text = "",
			textSize = Theme.TextSize.Label,
			position = UDim2.fromScale(0.03, 0.12),
			size = UDim2.fromScale(0.7, 0.76),
			xAlign = Enum.TextXAlignment.Left,
			zIndex = top,
		})
		local chip = Builder.blockPlate({
			parent = line,
			name = "Chip",
			color = if Builder.console19C() then Theme.Console.CreamShade else Theme.Colors.Featured, -- 19C: "Next" is a status, not an amber button
			cells = false,
			rows = Theme.Block.MinRows,
			position = UDim2.fromScale(0.98, 0.5),
			size = UDim2.fromScale(0.22, 0.62),
			anchor = Vector2.new(1, 0.5),
			zIndex = top,
		})
		local chipLabel = Builder.label({
			parent = chip,
			name = "Text",
			text = Strings.SHIP_STRIP_NEXT,
			textSize = Theme.TextSize.Body,
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(0.86, 0.8),
			anchor = Vector2.new(0.5, 0.5),
			zIndex = Builder.blockTop(chip),
		})
		Builder.plain19C(chipLabel)
		local tap = Instance.new("TextButton")
		tap.Name = "Action"
		tap.AutoButtonColor = false
		tap.Text = ""
		tap.BackgroundTransparency = 1
		tap.BorderSizePixel = 0
		tap.Size = UDim2.fromScale(1, 1)
		tap.ZIndex = top + 4
		tap.Parent = line
		tap.Activated:Connect(function()
			Builder.playSound(Sounds.Click)
			onLineTap()
		end)
		line.Visible = false
		field = {
			line = line,
			thumb = thumb,
			name = nameLabel,
			chip = chip,
			chipLabel = chipLabel,
			window = nil,
			target = nil,
			openTarget = false,
			cta = false,
			key = "",
		}
	end

	-- A rotation or a resized window changes the panel's pixels: lay it out again while open.
	local camera = Workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh)
	end
	if Flags.FieldHud then
		root:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh)
	end
	-- Server pushes: redraw whenever the mirror changes (cheap while closed: refresh returns early).
	for _, topic in ipairs({ "modules", "inventory", "scrap", "rate" }) do
		State.OnChanged(topic :: State.Topic, refresh)
	end
	-- The strip's card follows the world, the codex, an outpost and the home (cheap while closed: it needs the screen open).
	for _, topic in ipairs({ "world", "codex", "outposts", "home", "visit" }) do
		State.OnChanged(topic :: State.Topic, function()
			if open then
				refreshStrip()
			end
		end)
	end
end

-- Public API -------------------------------------------------------------

-- Sets (or, with nil, clears) the subtitle line under the header; redraws at once while the panel is open.
function ShipScreen.SetSubtitle(text: string?)
	subtitleText = text
	if gui and gui.Enabled then
		refreshRows()
	end
end

function ShipScreen.IsOpen(): boolean
	return open
end

function ShipScreen.Open()
	build()
	local root, body = gui, panel
	if open or not root or not body then
		return
	end
	open = true
	if Flags.FieldHud then
		root.Enabled = true -- measured first, so the plan reads the gui's real size
	end
	refresh()
	refreshStrip()
	root.Enabled = true
	clearMenu(root, body)
	Builder.open(body)
	accumulator = 0
	if heartbeat then
		heartbeat:Disconnect()
	end
	heartbeat = RunService.Heartbeat:Connect(function(dt: number)
		accumulator += dt
		if accumulator < REFRESH_SECONDS then
			return
		end
		accumulator = 0
		refresh()
	end)
end

function ShipScreen.Close()
	if not open then
		return
	end
	open = false
	if heartbeat then
		heartbeat:Disconnect()
		heartbeat = nil
	end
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

function ShipScreen.Toggle()
	if open then
		ShipScreen.Close()
	else
		ShipScreen.Open()
	end
end

return ShipScreen
