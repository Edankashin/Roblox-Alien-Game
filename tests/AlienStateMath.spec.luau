--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.AlienStateMath)
local Data = require(Shared.data.AlienStates)
local Species = require(Shared.data.Species)

local function has(list: { string }, name: string): number
	local n = 0
	for _, v in ipairs(list) do
		if v == name then
			n += 1
		end
	end
	return n
end

describe("AlienStateMath machine", function()
	it("starts in Idle", function()
		local m = Math.New("quadruped")
		local s, t = m.Current(5)
		expect(s).toEqual("Idle")
		expect(t >= 0 and t <= 1).toEqual(true)
	end)
	it("takes an equal or higher priority and refuses a lower one", function()
		local m = Math.New("biped")
		expect(m.Request("Work", 0)).toEqual(true)
		expect(m.Request("Move", 0.1)).toEqual(false)
		expect(m.Request("Idle", 0.1)).toEqual(false)
		expect(m.Request("Work", 0.2)).toEqual(true)
		expect(m.Request("Capture", 0.3)).toEqual(true)
		expect((m.Current(0.3))).toEqual("Capture")
		expect(m.Request("Celebrate", 0.4)).toEqual(false)
	end)
	it("refuses an unknown state", function()
		expect(Math.New("flyer").Request("Dance", 0)).toEqual(false)
	end)
	it("a one-shot returns to the loop it interrupted", function()
		local m = Math.New("hopper")
		m.Request("Work", 0)
		m.Request("Celebrate", 1)
		expect((m.Current(1.5))).toEqual("Celebrate")
		local s = m.Current(1 + Data.States.Celebrate.seconds + 0.01)
		expect(s).toEqual("Work")
	end)
	it("a one-shot over Idle returns to Idle, Capture returns to Idle", function()
		local m = Math.New("hopper")
		m.Request("Celebrate", 0)
		expect((m.Current(10))).toEqual("Idle")
		m.Request("Work", 10)
		m.Request("Capture", 10)
		expect((m.Current(20))).toEqual("Idle")
	end)
	it("a lower state is allowed once a one-shot has ended", function()
		local m = Math.New("hopper")
		m.Request("Capture", 0)
		expect(m.Request("Move", 5)).toEqual(true)
		expect((m.Current(5))).toEqual("Move")
	end)
	it("Cancel always goes back to Idle", function()
		local m = Math.New("crawler")
		m.Request("Capture", 0)
		m.Cancel(0.1)
		expect((m.Current(0.1))).toEqual("Idle")
		m.Request("Work", 1)
		m.Cancel(2)
		expect((m.Current(2))).toEqual("Idle")
		expect(m.Request("Rest", 2)).toEqual(true)
	end)
	it("a loop's t01 wraps and a one-shot's reaches the end", function()
		local m = Math.New("flyer")
		m.Request("Work", 0)
		local _, t = m.Current(Data.States.Work.seconds * 1.25)
		expect(math.abs(t - 0.25) < 1e-6).toEqual(true)
		m.Request("Capture", 10)
		local _, t2 = m.Current(10 + Data.States.Capture.seconds * 0.5)
		expect(math.abs(t2 - 0.5) < 1e-6).toEqual(true)
	end)
end)

describe("AlienStateMath markers", function()
	it("fires a loop's markers once per cycle", function()
		local m = Math.New("quadruped")
		m.Request("Move", 0)
		local total = 0
		local now = 0
		for _ = 1, 100 do
			now += 0.05
			total += has(m.Markers(now), "Footstep")
		end
		-- 5 seconds of a 1 second cycle with two footsteps, the first at 0
		expect(total).toEqual(10)
		expect(#m.Markers(now)).toEqual(0)
	end)
	it("a one-shot's markers fire once and CaptureEnd closes it", function()
		local m = Math.New("quadruped")
		m.Request("Capture", 0)
		local got: { string } = {}
		for i = 1, 40 do
			for _, name in ipairs(m.Markers(i * 0.05)) do
				table.insert(got, name)
			end
		end
		expect(has(got, "CapturePeak")).toEqual(1)
		expect(has(got, "CaptureEnd")).toEqual(1)
	end)
	it("markers of a one-shot that ended between calls are not lost", function()
		local m = Math.New("quadruped")
		m.Request("Celebrate", 0)
		local got = m.Markers(100)
		expect(has(got, "Signature")).toEqual(1)
	end)
	it("a long gap does not flood", function()
		local m = Math.New("quadruped")
		m.Request("Work", 0)
		expect(#m.Markers(10000) <= 8).toEqual(true)
	end)
end)

describe("AlienStateMath overlay", function()
	it("is zero at both ends of every state for every family", function()
		for _, family in ipairs(Data.Families) do
			for _, state in ipairs(Data.Order) do
				for _, t in ipairs({ 0, 1 }) do
					local o = Math.Overlay(state, t, family)
					expect(math.abs(o.dy) < 1e-6 and math.abs(o.squash) < 1e-6 and math.abs(o.pitch) < 1e-6).toEqual(true)
					expect(math.abs(o.roll) < 1e-6 and math.abs(o.yaw) < 1e-6).toEqual(true)
				end
			end
		end
	end)
	it("Idle never moves and an unknown family is still", function()
		expect(Math.Overlay("Idle", 0.3, "biped").dy).toEqual(0)
		expect(Math.Overlay("Celebrate", 0.3, "nothing").dy).toEqual(0)
	end)
	it("families differ in their Move", function()
		expect(Math.Overlay("Move", 0.25, "hopper").dy > Math.Overlay("Move", 0.25, "crawler").dy).toEqual(true)
	end)
	it("a hop never goes below the ground", function()
		for i = 0, 20 do
			expect(Math.Overlay("Celebrate", i / 20, "hopper").dy >= 0).toEqual(true)
		end
	end)
end)

describe("data/AlienStates", function()
	it("every live species has a known family", function()
		local known: { [string]: boolean } = {}
		for _, f in ipairs(Data.Families) do
			known[f] = true
		end
		for _, def in ipairs(Species.List) do
			local f = Data.Family[def.id]
			expect(f ~= nil and known[f] == true).toEqual(true)
		end
	end)
	it("every family has every state, with whole cycles", function()
		for _, family in ipairs(Data.Families) do
			for _, state in ipairs(Data.Order) do
				local row = Data.Overlay[family][state]
				expect(row ~= nil).toEqual(true)
				expect(row.cycles >= 1 and row.cycles == math.floor(row.cycles)).toEqual(true)
			end
		end
	end)
	it("every return state exists and markers sit inside the cycle", function()
		for _, name in ipairs(Data.Order) do
			local row = Data.States[name]
			expect(row.returns == Data.ResumeToken or Data.States[row.returns] ~= nil).toEqual(true)
			for _, marker in ipairs(row.markers) do
				expect(marker.at >= 0 and marker.at <= 1).toEqual(true)
				if row.loop then
					expect(marker.at < 1).toEqual(true)
				end
			end
		end
	end)
end)
return true
