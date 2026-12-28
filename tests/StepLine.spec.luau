--!strict
-- Shared.StepLine: the plate counts down the catches that are left (it said "Catch 3 more aliens" after a catch, 2026-12-28).
local Shared = game:GetService("ReplicatedStorage").Shared
local StepLine = require(Shared.StepLine)
local Tutorial = require(Shared.data.Tutorial)
local Strings = require(Shared.strings.en) :: any

describe("StepLine", function()
	it("a catch-count step says how many are left", function()
		for _, step in ipairs(Tutorial.Steps) do
			if step.trigger.kind == "catchCount" then
				expect(StepLine.Text(step, 0, Strings)).toEqual("Catch 3 more aliens.")
				expect(StepLine.Text(step, 1, Strings)).toEqual("Catch 2 more aliens.")
				expect(StepLine.Text(step, 2, Strings)).toEqual("Catch 1 more alien.")
				expect(StepLine.Text(step, 3, Strings)).toEqual("Catch 1 more alien.")
			end
		end
	end)
	it("every other step keeps its own line", function()
		for _, step in ipairs(Tutorial.Steps) do
			if step.trigger.kind ~= "catchCount" then
				expect(StepLine.Text(step, 1, Strings)).toEqual(Strings[step.line19 :: string])
			end
		end
	end)
end)

return true
