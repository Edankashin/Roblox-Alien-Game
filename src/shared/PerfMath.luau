--!strict
-- ReplicatedStorage.Shared.PerfMath: the percentile maths behind the Studio /perf command (headless-tested).

local PerfMath = {}

export type Summary = { count: number, p50: number, p95: number, p99: number, over: number, max: number }

-- Nearest-rank percentile (p in 0..100) of an unsorted list of numbers; 0 for an empty list.
function PerfMath.Percentile(samples: { number }, p: number): number
	local n = #samples
	if n == 0 then
		return 0
	end
	local sorted = table.clone(samples)
	table.sort(sorted)
	local rank = math.clamp(math.ceil(p / 100 * n), 1, n)
	return sorted[rank]
end

-- Frame times in milliseconds: the count, p50, p95, p99, the worst, and how many are over `slowMs`.
function PerfMath.Summary(ms: { number }, slowMs: number): Summary
	local over = 0
	local worst = 0
	for _, v in ipairs(ms) do
		if v > slowMs then
			over += 1
		end
		if v > worst then
			worst = v
		end
	end
	return {
		count = #ms,
		p50 = PerfMath.Percentile(ms, 50),
		p95 = PerfMath.Percentile(ms, 95),
		p99 = PerfMath.Percentile(ms, 99),
		over = over,
		max = worst,
	}
end

-- The seconds a /perf command asks for: the first number in `text` (or `default`), whole-clamped to 1..cap.
function PerfMath.Seconds(text: string, default: number, cap: number): number
	local word = string.match(text, "^%s*/?%a+%s+(%d+%.?%d*)")
	local n = if word then tonumber(word) else nil
	return math.clamp(n or default, 1, cap)
end

return PerfMath
