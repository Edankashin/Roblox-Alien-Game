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

local LabelGate = {}

local MAX_HOLD_SECONDS = 180

local state = LabelHideMath.new()
local tracked: { [BillboardGui]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local addedConnection: RBXScriptConnection? = nil
local holdTokens: { [string]: number } = {}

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
	apply(gui, LabelHideMath.Track(state, gui, gui.Enabled))
end

local function restoreAll()
	for gui in pairs(tracked) do
		if gui.Parent then
			local wanted = LabelHideMath.Wanted(state, gui)
			if wanted ~= nil then
				apply(gui, wanted)
			end
		end
	end
end

-- A renderer's own toggle: remembered, and held down while a cinematic runs.
function LabelGate.Set(gui: BillboardGui, enabled: boolean)
	track(gui)
	apply(gui, LabelHideMath.Want(state, gui, enabled))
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
