--!strict
-- StarterPlayerScripts.Client.QaDiagnostics: the client half of the QA diagnostics (Round 17, priority 6). Inert unless Studio or a QA
-- build (Workspace attribute QaBuild, not the production universe). Samples frame times (RenderStepped), counts script errors
-- (ScriptContext.Error; an error whose trace names a UI script counts as a UI error too) and sends ONE small summary per minute through
-- the remote QaDiagReport. The server clamps and rate-limits it and only prints it. Read-only: it changes nothing in the game.

local RunService = game:GetService("RunService")
local ScriptContext = game:GetService("ScriptContext")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local QaPlaces = require(Shared:WaitForChild("data"):WaitForChild("QaPlaces"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("QaDiagnostics"))
local QaDiagMath = require(Shared:WaitForChild("QaDiagMath"))

local QaDiagnostics = {}

local started = false

local function memoryMb(): number
	local ok, mb = pcall(function(): number
		return Stats:GetTotalMemoryUsageMb()
	end)
	return if ok then mb else 0
end

-- Round 18: one catch input event (prompt_eligible, press_accepted, press_ignored) for the server log's `[QA] catch_input` lines. Inert
-- unless QA diagnostics are on (same gate as Start); self rate-limited.
local lastCatchInput = 0
function QaDiagnostics.CatchInput(event: string, detail: string?)
	if not started then
		return
	end
	local now = os.clock()
	if now - lastCatchInput < 0.1 then
		return
	end
	lastCatchInput = now
	task.spawn(function()
		Net.event(Data.CatchInputRemote):FireServer(event, detail)
	end)
end

function QaDiagnostics.Start()
	if started then
		return
	end
	if not QaDiagMath.Enabled(RunService:IsStudio(), Workspace:GetAttribute(QaPlaces.BuildAttribute) == true, game.GameId, QaPlaces.ProductionUniverseId) then
		return
	end
	started = true

	local samples: { number } = {}
	local errors = 0
	local uiErrors = 0
	local kept: { string } = {}
	local windowStart = os.clock()

	RunService.RenderStepped:Connect(function(dt: number)
		if #samples < Data.Client.MaxSamples then
			table.insert(samples, dt * 1000)
		end
	end)

	ScriptContext.Error:Connect(function(message: string, trace: string)
		errors += 1
		if string.find(trace, "UI", 1, true) or string.find(trace, "Screen", 1, true) or string.find(trace, "Panel", 1, true) then
			uiErrors += 1
		end
		if #kept < Data.Client.MaxErrorsKept then
			table.insert(kept, message)
		end
	end)

	task.spawn(function()
		local remote = Net.event(Data.RemoteName)
		while true do
			task.wait(Data.Client.ReportSeconds)
			local now = os.clock()
			local seconds = now - windowStart
			local stats = QaDiagMath.FrameStats(samples, Data.Client.LongFrameMs, seconds)
			remote:FireServer({
				frames = stats.frames, p50 = stats.p50, p95 = stats.p95, worst = stats.worst, long = stats.long,
				seconds = seconds, memMb = memoryMb(), errors = errors, uiErrors = uiErrors,
				firstError = string.sub(kept[1] or "", 1, Data.Client.MaxErrorText),
			})
			samples = {}
			errors = 0
			uiErrors = 0
			kept = {}
			windowStart = now
		end
	end)
end

return QaDiagnostics
