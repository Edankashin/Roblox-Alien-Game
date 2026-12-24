--!strict
-- ReplicatedStorage.Shared.QaDiagMath: pure maths for the QA diagnostics (headless-tested): the on/off gate, frame statistics,
-- clamping of a client report, merging reports into a session total and formatting log lines. No Roblox services.

local PerfMath = require(script.Parent.PerfMath)

local QaDiagMath = {}

export type FrameStats = { frames: number, p50: number, p95: number, worst: number, long: number, longPerMin: number }
export type Report = {
	frames: number, p50: number, p95: number, worst: number, long: number, seconds: number,
	memMb: number, errors: number, uiErrors: number, firstError: string,
}
export type Limits = { MaxFrames: number, MaxMs: number, MaxSeconds: number, MaxCount: number, MaxMemMb: number }
export type Agg = {
	reports: number, frames: number, seconds: number, p50Weighted: number, p95Max: number, worst: number, long: number,
	memMax: number, errors: number, uiErrors: number, firstError: string,
}

-- Whether diagnostics run: Studio, or a QA build (the attribute set) that is not the production universe.
function QaDiagMath.Enabled(isStudio: boolean, qaAttribute: boolean, gameId: number, productionId: number): boolean
	return isStudio or (qaAttribute and gameId ~= productionId)
end

-- Frame statistics from frame times in milliseconds over `seconds` of play.
function QaDiagMath.FrameStats(ms: { number }, longMs: number, seconds: number): FrameStats
	local s = PerfMath.Summary(ms, longMs)
	local perMin = if seconds > 0 then s.over * 60 / seconds else 0
	return { frames = s.count, p50 = s.p50, p95 = s.p95, worst = s.max, long = s.over, longPerMin = perMin }
end

-- A number clamped to 0..hi; anything that is not a finite number is 0. Whole numbers only when `whole`.
function QaDiagMath.Num(v: any, hi: number, whole: boolean): number
	if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then
		return 0
	end
	local n = math.clamp(v, 0, hi)
	return if whole then math.floor(n) else n
end

-- A short printable label: non-string -> "?", control characters and spaces become "_", cut to `maxChars`.
function QaDiagMath.Label(v: any, maxChars: number): string
	if type(v) ~= "string" then
		return "?"
	end
	local cleaned = string.gsub(string.sub(v, 1, maxChars), "[%c%s=]", "_")
	return if cleaned == "" then "?" else cleaned
end

-- A client report made safe: every field clamped, text cut and made printable; nil when it is not a table or has no frames.
function QaDiagMath.CleanReport(raw: any, limits: Limits, maxText: number): Report?
	if type(raw) ~= "table" then
		return nil
	end
	local t = raw :: { [string]: any }
	local report: Report = {
		frames = QaDiagMath.Num(t.frames, limits.MaxFrames, true),
		p50 = QaDiagMath.Num(t.p50, limits.MaxMs, false),
		p95 = QaDiagMath.Num(t.p95, limits.MaxMs, false),
		worst = QaDiagMath.Num(t.worst, limits.MaxMs, false),
		long = QaDiagMath.Num(t.long, limits.MaxFrames, true),
		seconds = QaDiagMath.Num(t.seconds, limits.MaxSeconds, false),
		memMb = QaDiagMath.Num(t.memMb, limits.MaxMemMb, false),
		errors = QaDiagMath.Num(t.errors, limits.MaxCount, true),
		uiErrors = QaDiagMath.Num(t.uiErrors, limits.MaxCount, true),
		firstError = if type(t.firstError) == "string" and t.firstError ~= "" then QaDiagMath.Label(t.firstError, maxText) else "",
	}
	if report.frames < 1 or report.seconds <= 0 then
		return nil
	end
	report.long = math.min(report.long, report.frames)
	return report
end

function QaDiagMath.NewAgg(): Agg
	return { reports = 0, frames = 0, seconds = 0, p50Weighted = 0, p95Max = 0, worst = 0, long = 0, memMax = 0, errors = 0, uiErrors = 0, firstError = "" }
end

-- Fold one (clean) report into the session total. p50 is frame-weighted; p95 is the worst window's p95.
function QaDiagMath.Merge(agg: Agg, r: Report)
	agg.reports += 1
	agg.frames += r.frames
	agg.seconds += r.seconds
	agg.p50Weighted += r.p50 * r.frames
	agg.p95Max = math.max(agg.p95Max, r.p95)
	agg.worst = math.max(agg.worst, r.worst)
	agg.long += r.long
	agg.memMax = math.max(agg.memMax, r.memMb)
	agg.errors += r.errors
	agg.uiErrors += r.uiErrors
	if agg.firstError == "" then
		agg.firstError = r.firstError
	end
end

-- Count a label in a map, refusing new labels past `maxLabels` (they count under "other").
function QaDiagMath.Bump(map: { [string]: number }, label: string, maxLabels: number)
	local key = label
	if map[key] == nil then
		local n = 0
		for _ in pairs(map) do
			n += 1
		end
		if n >= maxLabels then
			key = "other"
		end
	end
	map[key] = (map[key] or 0) + 1
end

-- "a=1 b=2" in name order; "-" for an empty map.
function QaDiagMath.CountsLine(map: { [string]: number }): string
	local names: { string } = {}
	for name in pairs(map) do
		table.insert(names, name)
	end
	table.sort(names)
	local parts: { string } = {}
	for _, name in ipairs(names) do
		table.insert(parts, ("%s=%d"):format(name, map[name]))
	end
	return if #parts == 0 then "-" else table.concat(parts, " ")
end

-- Percent of `part` in `whole`, whole number; "-" when there is no whole.
function QaDiagMath.Percent(part: number, whole: number): string
	if whole <= 0 then
		return "-"
	end
	return ("%d%%"):format(math.floor(part / whole * 100 + 0.5))
end

-- The perf part of a summary line from a session total; "perf=none" when no client report arrived.
function QaDiagMath.PerfLine(agg: Agg): string
	if agg.reports == 0 or agg.frames == 0 then
		return "perf=none"
	end
	local perMin = if agg.seconds > 0 then agg.long * 60 / agg.seconds else 0
	return ("perf reports=%d frames=%d p50=%.1fms p95max=%.1fms worst=%.0fms long=%d (%.1f/min) memMax=%.0fMB clientErrors=%d uiErrors=%d%s"):format(
		agg.reports, agg.frames, agg.p50Weighted / agg.frames, agg.p95Max, agg.worst, agg.long, perMin, agg.memMax, agg.errors, agg.uiErrors,
		if agg.firstError ~= "" then " firstError=" .. agg.firstError else ""
	)
end

return QaDiagMath
