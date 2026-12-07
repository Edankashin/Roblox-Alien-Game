--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.PerfMath)

describe("PerfMath", function()
	it("takes nearest-rank percentiles", function()
		local s = {}
		for i = 1, 100 do
			s[i] = i
		end
		expect(Math.Percentile(s, 50)).toEqual(50)
		expect(Math.Percentile(s, 95)).toEqual(95)
		expect(Math.Percentile(s, 99)).toEqual(99)
		expect(Math.Percentile({}, 50)).toEqual(0)
		expect(Math.Percentile({ 7 }, 99)).toEqual(7)
	end)
	it("summarises and counts slow frames", function()
		local r = Math.Summary({ 16, 17, 40, 16, 50 }, 33)
		expect(r.count).toEqual(5)
		expect(r.over).toEqual(2)
		expect(r.max).toEqual(50)
		expect(r.p50).toEqual(17)
	end)
	it("parses seconds with default and cap", function()
		expect(Math.Seconds("/perf", 10, 60)).toEqual(10)
		expect(Math.Seconds("/perf 5", 10, 60)).toEqual(5)
		expect(Math.Seconds("/perf 900", 10, 60)).toEqual(60)
		expect(Math.Seconds("/perf 0", 10, 60)).toEqual(1)
	end)
end)
return true
