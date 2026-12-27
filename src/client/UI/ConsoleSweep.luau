--!strict
-- StarterPlayerScripts.Client.UI.ConsoleSweep: the central contrast pass of the Round 19B console skin. Only when Builder.consoleOn(),
-- it watches PlayerGui (the labels there now and every one added later) and gives each TextLabel, TextButton and TextBox a colour that
-- reads on the ground it stands on, so no screen needs a hand edit to be readable:
--   * light text (white, pale, gold) on a light ground (cream, white, pale grey, mint, gold)  -> Theme.Console.Plum, outline off
--   * dark text on a dark ground (a navy word on a plum plate)                                -> Theme.Console.CreamLight
--   * everything else (white on plum, navy or red; plum on cream)                             -> left as the screen set it
--   * text with no ground (over the 3D world) and rarity-coloured words                       -> left alone (outlined white stays)
-- The ground is the nearest ancestor-or-self that paints a background (BackgroundTransparency under 0.5), or the Fill of a block plate
-- the label sits in (a button's Face counts its sibling Plate). A label remembers the colour its screen last set; the sweep writes only
-- over that, so a screen that recolours later (a locked row going active) is judged again from its own colour, and a ground that changes
-- (setBlockColor, a press) queues its labels again. Work is queued and done in short slices: nothing runs per frame.
-- Opt out: set the attribute "ConsoleKeep" = true on a label or any of its ancestors.
-- The decision itself is Shared/ConsoleStyleMath.Decide (tests/ConsoleStyleMath.spec.luau).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Math = require(Shared:WaitForChild("ConsoleStyleMath"))
local Skin = require(Shared:WaitForChild("data"):WaitForChild("ConsoleSkin"))
local Builder = require(script.Parent.Builder)

local ConsoleSweep = {}

type Texty = TextLabel | TextButton | TextBox

local KEEP = "ConsoleKeep"
local STROKE_OFF = "SweepStrokeOff"

local original: { [Instance]: Color3? } = setmetatable({}, { __mode = "k" }) :: any -- the colour the screen set
local written: { [Instance]: Color3? } = setmetatable({}, { __mode = "k" }) :: any -- the colour the sweep put there
local hooked: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local watchers: { [Instance]: { [Instance]: boolean } } = setmetatable({}, { __mode = "k" }) :: any -- ground -> the labels on it
local pending: { [Instance]: boolean } = {}
local scheduled = false
local started = false

local function kept(node: Instance): boolean
	local current: Instance? = node
	while current and not current:IsA("LayerCollector") do
		if current:GetAttribute(KEEP) == true then
			return true
		end
		current = current.Parent
	end
	return false
end

local function paints(frame: Instance): boolean
	return frame:IsA("GuiObject") and frame.BackgroundTransparency < 0.5
end

-- The instance whose BackgroundColor3 is the ground under this label, or nil over the world.
local function groundOf(label: Instance): GuiObject?
	local node: Instance? = label
	while node and not node:IsA("LayerCollector") do
		if paints(node) then
			return node :: GuiObject
		end
		local fill = node:FindFirstChild("Fill")
		if fill and fill:IsA("Frame") and fill.BackgroundTransparency < 0.5 then
			return fill
		end
		if node.Name == "Face" and node.Parent then
			local plate = node.Parent:FindFirstChild("Plate")
			local plateFill = if plate then plate:FindFirstChild("Fill") else nil
			if plateFill and plateFill:IsA("Frame") and plateFill.BackgroundTransparency < 0.5 then
				return plateFill
			end
		end
		node = node.Parent
	end
	return nil
end

local function isRarity(color: Color3): boolean
	for _, rarity in pairs(Theme.Rarity :: { [string]: Color3 }) do
		if Math.Distance(color.R, color.G, color.B, rarity.R, rarity.G, rarity.B) <= Skin.MatchEps then
			return true
		end
	end
	return false
end

local function setStrokes(label: Instance, on: boolean)
	for _, child in ipairs(label:GetChildren()) do
		if child:IsA("UIStroke") and child.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual then
			if on then
				if child:GetAttribute(STROKE_OFF) == true then
					child.Enabled = true
					child:SetAttribute(STROKE_OFF, nil)
				end
			elseif child.Enabled then
				child.Enabled = false
				child:SetAttribute(STROKE_OFF, true)
			end
		end
	end
end

-- Round 19C: a label never clips or shrinks under the floor. Fixed-size type under the 14 px floor is raised to it, scaled type with no
-- size constraint gets the floor as its minimum, and a one-line label that is not scaled ends in an ellipsis instead of spilling.
local function guardClip(node: Texty)
	if not node:IsA("TextLabel") then
		return
	end
	local label = node :: TextLabel
	if label.TextScaled then
		local found = label:FindFirstChildOfClass("UITextSizeConstraint")
		local fixed: UITextSizeConstraint = found or Instance.new("UITextSizeConstraint")
		if not found then
			fixed.MaxTextSize = 100
			fixed.Parent = label
		end
		if fixed.MinTextSize < Theme.TextSize.Min then
			fixed.MinTextSize = Theme.TextSize.Min
		end
	else
		if label.TextSize < Theme.TextSize.Min then
			label.TextSize = Theme.TextSize.Min
		end
		if not label.TextWrapped and label.TextTruncate == Enum.TextTruncate.None then
			label.TextTruncate = Enum.TextTruncate.AtEnd
		end
	end
end

local queue: (Instance) -> ()

local function watch(ground: GuiObject, label: Instance)
	local set = watchers[ground]
	if not set then
		set = setmetatable({}, { __mode = "k" }) :: any
		watchers[ground] = set
		local function wake()
			for each in pairs(watchers[ground] or {}) do
				queue(each)
			end
		end
		ground:GetPropertyChangedSignal("BackgroundColor3"):Connect(wake)
		ground:GetPropertyChangedSignal("BackgroundTransparency"):Connect(wake)
		ground.Destroying:Connect(wake)
	end
	(set :: { [Instance]: boolean })[label] = true
end

local function evaluate(label: Texty)
	if kept(label) then
		return
	end
	local incoming = label.TextColor3
	local last = written[label]
	local base = incoming
	if last ~= nil and incoming == last then
		base = original[label] or incoming
	else
		original[label] = incoming
	end
	local ground = groundOf(label)
	local desired = base
	if ground and not isRarity(base) then
		watch(ground, label)
		local color = ground.BackgroundColor3
		local verdict = Math.Decide(base.R, base.G, base.B, color.R, color.G, color.B, Skin.LightAt)
		if verdict == "plum" then
			desired = Theme.Console.Plum
		elseif verdict == "cream" then
			desired = Theme.Console.CreamLight
		end
	elseif ground then
		watch(ground, label)
	end
	local key: Instance = label
	if desired ~= incoming then
		written[key] = desired
		local target = label :: TextLabel
		target.TextColor3 = desired
	elseif last ~= nil and desired == base then
		written[key] = nil
	end
	-- Dark type on a light ground carries no outline: a dark outline on dark type smears the letters into a blob (seen on "Locked",
	-- "Collect parts" and the quest objective lines in Round 19B). Outlines stay for light type over the world or a dark plate.
	local smear = false
	if ground then
		local g = ground.BackgroundColor3
		local groundLight = 0.299 * g.R + 0.587 * g.G + 0.114 * g.B
		local typeLight = 0.299 * desired.R + 0.587 * desired.G + 0.114 * desired.B
		smear = groundLight >= Skin.LightAt and typeLight < Skin.SmearTypeBelow
	end
	setStrokes(label, desired == base and not smear)
	if Builder.console19C() then
		guardClip(label)
	end
end

local function process()
	scheduled = false
	local started_at = os.clock()
	local batch = pending
	pending = {}
	for node in pairs(batch) do
		if node.Parent and (node:IsA("TextLabel") or node:IsA("TextButton") or node:IsA("TextBox")) then
			evaluate(node :: Texty)
		end
		if os.clock() - started_at > Skin.SweepSliceSeconds then
			-- the rest go back to the queue and run in the next slice
			for rest in pairs(batch) do
				if rest ~= node then
					pending[rest] = true
				end
			end
			batch = {}
			break
		end
		batch[node] = nil
	end
	if next(pending) ~= nil and not scheduled then
		scheduled = true
		task.delay(Skin.SweepDelaySeconds, process)
	end
end

function queue(node: Instance)
	pending[node] = true
	if not scheduled then
		scheduled = true
		task.delay(Skin.SweepDelaySeconds, process)
	end
end

local function hook(node: Instance)
	if not (node:IsA("TextLabel") or node:IsA("TextButton") or node:IsA("TextBox")) then
		return
	end
	if not hooked[node] then
		hooked[node] = true
		node:GetPropertyChangedSignal("TextColor3"):Connect(function()
			if node.TextColor3 ~= written[node] then
				queue(node)
			end
		end)
		node.AncestryChanged:Connect(function()
			queue(node)
		end)
	end
	queue(node)
end

-- Starts the pass once; does nothing unless the console skin is on.
function ConsoleSweep.Start()
	if started or not Builder.consoleOn() then
		return
	end
	started = true
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	for _, node in ipairs(playerGui:GetDescendants()) do
		hook(node)
	end
	playerGui.DescendantAdded:Connect(hook)
end

return ConsoleSweep
