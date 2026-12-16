--!strict
-- The colour of a glowing block (Shared/NeonTone, data/NeonLook).
local Shared = game:GetService("ReplicatedStorage").Shared
local NeonTone = require(Shared.NeonTone)

describe("NeonTone.Hsv", function()
	it("deepens and dims a coloured light and keeps its hue", function()
		local h, s, v = NeonTone.Hsv(0.52, 0.61, 0.96) -- 5FE3F5, the crystals' cyan
		expect(h).toEqual(0.52)
		expect(s > 0.61 and s <= 1).toEqual(true)
		expect(v < 0.96).toEqual(true)
	end)
	it("turns a pale lamp toward amber", function()
		local h = NeonTone.Hsv(0.112, 0.46, 1) -- FFD98A
		expect(h < 0.112).toEqual(true)
	end)
	it("only dims white", function()
		local _, s, v = NeonTone.Hsv(0, 0, 1)
		expect(s).toEqual(0)
		expect(v < 1 and v > 0.5).toEqual(true)
	end)
end)

return {}
