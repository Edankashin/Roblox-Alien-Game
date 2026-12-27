--!strict
-- data/ConsoleSkin.Pips (Round 19C): rarity that reads without colour. Every tier has a pip count that rises one rung a tier, and the pips
-- stay readable in the smallest places they are drawn at 568x320 (a pip's diameter is a share of its slot's width or the row's height).
local Shared = game:GetService("ReplicatedStorage").Shared
local Skin = require(Shared.data.ConsoleSkin)
local Tiers = require(Shared.data.Tiers)

local P = Skin.Pips

-- Where a pips row is drawn, as the row's width and height in px at 568x320 (the card's size by the fractions the screen gives the row)
-- and the share of the row the pip group takes. The card sizes come from each screen's layout (see the comment on each placement).
local placements = {
	{ name = "Aliens tile, word hidden", w = 82 * 0.94, h = 82 * 0.16, group = 1 }, -- a 3-column strip-mode tile of about 82 px
	{ name = "Codex tile", w = 78 * 0.74, h = 78 * 0.12, group = 1 },
	{ name = "Featured plinth", w = 120 * 0.5, h = 110 * 0.09, group = 1 },
	{ name = "Gallery tile", w = 90 * 0.7, h = 90 * 0.1, group = 1 },
	{ name = "Reveal card", w = 168 * 0.5, h = 210 * 0.06, group = 1 },
	{ name = "Release card row", w = 300 * 0.34, h = 262 * 0.085, group = 1 },
	{ name = "Discovery pill with word", w = 210 * 0.86 * 0.88, h = 122 * 0.15 * 0.76, group = P.GroupShare },
}

describe("Rarity pips", function()
	it("has one pip count per tier, rising one a rung and ending at the ladder's length", function()
		for index, tier in ipairs(Tiers.Order) do
			expect(P.ByTier[tier]).toEqual(index)
		end
		expect(P.Slots).toEqual(#Tiers.Order)
	end)
	it("draws a pip at least 4 px across in every place it stands at 568x320", function()
		for _, place in ipairs(placements) do
			local slotW = place.w * place.group / P.Slots
			local diameter = math.min(slotW, place.h) * P.PipShare
			expect(diameter >= 4).toEqual(true)
		end
	end)
	it("keeps a faint ghost of the unreached rungs visible but quieter than a filled pip", function()
		expect(P.EmptyTransparency > 0.5 and P.EmptyTransparency < 1).toEqual(true)
	end)
end)

return true
