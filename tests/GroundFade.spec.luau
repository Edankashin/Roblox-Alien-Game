--!strict
-- The ground's night tint fade (shared/GroundFade): spread over frames, never one frame's work, always landing on the goal.
local Shared = game:GetService("ReplicatedStorage").Shared
local GroundFade = require(Shared.GroundFade)
local LightingData = require(Shared.data.Lighting)
local Config = require(Shared.data.Config)

local rule = LightingData.GroundFade

local function run(count: number, fps: number): (number, number, { number })
	local alpha: { number } = {}
	local done, elapsed, most, frames = 0, 0, 0, 0
	while done < rule.Passes * count and frames < 100000 do
		frames += 1
		elapsed += 1 / fps
		local target = GroundFade.Target(done, elapsed, Config.LightingTweenSeconds, rule.Passes, count, rule.MaxPerFrame)
		most = math.max(most, target - done)
		for i = done + 1, target do
			local part, a = GroundFade.Write(i, rule.Passes, count)
			expect(a > (alpha[part] or 0)).toEqual(true)
			alpha[part] = a
		end
		done = target
	end
	return elapsed, most, alpha
end

describe("Ground night tint fade", function()
	it("never writes more than the frame's share, and every part ends exactly on the goal", function()
		for _, fps in ipairs({ 60, 30, 12 }) do
			local _, most, alpha = run(12550, fps)
			expect(most <= rule.MaxPerFrame).toEqual(true)
			expect(#alpha).toEqual(12550)
			for _, a in ipairs(alpha) do
				if a ~= 1 then
					error("a part stopped short of the goal")
				end
			end
		end
	end)
	it("keeps to the look's own fade time at 60 frames a second", function()
		local elapsed = run(12550, 60)
		expect(elapsed <= Config.LightingTweenSeconds + 0.1).toEqual(true)
	end)
	it("does nothing with no parts", function()
		expect(GroundFade.Target(0, 1, 2.5, rule.Passes, 0, rule.MaxPerFrame)).toEqual(0)
	end)
end)

return true
