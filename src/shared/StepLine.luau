--!strict
-- ReplicatedStorage.Shared.StepLine: the objective plate's instruction for a tutorial step (data/Tutorial `line19`). A step that counts catches says
-- how many are left; every other step has one fixed line. Pure, so tests/StepLine.spec.luau covers it.
local Tutorial = require(script.Parent.data.Tutorial)

local StepLine = {}

function StepLine.Text(step: Tutorial.Step, counter: number, strings: { [string]: string }): string
	local count = step.trigger.count
	if step.trigger.kind == "catchCount" and count ~= nil then
		local left = math.max(1, count - math.max(0, counter))
		return if left == 1 then strings.TUT_CATCH_ONE_MORE else strings.TUT_CATCH_MORE:format(left)
	end
	return strings[step.line19 or step.hint]
end

return StepLine
