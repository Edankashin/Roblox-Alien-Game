--!strict
-- StarterPlayerScripts.Client.UI.Screens: one modal at a time. Every full-screen panel (Ship, Aliens,
-- Codex, later Shop and Quests) registers its Open / Close / IsOpen here; opening one closes whatever
-- else is up, and the bootstrap asks IsAnyOpen before it offers Catch!, Collect or Build.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local AnalyticsData = require(Shared:WaitForChild("data"):WaitForChild("Analytics"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local Panels = require(Shared:WaitForChild("data"):WaitForChild("Panels"))
local FocusMath = require(Shared:WaitForChild("FocusMath"))
local FieldHudMath = require(Shared:WaitForChild("FieldHudMath"))

local Screens = {}

-- Tells the server a collection screen was opened (data/Analytics UiOpen.Screens; the server counts and caps it). Other
-- names send nothing. Also called by the screens that are not registered here (Gallery, AlienDetail).
function Screens.Report(name: string)
	if AnalyticsData.UiOpen.Screens[name] then
		Net.event("UiOpened"):FireServer(name)
	end
end

export type Screen = { Open: () -> (), Close: () -> (), IsOpen: () -> boolean }

local registry: { [string]: Screen } = {}
local order: { string } = {}

-- Controller focus (Round 16, Flags.FieldHud) ---------------------------------------------------------------------------------------
-- A panel that opens while the player's preferred input is a gamepad gets a first selection: the first actionable button (Pay, Add,
-- Claim ... in reading order, data/Panels.Focus) else its Close. When it closes the selection it replaced comes back (or none).
-- Panels open and close in their own code (Ship closes itself), so this polls IsOpen and acts on the changes (Shared/FocusMath).
-- Keyboard and touch never set a selection, so no selection box shows for them.

local function usingGamepad(): boolean
	local ok, preferred = pcall(function()
		return (UserInputService :: any).PreferredInput
	end)
	if ok and preferred ~= nil then
		return FieldHudMath.InputKind((preferred :: any).Name) == "Gamepad"
	end
	return FieldHudMath.InputKind(UserInputService:GetLastInputType().Name) == "Gamepad"
end

local function isShown(object: GuiObject, root: Instance): boolean
	local node: Instance? = object
	while node and node ~= root do
		if node:IsA("GuiObject") and not node.Visible then
			return false
		end
		node = node.Parent
	end
	return true
end

-- The panel's ScreenGui: one that turned on since the last poll and is named for the screen, else any that turned on, else
-- "<Name>Screen".
local function panelGui(name: string, fresh: { ScreenGui }): ScreenGui?
	for _, gui in ipairs(fresh) do
		if gui.Name == name .. "Screen" then
			return gui
		end
	end
	if fresh[1] then
		return fresh[1]
	end
	local player = Players.LocalPlayer
	local playerGui = player and player:FindFirstChildOfClass("PlayerGui")
	local named = if playerGui then playerGui:FindFirstChild(name .. "Screen") else nil
	return if named and named:IsA("ScreenGui") and named.Enabled then named else nil
end

-- Picks the control to select inside `gui` (nil: nothing usable, selection cleared).
local function pickControl(gui: ScreenGui): GuiObject?
	local ignore: { [string]: boolean } = {}
	for _, name in ipairs(Panels.Focus.Ignore) do
		ignore[name] = true
	end
	local candidates: { FocusMath.Candidate } = {}
	local objects: { GuiObject } = {}
	for _, item in ipairs(gui:GetDescendants()) do
		if item:IsA("GuiButton") then
			if ignore[item.Name] then
				item.Selectable = false -- the invisible tap areas over a face and the backdrop: the face is what gets selected
			elseif item.Active and item.AbsoluteSize.X > 0 and item.AbsoluteSize.Y > 0 and isShown(item, gui) then
				item.Selectable = true -- every shown button is reachable, the close button above all
				local label = if item.Name == "Face" and item.Parent then item.Parent.Name else item.Name
				table.insert(candidates, { name = label, x = item.AbsolutePosition.X, y = item.AbsolutePosition.Y })
				table.insert(objects, item)
			end
		end
	end
	local index = FocusMath.Pick(candidates, Panels.Focus.Prefer, Panels.Focus.Fallback, Panels.Focus.RowPx)
	return if index then objects[index] else nil
end

local focusStack: FocusMath.Stack<GuiObject> = {}
local wasOpen: { [string]: boolean } = {}
local enabledBefore: { [ScreenGui]: boolean } = {}
local polling = false

local function pollFocus()
	local now: { [string]: boolean } = {}
	for _, name in ipairs(order) do
		now[name] = registry[name].IsOpen()
	end
	local player = Players.LocalPlayer
	local playerGui = player and player:FindFirstChildOfClass("PlayerGui")
	local fresh: { ScreenGui } = {}
	local enabledNow: { [ScreenGui]: boolean } = {}
	if playerGui then
		for _, gui in ipairs(playerGui:GetChildren()) do
			if gui:IsA("ScreenGui") and gui.Enabled then
				enabledNow[gui] = true
				if not enabledBefore[gui] then
					table.insert(fresh, gui)
				end
			end
		end
	end
	enabledBefore = enabledNow
	for _, change in ipairs(FocusMath.Changes(wasOpen, now, order)) do
		if change.opened then
			if usingGamepad() then
				local saved = GuiService.SelectedObject
				FocusMath.Push(focusStack, change.name, saved)
				local gui = panelGui(change.name, fresh)
				task.delay(Panels.Focus.SettleSeconds, function()
					if registry[change.name] and registry[change.name].IsOpen() and usingGamepad() then
						GuiService.SelectedObject = if gui then pickControl(gui) else nil
					end
				end)
			end
		else
			local found, saved = FocusMath.Pop(focusStack, change.name)
			if found then
				local restore: GuiObject? = saved
				GuiService.SelectedObject = if restore and restore:IsDescendantOf(game) then restore else nil
			end
		end
	end
	wasOpen = now
end

local function startFocus()
	if polling or not Flags.FieldHud then
		return
	end
	polling = true
	task.spawn(function()
		while true do
			task.wait(Panels.Focus.PollSeconds)
			pollFocus()
		end
	end)
end

function Screens.Register(name: string, screen: Screen)
	if not registry[name] then
		table.insert(order, name)
	end
	registry[name] = screen
	startFocus()
end

function Screens.Get(name: string): Screen?
	return registry[name]
end

function Screens.IsOpen(name: string): boolean
	local screen = registry[name]
	return screen ~= nil and screen.IsOpen()
end

function Screens.IsAnyOpen(): boolean
	for _, name in ipairs(order) do
		if registry[name].IsOpen() then
			return true
		end
	end
	return false
end

function Screens.CloseAll()
	for _, name in ipairs(order) do
		local screen = registry[name]
		if screen.IsOpen() then
			screen.Close()
		end
	end
end

-- Opens `name`, closing any other screen first.
function Screens.Open(name: string)
	local screen = registry[name]
	if not screen then
		return
	end
	for _, other in ipairs(order) do
		if other ~= name and registry[other].IsOpen() then
			registry[other].Close()
		end
	end
	if not screen.IsOpen() then
		screen.Open()
		Screens.Report(name)
	end
end

function Screens.Toggle(name: string)
	local screen = registry[name]
	if not screen then
		return
	end
	if screen.IsOpen() then
		screen.Close()
	else
		Screens.Open(name)
	end
end

return Screens
