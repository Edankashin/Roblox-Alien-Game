--!strict
-- The Star 1 page luck (data/Luck CodexPagePermanent): proof that it scales each tier's share by 1.05 and is not +5 percentage points.
local Shared = game:GetService("ReplicatedStorage").Shared
local Luck = require(Shared.data.Luck)
local Tiers = require(Shared.data.Tiers)
local Config = require(Shared.data.Config)
local LuckMath = require(Shared.LuckMath)
local F = require(script.Parent.Fixtures)

local PAGE: number = Luck.Sources.CodexPagePermanent
local shares: { [string]: number } = {}
for name, row in pairs(Tiers.Tiers) do
	shares[name] = row.share
end
local order = Tiers.Order
local cap: number = Config.LuckCap
local function near(a: number, b: number): boolean
	return math.abs(a - b) < F.tolerance
end

describe("LuckMath", function()
	it("the page bonus is 0.05 of luck, a multiplier add and not a percentage-point add", function()
		expect(PAGE).toEqual(0.05)
		local base = LuckMath.Chances(shares, order, F.one, cap, F.zero)
		local page = LuckMath.Chances(shares, order, F.one + PAGE, cap, F.zero)
		for _, tier in ipairs({ "Uncommon", "Rare", "Epic", "Legendary" }) do
			-- each tier's real chance is its old chance times 1.05 (a Rare at 15 percent is 15.75, never 20)
			expect(near(page[tier], base[tier] * (F.one + PAGE))).toEqual(true)
			expect(page[tier] - base[tier] < PAGE * F.one * base[tier] + F.tolerance).toEqual(true)
			expect(page[tier] < base[tier] + PAGE * 100).toEqual(true)
		end
		expect(near(base.Rare, shares.Rare)).toEqual(true)
		expect(near(page.Rare, shares.Rare * 1.05)).toEqual(true)
		expect(page.Rare < shares.Rare + 5).toEqual(true) -- not five percentage points
	end)
	it("Common absorbs exactly what the upper tiers gained, and the chances sum to 100", function()
		local base = LuckMath.Chances(shares, order, F.one, cap, F.zero)
		local page = LuckMath.Chances(shares, order, F.one + PAGE, cap, F.zero)
		local gained = F.zero
		local sum = F.zero
		for _, tier in ipairs(order) do
			sum += page[tier]
			if tier ~= "Common" then
				gained += page[tier] - base[tier]
			end
		end
		expect(near(sum, 100)).toEqual(true)
		expect(near(base.Common - page.Common, gained)).toEqual(true)
	end)
	it("bonuses add into one multiplier, so the page is worth less on top of other luck", function()
		local night = Config.LuckNightBonus
		local charm = Luck.Sources.LuckyCharm
		local plain = LuckMath.Sum({ night, charm }, cap)
		local withPage = LuckMath.Sum({ night, charm, PAGE }, cap)
		expect(near(withPage - plain, PAGE)).toEqual(true) -- always exactly 0.05 of multiplier
		expect(near(withPage / plain, (F.one + night + charm + PAGE) / (F.one + night + charm))).toEqual(true)
		expect((withPage / plain) < (F.one + PAGE)).toEqual(true) -- a relative gain below 5 percent once luck is stacked
	end)
	it("the cap stops the sum, and the factors multiply after it, clamped again", function()
		expect(LuckMath.Sum({ 100 }, cap)).toEqual(cap)
		expect(LuckMath.Sum({ PAGE }, cap)).toEqual(F.one + PAGE)
		expect(LuckMath.WithFactors(F.two, { F.two, F.two }, cap)).toEqual(cap / F.one)
		expect(LuckMath.WithFactors(F.one, {}, cap)).toEqual(F.one)
		expect(LuckMath.Clamp(0.5, cap)).toEqual(F.one) -- luck never lowers a share
	end)
	it("a shower's Cosmic share is multiplied by luck like the other upper shares", function()
		local shower = Config.ShowerCosmicShare
		local chances = LuckMath.Chances(shares, order, F.one + PAGE, cap, shower)
		expect(near(chances.Cosmic, shower * (F.one + PAGE))).toEqual(true)
		local none = LuckMath.Chances(shares, order, F.one + PAGE, cap, F.zero)
		expect(none.Cosmic).toEqual(F.zero)
	end)
	it("progression: the page makes the next Rare or Epic about 4.8 percent sooner", function()
		local base = LuckMath.Chances(shares, order, F.one, cap, F.zero)
		local page = LuckMath.Chances(shares, order, F.one + PAGE, cap, F.zero)
		local before = LuckMath.ExpectedSpawnsTo(base, { "Rare" })
		local after = LuckMath.ExpectedSpawnsTo(page, { "Rare" })
		expect(near(after / before, F.one / (F.one + PAGE))).toEqual(true)
		expect(after < before).toEqual(true)
		expect(1 - after / before < 0.05).toEqual(true)
		local upperBefore = LuckMath.ExpectedSpawnsTo(base, { "Rare", "Epic", "Legendary" })
		local upperAfter = LuckMath.ExpectedSpawnsTo(page, { "Rare", "Epic", "Legendary" })
		expect(upperAfter < upperBefore).toEqual(true)
	end)
end)
return true
