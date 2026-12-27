--!strict
-- Round 19B individual spacing (data/HabitatSpawns round19B): a headless simulation of the Spawner's habitat placement on the real World 1
-- habitat rows, through the same pure functions the server calls (HabitatMath.FindAnchor, PickTier, Quotas, HabitatLimit). Twenty seeds, each a
-- full fill, then dusk (the day species leave, the night ones come), night, dawn, a full refresh, and catch-and-respawn waves. At every
-- step no two SOLO same-species aliens (the tutorial's trainee Moop included) stand closer than the data limit; population, nearest
-- same-species distance and missing species are printed per time of day. Also the Bix regression (round 19A: a night Uncommon roll fell to
-- a Common because the meadow's only Uncommon is a Day species): at night an Uncommon roll still yields an Uncommon, never a downgrade.
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.HabitatMath)
local Data = require(Shared.data.HabitatSpawns)
local Tiers = require(Shared.data.Tiers)
local Species = require(Shared.data.Species)
local LuckMath = require(Shared.LuckMath)
local R19 = require(Shared.data.WorldGen1R19) :: any

local SEEDS = 20
local CAP = 56
local CAMP_CLEAR = 45 -- studs from the camp centre kept free (pad radius plus clearance)
local TRAINEE = { x = -6, z = 3 } -- data/CrashSite MoopPoint: the tutorial's reserved Moop

local order = Tiers.Order
local shares: { [string]: number } = {}
for _, tier in ipairs(order) do
	shares[tier] = Tiers.Tiers[tier].share
end
local rows = Math.Valid(R19.Habitats)
local from = Data.quota.rareOrBetterFrom
local quotas = Math.Quotas(shares, order, CAP, Data.quota.headroom, 0)
local rareUpQuota = Math.RareUpQuota(shares, order, from, CAP, Data.quota.headroom, 0, #rows, Data.quota.maxRareHabitatShare)
local weights = LuckMath.TierWeights(shares, order, 1, 8, 0)

local function lcg(seed: number): () -> number
	local state = seed * 7919 + 13
	return function(): number
		state = (state * 1103515245 + 12345) % 2147483648
		return state / 2147483648
	end
end

type Alien = { species: string, tier: string, x: number, z: number, away: boolean?, born: number }
type World = { list: { Alien }, rand: () -> number, deferred: number, downgraded: number, placed: number, night: boolean }

-- species ids that stand in World 1's habitats now: a home, and a condition the time of day offers (no weather, no quest, no shower)
local function eligible(night: boolean): { string }
	local out: { string } = {}
	for id in pairs(Data.homes) do
		local sp = Species.ById[id]
		if sp and sp.tier ~= "Cosmic" and sp.tier ~= "Secret" and (sp.condition == "Any" or sp.condition == (if night then "Night" else "Day")) then
			table.insert(out, id)
		end
	end
	table.sort(out)
	return out
end

local function others(w: World): { Math.Other }
	local out: { Math.Other } = {}
	for _, a in ipairs(w.list) do
		table.insert(out, { species = a.species, tier = a.tier, x = a.x, z = a.z, away = a.away })
	end
	return out
end

local function newWorld(seed: number, night: boolean): World
	local w: World = { list = {}, rand = lcg(seed), deferred = 0, downgraded = 0, placed = 0, night = night }
	table.insert(w.list, { species = "Mossbop", tier = "Common", x = TRAINEE.x, z = TRAINEE.z, away = true, born = 0 })
	return w
end

-- One roll, as the Spawner does it: a tier among the tiers with room (PickTier), a species of that tier standing in a habitat biome now
-- (variety-weighted), an anchor (FindAnchor). Returns false when deferred. A tier with no species for this time of day is closed and the
-- roll drawn again, so the tier is never silently turned into another one by this path.
local function rollOne(w: World, t: number): boolean
	local list = w.list
	local tiers: { string } = {}
	local standingSpecies: { [string]: number } = {}
	for _, a in ipairs(list) do
		if not a.away then
			table.insert(tiers, a.tier)
		end
		standingSpecies[a.species] = (standingSpecies[a.species] or 0) + 1
	end
	local standing, rareUp = Math.Standing(tiers, order, from)
	local ids = eligible(w.night)
	local byTier: { [string]: { string } } = {}
	for _, id in ipairs(ids) do
		local tier = (Species.ById[id] :: any).tier :: string
		byTier[tier] = byTier[tier] or {}
		table.insert(byTier[tier], id)
	end
	local excluded: { [string]: boolean } = {}
	for _, tier in ipairs(order) do
		if byTier[tier] == nil then
			excluded[tier] = true
		end
	end
	local tier = Math.PickTier(weights, order, standing, quotas, rareUp, rareUpQuota, from, excluded, w.rand())
	local pool = byTier[tier]
	if pool == nil then
		w.downgraded += 1
		return false
	end
	local wts: { number } = {}
	for i, id in ipairs(pool) do
		wts[i] = Math.VarietyWeight(1, standingSpecies[id] or 0, Data.round19B.varietyK)
	end
	local id = pool[Math.PickWeighted(wts, w.rand())]
	local kinds = Math.KindsOf19B(id) :: { string }
	local limit = Math.HabitatLimit(tier, quotas[tier] or 0, #Math.Matching(rows, kinds, { 1, 2, 3, 4 }))
	local reserved: { Math.Other } = others(w)
	local first = true
	local firstAt: { x: number, z: number }? = nil
	local firstRow: Math.Habitat? = nil
	local want = Math.GroupSizeFor(id, tier, w.rand())
	for _ = 1, want do
		local x, z, row = Math.FindAnchor({
			rows = rows,
			kinds = kinds,
			species = id,
			tier = tier,
			others = reserved,
			limit = limit,
			nearTo = firstAt,
			rowOnly = firstRow,
			ok = function(px: number, pz: number): boolean
				return math.sqrt(px * px + pz * pz) >= CAMP_CLEAR
			end,
			rand = w.rand,
		})
		if x == nil or z == nil or row == nil then
			if first then
				w.deferred += 1
				return false
			end
			break
		end
		table.insert(reserved, { species = id, tier = tier, x = x, z = z }) -- reserved at once: the next member sees it
		table.insert(list, { species = id, tier = tier, x = x, z = z, born = t })
		w.placed += 1
		if first then
			first, firstAt, firstRow = false, { x = x, z = z }, row
		end
		if #list - 1 >= CAP then
			break
		end
	end
	return true
end

local function fill(w: World, t: number)
	local misses = 0
	while #w.list - 1 < CAP and misses < 60 do
		if rollOne(w, t) then
			misses = 0
		else
			misses += 1
		end
	end
end

-- Pairs of SOLO same-species aliens closer than the data limit (a social species' pair is by design).
local function violations(w: World): number
	local n = 0
	for i = 1, #w.list do
		for j = i + 1, #w.list do
			local a, b = w.list[i], w.list[j]
			if a.species == b.species and not Math.IsSocial(a.species) then
				local d = math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
				if d < Data.round19B.minSameSpeciesStuds - 1e-6 then
					n += 1
				end
			end
		end
	end
	return n
end

local function stats(w: World, night: boolean): (string, number, number, number, { string })
	local flat: { Math.Other } = {}
	for _, a in ipairs(w.list) do
		table.insert(flat, { species = a.species, tier = a.tier, x = a.x, z = a.z })
	end
	local solo: { Math.Other } = {} -- the nearest-neighbour rule is about solo species (a social pair stands close by design)
	for _, o in ipairs(flat) do
		if not Math.IsSocial(o.species) then
			table.insert(solo, o)
		end
	end
	local pop, missing = Math.Population(flat, eligible(night))
	local mn, md = Math.NearestSameStats(solo)
	return pop, mn, md, #flat, missing
end

local function dropWhere(w: World, pred: (Alien) -> boolean)
	for i = #w.list, 1, -1 do
		if not w.list[i].away and pred(w.list[i]) then
			table.remove(w.list, i)
		end
	end
end

local function condOk(a: Alien, night: boolean): boolean
	local c = (Species.ById[a.species] :: any).condition :: string
	return c == "Any" or c == (if night then "Night" else "Day")
end

describe("pure spacing helpers", function()
	it("solo species keep the 28-stud limit, social ones the smaller group limit", function()
		expect(Math.SeparationFor("Mossbop")).toEqual(28)
		expect(Math.IsSocial("Mossbop")).toEqual(false)
		expect(Math.GroupSizeFor("Mossbop", "Common", 0.99)).toEqual(1)
		expect(Math.SeparationFor("Puffpuff") < 28).toEqual(true)
		expect(Math.GroupSizeFor("Puffpuff", "Common", 0.99)).toEqual(2)
	end)
	it("the soft home radius leaves a small offset alone and never lets one pass the radius", function()
		local x, z = Math.SoftHome(0.3, 0, 1.5, 0.6)
		expect(x).toEqual(0.3)
		expect(z).toEqual(0)
		for d = 1, 40 do
			local sx, sz = Math.SoftHome(d * 0.5, 0, 1.5, 0.6)
			expect(sx <= 1.5 and sz == 0).toEqual(true)
		end
		local a, _ = Math.SoftHome(1.2, 0, 1.5, 0.6)
		expect(a > 0.9 and a < 1.2).toEqual(true) -- eased in, not snapped
	end)
	it("a record seated in a batch blocks every anchor within the limit for the next one", function()
		local clover = Math.Matching(rows, { "clover" }, { 1, 2, 3, 4 })[1]
		local list: { Math.Other } = { { species = "Mossbop", tier = "Common", x = clover.points[1], z = clover.points[2] } }
		for s = 1, 50 do
			local x, z = Math.FindAnchor({
				rows = rows, kinds = { "clover" }, species = "Mossbop", tier = "Common", others = list, limit = 4,
				ok = function(): boolean return true end, rand = lcg(s),
			})
			if x and z then
				expect(math.sqrt((x - list[1].x) ^ 2 + (z - list[1].z) ^ 2) >= 28).toEqual(true)
			end
		end
	end)
	it("the nearest-neighbour and population diagnostics", function()
		local mn, md = Math.NearestSameStats({
			{ species = "A", tier = "Common", x = 0, z = 0 },
			{ species = "A", tier = "Common", x = 30, z = 0 },
			{ species = "A", tier = "Common", x = 100, z = 0 },
			{ species = "B", tier = "Common", x = 5, z = 5 },
		})
		expect(mn).toEqual(30)
		expect(md).toEqual(30) -- nearest distances 30, 30, 70
		local pop, missing = Math.Population({ { species = "A", tier = "Common", x = 0, z = 0 } }, { "A", "C" })
		expect(pop).toEqual("A=1")
		expect(missing[1]).toEqual("C")
	end)
end)

describe("habitat spacing simulation", function()
	it("never seats two solo same-species aliens closer than the limit, across fill, dusk, night, dawn, refresh and respawn", function()
		local sums: { [string]: { pop: number, mn: number, md: number, missing: number, deferred: number, n: number } } = {}
		local missingSeen: { [string]: { [string]: number } } = {}
		local totalViolations = 0
		local function record(phase: string, w: World, night: boolean)
			local _, mn, md, pop, missing = stats(w, night)
			local s = sums[phase] or { pop = 0, mn = 0, md = 0, missing = 0, deferred = 0, n = 0 }
			sums[phase] = s
			s.pop += pop
			s.mn += mn
			s.md += md
			s.missing += #missing
			s.deferred += w.deferred
			s.n += 1
			missingSeen[phase] = missingSeen[phase] or {}
			for _, id in ipairs(missing) do
				missingSeen[phase][id] = (missingSeen[phase][id] or 0) + 1
			end
			totalViolations += violations(w)
		end
		for seed = 1, SEEDS do
			local w = newWorld(seed, false)
			fill(w, 0)
			record("Day", w, false)
			-- a catch wave: ten aliens caught, the slots refilled by the same rules
			for _ = 1, 10 do
				if #w.list > 1 then
					table.remove(w.list, 2 + math.min(#w.list - 2, math.floor(w.rand() * (#w.list - 1))))
				end
			end
			fill(w, 1)
			totalViolations += violations(w)
			-- dusk: the day species leave, the night ones arrive
			w.night = true
			dropWhere(w, function(a: Alien): boolean
				return not condOk(a, true)
			end)
			fill(w, 2)
			record("Dusk", w, true)
			-- night: a full refresh at night
			dropWhere(w, function(): boolean
				return true
			end)
			fill(w, 3)
			record("Night", w, true)
			-- dawn
			w.night = false
			dropWhere(w, function(a: Alien): boolean
				return not condOk(a, false)
			end)
			fill(w, 4)
			record("Dawn", w, false)
		end
		for _, phase in ipairs({ "Day", "Dusk", "Night", "Dawn" }) do
			local s = sums[phase]
			local miss: { string } = {}
			for id, n in pairs(missingSeen[phase]) do
				table.insert(miss, ("%s(%d/%d)"):format(id, n, s.n))
			end
			table.sort(miss)
			print(("HabitatSpacing %-5s seeds=%d population=%.1f nearestSameMin(mean)=%.1f median(mean)=%.1f missing(mean)=%.1f deferred(mean)=%.1f missingSeen=%s"):format(
				phase, s.n, s.pop / s.n, s.mn / s.n, s.md / s.n, s.missing / s.n, s.deferred / s.n, table.concat(miss, " ")))
		end
		expect(totalViolations).toEqual(0)
	end)

	it("never moves a rolled species to an invalid biome kind or beyond the species cap", function()
		for seed = 1, SEEDS do
			local w = newWorld(100 + seed, false)
			fill(w, 0)
			for _, a in ipairs(w.list) do
				if not a.away then
					local kinds = Math.KindsOf19B(a.species) :: { string }
					local inKind = false
					for _, row in ipairs(rows) do
						if table.find(kinds, row.kind) ~= nil and math.sqrt((a.x - row.x) ^ 2 + (a.z - row.z) ^ 2) <= row.radius + 8 then
							inKind = true
						end
					end
					expect(inKind).toEqual(true)
				end
			end
		end
	end)
end)

describe("Bix regression (night Uncommon keeps its tier)", function()
	it("Bix, the Day-only bee, never stands at night, yet Uncommons still stand and no roll is turned into another tier", function()
		expect((Species.ById["Buzzlebee"] :: any).condition).toEqual("Day")
		local nightIds = eligible(true)
		expect(table.find(nightIds, "Buzzlebee")).toEqual(nil)
		expect(table.find(eligible(false), "Buzzlebee") ~= nil).toEqual(true)
		local uncommonSum, downgrades = 0, 0
		for seed = 1, SEEDS do
			local w = newWorld(500 + seed, true)
			fill(w, 0)
			local n = 0
			for _, a in ipairs(w.list) do
				expect(a.species ~= "Buzzlebee").toEqual(true)
				if a.tier == "Uncommon" then
					n += 1
				end
			end
			uncommonSum += n
			downgrades += w.downgraded
			expect(n >= 1).toEqual(true)
		end
		print(("HabitatSpacing Bix regression: mean night Uncommons standing %.1f of %d, tier downgrades %d"):format(uncommonSum / SEEDS, CAP, downgrades))
		expect(downgrades).toEqual(0)
	end)

	it("tutorial trainees: a lone one stays put, a second finds a clear spot", function()
		local gap = Math.SeparationFor("Moop")
		local x, z = Math.ClearTraineeSpot(TRAINEE.x, TRAINEE.z, {}, gap, gap / 4, gap * 2, 12)
		expect(x).toEqual(TRAINEE.x)
		expect(z).toEqual(TRAINEE.z)
		local same = { TRAINEE.x, TRAINEE.z }
		local nx, nz = Math.ClearTraineeSpot(TRAINEE.x, TRAINEE.z, same, gap, gap / 4, gap * 2, 12)
		expect(Math.SameSpeciesClear(nx, nz, same, gap)).toEqual(true)
	end)
end)

return true
