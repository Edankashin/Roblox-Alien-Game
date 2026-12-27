--!strict
-- StarterPlayerScripts.Client.UI.HowToPlayScreen: the How to Play screen (Round 19A, owner request; behind data/Flags.Round19A). A modal cream
-- console card (UI/ConsoleKit, cream/plum/mint/gold) with seven pages, one per topic in the owner's order: why the player is stranded, why
-- aliens are caught, how catching works, how crew earn Scrap, how ship parts are built, how new worlds open, how collection and fusion work.
-- Each page: an illustrated picture (UI/Art), a short title, ONE sentence and a "Where:" line naming the real button. Back, Next and a "3 / 7"
-- page indicator; Next becomes Done on the last page; Close at the top right. Mouse, touch (every button is at least 44 px) and gamepad (the
-- Back/Next/Close buttons are selectable; the pad's D-pad and the arrow keys turn the page; Escape and B close).
-- Reached from the Menu's "How to Play" row (the first row) and the objective plate's ship chip: both call Screens.Open("HowTo"), which closes
-- any other modal and opens at page 1. Layout: Shared/HowToMath, proven by tests/HowToPlay.spec; text is data/HowToPlay + strings/en.
-- Presentation only: nothing here reads or writes the profile.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local Fusion = require(Shared:WaitForChild("data"):WaitForChild("Fusion"))
local HowData = require(Shared:WaitForChild("data"):WaitForChild("HowToPlay"))
local HowToMath = require(Shared:WaitForChild("HowToMath"))
local OnboardingMath = require(Shared:WaitForChild("OnboardingMath"))
local OnboardingData = require(Shared:WaitForChild("data"):WaitForChild("Onboarding"))
local WorldsData = require(Shared:WaitForChild("data"):WaitForChild("Worlds"))
local Economy = require(Shared:WaitForChild("Economy"))
local State = require(script.Parent.Parent.State)
local Builder = require(script.Parent.Builder)
local ConsoleKit = require(script.Parent.ConsoleKit)
local Art = require(script.Parent.Art)
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))

local HowToPlayScreen = {}

local ACTION = "HowToPlayNav"
local C = Theme.Console
local Cards = HowData.Cards
local Data = HowData.HowToPlay

local gui: ScreenGui? = nil
local isOpen = false
local page = 1
local show: ((number) -> ())? = nil

-- The card's three texts (the fusion count comes from data/Fusion, not from the string).
local function textsOf(index: number): HowToMath.Card
	local card = Cards[index]
	local line = (Strings :: any)[card.line] :: string
	if card.fusionCount then
		line = line:format(Fusion.DuplicatesPerLevel)
	end
	local title = (Strings :: any)[card.title]
	if index == 1 and Flags.Round19B then
		-- Round 19B: page 1 repeats the premise the plate showed (one source: Shared/OnboardingMath), with the next world from data/Worlds
		local worldId = if State.Has() then State.Get().world.current else 1
		local parts = #Economy.moduleDefs(worldId)
		local keys, prefix = OnboardingData.PremiseKeys, OnboardingData.WorldShortKey
		title = Strings.ONB_HOWTO_TITLE
		line = OnboardingMath.PremiseText(1, Strings :: any, keys, prefix, worldId, parts, WorldsData :: any) .. " " .. OnboardingMath.PremiseText(2, Strings :: any, keys, prefix, worldId, parts, WorldsData :: any)
	end
	return { title = title, line = line, where = HowToMath.WhereText((Strings :: any)[card.where], Strings.HOWTO_WHERE) }
end

local function allTexts(): { HowToMath.Card }
	local list: { HowToMath.Card } = {}
	for index = 1, #Cards do
		list[index] = textsOf(index)
	end
	return list
end

local function unbind()
	ContextActionService:UnbindAction(ACTION)
end

function HowToPlayScreen.IsOpen(): boolean
	return isOpen
end

function HowToPlayScreen.Close()
	if not isOpen then
		return
	end
	isOpen = false
	show = nil
	unbind()
	local root = gui
	gui = nil
	if root then
		local panel = root:FindFirstChild("Panel")
		if panel and panel:IsA("GuiObject") and not Prefs.ReducedMotion() then
			Builder.close(panel, function()
				root:Destroy()
			end)
		else
			root:Destroy()
		end
	end
end

local function build(): ScreenGui
	local root = Builder.screen("HowToScreen", Data.DisplayOrder)
	local screen = root.AbsoluteSize
	if screen.X <= 0 or screen.Y <= 0 then
		local camera = workspace.CurrentCamera
		screen = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	end
	local layout = HowToMath.Compute(screen.X, screen.Y, Data, allTexts())
	local rect = layout.panel
	-- A light dim that swallows taps (the world behind stays visible); only Close, Done and Escape leave.
	local dim = Builder.frame({ parent = root, name = "Dim", color = Theme.Colors.Black, transparency = 0.55, zIndex = 1 })
	dim.Active = true
	local panel = ConsoleKit.panel({
		parent = root,
		name = "Panel",
		position = UDim2.fromScale((rect.x + rect.w / 2) / screen.X, (rect.y + rect.h / 2) / screen.Y),
		size = UDim2.fromScale(rect.w / screen.X, rect.h / screen.Y),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 2,
	})
	local function frac(r: HowToMath.Rect): (UDim2, UDim2)
		return UDim2.fromScale(r.x / rect.w, r.y / rect.h), UDim2.fromScale(r.w / rect.w, r.h / rect.h)
	end
	local titlePos, titleSize = frac(layout.title)
	local title = ConsoleKit.text({ parent = panel, name = "Title", text = Strings.HOWTO_TITLE, px = layout.panelPx, position = titlePos, size = titleSize, xAlign = Enum.TextXAlignment.Left, zIndex = 6 })
	title.TextWrapped = false
	-- the picture sits on a mint tile so each page has the same strong shape; the card's words stack to its right
	local artPos, artSize = frac(layout.art)
	local tile = Builder.frame({ parent = panel, name = "ArtTile", position = artPos, size = artSize, color = C.MintLight, corner = 18, stroke = 2, strokeColor = C.Plum, zIndex = 5 })
	local artHolder = Builder.frame({ parent = tile, name = "ArtHolder", position = UDim2.fromScale(0.08, 0.08), size = UDim2.fromScale(0.84, 0.84), zIndex = 6 })
	local cardTitlePos, cardTitleSize = frac(layout.cardTitle)
	local cardTitle = ConsoleKit.text({ parent = panel, name = "CardTitle", text = "", px = layout.titlePx, position = cardTitlePos, size = cardTitleSize, xAlign = Enum.TextXAlignment.Left, zIndex = 6 })
	cardTitle.TextWrapped = false
	local linePos, lineSize = frac(layout.line)
	local line = ConsoleKit.text({ parent = panel, name = "Line", text = "", px = layout.bodyPx, position = linePos, size = lineSize, color = C.Ink, xAlign = Enum.TextXAlignment.Left, zIndex = 6 })
	line.TextYAlignment = Enum.TextYAlignment.Top
	local wherePos, whereSize = frac(layout.where)
	local whereBox = Builder.frame({ parent = panel, name = "WhereBox", position = wherePos, size = whereSize, color = C.CreamShade, corner = 10, stroke = 2, strokeColor = C.Plum, zIndex = 5 })
	local where = ConsoleKit.text({ parent = whereBox, name = "Where", text = "", px = layout.wherePx, position = UDim2.fromScale(0.04, 0), size = UDim2.fromScale(0.92, 1), color = C.Plum, xAlign = Enum.TextXAlignment.Left, zIndex = 6 })
	local indicatorPos, indicatorSize = frac(layout.indicator)
	local indicator = ConsoleKit.text({ parent = panel, name = "Page", text = "", px = layout.titlePx, position = indicatorPos, size = indicatorSize, color = C.Ink, xAlign = Enum.TextXAlignment.Center, zIndex = 6 })
	indicator.TextWrapped = false

	local count = #Cards
	local backPos, backSize = frac(layout.back)
	local nextPos, nextSize = frac(layout.next)
	local closePos, closeSize = frac(layout.close)
	local back = ConsoleKit.secondaryPill({ parent = panel, name = "BackPill", text = Strings.HOWTO_BACK, position = backPos, size = backSize, zIndex = 8, onClick = function()
		if show then
			show(HowToMath.Step(page, -1, count))
		end
	end })
	local nextPill = ConsoleKit.primaryPill({ parent = panel, name = "NextPill", text = Strings.HOWTO_NEXT, position = nextPos, size = nextSize, zIndex = 8, onClick = function()
		if page >= count then
			HowToPlayScreen.Close()
		elseif show then
			show(HowToMath.Step(page, 1, count))
		end
	end })
	local close = ConsoleKit.secondaryPill({ parent = panel, name = "ClosePill", text = Strings.HOWTO_CLOSE, position = closePos, size = closeSize, zIndex = 8, onClick = function()
		HowToPlayScreen.Close()
	end })
	-- Screens' gamepad focus picks a button by its name: "Action" first (Next), "Close" as the fallback.
	nextPill.button.Name = "Action"
	close.button.Name = "Close"
	back.button.Name = "Back"

	show = function(index: number)
		page = index
		local texts = textsOf(index)
		cardTitle.Text = texts.title
		line.Text = texts.line
		where.Text = texts.where
		indicator.Text = Strings.HOWTO_PAGE:format(index, count)
		for _, old in ipairs(artHolder:GetChildren()) do
			old:Destroy()
		end
		Art.label(artHolder, Cards[index].art, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = 7
		back.setState(if index <= 1 then "disabled" else "normal")
		nextPill.setText(if index >= count then Strings.HOWTO_DONE else Strings.HOWTO_NEXT)
	end
	if not Prefs.ReducedMotion() then
		Builder.open(panel)
	end
	return root
end

-- Opens at page 1 (a no-op while open or with the flag off).
function HowToPlayScreen.Open()
	if isOpen or not Flags.Round19A then
		return
	end
	isOpen = true
	gui = build()
	if show then
		show(1)
	end
	local count = #Cards
	ContextActionService:BindActionAtPriority(ACTION, function(_, state: Enum.UserInputState, input: InputObject)
		if state ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Sink
		end
		local key = input.KeyCode
		if key == Enum.KeyCode.Escape or key == Enum.KeyCode.ButtonB then
			HowToPlayScreen.Close()
		elseif show then
			if key == Enum.KeyCode.Left or key == Enum.KeyCode.DPadLeft or key == Enum.KeyCode.ButtonL1 then
				show(HowToMath.Step(page, -1, count))
			else
				show(HowToMath.Step(page, 1, count))
			end
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Left, Enum.KeyCode.Right, Enum.KeyCode.DPadLeft, Enum.KeyCode.DPadRight, Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1, Enum.KeyCode.ButtonB, Enum.KeyCode.Escape)
end

return HowToPlayScreen
