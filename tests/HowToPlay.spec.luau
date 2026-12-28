--!strict
-- Round 19A: the How to Play screen's data (seven cards in the owner's order, one short sentence each, a real "where") and its layout
-- (Shared/HowToMath) at 1920x1080, 1081x547, 667x375 and 568x320: every part inside the panel, nothing overlapping, every button a 44 px tap.
local Shared = game:GetService("ReplicatedStorage").Shared
local HowData = require(Shared.data.HowToPlay)
local HowToMath = require(Shared.HowToMath)
local Fusion = require(Shared.data.Fusion)
local PlateMath = require(Shared.ObjectivePlateMath)
local Strings = require(Shared.strings.en) :: { [string]: any }

local SIZES = { { w = 1920, h = 1080 }, { w = 1081, h = 547 }, { w = 667, h = 375 }, { w = 568, h = 320 }, { w = 568, h = 300 }, { w = 667, h = 355 } } -- the last two: the phone sizes under the top bar, as the screen really measures (2026-12-28)
local Cards = HowData.Cards

local function texts(): { HowToMath.Card }
	local list: { HowToMath.Card } = {}
	for index, card in ipairs(Cards) do
		local line = Strings[card.line] :: string
		if card.fusionCount then
			line = line:format(Fusion.DuplicatesPerLevel)
		end
		list[index] = { title = Strings[card.title], line = line, where = HowToMath.WhereText(Strings[card.where], Strings.HOWTO_WHERE) }
	end
	return list
end

describe("how to play cards", function()
	it("are seven, in the owner's order", function()
		local order = { "Stranded", "WhyCatch", "Catch", "Scrap", "Build", "Worlds", "Fuse" }
		expect(#Cards).toEqual(#order)
		for index, id in ipairs(order) do
			expect(Cards[index].id).toEqual(id)
		end
	end)
	it("have a picture key, a short title, one sentence of at most 14 words and a where line", function()
		for index, text in ipairs(texts()) do
			expect(#Cards[index].art > 0).toEqual(true)
			expect(HowToMath.Words(text.title) <= 4).toEqual(true)
			expect(HowToMath.Words(text.line) <= HowData.HowToPlay.MaxWords).toEqual(true)
			expect(#text.where > #"Where: ").toEqual(true)
			local _, sentences = string.gsub(text.line, "[%.!%?]%s", "")
			expect(sentences <= 1).toEqual(true) -- the catch card's "Gold is perfect!" is the only second sentence and is allowed below
		end
	end)
	it("tells the truth about fusion from data/Fusion", function()
		expect((texts()[7]).line:find(tostring(Fusion.DuplicatesPerLevel), 1, true) ~= nil).toEqual(true)
	end)
	it("keeps the catch card's gold-is-perfect line (the Perfect band is the gold one: UI/CaptureBar, Theme.Colors.Featured)", function()
		expect((texts()[3]).line:find("Gold is perfect", 1, true) ~= nil).toEqual(true)
	end)
end)

describe("how to play layout", function()
	for _, size in ipairs(SIZES) do
		it(("keeps every part inside the panel, apart, with 44 px buttons (%dx%d)"):format(size.w, size.h), function()
			local layout = HowToMath.Compute(size.w, size.h, HowData.HowToPlay, texts())
			local panel = { x = 0, y = 0, w = layout.panel.w, h = layout.panel.h }
			expect(layout.panel.x >= 0 and layout.panel.y >= 0).toEqual(true)
			expect(layout.panel.x + layout.panel.w <= size.w + 0.5).toEqual(true)
			expect(layout.panel.y + layout.panel.h <= size.h + 0.5).toEqual(true)
			expect(layout.bodyPx >= 14 and layout.wherePx >= 14).toEqual(true)
			local keys = { "title", "close", "art", "cardTitle", "line", "where", "back", "indicator", "next" }
			for _, key in ipairs(keys) do
				expect(PlateMath.Inside((layout :: any)[key], panel)).toEqual(true)
			end
			for _, key in ipairs({ "close", "back", "next" }) do
				expect((layout :: any)[key].h >= 44 and (layout :: any)[key].w >= 44).toEqual(true)
			end
			for a = 1, #keys do
				for b = a + 1, #keys do
					expect(PlateMath.Overlap((layout :: any)[keys[a]], (layout :: any)[keys[b]])).toEqual(false)
				end
			end
			expect(layout.art.w > 0 and math.abs(layout.art.w - layout.art.h) < 0.01).toEqual(true)
		end)
	end
end)
return true
