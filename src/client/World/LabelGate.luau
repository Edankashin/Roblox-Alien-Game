--!strict
-- StarterPlayerScripts.Client.World.LabelGate: the one switch that hides world-space labels (every BillboardGui in the
-- world: nameplates, node plates, the waypoint, the Peddler's timer) while a cinematic runs, and gives back exactly what
-- each owner wanted afterwards. Bookkeeping is Shared/LabelHideMath. Presentation only.
-- Hide(reason) / Show(reason) are called by CinematicBars (every camera moment, skip and cancel included) and by the launch
-- sequence. A renderer that toggles a label itself calls LabelGate.Set(gui, enabled) instead of gui.Enabled = enabled, so its
-- own per-frame choices are remembered during a hold and not fought; any BillboardGui no renderer routes through Set is swept
-- up on Hide (recorded at its current Enabled, so one that was off stays off) and when one is created during a hold.
-- A watchdog releases a reason after MAX_HOLD_SECONDS so a missed Show can never leave the world without labels.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LabelHideMath = require(Shared:WaitForChild("LabelHideMath"))

local LabelRectMath = require(Shared:WaitForChild("LabelRectMath"))
local FieldNoticeData = require(Shared:WaitForChild("data"):WaitForChild("FieldNotice"))

local LabelGate = {}

local MAX_HOLD_SECONDS = 180

local state = LabelHideMath.new()
local tracked: { [BillboardGui]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local addedConnection: RBXScriptConnection? = nil
local holdTokens: { [string]: number } = {}
-- Field HUD pass (data/Flags.FieldHud, StartFieldPass): labels this pass switched off because they would draw over a reserved HUD
-- rectangle. A label here stays off whatever its owner asks until the pass lets it back; it is only ever hidden MORE.
-- Strong tables, on purpose (Round 14, found in Studio: with weak keys the collector dropped labels that were still in the world,
-- because only the Luau reference to an Instance is weak, so the pass silently stopped testing them). The pass removes a label
-- from all three when it leaves the world.
local fieldHidden: { [BillboardGui]: boolean } = {}
local fieldGuis: { [BillboardGui]: boolean } = {}
local fieldTextual: { [BillboardGui]: boolean } = {}
local captureTarget: BasePart? = nil
local fieldStarted = false

local function apply(gui: BillboardGui, enabled: boolean)
	if gui.Enabled ~= enabled then
		gui.Enabled = enabled
	end
end

local function track(gui: BillboardGui)
	if tracked[gui] then
		return
	end
	tracked[gui] = true
	gui.Destroying:Connect(function()
		tracked[gui] = nil
		LabelHideMath.Forget(state, gui)
	end)
end

local function sweepOne(gui: BillboardGui)
	track(gui)
	apply(gui, LabelHideMath.Track(state, gui, gui.Enabled or fieldHidden[gui] == true))
end

local function restoreAll()
	for gui in pairs(tracked) do
		if gui.Parent then
			local wanted = LabelHideMath.Wanted(state, gui)
			if wanted ~= nil then
				apply(gui, wanted and not fieldHidden[gui])
			end
		end
	end
end

-- A renderer's own toggle: remembered, and held down while a cinematic runs.
function LabelGate.Set(gui: BillboardGui, enabled: boolean)
	track(gui)
	apply(gui, LabelHideMath.Want(state, gui, enabled) and not fieldHidden[gui])
end

function LabelGate.IsHiding(): boolean
	return LabelHideMath.IsHiding(state)
end

local function release(reason: string)
	if LabelHideMath.Show(state, reason) then
		if addedConnection then
			addedConnection:Disconnect()
			addedConnection = nil
		end
		restoreAll()
	end
end

function LabelGate.Hide(reason: string)
	local first = LabelHideMath.Hide(state, reason)
	local token = (holdTokens[reason] or 0) + 1
	holdTokens[reason] = token
	task.delay(MAX_HOLD_SECONDS, function()
		if holdTokens[reason] == token then
			release(reason)
		end
	end)
	if not first then
		return
	end
	for _, instance in ipairs(Workspace:GetDescendants()) do
		if instance:IsA("BillboardGui") then
			sweepOne(instance)
		end
	end
	for gui in pairs(tracked) do
		apply(gui, false)
	end
	if not addedConnection then
		addedConnection = Workspace.DescendantAdded:Connect(function(instance)
			if instance:IsA("BillboardGui") then
				sweepOne(instance)
			end
		end)
	end
end

function LabelGate.Show(reason: string)
	holdTokens[reason] = (holdTokens[reason] or 0) + 1 -- cancels the watchdog
	release(reason)
end

-- The part of the alien being caught (nil when none): its label stays during a catch (FieldPolicy isTarget).
function LabelGate.SetCaptureTarget(part: BasePart?)
	captureTarget = part
end

-- The Field HUD pass. With data/Flags.FieldHud on, the bootstrap calls this once. ONE loop (data/FieldNotice LabelPassSeconds, about
-- ten times a second) takes each world label that is on screen and visible by every other rule, projects it to a pixel rectangle in
-- viewport space (the space of FieldState.Reserved) and hides it when FieldState.LabelAllowed refuses. It adds no per-label
-- connection (one DescendantAdded for discovery) and does nothing while a cinematic hold is on.
function LabelGate.StartFieldPass()
	if fieldStarted then
		return
	end
	fieldStarted = true
	local FieldState = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("FieldState"))
	local function discover(instance: Instance)
		if instance:IsA("BillboardGui") then
			fieldGuis[instance] = true
		end
	end
	for _, instance in ipairs(Workspace:GetDescendants()) do
		discover(instance)
	end
	Workspace.DescendantAdded:Connect(discover)
	local function isText(gui: BillboardGui): boolean
		local known = fieldTextual[gui]
		if known == nil then
			known = gui:FindFirstChildWhichIsA("TextLabel", true) ~= nil
			if known then
				fieldTextual[gui] = true
			end
		end
		return known
	end
	local function show(gui: BillboardGui)
		fieldHidden[gui] = nil
		local wanted = LabelHideMath.Wanted(state, gui)
		if wanted ~= false and not LabelHideMath.IsHiding(state) then
			apply(gui, true)
		end
	end
	local function step()
		local camera = Workspace.CurrentCamera
		if not camera or LabelHideMath.IsHiding(state) then
			return
		end
		local viewport = camera.ViewportSize
		for gui in pairs(fieldGuis) do
			if not gui.Parent then
				fieldGuis[gui] = nil
				fieldHidden[gui] = nil
				fieldTextual[gui] = nil
			elseif fieldHidden[gui] or gui.Enabled then
				local adornee = gui.Adornee
				if adornee and adornee:IsA("BasePart") and isText(gui) then
					local worldPoint = adornee.Position + gui.StudsOffsetWorldSpace + camera.CFrame:VectorToWorldSpace(gui.StudsOffset)
					-- Round 14, seen in Studio: a label whose centre is just off the screen edge still drew through the Menu button, so the
					-- test is "in front of the camera", not "centre on screen"; the rectangle decides.
					-- WorldToScreenPoint, not WorldToViewportPoint: it answers in the space of GuiObject.AbsolutePosition (from under
					-- the top bar), which is what the reserved HUD rectangles are in. The viewport form was 58 px off (found in Studio).
					local projected = camera:WorldToScreenPoint(worldPoint)
					local allowed = true
					if projected.Z > 0 then
						local rect = LabelRectMath.FromProjection(projected.X, projected.Y, projected.Z, gui.Size.X.Scale, gui.Size.Y.Scale, camera.FieldOfView, viewport.Y)
						if rect then
							local isTarget = captureTarget ~= nil and (adornee == captureTarget or adornee:IsDescendantOf(captureTarget))
							allowed = FieldState.LabelAllowed(rect, isTarget)
							-- Seen in the Round 14 playthrough: standing beside the Peddler, its sign filled a corner of the screen. A label
							-- drawn taller than this share of the screen is too close to read and only hides the world.
							if allowed and not isTarget and viewport.Y > 0 and rect.h / viewport.Y > FieldNoticeData.LabelMaxHeight then
								allowed = false
							end
						end
					end
					if allowed then
						if fieldHidden[gui] then
							show(gui)
						end
					elseif not fieldHidden[gui] then
						fieldHidden[gui] = true
						apply(gui, false)
					end
				elseif fieldHidden[gui] then
					show(gui)
				end
			end
		end
	end
	task.spawn(function()
		while true do
			local ok, err = pcall(step :: () -> any)
			if not ok then
				warn("[LabelGate] field pass: " .. tostring(err))
			end
			task.wait(FieldNoticeData.LabelPassSeconds)
		end
	end)
end

-- Releases every hold (an interruption).
function LabelGate.Reset()
	if LabelHideMath.Reset(state) then
		if addedConnection then
			addedConnection:Disconnect()
			addedConnection = nil
		end
		restoreAll()
	end
end

return LabelGate
