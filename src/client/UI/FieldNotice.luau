--!strict
-- StarterPlayerScripts.Client.UI.FieldNotice: the one notice strip of the Field HUD trial (data/Flags.FieldHud, Round 14).
-- Top centre under the objective card; shows the one line UI/FieldState.ReadNotice() returns (it holds notices during a catch,
-- reveal, panel, launch or travel and drops an expired offer) and hides when it returns nil. ONE loop, polled about five times
-- a second (data/FieldNotice PollSeconds). Built only when the flag is on (the bootstrap starts it). Presentation only.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("FieldNotice"))
local Builder = require(script.Parent.Builder)
local FieldState = require(script.Parent.FieldState)
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local ConsoleData = require(Shared:WaitForChild("data"):WaitForChild("ConsoleHud"))

local FieldNotice = {}

local started = false

function FieldNotice.Start()
	if started then
		return
	end
	started = true
	local root = Builder.screen("FieldNotice", Data.DisplayOrder)
	local strip = Builder.pill({
		parent = root,
		name = "Strip",
		position = UDim2.fromScale(0.5, Data.Top),
		anchor = Vector2.new(0.5, 0),
		size = UDim2.fromScale(Data.Width, Data.Height),
		color = Theme.Colors.Outline,
		transparency = Data.StripAlpha,
		stroke = Theme.Stroke.Text,
		strokeColor = Theme.Colors.Featured,
	})
	local label = Builder.label({
		parent = strip,
		name = "Text",
		text = "",
		textSize = Data.TextSize,
		position = UDim2.fromScale(0.04, 0.1),
		size = UDim2.fromScale(0.92, 0.8),
		color = Theme.Colors.White,
	})
	Builder.oneLine(label, true)
	strip.Visible = false
	-- The strip hangs under whatever the objective plate (PlayerGui.Tutorial) shows now, never over it.
	local function topNow(): number
		local top = Data.Top
		local holder = root.Parent
		local objective = if holder then holder:FindFirstChild("Tutorial") else nil
		local screenH = root.AbsoluteSize.Y
		if objective and objective:IsA("ScreenGui") and objective.Enabled and screenH > 0 then
			-- AbsolutePosition is measured from under the top bar even in a ScreenGui that ignores the inset (measured in Studio: the
			-- plate reported 0.079 of the screen where it draws at 0.185), and this strip's Scale position is of the whole screen, so
			-- the inset is always added back.
			local inset = game:GetService("GuiService"):GetGuiInset().Y
			for _, child in ipairs(objective:GetChildren()) do
				if child:IsA("GuiObject") and child.Visible and child.AbsoluteSize.Y > 0 then
					local bottom = (child.AbsolutePosition.Y + child.AbsoluteSize.Y + inset) / screenH
					if bottom < Data.MaxTop then
						top = math.max(top, bottom + Data.Gap)
					end
				end
			end
		end
		return top
	end
	local shown: string? = nil
	-- Round 18: the objective plate owns the top right, so the strip stands bottom centre above the catch pill.
	local consoleOn = Flags.Round18 and Flags.FieldHud
	if consoleOn then
		strip.AnchorPoint = Vector2.new(0.5, 1)
		topNow = function(): number
			return ConsoleData.Notice.Bottom
		end
	end
	task.spawn(function()
		while root.Parent do
			local text = FieldState.ReadNotice()
			if text ~= shown then
				shown = text
				if text then
					label.Text = text
					strip.Position = UDim2.fromScale(0.5, topNow())
				end
				strip.Visible = text ~= nil
			end
			task.wait(Data.PollSeconds)
		end
	end)
end

return FieldNotice
