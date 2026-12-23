--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local CatchCue = require(Shared.CatchCue)

describe("CatchCue", function()
	it("picks the instruction by input", function()
		expect(CatchCue.InstructionKey("Gamepad")).toEqual("CATCH_FIELD_PAD")
		expect(CatchCue.InstructionKey("Keyboard")).toEqual("CATCH_FIELD_KEY")
		expect(CatchCue.InstructionKey("Touch")).toEqual("CATCH_FIELD_TAP")
	end)
	it("maps the verdict to a cue", function()
		expect(CatchCue.CueFor("Perfect")).toEqual("perfect")
		expect(CatchCue.CueFor("Good")).toEqual("good")
		expect(CatchCue.CueFor("Miss")).toEqual("miss")
		expect(CatchCue.CueFor(nil)).toEqual("miss")
	end)
	it("counts hatch lines", function()
		expect(CatchCue.StripeCount(0.2, 0.05, 24)).toEqual(4)
		expect(CatchCue.StripeCount(0, 0.05, 24)).toEqual(0)
		expect(CatchCue.StripeCount(5, 0.05, 24)).toEqual(24)
	end)
end)

return true
