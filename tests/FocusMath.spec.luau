--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local FocusMath = require(Shared.FocusMath)

local PREFER = { "Pay", "Add" }

describe("FocusMath.Pick", function()
	it("takes the first Pay or Add in reading order", function()
		local items: { FocusMath.Candidate } = {
			{ name = "Close", x = 500, y = 10 },
			{ name = "Add", x = 300, y = 100 },
			{ name = "Pay", x = 100, y = 100 },
			{ name = "StarChart", x = 10, y = 250 },
		}
		expect(FocusMath.Pick(items, PREFER, "Close", 12)).toEqual(3)
	end)
	it("a higher row wins over a further-left lower one", function()
		local items: { FocusMath.Candidate } = { { name = "Add", x = 10, y = 200 }, { name = "Pay", x = 400, y = 50 } }
		expect(FocusMath.Pick(items, PREFER, "Close", 12)).toEqual(2)
	end)
	it("falls back to Close, then to the first control", function()
		local withClose: { FocusMath.Candidate } = { { name = "StarChart", x = 10, y = 250 }, { name = "Close", x = 500, y = 10 } }
		expect(FocusMath.Pick(withClose, PREFER, "Close", 12)).toEqual(2)
		local plain: { FocusMath.Candidate } = { { name = "B", x = 50, y = 50 }, { name = "A", x = 10, y = 50 } }
		expect(FocusMath.Pick(plain, PREFER, "Close", 12)).toEqual(2)
		expect(FocusMath.Pick({}, PREFER, "Close", 12)).toEqual(nil)
	end)
end)

describe("FocusMath stack", function()
	it("gives back what a panel replaced, and nothing for an unknown panel", function()
		local stack: FocusMath.Stack<string> = {}
		FocusMath.Push(stack, "Ship", "hudButton")
		local found, saved = FocusMath.Pop(stack, "Ship")
		expect(found).toEqual(true)
		expect(saved).toEqual("hudButton")
		local again = FocusMath.Pop(stack, "Ship")
		expect(again).toEqual(false)
	end)
	it("a nested open restores in reverse", function()
		local stack: FocusMath.Stack<string> = {}
		FocusMath.Push(stack, "Ship", "a")
		FocusMath.Push(stack, "StarChart", "b")
		local _, first = FocusMath.Pop(stack, "StarChart")
		local _, second = FocusMath.Pop(stack, "Ship")
		expect(first).toEqual("b")
		expect(second).toEqual("a")
	end)
	it("keeps a nil save as found", function()
		local stack: FocusMath.Stack<string> = {}
		FocusMath.Push(stack, "Ship", nil)
		local found, saved = FocusMath.Pop(stack, "Ship")
		expect(found).toEqual(true)
		expect(saved).toEqual(nil)
	end)
end)

describe("FocusMath.Changes", function()
	it("closes before opens, so a replacing panel restores first", function()
		local out = FocusMath.Changes({ Ship = true }, { StarChart = true }, { "Ship", "StarChart" })
		expect(#out).toEqual(2)
		expect(out[1].name).toEqual("Ship")
		expect(out[1].opened).toEqual(false)
		expect(out[2].name).toEqual("StarChart")
		expect(out[2].opened).toEqual(true)
	end)
	it("no change, no entries", function()
		expect(#FocusMath.Changes({ Ship = true }, { Ship = true }, { "Ship" })).toEqual(0)
	end)
end)

return true
