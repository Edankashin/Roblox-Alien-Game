--!strict
-- tools/studio/spawn_audit.luau: paste into Studio's SERVER context (Play mode, command bar or the MCP execute_luau in the server). It
-- RETURNS a report string; it changes nothing. Round 19A: shows whether the standing tier mix tracks the approved roll weights and whether
-- any habitat is "guaranteed" a Rare. Reads Workspace.World.Wild (one part per wild alien, attributes SpeciesId, Tier, Habitat,
-- HabitatKind, HabitatRing, ReservedFor) and the counters the Spawner publishes there (HabitatRows, HabitatPlaced, HabitatRingFallback,
-- HabitatNoKind, HabitatNoHabitat, HabitatNoHabitat_<Tier>, HabitatQuotaRedraw, HabitatQuotaFallback, HabitatRotated).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Tiers = require(Shared.data.Tiers)
local HabitatData = require(Shared.data.HabitatSpawns)
local HabitatMath = require(Shared.HabitatMath)

local out: { string } = {}
local function line(s: string)
	table.insert(out, s)
end

local world = Workspace:FindFirstChild("World")
local wild = if world then world:FindFirstChild("Wild") else nil
if not wild then
	return "spawn_audit: Workspace.World.Wild not found (run in Play mode, server context)"
end

local rows = HabitatMath.For(1) or {}
local byId: { [string]: HabitatMath.Habitat } = {}
for _, row in ipairs(rows) do
	byId[row.id] = row
end
local from = HabitatData.quota.rareOrBetterFrom

type Alien = { species: string, tier: string, habitat: string?, kind: string?, ring: number?, dist: number?, reserved: boolean }
local aliens: { Alien } = {}
for _, part in ipairs(wild:GetChildren()) do
	if part:IsA("BasePart") then
		local habitat = part:GetAttribute("Habitat") :: string?
		local row = if habitat then byId[habitat] else nil
		local dist: number? = nil
		if row then
			local dx, dz = part.Position.X - row.x, part.Position.Z - row.z
			dist = math.sqrt(dx * dx + dz * dz)
		end
		table.insert(aliens, {
			species = tostring(part:GetAttribute("SpeciesId") or part.Name),
			tier = tostring(part:GetAttribute("Tier") or "?"),
			habitat = habitat,
			kind = part:GetAttribute("HabitatKind") :: string?,
			ring = part:GetAttribute("HabitatRing") :: number?,
			dist = dist,
			reserved = part:GetAttribute("ReservedFor") ~= nil,
		})
	end
end

local wildOnly: { Alien } = {}
for _, a in ipairs(aliens) do
	if not a.reserved then
		table.insert(wildOnly, a)
	end
end
local total = #wildOnly
line(("WILD %d (plus %d reserved), habitat rows %d, worldCap %d"):format(total, #aliens - total, #rows, HabitatData.worldCap))

-- by tier: actual vs expected (the roll weights x total; Common is the remainder), with the quota
local counts: { [string]: number } = {}
local bySpecies: { [string]: number } = {}
local tierList: { string } = {}
for _, a in ipairs(wildOnly) do
	counts[a.tier] = (counts[a.tier] or 0) + 1
	bySpecies[a.species] = (bySpecies[a.species] or 0) + 1
	table.insert(tierList, a.tier)
end
local shares: { [string]: number } = {}
for _, tier in ipairs(Tiers.Order) do
	shares[tier] = Tiers.Tiers[tier].share
end
local quotas = HabitatMath.Quotas(shares, Tiers.Order, HabitatData.worldCap, HabitatData.quota.headroom, 0)
local rareUpQuota = HabitatMath.RareUpQuota(shares, Tiers.Order, from, HabitatData.worldCap, HabitatData.quota.headroom, 0, #rows, HabitatData.quota.maxRareHabitatShare)
line("TIER   actual  actual%  expected%(roll)  quota")
local rareUp = 0
for _, tier in ipairs(Tiers.Order) do
	local n = counts[tier] or 0
	local expected = if tier == "Common" then 100 - (function(): number
		local s = 0
		for _, t in ipairs(Tiers.Order) do
			if t ~= "Common" then
				s += shares[t]
			end
		end
		return s
	end)() else shares[tier]
	if HabitatMath.IsRareUp(Tiers.Order, from, tier) then
		rareUp += n
	end
	line(("%-9s %3d  %5.1f   %5.1f   %s"):format(tier, n, if total > 0 then 100 * n / total else 0, expected, if tier == "Common" then "none" else tostring(quotas[tier])))
end
line(("RARE-OR-BETTER %d of %d = %.1f%% (roll weights give %.1f%%), quota %d"):format(rareUp, total, if total > 0 then 100 * rareUp / total else 0,
	(shares.Rare + shares.Epic + shares.Legendary), rareUpQuota))

local names: { string } = {}
for id in pairs(bySpecies) do
	table.insert(names, id)
end
table.sort(names)
local parts: { string } = {}
for _, id in ipairs(names) do
	table.insert(parts, ("%s %d"):format(id, bySpecies[id]))
end
line("BY SPECIES " .. table.concat(parts, ", "))

-- per habitat
local occupants: { [string]: { Alien } } = {}
local away = 0
for _, a in ipairs(wildOnly) do
	if a.habitat then
		occupants[a.habitat] = occupants[a.habitat] or {}
		table.insert(occupants[a.habitat], a)
	else
		away += 1
	end
end
local holdingRare, occupied = 0, 0
line("HABITATS (id kind ring: tiers)")
for _, row in ipairs(rows) do
	local list = occupants[row.id] or {}
	local tiers: { string } = {}
	local hasRare = false
	for _, a in ipairs(list) do
		table.insert(tiers, a.species .. ":" .. a.tier)
		if HabitatMath.IsRareUp(Tiers.Order, from, a.tier) then
			hasRare = true
		end
	end
	if #list > 0 then
		occupied += 1
	end
	if hasRare then
		holdingRare += 1
	end
	line(("  %s %s r%d: %s%s"):format(row.id, row.kind, row.ring, if #tiers > 0 then table.concat(tiers, ", ") else "(empty)", if hasRare then "  [RARE+]" else ""))
end
line(("HABITATS holding a Rare or better: %d of %d = %.0f%% (limit %.0f%%); occupied %d; wild aliens with no habitat %d"):format(
	holdingRare, #rows, if #rows > 0 then 100 * holdingRare / #rows else 0, 100 * HabitatData.quota.maxRareHabitatShare, occupied, away))

-- distance from each alien to its habitat centre
local far = 0
local maxRatio = 0
line("DISTANCE to habitat centre (studs, radius)")
for _, a in ipairs(wildOnly) do
	local row = if a.habitat then byId[a.habitat] else nil
	if row and a.dist then
		local ratio = a.dist / math.max(row.radius, 1)
		maxRatio = math.max(maxRatio, ratio)
		if a.dist > row.radius then
			far += 1
		end
		line(("  %s %s %s %.1f / %.0f%s"):format(a.species, a.tier, row.id, a.dist, row.radius, if a.dist > row.radius then "  OUTSIDE" else ""))
	end
end
line(("aliens outside their habitat radius: %d, farthest %.2f x radius"):format(far, maxRatio))

-- counters the Spawner publishes
line("SPAWNER COUNTERS")
local keys: { string } = {}
for key in pairs(wild:GetAttributes()) do
	if string.sub(key, 1, 7) == "Habitat" then
		table.insert(keys, key)
	end
end
table.sort(keys)
for _, key in ipairs(keys) do
	line(("  %s = %s"):format(key, tostring(wild:GetAttribute(key))))
end
return table.concat(out, "\n")
