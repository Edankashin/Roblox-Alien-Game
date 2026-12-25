--!strict
-- ReplicatedStorage.Shared.data.QaDiagnostics: every number and name for the QA-only diagnostics (Round 17, priority 6).
-- The whole feature is inert unless this is Studio or a QA build (Workspace attribute QaBuild, data/QaPlaces).
return {
	RemoteName = "QaDiagReport", -- the one client -> server remote (a small frame / error summary, rate limited)
	CatchInputRemote = "QaCatchInput", -- Round 18: client -> server, one line per catch input event (prompt eligible, press accepted or ignored); log only
	CatchInputRate = 8, -- Net.allow limit per second for it
	LogPrefix = "[QA]", -- every line starts with this: filter the server log on it
	Client = {
		ReportSeconds = 60, -- the client sends one summary per this many seconds
		LongFrameMs = 50, -- a frame over this many milliseconds is a long frame (a visible hitch)
		MaxSamples = 20000, -- frame samples kept per window (a 240 Hz client over 60 s is 14400)
		MaxErrorText = 120, -- characters of the first error message kept per window
		MaxErrorsKept = 3, -- distinct error messages kept per window
	},
	Server = {
		ReportSeconds = 60, -- the server's own Heartbeat summary line, per this many seconds
		MaxSamples = 6000,
		LongFrameMs = 100, -- a server frame over this is long (the server is meant to run at 60 Hz)
		MaxLinesPerMinute = 40, -- event lines per player per minute (the summary lines are always printed)
		MaxLabelChars = 24, -- a tier / outcome / milestone / world label is cut to this
		MaxLabelsPerSession = 40, -- distinct labels per counter map per player
		MinReportGapSeconds = 20, -- reports closer together than this are dropped
		RatePerSecond = 1, -- Net.allow limit for the remote
	},
	Limits = { -- what the server accepts from a client report (anything else is clamped; nothing here is used for game logic)
		MaxFrames = 100000,
		MaxMs = 5000,
		MaxSeconds = 600,
		MaxCount = 100000,
		MaxMemMb = 16384,
	},
	SlowSaveSeconds = 5, -- a save slower than this is flagged slow in the log
	SlowLoadSeconds = 10,
	Phases = { Start = "start", Arrive = "arrive", Fail = "fail" }, -- OnTravel phases
}
