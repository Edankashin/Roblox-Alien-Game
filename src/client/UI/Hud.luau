--!strict
-- StarterPlayerScripts.Client.UI.Hud: the always-on HUD, the quiet one (docs/vault/05-ui-design/Clean-UI-Pass.md, package A). The Scrap
-- pill top-left (icon + rolling number) with the Scrap-per-minute line under it; the goal plate top centre under the compass strip: the
-- ship bar (tap opens the ship panel) with, joined under it, the objective line (UI/TutorialHint); the place chip top-right (the biome,
-- then "Day · Rain") with the one event chip under it (a running Rush or Shower, a countdown, a standing event or luck, by Shared/HudStages.EventSlot; a tap opens
-- Quests) and the Friend Boost chip under that; and the contextual action button bottom-right that shows "Catch!" near a wild alien.
-- A dumb view: every value shown is pushed in by the bootstrap from server state; nothing here computes anything that matters.
-- Three rules keep it quiet. (1) While a panel is open (UI/Screens, polled) the whole HUD hides, the Scrap pill included (the Shop's
-- band says the balance; a price line says what is missing), and comes back with no pop. (2) SetMenuVisible(false) (a capture, a reveal) hides the goal plate, the chips and the left column, so the capture bar is alone
-- with the Scrap pill. (3) A new player earns the elements: SetStage(step) shows the Shop, the Menu, the ship bar, the place chip and
-- the event chip at the steps data/Tutorial HudStages names (Shared/HudStages), each popping once as it appears; a finished tutorial
-- shows them all, no pops. A line that would read zero (Friend Boost +0%, luck x1.0) is hidden, not dimmed.
-- The left edge holds two buttons (Decision B53): the Shop on its own (it earns money, so it stays in view) and the Menu under it.
-- The Menu drops a panel of full-width rows, one per other screen (Aliens, Codex, Ship, Quests, Gifts, Mail, Settings, the
-- Leaderboard and whatever else is added with AddMenuRow), each an icon that depicts the screen and its name; a row's red count
-- (claimable now, never "new to read") adds up on the Menu button.
-- The look is block cells (Decisions B44, Decide-Now 43, the "HUD in block cells" board): every plate, chip and button is a
-- Builder.blockPlate or Builder.blockButton (square cells, stepped corners, navy ink, a lit top row, grout), icons are the pixel
-- icons of data/PixelIcons (16 by 16 for the Menu's). The numbers are data/Hud; the arithmetic is Shared/HudStages.

local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Types = require(Shared:WaitForChild("types"):WaitForChild("Types"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local MenuData = require(Shared:WaitForChild("data"):WaitForChild("Menu"))
local MenuMath = require(Shared:WaitForChild("MenuMath"))
local HudData = require(Shared:WaitForChild("data"):WaitForChild("Hud"))
local HudStages = require(Shared:WaitForChild("HudStages"))
local ActiveBonusData = require(Shared:WaitForChild("data"):WaitForChild("ActiveBonus"))
local ActiveBonusMath = require(Shared:WaitForChild("ActiveBonusMath"))
local Modules = require(Shared:WaitForChild("data"):WaitForChild("Modules"))
local FieldData = require(Shared:WaitForChild("data"):WaitForChild("FieldHud"))
local ShipProgress = require(Shared:WaitForChild("data"):WaitForChild("ShipProgress"))
local FieldHudMath = require(Shared:WaitForChild("FieldHudMath"))
local FieldPolicy = require(Shared:WaitForChild("FieldPolicy"))
local ConsoleData = require(Shared:WaitForChild("data"):WaitForChild("ConsoleHud"))
local Builder = require(script.Parent.Builder)
local ConsoleKit = require(script.Parent.ConsoleKit)
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))
local Screens = require(script.Parent.Screens)
local State = require(script.Parent.Parent.State)

local Hud = {}

local SHIP_FILL_SECONDS = 0.4 -- the ship bar's fill eases to a new value over this
local TICK_WIDTH = 0.004 -- milestone tick marks, as a fraction of the bar width
local DEFAULT_TICK_WORLD = 1 -- every player starts here; SetShipTicks replaces these once the profile is in
local FLY_SIZE = Vector2.new(0.2, 0.08) -- a flying "+N" label, in screen Scale
local FLY_SHRINK = 0.7 -- it ends this fraction of its start size at the pill
local FLY_FADE_SECONDS = 0.15 -- then fades out over this
local FLY_FALLBACK_Y = 0.9 -- where a "+N" starts (bottom centre) while the action button is hidden
local FLY_ZINDEX = 20 -- over every other HUD element

local gui: ScreenGui? = nil
local menuGui: ScreenGui? = nil -- the icon stack sits above modal dims (MENU_DISPLAY_ORDER) so panels can be switched
local scrapPill: Frame? = nil
local setScrapValue: ((number) -> ())? = nil
local clockLabel: TextLabel? = nil
local clockChip: Frame? = nil
local biomeLabel: TextLabel? = nil
local menuButtons: { [string]: Frame } = {} -- the left-edge buttons by id: the Shop, and the Menu
local menuCount = 0 -- standalone buttons added with AddMenuButton (the Shop, Aliens); the Menu button sits in the slot after them
local slotIndex: { [Frame]: number } = {} -- each standalone slot's place in the column (layoutLeft moves them under the pill)
local leftColumn: HudStages.LeftColumn = HudStages.LeftColumn(0, 0) -- where the top-left stack starts (layoutLeft: the inset moves it)

local CLOCK_ASPECT = 4.2 -- the place chip's shape (it was the clock chip's); data/Hud Chips gives its height and where it stands

local MENU_DISPLAY_ORDER = 25 -- above the modal screens (20) and their backdrops, below reveals (30) and toasts (40)
-- The left column starts at leftColumn.columnTop, under the Scrap pill and its rate line (data/Hud Left, HudStages.LeftColumn): with no
-- inset 0.19, lower under Roblox's top bar.
local MENU_SLOT = Theme.Menu.SlotH -- vertical space per button: the square button plus its label
local MENU_BUTTON = 0.095 -- square button height (width follows through the aspect constraint)
local MENU_BUTTON_ROWS = 6 -- its face is six cells a side: a plain rounded square, not the three-cell plus the corner cuts left
local MENU_LEFT = Theme.Menu.Left
local MENU_BADGE_SIZE = 0.34 -- the left buttons' notification dot, as a fraction of the button
local MENU_ID = "Menu" -- the drop-down's button: id, label (MENU_Menu) and icon
local MENU_SLOT_INDEX = 2 -- the Menu button's slot: under the Shop (slot 0) and Aliens (slot 1, Decide-Now 54a)
local BESIDE_GAP = 0.15 -- the gap between the Shop and the offer beside it, as a fraction of the Shop slot's width
local MENU_CUE_ROWS = 3 -- the "More" cue is a flat block: the fewest rows a stepped corner takes
local MENU_LAYER = 3 -- the drop-down's panel sits over its outside-tap layer (1) and the left buttons (2)
local MENU_INK_SLACK = 1.15 -- the panel's scroll window is inset by its ink (Theme.Block.Ink cells) times this, so a row never touches the ink
local MENU_ROW_LIFT = 0.12 -- a row's face is the trough lightened this much; a press or a hover lightens it once more
local MENU_ROW_PRESS = 0.12
local MENU_ROW_GAP_X = 0.03 -- space round a row's icon tile and label, as a fraction of the row's width
local MENU_LABEL_RIGHT = 0.2 -- the row's right edge kept clear for its count
local MENU_BADGE_FIT = 0.3 -- a row's count block, as a fraction of the row's width at most (its aspect keeps it square)
-- Round 18 (Flags.Round18 with Flags.FieldHud): the console pieces. The old action button, ship bar, place chip and rail stay built and
-- hidden; the pills below replace them. ScreenGui "HUD" > Panel > "ConsoleCatch" (the catch pill), ScreenGui "Menu" > "ConsoleMenu"
-- (the Menu pill, keyboard and gamepad only), ScreenGui "HUD" > "ScrapPill" (the Scrap counter, now a console panel).
type ConsoleParts = { on: boolean, catch: ConsoleKit.Pill?, menu: ConsoleKit.Pill?, target: string?, hide: () -> () }
local console: ConsoleParts = {
	on = (require(Shared:WaitForChild("data"):WaitForChild("Flags")) :: any).Round18 == true and (require(Shared:WaitForChild("data"):WaitForChild("Flags")) :: any).FieldHud == true, -- Round18 with FieldHud
	catch = nil,
	menu = nil,
	target = nil, -- the nearest eligible alien's display name, told by Hud.SetActionTarget
	hide = function() end,
}
local actionButton: Frame? = nil
local actionFace: TextButton? = nil
local actionHint: { plate: Frame, label: TextLabel }? = nil -- Field HUD: the key or pad button badge on the action button (buildActionButton)
local breathe: Tween? = nil
local onAction: (() -> ())? = nil
local lastScrap = 0
local shipValue: NumberValue? = nil -- the fill (0 to 1) the bar shows; tweened, and the block bar follows it
local shipLabel: TextLabel? = nil
local shipNeedText: string? = nil -- Field HUD: the ship's next need, shown on the objective card in place of the percent line (Hud.SetShipNeed)
local shipTicks: Frame? = nil
local shipTween: Tween? = nil
local onShipTapped: (() -> ())? = nil
local rateLabel: TextLabel? = nil
local panelGroup: Frame? = nil -- everything on the HUD but the Scrap pill: it hides while a panel is open (applyVisibility)
local edgeGroup: Frame? = nil -- the goal plate and the chips, inside panelGroup: they also hide with SetMenuVisible(false)
local shipBar: Frame? = nil -- the goal plate's bar (the objective line is UI/TutorialHint's)
local eventChip: Frame? = nil -- the one event chip
local eventLabel: TextLabel? = nil
local eventBlock: Frame? = nil -- the green block on its right (the luck multiplier, the Rush score, the overlay)
local eventBlockLabel: TextLabel? = nil
local eventBanner: { text: string, subtitle: string?, chip: string?, live: boolean }? = nil -- what SetEventBanner last said, nil when nothing runs
local eventCountdown: string? = nil -- the chip's line while a Rush or a shower is due (SetEventCountdown)
local luckShown = false -- luck is not exactly x1.0 (MenuMath.LuckShown)
local luckLine = "" -- "Luck x2.0"
local friendChip: Frame? = nil
local boostChip: Frame? = nil -- the active-play bonus chip (data/ActiveBonus): shows while the crew boost is on
local boostLabel: TextLabel? = nil
local friendLabel: TextLabel? = nil
local friendCountShown = 0
local onFriendChipTapped: (() -> ())? = nil

-- Field HUD trial (data/Flags.FieldHud, Round 14; EnableField / DisableField below). All of it is inert while fieldOn is false.
local fieldOn = false
local fieldState: any = nil -- UI/FieldState, required only when the trial is enabled
local fieldUnlisten: (() -> ())? = nil
local fieldMode: FieldPolicy.Mode = "explore"
local railFull = true -- the rail shows Aliens, Ship and Menu; false: the Menu alone, carrying Aliens and Ship
local shipRail: Frame? = nil -- the rail's Ship slot, built by EnableField
local fieldRowIds: { string } = {} -- rows EnableField added (removed again by DisableField)
local fieldShopSeen = false
local handlers: { [string]: () -> () } = {} -- every button's and row's own handler, so the rail and the Menu run the same ones
local colors: { [string]: Color3 } = {}
local sideIds: { string } = {}
local sideWanted: { [string]: boolean } = {} -- what SetSideButtonVisible last asked, shown on the HUD only without the Field rail
local buttonCounts: { [string]: number } = {}
local shipMarks: { number } = {}
local shipWeights: { number }? = nil -- data/ShipProgress Weights for the current world (the Ship panel's progress), nil: a plain share
local shipPercentRaw = 0
local refreshFieldRows: () -> () -- defined with the rows
local refreshActionHint: () -> () -- defined with the action button
local fieldRelayout: (() -> ())? = nil
local function fieldTouch()
	if fieldState then
		fieldState.Invalidate()
	end
end
local function menuSlotIndex(): number
	return if fieldOn and not railFull then 0 else MENU_SLOT_INDEX
end

-- The Menu drop-down: one row per screen in a scrolling panel that drops under the Menu button.
type Row = {
	id: string,
	frame: Frame, -- the row in the panel's canvas; layoutMenu sizes and places it
	plate: Frame, -- its face (lightened under a press)
	tile: Frame, -- the icon tile
	label: TextLabel,
	badge: Frame,
	badgeCount: TextLabel,
	count: number, -- what the badge shows now
	visible: boolean, -- a feature switched off hides its row (SetMenuRowVisible)
	fieldHide: boolean, -- Field HUD: the screen is on the rail, so its row is not shown too
}
local rows: { Row } = {} -- in the order added, which is the order shown
local rowById: { [string]: Row } = {}
local menuButton: Frame? = nil -- the Menu button (menuButtons.Menu)
local menuBackdrop: TextButton? = nil -- a clear layer under the panel: a tap outside closes the drop-down
local menuHolder: Frame? = nil -- the panel's clip: it shows only what has dropped
local menuSlide: Frame? = nil -- the panel itself, slid down into the holder on open
local menuScroll: ScrollingFrame? = nil
local menuCue: Frame? = nil -- "More": a pill at the window's foot while rows wait below it (a phone: the panel scrolls)
local menuOpen = false
local menuToken = 0 -- a newer open or close cancels an older close's hide
local refreshMenuCue: () -> () -- defined with layoutMenu
local layoutKey = "" -- the numbers layoutMenu last used: a call with the same ones does nothing

-- The goal plate and the chips (data/Hud: where they stand, and how tall on a short screen). The compass strip (UI/Compass: 0.006 to
-- 0.046, its line under it to 0.068) has the top edge; the ship bar stands under it at Goal.Top.
local FRIEND_CHIP_ASPECT = 5.5
local BANNER_ASPECT = 6 -- the event chip's shape
local EVENT_TEXT_WIDTH = 0.58 -- the event chip's line, of the chip, with the green block showing...
local EVENT_TEXT_WIDTH_FULL = 0.92 -- ...and without it
local EVENT_BLOCK = Vector2.new(0.3, 0.66) -- the green block, as fractions of the chip
local POP = 1.1 -- a newly shown element pops to this once

local SCRAP_ASPECT = 3.6
local CHIP_ASPECT = 4.2 -- the ship bar is never narrower than a chip of this shape at its height (HudStages.GoalSlots)
local ACTION_ASPECT = 2.3
local BADGE_ROWS = 3 -- a notification dot is a flat block this many cells tall (its stepped corners read at 12 px)
local ICON_ROWS = 3 -- and so is an icon square's placeholder

-- m:ss for the event chip's countdown ("Rush in 0:19").
local function formatCountdown(seconds: number): string
	if seconds ~= seconds or seconds == math.huge then
		seconds = 0
	end
	local total = math.max(0, math.ceil(seconds))
	return Strings.TIME_CLOCK:format(total // 60, total % 60)
end

-- Tween lengths shrink by Config.ReducedMotionFactor when reduced motion is on (Prefs folds the
-- profile toggle and the system switch together).
local function motionFactor(): number
	return if Prefs.ReducedMotion() then Config.ReducedMotionFactor else 1
end

-- A GuiObject's centre in a ScreenGui's Scale space, from the absolute layout.
local function centreScale(root: ScreenGui, target: GuiObject): (number, number)
	local screen = root.AbsoluteSize
	local centre = target.AbsolutePosition + target.AbsoluteSize / 2 - root.AbsolutePosition
	return centre.X / screen.X, centre.Y / screen.Y
end

-- An icon square: a holder with a flat block placeholder ("Back", in `color`) under whatever icon it shows. setSquareIcon fills it.
local function iconSquare(parent: Instance, position: UDim2, size: UDim2, color: Color3, zIndex: number): Frame
	local square = Builder.frame({
		parent = parent,
		name = "Icon",
		position = position,
		size = size,
		anchor = Vector2.new(0, 0.5),
		aspect = 1,
		zIndex = zIndex,
	})
	Builder.blockPlate({
		parent = square,
		name = "Back",
		color = color,
		aspect = 1,
		rows = ICON_ROWS,
		cells = false,
		zIndex = zIndex,
	})
	return square
end

-- Fills an icon square with the key's icon (Builder.blockIcon: the pixel icon first, else the uploaded pack image), replacing any
-- icon it held. The placeholder block hides while an icon shows; with no key, or no icon for it, the placeholder is what shows.
local function setSquareIcon(square: Frame, key: string?)
	local previous = square:FindFirstChild("IconImage")
	if previous then
		previous:Destroy()
	end
	local icon = if key
		then Builder.blockIcon({ parent = square, name = "IconImage", key = key, zIndex = square.ZIndex + Theme.Block.Layer.Content })
		else nil
	local back = square:FindFirstChild("Back")
	if back and back:IsA("GuiObject") then
		back.Visible = icon == nil
	end
end

-- The Scrap plate: a dark block plate (the board's) with the pixel Scrap cube and the rolling count. layoutLeft places it.
local function buildScrapPill(root: ScreenGui)
	local left = HudData.Left
	if console.on then
		-- Round 18 (O04): a console panel with the Scrap token (a gold bolt token, not the yellow square) and the number in plum.
		local panel = ConsoleKit.panel({
			parent = root,
			name = "ScrapPill",
			position = UDim2.fromScale(left.PillLeft, left.Top),
			size = UDim2.fromScale(left.PillWidth, left.PillHeight),
			aspect = SCRAP_ASPECT,
			lamps = false,
		})
		scrapPill = panel
		local faceShare = 1 - ConsoleData.Panel.LipShare
		local tokenSide = ConsoleData.Counter.TokenShare * faceShare
		local tokenX = 0.07
		local amountX = 0.34
		local ArtPictures = require(script.Parent.Art)
		if ArtPictures.Has("Scrap") then
			-- Round 19A: the picture token sits as far in from the left edge as it does from the face's top and bottom. Its subject
			-- covers FrameFill of the label, the label is TokenGrow of the holder, so the visible edge is computed back to the holder.
			local art = ConsoleData.Art
			local visible = tokenSide * art.TokenGrow * art.FrameFill -- the coin's height, of the panel's height
			local padY = (faceShare - visible) / 2 -- even padding, of the panel's height
			local padX = padY / SCRAP_ASPECT -- the same distance, of the panel's width
			local holderW = tokenSide / SCRAP_ASPECT
			tokenX = padX - holderW * ((1 - art.TokenGrow) / 2 + (1 - art.FrameFill) / 2 * art.TokenGrow)
			amountX = ConsoleData.Counter.ArtTextX
		end
		ConsoleKit.scrapToken(panel, tokenSide, UDim2.fromScale(tokenX, faceShare / 2), Vector2.new(0, 0.5), 5)
		local amount = ConsoleKit.text({
			parent = panel,
			name = "Amount",
			text = "0",
			position = UDim2.fromScale(amountX, (1 - ConsoleData.Panel.LipShare) / 2),
			size = UDim2.fromScale(0.6, 0.56),
			anchor = Vector2.new(0, 0.5),
			xAlign = Enum.TextXAlignment.Left,
			zIndex = 5,
			textSize = Theme.TextSize.Label,
		})
		setScrapValue = Builder.rolling(amount)
		return
	end
	local pill = Builder.blockPlate({
		parent = root,
		name = "ScrapPill",
		color = Theme.Block.Trough,
		aspect = SCRAP_ASPECT,
		position = UDim2.fromScale(left.PillLeft, left.Top),
		size = UDim2.fromScale(left.PillWidth, left.PillHeight),
	})
	scrapPill = pill
	local top = Builder.blockTop(pill)
	local icon = iconSquare(pill, UDim2.fromScale(0.06, 0.5), UDim2.fromScale(0.2, 0.6), Theme.Colors.Featured, top)
	setSquareIcon(icon, "Scrap")
	local number = Builder.label({
		parent = pill,
		name = "Amount",
		text = "0",
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(0.3, 0.5),
		size = UDim2.fromScale(0.64, 0.66),
		anchor = Vector2.new(0, 0.5),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = top,
	})
	setScrapValue = Builder.rolling(number)
end

-- The place chip, top right: a block plate with two lines, where the player is (the biome, or the visit label) and when ("Day · Rain");
-- gold by day, blue by night (SetClock). It keeps CLOCK_ASPECT; its height is data/Hud Chips.PlaceHeight (layoutRight puts it, with a
-- pixel floor on a short screen).
local function buildPlaceChip(parent: Instance)
	local chips = HudData.Chips
	local chip = Builder.blockPlate({
		parent = parent,
		name = "PlaceChip",
		color = Theme.Colors.Featured,
		aspect = CLOCK_ASPECT,
		position = UDim2.fromScale(chips.Right, chips.Top),
		size = UDim2.fromScale(chips.MaxWidth, chips.PlaceHeight),
		anchor = Vector2.new(1, 0),
	})
	local top = Builder.blockTop(chip)
	clockChip = chip
	biomeLabel = Builder.label({
		parent = chip,
		name = "Place",
		text = Strings.HUD_BIOME:format(Strings.BIOME_Meadow),
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(0.5, 0.1),
		size = UDim2.fromScale(0.9, 0.44),
		anchor = Vector2.new(0.5, 0),
		zIndex = top,
	})
	clockLabel = Builder.label({
		parent = chip,
		name = "Time",
		text = Strings.HUD_DAY,
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.55),
		size = UDim2.fromScale(0.9, 0.36),
		anchor = Vector2.new(0.5, 0),
		zIndex = top,
	})
end

-- A red notification block with a count on the button's top-right corner, hidden until SetBadge. `size` is its width as a
-- fraction of the button; a smaller button takes a bigger dot so its count stays readable.
local function addBadge(button: Frame, size: number)
	local badge = Builder.blockPlate({
		parent = button,
		name = "Badge",
		color = Theme.Colors.Close,
		aspect = 1,
		rows = BADGE_ROWS,
		cells = false,
		position = UDim2.fromScale(0.98, 0.02),
		size = UDim2.fromScale(size, size),
		anchor = Vector2.new(0.8, 0.2),
		zIndex = 5,
	})
	Builder.label({
		parent = badge,
		name = "Count",
		text = "",
		textSize = Theme.TextSize.Min,
		size = UDim2.fromScale(0.9, 0.9),
		position = UDim2.fromScale(0.5, 0.5),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(badge),
	})
	badge.Visible = false
end

-- A left-edge button (the Shop, the Menu): a plain chunky block square with its label beneath, in slot `index` of the column. The face
-- shows the id's pixel icon (data/PixelIcons); while an id has none it shows the MENU_GLYPH_<id> glyph.
-- `beside`: a slot to stand to the right of (the Starter Pack offer beside the Shop, Decide-Now B53a); the new slot is a child of
-- it at its own size, so it follows the Shop's real width whatever the aspect constraint left it.
local function buildMenuButton(
	root: ScreenGui,
	id: string,
	color: Color3,
	index: number,
	onClick: () -> (),
	beside: Frame?
): Frame
	local label = Builder.text("MENU_" .. id)
	local glyph = Builder.text("MENU_GLYPH_" .. id)
	local slot = if beside
		then Builder.frame({
			parent = beside,
			name = "Menu_" .. id,
			position = UDim2.fromScale(1 + BESIDE_GAP, 0),
			size = UDim2.fromScale(1, 1),
			zIndex = 2,
		})
		else Builder.frame({
			parent = root,
			name = "Menu_" .. id,
			position = UDim2.fromScale(MENU_LEFT, leftColumn.columnTop + index * MENU_SLOT),
			size = UDim2.fromScale(Theme.Menu.SlotW, MENU_SLOT),
			aspect = Theme.Menu.Aspect,
			zIndex = 2, -- over the drop-down's outside-tap layer, under its panel
		})
	if not beside then
		slotIndex[slot] = index
	end
	local button = Builder.blockButton({
		parent = slot,
		name = "Button",
		text = if glyph == "MENU_GLYPH_" .. id then string.upper(string.sub(label, 1, 1)) else glyph,
		icon = id,
		color = color,
		position = UDim2.fromScale(0.5, 0),
		size = UDim2.fromScale(1, MENU_BUTTON / MENU_SLOT),
		anchor = Vector2.new(0.5, 0),
		textSize = Theme.TextSize.Title,
		aspect = 1,
		rows = MENU_BUTTON_ROWS, -- six cells a side, so the corner cuts leave a rounded square, not a plus
		hit = true, -- about 36 px at iPhone SE height: the 44 px floor
	}, onClick)
	Builder.label({
		parent = slot,
		name = "Label",
		text = label,
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 1),
		size = UDim2.fromScale(1.3, 1 - MENU_BUTTON / MENU_SLOT),
		anchor = Vector2.new(0.5, 1),
	})
	addBadge(button, MENU_BADGE_SIZE)
	menuButtons[id] = button
	return button
end

-- The Menu drop-down ------------------------------------------------------------

-- Where the panel hangs, in screen Scale: beside the Menu button, its top level with the button's top (Decide-Now 54a, 2026-11-14).
-- With Aliens in the column the Menu is the third slot, and a panel under it would show two rows on an iPhone SE under Roblox's bar;
-- beside it, three whole rows fit there (tests/MenuMath.spec.luau). The slot is Theme.Menu.SlotH tall on a wide screen and shorter on
-- a tall one, and its aspect sets its width, so the left edge reads the screen.
-- Round 18: the Menu pill's bottom edge. Bottom right for keyboard and gamepad; on a touch screen Roblox's jump button owns that
-- corner (owner note on board E), so the pill stands on the right edge between the objective plate and the jump button.
local function consoleMenuBottom(): number
	return if UserInputService.TouchEnabled then ConsoleData.Menu.TouchBottom else ConsoleData.Menu.Bottom
end

local function dropTop(_screen: Vector2): number
	if console.menu then
		return consoleMenuBottom() - ConsoleData.Menu.Height -- Round 18: the drop-down rises from the Menu pill, bottom right
	end
	if fieldOn and not railFull then
		return leftColumn.columnTop -- the Field HUD's Menu alone stands in the first slot
	end
	return leftColumn.columnTop + MENU_SLOT * MENU_SLOT_INDEX
end

local function dropLeft(screen: Vector2): number
	local slotH = MenuMath.SlotHeight(MENU_SLOT, Theme.Menu.SlotW, Theme.Menu.Aspect, screen.X, screen.Y)
	return MENU_LEFT + MenuMath.SlotWidth(slotH, Theme.Menu.Aspect, screen.X, screen.Y) + Theme.Menu.Gap
end

-- The Menu button's red count: the rows' counts added up (a hidden row counts nothing), popped when the total grows.
local menuBadgeTotal = 0
local function refreshMenuBadge()
	local button = menuButton
	if not button then
		return
	end
	local counts: { [string]: number } = {}
	local hidden: { [string]: boolean } = {}
	for _, row in ipairs(rows) do
		counts[row.id] = row.count
		hidden[row.id] = not row.visible or row.fieldHide
	end
	local total = MenuMath.BadgeTotal(counts, hidden)
	local badge = button:FindFirstChild("Badge")
	if badge and badge:IsA("Frame") then
		badge.Visible = total > 0
		local label = badge:FindFirstChild("Count")
		if label and label:IsA("TextLabel") then
			label.Text = MenuMath.BadgeText(total)
		end
	end
	if total > menuBadgeTotal then
		Builder.pop(button, 1.15)
	end
	menuBadgeTotal = total
end

-- The "More" cue shows while the rows scroll and the last one is not yet in view.
function refreshMenuCue()
	local cue, scroll = menuCue, menuScroll
	if not cue or not scroll then
		return
	end
	local rest = scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y - scroll.CanvasPosition.Y
	cue.Visible = cue:GetAttribute("Scrolls") == true and rest > 2
end

-- The panel's left edge keeps right of Roblox's touch thumbstick (bottom left), as a fraction of the screen's width: the real
-- ThumbstickFrame's right edge plus ThumbGapPx, or the data's guess on a touch screen whose controls are not up yet; 0 with no touch.
local function thumbClear(screen: Vector2): number
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local touchGui = if playerGui then playerGui:FindFirstChild("TouchGui") else nil
	local stick = if touchGui then touchGui:FindFirstChild("ThumbstickFrame", true) or touchGui:FindFirstChild("DynamicThumbstickFrame", true) else nil
	if stick and stick.Name == "DynamicThumbstickFrame" and (require(Shared:WaitForChild("data"):WaitForChild("Flags")) :: any).Round19A == true then
		-- Round 19A: the dynamic thumbstick's frame is its whole touch zone (227 px of a 568 px phone), which left the two-column menu
		-- 90 px rows squeezed against the Menu pill. The list clears the stick that is drawn; its rows take their own taps.
		stick = stick:FindFirstChild("ThumbstickStart") or stick
	end
	if stick and stick:IsA("GuiObject") and stick.AbsoluteSize.X > 0 then
		return (stick.AbsolutePosition.X + stick.AbsoluteSize.X + MenuData.ThumbGapPx) / screen.X
	end
	if UserInputService.TouchEnabled then
		return MenuData.ThumbFallbackPx / screen.X
	end
	return 0
end

-- Sizes and places the panel and its rows from the screen: the panel hangs from the Menu slot, is as tall as its rows (up to the
-- bottom margin; past that the rows scroll), and each row is at least the 44 px tap floor tall. Does nothing when the numbers
-- have not changed since the last call.
local function layoutMenu()
	local root, holder, scroll = menuGui, menuHolder, menuScroll
	if not root or not holder or not scroll then
		return
	end
	local screen = root.AbsoluteSize
	if screen.X <= 0 or screen.Y <= 0 then
		return
	end
	local shown: { Row } = {}
	local ids: { string } = {}
	for _, row in ipairs(rows) do
		local on = row.visible and not row.fieldHide
		row.frame.Visible = on
		if on then
			table.insert(shown, row)
		end
	end
	-- most-used first (data/Menu Order); rows it does not name keep the order they were added in, after the named ones
	local rank: { [string]: number } = {}
	for index, id in ipairs(if fieldOn then FieldData.RowOrder else MenuData.RowOrder) do
		rank[id] = index
	end
	local added: { [Row]: number } = {}
	for index, row in ipairs(shown) do
		added[row] = index
	end
	table.sort(shown, function(a, b)
		local ra, rb = rank[a.id] or 1000, rank[b.id] or 1000
		if ra ~= rb then
			return ra < rb
		end
		return (added[a] or 0) < (added[b] or 0)
	end)
	for _, row in ipairs(shown) do
		table.insert(ids, row.id)
	end
	-- Round 19A (owner review: the open list overlapped the Menu pill and its last row): with the console pill the list ends above the pill
	-- on a keyboard or pad screen, and on a touch screen (the pill stands mid right) it stands left of the pill instead.
	local menuBottom = MenuData.Bottom
	local pillLeft = 1
	if console.menu and (require(Shared:WaitForChild("data"):WaitForChild("Flags")) :: any).Round19A == true then
		local pillH = math.max(ConsoleData.Menu.Height, ConsoleData.Menu.MinHeightPx / screen.Y)
		if UserInputService.TouchEnabled then
			pillLeft = ConsoleData.Menu.Right - math.max(ConsoleData.Menu.Width, ConsoleData.Menu.MinWidthPx / screen.X) - MenuData.PillGap
		else
			menuBottom = math.min(menuBottom, consoleMenuBottom() - pillH - MenuData.PillGap)
		end
	end
	local rowH = MenuMath.RowHeight(screen.Y, MenuData.RowHeight, MenuData.MinRowPx)
	local inkH = Theme.Block.Ink * Theme.Block.Cell * MENU_INK_SLACK
	-- Level with the Menu button's top, or higher where three whole rows would not fit under it (job 82: Roblox's bar is 58 px now)
	-- Where every row fits above the bottom margin (a tablet) the panel rises until none scrolls; where not (a phone) the rows tile in
	-- two columns (MenuMath.Columns, phone pass 2026-12-19) so most or all show, and the panel stands right of the thumbstick.
	local extra = 2 * inkH + MenuData.WholeRowSlack
	local cols = MenuMath.Columns(#shown, rowH, MenuData.RowGap, MenuData.Pad, menuBottom - extra, MenuData.TwoColumns)
	local lines = MenuMath.Lines(#shown, cols)
	local top = MenuMath.FitTop(dropTop(screen), menuBottom, lines, rowH, MenuData.RowGap, MenuData.Pad, extra)
		or MenuMath.DropTop(dropTop(screen), menuBottom, lines, rowH, MenuData.RowGap, MenuData.Pad, MenuData.MinWholeRows, extra)
	if Builder.console19C() and gui and gui.Parent and screen.Y > 0 then
		-- Round 19C: the list never starts against the objective plate; it keeps a gap below the lowest plate in the top half
		for _, objectiveName in ipairs({ "Tutorial", "ConsoleObjective" }) do
			local objective = gui.Parent:FindFirstChild(objectiveName)
			if objective and objective:IsA("ScreenGui") and objective.Enabled then
				for _, plate in ipairs(objective:GetChildren()) do
					if plate:IsA("GuiObject") and plate.Visible and plate.AbsoluteSize.Y > 0 then
						local bottom = (plate.AbsolutePosition.Y + plate.AbsoluteSize.Y - gui.AbsolutePosition.Y) / screen.Y
						if bottom < 0.5 then
							top = math.max(top, bottom + MenuData.PillGap)
						end
					end
				end
			end
		end
	end
	local window = MenuMath.Panel(lines, rowH, MenuData.RowGap, MenuData.Pad, menuBottom - top - 2 * inkH)
	if Builder.console19C() and window.scrolls then
		-- the rows' window ends under a whole row, never half way through one, with the "More" cue's lane under it
		local cueLane = MenuMath.CueLane(MenuData.CueHeight, rowH, MenuData.CueGap)
		window = MenuMath.Panel(lines, rowH, MenuData.RowGap, MenuData.Pad, MenuMath.WholeRowsWindow(window.height, rowH, MenuData.RowGap, MenuData.Pad, cueLane))
	end
	local height = if window.height > 0 then window.height + 2 * inkH else 0
	local width = if cols > 1
		then MenuMath.PanelWidth(screen.X, screen.Y, rowH, MenuData.ColumnAspect * cols, MenuData.TwoColumnMaxWidth)
		else MenuMath.PanelWidth(screen.X, screen.Y, rowH, MenuData.WidthAspect, MenuData.MaxWidth)
	local left = math.max(dropLeft(screen), thumbClear(screen))
	if console.menu then
		left = 1 - width - (1 - ConsoleData.Menu.Right)
		if pillLeft < 1 then
			left = math.max(pillLeft - width, thumbClear(screen))
		end
	end
	width = math.min(width, (if pillLeft < 1 then pillLeft else 1) - left - 0.01)
	local key = ("%s|%.5f|%.5f|%.5f|%.5f|%.5f|%.5f"):format(table.concat(ids, ","), rowH, top, width, height, screen.X / screen.Y, left)
	if key == layoutKey then
		return
	end
	layoutKey = key
	holder.Position = UDim2.fromScale(left, top)
	holder.Size = UDim2.fromScale(width, height)
	holder.Visible = menuOpen and height > 0
	if height <= 0 then
		return
	end
	-- the scroll window sits inside the panel's ink; its width in px follows from the panel's
	local inkW = inkH * screen.Y / (width * screen.X)
	scroll.Position = UDim2.fromScale(inkW, inkH / height)
	-- Round 19C: where the rows scroll, the "More" cue gets its own lane at the window's foot (MenuMath.CueLane) and the rows' window ends above it
	local lane = if Builder.console19C() and window.scrolls then MenuMath.CueLane(MenuData.CueHeight, rowH, MenuData.CueGap) else 0
	scroll.Size = UDim2.fromScale(1 - 2 * inkW, (window.height - lane) / height)
	-- A canvas scale is a share of the scrolling frame's PARENT, which is the window plus its ink: without this share every row drew 2.7 per cent
	-- too tall and the last whole one lost its bottom outline (seen 2026-12-28 at 568x320).
	scroll.CanvasSize = UDim2.fromScale(0, if Builder.console19C() then window.canvas * window.height / height else window.canvas)
	scroll.ScrollingEnabled = window.scrolls
	local cue = menuCue
	if cue then
		cue.AnchorPoint = Vector2.new(1, 1)
		cue.Position = UDim2.fromScale(1 - inkW - MenuData.CueRight, (inkH + window.height) / height - (if lane > 0 then 0.002 else 0.01)) -- bottom right: the rows' right edge is empty, so no label is covered
		cue.Size = UDim2.fromScale(MenuData.CueWidth, MenuData.CueHeight * rowH / height)
		cue:SetAttribute("Scrolls", window.scrolls)
		refreshMenuCue()
	end
	local scrollW = width * screen.X * (1 - 2 * inkW)
	local padX = MenuData.Pad * screen.Y / scrollW
	local colGap = if cols > 1 then MenuData.ColumnGap else 0
	-- Round 19C: a scrolling list keeps a gutter for its scrollbar and the rows' outside edge, so the right column's border is never cut
	local gutter = if Builder.console19C() then (MenuData.ScrollBarPx + 4) / scrollW else 0
	local cellW = (1 - 2 * padX - gutter - colGap * (cols - 1)) / cols -- a row's width, as a fraction of the window's
	local rowAspect = scrollW * cellW / (rowH * screen.Y) -- a row's width over its height, in px
	local tileW = MenuData.IconShare / rowAspect -- the icon tile is square: this share of the row's width
	local labelX = MENU_ROW_GAP_X + tileW + MENU_ROW_GAP_X
	for index, row in ipairs(shown) do
		local line = (index - 1) // cols + 1
		local column = (index - 1) % cols
		row.frame.Position = UDim2.fromScale(padX + column * (cellW + colGap), window.rowY[line])
		row.frame.Size = UDim2.fromScale(cellW, window.rowH)
		row.tile.Position = UDim2.fromScale(MENU_ROW_GAP_X, 0.5)
		row.tile.Size = UDim2.fromScale(tileW, MenuData.IconShare)
		local short = (Strings :: any)["MENU_SHORT_" .. row.id]
		if type(short) == "string" and row.id ~= "Ride" then
			row.label.Text = if cols > 1 then short else Builder.text("MENU_" .. row.id) -- a shorter word where the two columns are narrow
		end
		row.label.Position = UDim2.fromScale(labelX, 0.5)
		row.label.Size = UDim2.fromScale(math.max(0.1, 1 - labelX - MENU_LABEL_RIGHT), 0.7)
	end
	if Builder.consoleOn() then
		-- Round 19B: every row's word at one size (owner review: "How to Play" and "Invite friends" drew smaller than "Quests"). Each
		-- label fits its own box (Builder.oneLine, which re-fits when the layout settles); a moment later the smallest fitted size goes to
		-- all of them, wrapping at spaces where a long one needs it.
		task.delay(0.1, function()
			local smallest = math.huge
			for _, row in ipairs(shown) do
				if row.label.TextSize < smallest then
					smallest = row.label.TextSize
				end
			end
			if smallest < math.huge then
				for _, row in ipairs(shown) do
					row.label.TextWrapped = true
					row.label.TextSize = smallest
				end
			end
		end)
	end
end

-- Opens or closes the drop-down: the panel slides down out of the Menu button (Theme.Tween.Open; Reduced Motion, and `instant`:
-- at once) over a clear layer that closes it on a tap anywhere outside.
local function setMenuOpen(open: boolean, instant: boolean?)
	local holder, slide, backdrop = menuHolder, menuSlide, menuBackdrop
	if not holder or not slide or not backdrop or menuOpen == open then
		return
	end
	menuOpen = open
	menuToken += 1
	local token = menuToken
	local still = instant == true or Prefs.ReducedMotion()
	if open then
		layoutMenu()
		if holder.Size.Y.Scale <= 0 then
			menuOpen = false -- no rows to show
			return
		end
		backdrop.Visible = true
		holder.Visible = true
		local catchPill = console.catch
		if Builder.console19C() and catchPill and catchPill.root.Visible then
			-- Round 19C: the open list stands over the Catch prompt; the prompt waits (and comes back when the list closes)
			catchPill.root:SetAttribute("MenuHid", true)
			catchPill.root.Visible = false
		end
		if still then
			slide.Position = UDim2.fromScale(0, 0)
		else
			slide.Position = UDim2.fromScale(0, -1)
			local info = TweenInfo.new(Theme.Tween.Open, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			TweenService:Create(slide, info, { Position = UDim2.fromScale(0, 0) }):Play()
		end
	else
		backdrop.Visible = false
		local catchPill = console.catch
		if catchPill and catchPill.root:GetAttribute("MenuHid") == true then
			catchPill.root:SetAttribute("MenuHid", nil)
			catchPill.root.Visible = true
		end
		if still then
			holder.Visible = false
		else
			local info = TweenInfo.new(Theme.Tween.Close, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			local tween = TweenService:Create(slide, info, { Position = UDim2.fromScale(0, -1) })
			tween.Completed:Once(function()
				if token == menuToken then
					holder.Visible = false
				end
			end)
			tween:Play()
		end
	end
end

-- The panel: a clear outside-tap layer, then a clipped holder with the sliding panel (a flat block plate in the trough colour) and
-- the scrolling window of rows inside its ink. Built once, empty and closed; AddMenuRow fills it.
local function buildMenuPanel(root: ScreenGui)
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "MenuBackdrop"
	backdrop.AutoButtonColor = false
	backdrop.Text = ""
	backdrop.BorderSizePixel = 0
	backdrop.BackgroundColor3 = Theme.Colors.Black
	backdrop.BackgroundTransparency = 1 - MenuData.Dim
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.ZIndex = 1
	backdrop.Visible = false
	backdrop.Parent = root
	backdrop.Activated:Connect(function()
		Builder.playSound(Sounds.Click)
		setMenuOpen(false)
	end)
	menuBackdrop = backdrop
	local holder = Builder.frame({
		parent = root,
		name = "MenuDrop",
		position = UDim2.fromScale(MENU_LEFT, leftColumn.columnTop),
		size = UDim2.fromScale(0.2, 0.2),
		zIndex = MENU_LAYER,
	})
	holder.ClipsDescendants = true
	holder.Visible = false
	menuHolder = holder
	local slide = Builder.frame({ parent = holder, name = "Slide", zIndex = 1 })
	menuSlide = slide
	local console19B = Builder.consoleOn()
	-- Round 19B: the list is a console panel (cream face, plum edge, bevel and lip) with plum text rows
	Builder.blockPlate({ parent = slide, name = "Plate", color = if console19B then Theme.Console.Cream else Theme.Block.Trough, cells = console19B, zIndex = 1 })
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Rows"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.CanvasSize = UDim2.fromScale(0, 1)
	scroll.ScrollBarThickness = MenuData.ScrollBarPx
	scroll.ScrollBarImageColor3 = if console19B then Theme.Console.PlumSoft else Theme.Colors.Featured
	scroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
	scroll.ZIndex = Theme.Block.Layer.Content + 2
	scroll.Parent = slide
	menuScroll = scroll
	local cue = Builder.blockPlate({ parent = slide, name = "MoreCue", color = Theme.Colors.Featured, rows = MENU_CUE_ROWS, cells = false, zIndex = Theme.Block.Layer.Content + 4 })
	Builder.label({ parent = cue, name = "Text", text = Builder.text("MENU_MORE"), color = Theme.Colors.Outline, stroke = 0, textSize = Theme.TextSize.Label, size = UDim2.fromScale(0.8, 0.8), position = UDim2.fromScale(0.1, 0.1), zIndex = Builder.blockTop(cue) })
	cue.Visible = false
	menuCue = cue
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(refreshMenuCue)
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutMenu)
end

-- One row of the panel: a face, an icon tile in the screen's colour with its pixel icon, the name, a red count, and a tap over it all.
local function buildRow(scroll: ScrollingFrame, id: string, color: Color3, onClick: () -> ()): Row
	local frame = Builder.frame({ parent = scroll, name = "Row_" .. id })
	local console19B = Builder.consoleOn()
	local rest = if console19B then Theme.Console.CreamLight else Builder.lighter(Theme.Block.Trough, MENU_ROW_LIFT)
	local pressed = if console19B then Theme.Console.CreamShade else Builder.lighter(Theme.Block.Trough, MENU_ROW_LIFT + MENU_ROW_PRESS)
	local plate = Builder.blockPlate({ parent = frame, name = "Plate", color = rest, cells = false, zIndex = 1 })
	local top = Builder.blockTop(plate)
	local tile = Builder.blockPlate({
		parent = frame,
		name = "Tile",
		color = color,
		aspect = 1,
		rows = 4,
		cells = false,
		position = UDim2.fromScale(MENU_ROW_GAP_X, 0.5),
		size = UDim2.fromScale(0.2, MenuData.IconShare),
		anchor = Vector2.new(0, 0.5),
		zIndex = top,
	})
	local icon: GuiObject? = nil
	if console19B then
		-- the illustrated picture where UI/Art has one for this row (Alien, Ship, Scrap...), else the pixel icon below
		local artKey = (require(Shared:WaitForChild("data"):WaitForChild("ConsoleSkin")) :: any).Menu.Art[id]
		local Art = require(script.Parent.Art) :: any
		if artKey and Art.Has(artKey) then
			local fill = (require(Shared:WaitForChild("data"):WaitForChild("ConsoleSkin")) :: any).Menu.ArtFill
			local picture = Art.label(tile, artKey, UDim2.fromScale(fill, fill), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
			picture.ZIndex = Builder.blockTop(tile)
			icon = picture
		end
	end
	if not icon then
		icon = Builder.blockIcon({
			parent = tile,
			name = "Icon",
			key = id,
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(0.78, 0.78),
			anchor = Vector2.new(0.5, 0.5),
			zIndex = Builder.blockTop(tile),
		})
	end
	local text = Builder.text("MENU_" .. id)
	if not icon then
		Builder.label({
			parent = tile,
			name = "Glyph",
			text = string.upper(string.sub(text, 1, 1)),
			textSize = Theme.TextSize.Label,
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(0.8, 0.8),
			anchor = Vector2.new(0.5, 0.5),
			zIndex = Builder.blockTop(tile),
		})
	end
	local label = Builder.label({
		parent = frame,
		name = "Label",
		text = text,
		color = if console19B then Theme.Console.Plum else nil, -- plum on the cream row, no outline
		stroke = if console19B then 0 else nil,
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(0.3, 0.5),
		size = UDim2.fromScale(0.5, 0.7),
		anchor = Vector2.new(0, 0.5),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = top,
	})
	if (require(Shared:WaitForChild("data"):WaitForChild("Flags")) :: any).Round19A == true then
		-- Round 19A: every row's label on one line, shrunk only as far as the row needs; at the text floor it wraps at a space, never
		-- inside a word ("Start/er" and "Ques/ts" in the two-column phone menu, and "How to Pl" cut off: Studio at 568x320, 2026-12-26).
		label.Size = UDim2.fromScale(if Builder.console19C() then MenuData.LabelWidth19A - 0.05 else MenuData.LabelWidth19A, 0.7) -- 19C: ends clear of the count badge
		Builder.oneLine(label, false, true)
	end
	local badge = Builder.blockPlate({
		parent = frame,
		name = "Badge",
		color = Theme.Colors.Close,
		aspect = 1,
		rows = BADGE_ROWS,
		cells = false,
		position = UDim2.fromScale(1 - MENU_ROW_GAP_X, 0.5),
		size = UDim2.fromScale(MENU_BADGE_FIT, MenuData.BadgeShare),
		anchor = Vector2.new(1, 0.5),
		zIndex = top,
	})
	local badgeCount = Builder.label({
		parent = badge,
		name = "Count",
		text = "",
		textSize = Theme.TextSize.Min,
		size = UDim2.fromScale(0.9, 0.9),
		position = UDim2.fromScale(0.5, 0.5),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(badge),
	})
	badge.Visible = false
	local tap = Instance.new("TextButton")
	tap.Name = "Tap"
	tap.AutoButtonColor = false
	tap.Text = ""
	tap.BorderSizePixel = 0
	tap.BackgroundTransparency = 1
	tap.Size = UDim2.fromScale(1, 1)
	tap.ZIndex = top + 3
	tap.Parent = frame
	local function lit(on: boolean)
		Builder.setBlockColor(plate, if on then pressed else rest)
	end
	tap.MouseButton1Down:Connect(function()
		lit(true)
	end)
	tap.MouseButton1Up:Connect(function()
		lit(false)
	end)
	tap.MouseEnter:Connect(function()
		lit(true)
	end)
	tap.MouseLeave:Connect(function()
		lit(false)
	end)
	tap.Activated:Connect(function()
		Builder.playSound(Sounds.Click)
		lit(false)
		setMenuOpen(false)
		onClick()
	end)
	return {
		id = id,
		frame = frame,
		plate = plate,
		tile = tile,
		label = label,
		badge = badge,
		badgeCount = badgeCount,
		count = 0,
		visible = true,
		fieldHide = false,
	}
end

-- Cumulative module weights for the default world, until the bootstrap calls SetShipTicks.
local function defaultTicks(): { number }
	local out: { number } = {}
	local acc = 0
	for _, def in ipairs(Modules.Worlds[DEFAULT_TICK_WORLD] or {}) do
		acc += def.weight
		table.insert(out, acc)
	end
	return out
end

-- Ship bar top centre, the goal plate's top half (the objective line, UI/TutorialHint, joins under it): a dark block trough whose
-- face fills cell-true in the Select blue (Builder.blockBar keeps the stepped corners and draws the grout over the fill), milestone
-- ticks, centred "Ship N%" text, and an invisible button over it all so a tap opens the ship panel. A fitted plate: layoutGoal gives
-- it its size from the screen (data/Hud Goal, HudStages.GoalSlots).
local function buildShipBar(parent: Instance)
	local trough = Builder.blockPlate({
		parent = parent,
		name = "ShipBar",
		color = Theme.Block.Trough,
		position = UDim2.fromScale(0.5, HudData.Goal.Top),
		size = UDim2.fromScale(HudData.Goal.Width, HudData.Goal.ShipHeight),
		anchor = Vector2.new(0.5, 0),
	})
	shipBar = trough
	local setFill = Builder.blockBar(trough, Theme.Colors.Select)
	local value = Instance.new("NumberValue")
	value.Name = "Fill"
	value.Value = 0
	value.Changed:Connect(setFill)
	value.Parent = trough
	shipValue = value
	local innerPosition, innerSize = Builder.blockInner(trough)
	local top = Builder.blockTop(trough)
	shipTicks = Builder.frame({
		parent = trough,
		name = "Ticks",
		position = innerPosition,
		size = innerSize,
		zIndex = top,
	})
	shipLabel = Builder.label({
		parent = trough,
		name = "Text",
		text = Strings.HUD_SHIP:format(0),
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.86, 0.7),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = top + 1,
	})
	local tap = Instance.new("TextButton")
	tap.Name = "Tap"
	tap.AutoButtonColor = false
	tap.Text = ""
	tap.BorderSizePixel = 0
	tap.BackgroundTransparency = 1
	tap.Size = UDim2.fromScale(1, 1)
	tap.ZIndex = top + 2
	tap.Parent = trough
	Builder.growTap(tap, 1)
	tap.Activated:Connect(function()
		Builder.playSound(Sounds.Click)
		if onShipTapped then
			onShipTapped()
		end
	end)
	Hud.SetShipTicks(defaultTicks())
end

-- "+N/min" under the Scrap pill; hidden while the camp earns nothing. layoutLeft places it.
local function buildRateLine(parent: Instance)
	local left = HudData.Left
	local label = Builder.label({
		parent = parent,
		name = "Rate",
		text = (if Builder.console19C() then Strings.HUD_SCRAP_PER_MIN_WORD else Strings.HUD_SCRAP_PER_MIN):format(Builder.formatNumber(0)),
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(left.RateX, left.Top + left.PillHeight + left.RateGap),
		size = UDim2.fromScale(left.RateWidth, left.RateHeight),
		color = Theme.Colors.Confirm,
		xAlign = Enum.TextXAlignment.Left,
	})
	label.Visible = false
	rateLabel = label
	if Builder.console19C() then
		-- Round 19C: the rate stands on its own small cream pill under the Scrap pill (plum text, no outline); the pill hugs the text and
		-- follows the label's position and visibility, so layoutLeft and SetRate stay as they were.
		Builder.plain19C(label)
		label.TextXAlignment = Enum.TextXAlignment.Center
		local pill = Builder.consoleCard({
			parent = parent,
			name = "RatePill",
			color = Theme.Console.CreamLight,
			radius = Theme.Corner.Pill,
			zIndex = label.ZIndex,
		})
		pill.Visible = false
		label.ZIndex += 1
		local function sync()
			local screenW = math.max(1, (parent :: GuiBase2d).AbsoluteSize.X)
			local width = math.min(left.RateWidth, label.TextBounds.X / screenW + 0.03)
			label.Size = UDim2.fromScale(width, left.RateHeight)
			pill.Position = label.Position
			pill.Size = label.Size
			pill.Visible = label.Visible
		end
		for _, property in ipairs({ "Visible", "Position", "Text", "TextBounds" }) do
			label:GetPropertyChangedSignal(property):Connect(sync)
		end
	end
end

-- The top-left stack from the screen and Roblox's top inset (HudStages.LeftColumn): the pill, the rate line and every standalone
-- slot of the left column move down together when the inset would otherwise put the pill inside Roblox's own buttons. Scale only;
-- the inset is read in pixels and turned into a fraction of the screen. Called at build and on every resize; the drop-down (dropTop)
-- reads the same numbers.
local function layoutLeft()
	local root = gui
	if not root then
		return
	end
	local screen = root.AbsoluteSize
	local inset = GuiService:GetGuiInset()
	leftColumn = HudStages.LeftColumn(inset.Y, screen.Y)
	local left = HudData.Left
	local pill = scrapPill
	if pill then
		pill.Position = UDim2.fromScale(left.PillLeft, leftColumn.pillTop)
	end
	local rate = rateLabel
	if rate then
		rate.Position = UDim2.fromScale(left.RateX, leftColumn.rateTop)
	end
	for slot, index in pairs(slotIndex) do
		slot.Position = UDim2.fromScale(MENU_LEFT, leftColumn.columnTop + index * MENU_SLOT)
	end
	if fieldOn then
		-- The Field rail: Aliens, Ship, Menu in the first three slots; too short for them, the Menu alone in the first.
		local fits = FieldHudMath.RailFits(leftColumn.columnTop, MENU_SLOT, FieldData.Rail.Slots, FieldData.Rail.BottomMax, screen.Y, FieldData.Rail.MinHeightPx)
		local changed = fits ~= railFull
		railFull = fits
		local function place(button: Frame?, index: number)
			local slot = if button then button.Parent else nil
			if slot and slot:IsA("Frame") then
				slot.Position = UDim2.fromScale(MENU_LEFT, leftColumn.columnTop + index * MENU_SLOT)
			end
		end
		place(menuButtons.Aliens, 0)
		place(menuButtons.Ship, 1)
		place(menuButtons.Menu, menuSlotIndex())
		if changed and fieldRelayout then
			fieldRelayout()
		end
		fieldTouch()
	end
end

-- The event chip under the place chip: a Codex-purple block plate with one line (the event's name and its time, "Meteor Shower 4m 12s",
-- "Rush in 0:19", "Luck x2.0") and, while the event has one, a flat green block on the right (the luck multiplier, the Rush score, the
-- overlay). It shows only while an event, a countdown or luck is on (HudStages.EventSlot): the one place that says "something is on".
-- A tap opens the Quests screen's What's on band. Hidden until the bootstrap feeds one of SetEventBanner, SetEventCountdown, SetLuck.
local function buildEventChip(parent: Instance)
	local chips = HudData.Chips
	local chip = Builder.blockPlate({
		parent = parent,
		name = "EventChip",
		color = Theme.Colors.Codex,
		aspect = BANNER_ASPECT,
		position = UDim2.fromScale(chips.Right, chips.Top),
		size = UDim2.fromScale(chips.MaxWidth, chips.EventHeight),
		anchor = Vector2.new(1, 0),
	})
	chip.Visible = false
	eventChip = chip
	local top = Builder.blockTop(chip)
	eventLabel = Builder.label({
		parent = chip,
		name = "Text",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.04, 0.5),
		size = UDim2.fromScale(EVENT_TEXT_WIDTH, 0.7),
		anchor = Vector2.new(0, 0.5),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = top,
	})
	local block = Builder.blockPlate({
		parent = chip,
		name = "Block",
		color = Theme.Colors.Confirm,
		aspect = BANNER_ASPECT * EVENT_BLOCK.X / EVENT_BLOCK.Y, -- its px shape on the chip, so the box does not move
		rows = BADGE_ROWS,
		cells = false,
		position = UDim2.fromScale(0.97, 0.5),
		size = UDim2.fromScale(EVENT_BLOCK.X, EVENT_BLOCK.Y),
		anchor = Vector2.new(1, 0.5),
		zIndex = top,
	})
	eventBlock = block
	eventBlockLabel = Builder.label({
		parent = block,
		name = "Text",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.86, 0.75),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(block),
	})
	local tap = Instance.new("TextButton")
	tap.Name = "Tap"
	tap.AutoButtonColor = false
	tap.Text = ""
	tap.BorderSizePixel = 0
	tap.BackgroundTransparency = 1
	tap.Size = UDim2.fromScale(1, 1)
	tap.ZIndex = top + 2
	tap.Parent = chip
	Builder.growTap(tap, 0.5)
	tap.Activated:Connect(function()
		Builder.playSound(Sounds.Click)
		Screens.Open("Quests") -- the What's on band
	end)
end

-- Friend Boost chip under the event chip: "Friend Boost +N%", a green block, hidden while the boost is +0%
-- (Hud.SetFriendBoost shows it); a tap opens the invite sheet (the bootstrap's callback).
local function buildFriendChip(parent: Instance)
	local chips = HudData.Chips
	local chip = Builder.blockPlate({
		parent = parent,
		name = "FriendChip",
		color = Theme.Block.Trough,
		aspect = FRIEND_CHIP_ASPECT,
		position = UDim2.fromScale(chips.Right, chips.Top),
		size = UDim2.fromScale(chips.MaxWidth, chips.FriendHeight),
		anchor = Vector2.new(1, 0),
	})
	chip.Visible = false -- nobody has joined yet: +0% is not shown
	friendChip = chip
	local top = Builder.blockTop(chip)
	friendLabel = Builder.label({
		parent = chip,
		name = "Text",
		text = Strings.HUD_FRIEND_BOOST:format(0),
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.9, 0.7),
		anchor = Vector2.new(0.5, 0.5),
		color = Theme.Rarity.Common,
		zIndex = top,
	})
	local tap = Instance.new("TextButton")
	tap.Name = "Tap"
	tap.AutoButtonColor = false
	tap.Text = ""
	tap.BorderSizePixel = 0
	tap.BackgroundTransparency = 1
	tap.Size = UDim2.fromScale(1, 1)
	tap.ZIndex = top + 1
	tap.Parent = chip
	tap.Activated:Connect(function()
		Builder.playSound(Sounds.Click)
		Builder.pop(chip, 1.1)
		if onFriendChipTapped then
			onFriendChipTapped()
		end
	end)
end

-- The active-play bonus chip (data/ActiveBonus): "Crew x1.25 0:57" while the server's boost is on. Display only: the server sets the
-- player attribute (the boost's end, server time) and this only counts down to it. Hidden otherwise.
local function buildBoostChip(parent: Instance)
	local chips = HudData.Chips
	local chip = Builder.blockPlate({
		parent = parent,
		name = "BoostChip",
		color = Theme.Colors.Confirm,
		aspect = FRIEND_CHIP_ASPECT,
		position = UDim2.fromScale(chips.Right, chips.Top),
		size = UDim2.fromScale(chips.MaxWidth, chips.FriendHeight),
		anchor = Vector2.new(1, 0),
	})
	chip.Visible = false
	boostChip = chip
	local top = Builder.blockTop(chip)
	boostLabel = Builder.label({
		parent = chip,
		name = "Text",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.9, 0.7),
		anchor = Vector2.new(0.5, 0.5),
		color = Theme.Colors.White,
		zIndex = top,
	})
end

-- Layout: the goal plate and the right-hand stack from the screen's size -------------------

-- The ship bar's size: data/Hud Goal.Width wide and ShipHeight tall, taller on a short screen so its 14 px line holds (HudStages).
local function layoutGoal()
	local root, bar = gui, shipBar
	if not root or not bar then
		return
	end
	local screen = root.AbsoluteSize
	if screen.X <= 0 or screen.Y <= 0 then
		return
	end
	local slots = HudStages.GoalSlots(screen.X, screen.Y, CHIP_ASPECT)
	bar.Position = UDim2.fromScale(0.5, slots.top)
	bar.Size = UDim2.fromScale(slots.shipWidth, slots.shipHeight)
end

-- The top-right stack: the place chip, then the event chip, then the Friend Boost chip, each under the last, a hidden one taking no room
-- (HudStages.Stack). Heights are the data's fractions, or the pixel floor on a short screen (HudStages.AtLeast): the chip keeps its
-- aspect, so its width follows.
local function layoutRight()
	local root, place, event, friend, boost = gui, clockChip, eventChip, friendChip, boostChip
	if not root or not place or not event or not friend or not boost then
		return
	end
	local screen = root.AbsoluteSize
	if screen.Y <= 0 then
		return
	end
	local chips = HudData.Chips
	local right = chips.Right
	local chipsTop = if fieldOn and console.catch ~= nil then ConsoleData.Plate.ChipsTop else chips.Top -- Round 18: under the objective plate
	local placeHeight = chips.PlaceHeight
	if fieldOn then
		placeHeight = FieldData.Chips.PlaceHeight
		if FieldHudMath.IsCompact(screen.X, screen.Y, FieldData.CompactWidthPx, FieldData.CompactHeightPx) then
			placeHeight *= FieldData.Chips.CompactScale
		end
	end
	local heights = {
		HudStages.AtLeast(placeHeight, chips.PlaceMinPx, screen.Y),
		HudStages.AtLeast(chips.EventHeight, chips.EventMinPx, screen.Y),
		HudStages.AtLeast(chips.FriendHeight, chips.FriendMinPx, screen.Y),
		HudStages.AtLeast(chips.FriendHeight, chips.FriendMinPx, screen.Y),
	}
	local shown = { place.Visible, event.Visible, friend.Visible, boost.Visible }
	if fieldOn then
		-- under the radar column: the stack shrinks together rather than reach it
		-- the tracker column's left edge, rollers included (data/RadarScroll; UI/RadarColumn centres the sheet on X - Width / 2)
		local radar = require(Shared:WaitForChild("data"):WaitForChild("RadarScroll"))
		local radarLeft = radar.X - radar.Width * (0.5 + radar.RollerOverhang / 2)
		local scale
		scale, right = FieldHudMath.ChipLayout(heights, shown, chipsTop, chips.Gap, FieldData.Chips.RadarTop, FieldData.Chips.MinScale, chips.Right, radarLeft, FieldData.Chips.LaneGap)
		for index, height in ipairs(heights) do
			heights[index] = height * scale
		end
	end
	local tops = HudStages.Stack(chipsTop, chips.Gap, heights, shown)
	for index, chip in ipairs({ place, event, friend, boost }) do
		chip.Position = UDim2.fromScale(right, tops[index])
		-- Round 16, seen at 568x320: the event chip ("Catch Rush 1m 15s") reached left under the centre goal plates. In the field
		-- layout a chip is never wider than the lane between those plates and its own right edge.
		local width = if fieldOn then math.min(chips.MaxWidth, right - FieldData.Chips.CentreRight - FieldData.Chips.LaneGap) else chips.MaxWidth
		chip.Size = UDim2.fromScale(width, heights[index])
	end
	fieldTouch()
end

-- On a touch screen Roblox draws its jump button bottom right, where the action button stands: keep the action button's
-- right edge left of it. Without touch controls (or before they exist) the button stands at its data position.
local actionCentred = false
local actionCentredListener: ((boolean) -> ())? = nil

local function layoutAction()
	local button = actionButton
	if not button then
		return
	end
	local data = HudData.Action
	local x = data.X
	local parent = button.Parent
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local touchGui = if playerGui then playerGui:FindFirstChild("TouchGui") else nil
	local jump = if touchGui then touchGui:FindFirstChild("JumpButton", true) else nil
	local jumpUp = touchGui ~= nil
		and touchGui:IsA("ScreenGui")
		and touchGui.Enabled
		and jump ~= nil
		and jump:IsA("GuiObject")
		and jump.Visible
		and parent ~= nil
		and parent:IsA("GuiObject")
		and parent.AbsoluteSize.X > 0
	if jumpUp and jump and parent then
		local rightPx = (jump :: GuiObject).AbsolutePosition.X - data.JumpGapPx
		x = math.min(x, (rightPx - (parent :: GuiObject).AbsolutePosition.X) / (parent :: GuiObject).AbsoluteSize.X)
	end
	if fieldOn and not jumpUp then
		-- Field HUD: bottom centre where no touch controls stand (desktop, tablet with a keyboard); with them it keeps the old corner
		button.AnchorPoint = Vector2.new(0.5, 1)
		x = 0.5
	else
		button.AnchorPoint = Vector2.new(1, 1)
	end
	local centred = fieldOn and (not jumpUp or console.catch ~= nil)
	if centred ~= actionCentred then
		actionCentred = centred
		if actionCentredListener then
			task.spawn(actionCentredListener, centred)
		end
	end
	local target = UDim2.fromScale(x, data.Y)
	if button.Position ~= target then
		button.Position = target
		fieldTouch()
	end
end

local function buildActionButton(parent: Instance)
	local button = Builder.blockButton({
		parent = parent,
		name = "Action",
		text = Strings.ACTION_CATCH,
		color = Theme.Colors.Confirm,
		position = UDim2.fromScale(HudData.Action.X, HudData.Action.Y),
		size = UDim2.fromScale(0.3, 0.13),
		anchor = Vector2.new(1, 1),
		textSize = Theme.TextSize.Title,
		aspect = ACTION_ASPECT,
		hit = true, -- the face is about 42 px tall at iPhone SE height once the one-cell lip is under it: the 44 px floor
	}, function()
		if onAction then
			onAction()
		end
	end)
	button.Visible = false
	actionButton = button
	if console.on then
		-- Round 18: the primary pill "[E] Catch <Name>" stands in for this button (same handler); this one stays hidden.
		console.catch = ConsoleKit.primaryPill({
			parent = parent,
			name = "ConsoleCatch",
			text = Strings.CONSOLE_CATCH_UNKNOWN,
			position = UDim2.fromScale(ConsoleData.Catch.X, ConsoleData.Catch.Bottom),
			size = UDim2.fromScale(ConsoleData.Catch.Width, ConsoleData.Catch.Height),
			anchor = Vector2.new(0.5, 1),
			zIndex = 4,
			hit = true,
			onClick = function()
				if onAction then
					onAction()
				end
			end,
		})
		local pillRoot = (console.catch :: ConsoleKit.Pill).root
		pillRoot.Visible = false
		local floor = Instance.new("UISizeConstraint")
		floor.MinSize = Vector2.new(ConsoleData.Catch.MinWidthPx, ConsoleData.Catch.MinHeightPx)
		floor.Parent = pillRoot
	end
	actionFace = button:FindFirstChild("Face") :: TextButton
	-- The hint badge: a small keycap on the button's top-right corner (outside the label's box, so the label keeps its size). Shown only
	-- under the Field HUD and only for keyboard or gamepad (refreshActionHint).
	local height = FieldData.ActionHintSize
	local plate = Builder.blockPlate({
		parent = button,
		name = "KeyHint",
		color = Theme.Colors.Panel,
		aspect = 1,
		rows = BADGE_ROWS,
		cells = false,
		position = UDim2.fromScale(0.96, 0.04),
		size = UDim2.fromScale(height / ACTION_ASPECT, height),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 20,
	})
	plate.Visible = false
	local label = Builder.label({
		parent = plate,
		name = "Text",
		text = "",
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.9, 0.9),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 22,
	})
	actionHint = { plate = plate, label = label }
	UserInputService.LastInputTypeChanged:Connect(function()
		refreshActionHint()
	end)
	pcall(function()
		(UserInputService :: any).PreferredInputChanged:Connect(function()
			refreshActionHint()
		end)
	end)
end

-- Which input the player is using now: UserInputService.PreferredInput where the engine has it, else the last input type.
local function inputKind(): string
	local ok, preferred = pcall(function()
		return (UserInputService :: any).PreferredInput
	end)
	if ok and preferred ~= nil then
		return FieldHudMath.InputKind((preferred :: any).Name)
	end
	return FieldHudMath.InputKind(UserInputService:GetLastInputType().Name)
end

-- Shows "E" (keyboard and mouse) or "X" (gamepad) on the action button, nothing for touch or while the Field HUD is off.
refreshActionHint = function()
	local pill = console.catch
	if pill then
		pill.setKey(if fieldOn then FieldHudMath.ActionHint(inputKind(), FieldData.ActionHint) else nil)
	end
	local hint = actionHint
	if not hint then
		return
	end
	local text = if fieldOn then FieldHudMath.ActionHint(inputKind(), FieldData.ActionHint) else nil
	if pill then
		text = nil -- the pill's keycap carries the key; the old button's badge stays off
	end
	hint.label.Text = text or ""
	hint.plate.Visible = text ~= nil
end

-- Visibility and the staged reveal ---------------------------------------------------------

local hudOn = true -- SetVisible: the bootstrap hides the whole HUD for the loading screen and the cinematics
local menuOn = true -- SetMenuVisible: false behind a capture or a reveal, so the capture bar is alone with the Scrap pill
local panelOpen = false -- a modal panel is up (Screens.IsAnyOpen, polled): the whole HUD hides, the Scrap pill included
local STAGED = { "Shop", "Aliens", "Menu", "ShipBar", "PlaceChip", "EventChip" } -- the elements HudStages gates (Landmarks is the compass's)
local stageShown: { [string]: boolean } = { Shop = true, Aliens = true, Menu = true, ShipBar = true, PlaceChip = true, EventChip = true }
local stageReady = false -- SetStage has run once: a newly shown element pops from then on (the first call only settles)

-- Round 18: the console pieces stand in for the ship bar card, the place chip and (keyboard and gamepad) the rail; hide the legacy ones.
console.hide = function()
	if not fieldOn or console.catch == nil then
		return
	end
	if shipBar then
		shipBar.Visible = false
	end
	if clockChip then
		clockChip.Visible = false
	end
	if console.menu then
		for _, id in ipairs({ "Aliens", "Menu" }) do
			local button = menuButtons[id]
			local slot = if button then button.Parent else nil
			if slot and slot:IsA("Frame") then
				slot.Visible = false
			end
		end
		if shipRail then
			shipRail.Visible = false
		end
	end
end

-- Applies the three rules to the two ScreenGuis and the two groups. Nothing pops: a panel closing brings the HUD back as it was.
local function applyVisibility()
	local away = fieldOn and fieldMode ~= "explore" -- Field HUD: it shows only while exploring (a catch keeps the Scrap pill)
	if gui then
		gui.Enabled = hudOn
	end
	if panelGroup then
		panelGroup.Visible = not panelOpen and not away
	end
	-- The pill goes with the rest under a panel (playtest 1, 2026-11-05: under Roblox's top bar it now stands where a panel's band
	-- is; the Shop's band says the balance, a price line says what is missing).
	if scrapPill then
		scrapPill.Visible = not panelOpen and not (away and fieldMode ~= "catch")
	end
	if edgeGroup then
		edgeGroup.Visible = menuOn
	end
	local menuShows = hudOn and menuOn and not panelOpen and not away
	if menuGui then
		menuGui.Enabled = menuShows
	end
	if not menuShows then
		setMenuOpen(false, true) -- a drop-down open when the column goes is closed at once
	end
	console.hide()
	fieldTouch()
end

-- A newly shown element pops once and is still (Reduced Motion: it just appears).
local function popIn(target: GuiObject)
	if not Prefs.ReducedMotion() then
		Builder.pop(target, POP)
	end
end

-- Judges the event chip: which source it shows (HudStages.EventSlot), its text, and whether the staged reveal has let it in yet.
local function refreshEvent()
	local chip, label, block, blockLabel = eventChip, eventLabel, eventBlock, eventBlockLabel
	if not chip or not label or not block or not blockLabel then
		return
	end
	local slot = HudStages.EventSlot(eventBanner ~= nil, eventBanner ~= nil and eventBanner.live, eventCountdown ~= nil, luckShown)
	local banner = eventBanner
	local hasBlock = false
	if slot == "banner" and banner then
		label.Text = HudStages.EventLine(banner.text, banner.subtitle, Strings.HUD_EVENT_LEFT, Strings.HUD_EVENT_LINE)
		local chipText = banner.chip
		if fieldOn and chipText then
			-- Field HUD: a score block shows only once someone has one ("0 / 0" says nothing)
			local own, top = FieldHudMath.ScoreFromChip(chipText)
			if own and top and not FieldHudMath.ScoreVisible(own, top) then
				chipText = nil
			end
		end
		blockLabel.Text = chipText or ""
		hasBlock = chipText ~= nil
	elseif slot == "countdown" then
		label.Text = eventCountdown or ""
	elseif slot == "luck" then
		label.Text = luckLine
	end
	block.Visible = hasBlock
	label.Size = UDim2.fromScale(if hasBlock then EVENT_TEXT_WIDTH else EVENT_TEXT_WIDTH_FULL, 0.7)
	local show = slot ~= nil and stageShown.EventChip
	if show ~= chip.Visible then
		chip.Visible = show
		if show then
			popIn(chip)
		end
		layoutRight()
	end
end

-- Shows or hides what the tutorial has not let in yet: the Shop (and the offer beside it, its child) and the Menu slots, the ship
-- bar, the place chip, the event chip. With `pop`, an element that appears pops once.
local function applyStage(pop: boolean)
	for _, id in ipairs({ "Shop", "Aliens", "Menu" }) do
		local button = menuButtons[id]
		local slot = if button then button.Parent else nil
		if button and slot and slot:IsA("Frame") then
			local show = stageShown[id]
			if fieldOn then
				if id == "Shop" then
					-- the Shop left the rail for the Menu: when it is earned, the Menu pops in its place
					if show and pop and not fieldShopSeen and menuButtons.Menu then
						popIn(menuButtons.Menu)
					end
					fieldShopSeen = fieldShopSeen or show
					show = false
				elseif id == "Aliens" then
					show = show and railFull
				end
			end
			if slot.Visible ~= show then
				slot.Visible = show
				if show and pop then
					popIn(button)
				end
			end
		end
	end
	local gated: { [string]: Frame? } = { ShipBar = shipBar, PlaceChip = clockChip }
	for element, plate in pairs(gated) do
		if plate and plate.Visible ~= stageShown[element] then
			plate.Visible = stageShown[element]
			if stageShown[element] and pop then
				popIn(plate)
			end
		end
	end
	if fieldOn then
		local rail = shipRail
		if rail then
			rail.Visible = railFull and stageShown.ShipBar
		end
		refreshFieldRows()
	end
	refreshEvent()
	console.hide()
	layoutRight()
end

-- Rows the Field HUD adds to the Menu for what left the HUD, and which rows the rail already shows. A screen on the rail has no row;
-- every other row's own state (SetMenuRowVisible) is untouched.
refreshFieldRows = function()
	if not fieldOn then
		return
	end
	local function set(id: string, visible: boolean?, hide: boolean?)
		local row = rowById[id]
		if not row then
			return
		end
		if visible ~= nil then
			row.visible = visible
		end
		if hide ~= nil then
			row.fieldHide = hide
		end
	end
	set("Shop", stageShown.Shop, nil)
	-- Under the console HUD (Round 19B) the rail's Aliens and Ship buttons are not drawn at all, so the Menu always carries both rows:
	-- on a tall screen they were hidden as "already on the rail" and neither screen could be opened (seen in Studio, Round 19C).
	local onRail = railFull and not Builder.consoleOn()
	set("Aliens", stageShown.Aliens, onRail)
	set("Ship", nil, onRail and stageShown.ShipBar)
	for _, id in ipairs(sideIds) do
		set(id, sideWanted[id] == true and (if id == "Ride" then stageShown.Aliens else stageShown.Shop), nil)
		local sideButton = menuButtons[id]
		local slot = if sideButton then sideButton.Parent else nil
		if slot and slot:IsA("Frame") then
			slot.Visible = false -- never a second copy on the HUD
		end
	end
	layoutKey = ""
	layoutMenu()
	refreshMenuBadge()
end
fieldRelayout = function()
	applyStage(false)
end

-- Public API -------------------------------------------------------------

function Hud.Build()
	if gui then
		return
	end
	local root = Builder.screen("HUD", 10)
	gui = root
	menuGui = Builder.screen("Menu", MENU_DISPLAY_ORDER)
	buildScrapPill(root)
	-- Everything but the Scrap pill sits in one group (it hides while a panel is open), the goal plate and the chips in a second inside
	-- it (they also hide behind a capture or a reveal). Both fill the screen, so every Scale below means what it did on the root.
	local panel = Builder.frame({ parent = root, name = "Panel" })
	panelGroup = panel
	local edge = Builder.frame({ parent = panel, name = "Edge" })
	edgeGroup = edge
	buildPlaceChip(edge)
	buildShipBar(edge)
	buildEventChip(edge)
	buildFriendChip(edge)
	buildBoostChip(edge)
	buildRateLine(panel)
	buildActionButton(panel)
	task.spawn(function()
		while true do
			layoutAction()
			task.wait(HudData.Action.PollSeconds)
		end
	end)
	-- The Menu button under the Shop's slot, and the panel it drops; AddMenuRow fills the panel, one row per screen.
	local menu = menuGui
	if menu then
		buildMenuPanel(menu)
		menuButton = buildMenuButton(menu, MENU_ID, Theme.Colors.Select, MENU_SLOT_INDEX, function()
			setMenuOpen(not menuOpen)
		end)
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		layoutLeft()
		layoutGoal()
		layoutRight()
		layoutMenu() -- the drop-down hangs from the column, which the inset may have moved
	end)
	layoutLeft()
	layoutGoal()
	layoutRight()
	-- The crew boost chip follows the server's player attribute (data/ActiveBonus); the client only reads it.
	local localPlayer = game:GetService("Players").LocalPlayer
	if ActiveBonusData.Enabled and localPlayer then
		localPlayer:GetAttributeChangedSignal(ActiveBonusData.AttributeName):Connect(function()
			local value = localPlayer:GetAttribute(ActiveBonusData.AttributeName)
			Hud.SetCrewBoost(if type(value) == "number" then value else nil)
		end)
	end
	-- The profile is live when the HUD is built, so a new player never sees the whole HUD flash before UI/TutorialHint tells it the step.
	if State.Has() then
		local step = State.GetTutorial()
		Hud.SetStage(step)
	else
		applyStage(false)
	end
	task.spawn(function()
		while gui do
			local open = Screens.IsAnyOpen()
			if open ~= panelOpen then
				panelOpen = open
				if fieldOn and fieldState then
					fieldState.Set("panel", open)
				end
				applyVisibility()
			end
			task.wait(HudData.PanelPollSeconds)
		end
	end)
end

-- The staged reveal (Shared/HudStages, data/Tutorial HudStages): UI/TutorialHint calls this with the server's tutorial step each time it
-- changes (past the last step: the tutorial is over and everything shows). An element the step has earned appears, popping once; the
-- first call only settles the HUD, so a returning player sees no pops.
function Hud.SetStage(step: number)
	local done = HudStages.IsDone(step)
	for _, element in ipairs(STAGED) do
		stageShown[element] = HudStages.Shown(element, step, done)
	end
	applyStage(stageReady)
	stageReady = true
end

-- Ship completion 0..1: eases the fill and shows the whole percent.
function Hud.SetShip(percent01: number)
	local value, label = shipValue, shipLabel
	if not value or not label then
		return
	end
	local p = math.clamp(percent01, 0, 1)
	shipPercentRaw = p
	local fieldText: string? = nil
	if fieldOn then
		-- The objective card: modules installed over modules in all, and the percent the Ship panel shows (FieldPolicy.ShipFraction)
		local done, total = FieldHudMath.SegmentsDone(p, shipMarks)
		if total > 0 then
			-- Round 17 playthrough: World 1 has no weights row, so the card kept the raw figure ("Ship 11%") while the Ship panel
			-- said "Ship 20%". Both now come from FieldPolicy.ShipFraction (a plain share when the world has no weights).
			p = FieldPolicy.ShipFraction(done, total, if shipWeights ~= nil and #shipWeights == total then shipWeights else nil)
		end
		-- Round 14 playthrough: at 5/5 the card still read as a progress count; a finished ship names the next action instead.
		fieldText = if total > 0 and done >= total then Strings.HUD_FIELD_SHIP_READY else Strings.HUD_FIELD_SHIP:format(math.floor(p * 100), done, total)
	end
	if fieldText ~= nil and shipNeedText ~= nil then
		fieldText = shipNeedText
	end
	if shipTween then
		shipTween:Cancel()
	end
	local info = TweenInfo.new(SHIP_FILL_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local tween = TweenService:Create(value, info, { Value = p })
	shipTween = tween
	tween:Play()
	label.Text = fieldText or Strings.HUD_SHIP:format(math.floor(p * 100))
	-- Round 15, seen at 568x320: the need line is longer than the percent line and lost its last word ("Thrusters: find 4").
	-- While it shows, the text may shrink under the usual floor instead of losing words (the same rule as the reward chip).
	if fieldOn and shipNeedText ~= nil then
		local sizes = label:FindFirstChildOfClass("UITextSizeConstraint")
		if sizes then
			sizes.MinTextSize = 1
		end
		label.TextScaled = true
	end
end

-- Round 15 (Flags.FieldHud): the one line saying what the ship needs next ("Thrusters: find 4 Glowroot"); nil returns the card to its
-- percent line. UI/TutorialHint.RefreshShipNeed decides it once the tutorial is over.
function Hud.SetShipNeed(text: string?)
	if shipNeedText == text then
		return
	end
	shipNeedText = text
	if fieldOn then
		Hud.SetShip(shipPercentRaw)
	end
end

-- The world whose module weights the Field objective card reads (data/ShipProgress); only the Field HUD uses it.
function Hud.SetShipWorld(worldId: number)
	local weights = (ShipProgress.Weights :: { [number]: { number } })[worldId]
	if weights ~= shipWeights then
		shipWeights = weights
		if fieldOn then
			Hud.SetShip(shipPercentRaw)
		end
	end
end

-- Milestone tick marks (cumulative module weights, 0..1). The final mark sits at the bar's end and
-- is skipped, so the caller may pass Economy.milestones(world) as is.
function Hud.SetShipTicks(marks: { number })
	shipMarks = marks
	local holder = shipTicks
	if not holder then
		return
	end
	local tickWidth = if fieldOn then FieldData.Segments.TickWidth else TICK_WIDTH
	local tickAlpha = if fieldOn then FieldData.Segments.TickTransparency else 0.45
	for _, child in ipairs(holder:GetChildren()) do
		child:Destroy()
	end
	for _, mark in ipairs(marks) do
		if mark > 0 and mark < 1 then
			Builder.frame({
				parent = holder,
				name = "Tick",
				position = UDim2.fromScale(mark, 0.5),
				size = UDim2.fromScale(tickWidth, 1),
				anchor = Vector2.new(0.5, 0.5),
				color = Theme.Colors.White,
				transparency = tickAlpha,
				zIndex = 3,
			})
		end
	end
end

function Hud.OnShipTapped(callback: () -> ())
	onShipTapped = callback
end

-- Scrap income per second; the line reads "+N/min" and hides when the camp earns nothing.
function Hud.SetRate(perSecond: number)
	local label = rateLabel
	if not label then
		return
	end
	if perSecond <= 0 then
		label.Visible = false
		return
	end
	label.Text = (if Builder.console19C() then Strings.HUD_SCRAP_PER_MIN_WORD else Strings.HUD_SCRAP_PER_MIN):format(Builder.formatNumber(perSecond * 60))
	label.Visible = true
end

-- The server's luck multiplier (LuckChanged), one decimal; the line hides while luck reads x1.0 (a zero-value line is not shown,
-- MenuMath.LuckShown). It is the event chip's lowest source: a running event, server luck or a countdown takes the chip first
-- (HudStages.EventSlot), and the chip itself says "Luck x2.0" otherwise.
function Hud.SetLuck(luck: number)
	luckShown = MenuMath.LuckShown(luck)
	if luckShown then
		-- Round half up to one decimal before formatting (1.25 must read x1.3, and %.1f would print 1.2).
		luck = math.floor(luck * 10 + 0.5) / 10
		luckLine = Strings.HUD_LUCK:format(("%.1f"):format(luck))
	end
	refreshEvent()
end

-- The Friend Boost (FriendBoostChanged): `boost` is a fraction, shown as a whole percent. The chip shows only while the boost is
-- above +0% (a zero-value line is not shown, MenuMath.FriendBoostShown; the Menu's "Invite friends" row opens the same invite sheet),
-- green, and pops when the friend count grows.
function Hud.SetFriendBoost(count: number, boost: number)
	local chip, label = friendChip, friendLabel
	if not chip or not label then
		return
	end
	label.Text = Strings.HUD_FRIEND_BOOST:format(math.floor(boost * 100 + 0.5))
	local active = MenuMath.FriendBoostShown(boost)
	local changed = chip.Visible ~= active
	chip.Visible = active
	if changed then
		layoutRight() -- the stack closes up (or opens) under the event chip
	end
	if active then
		Builder.setBlockColor(chip, Theme.Colors.Confirm)
		label.TextColor3 = Theme.Colors.White
		if count > friendCountShown then
			Builder.pop(chip, 1.1)
		end
	end
	friendCountShown = count
end

-- The crew boost (data/ActiveBonus): `until_` is the server time it ends (the player attribute), nil or past = hide the chip. Called by the
-- bootstrap on the attribute's change; a one-second loop counts the chip down while it is up.
local boostEnds: number? = nil
local boostLoop = false
local function refreshBoost()
	local chip, label = boostChip, boostLabel
	if not chip or not label then
		return
	end
	local left = ActiveBonusMath.Remaining(boostEnds, workspace:GetServerTimeNow())
	local active = left > 0
	label.Text = if active then (if fieldOn then Strings.HUD_FIELD_BOOST else Strings.HUD_CREW_BOOST):format(("%.2f"):format(ActiveBonusData.BoostMultiplier), formatCountdown(left)) else ""
	if chip.Visible ~= active then
		chip.Visible = active
		layoutRight()
	end
end

function Hud.SetCrewBoost(until_: number?)
	local fresh = until_ ~= nil and (boostEnds == nil or until_ > boostEnds)
	boostEnds = until_
	refreshBoost()
	if fresh and boostChip then
		Builder.pop(boostChip, 1.1)
	end
	if not boostLoop and ActiveBonusMath.IsActive(until_, workspace:GetServerTimeNow()) then
		boostLoop = true
		task.spawn(function()
			while ActiveBonusMath.IsActive(boostEnds, workspace:GetServerTimeNow()) do
				refreshBoost()
				task.wait(0.25)
			end
			boostLoop = false
			refreshBoost()
		end)
	end
end

function Hud.OnFriendChipTapped(callback: () -> ())
	onFriendChipTapped = callback
end

-- The event chip's first source, a running event, server luck, the seasonal or the weekly event: `text` is the event's name (SHOWER_NOW),
-- `subtitle` the time left under it (SHOWER_LEFT formatted: the chip shows "Meteor Shower 4m 12s", HudStages.EventLine) and `chip` the
-- green block's text (SHOWER_LUCK formatted); nil text says nothing runs. `iconKey` is kept for the callers that pass one: the chip has
-- no icon (a plate that small reads as words). `live` is true for a Rush or a Shower running now (it outranks a countdown); server luck,
-- the season and the weekly event are standing states a countdown to a Rush outranks (HudStages.EventSlot). The bootstrap calls this on its poll.
function Hud.SetEventBanner(text: string?, subtitle: string?, chip: string?, _iconKey: string?, live: boolean?)
	eventBanner = if text then { text = text, subtitle = subtitle, chip = chip, live = live == true } else nil
	refreshEvent()
end

-- The event chip's second source: seconds until a Rush or a shower, or nil for none. `format` is the chip's string with one %s for the
-- m:ss (SHOWER_CHIP when nil; the Catch Rush passes RUSH_CHIP).
function Hud.SetEventCountdown(seconds: number?, format: string?)
	eventCountdown = if seconds then (format or Strings.SHOWER_CHIP):format(formatCountdown(seconds)) else nil
	refreshEvent()
end

function Hud.SetScrap(amount: number)
	if setScrapValue then
		setScrapValue(amount)
	end
	if amount > lastScrap then
		if fieldOn then
			require(script.Parent.Parent:WaitForChild("World"):WaitForChild("SoundCues")).Play("ScrapCollect") -- Round 16: spaced, pitch-varied
		else
			Builder.playSound(Sounds.ScrapTick)
		end
	end
	lastScrap = amount
end

-- A gold outlined "+N" that pops at the action button (or bottom centre while it is hidden), flies to
-- the Scrap pill over Config.GainFlySeconds while shrinking a little, then fades and is destroyed.
-- Every call makes its own label, so several in flight never interfere. Pure presentation: the amount
-- is whatever the server granted.
function Hud.FlyGain(amount: number)
	local root, pill = gui, scrapPill
	if not root or not pill then
		return
	end
	local screen = root.AbsoluteSize
	if screen.X <= 0 or screen.Y <= 0 then
		return
	end
	local fromX, fromY = 0.5, FLY_FALLBACK_Y
	local button = actionButton
	if button and button.Visible then
		fromX, fromY = centreScale(root, button)
	end
	local toX, toY = centreScale(root, pill)

	local label = Builder.label({
		parent = root,
		name = "Gain",
		text = (if Builder.console19C() then Strings.GAIN_FLY_WORD else Strings.GAIN_FLY):format(Builder.formatNumber(amount)),
		textSize = Theme.TextSize.Title,
		color = Theme.Colors.Featured,
		position = UDim2.fromScale(fromX, fromY),
		size = UDim2.fromScale(FLY_SIZE.X, FLY_SIZE.Y),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = FLY_ZINDEX,
	})
	Builder.pop(label, 1.3)

	local factor = motionFactor()
	local flyInfo = TweenInfo.new(Config.GainFlySeconds * factor, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local fly = TweenService:Create(label, flyInfo, {
		Position = UDim2.fromScale(toX, toY),
		Size = UDim2.fromScale(FLY_SIZE.X * FLY_SHRINK, FLY_SIZE.Y * FLY_SHRINK),
	})
	fly.Completed:Once(function()
		local fadeInfo = TweenInfo.new(FLY_FADE_SECONDS * factor, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local stroke = label:FindFirstChildOfClass("UIStroke")
		if stroke then
			TweenService:Create(stroke, fadeInfo, { Transparency = 1 }):Play()
		end
		local fade = TweenService:Create(label, fadeInfo, { TextTransparency = 1 })
		fade.Completed:Once(function()
			label:Destroy()
		end)
		fade:Play()
	end)
	fly:Play()
end

-- Adds a standalone button to the left edge: the Shop, which stays in view because it earns money, then Aliens, the screen a
-- collector opens most (Decide-Now 54a, playtest 1). Call after Hud.Build, in that order; only the slots above the Menu button are
-- free, so a third call does nothing. Every other screen is a row of the Menu (AddMenuRow).
function Hud.AddMenuButton(id: string, color: Color3, onClick: () -> ())
	local root = menuGui
	if not root or menuButtons[id] or menuCount >= MENU_SLOT_INDEX then
		return
	end
	handlers[id] = onClick
	colors[id] = color
	buildMenuButton(root, id, color, menuCount, onClick)
	menuCount += 1
	applyStage(false) -- a new player's Shop and Aliens wait for the first catch
end

-- Adds a button beside the Shop (Decide-Now B53a, Ethan 2026-10-22: the Starter Pack offer stays in view, never only a Menu row).
-- Hidden until SetSideButtonVisible(id, true). Call after AddMenuButton("Shop"); without the Shop it does nothing.
-- `besideId` names the left-column button to stand beside (default the Shop); a second side button goes beside Aliens.
function Hud.AddSideButton(id: string, color: Color3, onClick: () -> (), besideId: string?)
	local root = menuGui
	local shop = menuButtons[besideId or "Shop"]
	local shopSlot = if shop then shop.Parent else nil
	if not root or menuButtons[id] or not shopSlot or not shopSlot:IsA("Frame") then
		return
	end
	handlers[id] = onClick
	colors[id] = color
	table.insert(sideIds, id)
	local button = buildMenuButton(root, id, color, 0, onClick, shopSlot)
	local slot = button.Parent
	if slot and slot:IsA("Frame") then
		slot.Visible = false
	end
end

-- Replaces the label under a side button (the Ride button reads "Hop off" while ridden).
function Hud.SetSideButtonLabel(id: string, text: string)
	local button = menuButtons[id]
	local slot = if button then button.Parent else nil
	local label = if slot then slot:FindFirstChild("Label") else nil
	if label and label:IsA("TextLabel") then
		label.Text = text
	end
	local row = rowById[id]
	if row then
		row.label.Text = text -- the Field HUD's Menu row reads the same
		if Builder.console19C() then
			-- Round 19C: a new word re-fits its own label (Builder.oneLine), which left "Ride" larger than its neighbours; bring every
			-- shown row back to the smallest fitted size a moment later, as layoutMenu does
			task.delay(0.15, function()
				local smallest = math.huge
				for _, other in pairs(rowById) do
					if other.frame.Visible and other.label.TextSize < smallest then
						smallest = other.label.TextSize
					end
				end
				if smallest < math.huge then
					for _, other in pairs(rowById) do
						if other.frame.Visible then
							other.label.TextWrapped = true
							other.label.TextSize = smallest
						end
					end
				end
			end)
		end
	end
end

function Hud.SetSideButtonVisible(id: string, visible: boolean)
	sideWanted[id] = visible
	if fieldOn then
		refreshFieldRows() -- the Menu row follows; the HUD slot stays hidden
		return
	end
	local button = menuButtons[id]
	local slot = if button then button.Parent else nil
	if slot and slot:IsA("Frame") then
		slot.Visible = visible
	end
end

-- Adds a row to the Menu drop-down: the id's pixel icon on a tile in `color`, the MENU_<id> name, a red count (SetBadge) and a tap
-- that closes the drop-down and runs `onClick`. Rows show in the order added. Call after Hud.Build, once per id.
function Hud.AddMenuRow(id: string, color: Color3, onClick: () -> ())
	local scroll = menuScroll
	if not scroll or rowById[id] then
		return
	end
	handlers[id] = onClick
	colors[id] = color
	local row = buildRow(scroll, id, color, onClick)
	table.insert(rows, row)
	rowById[id] = row
	layoutKey = "" -- a new row changes the panel
	layoutMenu()
end

-- Shows or hides a row (a feature switched off in its data table hides its row entirely); the others close up the gap and a
-- hidden row's count leaves the Menu button's. Unknown ids do nothing.
function Hud.SetMenuRowVisible(id: string, visible: boolean)
	local row = rowById[id]
	if not row or row.visible == visible then
		return
	end
	row.visible = visible
	layoutMenu()
	refreshMenuBadge()
end

-- Opens or closes the drop-down by code (the bootstrap closes it when something else takes the screen).
function Hud.SetMenuOpen(open: boolean)
	setMenuOpen(open)
end

function Hud.IsMenuOpen(): boolean
	return menuOpen
end

-- Behind a capture or a reveal the left column, the goal plate and the chips hide (the column sits above those dims; the capture bar is
-- alone with the Scrap pill); a drop-down open at the time closes at once.
function Hud.SetMenuVisible(visible: boolean)
	menuOn = visible
	applyVisibility()
end

-- Shows a red dot with a count on a Menu row or a standalone left button (the Shop); 0 hides it. A row's count also adds up on the
-- Menu button.
function Hud.SetBadge(id: string, count: number)
	buttonCounts[id] = math.max(0, count)
	local row = rowById[id]
	if row then
		row.count = math.max(0, count)
		row.badge.Visible = count > 0
		row.badgeCount.Text = MenuMath.BadgeText(count)
		refreshMenuBadge()
		local rail = if fieldOn and id == "Ship" then menuButtons.Ship else nil
		if rail then
			local dot = rail:FindFirstChild("Badge")
			local text = if dot then dot:FindFirstChild("Count") else nil
			if dot and dot:IsA("Frame") and text and text:IsA("TextLabel") then
				dot.Visible = count > 0
				text.Text = MenuMath.BadgeText(count)
			end
		end
		return
	end
	local button = menuButtons[id]
	if not button then
		return
	end
	local badge = button:FindFirstChild("Badge")
	if not badge or not badge:IsA("Frame") then
		return
	end
	badge.Visible = count > 0
	local label = badge:FindFirstChild("Count")
	if label and label:IsA("TextLabel") then
		label.Text = MenuMath.BadgeText(count)
	end
	if count > 0 then
		Builder.pop(button, 1.15)
	end
end

function Hud.SetBiome(biome: string)
	if biomeLabel then
		biomeLabel.Text = Strings.HUD_BIOME:format(Builder.text("BIOME_" .. biome))
	end
end

-- The biome chip's text exactly as given: the bootstrap's words for a visit ("Mossy's home") in place of the biome's
-- name. SetBiome formats through the strings; this does not.
function Hud.SetBiomeLabel(text: string)
	if biomeLabel then
		biomeLabel.Text = text
	end
end

function Hud.SetClock(state: Types.ClockState)
	if not clockLabel or not clockChip then
		return
	end
	local phase = if state.isNight then Strings.HUD_NIGHT else Strings.HUD_DAY
	local weather = Builder.text("WEATHER_" .. state.weather)
	clockLabel.Text = Strings.HUD_CLOCK:format(phase, weather)
	local color = if state.isNight then Theme.Colors.Select else Theme.Colors.Featured
	Builder.setBlockColor(clockChip, color, TweenInfo.new(Theme.Tween.Open))
end

-- Show the contextual button with this text, or hide it with nil. It breathes while shown.
function Hud.SetAction(text: string?)
	local button, face = actionButton, actionFace
	if not button or not face then
		return
	end
	local pill = console.catch
	if pill and fieldOn then
		-- Round 18: visible only while a target is eligible; "Catch <Name>" names the real target, other actions keep their word.
		local label: string? = nil
		if text then
			if text == Strings.ACTION_CATCH then
				local name = console.target
				label = if name and name ~= "" then Strings.CONSOLE_CATCH:format(name) else Strings.CONSOLE_CATCH_UNKNOWN
			else
				label = (string.gsub(text, "!$", ""))
			end
		end
		button.Visible = false
		if label then
			pill.setText(label)
			if not pill.root.Visible then
				pill.root.Visible = true
				if not Prefs.ReducedMotion() then
					Builder.pop(pill.root, 1.08)
				end
			end
		elseif pill.root.Visible then
			pill.root.Visible = false
			pill.setPressed(false)
		end
		if not label then
			pill.root:SetAttribute("MenuHid", nil) -- nothing left to restore
		end
		if menuOpen and Builder.console19C() and pill.root.Visible then
			pill.root:SetAttribute("MenuHid", true)
			pill.root.Visible = false
		end
		fieldTouch()
		return
	end
	if text then
		face.Text = text
		if not button.Visible then
			button.Visible = true
			Builder.pop(button, 1.1)
			local scale = button:FindFirstChildOfClass("UIScale")
			if scale then
				task.delay(Theme.Tween.Open, function()
					if not button.Visible then
						return
					end
					local info = TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
					local tween = TweenService:Create(scale, info, { Scale = Theme.Scale.Breathe })
					breathe = tween
					tween:Play()
				end)
			end
		end
	elseif button.Visible then
		button.Visible = false
		if breathe then
			breathe:Cancel()
			breathe = nil
		end
		local scale = button:FindFirstChildOfClass("UIScale")
		if scale then
			scale.Scale = 1
		end
	end
end

-- Round 18: the nearest eligible alien's display name for the catch pill ("Catch Moop"); nil when unknown. Told before SetAction each poll.
function Hud.SetActionTarget(name: string?)
	console.target = name
end

function Hud.OnAction(callback: () -> ())
	onAction = callback
end

-- Round 16: tells one listener (the power-up slots, wired in the bootstrap) whether the action button stands at bottom centre, now and
-- on every change, so nothing else is drawn under it.
function Hud.OnActionCentred(listener: (boolean) -> ())
	actionCentredListener = listener
	task.spawn(listener, actionCentred)
end

function Hud.SetVisible(visible: boolean)
	hudOn = visible
	applyVisibility()
end

-- Field HUD trial (data/Flags.FieldHud, Round 14) -------------------------------------------------

-- Is `object` on screen: it and every ancestor up to its ScreenGui visible (or enabled)?
local function shownOnScreen(object: GuiObject): boolean
	local node: Instance? = object
	while node do
		if node:IsA("GuiObject") and not node.Visible then
			return false
		end
		if node:IsA("ScreenGui") then
			return node.Enabled
		end
		node = node.Parent
	end
	return false
end

-- The HUD's visible blocks as screen rectangles (these ScreenGuis ignore the inset, so their pixels are the screen's).
local function hudRects(): { FieldPolicy.Rect }
	local out: { FieldPolicy.Rect } = {}
	local function add(object: GuiObject?)
		if object and shownOnScreen(object) and object.AbsoluteSize.X > 0 then
			local at, size = object.AbsolutePosition, object.AbsoluteSize
			table.insert(out, { x = at.X, y = at.Y, w = size.X, h = size.Y })
		end
	end
	if not fieldOn then
		return out
	end
	add(scrapPill)
	add(rateLabel)
	add(shipBar)
	add(clockChip)
	add(eventChip)
	add(friendChip)
	add(boostChip)
	add(actionButton)
	if console.catch then
		add(console.catch.root)
	end
	if console.menu then
		add(console.menu.root)
	end
	for _, id in ipairs({ "Aliens", "Ship", "Menu" }) do
		local button = menuButtons[id]
		local slot = if button then button.Parent else nil
		if slot and slot:IsA("GuiObject") then
			add(slot)
		end
	end
	return out
end

-- Roblox's touch jump button and thumbstick, in screen pixels (TouchGui keeps the top inset unless it ignores it).
local function touchRects(): { FieldPolicy.Rect }
	local out: { FieldPolicy.Rect } = {}
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local touchGui = if playerGui then playerGui:FindFirstChild("TouchGui") else nil
	if not touchGui or not touchGui:IsA("ScreenGui") or not touchGui.Enabled then
		return out
	end
	-- Every AbsolutePosition is in one space (from under the top bar), which is also World/LabelGate's (WorldToScreenPoint), so no
	-- inset is added here (Round 14: adding it shifted these rectangles 58 px down from where the labels were tested).
	local inset = 0
	for _, name in ipairs({ "JumpButton", "ThumbstickFrame", "DynamicThumbstickFrame" }) do
		local object = touchGui:FindFirstChild(name, true)
		if object and object:IsA("GuiObject") and object.Visible and object.AbsoluteSize.X > 0 then
			local at, size = object.AbsolutePosition, object.AbsoluteSize
			table.insert(out, { x = at.X, y = at.Y + inset, w = size.X, h = size.Y })
		end
	end
	return out
end

local function teardownField()
	fieldOn = false
	if console.menu then
		console.menu.root:Destroy()
		console.menu = nil
	end
	if console.catch then
		console.catch.root.Visible = false
	end
	if shipBar then
		shipBar.Visible = true
	end
	refreshActionHint()
	fieldMode = "explore"
	if fieldUnlisten then
		fieldUnlisten()
		fieldUnlisten = nil
	end
	if fieldState then
		fieldState.SetReserved("hud", nil)
		fieldState.SetReserved("touch", nil)
		fieldState.Set("panel", false)
	end
	for _, id in ipairs(fieldRowIds) do
		local row = rowById[id]
		if row then
			row.frame:Destroy()
			rowById[id] = nil
			local at = table.find(rows, row)
			if at then
				table.remove(rows, at)
			end
		end
	end
	table.clear(fieldRowIds)
	for _, row in ipairs(rows) do
		row.fieldHide = false
	end
	local rail = shipRail
	if rail then
		slotIndex[rail] = nil
		rail:Destroy()
		shipRail = nil
	end
	menuButtons.Ship = nil :: any
	railFull = true
	if actionButton then
		actionButton.AnchorPoint = Vector2.new(1, 1)
	end
	for _, id in ipairs(sideIds) do
		local button = menuButtons[id]
		local slot = if button then button.Parent else nil
		if slot and slot:IsA("Frame") then
			slot.Visible = sideWanted[id] == true
		end
	end
	for id, count in pairs(buttonCounts) do
		if menuButtons[id] and not rowById[id] then
			Hud.SetBadge(id, count)
		end
	end
	Hud.SetShipTicks(shipMarks)
	Hud.SetShip(shipPercentRaw)
	layoutKey = ""
	layoutLeft()
	layoutGoal()
	layoutRight()
	layoutAction()
	applyStage(false)
	applyVisibility()
	layoutMenu()
	refreshMenuBadge()
end

-- Switches the compact exploring layout on (data/Flags.FieldHud). Call once, after every AddMenuButton, AddMenuRow and AddSideButton.
-- Nothing is built twice: the rail's Aliens and Menu are the existing buttons moved, the Ship button is the one new slot, and what left the
-- HUD (Shop, Starter, Ride, and Aliens/Ship on a short screen) becomes a Menu row running the same handler. Built inside a pcall: if
-- anything fails the old layout is restored and false returns. Safe to call again (does nothing while on).
function Hud.EnableField(): boolean
	if fieldOn then
		return true
	end
	local ok, err = pcall(function()
		local root = menuGui
		if not root or not gui then
			error("HUD not built")
		end
		fieldState = require(script.Parent.FieldState)
		fieldOn = true
		local shipHandler = handlers.Ship
		local slotButton = buildMenuButton(root, "Ship", Theme.Colors.Select, 1, function()
			local run = handlers.Ship
			if run then
				run()
			end
		end)
		local slot = slotButton.Parent
		if slot and slot:IsA("Frame") then
			shipRail = slot
			slotIndex[slot] = nil
		end
		if not shipHandler then
			error("no Ship handler")
		end
		for _, id in ipairs({ "Shop", "Aliens" }) do
			if not rowById[id] and handlers[id] then
				Hud.AddMenuRow(id, colors[id] or Theme.Colors.Featured, handlers[id])
				table.insert(fieldRowIds, id)
			end
		end
		for _, id in ipairs(sideIds) do
			if not rowById[id] and handlers[id] then
				Hud.AddMenuRow(id, colors[id] or Theme.Colors.Featured, handlers[id])
				table.insert(fieldRowIds, id)
			end
		end
		for _, id in ipairs(fieldRowIds) do
			Hud.SetBadge(id, buttonCounts[id] or 0) -- the button's count rides on its new Menu row
		end
		local ship = rowById.Ship
		if ship then
			Hud.SetBadge("Ship", ship.count)
		end
		if console.on and console.catch ~= nil then
			-- Round 18: the Menu pill: bottom right for keyboard and gamepad, mid right on a touch screen (consoleMenuBottom).
			local menuPill = ConsoleKit.secondaryPill({
				parent = root,
				name = "ConsoleMenu",
				text = Strings.CONSOLE_MENU,
				glyph = "menu",
				position = UDim2.fromScale(ConsoleData.Menu.Right, consoleMenuBottom()),
				size = UDim2.fromScale(ConsoleData.Menu.Width, ConsoleData.Menu.Height),
				anchor = Vector2.new(1, 1),
				zIndex = 3,
				hit = true,
				onClick = function()
					setMenuOpen(not menuOpen)
				end,
			})
			local floor = Instance.new("UISizeConstraint")
			floor.MinSize = Vector2.new(ConsoleData.Menu.MinWidthPx, ConsoleData.Menu.MinHeightPx)
			floor.Parent = menuPill.root
			console.menu = menuPill
		end
		fieldState.SetReserved("hud", hudRects)
		fieldState.SetReserved("touch", touchRects)
		fieldMode = fieldState.Mode()
		fieldUnlisten = fieldState.OnChanged(function(state: FieldPolicy.State)
			fieldMode = FieldPolicy.Mode(state)
			applyVisibility()
		end)
		Hud.SetShipTicks(shipMarks)
		Hud.SetShip(shipPercentRaw)
		layoutLeft()
		layoutRight()
		layoutAction()
		refreshActionHint()
		applyStage(false)
		applyVisibility()
	end)
	if not ok then
		warn(("[FieldHud] the compact HUD could not be built, the standard HUD stays: %s"):format(tostring(err)))
		pcall(teardownField)
		return false
	end
	return true
end

-- Puts the standard HUD back exactly (rows removed, rail Ship destroyed, the Shop, Starter and Ride returned to their slots).
function Hud.DisableField()
	if fieldOn then
		teardownField()
	end
end

function Hud.IsFieldOn(): boolean
	return fieldOn
end

return Hud
