--!strict
-- StarterPlayerScripts.Client.World.PerfProbe: the Studio /perf command's client half. The server's dev-only remote DevPerf names a number
-- of seconds; this samples RenderStepped frame times for that long and prints p50, p95, p99, the slow-frame count, the animated aliens and
-- the live ParticleEmitters. Read-only: it changes nothing. Studio only (the remote exists nowhere else).

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local PerfData = require(Shared:WaitForChild("data"):WaitForChild("Perf"))
local PerfMath = require(Shared:WaitForChild("PerfMath"))
local RigAnimator = require(script.Parent:WaitForChild("RigAnimator"))

local PerfProbe = {}

local started = false
local running = false

local function run(seconds: number)
	if running then
		return
	end
	running = true
	local samples: { number } = {}
	local conn = RunService.RenderStepped:Connect(function(dt: number)
		table.insert(samples, dt * 1000)
	end)
	task.wait(seconds)
	conn:Disconnect()
	local r = PerfMath.Summary(samples, PerfData.SlowFrameMs)
	local attached, active = RigAnimator.Counts()
	local emitters, enabled = 0, 0
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("ParticleEmitter") then
			emitters += 1
			if d.Enabled then
				enabled += 1
			end
		end
	end
	print(
		("[%s] perf %ds: %d frames, p50 %.1f ms, p95 %.1f ms, p99 %.1f ms, max %.1f ms, over %d ms: %d; aliens animated %d of %d attached; emitters %d (%d enabled)"):format(
			Config.WorkingTitle, seconds, r.count, r.p50, r.p95, r.p99, r.max, PerfData.SlowFrameMs, r.over, active, attached, emitters, enabled
		)
	)
	running = false
end

function PerfProbe.Start()
	-- Round 16: also in a private QA build (Workspace attribute QaBuild), so /perf can be read on a real phone (developer console, /console).
	-- The server only answers /perf for the developer ids there; a production place never starts the listener.
	if started or not (RunService:IsStudio() or game:GetService("Workspace"):GetAttribute("QaBuild") == true) then
		return
	end
	started = true
	task.spawn(function()
		Net.event("DevPerf").OnClientEvent:Connect(function(seconds: any)
			if type(seconds) == "number" then
				task.spawn(run, math.clamp(seconds, 1, PerfData.MaxSeconds))
			end
		end)
	end)
end

return PerfProbe
