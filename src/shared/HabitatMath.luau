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

-- Round 19B spacing (data/HabitatSpawns round19B) ---------------------------------------------------------------------------------

-- True when the species is designed to stand in groups (data socialSpecies); every other species is solo.
function HabitatMath.IsSocial(speciesId: string): boolean
	return Data.round19B.socialSpecies[speciesId] == true
end

-- The flat distance two of one species keep: the solo limit across habitat boundaries, the smaller social one between groups.
function HabitatMath.SeparationFor(speciesId: string): number
	return if HabitatMath.IsSocial(speciesId) then Data.round19B.socialSameSpeciesStuds else Data.round19B.minSameSpeciesStuds
end

-- Round 19B tutorial trainees: the first spot at or around (x, z) that keeps `minDist` from every position of the same species in `same`
-- (flat list x1,z1,..), searched outward in rings of `step` studs up to `maxReach` with `angles` points per ring. The spot itself when it is
-- already clear (a lone player never moves), and the spot itself when nothing is clear within reach (a trainee is never withheld).
function HabitatMath.ClearTraineeSpot(x: number, z: number, same: { number }, minDist: number, step: number, maxReach: number, angles: number): (number, number)
	if HabitatMath.SameSpeciesClear(x, z, same, minDist) then
		return x, z
	end
	local ring = step
	while ring <= maxReach do
		for k = 0, angles - 1 do
			local a = (k / angles) * math.pi * 2
			local cx, cz = x + math.cos(a) * ring, z + math.sin(a) * ring
			if HabitatMath.SameSpeciesClear(cx, cz, same, minDist) then
				return cx, cz
			end
		end
		ring += step
	end
	return x, z
end

-- Round 19C: the candidate spots for a tutorial trainee, nearest first: the point itself, then rings of `step` studs up to `maxReach`, each with
-- `angles` points (flat x, z pairs as { x, z }).
function HabitatMath.TraineeCandidates(x: number, z: number, step: number, maxReach: number, angles: number): { { number } }
	local list: { { number } } = { { x, z } }
	local ring = step
	while ring <= maxReach do
		for k = 0, angles - 1 do
			local a = (k / angles) * math.pi * 2
			table.insert(list, { x + math.cos(a) * ring, z + math.sin(a) * ring })
		end
		ring += step
	end
	return list
end

-- Round 19C: a spot is reachable on foot when a straight line from (fromX, fromZ) to (toX, toZ), sampled every `sample` studs, always has a
-- surface (`heightAt` answers nil over water, a prop or no ground) and never changes height by more than `maxStep` between samples.
function HabitatMath.WalkLineClear(fromX: number, fromZ: number, toX: number, toZ: number, sample: number, maxStep: number, heightAt: (number, number) -> number?): boolean
	local dx, dz = toX - fromX, toZ - fromZ
	local length = math.sqrt(dx * dx + dz * dz)
	local n = math.max(1, math.ceil(length / math.max(sample, 0.1)))
	local previous = heightAt(fromX, fromZ)
	if previous == nil then
		return false
	end
	for i = 1, n do
		local t = i / n
		local h = heightAt(fromX + dx * t, fromZ + dz * t)
		if h == nil or math.abs(h - previous) > maxStep then
			return false
		end
		previous = h
	end
	return true
end

-- Round 19C: a 5-point footprint (the centre and `half` studs to each side) is standing ground when `probe` answers a ground height at all five
-- (nil = not ground: a prop, water, a crate) and the heights differ by at most `spread`.
function HabitatMath.FootprintOk(x: number, z: number, half: number, spread: number, probe: (number, number) -> number?): boolean
	local lo, hi = math.huge, -math.huge
	for _, d in ipairs({ { 0, 0 }, { half, 0 }, { -half, 0 }, { 0, half }, { 0, -half } }) do
		local y = probe(x + d[1], z + d[2])
		if y == nil then
			return false
		end
		lo, hi = math.min(lo, y), math.max(hi, y)
	end
	return hi - lo <= spread
end

-- Round 19C: the trainee's spot on walkable ground. The first candidate (nearest the wreck point first) that is ground (`groundOk`) AND keeps the
-- same-species spacing; failing that the first that is ground alone (a trainee is guaranteed, so spacing yields to footing); nil when none is
-- ground, and the caller keeps the original spot. `groundOk` is injected: the server's raycast, a table in the spec.
function HabitatMath.ClearTraineeSpotGrounded(candidates: { { number } }, same: { number }, minDist: number, groundOk: (number, number) -> boolean): (number?, number?)
	local fallbackX: number? = nil
	local fallbackZ: number? = nil
	for _, c in ipairs(candidates) do
		if groundOk(c[1], c[2]) then
			if HabitatMath.SameSpeciesClear(c[1], c[2], same, minDist) then
				return c[1], c[2]
			end
			if fallbackX == nil then
				fallbackX, fallbackZ = c[1], c[2]
			end
		end
	end
	return fallbackX, fallbackZ
end

-- Round 19C: the anchor separation placement keeps for a species: the rule plus, under `margin`, two soft home radii (each wanderer may drift
-- `roamHome` toward the other, so the visible bodies still stay at least the rule apart).
function HabitatMath.PlacementSeparation(speciesId: string, margin: boolean): number
	local base = HabitatMath.SeparationFor(speciesId)
	return if margin then base + 2 * Data.round19B.roamHomeStuds else base
end

-- Round 19C: the roam radius a wanderer may use. Anchors keep the plain rule (`minDist`); a pair `d` apart can share d - minDist of drift, so each
-- wanderer's radius is the data radius, held to half of the slack to its nearest same-species neighbour: two radii never sum past the slack, so
-- the visible bodies stay at least `minDist` apart however tight the patches are. `distances` are the flat distances to every same-species neighbour.
function HabitatMath.RoamClamp(maxRoam: number, distances: { number }, minDist: number): number
	local roam = maxRoam
	for _, d in ipairs(distances) do
		roam = math.min(roam, (d - minDist) / 2)
	end
	return math.max(0, roam)
end

-- Round 19C: how many anchors of one species fit on `rows` at the plain placement separation, nothing else standing (greedy FindAnchor from a
-- fixed seed). The ceiling a species can ever stand at; a roll for a species already at it is not a deferral.
function HabitatMath.Capacity(rows: { Habitat }, kinds: { string }, species: string, tier: string, seed: number): number
	local state = seed * 7919 + 13
	local function rand(): number
		state = (state * 1103515245 + 12345) % 2147483648
		return state / 2147483648
	end
	local others: { Other } = {}
	for _ = 1, 200 do
		local x, z, row = HabitatMath.FindAnchor({
			rows = rows, kinds = kinds, species = species, tier = tier, others = others, limit = 99,
			ok = function(): boolean return true end, rand = rand,
		})
		if x == nil or z == nil or row == nil then
			break
		end
		table.insert(others, { species = species, tier = tier, x = x, z = z })
	end
	return #others
end

export type Standing19C = { id: string, species: string, x: number, z: number }
export type Violation = { a: string, b: string, species: string, distance: number }
-- Round 19C diagnostics: the nearest same-species pair distance among SOLO species (a social pair stands close by design), and every solo
-- pair closer than the rule (anchor distance; the rule is `minDist`). One pass over all pairs: the list is at most the wild cap.
function HabitatMath.SpacingViolations(list: { Standing19C }, minDist: number): (number, { Violation })
	local nearest = math.huge
	local out: { Violation } = {}
	for i = 1, #list - 1 do
		local a = list[i]
		if not HabitatMath.IsSocial(a.species) then
			for j = i + 1, #list do
				local b = list[j]
				if b.species == a.species then
					local d = math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
					nearest = math.min(nearest, d)
					if d < minDist then
						table.insert(out, { a = a.id, b = b.id, species = a.species, distance = d })
					end
				end
			end
		end
	end
	return nearest, out
end

-- How many of a species appear together: a social species by the tier's weights, a solo species always 1.
function HabitatMath.GroupSizeFor(speciesId: string, tier: string, roll: number): number
	return if HabitatMath.IsSocial(speciesId) then HabitatMath.GroupSize19B(tier, roll) else 1
end

-- A wanderer's offset (ox, oz) held inside its soft home radius: unchanged within radius x softShare, eased toward the radius beyond
-- that (a smooth saturation, so it never snaps), never past it. Returns the new offset.
function HabitatMath.SoftHome(ox: number, oz: number, radius: number, softShare: number): (number, number)
	local d = math.sqrt(ox * ox + oz * oz)
	local start = radius * softShare
	if d <= start or d < 1e-9 then
		return ox, oz
	end
	local span = radius - start
	local eased = start + span * (1 - math.exp(-(d - start) / math.max(span, 1e-6)))
	return ox / d * eased, oz / d * eased
end

export type Other = { species: string, tier: string, x: number, z: number, away: boolean? } -- a standing or reserved alien; `away` = reserved for one player (not counted toward a habitat's tier limit)

export type AnchorRequest = {
	rows: { Habitat }, -- every habitat row of the world
	kinds: { string }, -- the kinds the rolled species lives in
	species: string,
	tier: string,
	others: { Other }, -- every standing alien AND every anchor reserved earlier this tick
	limit: number, -- the most of this tier at one habitat (HabitatLimit)
	nearTo: { x: number, z: number }?, -- a group member: within clusterReachStuds of this (the first member), exempt from separation with it
	rowOnly: Habitat?, -- a group member stays in the first member's habitat
	ok: (number, number) -> boolean, -- engine rules: camp clearance, player distance, spawnable ground
	rand: () -> number,
	roamMargin: boolean?, -- Round 19C: keep the soft home radius of both wanderers on top of the separation (PlacementSeparation)
}

local function flat2(ax: number, az: number, bx: number, bz: number): number
	local dx, dz = ax - bx, az - bz
	return math.sqrt(dx * dx + dz * dz)
end

-- Round 19B: the anchor for one alien of the rolled species. Tries the habitats of its kinds in the tier's rings (fewest of the species
-- first, ties by ring preference), then any ring of the same kinds. Never another kind, never a point within the species' separation of
-- one of its own kind (across habitat boundaries) or within minSpacing of any alien or reservation. Returns x, z, the row and whether
-- a ring outside the tier's own was used; nil when every valid patch is full (the caller defers and logs, it never downgrades).
function HabitatMath.FindAnchor(req: AnchorRequest): (number?, number?, Habitat?, boolean)
	local sep = if req.roamMargin == true then HabitatMath.PlacementSeparation(req.species, true) else HabitatMath.SeparationFor(req.species) -- Round 19C: anchors keep the wanderers' drift too
	local social = HabitatMath.IsSocial(req.species)
	local taken: { number } = {}
	local same: { number } = {}
	for _, o in ipairs(req.others) do
		table.insert(taken, o.x)
		table.insert(taken, o.z)
		if o.species == req.species then
			table.insert(same, o.x)
			table.insert(same, o.z)
		end
	end
	local nx = if req.nearTo then req.nearTo.x else nil
	local nz = if req.nearTo then req.nearTo.z else nil
	local function ok(x: number, z: number): boolean
		if req.nearTo and flat2(x, z, req.nearTo.x, req.nearTo.z) > Data.clusterReachStuds then
			return false
		end
		-- only a social pair's members may stand within the limit of each other
		if not HabitatMath.SameSpeciesClear(x, z, same, sep, if social then nx else nil, if social then nz else nil) then
			return false
		end
		return req.ok(x, z)
	end
	local function search(candidates: { Habitat }): (number?, number?, Habitat?)
		local cands: { Candidate } = {}
		for i, row in ipairs(candidates) do
			local reach = row.radius + Data.minSpacingStuds
			local n = 0
			for _, o in ipairs(req.others) do
				if o.species == req.species and flat2(o.x, o.z, row.x, row.z) <= reach then
					n += 1
				end
			end
			cands[i] = { ring = row.ring, count = n }
		end
		local order = HabitatMath.RankHabitats(cands, req.tier, req.rand)
		for _, at in ipairs(order) do
			local row = candidates[at]
			local reach = row.radius + Data.minSpacingStuds
			local living, sameHere = 0, 0
			for _, o in ipairs(req.others) do
				local d = flat2(o.x, o.z, row.x, row.z)
				if d <= reach then
					if o.tier == req.tier and not o.away then
						living += 1
					end
					if o.species == req.species then
						sameHere += 1
					end
				end
			end
			if living < req.limit and HabitatMath.SpeciesCapAllows(sameHere) then
				local free = HabitatMath.FreePoints(row, taken, Data.minSpacingStuds, ok)
				if #free >= 2 then
					local pair = math.min(#free // 2, 1 + math.floor(req.rand() * (#free // 2)))
					return free[pair * 2 - 1], free[pair * 2], row
				end
			end
		end
		return nil, nil, nil
	end
	if req.rowOnly then
		local x, z, row = search({ req.rowOnly })
		return x, z, row, false
	end
	local rings = HabitatMath.RingsFor(req.rows, req.kinds, req.tier)
	local x, z, row = search(HabitatMath.Matching(req.rows, req.kinds, rings))
	if x then
		return x, z, row, false
	end
	x, z, row = search(HabitatMath.Matching(req.rows, req.kinds, { 1, 2, 3, 4 }))
	return x, z, row, x ~= nil
end

-- Diagnostics: each alien's distance to its nearest same-species neighbour (aliens alone of their species are left out); the minimum
-- and the median, or 0, 0 when none has a mate.
function HabitatMath.NearestSameStats(list: { Other }): (number, number)
	local ds: { number } = {}
	for i, a in ipairs(list) do
		local best = math.huge
		for j, b in ipairs(list) do
			if i ~= j and a.species == b.species then
				best = math.min(best, flat2(a.x, a.z, b.x, b.z))
			end
		end
		if best < math.huge then
			table.insert(ds, best)
		end
	end
	if #ds == 0 then
		return 0, 0
	end
	table.sort(ds)
	local mid = #ds // 2
	local median = if #ds % 2 == 1 then ds[mid + 1] else (ds[mid] + ds[mid + 1]) / 2
	return ds[1], median
end

-- "Mossbop=3,Puffpuff=1" sorted by id, and the ids in `eligible` with none standing (sorted).
function HabitatMath.Population(list: { Other }, eligible: { string }): (string, { string })
	local counts: { [string]: number } = {}
	for _, o in ipairs(list) do
		counts[o.species] = (counts[o.species] or 0) + 1
	end
	local ids: { string } = {}
	for id in pairs(counts) do
		table.insert(ids, id)
	end
	table.sort(ids)
	local parts: { string } = {}
	for _, id in ipairs(ids) do
		table.insert(parts, ("%s=%d"):format(id, counts[id]))
	end
	local missing: { string } = {}
	for _, id in ipairs(eligible) do
		if counts[id] == nil then
			table.insert(missing, id)
		end
	end
	table.sort(missing)
	return table.concat(parts, ","), missing
end

-- Running mean after one more sample.
function HabitatMath.MeanAdd(mean: number, count: number, sample: number): (number, number)
	return (mean * count + sample) / (count + 1), count + 1
end

return HabitatMath
