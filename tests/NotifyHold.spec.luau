--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local NotifyHold = require(Shared.NotifyHold)

describe("NotifyHold", function()
	it("shows now when nothing is open", function()
		expect(NotifyHold.Decide(false, false)).toEqual("show")
	end)
	it("holds while a panel is open", function()
		expect(NotifyHold.Decide(true, false)).toEqual("hold")
	end)
	it("lets a failure or pickup through while blocked", function()
		expect(NotifyHold.Decide(true, true)).toEqual("show")
	end)
	it("releases in arrival order", function()
		local q: { NotifyHold.Held } = {}
		NotifyHold.Push(q, { at = 1 }, 3)
		NotifyHold.Push(q, { at = 2 }, 3)
		local out = NotifyHold.Release(q, 5, 20)
		expect(#out).toEqual(2)
		expect(out[1].at).toEqual(1)
		expect(out[2].at).toEqual(2)
	end)
	it("drops expired entries", function()
		local out = NotifyHold.Release({ { at = 0 }, { at = 30 } }, 40, 20)
		expect(#out).toEqual(1)
		expect(out[1].at).toEqual(30)
	end)
	it("keeps the newest when over the cap", function()
		local q: { NotifyHold.Held } = {}
		for i = 1, 5 do
			NotifyHold.Push(q, { at = i }, 3)
		end
		expect(#q).toEqual(3)
		expect(q[1].at).toEqual(3)
		expect(q[3].at).toEqual(5)
	end)
end)

return true
