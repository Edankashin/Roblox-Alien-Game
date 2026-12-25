--!strict
-- ServerScriptService.Server.Services.QaDiagnostics: diagnostics for the private QA alpha (Round 17, priority 6). Inert unless this is
-- Studio or a QA build (Workspace attribute QaBuild, not the production universe): then every hook below is a no-op, no remote is
-- made and nothing connects. Output is print lines starting "[QA]" (server log / Developer Console F9) plus a per-player session summary
-- printed when the player leaves and on BindToClose. Nothing leaves the server: no HttpService, no DataStore, no AnalyticsService call
-- (the events that already fire - Catch, CatchMiss, Flee, Milestone, SaveFailed, Launch, Fly - stay in Services/Analytics and are not
-- duplicated). Hooks are called from the owning services (see docs/production/QA_DIAGNOSTICS.md); the client half is src/client/QaDiagnostics.
-- Requires only shared code, so nothing requires it back. The service loader starts it by name (it is not in the ORDER list).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)
local Place = require(Shared.Place)
local QaPlaces = require(Shared.data.QaPlaces)
local Data = require(Shared.data.QaDiagnostics)
local QaDiagMath = require(Shared.QaDiagMath)

local QaDiagnostics = {}

type Session = {
	name: string,
	joinedAt: number, -- os.clock()
	viaTeleport: boolean,
	lastReportAt: number,
	lineWindow: number, -- os.clock() start of the current log-line window
	lineCount: number,
	perf: QaDiagMath.Agg,
	saves: number, saveFails: number, saveMax: number, saveSlow: number, saveTotal: number,
	loadOk: boolean?, loadAttempts: number, loadSeconds: number,
	travel: { [string]: number }, travelOpen: string, -- phase counts; "from>to" of a travel started and not yet arrived/failed
	teleportFails: number,
	catchTiers: { [string]: number }, catchResults: { [string]: number }, catchAttempts: number, catchWins: number,
	milestones: { [string]: number },
	reportsDropped: number,
}

local enabled = QaDiagMath.Enabled(
	RunService:IsStudio(),
	Workspace:GetAttribute(QaPlaces.BuildAttribute) == true,
	game.GameId,
	QaPlaces.ProductionUniverseId
)
local sessions: { [number]: Session } = {}
local started = false

local function elapsed(s: Session): number
	return os.clock() - s.joinedAt
end

-- One [QA] line for a player; event lines are capped per minute so a loop cannot flood the log. Summary lines pass `force`.
local function log(player: Player, event: string, detail: string, force: boolean?)
	local s = sessions[player.UserId]
	if not s then
		return
	end
	local now = os.clock()
	if not force then
		if now - s.lineWindow >= 60 then
			s.lineWindow = now
			s.lineCount = 0
		end
		if s.lineCount >= Data.Server.MaxLinesPerMinute then
			return
		end
		s.lineCount += 1
	end
	print(("%s %s t=%ds user=%s(%d) world=%d %s"):format(Data.LogPrefix, event, math.floor(elapsed(s)), s.name, player.UserId, Place.WorldId(), detail))
end

local function label(v: any): string
	return QaDiagMath.Label(v, Data.Server.MaxLabelChars)
end

local function newSession(player: Player): Session
	local now = os.clock()
	local viaTeleport = false
	local ok, joinData = pcall(function()
		return player:GetJoinData()
	end)
	if ok and type(joinData) == "table" and type(joinData.SourcePlaceId) == "number" and joinData.SourcePlaceId ~= 0 then
		viaTeleport = true
	end
	return {
		name = player.Name, joinedAt = now, viaTeleport = viaTeleport, lastReportAt = 0, lineWindow = now, lineCount = 0,
		perf = QaDiagMath.NewAgg(),
		saves = 0, saveFails = 0, saveMax = 0, saveSlow = 0, saveTotal = 0,
		loadOk = nil, loadAttempts = 0, loadSeconds = 0,
		travel = {}, travelOpen = "", teleportFails = 0,
		catchTiers = {}, catchResults = {}, catchAttempts = 0, catchWins = 0,
		milestones = {}, reportsDropped = 0,
	}
end

-- Hooks (all no-ops when disabled or the player has no session) --------------------

-- A save finished (PlayerData): ok, how long it took in seconds.
function QaDiagnostics.OnSave(player: Player, ok: boolean, seconds: number)
	local s = if enabled then sessions[player.UserId] else nil
	if not s then
		return
	end
	local secs = QaDiagMath.Num(seconds, 3600, false)
	s.saves += 1
	s.saveTotal += secs
	s.saveMax = math.max(s.saveMax, secs)
	local slow = secs > Data.SlowSaveSeconds
	if slow then
		s.saveSlow += 1
	end
	if not ok then
		s.saveFails += 1
	end
	if not ok or slow then
		log(player, "save", ("ok=%s seconds=%.2f%s"):format(tostring(ok), secs, if slow then " SLOW" else ""))
	end
end

-- The profile finished loading (PlayerData): ok, attempts used, seconds taken. This is the rejoin check: a player who left and came back
-- shows a second `join` + `load` line in the same log.
function QaDiagnostics.OnLoad(player: Player, ok: boolean, attempts: number, seconds: number)
	local s = if enabled then sessions[player.UserId] else nil
	if not s then
		return
	end
	s.loadOk = ok
	s.loadAttempts = QaDiagMath.Num(attempts, 1000, true)
	s.loadSeconds = QaDiagMath.Num(seconds, 3600, false)
	local slow = s.loadSeconds > Data.SlowLoadSeconds
	log(player, "load", ("ok=%s attempts=%d seconds=%.2f%s"):format(tostring(ok), s.loadAttempts, s.loadSeconds, if slow then " SLOW" else ""), true)
end

-- Cross-world travel (Launch / Traversal): phase is Data.Phases.Start, Arrive or Fail. A player who leaves with a travel still open
-- is logged as "left during travel".
function QaDiagnostics.OnTravel(player: Player, fromWorld: number, toWorld: number, phase: string)
	local s = if enabled then sessions[player.UserId] else nil
	if not s then
		return
	end
	local p = label(phase)
	QaDiagMath.Bump(s.travel, p, Data.Server.MaxLabelsPerSession)
	local route = ("%s>%s"):format(label(fromWorld), label(toWorld))
	s.travelOpen = if p == Data.Phases.Start then route else ""
	log(player, "travel", ("phase=%s route=%s"):format(p, route), true)
end

-- A catch minigame started (Catching): the species tier as a label.
function QaDiagnostics.OnCatchAttempt(player: Player, tier: any)
	local s = if enabled then sessions[player.UserId] else nil
	if not s then
		return
	end
	local t = label(tier)
	s.catchAttempts += 1
	QaDiagMath.Bump(s.catchTiers, t, Data.Server.MaxLabelsPerSession)
	log(player, "catch_attempt", ("tier=%s attempts=%d"):format(t, s.catchAttempts))
end

-- A catch ended (Catching / Economy): outcome "caught", "missed" or "fled" (any short label).
function QaDiagnostics.OnCatchResult(player: Player, outcome: string)
	local s = if enabled then sessions[player.UserId] else nil
	if not s then
		return
	end
	local o = label(outcome)
	QaDiagMath.Bump(s.catchResults, o, Data.Server.MaxLabelsPerSession)
	if o == "caught" then
		s.catchWins += 1
	end
	log(player, "catch_result", ("outcome=%s wins=%d/%d"):format(o, s.catchWins, s.catchAttempts))
end

-- Round 18 (the owner's catch report, O17-O19): one `[QA] catch_input` line per catch input event: the server's own (start, cancel, result,
-- locked) and the client's (prompt_eligible, press_accepted, press_ignored) relayed by onCatchInput. Detail is cleaned; log only.
function QaDiagnostics.OnCatchInput(player: Player, event: string, detail: string?)
	if not enabled or not sessions[player.UserId] then
		return
	end
	log(player, "catch_input", ("event=%s %s"):format(label(event), QaDiagMath.Label(detail or "", Data.Client.MaxErrorText)))
end

-- A player progression milestone (a SessionFunnel step or any named step): counted per name and logged with the time into the session.
function QaDiagnostics.OnMilestone(player: Player, name: string)
	local s = if enabled then sessions[player.UserId] else nil
	if not s then
		return
	end
	local m = label(name)
	QaDiagMath.Bump(s.milestones, m, Data.Server.MaxLabelsPerSession)
	log(player, "milestone", ("name=%s"):format(m))
end

-- Session summary -------------------------------------------------------------

local function printSummary(player: Player, reason: string)
	local s = sessions[player.UserId]
	if not s then
		return
	end
	local avgSave = if s.saves > 0 then s.saveTotal / s.saves else 0
	local travelNote = if s.travelOpen ~= "" then (" LEFT-DURING-TRAVEL=" .. s.travelOpen) else ""
	log(player, "summary", ("reason=%s seconds=%d viaTeleport=%s"):format(reason, math.floor(elapsed(s)), tostring(s.viaTeleport)), true)
	log(player, "summary", ("load ok=%s attempts=%d seconds=%.2f"):format(tostring(s.loadOk), s.loadAttempts, s.loadSeconds), true)
	log(player, "summary", ("saves=%d failed=%d slow=%d avg=%.2fs max=%.2fs"):format(s.saves, s.saveFails, s.saveSlow, avgSave, s.saveMax), true)
	log(player, "summary", ("travel %s teleportFails=%d%s"):format(QaDiagMath.CountsLine(s.travel), s.teleportFails, travelNote), true)
	log(player, "summary", ("catch attempts=%d caught=%d rate=%s tiers[%s] results[%s]"):format(s.catchAttempts, s.catchWins, QaDiagMath.Percent(s.catchWins, s.catchAttempts), QaDiagMath.CountsLine(s.catchTiers), QaDiagMath.CountsLine(s.catchResults)), true)
	log(player, "summary", ("milestones[%s]"):format(QaDiagMath.CountsLine(s.milestones)), true)
	log(player, "summary", QaDiagMath.PerfLine(s.perf) .. (if s.reportsDropped > 0 then (" droppedReports=" .. s.reportsDropped) else ""), true)
end

local function onPlayerAdded(player: Player)
	if sessions[player.UserId] then
		return
	end
	local s = newSession(player)
	sessions[player.UserId] = s
	log(player, "join", ("viaTeleport=%s players=%d"):format(tostring(s.viaTeleport), #Players:GetPlayers()), true)
end

local function onPlayerRemoving(player: Player)
	printSummary(player, "left")
	sessions[player.UserId] = nil
end

-- The client's frame / error summary: one small table, rate limited, every number clamped. Used for the log only.
local function onReport(player: Player, raw: any)
	if not Net.allow(player, Data.RemoteName, Data.Server.RatePerSecond) then
		return
	end
	local s = sessions[player.UserId]
	if not s then
		return
	end
	local now = os.clock()
	if now - s.lastReportAt < Data.Server.MinReportGapSeconds then
		s.reportsDropped += 1
		return
	end
	local report = QaDiagMath.CleanReport(raw, Data.Limits, Data.Client.MaxErrorText)
	if not report then
		s.reportsDropped += 1
		return
	end
	s.lastReportAt = now
	QaDiagMath.Merge(s.perf, report)
	local perMin = report.long * 60 / report.seconds
	log(
		player,
		"perf",
		("frames=%d p50=%.1fms p95=%.1fms worst=%.0fms long=%d (%.1f/min) memMb=%.0f errors=%d uiErrors=%d%s"):format(
			report.frames, report.p50, report.p95, report.worst, report.long, perMin, report.memMb, report.errors, report.uiErrors,
			if report.firstError ~= "" then " firstError=" .. report.firstError else ""
		),
		true
	)
end

local function onCatchInput(player: Player, event: any, detail: any)
	if not Net.allow(player, Data.CatchInputRemote, Data.CatchInputRate) then
		return
	end
	if type(event) ~= "string" then
		return
	end
	QaDiagnostics.OnCatchInput(player, "client_" .. event, if type(detail) == "string" then detail else nil)
end

-- The server's own Heartbeat frame times, one line per Data.Server.ReportSeconds.
local function watchServerFrames()
	local samples: { number } = {}
	local windowStart = os.clock()
	RunService.Heartbeat:Connect(function(dt: number)
		if #samples < Data.Server.MaxSamples then
			table.insert(samples, dt * 1000)
		end
		local now = os.clock()
		if now - windowStart >= Data.Server.ReportSeconds then
			local stats = QaDiagMath.FrameStats(samples, Data.Server.LongFrameMs, now - windowStart)
			print(("%s server_perf players=%d frames=%d p50=%.1fms p95=%.1fms worst=%.0fms"):format(Data.LogPrefix, #Players:GetPlayers(), stats.frames, stats.p50, stats.p95, stats.worst))
			samples = {}
			windowStart = now
		end
	end)
end

function QaDiagnostics.Init()
	if not enabled then
		return
	end
	Net.event(Data.RemoteName).OnServerEvent:Connect(onReport)
	Net.event(Data.CatchInputRemote).OnServerEvent:Connect(onCatchInput)
end

function QaDiagnostics.Start()
	if not enabled or started then
		return
	end
	started = true
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in ipairs(Players:GetPlayers()) do
		onPlayerAdded(player)
	end
	-- A teleport that failed to start (the player stays here): counted and logged.
	TeleportService.TeleportInitFailed:Connect(function(player: Player, result: Enum.TeleportResult, message: string)
		local s = sessions[player.UserId]
		if s then
			s.teleportFails += 1
			log(player, "teleport_failed", ("result=%s message=%s"):format(result.Name, QaDiagMath.Label(message, Data.Client.MaxErrorText)), true)
		end
	end)
	-- Server shutdown: print every summary still open (PlayerRemoving then finds nothing to print twice).
	game:BindToClose(function()
		for _, player in ipairs(Players:GetPlayers()) do
			printSummary(player, "server_closing")
			sessions[player.UserId] = nil
		end
	end)
	watchServerFrames()
	print(("%s diagnostics on (Studio or QA build): filter the log on %s"):format(Data.LogPrefix, Data.LogPrefix))
end

return QaDiagnostics
