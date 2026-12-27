--!strict
-- Shared.ConsoleStyleMath: light and dark grounds, colour matching and the plate corner share (Round 19B console skin).
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.ConsoleStyleMath)

describe("ConsoleStyleMath", function()
	it("calls the console cream light and the navy trough dark", function()
		expect(Math.IsLight(0.984, 0.933, 0.863, 0.6)).toEqual(true)
		expect(Math.IsLight(0.165, 0.184, 0.333, 0.6)).toEqual(false)
	end)
	it("measures colour distance as the largest channel gap", function()
		expect(Math.Distance(1, 0.5, 0, 1, 0.5, 0)).toEqual(0)
		expect(Math.Distance(1, 0.5, 0, 0.9, 0.5, 0.25)).toBeClose(0.25, 1e-9)
	end)
	it("keeps a plate corner between a small round and a full pill", function()
		expect(Math.CornerScale(1.5, 3, 12)).toBeClose(0.5, 1e-9)
		expect(Math.CornerScale(1.5, 19, 30)).toBeClose(1.5 / 19, 1e-9)
		expect(Math.CornerScale(1.5, 400, 400)).toBeClose(0.05, 1e-9)
		expect(Math.CornerScale(1.5, 0, 5)).toBeClose(0.25, 1e-9)
	end)
	it("decides the text colour from the ground", function()
		-- white on cream, gold on white, white on pale grey: plum
		expect(Math.Decide(1, 1, 1, 0.984, 0.933, 0.863, 0.62)).toEqual("plum")
		expect(Math.Decide(1, 0.78, 0.24, 1, 1, 1, 0.62)).toEqual("plum")
		expect(Math.Decide(1, 1, 1, 0.88, 0.88, 0.88, 0.62)).toEqual("plum")
		-- white on plum, navy or red; plum on cream: keep
		expect(Math.Decide(1, 1, 1, 0.23, 0.1, 0.29, 0.62)).toEqual("keep")
		expect(Math.Decide(1, 1, 1, 1, 0.3, 0.3, 0.62)).toEqual("keep")
		expect(Math.Decide(0.23, 0.1, 0.29, 0.984, 0.933, 0.863, 0.62)).toEqual("keep")
		-- a navy word on a plum plate lightens
		expect(Math.Decide(0.1, 0.12, 0.23, 0.23, 0.1, 0.29, 0.62)).toEqual("cream")
	end)
end)

return true
