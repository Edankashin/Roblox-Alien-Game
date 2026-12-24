--!strict
-- StarterPlayerScripts.Client.World.LaunchSequence: the lift-off to the next world, pure presentation.
-- The server has already accepted Launch and fired Launched; this only shows it. From Play:
--   0 s       the camp latch closes first (CampRenderer.BeginLaunch): the server's reset for the next world arrives
--             right behind Launched (WorldChanged, ModulesChanged) and would rebuild the camp under the rising ship, so
--             those pushes are held until the screen is black. Toasts and banners hush and wait for the whole sequence
--             (Toast.Hush, Toast.QuietFor): nothing announces over the lift-off. Then the launch music
--             (MusicDirector.SetLaunch) and the Sounds.Launch hit (MusicDirector.Stinger, which ducks the other
--             beds), a Featured burst at the ship's base, the camera glides to the ship's side over
--             Config.LaunchCameraGlideSeconds and keeps aiming at the ship as it rises (CameraDirector.FollowShip with
--             CampRenderer.ShipFocus, the ship's position now: the director owns the camera) and the ship starts rising
--             (CampRenderer.LiftShip: Config.LaunchLiftStuds over Config.LaunchLiftSeconds, Quad In).
--   skip      a repeat launch (the server's summary says canSkip: not the player's first) shows "Tap to skip" from
--             Config.LaunchSkipHintSeconds, and a tap, click or key from Config.LaunchSkipMinSeconds ends the lift at once:
--             the fade starts, the server is told (SkipLaunch: it moves its teleport up) and the ship keeps rising behind
--             the fade. With Skip cinematics on (Prefs) a repeat launch skips by itself at that moment. A first launch
--             always plays in full.
--   lift end  the LaunchFade ScreenGui (DisplayOrder 50, over the toasts) fades a black frame in over
--             Config.LaunchFadeSeconds with "Next stop: <world>" centred in white outlined Title text.
--   stats     once black, the statistics card (Shared/LaunchStats: aliens caught, this world's species found, perfect
--             catches, time played) fades in line by line under the name, Config.LaunchStatsStaggerSeconds apart; the
--             hold is then Config.LaunchStatsHoldSeconds and a tap ends it sooner.
--   black     placeLive: stay black, the server's teleport takes over. Should nothing happen for
--             Config.LaunchHoldSeconds + Config.TeleportGraceSeconds, the camp comes back as a safety net.
--             not placeLive (Studio, or an unpublished place): hold Config.LaunchHoldSeconds, the
--             LAUNCH_NO_PLACE toast (queued behind the quiet moment, shown once: OnceGate), and the camp comes back.
--   return    the ship is put back, the held camp redrawn for the next world (CampRenderer.EndLaunch) and the
--             camera handed back while the screen is still black, then the frame fades out over
--             Config.LaunchFadeSeconds and onDone runs (the bootstrap restores the HUD). IsPlaying is true
--             from Play until onDone; a second Play meanwhile is ignored.
-- Nothing here decides anything: the server moves the player, this only draws the departure.

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local OnceGate = require(Shared:WaitForChild("OnceGate"))
local LaunchStats = require(Shared:WaitForChild("LaunchStats"))
local LabelGate = require(script.Parent:WaitForChild("LabelGate"))
local Net = require(Shared:WaitForChild("Net"))
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))
local Worlds = require(Shared:WaitForChild("data"):WaitForChild("Worlds"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Builder = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Builder"))
local Toast = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Toast"))
local CameraDirector = require(script.Parent:WaitForChild("CameraDirector"))
local CampRenderer = require(script.Parent:WaitForChild("CampRenderer"))
local MusicDirector = require(script.Parent:WaitForChild("MusicDirector"))
local Vfx = require(script.Parent:WaitForChild("Vfx"))
local WardrobeFx = require(script.Parent:WaitForChild("WardrobeFx"))

local LaunchSequence = {}

local DISPLAY_ORDER = 50 -- above the toasts (40) and every panel
local LINE_WIDTH = 0.8 -- the "Next stop" line, in screen Scale
local LINE_HEIGHT = 0.14
local LINE_Y = 0.5 -- the line's centre with no statistics card
local HEADING_Y = 0.2 -- "<world> complete!", over the card
local LINE_Y_WITH_STATS = 0.84 -- "Next stop" moves under the card
local STATS_TOP = 0.36 -- the card's first line, centre, in screen Scale
local STATS_STEP = 0.1 -- from one line's centre to the next
local STATS_WIDTH = 0.8
local STATS_HEIGHT = 0.075
-- Flags.FieldHud (Round 16): five card lines (the best catch joins) and a tease line, so the rows tighten to fit 568 x 320.
local FIELD = Flags.FieldHud
local STATS_MAX = if FIELD then LaunchStats.MaxLinesField else LaunchStats.MaxLines
local FIELD_STATS_TOP = 0.31
local FIELD_STATS_STEP = 0.085
local FIELD_STATS_HEIGHT = 0.07
local FIELD_LINE_Y = 0.79 -- "Next stop" under the card
local FIELD_TEASE_Y = 0.885 -- "Up next: meet <warden>!"
local FIELD_HINT_Y = 0.955
local HINT_Y = 0.9 -- "Tap to skip", above the bottom edge
local HINT_HEIGHT = 0.06
local HINT_FADE_SECONDS = 0.3

local playing = false
local gui: ScreenGui? = nil
local black: Frame? = nil
local line: TextLabel? = nil
local lineStroke: UIStroke? = nil
local statLabels: { TextLabel } = {}
local heading: TextLabel? = nil -- "<world> complete!"
local tease: TextLabel? = nil -- Round 16 (FieldHud): the next world's warden
local hint: TextLabel? = nil -- outside the black frame: it shows over the world during the lift

-- Lookups ------------------------------------------------------------------

-- How long toasts and banners wait from Play: the lift, the fade to black, the hold and the fade back. A launch that
-- teleports ends sooner (the place is gone); one that waits out the teleport grace asks for the fade back again below.
local function quietSeconds(): number
	return Config.LaunchLiftSeconds + Config.LaunchFadeSeconds + Config.LaunchHoldSeconds + Config.LaunchFadeSeconds
end

-- How long the camera stays on the rising ship if nothing hands it back sooner: the lift, the fade, and the longest wait
-- on black (the hold plus the teleport grace). settle() hands it back as the screen goes black for the return.
local function followSeconds(): number
	return Config.LaunchLiftSeconds + Config.LaunchFadeSeconds + Config.LaunchHoldSeconds + Config.TeleportGraceSeconds
end

-- The next world's name from the strings table (WORLD_<id>), or the Worlds row, or the key itself.
local function worldName(worldId: number): string
	local key = "WORLD_" .. tostring(worldId)
	local text = Builder.text(key)
	if text ~= key then
		return text
	end
	local def = Worlds[worldId]
	return if def then def.name else key
end

-- The fade gui, built once and kept disabled between launches.
local function build()
	if gui then
		return
	end
	local root = Builder.screen("LaunchFade", DISPLAY_ORDER)
	root.Enabled = false
	local frame = Builder.frame({
		parent = root,
		name = "Black",
		color = Theme.Colors.Black,
		transparency = 1,
		size = UDim2.fromScale(1, 1),
	})
	local label = Builder.label({
		parent = frame,
		name = "NextStop",
		text = "",
		textSize = Theme.TextSize.Title,
		color = Theme.Colors.White,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(LINE_WIDTH, LINE_HEIGHT),
		anchor = Vector2.new(0.5, 0.5),
	})
	label.TextTransparency = 1
	local stroke = label:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Transparency = 1
	end
	for index = 1, STATS_MAX do
		local stat = Builder.label({
			parent = frame,
			name = "Stat" .. tostring(index),
			text = "",
			textSize = Theme.TextSize.Label,
			color = Theme.Colors.White,
			position = if FIELD
				then UDim2.fromScale(0.5, FIELD_STATS_TOP + (index - 1) * FIELD_STATS_STEP)
				else UDim2.fromScale(0.5, STATS_TOP + (index - 1) * STATS_STEP),
			size = UDim2.fromScale(STATS_WIDTH, if FIELD then FIELD_STATS_HEIGHT else STATS_HEIGHT),
			anchor = Vector2.new(0.5, 0.5),
		})
		table.insert(statLabels, stat)
	end
	local head = Builder.label({
		parent = frame,
		name = "Heading",
		text = "",
		textSize = Theme.TextSize.Title,
		color = Theme.Colors.Featured,
		position = UDim2.fromScale(0.5, HEADING_Y),
		size = UDim2.fromScale(LINE_WIDTH, LINE_HEIGHT),
		anchor = Vector2.new(0.5, 0.5),
	})
	heading = head
	if FIELD then
		tease = Builder.label({
			parent = frame,
			name = "Tease",
			text = "",
			textSize = Theme.TextSize.Body,
			color = Theme.Colors.Featured,
			position = UDim2.fromScale(0.5, FIELD_TEASE_Y),
			size = UDim2.fromScale(LINE_WIDTH, FIELD_STATS_HEIGHT),
			anchor = Vector2.new(0.5, 0.5),
		})
	end
	local skip = Builder.label({
		parent = root,
		name = "SkipHint",
		text = Strings.LAUNCH_SKIP_HINT,
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.White,
		position = UDim2.fromScale(0.5, if FIELD then FIELD_HINT_Y else HINT_Y),
		size = UDim2.fromScale(LINE_WIDTH, HINT_HEIGHT),
		anchor = Vector2.new(0.5, 0.5),
	})
	gui, black, line, lineStroke, hint = root, frame, label, stroke, skip
end

-- A label's text and its outline to `transparency`, at once (seconds 0) or tweened.
local function showLabel(label: TextLabel, transparency: number, seconds: number)
	local stroke = label:FindFirstChildOfClass("UIStroke")
	if seconds <= 0 then
		label.TextTransparency = transparency
		if stroke then
			stroke.Transparency = transparency
		end
		return
	end
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(label, info, { TextTransparency = transparency }):Play()
	if stroke then
		TweenService:Create(stroke, info, { Transparency = transparency }):Play()
	end
end

local function isTap(input: InputObject): boolean
	local kind = input.UserInputType
	return kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.Keyboard or kind == Enum.UserInputType.Gamepad1
end

-- Steps ----------------------------------------------------------------------

-- Tweens the black frame and its line to `transparency` (0 is black) over Config.LaunchFadeSeconds and
-- yields until the frame's tween ends.
local function fade(transparency: number, direction: Enum.EasingDirection)
	local frame, label, stroke = black, line, lineStroke
	if not frame then
		return
	end
	local info = TweenInfo.new(Config.LaunchFadeSeconds, Enum.EasingStyle.Quad, direction)
	if label then
		TweenService:Create(label, info, { TextTransparency = transparency }):Play()
	end
	if stroke then
		TweenService:Create(stroke, info, { Transparency = transparency }):Play()
	end
	if transparency >= 1 then
		for _, stat in ipairs(statLabels) do
			showLabel(stat, 1, Config.LaunchFadeSeconds) -- the card leaves with the black
		end
		if heading then
			showLabel(heading, 1, Config.LaunchFadeSeconds)
		end
		if tease then
			showLabel(tease, 1, Config.LaunchFadeSeconds)
		end
	end
	local tween = TweenService:Create(frame, info, { BackgroundTransparency = transparency })
	tween:Play()
	tween.Completed:Wait()
end

-- Puts the world back the way it was while the screen is still black: the ship on its slab, the camp the server
-- reset for the next world drawn at last (it was held while the ship rose) and the camera with the character (the
-- pan has normally finished by now; Cancel covers reduced timings).
local function settle()
	CampRenderer.ResetShip()
	CampRenderer.EndLaunch()
	if CameraDirector.IsBusy() then
		CameraDirector.Cancel()
	end
end

-- Public API -------------------------------------------------------------

function LaunchSequence.IsPlaying(): boolean
	return playing
end

-- A plain fade of the LaunchFade screen for the Star Chart's Fly: to black (toBlack) or back up over
-- `seconds`, then onDone. Does nothing while a launch sequence owns the screen (onDone still runs).
function LaunchSequence.Fade(seconds: number, toBlack: boolean, onDone: (() -> ())?)
	build()
	local root, frame = gui, black
	if playing or not root or not frame then
		if onDone then
			onDone()
		end
		return
	end
	root.Enabled = true
	local info = TweenInfo.new(math.max(seconds, 0), Enum.EasingStyle.Quad, if toBlack then Enum.EasingDirection.In else Enum.EasingDirection.Out)
	local tween = TweenService:Create(frame, info, { BackgroundTransparency = if toBlack then 0 else 1 })
	tween.Completed:Once(function(state: Enum.PlaybackState)
		if state ~= Enum.PlaybackState.Completed then
			return -- a newer fade took over the frame
		end
		if not toBlack then
			root.Enabled = false
		end
		if onDone then
			onDone()
		end
	end)
	tween:Play()
end

-- Plays the departure for `nextWorldId`. With placeLive the screen stays black for the server's
-- teleport; without it the camp returns after the hold. onDone runs once the fade has lifted. `summary` (the server's,
-- checked by LaunchStats.Clean) adds the statistics card on the black screen and, on a repeat launch, the skip.
function LaunchSequence.Play(nextWorldId: number, placeLive: boolean, onDone: () -> (), summary: LaunchStats.Summary?)
	if playing then
		return
	end
	playing = true
	LabelGate.Hide("launch") -- the Peddler's timer, node plates and name tags stay out of the lift-off
	CampRenderer.BeginLaunch() -- before anything yields and before LiftShip: the reset pushes are on their way
	Toast.Hush() -- what is on screen leaves and replays after the sequence
	local holdSeconds = if summary then Config.LaunchStatsHoldSeconds else Config.LaunchHoldSeconds
	Toast.QuietFor(quietSeconds() - Config.LaunchHoldSeconds + holdSeconds)
	build()
	local name = worldName(nextWorldId)
	local label = line
	if label then
		label.Text = Strings.LAUNCH_NEXT_STOP:format(name)
		label.Position = UDim2.fromScale(0.5, if summary then (if FIELD then FIELD_LINE_Y else LINE_Y_WITH_STATS) else LINE_Y)
	end
	local statLines: { string } = if summary
		then LaunchStats.Lines(summary, {
			Caught = Strings.LAUNCH_STATS_CAUGHT,
			Perfect = Strings.LAUNCH_STATS_PERFECT,
			Found = Strings.LAUNCH_STATS_FOUND,
			TimeHours = Strings.LAUNCH_STATS_TIME_HOURS,
			TimeMinutes = Strings.LAUNCH_STATS_TIME_MINUTES,
			CaughtSince = Strings.LAUNCH_STATS_CAUGHT_SINCE,
			PerfectSince = Strings.LAUNCH_STATS_PERFECT_SINCE,
			TimeHoursSince = Strings.LAUNCH_STATS_TIME_HOURS_SINCE,
			TimeMinutesSince = Strings.LAUNCH_STATS_TIME_MINUTES_SINCE,
			CaughtAll = Strings.LAUNCH_STATS_CAUGHT_ALL,
			PerfectAll = Strings.LAUNCH_STATS_PERFECT_ALL,
			TimeHoursAll = Strings.LAUNCH_STATS_TIME_HOURS_ALL,
			TimeMinutesAll = Strings.LAUNCH_STATS_TIME_MINUTES_ALL,
			Best = if FIELD then Strings.LAUNCH_STATS_BEST else nil :: any,
		}, function(tier: string): string
			return (Strings :: any)["TIER_" .. tier] or tier
		end)
		else {}
	for index, stat in ipairs(statLabels) do
		stat.Text = statLines[index] or ""
		showLabel(stat, 1, 0)
	end
	local head = heading
	if head then
		head.Text = if summary then Strings.LAUNCH_STATS_TITLE:format(worldName(nextWorldId - 1)) else ""
		showLabel(head, 1, 0)
	end
	local teaseLabel = tease
	if teaseLabel then
		local warden = if summary then LaunchStats.TeaseWarden(Worlds[nextWorldId]) else nil
		teaseLabel.Text = if warden then Strings.LAUNCH_STATS_TEASE:format(warden) else ""
		showLabel(teaseLabel, 1, 0)
	end
	local skipHint = hint
	if skipHint then
		skipHint.Text = Strings.LAUNCH_SKIP_HINT -- the card's "Tap to continue" of the last launch is gone
		showLabel(skipHint, 1, 0)
	end

	local shipAt = CampRenderer.ShipPosition()
	MusicDirector.SetLaunch(true) -- the launch cue takes the mix until the sequence ends
	MusicDirector.Stinger("Launch") -- the lift-off hit (Sounds.Launch)
	Vfx.ModuleBurst(shipAt, Theme.Colors.Featured)
	if CameraDirector.IsBusy() then
		CameraDirector.Cancel() -- the last module's pan may still be gliding; the launch takes its place
	end
	-- The ship's position now, not the point it rests at: it rises Config.LaunchLiftStuds and the shot rises with it.
	-- The equipped fanfare waits for this camera to settle on its side shot (with a fallback timer in WardrobeFx), so the
	-- burst goes off on screen and not behind the player's avatar during the glide.
	WardrobeFx.ExpectCamera()
	if not CameraDirector.FollowShip(CampRenderer.ShipFocus, followSeconds(), nil, WardrobeFx.CameraReady) then
		WardrobeFx.CameraReady() -- no camera move: nothing to wait for
	end

	-- One gate per launch: the lift reports its end once, and the return (the hold, the toast, the fade back) runs once,
	-- however many times the engine raises the event the report rides on.
	local once = OnceGate.new()
	local started = os.clock()
	local tapped = false -- a tap on the black screen: the statistics hold ends
	local inputConnection: RBXScriptConnection? = nil
	local liftEnded: () -> ()

	-- The skip (a repeat launch only): the hint, then a tap, or at once with Skip cinematics on. The same connection then
	-- listens for the tap that ends the statistics hold.
	local root = gui
	if root and LaunchStats.SkipAllowed(summary, math.huge, 0) then
		root.Enabled = true -- the black frame is still clear; only the hint shows
		task.delay(Config.LaunchSkipHintSeconds, function()
			if skipHint and playing and not once.Taken("lift") then
				showLabel(skipHint, 0, HINT_FADE_SECONDS)
			end
		end)
		if Prefs.SkipCinematics() then
			task.delay(Config.LaunchSkipMinSeconds, function()
				liftEnded()
			end)
		end
	end
	inputConnection = UserInputService.InputBegan:Connect(function(input: InputObject)
		if not isTap(input) then
			return
		end
		if once.Taken("lift") then
			tapped = true
		elseif LaunchStats.SkipAllowed(summary, os.clock() - started, Config.LaunchSkipMinSeconds) then
			liftEnded()
		end
	end)

	liftEnded = function()
		local early = os.clock() - started < Config.LaunchLiftSeconds - 0.05
		if not once.Take("lift") then
			return
		end
		if early then
			Net.event("SkipLaunch"):FireServer() -- the server moves its teleport up; the ship keeps rising behind the fade
		end
		if skipHint then
			showLabel(skipHint, 1, HINT_FADE_SECONDS)
		end
		task.spawn(function()
			if root then
				root.Enabled = true
			end
			fade(0, Enum.EasingDirection.In)
			tapped = false
			if head and summary then
				showLabel(head, 0, Config.LaunchStatsStaggerSeconds)
			end
			for index, stat in ipairs(statLabels) do
				if statLines[index] then
					task.delay(index * Config.LaunchStatsStaggerSeconds, showLabel, stat, 0, Config.LaunchStatsStaggerSeconds)
				end
			end
			if teaseLabel and teaseLabel.Text ~= "" then
				task.delay((#statLines + 1) * Config.LaunchStatsStaggerSeconds, showLabel, teaseLabel, 0, Config.LaunchStatsStaggerSeconds)
			end
			-- FieldHud: with no teleport to wait for, a tap ends the card; say so once every line is up.
			if FIELD and skipHint and not placeLive and #statLines > 0 then
				task.delay((#statLines + 2) * Config.LaunchStatsStaggerSeconds, function()
					if playing then
						skipHint.Text = Strings.LAUNCH_STATS_CONTINUE
						showLabel(skipHint, 0, HINT_FADE_SECONDS)
					end
				end)
			end
			-- Waits `seconds`, or less when a tap comes after every line is up.
			local function hold(seconds: number)
				local shown = (#statLines + 1) * Config.LaunchStatsStaggerSeconds
				local from = os.clock()
				while os.clock() - from < seconds do
					if tapped and #statLines > 0 and os.clock() - from >= shown then
						break
					end
					tapped = false
					task.wait(0.05)
				end
			end
			if placeLive then
				-- The teleport takes over from here; this thread dies with the place. Should the
				-- teleport never come, bring the camp back rather than leave the player in the dark.
				task.wait(holdSeconds + Config.TeleportGraceSeconds)
				print(("[%s] launch: no teleport after %d s, returning to the camp"):format(Config.WorkingTitle, Config.LaunchHoldSeconds + Config.TeleportGraceSeconds))
			else
				hold(holdSeconds)
				if once.Take("noPlaceToast") then
					Toast.Show(Strings.LAUNCH_NO_PLACE:format(name), Theme.Colors.Featured)
				end
			end
			settle()
			Toast.QuietFor(Config.LaunchFadeSeconds) -- the fade back stays clear even after a long wait for a teleport
			fade(1, Enum.EasingDirection.Out)
			if root then
				root.Enabled = false
			end
			if inputConnection then
				inputConnection:Disconnect()
			end
			playing = false
			LabelGate.Show("launch")
			MusicDirector.SetLaunch(false)
			onDone()
		end)
	end
	CampRenderer.LiftShip(Config.LaunchLiftStuds, Config.LaunchLiftSeconds, liftEnded)
end

return LaunchSequence
