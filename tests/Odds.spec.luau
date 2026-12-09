--!strict
-- The promises the data comments make about random rewards (CLAUDE.md: per-item odds summing to 100%, no dud outcome).
local Shared = game:GetService("ReplicatedStorage").Shared
local Spins = require(Shared.data.Spins)
local Peddler = require(Shared.data.Peddler)
local F = require(script.Parent.Fixtures)

describe("Odds", function()
	it("spin segments sum to 100, each with a chance, a unique id and a reward worth something", function()
		local total = F.zero
		local seen: { [string]: boolean } = {}
		for _, segment in ipairs(Spins.Segments) do
			expect(segment.odds > F.zero).toEqual(true)
			expect(seen[segment.id] == nil).toEqual(true)
			seen[segment.id] = true
			expect(type(segment.reward.kind)).toEqual("string")
			expect(segment.reward.amount > F.zero).toEqual(true)
			total += segment.odds
		end
		expect(total).toEqual(100)
	end)
	it("every Peddler offer can be drawn, is named once, and a bundle gives something", function()
		local offers: { any } = (Peddler :: any).Offers or (Peddler :: any).Pool or Peddler
		local seen: { [string]: boolean } = {}
		local count = F.zero
		for _, offer in ipairs(offers) do
			count += F.one
			expect(offer.weight > F.zero).toEqual(true)
			expect(offer.scrap >= F.zero).toEqual(true)
			expect(seen[offer.id] == nil).toEqual(true)
			seen[offer.id] = true
			if offer.kind == "scrap" then
				expect((offer.amount or F.zero) > F.zero).toEqual(true)
			end
		end
		expect(count >= F.two + F.one).toEqual(true) -- three offers are drawn at a time
	end)
end)
return true
