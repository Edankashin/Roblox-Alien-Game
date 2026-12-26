--!strict
-- Round 19A standing quotas and rotation (data/HabitatSpawns quota, rotation): the pure maths, then a seeded simulation of a few thousand
-- server ticks proving the STANDING tier mix stays near the approved roll weights and that no habitat is guaranteed a Rare.
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.HabitatMath)
local Data = require(Shared.data.HabitatSpawns)
local Tiers = require(Shared.data.Tiers)
local LuckMath = require(Shared.LuckMath)

local order = Tiers.Order
local shares: { [string]: number } = {}
for _, tier in ipairs(order) do
	shares[tier] = Tiers.Tiers[tier].share
end
local from = Data.quota.rareOrBetterFrom

describe("quotas", function()
	it("are the approved share of the world cap, rounded up", function()
		local q = Math.Quotas(shares, order, 56, 1, 0)
		expect(q.Uncommon).toEqual(16) -- 27% of 56 = 15.1
		expect(q.Rare).toEqual(9) -- 15% = 8.4
		expect(q.Epic).toEqual(4) -- 6% = 3.4
		expect(q.Legendary).toEqual(1) -- 1.5% = 0.84
		expect(q.Cosmic).toEqual(0) -- no wild share outside a shower
		expect(q.Secret).toEqual(0)
		expect(q.Common).toEqual(56)
	end)
	it("a shower gives Cosmic its own small share", function()
		expect(Math.Quotas(shares, order, 56, 1, 0.2).Cosmic).toEqual(1)
	end)
	it("Rare or better together stay at their summed share, and under the habitat share", function()
		expect(Math.RareUpQuota(shares, order, from, 56, 1, 0, 40, 0.6)).toEqual(13) -- 22.5% of 56 = 12.6
		expect(Math.RareUpQuota(shares, order, from, 56, 1, 0, 21, 0.6)).toEqual(12) -- 21 habitats: at most 12 hold one, never all
		expect(Math.RareUpQuota(shares, order, from, 56, 1, 0, 21, 0.6) < 21).toEqual(true)
	end)
	it("a full tier is closed in the draw and Common is always open", function()
		local w = LuckMath.TierWeights(shares, order, 1, 2, 0)
		local q = Math.Quotas(shares, order, 56, 1, 0)
		local standing = { Rare = 9, Epic = 0, Legendary = 0, Uncommon = 0 }
		for i = 0, 99 do
			local tier = Math.PickTier(w, order, standing, q, 9, 13, from, nil, i / 100)
			expect(tier ~= "Rare").toEqual(true)
		end
		local all = { Uncommon = 16, Rare = 9, Epic = 4, Legendary = 1 }
		expect(Math.PickTier(w, order, all, q, 14, 13, from, nil, 0.99)).toEqual("Common")
		expect(Math.PickTier(w, order, {}, q, 0, 13, from, nil, 0)).toEqual("Common") -- the roll's first slice is Common's
	end)
	it("the habitat limit grows where habitats are few, and a Rare keeps its one", function()
		expect(Math.HabitatLimit("Common", 56, 21)).toEqual(Data.perHabitat.Common)
		expect(Math.HabitatLimit("Common", 56, 5)).toEqual(12)
		expect(Math.HabitatLimit("Rare", 9, 2)).toEqual(Data.perHabitatDefault)
	end)
end)

describe("rotation", function()
	local function cand(age: number, nearest: number, exempt: boolean): Math.RotationCandidate
		return { id = "a", age = age, life = 100, nearest = nearest, exempt = exempt }
	end
	it("never rotates the young, the watched or the exempt", function()
		expect(Math.RotationDue(cand(99, 500, false))).toEqual(false)
		expect(Math.RotationDue(cand(500, Data.rotation.safeDistanceStuds - 1, false))).toEqual(false)
		expect(Math.RotationDue(cand(500, 500, true))).toEqual(false) -- the tutorial's trainee is reserved, so exempt
		expect(Math.RotationDue(cand(100, Data.rotation.safeDistanceStuds, false))).toEqual(true)
	end)
	it("picks the most overdue first, at most perTick", function()
		local picks = Math.PickRotations({
			{ id = "x", age = 130, life = 100, nearest = 200, exempt = false },
			{ id = "y", age = 400, life = 100, nearest = 200, exempt = false },
			{ id = "z", age = 900, life = 100, nearest = 10, exempt = false },
		})
		expect(#picks).toEqual(math.min(2, Data.rotation.perTick))
		expect(picks[1]).toEqual("y")
	end)
	it("lifetimes stay inside the jitter band", function()
		local lo, hi = Math.Lifetime("Rare", 0), Math.Lifetime("Rare", 1)
		expect(math.abs(lo - Data.rotation.lifeSeconds.Rare * (1 - Data.rotation.jitter)) < 1e-6).toEqual(true)
		expect(math.abs(hi - Data.rotation.lifeSeconds.Rare * (1 + Data.rotation.jitter)) < 1e-6).toEqual(true)
	end)
end)

-- Seeded simulation ---------------------------------------------------------------------------------------------------------------

local function lcg(seed: number): () -> number
	local state = seed
	return function(): number
		state = (state * 1103515245 + 12345) % 2147483648
		return state / 2147483648
	end
end

type Sim = { meanRareUpShare: number, maxRareUp: number, maxRareHabitats: number, maxTier: { [string]: number }, meanTier: { [string]: number }, habitats: number }

-- One simulated server: cap 56, 21 habitats (one Rare or better each at most), a Common roll brings 2-3, players catch near-camp Commons
-- and Uncommons by preference (the pressure that lets Rares pile up), one tick a second. useQuota switches the quotas and rotation on.
local function simulate(useQuota: boolean, ticks: number, seed: number): Sim
	local rnd = lcg(seed)
	local cap, nHabitats = 56, 21
	local weights = LuckMath.TierWeights(shares, order, 1, 2, 0)
	local quotas = Math.Quotas(shares, order, cap, 1, 0)
	local rareUpQuota = Math.RareUpQuota(shares, order, from, cap, 1, 0, nHabitats, Data.quota.maxRareHabitatShare)
	type Alien = { tier: string, habitat: number, born: number, life: number }
	local world: { Alien } = {}
	local sum, sumN, maxRareUp, maxHab = 0, 0, 0, 0
	local maxTier: { [string]: number } = {}
	local tierSum: { [string]: number } = {}
	local function counts(): ({ [string]: number }, number, number)
		local c: { [string]: number } = {}
		local held: { [number]: boolean } = {}
		local rareUp, hab = 0, 0
		for _, a in ipairs(world) do
			c[a.tier] = (c[a.tier] or 0) + 1
			if Math.IsRareUp(order, from, a.tier) then
				rareUp += 1
				if not held[a.habitat] then
					held[a.habitat] = true
					hab += 1
				end
			end
		end
		return c, rareUp, hab
	end
	local function rollPlain(): string
		local total = 0
		for _, tier in ipairs(order) do
			total += weights[tier]
		end
		local at, acc = rnd() * total, 0
		for _, tier in ipairs(order) do
			acc += weights[tier]
			if at < acc then
				return tier
			end
		end
		return "Common"
	end
	for t = 1, ticks do
		if useQuota then
			local candidates: { Math.RotationCandidate } = {}
			for i, a in ipairs(world) do
				table.insert(candidates, { id = tostring(i), age = t - a.born, life = a.life, nearest = 200, exempt = false })
			end
			for _, id in ipairs(Math.PickRotations(candidates)) do
				table.remove(world, tonumber(id) :: number)
				break -- one per tick (perTick is 1); the indices are stale after a removal
			end
		end
		-- players catch one alien about every 8 s; Commons and Uncommons preferred (nearest to camp)
		if #world > 0 and rnd() < 0.125 then
			local pool: { number } = {}
			for i, a in ipairs(world) do
				if rnd() < (if a.tier == "Common" or a.tier == "Uncommon" then 1 else 0.15) then
					table.insert(pool, i)
				end
			end
			if #pool > 0 then
				table.remove(world, pool[math.floor(rnd() * #pool) + 1])
			end
		end
		-- refill: one roll per tick until the cap
		if #world < cap then
			local c, rareUp = counts()
			local tier: string
			if useQuota then
				tier = Math.PickTier(weights, order, c, quotas, rareUp, rareUpQuota, from, nil, rnd())
			else
				tier = rollPlain()
			end
			if tier == "Common" then
				for _ = 1, Math.GroupSize("Common", rnd()) do
					if #world < cap then
						table.insert(world, { tier = tier, habitat = math.floor(rnd() * nHabitats) + 1, born = t, life = Math.Lifetime(tier, rnd()) })
					end
				end
			else
				-- a Rare or better needs a habitat with no Rare or better in it; none free, the roll is skipped
				local held: { [number]: boolean } = {}
				for _, a in ipairs(world) do
					if Math.IsRareUp(order, from, a.tier) then
						held[a.habitat] = true
					end
				end
				local free: { number } = {}
				for h = 1, nHabitats do
					if not held[h] or not Math.IsRareUp(order, from, tier) then
						table.insert(free, h)
					end
				end
				if #free > 0 then
					table.insert(world, { tier = tier, habitat = free[math.floor(rnd() * #free) + 1], born = t, life = Math.Lifetime(tier, rnd()) })
				end
			end
		end
		if t > ticks // 3 then -- after warm-up
			local c, rareUp, hab = counts()
			sum += rareUp / math.max(1, #world)
			sumN += 1
			maxRareUp = math.max(maxRareUp, rareUp)
			maxHab = math.max(maxHab, hab)
			for _, tier in ipairs(order) do
				maxTier[tier] = math.max(maxTier[tier] or 0, c[tier] or 0)
				tierSum[tier] = (tierSum[tier] or 0) + (c[tier] or 0) / math.max(1, #world)
			end
		end
	end
	local meanTier: { [string]: number } = {}
	for tier, v in pairs(tierSum) do
		meanTier[tier] = v / sumN
	end
	return { meanRareUpShare = sum / sumN, maxRareUp = maxRareUp, maxRareHabitats = maxHab, maxTier = maxTier, meanTier = meanTier, habitats = nHabitats }
end

describe("standing mix over 6000 simulated ticks", function()
	it("with quotas the Rare-or-better share tracks the roll weights and never passes the quota", function()
		for _, seed in ipairs({ 7, 99, 2026 }) do
			local r = simulate(true, 6000, seed)
			local expected = (shares.Rare + shares.Epic + shares.Legendary) / 100 -- 0.225
			print(("habitat quota sim seed %d: Rare-or-better mean share %.3f, max standing %d, max habitats holding one %d of %d, Rare max %d, Epic max %d"):format(
				seed, r.meanRareUpShare, r.maxRareUp, r.maxRareHabitats, r.habitats, r.maxTier.Rare or 0, r.maxTier.Epic or 0))
			expect(r.maxRareUp <= 13).toEqual(true)
			expect(r.maxRareHabitats < r.habitats).toEqual(true)
			expect(r.maxRareHabitats <= 12).toEqual(true)
			expect(math.abs(r.meanRareUpShare - expected) <= 0.07).toEqual(true)
			expect((r.maxTier.Rare or 0) <= 9).toEqual(true)
			expect((r.maxTier.Epic or 0) <= 4).toEqual(true)
			expect((r.maxTier.Legendary or 0) <= 1).toEqual(true)
		end
	end)
	it("without quotas and rotation, catching the Commons lets Rares pile up past the quota (the drift this fixes)", function()
		local free = simulate(false, 6000, 7)
		local kept = simulate(true, 6000, 7)
		print(("habitat quota sim control (no quotas, no rotation): Rare-or-better mean share %.3f, max standing %d, max habitats holding one %d of %d; with quotas %.3f, %d, %d"):format(
			free.meanRareUpShare, free.maxRareUp, free.maxRareHabitats, free.habitats, kept.meanRareUpShare, kept.maxRareUp, kept.maxRareHabitats))
		expect(free.maxRareUp > kept.maxRareUp).toEqual(true)
		expect(free.meanRareUpShare > kept.meanRareUpShare).toEqual(true)
	end)
end)

return true
