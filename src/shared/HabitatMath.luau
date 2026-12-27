--!strict
-- ReplicatedStorage.Shared.HabitatMath: the pure maths of habitat-tied spawning (Round 19A, data/HabitatSpawns). Rows come from the
-- terrain module data/WorldGen<id>R19 (`Habitats`), read through For, which tolerates the module or the field being absent.
local Data = require(script.Parent.data.HabitatSpawns)

local HabitatMath = {}

export type Habitat = { id: string, kind: string, ring: number, x: number, z: number, radius: number, points: { number } }

local function validRow(row: any): boolean
	if type(row) ~= "table" then
		return false
	end
	local r = row :: { [string]: any }
	return type(r.id) == "string" and type(r.kind) == "string" and type(r.ring) == "number" and type(r.x) == "number" and type(r.z) == "number"
		and type(r.radius) == "number" and type(r.points) == "table" and #r.points >= 2
end

-- Keeps the well-formed rows (a point list needs whole x, z pairs).
function HabitatMath.Valid(rows: any): { Habitat }
	local out: { Habitat } = {}
	if type(rows) ~= "table" then
		return out
	end
	for _, row in ipairs(rows :: { any }) do
		if validRow(row) then
			table.insert(out, row :: Habitat)
		end
	end
	return out
end

-- The habitat rows of a world's R19 ground, or nil when the module or its Habitats field is absent or empty.
function HabitatMath.For(worldId: number): { Habitat }?
	local ok, rows = pcall(function(): any
		local dataFolder = script.Parent:FindFirstChild("data")
		local module = if dataFolder then dataFolder:FindFirstChild(("WorldGen%dR19"):format(worldId)) else nil
		if module == nil or not module:IsA("ModuleScript") then
			return nil
		end
		local loaded: any = (require :: any)(module)
		return if type(loaded) == "table" then loaded.Habitats else nil
	end)
	if not ok then
		return nil
	end
	local valid = HabitatMath.Valid(rows)
	return if #valid > 0 then valid else nil
end

-- The kinds a species lives in, or nil.
function HabitatMath.KindsOf(speciesId: string): { string }?
	return Data.homes[speciesId]
end

local function hasKind(kinds: { string }, kind: string): boolean
	return table.find(kinds, kind) ~= nil
end

-- The rings a tier may use among `rows` that match `kinds`: the tier's own rings where one has a matching habitat, else the single
-- nearest ring that has one. Empty when no row matches at all.
function HabitatMath.RingsFor(rows: { Habitat }, kinds: { string }, tier: string): { number }
	local allowed = Data.tierRings[tier] or Data.tierRings.Common
	local have: { [number]: boolean } = {}
	for _, row in ipairs(rows) do
		if hasKind(kinds, row.kind) then
			have[row.ring] = true
		end
	end
	local out: { number } = {}
	for _, ring in ipairs(allowed) do
		if have[ring] then
			table.insert(out, ring)
		end
	end
	if #out > 0 then
		return out
	end
	local best: number? = nil
	local bestGap = math.huge
	for ring in pairs(have) do
		for _, a in ipairs(allowed) do
			local gap = math.abs(ring - a)
			if gap < bestGap or (gap == bestGap and best ~= nil and ring < best) then
				bestGap = gap
				best = ring
			end
		end
	end
	return if best then { best } else {}
end

-- The habitats of one of `kinds` in one of `rings`.
function HabitatMath.Matching(rows: { Habitat }, kinds: { string }, rings: { number }): { Habitat }
	local out: { Habitat } = {}
	for _, row in ipairs(rows) do
		if hasKind(kinds, row.kind) and table.find(rings, row.ring) ~= nil then
			table.insert(out, row)
		end
	end
	return out
end

-- How many aliens of this tier appear together at one habitat (`roll` in [0,1)).
function HabitatMath.GroupSize(tier: string, roll: number): number
	local g = Data.groups[tier]
	if not g then
		return 1
	end
	return math.min(g.max, g.min + math.floor(roll * (g.max - g.min + 1)))
end

-- Free points of a habitat as a flat list x1,z1,x2,z2..: not within minSpacing (flat) of any `taken` position (same flat list) and
-- satisfying `ok` when given.
function HabitatMath.FreePoints(row: Habitat, taken: { number }, minSpacing: number, ok: ((number, number) -> boolean)?): { number }
	local out: { number } = {}
	local pts = row.points
	for i = 1, #pts - 1, 2 do
		local x, z = pts[i], pts[i + 1]
		local free = true
		for j = 1, #taken - 1, 2 do
			local dx, dz = x - taken[j], z - taken[j + 1]
			if dx * dx + dz * dz < minSpacing * minSpacing then
				free = false
				break
			end
		end
		if free and (ok == nil or ok(x, z)) then
			table.insert(out, x)
			table.insert(out, z)
		end
	end
	return out
end

-- Round 19B (data/HabitatSpawns round19B) -------------------------------------------------------------------------------------

-- The kinds a species lives in under the flag: its homes plus its secondary homes.
function HabitatMath.KindsOf19B(speciesId: string): { string }?
	local base = Data.homes[speciesId]
	if base == nil then
		return nil
	end
	local extra = Data.round19B.secondaryHomes[speciesId]
	if extra == nil then
		return base
	end
	local out: { string } = table.clone(base)
	for _, kind in ipairs(extra) do
		if table.find(out, kind) == nil then
			table.insert(out, kind)
		end
	end
	return out
end

-- How many of one species appear together (weighted draw by `roll` in [0,1)); 1 for a tier with no weights.
function HabitatMath.GroupSize19B(tier: string, roll: number): number
	local rows = Data.round19B.groupWeights[tier]
	if rows == nil or #rows == 0 then
		return 1
	end
	local total = 0
	for _, r in ipairs(rows) do
		total += r.weight
	end
	local at = roll * total
	local acc = 0
	for _, r in ipairs(rows) do
		acc += r.weight
		if at < acc then
			return r.size
		end
	end
	return rows[#rows].size
end

-- True when one more of a species may stand at a habitat holding `sameHere` of it.
function HabitatMath.SpeciesCapAllows(sameHere: number): boolean
	return sameHere < Data.round19B.perHabitatSpecies
end

-- True when (x, z) is at least `minDist` (flat) from every position of the same species in `same` (flat list x1,z1,..), except any within
-- `exemptRadius` of (exemptX, exemptZ): the first member of a deliberate pair.
function HabitatMath.SameSpeciesClear(x: number, z: number, same: { number }, minDist: number, exemptX: number?, exemptZ: number?): boolean
	for j = 1, #same - 1, 2 do
		local ox, oz = same[j], same[j + 1]
		local isExempt = exemptX ~= nil and exemptZ ~= nil and math.abs(ox - exemptX) < 0.01 and math.abs(oz - exemptZ) < 0.01
		if not isExempt then
			local dx, dz = x - ox, z - oz
			if dx * dx + dz * dz < minDist * minDist then
				return false
			end
		end
	end
	return true
end

-- Ring preference weight of a tier (1 when the data names none).
function HabitatMath.RingWeight(tier: string, ring: number): number
	local row = Data.round19B.ringWeights[tier]
	return if row and row[ring] then row[ring] else 1
end

export type Candidate = { ring: number, count: number } -- a habitat: its ring and how many of the rolled species already stand there

-- The order to try candidate habitats (indices): fewest of the species first; ties broken at random, weighted by the tier's ring
-- preference (a weighted shuffle: key = -ln(u) / weight, smaller first). `rand()` returns [0,1).
function HabitatMath.RankHabitats(cands: { Candidate }, tier: string, rand: () -> number): { number }
	local keys: { number } = {}
	for i, c in ipairs(cands) do
		local w = math.max(HabitatMath.RingWeight(tier, c.ring), 1e-6)
		keys[i] = -math.log(math.max(rand(), 1e-9)) / w
	end
	local idx: { number } = {}
	for i = 1, #cands do
		idx[i] = i
	end
	table.sort(idx, function(a: number, b: number): boolean
		if cands[a].count ~= cands[b].count then
			return cands[a].count < cands[b].count
		end
		return keys[a] < keys[b]
	end)
	return idx
end

-- Variety weight of a species within its tier: base / (1 + standing x k).
function HabitatMath.VarietyWeight(base: number, standing: number, k: number): number
	return base / (1 + standing * k)
end

-- Picks an index among `weights` by `roll` in [0,1).
function HabitatMath.PickWeighted(weights: { number }, roll: number): number
	local total = 0
	for _, w in ipairs(weights) do
		total += w
	end
	local at = roll * total
	local acc = 0
	for i, w in ipairs(weights) do
		acc += w
		if at < acc then
			return i
		end
	end
	return #weights
end

export type Standing = { species: string, ring: number, habitat: string }

-- Diagnostics: "1:3,2:5,.." distinct species standing per ring (rings 1..4), and the most of one species at one habitat.
function HabitatMath.Diagnostics(list: { Standing }): (string, number)
	local perRing: { [number]: { [string]: boolean } } = {}
	local perHab: { [string]: number } = {}
	local maxSame = 0
	for _, s in ipairs(list) do
		perRing[s.ring] = perRing[s.ring] or {}
		perRing[s.ring][s.species] = true
		local key = s.habitat .. "|" .. s.species
		perHab[key] = (perHab[key] or 0) + 1
		maxSame = math.max(maxSame, perHab[key])
	end
	local parts: { string } = {}
	for ring = 1, 4 do
		local n = 0
		if perRing[ring] then
			for _ in pairs(perRing[ring]) do
				n += 1
			end
		end
		table.insert(parts, ("%d:%d"):format(ring, n))
	end
	return table.concat(parts, ","), maxSame
end

-- The world-1 wild cap under the flag.
function HabitatMath.ScaledCap(base: number, scaled: boolean): number
	return if scaled then math.floor(base * Data.wildCapScale + 0.5) else base
end

-- Standing quotas -------------------------------------------------------------------------------------------------------------

-- Per-tier standing ceilings: ceil(share% x cap x headroom); Common is the remainder (quota = cap); a tier with no share has 0.
function HabitatMath.Quotas(shares: { [string]: number }, order: { string }, cap: number, headroom: number, cosmicShare: number): { [string]: number }
	local out: { [string]: number } = {}
	for _, tier in ipairs(order) do
		local share = shares[tier] or 0
		if tier == "Cosmic" then
			share += cosmicShare
		end
		out[tier] = if tier == "Common" then cap else math.ceil(share / 100 * cap * headroom - 1e-9)
	end
	return out
end

-- Ceiling for Rare-or-better together (the tiers from `from` up in `order`), also held under maxShare of `habitatCount` habitats.
function HabitatMath.RareUpQuota(shares: { [string]: number }, order: { string }, from: string, cap: number, headroom: number, cosmicShare: number, habitatCount: number, maxShare: number): number
	local start = table.find(order, from) or #order
	local sum = 0
	for i = start, #order do
		local share = shares[order[i]] or 0
		if order[i] == "Cosmic" then
			share += cosmicShare
		end
		sum += share
	end
	local byShare = math.ceil(sum / 100 * cap * headroom - 1e-9)
	local byHabitat = math.floor(habitatCount * maxShare + 1e-9)
	return math.min(byShare, byHabitat)
end

function HabitatMath.IsRareUp(order: { string }, from: string, tier: string): boolean
	local a, b = table.find(order, tier), table.find(order, from)
	return a ~= nil and b ~= nil and a >= b
end

-- The count of standing aliens per tier, and of Rare or better together.
function HabitatMath.Standing(tiers: { string }, order: { string }, from: string): ({ [string]: number }, number)
	local counts: { [string]: number } = {}
	local rareUp = 0
	for _, tier in ipairs(tiers) do
		counts[tier] = (counts[tier] or 0) + 1
		if HabitatMath.IsRareUp(order, from, tier) then
			rareUp += 1
		end
	end
	return counts, rareUp
end

-- Draws a tier by the roll `weights` (luck already applied by the caller), skipping every tier that is full (standing at its quota,
-- or Rare-or-better while their combined quota is full) or in `excluded`; Common is always open. `roll` is in [0,1).
function HabitatMath.PickTier(weights: { [string]: number }, order: { string }, standing: { [string]: number }, quotas: { [string]: number }, rareUpStanding: number, rareUpQuota: number, from: string, excluded: { [string]: boolean }?, roll: number): string
	local open: { string } = {}
	local total = 0
	for _, tier in ipairs(order) do
		local w = weights[tier] or 0
		local ok = w > 0 and not (excluded and excluded[tier])
		if ok and tier ~= "Common" then
			ok = (standing[tier] or 0) < (quotas[tier] or 0)
			if ok and HabitatMath.IsRareUp(order, from, tier) then
				ok = rareUpStanding < rareUpQuota
			end
		end
		if ok then
			table.insert(open, tier)
			total += w
		end
	end
	if total <= 0 then
		return "Common"
	end
	local at = roll * total
	local acc = 0
	for _, tier in ipairs(open) do
		acc += weights[tier] or 0
		if at < acc then
			return tier
		end
	end
	return open[#open]
end

-- The most of one tier that may live at one habitat: the data limit, raised so the tier's quota still fits across the habitats that can
-- hold it (Common and Uncommon only: a Rare or better keeps its one).
function HabitatMath.HabitatLimit(tier: string, quota: number, matchingHabitats: number): number
	local base = Data.perHabitat[tier]
	if base == nil then
		return Data.perHabitatDefault
	end
	if matchingHabitats <= 0 then
		return base
	end
	return math.max(base, math.ceil(quota / matchingHabitats))
end

-- Rotation ----------------------------------------------------------------------------------------------------------------------

-- An alien's lifetime in seconds: the tier's data value x (1 - jitter .. 1 + jitter) by `unit` in [0,1].
function HabitatMath.Lifetime(tier: string, unit: number): number
	local base = Data.rotation.lifeSeconds[tier] or Data.rotation.lifeSeconds.Common
	local j = Data.rotation.jitter
	return base * (1 - j + 2 * j * math.clamp(unit, 0, 1))
end

export type RotationCandidate = { id: string, age: number, life: number, nearest: number, exempt: boolean }

-- True when an alien may leave: not exempt, lived its lifetime, and no player within the safe distance.
function HabitatMath.RotationDue(c: RotationCandidate): boolean
	return not c.exempt and c.age >= c.life and c.nearest >= Data.rotation.safeDistanceStuds
end

-- The ids to rotate out this tick: the most overdue first, at most perTick.
function HabitatMath.PickRotations(candidates: { RotationCandidate }): { string }
	local due: { RotationCandidate } = {}
	for _, c in ipairs(candidates) do
		if HabitatMath.RotationDue(c) then
			table.insert(due, c)
		end
	end
	table.sort(due, function(a: RotationCandidate, b: RotationCandidate): boolean
		return (a.age - a.life) > (b.age - b.life)
	end)
	local out: { string } = {}
	for i = 1, math.min(#due, Data.rotation.perTick) do
		table.insert(out, due[i].id)
	end
	return out
end

return HabitatMath
