--!strict
-- StarterPlayerScripts.Client.UI.PeddlerScreen: the Peddler's trade panel. A gold header, a calm "Here for"
-- time, and the visit's three offers (a fourth, the introductory one, for a player who has never bought) as a row of cards: a kind chip, the name, what it does, the
-- price and a Buy button that turns into a Sold chip once the server confirms. Every value shown is
-- read from the visit mirrored in State and the shared data tables; every Buy asks the server
-- (PeddlerBuy) and a refusal becomes a toast. Nothing here decides an outcome: the server pushes the
-- new Scrap and inventory, and an egg comes back as a GrantResult the bootstrap turns into a Reveal.
-- The look is block cells (UI Playbook "Screens after the HUD", Decisions B44): the panel a cream plate at the panel cell with
-- the gold header and the close; an offer card an edged white block whose ink is its accent, the kind chip and the Sold chip
-- flat blocks, Buy a flat block button.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Net = require(Shared:WaitForChild("Net"))
local Types = require(Shared:WaitForChild("types"):WaitForChild("Types"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local Lures = require(Shared:WaitForChild("data"):WaitForChild("Lures"))
local PowerUps = require(Shared:WaitForChild("data"):WaitForChild("PowerUps"))
local Peddler = require(Shared:WaitForChild("data"):WaitForChild("Peddler"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local PanelHeaderMath = require(Shared:WaitForChild("PanelHeaderMath"))
local Panels = require(Shared:WaitForChild("data"):WaitForChild("Panels"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Builder = require(script.Parent.Builder)
local Toast = require(script.Parent.Toast)
local ScrapGap = require(script.Parent.ScrapGap)
local State = require(script.Parent.Parent.State)

local PeddlerScreen = {}

type LureDef = { name: string, tier: number, scrap: number, zoneBonus: number }
type PowerUpDef = { name: string, seconds: number, effect: string, value: number, sellable: boolean }

local lureDefs: { [string]: LureDef } = Lures.Lures
local powerUpDefs: { [string]: PowerUpDef } = PowerUps

-- One offer card. Children are built once and refreshed in place.
type Card = {
	frame: Frame,
	chip: Frame,
	chipLabel: TextLabel,
	name: TextLabel,
	description: TextLabel,
	price: TextLabel,
	buy: Frame,
	sold: Frame,
}

-- Panel layout, as fractions of the panel. The header band (Builder.panelHeader) fills the top 0.149 and carries the "Here for"
-- time as its pill, so the offers row starts under it and the three cards sit centred in what is left. The shell makes the
-- panel taller, not wider: the aspect is the old 1.35 at the old height 0.78 held at the shell's, and the cards keep their px size.
local CARD_ASPECT = 0.52 -- width / height; three fit across the 1.35 panel with the gaps
local PANEL_H = Panels.Shell.Height -- the panel's height, of the screen
local PANEL_ASPECT = PanelHeaderMath.ShellAspect(1.35, 0.78, PANEL_H)
local ROW_H = 0.72 * 0.78 / PANEL_H -- the offers row, and so a card (it is as tall as the row): the old 0.72 of 0.78, so three still fit across
local ROW_Y = Panels.Shell.BodyTop + (1 - Theme.Margin - Panels.Shell.BodyTop - ROW_H) / 2 -- centred in what the band leaves
local CARD_GAP = 0.03 -- of the row width
local INTRO_SCALE = 0.74 -- the offers row shrinks to this share of its height while a fourth card (the intro offer) is shown, so four fit across
local NOTE_H = 0.06 -- the "he comes back every few minutes" line under the row, of the panel
local REFRESH_SECONDS = 1 -- the countdown line (and the visit-over check) refresh this often

local gui: ScreenGui? = nil
local panel: Frame? = nil
local header: Builder.PanelHeader? = nil -- the band (Builder.panelHeader): the countdown is its pill
local cards: { Card } = {}
local row: Frame? = nil -- the offers row (resized while the intro card is shown)
local open = false
local heartbeat: RBXScriptConnection? = nil
local accumulator = 0
local pending = false -- one server request in flight at a time
local bought: { [number]: boolean } = {} -- offer indices the server confirmed this visit
local visitEndsAt: number? = nil -- identifies the visit the bought set belongs to
local onGrant: ((Types.GrantResult) -> ())? = nil

-- Helpers ----------------------------------------------------------------

local function formatTime(seconds: number): string
	if seconds ~= seconds or seconds == math.huge then
		seconds = 0
	end
	local total = math.max(0, math.ceil(seconds))
	if total >= 3600 then
		return Strings.TIME_HM:format(total // 3600, (total % 3600) // 60)
	elseif total >= 60 then
		-- Whole minutes read "10m", not "10m 0s": the four-card row on a phone has room for three lines of 14 px text, no more.
		if total % 60 == 0 then
			return Strings.TIME_M:format(total // 60)
		end
		return Strings.TIME_MS:format(total // 60, total % 60)
	end
	return Strings.TIME_S:format(total)
end

-- Recolours a block button in place (its face and lip), keeping its text.
local function recolorButton(container: Frame, color: Color3)
	Builder.recolorBlockButton(container, color)
end

-- Recolours a card's accent: its ink and the kind chip's face.
local function recolorCard(card: Card, accent: Color3)
	Builder.setBlockInk(card.frame, accent)
	Builder.setBlockColor(card.chip, accent)
end

local function offerName(offer: Types.PeddlerOffer): string
	if offer.kind == "lure" then
		return Builder.text("LURE_" .. offer.id)
	elseif offer.kind == "powerUp" then
		return Builder.text("POWERUP_" .. offer.id)
	end
	return Builder.text("OFFER_" .. offer.id)
end

local function offerDescription(offer: Types.PeddlerOffer): string
	if offer.kind == "lure" then
		local def = lureDefs[offer.id]
		return if def then Strings.SHOP_LURE_EFFECT:format(math.floor(def.zoneBonus * 100)) else ""
	elseif offer.kind == "powerUp" then
		local def = powerUpDefs[offer.id]
		local duration = formatTime(if def then def.seconds else 0)
		return Builder.text("POWERUP_DESC_" .. offer.id):format(duration)
	elseif offer.kind == "scrap" then
		return Strings.PEDDLER_SCRAP_DESC:format(Builder.formatNumber(offer.amount or 0))
	elseif offer.kind == "egg" then
		return Strings.PEDDLER_EGG_DESC:format(Builder.text("TIER_" .. (offer.tier or "Common")))
	end
	return ""
end

local function offerPrice(offer: Types.PeddlerOffer): string
	if offer.scrap == 0 then
		return Strings.PEDDLER_FREE
	end
	return Strings.SHOP_SCRAP_PRICE:format(Builder.formatNumber(offer.scrap))
end

-- The card's accent: eggs take their tier colour, the rest the colour of what they are.
local function offerAccent(offer: Types.PeddlerOffer): Color3
	if offer.kind == "egg" then
		return Builder.tierColor(offer.tier or "Common")
	elseif offer.kind == "powerUp" then
		return Theme.Colors.Select
	elseif offer.kind == "scrap" then
		return Theme.Colors.Featured
	end
	return Theme.Colors.Confirm
end

-- Server calls -------------------------------------------------------------

local function handleRefusal(index: number, reason: any)
	if reason == "AlreadyBought" then
		bought[index] = true
		Toast.Show(Strings.TOAST_PEDDLER_SOLD, Theme.Rarity.Common)
	elseif reason == "FreeClaimed" then
		bought[index] = true -- the day's free gift is taken (the profile says so, whatever server it was taken on)
		Toast.Show(Strings.TOAST_PEDDLER_FREE_DONE, Theme.Rarity.Common)
	elseif reason == "NotEnoughScrap" then
		-- How much more, never a bare refusal (TikTok batch 9 lesson 3).
		local visit = State.GetPeddler()
		local offer = if visit then visit.offers[index] else nil
		local held = if State.Has() then State.Get().scrap else 0
		local price = if offer then offer.scrap else nil
		ScrapGap.Show(price, held, Theme.Colors.Close)
	else
		print(("[%s] PeddlerBuy refused: %s"):format(Config.WorkingTitle, tostring(reason)))
	end
end

local refresh: () -> ()

-- Asks the server for offer `index`. Runs in its own thread: callers are taps. The server pushes
-- ScrapChanged and InventoryChanged itself; this toasts the answer and hands an egg's GrantResult on.
local function buy(index: number)
	if pending then
		return
	end
	local visit = State.GetPeddler()
	local offer = if visit then visit.offers[index] else nil
	if not offer then
		return
	end
	pending = true
	task.spawn(function()
		if offer.kind == "egg" then
			-- The server's announcement and the quest toasts land before AlienGranted; the quiet moment starts at the tap.
			-- A refused purchase needs nothing more: the moment just expires.
			Toast.QuietFor(Config.GrantRevealQuietSeconds)
		end
		local ok, reason, raw = Net.func("PeddlerBuy"):InvokeServer(index)
		pending = false
		if ok == true then
			bought[index] = true
			Toast.Show(Strings.TOAST_PEDDLER_BOUGHT:format(offerName(offer)), Theme.Colors.Confirm)
			refresh()
			local grant = raw :: Types.GrantResult?
			local callback = onGrant
			if grant and callback then
				callback(grant)
			end
		else
			handleRefusal(index, reason)
			refresh()
		end
	end)
end

-- Cards ---------------------------------------------------------------------

-- A white card: kind chip on top, name, description, price, and the Buy button (or the Sold chip
-- that stands in for it) along the bottom.
local function buildCard(parent: Frame, index: number): Card
	local frame = Builder.blockPlate({
		parent = parent,
		name = "Offer" .. index,
		size = UDim2.fromScale(1, 1),
		color = Theme.Colors.White,
		ink = Theme.Rarity.Common,
		cells = false,
		edges = true,
		aspect = CARD_ASPECT,
		rows = Builder.blockRows(ROW_H * PANEL_H), -- the HUD's cell on a card as tall as the offers row
		zIndex = 3,
	})
	frame.LayoutOrder = index

	local chip = Builder.blockPlate({
		parent = frame,
		name = "Kind",
		position = UDim2.fromScale(0.5, 0.04),
		size = UDim2.fromScale(0.84, 0.11),
		anchor = Vector2.new(0.5, 0),
		color = Theme.Rarity.Common,
		rows = Theme.Block.MinRows,
		cells = false,
		zIndex = Builder.blockTop(frame),
	})
	local chipLabel = Builder.label({
		parent = chip,
		name = "Text",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.92, 0.95),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(chip),
	})
	local name = Builder.label({
		parent = frame,
		name = "Name",
		text = "",
		textSize = Theme.TextSize.Label,
		-- Sized in lines at the 14 px floor on an SE phone's four-card row (a card about 155 px tall): the name two lines (0.19),
		-- the description three (0.28), the price one (0.11), all above the Buy button's top at 0.74 (Studio, 2026-12-20).
		position = UDim2.fromScale(0.04, 0.155),
		size = UDim2.fromScale(0.92, 0.19),
		zIndex = Builder.blockTop(frame),
	})
	local description = Builder.label({
		parent = frame,
		name = "Description",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.04, 0.345),
		size = UDim2.fromScale(0.92, 0.28),
		zIndex = Builder.blockTop(frame),
	})
	local price = Builder.label({
		parent = frame,
		name = "Price",
		text = "",
		textSize = Theme.TextSize.Label,
		color = Builder.consoleInk(Theme.Colors.Featured),
		stroke = if Builder.consoleOn() then 0 else nil,
		position = UDim2.fromScale(0.05, 0.625),
		size = UDim2.fromScale(0.9, 0.11),
		zIndex = Builder.blockTop(frame),
	})

	local buy = Builder.blockButton({
		parent = frame,
		name = "Buy",
		text = Strings.PEDDLER_BUY,
		color = Theme.Colors.Confirm,
		position = UDim2.fromScale(0.5, 0.95),
		size = UDim2.fromScale(0.84, 0.21),
		anchor = Vector2.new(0.5, 1),
		textSize = Theme.TextSize.Label,
		rows = Theme.Block.MinRows,
		cells = false,
		zIndex = Builder.blockTop(frame),
	}, function()
		buy(index)
	end)

	local sold = Builder.blockPlate({
		parent = frame,
		name = "Sold",
		position = UDim2.fromScale(0.5, 0.95),
		size = UDim2.fromScale(0.84, 0.19),
		anchor = Vector2.new(0.5, 1),
		color = Theme.Rarity.Common,
		rows = Theme.Block.MinRows,
		cells = false,
		zIndex = Builder.blockTop(frame),
	})
	Builder.label({
		parent = sold,
		name = "Text",
		text = Strings.PEDDLER_SOLD,
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.86, 0.75),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(sold),
	})
	sold.Visible = false

	return {
		frame = frame,
		chip = chip,
		chipLabel = chipLabel,
		name = name,
		description = description,
		price = price,
		buy = buy,
		sold = sold,
	}
end

-- Refresh ----------------------------------------------------------------------

-- The countdown pill; when the visit is over the screen closes and says so.
local function refreshCountdown()
	local band = header
	if not open or not band then
		return
	end
	local visit = State.GetPeddler()
	local left = if visit then visit.endsAt - State.Now() else 0
	if not visit or left <= 0 then
		PeddlerScreen.Close()
		Toast.Show(Strings.PEDDLER_GONE, Theme.Rarity.Common)
		return
	end
	band.setPills({ { formatTime(left) } })
end

refresh = function()
	if not open or not State.Has() then
		return
	end
	local visit = State.GetPeddler()
	if visit and visit.endsAt ~= visitEndsAt then
		-- A new visit: nothing is sold yet.
		visitEndsAt = visit.endsAt
		bought = {}
	end
	local profile = State.Get()
	local strip = row
	if strip then
		-- Four cards (the intro offer) need a shorter row to fit across; the row stays centred where it was.
		local shown = if visit then #visit.offers else Peddler.OffersPerVisit
		local scale = if shown > Peddler.OffersPerVisit then INTRO_SCALE else 1
		strip.Size = UDim2.fromScale(1 - Theme.Margin * 2, ROW_H * scale)
		strip.Position = UDim2.fromScale(Theme.Margin, ROW_Y + ROW_H * (1 - scale) / 2)
	end
	for index, card in ipairs(cards) do
		local offer: Types.PeddlerOffer? = if visit then visit.offers[index] else nil
		if not offer then
			card.frame.Visible = false
			continue
		end
		card.frame.Visible = true
		recolorCard(card, offerAccent(offer))
		card.chipLabel.Text = if index > Peddler.OffersPerVisit then Strings.PEDDLER_KIND_INTRO else Builder.text("PEDDLER_KIND_" .. offer.kind)
		card.name.Text = offerName(offer)
		card.description.Text = offerDescription(offer)
		card.price.Text = offerPrice(offer)
		local isSold = bought[index] == true
		card.buy.Visible = not isSold
		card.sold.Visible = isSold
		local affordable = profile.scrap >= offer.scrap
		recolorButton(card.buy, if affordable then Theme.Colors.Confirm else Theme.Rarity.Common)
	end
	refreshCountdown()
end

-- Build ----------------------------------------------------------------------

local function build()
	if gui then
		return
	end
	local root = Builder.screen("PeddlerScreen", 20)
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
		PeddlerScreen.Close()
	end)

	local body = Builder.blockPlate({
		parent = root,
		name = "Panel",
		color = Theme.Colors.Panel,
		aspect = PANEL_ASPECT,
		rows = Builder.blockPanelRows(PANEL_H), -- a cream block plate at the panel cell (UI Playbook "Screens after the HUD")
		quiet = true, -- one cream surface behind the text (Clean UI pass)
		position = UDim2.fromScale(0.5, Panels.Shell.Top), -- below the Scrap pill, which ends at Top; the band is inside the panel
		size = UDim2.fromScale(0.8, PANEL_H),
		anchor = Vector2.new(0.5, 0),
		zIndex = 2,
	})
	panel = body

	-- The header band: gold for the Peddler, the shop icon, the "Here for 1:30" pill (refreshCountdown), the red X.
	header = Builder.panelHeader(body, { panelId = "Peddler", panelAspect = PANEL_ASPECT, panelHeight = PANEL_H }, function()
		PeddlerScreen.Close()
	end)

	-- The offer row: three aspect-fit cards centred, built once and refreshed in place.
	local offersRow = Builder.frame({
		parent = body,
		name = "Offers",
		position = UDim2.fromScale(Theme.Margin, ROW_Y),
		size = UDim2.fromScale(1 - Theme.Margin * 2, ROW_H),
		zIndex = Builder.blockTop(body),
	})
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(CARD_GAP, 0)
	layout.Parent = offersRow
	row = offersRow
	cards = {}
	for index = 1, Peddler.OffersPerVisit + 1 do -- the last card is the intro offer, shown only when the server sent it
		table.insert(cards, buildCard(offersRow, index))
	end
	-- A calm line under the offers: he comes back, so nothing here is a last chance.
	Builder.label({
		parent = body,
		name = "Note",
		text = Strings.PEDDLER_INTRO_LINE,
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, ROW_Y + ROW_H + 0.004),
		size = UDim2.fromScale(1 - Theme.Margin * 2, NOTE_H),
		anchor = Vector2.new(0.5, 0),
		zIndex = Builder.blockTop(body),
	})

	-- Server pushes: redraw whenever the mirror changes (cheap while closed: refresh returns early).
	for _, topic in ipairs({ "peddler", "scrap", "inventory" }) do
		State.OnChanged(topic :: State.Topic, refresh)
	end
end

-- Public API -------------------------------------------------------------

function PeddlerScreen.IsOpen(): boolean
	return open
end

function PeddlerScreen.Open()
	build()
	local root, body = gui, panel
	if open or not root or not body then
		return
	end
	open = true
	refresh()
	if not open then
		return -- the visit was already over: refresh closed the screen
	end
	root.Enabled = true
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
		refreshCountdown()
	end)
end

function PeddlerScreen.Close()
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

function PeddlerScreen.Toggle()
	if open then
		PeddlerScreen.Close()
	else
		PeddlerScreen.Open()
	end
end

-- The bootstrap's hook for an egg: the server's GrantResult for a bought alien, to show as a Reveal.
function PeddlerScreen.OnGrant(callback: (Types.GrantResult) -> ())
	onGrant = callback
end

return PeddlerScreen
