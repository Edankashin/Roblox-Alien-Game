--!strict
-- StarterPlayerScripts.Client.UI.ShipCelebration: the "SHIP COMPLETE!" presentation (behind data/Flags.ShipCelebration; the
-- server's ShipComplete event only exists with the flag on). Presentation only: about 3.8 s, skippable by tap or key, never
-- disables input, no camera lock, shake, teleport or flash. Outlined headline and a next-action line over the world; the
-- existing module burst for confetti. Under Reduced Motion: a banner with a gentle pulse and the sound, nothing else.
-- Shared/ShipCelebrationMath.Queue keeps one presentation at a time: a duplicate is dropped, and while a capture or reveal is
-- up (the caller's `blocked`) it waits, then falls back to a plain toast after QueueWaitSeconds. All numbers: data/ShipCelebration.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Net = require(Shared:WaitForChild("Net"))
local Math = require(Shared:WaitForChild("ShipCelebrationMath"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("ShipCelebration"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Builder = require(script.Parent.Builder)
local Toast = require(script.Parent.Toast)
local Prefs = require(script.Parent.Parent.Prefs)
local Vfx = require(script.Parent.Parent.World.Vfx)
local CampRenderer = require(script.Parent.Parent.World.CampRenderer)
local RigAnimator = require(script.Parent.Parent.World.RigAnimator)

local ShipCelebration = {}

local queue = Math.Queue()
local gui: ScreenGui? = nil
local headline: TextLabel? = nil
local nextLine: TextLabel? = nil
local scaler: UIScale? = nil
local skipRequested = false

local function color(key: string): Color3
	return (Theme.Colors :: any)[key] :: Color3
end

local function build()
	if gui then
		return
	end
	local root = Builder.screen("ShipCelebration", Data.DisplayOrder)
	root.Enabled = false
	gui = root
	local head = Builder.label({
		parent = root,
		name = "Headline",
		text = Strings.SHIP_COMPLETE_HEADLINE,
		textSize = Data.HeadlineSize,
		color = color(Data.HeadlineColor),
		position = UDim2.fromScale(0.5, Data.HeadlineY),
		size = UDim2.fromScale(Data.HeadlineWidth, 0.14),
		anchor = Vector2.new(0.5, 0.5),
	})
	head.TextTransparency = 1
	local scale = Instance.new("UIScale")
	scale.Parent = head
	scaler = scale
	headline = head
	local line = Builder.label({
		parent = root,
		name = "Next",
		text = Strings.SHIP_COMPLETE_NEXT,
		textSize = Data.NextSize,
		color = color(Data.NextColor),
		position = UDim2.fromScale(0.5, Data.NextY),
		size = UDim2.fromScale(Data.NextWidth, 0.08),
		anchor = Vector2.new(0.5, 0.5),
	})
	line.TextTransparency = 1
	nextLine = line
end

-- Nearby workers cheer (behind Flags.AlienStates): at most `cap` rendered workers within `radius` studs of the ship play the Celebrate
-- state, then the machine returns each to the state it was in (Work). Cosmetic and local; nothing is spawned.
local function cheerNearbyWorkers(cap: number, radius: number)
	if not Flags.AlienStates then
		return
	end
	for _, model in ipairs(CampRenderer.WorkersNear(CampRenderer.ShipPosition(), radius, cap)) do
		RigAnimator.SetState(model, "Celebrate")
	end
end

local function fade(label: TextLabel, to: number)
	TweenService:Create(label, TweenInfo.new(Data.FadeSeconds), { TextTransparency = to }):Play()
end

-- Tells the server the player saw this ship's celebration (finished, skipped or fallen back to the toast) so it writes the receipt
-- (profile.shipCelebrated). A replay (/celebrate) never does. A failed call only means the notice may show once more on a later join.
local function acknowledge(shipId: string, replay: boolean)
	if replay then
		return
	end
	task.spawn(function()
		pcall(function()
			Net.func("ShipCelebrated"):InvokeServer(shipId)
		end)
	end)
end

local function run(shipId: string, replay: boolean, onDone: () -> ())
	build()
	local root, head, line, scale = gui, headline, nextLine, scaler
	if not (root and head and line and scale) then
		onDone()
		return
	end
	-- Skip cinematics: the Reduced Motion banner path (a still headline and the next line, no burst, no cheer wait), the same text as a toast.
	local reduced = Prefs.ReducedMotion() or Prefs.SkipCinematics()
	skipRequested = false
	root.Enabled = true
	if Data.SoundEnabled then
		Builder.playSound(Sounds.ModuleComplete)
	end
	local skipConnection = UserInputService.InputBegan:Connect(function(input: InputObject)
		local kind = input.UserInputType
		if (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.Keyboard) and not Toast.PanelOpen() then
			skipRequested = true -- never sunk: the same tap still reaches the game
		end
	end)
	task.spawn(function()
		local t = 0
		local last = os.clock()
		local shown: { [string]: boolean } = {}
		while not skipRequested do
			local nowClock = os.clock()
			-- Field HUD: a panel opened during the celebration hides it and pauses its clock (it never draws over a panel); it resumes on close.
			local paused = Toast.PanelOpen()
			t = Math.Advance(t, nowClock - last, paused)
			last = nowClock
			root.Enabled = not paused
			if paused then
				skipRequested = false -- the tap that opened or used the panel is not a skip
				task.wait()
				continue
			end
			local phase = Math.Phase(t, Data.Timeline, reduced, Data.ReducedSeconds)
			if phase == "done" then
				break
			end
			if phase == "cheer" and not shown.cheer then
				shown.cheer = true
				cheerNearbyWorkers(Data.CheerCap, Data.CheerRadius)
			elseif (phase == "headline" or phase == "next") and not shown.headline then
				shown.headline = true
				fade(head, 0)
				if reduced then
					TweenService:Create(scale, TweenInfo.new(Data.PulseSeconds / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 1, true), { Scale = Data.PulseScale }):Play()
				else
					Vfx.ModuleBurst(CampRenderer.ShipPosition(), color(Data.BurstColor))
				end
			end
			if phase == "next" and not shown.next then
				shown.next = true
				fade(line, 0)
			end
			task.wait()
		end
		skipConnection:Disconnect()
		fade(head, 1)
		fade(line, 1)
		task.wait(Data.FadeSeconds)
		root.Enabled = false
		queue.Finish()
		acknowledge(shipId, replay)
		onDone()
	end)
end

-- The join-time notice (Decision B76): a ship finished offline, or a presentation that was cut short, gets this one toast and nothing else.
-- The server wrote the receipt when it answered, so it is said at most once. Asks once; pull, so no push can arrive before the listener.
function ShipCelebration.AskNotice()
	task.spawn(function()
		local ok, shipId = pcall(function(): any
			return Net.func("ShipNotice"):InvokeServer()
		end)
		if ok and type(shipId) == "string" and shipId ~= "" then
			Toast.Show(Strings.SHIP_COMPLETE_HEADLINE, color(Data.HeadlineColor))
		end
	end)
end

-- The server said the ship is complete. `blocked` is true while a capture or reveal is on screen. `replay` is the asked-for
-- second showing (Dev /celebrate today): it plays although this ship was shown before.
function ShipCelebration.Offer(shipId: string, replay: boolean, blocked: () -> boolean)
	if not queue.Offer(shipId, replay) then
		return
	end
	task.spawn(function()
		local waited = 0
		while true do
			local id = queue.Take(blocked())
			if id then
				run(id, replay, function() end)
				return
			end
			local nextWaited, giveUp = Math.WaitStep(waited, Data.QueuePollSeconds, Data.QueueWaitSeconds, Toast.PanelOpen())
			waited = nextWaited
			if giveUp then
				if queue.Drop() then
					Toast.Show(Strings.SHIP_COMPLETE_HEADLINE, color(Data.HeadlineColor)) -- the non-blocking fallback
					acknowledge(shipId, replay)
				end
				return
			end
			task.wait(Data.QueuePollSeconds)
		end
	end)
end

return ShipCelebration
