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


describe("NotifyHold milestones", function()
	local milestones = NotifyHold.Compile({ "%s complete!", "Every station now has %d slots!" })
	local ambient = NotifyHold.Compile({ "%s is here! Friend Boost +%d%%", "%s" })
	it("builds a pattern only from templates with fixed words", function()
		expect(NotifyHold.Pattern("%s")).toEqual(nil)
		expect(#ambient).toEqual(1)
	end)
	it("classifies by template", function()
		expect(NotifyHold.Classify("Hull Frame complete!", milestones, ambient)).toEqual("milestone")
		expect(NotifyHold.Classify("Every station now has 4 slots!", milestones, ambient)).toEqual("milestone")
		expect(NotifyHold.Classify("Mia is here! Friend Boost +10%", milestones, ambient)).toEqual("ambient")
		expect(NotifyHold.Classify("Need more Scrap", milestones, ambient)).toEqual("response")
	end)
	it("lets a response, a pickup and an action toast through", function()
		expect(NotifyHold.PassThrough("response", false, false)).toEqual(true)
		expect(NotifyHold.PassThrough("ambient", true, false)).toEqual(true)
		expect(NotifyHold.PassThrough("ambient", false, true)).toEqual(true)
		expect(NotifyHold.PassThrough("milestone", false, false)).toEqual(false)
	end)
	it("never ages a milestone out, even after 26 s", function()
		local out = NotifyHold.Release({ { at = 0, milestone = true }, { at = 0 } }, 26, 20)
		expect(#out).toEqual(1)
		expect(out[1].milestone).toEqual(true)
	end)
	it("never evicts a milestone over the cap", function()
		local q: { NotifyHold.Held } = {}
		for i = 1, 5 do
			NotifyHold.Push(q, { at = i, milestone = true }, 3)
		end
		expect(#q).toEqual(5)
		NotifyHold.Push(q, { at = 6 }, 3)
		expect(#q).toEqual(5) -- the routine one is the one that goes
	end)
	it("evicts the oldest routine entry first", function()
		local q: { NotifyHold.Held } = {}
		NotifyHold.Push(q, { at = 1, milestone = true }, 2)
		NotifyHold.Push(q, { at = 2 }, 2)
		NotifyHold.Push(q, { at = 3 }, 2)
		expect(#q).toEqual(2)
		expect(q[1].at).toEqual(1)
		expect(q[2].at).toEqual(3)
	end)
	it("spots a repeated text", function()
		expect(NotifyHold.HasText({ { at = 1, item = { text = "A" } } }, "A")).toEqual(true)
		expect(NotifyHold.HasText({ { at = 1, item = { text = "A" } } }, "B")).toEqual(false)
	end)
	it("lists only string keys that exist", function()
		local Strings = require(Shared.strings.en)
		local Notify = require(Shared.data.Notify)
		for _, key in ipairs(Notify.Milestones) do
			expect(type((Strings :: any)[key])).toEqual("string")
		end
		for _, key in ipairs(Notify.Ambient) do
			expect(type((Strings :: any)[key])).toEqual("string")
		end
	end)
	it("matches the real module line", function()
		local Strings = require(Shared.strings.en)
		local Notify = require(Shared.data.Notify)
		local ms: { string } = {}
		for _, key in ipairs(Notify.Milestones) do
			table.insert(ms, (Strings :: any)[key])
		end
		local text = (Strings.TOAST_MODULE_DONE :: string):format("Hull Frame")
		expect(NotifyHold.Classify(text, NotifyHold.Compile(ms), {})).toEqual("milestone")
	end)
end)

return true
