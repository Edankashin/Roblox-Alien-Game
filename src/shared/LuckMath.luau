--!strict
-- Shared.LuckMath: how luck turns into tier odds, as pure numbers (tests/LuckMath.spec.luau runs it headless).
-- This is the SAME rule as Server.Services.Spawner.rollTier (the Spawner should call TierWeights; see the review
-- docs/production/reviews/2026-12-20_star1_luck.md for the wiring and the proof).
--
-- The rule, exactly:
--   * Luck is ONE multiplier, a sum: 1 + every additive source (Buffs.Luck: Lucky Charm, night, shower, Server Luck, Friend Boost,
--     Spark perk, pity, and the Codex page's +0.05 from data/Luck CodexPagePermanent), capped at Config.LuckCap.
--   * It multiplies the SHARE of every tier above Common. Common takes what is left of 100.
--   * So +0.05 luck is +5% OF each share (a 15 percent Rare becomes 15.75), never +5 percentage points (20 percent).
-- Two multiplicative factors come after the sum (Spawner.createSpawn): the rare spot's luck and the world rule (WorldRules.LuckAt).
local LuckMath = {}

-- The multiplier the Spawner rolls with: at least 1, at most the cap.
function LuckMath.Clamp(luck: number, cap: number): number
	return math.clamp(luck, 1, cap)
end

-- The additive sum Buffs.Luck builds: 1 plus every bonus, capped.
function LuckMath.Sum(bonuses: { number }, cap: number): number
	local luck = 1
	for _, bonus in ipairs(bonuses) do
		luck += bonus
	end
	return math.min(luck, cap)
end

-- The factors applied after the sum (a rare spot, the world rule), then clamped again as rollTier does.
function LuckMath.WithFactors(luck: number, factors: { number }, cap: number): number
	for _, factor in ipairs(factors) do
		luck *= factor
	end
	return LuckMath.Clamp(luck, cap)
end

-- Tier weights out of 100 (they can pass 100 when luck is huge; the roll then divides by the total). `shares` are the tier shares
-- in percent (data/Tiers), `order` the tier order; Cosmic's shower share is added to its own share before luck multiplies it.
-- Returns weights and the roll total (max(100, sum of the upper tiers)).
function LuckMath.TierWeights(shares: { [string]: number }, order: { string }, luck: number, cap: number, cosmicShare: number): ({ [string]: number }, number)
	luck = LuckMath.Clamp(luck, cap)
	local weights: { [string]: number } = {}
	local upper = 0
	for _, tier in ipairs(order) do
		if tier ~= "Common" then
			local share = shares[tier] or 0
			if tier == "Cosmic" then
				share += cosmicShare
			end
			weights[tier] = share * luck
			upper += weights[tier]
		end
	end
	weights.Common = math.max(0, 100 - upper)
	return weights, math.max(100, upper)
end

-- Real chances in percent (each weight over the total).
function LuckMath.Chances(shares: { [string]: number }, order: { string }, luck: number, cap: number, cosmicShare: number): { [string]: number }
	local weights, total = LuckMath.TierWeights(shares, order, luck, cap, cosmicShare)
	local out: { [string]: number } = {}
	for tier, weight in pairs(weights) do
		out[tier] = weight / total * 100
	end
	return out
end

-- Expected number of spawns until one of `tiers` appears (1 / the summed chance in percent). math.huge when none can.
function LuckMath.ExpectedSpawnsTo(chances: { [string]: number }, tiers: { string }): number
	local p = 0
	for _, tier in ipairs(tiers) do
		p += (chances[tier] or 0) / 100
	end
	return if p > 0 then 1 / p else math.huge
end

return LuckMath
