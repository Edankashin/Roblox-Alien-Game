--!strict
-- StarterPlayerScripts.Client.UI.MissionBriefing: the Round 19A mission briefing (behind data/Flags.Round19A). One compact cream console panel with the
-- game's loop as four beats in a 2 by 2 grid (picture beside words, an arrow between the columns): the ship crashed, catch aliens to be your crew,
-- crew earn Scrap, Scrap repairs the ship and it blasts off. Pictures come from UI/Art (an empty label until the art lands: the layout holds).
-- It never locks movement: no backdrop, the character stays free; while it is open Space/E/Enter (and A/B on a pad) close it, and it closes
-- itself after data/MissionBriefing Briefing.AutoCloseSeconds. Shown once per profile (profile.seen "Briefing_1", saved by the server's
-- MarkSeen remote, which only accepts data/Cinematics SeenKeys), and still reopenable through MissionBriefing.Open (the ship chip now opens How to Play instead: UI/HowToPlayScreen).
-- Layout: Shared/BriefingMath (a compact 2 by 2 card, pixels from the panel, proven by tests/MissionBriefing.spec), set here as Scale of the screen
-- and of the panel. The objective plate is hidden while it is open (TutorialHint reads MissionBriefing.IsOpen).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("MissionBriefing"))
local BriefingMath = require(Shared:WaitForChild("BriefingMath"))
local Net = require(Shared:WaitForChild("Net"))
local Builder = require(script.Parent.Builder)
local ConsoleKit = require(script.Parent.ConsoleKit)
local Art = require(script.Parent.Art)
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))
local State = require(script.Parent.Parent.State)

local MissionBriefing = {}

local ACTION = "MissionBriefingClose"
local C = Theme.Console

local gui: ScreenGui? = nil
local isOpen = false
local openedAt = 0
local token = 0
local onClosed: (() -> ())? = nil

function MissionBriefing.IsOpen(): boolean
	return isOpen
end

local function texts(): { string }
	local list: { string } = {}
	for _, beat in ipairs(Data.Beats) do
		list[#list + 1] = (Strings :: any)[beat.text]
	end
	return list
end

local function close()
	if not isOpen then
		return
	end
	isOpen = false
	token += 1
	ContextActionService:UnbindAction(ACTION)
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
	local done = onClosed
	onClosed = nil
	if done then
		done()
	end
end

local function build(): ScreenGui
	local root = Builder.screen("MissionBriefing", Data.Briefing.DisplayOrder)
	local screen = root.AbsoluteSize
	if screen.X <= 0 or screen.Y <= 0 then
		local camera = workspace.CurrentCamera
		screen = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	end
	local layout = BriefingMath.Compute(screen.X, screen.Y, Data.Briefing, texts())
	local panelRect = layout.panel
	-- no lamps: the two amber dots at the top-left read as stray marks (owner review, 2026-12-25)
	local panel = ConsoleKit.panel({
		parent = root,
		name = "Panel",
		position = UDim2.fromScale((panelRect.x + panelRect.w / 2) / screen.X, (panelRect.y + panelRect.h / 2) / screen.Y),
		size = UDim2.fromScale(panelRect.w / screen.X, panelRect.h / screen.Y),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 2,
		lamps = false,
	})
	local function frac(rect: BriefingMath.Rect): (UDim2, UDim2)
		return UDim2.fromScale(rect.x / panelRect.w, rect.y / panelRect.h), UDim2.fromScale(rect.w / panelRect.w, rect.h / panelRect.h)
	end
	local titlePos, titleSize = frac(layout.title)
	local title = ConsoleKit.text({ parent = panel, name = "Title", text = Strings.BRIEF_TITLE, px = layout.titlePx, position = titlePos, size = titleSize, xAlign = Enum.TextXAlignment.Left, zIndex = 6 })
	title.TextWrapped = false
	for index, beat in ipairs(Data.Beats) do
		local cell = layout.cells[index]
		local artPos, artSize = frac(cell.art)
		local holder = Builder.frame({ parent = panel, name = "Beat" .. index, position = artPos, size = artSize, zIndex = 6 })
		Art.label(holder, beat.art, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = 7
		local textPos, textSize = frac(cell.text)
		local label = ConsoleKit.text({ parent = panel, name = "Beat" .. index .. "Text", text = (Strings :: any)[beat.text], px = layout.bodyPx, position = textPos, size = textSize, color = C.Ink, xAlign = Enum.TextXAlignment.Left, zIndex = 6 })
		label.TextYAlignment = Enum.TextYAlignment.Center
		local arrow = layout.arrows[index]
		if arrow then
			local arrowPos, arrowSize = frac(arrow)
			local arrowHolder = Builder.frame({ parent = panel, name = "Arrow" .. index, position = arrowPos, size = arrowSize, zIndex = 6 })
			if Art.Has("ArrowNext") then
				Art.label(arrowHolder, "ArrowNext", UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = 7
			else
				ConsoleKit.text({ parent = arrowHolder, name = "Glyph", text = ">", px = layout.titlePx, size = UDim2.fromScale(1, 1), xAlign = Enum.TextXAlignment.Center, zIndex = 7 })
			end
		end
	end
	local buttonPos, buttonSize = frac(layout.button)
	ConsoleKit.primaryPill({ parent = panel, name = "Go", text = Strings.BRIEF_GO, position = buttonPos, size = buttonSize, zIndex = 8, onClick = close })
	if not Prefs.ReducedMotion() then
		Builder.open(panel)
	end
	return root
end

-- Opens the briefing (any time: the first arrival, the plate's chip). `done` runs when it closes. No-op while one is open.
function MissionBriefing.Open(done: (() -> ())?)
	if isOpen or not Flags.Round19A or Flags.Round19B then -- Round 19B: the four-icon lecture is gone; the premise is two plate lines (UI/TutorialHint) and Menu > How to Play
		if done then
			done()
		end
		return
	end
	isOpen = true
	token += 1
	local mine = token
	openedAt = os.clock()
	onClosed = done
	gui = build()
	ContextActionService:BindActionAtPriority(ACTION, function(_, state: Enum.UserInputState)
		if state == Enum.UserInputState.Begin and os.clock() - openedAt >= Data.Briefing.InputGuardSeconds then
			close()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Return, Enum.KeyCode.E, Enum.KeyCode.Space, Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonB, Enum.KeyCode.Escape)
	task.delay(Data.Briefing.AutoCloseSeconds, function()
		if isOpen and token == mine then
			close()
		end
	end)
end

-- The first-arrival entry: shows the briefing once per profile after `delay` seconds, tells the server it was seen (MarkSeen accepts only
-- data/Cinematics SeenKeys), then runs `done`. Returns false (and runs nothing) when it is off or already seen.
function MissionBriefing.ShowFirst(done: (() -> ())?): boolean
	if Flags.Round19B then
		return false -- no blocking panel: skippers and watchers of the arrival read the same premise on the plate
	end
	if not BriefingMath.ShouldAutoShow(Flags.Round19A, State.Has(), if State.Has() then State.Get().seen else {}, Data.Briefing.SeenKey) then
		return false
	end
	local key = Data.Briefing.SeenKey
	State.MarkSeen(key)
	task.spawn(function()
		pcall(function()
			Net.func("MarkSeen"):InvokeServer(key)
		end)
	end)
	task.delay(Data.Briefing.StartDelaySeconds, function()
		MissionBriefing.Open(done)
	end)
	return true
end

return MissionBriefing
