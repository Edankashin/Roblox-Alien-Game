--!strict
-- ServerScriptService.Server.Services.Spawner: keeps wild aliens around every player.
-- Each wild alien is a lightweight record here plus one anchored Part under Workspace.World.Wild
-- carrying attributes (SpeciesId, Tier, Overlay, Size, Variant, SpawnId, Condition, Biome, and ReservedFor when one
-- player alone may catch it). No Humanoids, no server animation: the client bobs and labels them. The
-- server owns which species exist where and when, so the tier roll, the overlay roll, the size roll
-- (Shared/data/Sizes: a band id the catch carries into the record and its Scrap), the catch variant
-- (Shared/data/CatchVariants: the species' own, else this world's, else Standard) and the
-- condition gating all live here. A spawn's biome is the one its landing point is in (Shared/Biomes),
-- so the Forest grove and the Cave get their own tables. Conditions are a set (WorldClock.GetConditions:
-- the special weather while it runs, plus Night or Day), so a rainy night offers both Rain and Night
-- species. The tier roll uses the highest luck (Buffs.Luck) among the players within SpawnRadius of
-- the spawn point, so standing next to a lucky friend makes everyone's spawns better. During a Meteor
-- Shower (Events.IsShowerActive) the Cosmic tier, 0 in the Tiers data, gets Config.ShowerCosmicShare
-- percent times luck, taken out of the Common remainder like every other tier; chooseSpecies falls
-- back down the tiers in a biome with no Cosmic available. The Alien of the Week and the week's overlay are
-- decided here from Weekly: in the drop's world a share of spawns (data/Weekly SpawnChance) is that species in
-- any biome with no tier roll, and while the week's weather shows a share (OverlayChance) carries the week's
-- overlay in place of the usual overlay roll. The weekly species is exempt from the condition despawn, so a
-- limited one (Quest, Night) stays for its week. The running season (Seasons) is decided the same way, before the
-- weekly: in its event worlds a share of spawns (SpawnChance) is one of its event species in any biome and a share
-- (ReturnChance) is a species it brings back (the Vault Rotation) in its own world, both with no tier roll, and
-- the event overlay rolls (OverlayChance, percent, whatever the weather) before the week's. Event and returning
-- species are exempt from the condition despawn too, so a Night alien stays through the day while its season runs.
-- The launch overlay (data/Overlays LaunchWindow, Shared/OverlayMath) rolls first of all on a wild spawn, inside its
-- dated window only; it never rolls through RollOverlay, so no bought or hatched alien can carry it.
-- Placed spawns (SpawnAt: the Warden the Field Notes horn summons) skip the density, weather and cull
-- rules and live on their own lifetime; Quests hears every removal through OnRemoved. A server-wide ceiling
-- (Config.SpawnMaxWild) stops the top-up once that many wild spawns are alive, however spread out the players are; a
-- placed (reserved) spawn neither counts toward it nor is blocked by it. The top-up places one spawn per player per
-- pass, so at the ceiling every player still gets a share of what is free.
-- The home planet (Place.IsHome, world 0) has no wild: Start runs no tick there, so nothing ever spawns.
-- On a generated world (Meadow.GetGrid) a spawn never lands in water or under a bridge (Meadow.IsSpawnable), and the world's rare
-- spots (its most beautiful places: the lookout, the waterfall nook, the crystal grotto...) take Config.RareSpotShare of the top-ups
-- near them, one alien at a time, rolling the tier with luck times the spot's luck.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.types.Types)
local Config = require(Shared.data.Config)
local Tiers = require(Shared.data.Tiers)
local LuckMath = require(Shared.LuckMath)
local Species = require(Shared.data.Species)
local Spawns = require(Shared.data.Spawns)
local OverlayMath = require(Shared.OverlayMath)
local WeeklyData = require(Shared.data.Weekly)
local Sizes = require(Shared.data.Sizes)
local CatchVariants = require(Shared.data.CatchVariants)
local Worlds = require(Shared.data.Worlds)
local Biomes = require(Shared.Biomes)
local Flags = require(Shared.data.Flags)
local HabitatMath = require(Shared.HabitatMath) -- Round 19A (Flags.Round19A): habitat-tied spawning
local HabitatData = require(Shared.data.HabitatSpawns)
local SafetyData = require(Shared.data.SpawnSafety) -- Round 19C: spacing margin and diagnostics
local Place = require(Shared.Place)
local WorldContainer = require(Shared.WorldContainer)
local WorldGrid = require(Shared.WorldGrid)
local WorldClock = require(script.Parent.WorldClock)
local Meadow = require(script.Parent.Meadow)
local Buffs = require(script.Parent.Buffs)
local WorldRules = require(script.Parent.WorldRules)
local Events = require(script.Parent.Events)
local Weekly = require(script.Parent.Weekly)
local Seasons = require(script.Parent.Seasons)

local Spawner = {}

export type WildSpawn = {
	spawnId: string,
	species: string,
	tier: Types.Tier,
	overlay: Types.Overlay,
	size: string, -- the size band id (Shared/data/Sizes), rolled once when it spawns
	variant: string, -- the CatchVariants row id its encounter runs: the species' variant, else this world's, else Standard
	condition: Types.Condition, -- the condition it needs; "Any" never despawns for weather
	biome: Types.Biome, -- where it landed; its species came from this biome's table
	position: Vector3,
	part: Part,
	reservedFor: number?, -- UserId of the one player who may catch it (a summoned Warden); nil for wild spawns
	bornAt: number, -- os.clock() when it appeared (Round 19A rotation)
	lifeSeconds: number, -- its rotation lifetime (data/HabitatSpawns rotation, jittered), used only under habitats
	timed: boolean?, -- placed by SpawnAt with its own lifetime (a dev /spawn): that lifetime ends it, not its condition
}

-- "retreat" is a despawn the caller asked for (a reserved encounter was abandoned), so a listener can tell.
export type RemoveReason = "caught" | "fled" | "despawn" | "cull" | "retreat"

type PendingRespawn = { position: Vector3, readyAt: number }
type Presence = { player: Player, position: Vector3 } -- a player with a character this tick

local SHAPES: { [string]: Enum.PartType } = {
	Ball = Enum.PartType.Ball,
	Block = Enum.PartType.Block,
	Cylinder = Enum.PartType.Cylinder,
}
local PLACEMENT_ATTEMPTS = 12
local BASE_SIZE = 2 -- studs across at placeholder scale 1; also the nominal size a point is seated with before the species is known

local rng = Random.new()
local spawns: { [string]: WildSpawn } = {}
local pending: { PendingRespawn } = {}
local wildFolder: Instance? = nil
local removedListeners: { (WildSpawn, RemoveReason) -> () } = {} -- Quests tracks the Warden through these

-- Round 19A (Flags.Round19A, World 1): the habitat rows of the new ground (Shared/HabitatMath.For; nil when the ground module or its
-- Habitats field is absent, then today's placement runs), the wild cap that grows with the playable area, and the counters the
-- diagnostic attributes on Workspace.World.Wild report (HabitatRows, HabitatPlaced, HabitatRingFallback, HabitatNoKind, HabitatNoHabitat).
local habitatRows: { HabitatMath.Habitat }? = nil
local habitatLooked = false
local standingQuota: (string) -> number
local diag: { [string]: number } = { Placed = 0, RingFallback = 0, NoKind = 0, NoHabitat = 0, QuotaRedraw = 0, QuotaFallback = 0, Rotated = 0, BiomeRetry = 0, Deferred = 0 }
-- Round 19B spacing: anchors chosen but not yet seated (so two records made in one batch never take the same or an adjacent anchor), the aliens
-- in an active encounter (never rotated away), the times slots were freed (mean spawn delay) and that delay's running mean.
local reservedAnchors: { HabitatMath.Other } = {}
local engaged: { [string]: boolean } = {}
local freedAt: { number } = {}
local delayMean, delayCount = 0, 0
local noHabitatByTier: { [string]: number } = {} -- skipped rolls by the tier of the species rolled

local function habitatsOn(): boolean
	return Flags.Round19A and Flags.Round18 and Place.WorldId() == 1
end

-- Round 19B (Flags.Round19B, needs the habitats): mixed habitats, same-species limits, variety and outward ring preference.
local function r19b(): boolean
	return Flags.Round19B and habitatsOn()
end

local function habitats(): { HabitatMath.Habitat }?
	if not habitatsOn() then
		return nil
	end
	if not habitatLooked then
		habitatLooked = true
		habitatRows = HabitatMath.For(Place.WorldId())
	end
	return habitatRows
end

local function wildCap(): number
	if habitatsOn() and habitats() ~= nil then
		return HabitatData.worldCap -- the map is filled habitat by habitat, not by a density round the player
	end
	return HabitatMath.ScaledCap(Config.SpawnMaxWild, habitatsOn())
end

-- Workspace.World.Wild: a Persistent Model (Shared/WorldContainer), so every spawn part reaches every client whatever the streaming radius.
local function folder(): Instance
	if wildFolder then
		return wildFolder
	end
	local wild = WorldContainer.Get(Workspace:WaitForChild("World"), "Wild")
	wildFolder = wild
	return wild
end

-- Luck scales every share above Common; Common takes what is left (or 0 if luck pushes past 100%).
-- Cosmic has no wild share of its own: it spawns only while a Meteor Shower runs (Config.ShowerCosmicShare).
local tierShares: { [string]: number } = {}
for _, tier in ipairs(Tiers.Order) do
	tierShares[tier] = Tiers.Tiers[tier].share
end

-- The tier roll: Shared/LuckMath.TierWeights is the rule (tests/LuckMath.spec.luau proves luck scales shares, never adds points).
local function rollTier(luck: number): string
	local cosmicShare = if Events.IsShowerActive() then Config.ShowerCosmicShare else 0
	local weights, total = LuckMath.TierWeights(tierShares, Tiers.Order, luck, Config.LuckCap, cosmicShare)
	local roll = rng:NextNumber(0, total)
	local acc = 0
	for _, tier in ipairs(Tiers.Order) do
		acc += weights[tier]
		if roll < acc then
			return tier
		end
	end
	return "Common"
end

-- The biome's "Any" list plus the list of every condition active right now.
local function availableSpecies(biome: Types.Biome, conditions: { Types.Condition }): { string }
	local table_ = Spawns.Biomes[biome]
	local out: { string } = {}
	if not table_ then
		return out
	end
	for _, id in ipairs(table_.Any or {}) do
		table.insert(out, id)
	end
	for _, condition in ipairs(conditions) do
		if condition ~= "Any" then
			for _, id in ipairs(table_[condition] or {}) do
				table.insert(out, id)
			end
		end
	end
	return out
end

-- Choose a species of the rolled tier that can appear in the biome now; fall back down the tier order
-- if none can.
-- Round 19B: among eligible species of a tier, the one with the most standing in the world is weighted down (HabitatMath.VarietyWeight).
-- Without the flag: the uniform pick as before.
local function pickVariety(candidates: { Types.SpeciesDef }): Types.SpeciesDef
	if not r19b() or #candidates == 1 then
		return candidates[rng:NextInteger(1, #candidates)]
	end
	local standing: { [string]: number } = {}
	for _, spawn in pairs(spawns) do
		if not spawn.reservedFor then
			standing[spawn.species] = (standing[spawn.species] or 0) + 1
		end
	end
	local k = HabitatData.round19B.varietyK
	local weights: { number } = {}
	for i, def in ipairs(candidates) do
		weights[i] = HabitatMath.VarietyWeight(1, standing[def.id] or 0, k)
	end
	return candidates[HabitatMath.PickWeighted(weights, rng:NextNumber())]
end

local function chooseSpecies(biome: Types.Biome, tier: string, conditions: { Types.Condition }): Types.SpeciesDef?
	local available = availableSpecies(biome, conditions)
	local tierIndex = table.find(Tiers.Order, tier) or 1
	for index = tierIndex, 1, -1 do
		local wanted = Tiers.Order[index]
		local candidates: { Types.SpeciesDef } = {}
		for _, id in ipairs(available) do
			local def = Species.ById[id]
			if def and def.tier == wanted then
				table.insert(candidates, def)
			end
		end
		if #candidates > 0 then
			return pickVariety(candidates)
		end
	end
	return nil
end

local function rollOverlay(): Types.Overlay
	return OverlayMath.Pick(rng:NextNumber(0, 100))
end

-- A weighted pick over the Sizes bands in roll order (their odds sum to 100); luck does not touch it.
local function rollSize(): string
	local roll = rng:NextNumber(0, 100)
	local acc = 0
	for _, band in ipairs(Sizes.Bands) do
		acc += band.odds
		if roll < acc then
			return band.id
		end
	end
	return Sizes.Default
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	if not character then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

local function flatDistance(a: Vector3, b: Vector3): number
	local dx, dz = a.X - b.X, a.Z - b.Z
	return math.sqrt(dx * dx + dz * dz)
end

local function tooCloseToOthers(position: Vector3): boolean
	for _, spawn in pairs(spawns) do
		if flatDistance(spawn.position, position) < Config.SpawnMinSeparation then
			return true
		end
	end
	return false
end

-- A random walkable point within SpawnRadius of `around`, clear of the camp pad and other spawns. The
-- caller re-seats Y once it knows the species; separation is judged on the flat distance only.
local function findPosition(around: Vector3, size: number): Vector3?
	local half = Meadow.GetHalfSize() - 2
	local floorTop = Meadow.GetFloorTop()
	local campClear = Meadow.GetCampRadius() + Config.SpawnCampClearance
	for _ = 1, PLACEMENT_ATTEMPTS do
		local angle = rng:NextNumber(0, math.pi * 2)
		-- Even over the ring between SpawnMinDistanceFromPlayer and SpawnRadius (the sqrt keeps it from bunching inward). A clamp of
		-- the disc's draw instead put one spawn in nine on the inner edge once that edge moved out to 30 studs (2026-11-14).
		local inner = math.min(Config.SpawnMinDistanceFromPlayer, Config.SpawnRadius)
		local outer = Config.SpawnRadius
		local radius = math.sqrt(inner * inner + rng:NextNumber() * (outer * outer - inner * inner))
		local x = math.clamp(around.X + math.cos(angle) * radius, -half, half)
		local z = math.clamp(around.Z + math.sin(angle) * radius, -half, half)
		local position = Vector3.new(x, floorTop + Config.WildHoverStuds + size / 2, z)
		if math.sqrt(x * x + z * z) >= campClear and not tooCloseToOthers(position) and Meadow.IsSpawnable(position) then
			return position
		end
	end
	return nil
end

-- The highest luck among the players within SpawnRadius of `around`. The player being topped up is
-- always one of them (distance 0), so this is at least their own.
local function publishDiag()
	local wild = wildFolder
	if wild then
		wild:SetAttribute("HabitatRows", if habitatRows then #habitatRows else 0)
		wild:SetAttribute("HabitatPlaced", diag.Placed)
		wild:SetAttribute("HabitatRingFallback", diag.RingFallback)
		wild:SetAttribute("HabitatNoKind", diag.NoKind)
		wild:SetAttribute("HabitatNoHabitat", diag.NoHabitat)
		wild:SetAttribute("HabitatQuotaRedraw", diag.QuotaRedraw) -- a roll for a full tier drawn again among the tiers with room
		wild:SetAttribute("HabitatQuotaFallback", diag.QuotaFallback)
		wild:SetAttribute("HabitatRotated", diag.Rotated)
		wild:SetAttribute("HabitatBiomeRetry", diag.BiomeRetry) -- a Common or Uncommon roll moved to another habitat biome instead of falling a tier
		for tier, n in pairs(noHabitatByTier) do
			wild:SetAttribute("HabitatNoHabitat_" .. tier, n)
		end
		if r19b() then
			local list: { HabitatMath.Standing } = {}
			for _, spawn in pairs(spawns) do
				local habitat = spawn.part:GetAttribute("Habitat")
				local ring = spawn.part:GetAttribute("HabitatRing")
				if type(habitat) == "string" and type(ring) == "number" then
					table.insert(list, { species = spawn.species, ring = ring, habitat = habitat })
				end
			end
			local byRing, maxSame = HabitatMath.Diagnostics(list)
			wild:SetAttribute("HabitatSpeciesByRing", byRing) -- distinct species standing per ring
			wild:SetAttribute("HabitatMaxSameSpecies", maxSame) -- most of one species at one habitat
			wild:SetAttribute("HabitatDeferred", diag.Deferred) -- rolls deferred because no valid free patch was left (never downgraded)
			local flatList: { HabitatMath.Other } = {}
			for _, spawn in pairs(spawns) do
				if spawn.reservedFor == nil then
					table.insert(flatList, { species = spawn.species, tier = spawn.tier :: string, x = spawn.position.X, z = spawn.position.Z })
				end
			end
			local soloList: { HabitatMath.Other } = {} -- the nearest-neighbour rule is about solo species (a social pair stands close by design)
			for _, o in ipairs(flatList) do
				if not HabitatMath.IsSocial(o.species) then
					table.insert(soloList, o)
				end
			end
			local nMin, nMedian = HabitatMath.NearestSameStats(soloList)
			wild:SetAttribute("HabitatNearestSameMin", nMin)
			wild:SetAttribute("HabitatNearestSameMedian", nMedian)
			local eligible: { string } = {}
			local conditions = WorldClock.GetConditions()
			for id in pairs(HabitatData.homes) do
				local sp = Species.ById[id]
				if sp and (sp.condition == "Any" or table.find(conditions, sp.condition) ~= nil) then
					table.insert(eligible, id)
				end
			end
			local population, missing = HabitatMath.Population(flatList, eligible)
			wild:SetAttribute("HabitatPopulation", population)
			wild:SetAttribute("HabitatMissing", table.concat(missing, ","))
			wild:SetAttribute("HabitatSpawnDelayMean", delayMean) -- seconds from a slot freeing to the next alien seated
		end
	end
end

-- Round 19C: same-species spacing diagnostics on Workspace.World.Wild, refreshed every SafetyData.Spacing.DiagSeconds: SpacingMinSeen (the smallest
-- solo same-species pair distance seen since start, -1 before any pair), SpacingNearestNow, SpacingViolations (distinct pairs ever seen closer than
-- the 28-stud rule, after any roam, respawn or night roll; a pair counts once), SpacingLastSpecies and SpacingLastAt (os.time of the last).
-- Round 19C: each same-species wanderer's roam radius is clamped to half the slack to its nearest neighbour (HabitatMath.RoamClamp), written on
-- the part as RoamHome (client WildBehavior reads it), so tight patches stay legal without a margin that would remove anchors.
local function refreshRoam(speciesId: string)
	local same: { WildSpawn } = {}
	for _, spawn in pairs(spawns) do
		if spawn.species == speciesId then
			table.insert(same, spawn)
		end
	end
	local rule = HabitatData.round19B.minSameSpeciesStuds
	for _, a in ipairs(same) do
		local dists: { number } = {}
		for _, b in ipairs(same) do
			if b ~= a then
				table.insert(dists, flatDistance(a.position, b.position))
			end
		end
		local roam = HabitatMath.RoamClamp(HabitatData.round19B.roamHomeStuds, dists, if HabitatMath.IsSocial(speciesId) then 0 else rule)
		if a.part:GetAttribute("RoamHome") ~= roam then
			a.part:SetAttribute("RoamHome", roam)
		end
	end
end

local capacityCache: { [string]: number } = {}
local function capacityOf(def: Types.SpeciesDef): number
	local cached = capacityCache[def.id]
	if cached == nil then
		local rows = habitats()
		local kinds = HabitatMath.KindsOf19B(def.id)
		cached = 0
		if rows and kinds then
			for seed = 1, 3 do
				cached = math.max(cached :: number, HabitatMath.Capacity(rows, kinds, def.id, def.tier, seed))
			end
		end
		capacityCache[def.id] = cached
	end
	return cached :: number
end
local deferredPrinted, deferredAtCap = 0, 0

local spacingMin = math.huge
local spacingViolations = 0
local spacingLastSpecies = ""
local spacingLastAt = 0
local spacingCounted: { [string]: boolean } = {}
local function publishSpacing()
	local wild = wildFolder
	if not wild then
		return
	end
	local list: { HabitatMath.Standing19C } = {}
	for id, spawn in pairs(spawns) do
		table.insert(list, { id = id, species = spawn.species, x = spawn.position.X, z = spawn.position.Z })
	end
	local nearest, found = HabitatMath.SpacingViolations(list, HabitatData.round19B.minSameSpeciesStuds)
	spacingMin = math.min(spacingMin, nearest)
	local still: { [string]: boolean } = {}
	for _, v in ipairs(found) do
		local key = if v.a < v.b then v.a .. "|" .. v.b else v.b .. "|" .. v.a
		still[key] = true
		if not spacingCounted[key] then
			spacingViolations += 1
			spacingLastSpecies = v.species
			spacingLastAt = os.time()
			warn(("[Spawner] spacing: two %s %.1f studs apart (rule %d)"):format(v.species, v.distance, HabitatData.round19B.minSameSpeciesStuds))
		end
	end
	spacingCounted = still -- a pair that parted or left is forgotten, so it counts again if it returns
	wild:SetAttribute("SpacingMinSeen", if spacingMin == math.huge then -1 else spacingMin)
	wild:SetAttribute("SpacingNearestNow", if nearest == math.huge then -1 else nearest)
	wild:SetAttribute("SpacingViolations", spacingViolations)
	wild:SetAttribute("SpacingLastSpecies", spacingLastSpecies)
	wild:SetAttribute("SpacingLastAt", spacingLastAt)
end

local function luckAround(around: Vector3, present: { Presence }): number
	local best = 1
	for _, entry in ipairs(present) do
		if flatDistance(entry.position, around) <= Config.SpawnRadius then
			best = math.max(best, Buffs.Luck(entry.player))
		end
	end
	return best
end

-- Seats one wild part at a flat point (Y re-read from the surface there) and records it. The caller
-- has already chosen the species, the overlay and the size band; the catch variant is resolved here from the
-- species row, then the world, then the default. Everything the client reads is an attribute on the
-- part. A reservedFor UserId is written as the ReservedFor attribute so the client can label it.
local function place(def: Types.SpeciesDef, flat: Vector3, overlay: Types.Overlay, sizeBand: string, reservedFor: number?, habitat: HabitatMath.Habitat?): WildSpawn
	local biome: Types.Biome = Biomes.At(flat)
	local size = BASE_SIZE * def.placeholder.scale
	local position = Vector3.new(flat.X, Meadow.GetSurfaceTop(flat) + Config.WildHoverStuds + size / 2, flat.Z)
	local spawnId = HttpService:GenerateGUID(false)

	-- the catch variant: the species' own, else this world's, else Standard; an unknown id falls back to Standard
	local variant: string = def.variant or Worlds[Place.WorldId()].catchVariant or CatchVariants.Default
	if not CatchVariants.Rows[variant] then
		warn(("Spawner: species %s names unknown catch variant %s; using %s"):format(def.id, variant, CatchVariants.Default))
		variant = CatchVariants.Default
	end

	local part = Instance.new("Part")
	part.Name = def.id
	part.Shape = SHAPES[def.placeholder.shape] or Enum.PartType.Ball
	part.Size = Vector3.one * size
	local cframe = CFrame.new(position)
	if def.placeholder.shape == "Cylinder" then
		cframe = cframe * CFrame.Angles(0, 0, math.rad(90)) -- stand it upright
	end
	part.CFrame = cframe
	part.Color = Color3.fromHex(def.placeholder.color)
	part.Material = Enum.Material.SmoothPlastic
	local glow = def.placeholder.glow
	if glow then
		-- a placeholder that must read at night (Mags in World 3's always-dark streets): Neon, with a small light of its own colour
		part.Material = Enum.Material.Neon
		local light = Instance.new("PointLight")
		light.Color = part.Color
		light.Range = glow.range
		light.Brightness = glow.brightness
		light.Parent = part
	end
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = true -- the client taps aliens by raycast
	part.CastShadow = false
	part:SetAttribute("SpeciesId", def.id)
	part:SetAttribute("Tier", def.tier)
	part:SetAttribute("Overlay", overlay)
	part:SetAttribute("Size", sizeBand)
	part:SetAttribute("Variant", variant)
	part:SetAttribute("SpawnId", spawnId)
	part:SetAttribute("Condition", def.condition)
	part:SetAttribute("Biome", biome)
	if reservedFor then
		part:SetAttribute("ReservedFor", reservedFor)
	end
	if habitat then
		part:SetAttribute("Habitat", habitat.id)
		part:SetAttribute("HabitatKind", habitat.kind)
		part:SetAttribute("HabitatRing", habitat.ring)
	end
	part.Parent = folder()

	local spawn: WildSpawn = {
		spawnId = spawnId,
		species = def.id,
		tier = def.tier,
		overlay = overlay,
		size = sizeBand,
		variant = variant,
		condition = def.condition,
		biome = biome,
		position = position,
		part = part,
		reservedFor = reservedFor,
		bornAt = os.clock(),
		lifeSeconds = HabitatMath.Lifetime(def.tier, rng:NextNumber()),
	}
	spawns[spawnId] = spawn
	return spawn
end

-- A point inside a rare spot near `around` (Config.RareSpotShare of the time, and only a spot with no alien in it yet), or nil. The
-- generated worlds name their spots (Meadow.GetGrid); a flat placeholder world has none.
local function spotPosition(around: Vector3): Vector3?
	local grid = Meadow.GetGrid()
	if grid == nil or rng:NextNumber() >= Config.RareSpotShare then
		return nil
	end
	local near = WorldGrid.SpotsNear(grid, around.X, around.Z, Config.SpawnRadius)
	if #near == 0 then
		return nil
	end
	local spot = near[rng:NextInteger(1, #near)]
	local angle = rng:NextNumber(0, math.pi * 2)
	local radius = spot.radius * Config.RareSpotInset * math.sqrt(rng:NextNumber())
	local position = Vector3.new(spot.x + math.cos(angle) * radius, 0, spot.z + math.sin(angle) * radius)
	for _, other in pairs(spawns) do
		if flatDistance(other.position, Vector3.new(spot.x, 0, spot.z)) <= spot.radius then
			return nil -- one alien at a time in a spot
		end
	end
	if not Meadow.IsSpawnable(position) then
		return nil
	end
	return position
end

-- The overlay a wild spawn carries: the launch window first, then the season's, then the week's, else the usual roll.
local function chooseOverlay(): Types.Overlay
	local overlay: Types.Overlay
	local seasonOverlay, seasonOverlayChance = Seasons.OverlayActive()
	local weeklyOverlay = Weekly.OverlayActive()
	local now = os.time()
	local launchOverlay: Types.Overlay? = nil
	if OverlayMath.LaunchActive(now) then -- the roll is drawn only while the window is open
		launchOverlay = OverlayMath.LaunchPick(now, rng:NextNumber(0, 100))
	end
	if launchOverlay then
		overlay = launchOverlay
	elseif seasonOverlay and rng:NextNumber(0, 100) < seasonOverlayChance then
		overlay = seasonOverlay :: Types.Overlay
	elseif weeklyOverlay and rng:NextNumber(0, 100) < WeeklyData.OverlayChance then
		overlay = weeklyOverlay :: Types.Overlay
	else
		overlay = rollOverlay()
	end
	return overlay
end

-- Live wild spawns on the server; a reserved spawn (a summoned Warden, a trainee) is not one, so it takes no
-- share of Config.SpawnMaxWild.
local function wildCount(): number
	local count = 0
	for _, spawn in pairs(spawns) do
		if not spawn.reservedFor then
			count += 1
		end
	end
	return count
end

-- Round 19A standing quotas (data/HabitatSpawns quota; HabitatMath.Quotas): what may STAND in the world per tier, from the approved roll
-- shares. Counts wild, non-reserved aliens only.
local function standingQuotas(): ({ [string]: number }, number)
	local cosmicShare = if Events.IsShowerActive() then Config.ShowerCosmicShare else 0
	local rows = habitats()
	local quotas = HabitatMath.Quotas(tierShares, Tiers.Order, wildCap(), HabitatData.quota.headroom, cosmicShare)
	local rareUp = HabitatMath.RareUpQuota(tierShares, Tiers.Order, HabitatData.quota.rareOrBetterFrom, wildCap(), HabitatData.quota.headroom, cosmicShare, if rows then #rows else 0, HabitatData.quota.maxRareHabitatShare)
	return quotas, rareUp
end

standingQuota = function(tier: string): number
	local quotas = standingQuotas()
	return quotas[tier] or 0
end

local function standingNow(): ({ [string]: number }, number)
	local tiers: { string } = {}
	for _, spawn in pairs(spawns) do
		if not spawn.reservedFor then
			table.insert(tiers, spawn.tier)
		end
	end
	return HabitatMath.Standing(tiers, Tiers.Order, HabitatData.quota.rareOrBetterFrom)
end

-- Round 19A: a free habitat point for `def` within the spawn ring around `around` (not too near the player, outside camp clearance,
-- spawnable ground, clear of every other alien by the data's spacing). `near` (flat) limits it to that distance of `nearTo`: a cluster's
-- neighbours. Returns the flat point and its row, or nil (and counts why) so the caller falls back to today's placement.
local function habitatPoint(def: Types.SpeciesDef, around: Vector3, nearTo: Vector3?, rowOnly: HabitatMath.Habitat?): (Vector3?, HabitatMath.Habitat?)
	local rows = habitats()
	if not rows then
		return nil, nil
	end
	local kinds = if r19b() then HabitatMath.KindsOf19B(def.id) else HabitatMath.KindsOf(def.id)
	if not kinds then
		diag.NoKind += 1
		return nil, nil
	end
	if r19b() then
		-- Round 19B: the pure anchor search (Shared/HabitatMath.FindAnchor) over every standing alien plus the anchors reserved in this batch
		local others: { HabitatMath.Other } = table.clone(reservedAnchors)
		for _, other in pairs(spawns) do
			table.insert(others, { species = other.species, tier = other.tier :: string, x = other.position.X, z = other.position.Z, away = other.reservedFor ~= nil })
		end
		local campClear19 = Meadow.GetCampRadius() + Config.SpawnCampClearance
		local inner19 = math.min(Config.SpawnMinDistanceFromPlayer, Config.SpawnRadius)
		local x, z, row, fallback = HabitatMath.FindAnchor({
			rows = rows,
			kinds = kinds,
			species = def.id,
			tier = def.tier,
			others = others,
			limit = HabitatMath.HabitatLimit(def.tier, standingQuota(def.tier), #HabitatMath.Matching(rows, kinds, { 1, 2, 3, 4 })),
			nearTo = if nearTo then { x = nearTo.X, z = nearTo.Z } else nil,
			rowOnly = rowOnly,
			ok = function(px: number, pz: number): boolean
				if math.sqrt(px * px + pz * pz) < campClear19 or flatDistance(Vector3.new(px, 0, pz), around) < inner19 then
					return false
				end
				return Meadow.IsSpawnable(Vector3.new(px, 0, pz))
			end,
			rand = function(): number
				return rng:NextNumber()
			end,
		})
		if x and z and row then
			if fallback then
				diag.RingFallback += 1
			end
			table.insert(reservedAnchors, { species = def.id, tier = def.tier :: string, x = x, z = z })
			return Vector3.new(x, 0, z), row
		end
		if not rowOnly then
			diag.NoHabitat += 1
			noHabitatByTier[def.tier] = (noHabitatByTier[def.tier] or 0) + 1
		end
		return nil, nil
	end
	local taken: { number } = {}
	for _, other in pairs(spawns) do
		table.insert(taken, other.position.X)
		table.insert(taken, other.position.Z)
	end
	local sameSpecies: { number } = {} -- flat positions of aliens of this species (Round 19B minimum distance)
	if r19b() then
		for _, other in pairs(spawns) do
			if other.species == def.id then
				table.insert(sameSpecies, other.position.X)
				table.insert(sameSpecies, other.position.Z)
			end
		end
	end
	local campClear = Meadow.GetCampRadius() + Config.SpawnCampClearance
	local inner = math.min(Config.SpawnMinDistanceFromPlayer, Config.SpawnRadius)
	local function ok(x: number, z: number): boolean
		if math.sqrt(x * x + z * z) < campClear then
			return false
		end
		-- Habitats are lived in across the whole map, not only within SpawnRadius of the player (first Studio run, 2026-12-25: every
		-- habitat but Clover Hollow lies farther than that from the camp, so nine of nine placements fell back to a random field).
		-- Only the near limit holds: nothing pops in beside the player.
		if flatDistance(Vector3.new(x, 0, z), around) < inner then
			return false
		end
		if nearTo and flatDistance(Vector3.new(x, 0, z), nearTo) > HabitatData.clusterReachStuds then
			return false
		end
		if r19b() and not HabitatMath.SameSpeciesClear(x, z, sameSpecies, HabitatData.round19B.minSameSpeciesStuds, if nearTo then nearTo.X else nil, if nearTo then nearTo.Z else nil) then
			return false
		end
		return Meadow.IsSpawnable(Vector3.new(x, 0, z))
	end
	-- Commons and Uncommons: the per-habitat limit rises where the habitats of their kinds are few, so their standing quota still fits and
	-- they are not the tier that gets skipped (HabitatMath.HabitatLimit; a Rare or better keeps its one).
	local limit = HabitatMath.HabitatLimit(def.tier, standingQuota(def.tier), #HabitatMath.Matching(rows, kinds, { 1, 2, 3, 4 }))
	local function search(candidates: { HabitatMath.Habitat }): (Vector3?, HabitatMath.Habitat?)
		if r19b() then
			-- fewest of this species first, ties by the tier's ring preference (HabitatMath.RankHabitats)
			local cands: { HabitatMath.Candidate } = {}
			for i, row in ipairs(candidates) do
				local rowAt = Vector3.new(row.x, 0, row.z)
				local reach = row.radius + HabitatData.minSpacingStuds
				local n = 0
				for _, other in pairs(spawns) do
					if other.species == def.id and flatDistance(other.position, rowAt) <= reach then
						n += 1
					end
				end
				cands[i] = { ring = row.ring, count = n }
			end
			local order = HabitatMath.RankHabitats(cands, def.tier, function(): number
				return rng:NextNumber()
			end)
			local ranked: { HabitatMath.Habitat } = {}
			for i, at in ipairs(order) do
				ranked[i] = candidates[at]
			end
			candidates = ranked
		else
			-- a random order, so no habitat is always the first one
			for i = #candidates, 2, -1 do
				local j = rng:NextInteger(1, i)
				candidates[i], candidates[j] = candidates[j], candidates[i]
			end
		end
		for _, row in ipairs(candidates) do
			-- how many of this tier already live here: Commons share a habitat, a Rare or better has it to itself (data perHabitat)
			local living = 0
			local reach = row.radius + HabitatData.minSpacingStuds
			for _, other in pairs(spawns) do
				if other.tier == def.tier and not other.reservedFor and flatDistance(other.position, Vector3.new(row.x, 0, row.z)) <= reach then
					living += 1
				end
			end
			local free: { number } = {}
			local sameHere = 0
			if r19b() then
				for _, other in pairs(spawns) do
					if other.species == def.id and flatDistance(other.position, Vector3.new(row.x, 0, row.z)) <= reach then
						sameHere += 1
					end
				end
			end
			if living < limit and (not r19b() or HabitatMath.SpeciesCapAllows(sameHere)) then
				free = HabitatMath.FreePoints(row, taken, HabitatData.minSpacingStuds, ok)
			end
			if #free >= 2 then
				local pair = rng:NextInteger(1, #free // 2)
				return Vector3.new(free[pair * 2 - 1], 0, free[pair * 2]), row
			end
		end
		return nil, nil
	end
	if rowOnly then
		return search({ rowOnly })
	end
	local rings = HabitatMath.RingsFor(rows, kinds, def.tier)
	local point, row = search(HabitatMath.Matching(rows, kinds, rings))
	if point then
		return point, row
	end
	-- no free point in the tier's rings: any ring that has the kind, still a habitat of its own kind
	local anyRings: { number } = { 1, 2, 3, 4 }
	point, row = search(HabitatMath.Matching(rows, kinds, anyRings))
	if point then
		diag.RingFallback += 1
		return point, row
	end
	diag.NoHabitat += 1
	noHabitatByTier[def.tier] = (noHabitatByTier[def.tier] or 0) + 1
	return nil, nil
end

-- Round 19A: the rest of a Common's cluster (two or three of one species at one habitat, on neighbouring points), within the wild cap.
local function placeCluster(def: Types.SpeciesDef, first: WildSpawn, row: HabitatMath.Habitat, around: Vector3)
	diag.Placed += 1
	local want = if r19b() then HabitatMath.GroupSizeFor(def.id, def.tier, rng:NextNumber()) else HabitatMath.GroupSize(def.tier, rng:NextNumber())
	for _ = 2, want do
		if wildCount() >= wildCap() then
			return
		end
		local point = habitatPoint(def, around, first.position, row)
		if not point then
			return
		end
		place(def, point, chooseOverlay(), rollSize(), nil, row)
		if Flags.Round19C and r19b() then
			refreshRoam(def.id)
		end
		table.clear(reservedAnchors)
		diag.Placed += 1
	end
end

-- Round 19A (seen in Studio 2026-12-26: at night Uncommons fell from 12 to 2 of 57, because the Meadow's only Uncommon is a Day species
-- and the roll fell down to Common): a roll of a tier below data/HabitatSpawns quota.keepTierBelow that has no species in the drawn
-- biome now is tried in the other biomes the habitats stand in, so at night the Uncommons live by the caves and groves instead of
-- turning into Commons. Rare and better fall down the tier order exactly as before (their effective odds are unchanged).
local function chooseOfTier(biome: Types.Biome, tier: string, conditions: { Types.Condition }): Types.SpeciesDef?
	local candidates: { Types.SpeciesDef } = {}
	for _, id in ipairs(availableSpecies(biome, conditions)) do
		local def = Species.ById[id]
		if def and def.tier == tier then
			table.insert(candidates, def)
		end
	end
	return if #candidates > 0 then pickVariety(candidates) else nil
end

local function chooseKeepingTier(biome: Types.Biome, tier: string, conditions: { Types.Condition }): Types.SpeciesDef?
	local rows = habitats()
	local below = table.find(Tiers.Order, tier) ~= nil and not HabitatMath.IsRareUp(Tiers.Order, HabitatData.quota.keepTierBelow, tier)
	if rows and below and chooseOfTier(biome, tier, conditions) == nil then
		local seen: { [string]: boolean } = {}
		seen[biome :: string] = true
		local others: { Types.Biome } = {}
		for _, row in ipairs(rows) do
			local other: Types.Biome = Biomes.At(Vector3.new(row.x, 0, row.z))
			if not seen[other :: string] then
				seen[other :: string] = true
				table.insert(others, other)
			end
		end
		while #others > 0 do
			local other = table.remove(others, rng:NextInteger(1, #others))
			local def = chooseOfTier(other :: any, tier, conditions)
			if def then
				diag.BiomeRetry += 1
				return def
			end
		end
	end
	return chooseSpecies(biome, tier, conditions)
end

-- Round 19A: the tier roll with the standing quotas: the approved weights (luck included) draw the tier among the tiers that still have room
-- (HabitatMath.PickTier); if the species chosen lands in a full tier anyway (an Epic roll with no Epic in this biome falls down to Rare),
-- that tier is closed and the roll is drawn again. Habitats decide eligible species; this keeps what stands at what is rolled.
local function chooseUnderQuota(biome: Types.Biome, luck: number, conditions: { Types.Condition }): Types.SpeciesDef?
	local cosmicShare = if Events.IsShowerActive() then Config.ShowerCosmicShare else 0
	local weights = LuckMath.TierWeights(tierShares, Tiers.Order, luck, Config.LuckCap, cosmicShare)
	local quotas, rareUpQuota = standingQuotas()
	local standing, rareUp = standingNow()
	local from = HabitatData.quota.rareOrBetterFrom
	local excluded: { [string]: boolean } = {}
	local first: string? = nil
	for _ = 1, #Tiers.Order do
		local tier = HabitatMath.PickTier(weights, Tiers.Order, standing, quotas, rareUp, rareUpQuota, from, excluded, rng:NextNumber())
		if first == nil then
			first = tier
		elseif tier ~= first then
			diag.QuotaRedraw += 1
		end
		local def = chooseKeepingTier(biome, tier, conditions)
		if def == nil then
			return nil
		end
		local full = def.tier ~= "Common"
			and ((standing[def.tier] or 0) >= (quotas[def.tier] or 0) or (HabitatMath.IsRareUp(Tiers.Order, from, def.tier) and rareUp >= rareUpQuota))
		if not full then
			return def
		end
		excluded[tier] = true
		excluded[def.tier] = true
	end
	diag.QuotaFallback += 1
	return chooseSpecies(biome, "Common", conditions)
end

local function createSpawn(around: Vector3, conditions: { Types.Condition }, luck: number): WildSpawn?
	-- where it lands decides which biome's table it rolls from; now and then it lands in a rare spot nearby
	local flat = spotPosition(around) or findPosition(around, BASE_SIZE)
	if not flat then
		return nil
	end
	-- a rare spot multiplies the tier luck of a spawn that lands inside it
	local grid = Meadow.GetGrid()
	local spot = if grid then WorldGrid.SpotAt(grid, flat.X, flat.Z) else nil
	if spot then
		luck *= spot.luck
	end
	-- the world's rule (data/WorldRules): e.g. Neon Nexus's Power Surge doubles luck inside the Server Farm core while it runs; 1 elsewhere
	luck *= WorldRules.LuckAt(flat)
	local biome: Types.Biome = Biomes.At(flat)
	-- Round 19A: with habitats the whole map is lived in, so the biome whose table is rolled is that of a habitat drawn at random
	-- (not of a point beside the player): the Forest's and the Cave's species are at home before the player gets there.
	local homeRows = habitats()
	if homeRows and #homeRows > 0 and spot == nil then
		local home = homeRows[rng:NextInteger(1, #homeRows)]
		biome = Biomes.At(Vector3.new(home.x, 0, home.z))
	end
	-- the season's event aliens take their share of the world's spawns, in any biome, then the species it brings
	-- back take theirs (one roll, so each share is of all spawns); a share with an empty pool (not an event world,
	-- nothing returning here) or an unknown id rolls on normally
	local def: Types.SpeciesDef? = nil
	local seasonPool: { string } = {}
	local seasonRoll = rng:NextNumber()
	local eventPool = Seasons.EventSpecies()
	local eventShare = if #eventPool > 0 then Seasons.SpawnChance() else 0
	if seasonRoll < eventShare then
		seasonPool = eventPool
	elseif seasonRoll < eventShare + Seasons.ReturnChance() then
		seasonPool = Seasons.ReturningHere()
	end
	if #seasonPool > 0 then
		def = Species.ById[seasonPool[rng:NextInteger(1, #seasonPool)]]
	end
	-- the Alien of the Week takes its share of the world's spawns, in any biome; an unknown id rolls normally
	local weekly = Weekly.ActiveSpecies()
	if def == nil and weekly and rng:NextNumber() < WeeklyData.SpawnChance then
		def = Species.ById[weekly]
	end
	if not def then
		if habitats() ~= nil and spot == nil then
			def = chooseUnderQuota(biome, luck, conditions)
		else
			def = chooseSpecies(biome, rollTier(luck), conditions)
		end
	end
	if not def then
		return nil
	end
	if spot ~= nil and Flags.Round19C and r19b() then
		-- Round 19C: a rare-spot landing used to skip the same-species spacing (seen in the code audit: the one placement path that never asked
		-- SameSpeciesClear). A spot whose point is too close to the same species is dropped and the alien takes a habitat anchor instead.
		local same = Spawner.SameSpeciesPositions(def.id)
		if not HabitatMath.SameSpeciesClear(flat.X, flat.Z, same, HabitatMath.PlacementSeparation(def.id, false)) then
			spot = nil
		end
	end
	local overlay: Types.Overlay = chooseOverlay()
	-- Round 19A: the alien lives in a habitat of its species' kind and ring, not in a random field. A rare spot keeps its own placement.
	local pick: HabitatMath.Habitat? = nil
	if spot == nil then
		local point, row = habitatPoint(def, around, nil, nil)
		if point and row then
			flat, pick = point, row
		elseif habitats() ~= nil and (if r19b() then HabitatMath.KindsOf19B(def.id) else HabitatMath.KindsOf(def.id)) ~= nil then
			if r19b() then
				-- deferred, never downgraded: the rolled species had no valid free patch (habitat, time, caps and spacing all held)
				diag.Deferred += 1
				if not Flags.Round19C then
					if diag.Deferred <= 5 or diag.Deferred % 25 == 0 then
						print(("[Spawner] habitat deferred #%d: %s (%s) found no valid free patch"):format(diag.Deferred, def.id, def.tier))
					end
				else
					-- a species already standing at the most its habitats can hold is at its cap, not a deferral: counted, never printed; the
					-- others print the first 3 and then every 100th (attributes HabitatDeferredAtCap and HabitatDeferredPrinted summarise)
					local standing = 0
					for _, other in pairs(spawns) do
						if other.species == def.id then
							standing += 1
						end
					end
					if standing >= capacityOf(def) then
						deferredAtCap += 1
					else
						local unexplained = diag.Deferred - deferredAtCap
						if unexplained <= 3 or unexplained % 100 == 0 then
							deferredPrinted += 1
							print(("[Spawner] habitat deferred #%d: %s (%s) found no valid free patch (%d standing, capacity %d)"):format(unexplained, def.id, def.tier, standing, capacityOf(def)))
						end
					end
					local wildFolderNow = wildFolder
					if wildFolderNow then
						wildFolderNow:SetAttribute("HabitatDeferredAtCap", deferredAtCap)
						wildFolderNow:SetAttribute("HabitatDeferredPrinted", deferredPrinted)
					end
				end
			end
			publishDiag()
			return nil -- its habitats are full: no alien rather than one in a random field (the next pass rolls again)
		end
	end
	local first = place(def, flat, overlay, rollSize(), nil, pick)
	if Flags.Round19C and r19b() then
		refreshRoam(def.id)
	end
	table.clear(reservedAnchors)
	if r19b() and #freedAt > 0 then
		delayMean, delayCount = HabitatMath.MeanAdd(delayMean, delayCount, os.clock() - (table.remove(freedAt, 1) :: number))
	end
	if pick then
		placeCluster(def, first, pick, around)
	end
	publishDiag()
	return first
end

-- Wild spawns within SpawnRadius of a point; a reserved spawn takes no density slot.
local function nearCount(around: Vector3, now: number): number
	local count = 0
	for _, spawn in pairs(spawns) do
		if not spawn.reservedFor and flatDistance(spawn.position, around) <= Config.SpawnRadius then
			count += 1
		end
	end
	-- a caught or fled alien keeps its slot until its respawn timer runs out
	for _, entry in ipairs(pending) do
		if entry.readyAt > now and flatDistance(entry.position, around) <= Config.SpawnRadius then
			count += 1
		end
	end
	return count
end

local function tick()
	local now = os.clock()
	local conditions: { Types.Condition } = WorldClock.GetConditions()

	-- expire respawn timers
	for index = #pending, 1, -1 do
		if pending[index].readyAt <= now then
			table.remove(pending, index)
		end
	end

	local present: { Presence } = {}
	local roots: { Vector3 } = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local root = rootOf(player)
		if root then
			table.insert(present, { player = player, position = root.Position })
			table.insert(roots, root.Position)
		end
	end

	-- conditional spawns leave when their condition ends; far spawns are culled. A reserved spawn lives
	-- on its own lifetime (SpawnAt) and is left alone by both; a timed wild one skips the condition check. The Alien of the Week ignores its own condition
	-- (Panpipe's is Quest, which no clock ever offers), so it stays while its week runs, and so does a season's
	-- event or returning species (Seasons.IsEventSpawn).
	local weekly = Weekly.ActiveSpecies()
	for spawnId, spawn in pairs(spawns) do
		local wild = spawn.reservedFor == nil
		if wild and not spawn.timed and spawn.condition ~= "Any" and spawn.species ~= weekly and not Seasons.IsEventSpawn(spawn.species) and not table.find(conditions, spawn.condition) then
			Spawner.RemoveSpawn(spawnId, "despawn")
		elseif wild and #roots > 0 and not habitatsOn() then -- Round 19A: habitats stay lived in however far the player is
			local nearest = math.huge
			for _, at in ipairs(roots) do
				nearest = math.min(nearest, flatDistance(spawn.position, at))
			end
			if nearest > Config.SpawnCullDistance then
				Spawner.RemoveSpawn(spawnId, "cull")
			end
		end
	end

	-- Round 19A rotation: aliens that have lived their lifetime and have no player near leave, so the world does not saturate; the next roll
	-- takes the slot at the approved odds. Never a reserved (tutorial trainee, Warden), timed, weekly or event alien (data/HabitatSpawns rotation).
	if habitatsOn() and habitats() ~= nil and #roots > 0 then
		local candidates: { HabitatMath.RotationCandidate } = {}
		for spawnId, spawn in pairs(spawns) do
			local nearest = math.huge
			for _, at in ipairs(roots) do
				nearest = math.min(nearest, flatDistance(spawn.position, at))
			end
			table.insert(candidates, {
				id = spawnId,
				age = now - spawn.bornAt,
				life = spawn.lifeSeconds,
				nearest = nearest,
				exempt = spawn.reservedFor ~= nil or engaged[spawnId] == true or spawn.timed == true or spawn.species == weekly or Seasons.IsEventSpawn(spawn.species),
			})
		end
		for _, spawnId in ipairs(HabitatMath.PickRotations(candidates)) do
			diag.Rotated += 1
			Spawner.RemoveSpawn(spawnId, "despawn")
		end
	end

	-- top up density around each player, rolling tiers with the best luck nearby, until the server-wide ceiling.
	-- One spawn per player per pass, each judged against the density as it now stands (a spawn placed for one
	-- player counts for a neighbour), so a full server shares the free slots instead of the first player taking
	-- them all. A player whose placement fails is done for this tick.
	local wildTotal = wildCount()
	local lucks: { [Presence]: number } = {}
	local done: { [Presence]: boolean } = {}
	local placed = true
	while placed and wildTotal < wildCap() do
		placed = false
		for _, entry in ipairs(present) do
			if wildTotal >= wildCap() then
				break
			end
			-- Round 19A: with habitats the map fills habitat by habitat up to the world cap, so the density round the player is not the
			-- gate (seen 2026-12-26: eight Moop in the hollow beside camp met the density and nothing spawned anywhere else).
			local mapWide = habitatsOn() and habitats() ~= nil
			if done[entry] or (not mapWide and Config.SpawnDensityTarget * WorldRules.DensityAt(entry.position) - nearCount(entry.position, now) <= 0) then -- the world rule can raise the density (1 elsewhere)
				continue
			end
			local luck = lucks[entry]
			if luck == nil then
				luck = luckAround(entry.position, present)
				lucks[entry] = luck
			end
			if createSpawn(entry.position, conditions, luck) then
				wildTotal = wildCount() -- a Common brings its group
				placed = true
			else
				done[entry] = true
			end
		end
	end
end

-- Public API -------------------------------------------------------------

function Spawner.GetSpawn(spawnId: string): WildSpawn?
	return spawns[spawnId]
end

-- The overlay roll every wild spawn gets, for aliens granted outside the wild (Peddler eggs) so they
-- carry the same odds (Overlays chances).
function Spawner.RollOverlay(): Types.Overlay
	return rollOverlay()
end

-- The size roll every wild spawn gets (Sizes odds), for aliens granted outside the wild (eggs, gifts,
-- shop grants) so they carry the same odds. Returns a Sizes band id.
function Spawner.RollSize(): string
	return rollSize()
end

-- Places one spawn of a known species exactly where asked (a flat point; Y comes from the surface
-- there), with the species' tier and the given overlay, outside the camp-clearance and density rules.
-- reservedFor restricts the catch to that UserId (Catching refuses everyone else). lifetimeSeconds,
-- when given, removes it with reason "despawn" once it runs out, unless it was caught or removed first.
-- size is a Sizes band id (an unknown id falls back to the default band); nil rolls one.
-- Nil only when the species id is unknown.
function Spawner.SpawnAt(position: Vector3, speciesId: string, overlay: Types.Overlay, reservedFor: number?, lifetimeSeconds: number?, size: string?): WildSpawn?
	local def = Species.ById[speciesId]
	if not def then
		return nil
	end
	local band: string = if size == nil then rollSize() elseif Sizes.ById[size] then size else Sizes.Default
	local spawn = place(def, position, overlay, band, reservedFor)
	if lifetimeSeconds and lifetimeSeconds > 0 then
		spawn.timed = true
		local spawnId = spawn.spawnId
		task.delay(lifetimeSeconds, function()
			if spawns[spawnId] == spawn then
				Spawner.RemoveSpawn(spawnId, "despawn")
			end
		end)
	end
	return spawn
end

-- Read-only (Round 19B tutorial trainees): the flat positions (x1,z1,x2,z2,..) of every live spawn of one species, reserved or wild.
function Spawner.SameSpeciesPositions(speciesId: string): { number }
	local out: { number } = {}
	for _, spawn in pairs(spawns) do
		if spawn.species == speciesId then
			table.insert(out, spawn.position.X)
			table.insert(out, spawn.position.Z)
		end
	end
	return out
end

function Spawner.RemoveSpawn(spawnId: string, reason: RemoveReason)
	local spawn = spawns[spawnId]
	if not spawn then
		return
	end
	spawns[spawnId] = nil
	engaged[spawnId] = nil
	if r19b() and not spawn.reservedFor then
		table.insert(freedAt, os.clock())
		if #freedAt > 64 then
			table.remove(freedAt, 1)
		end
	end
	if spawn.part.Parent then
		spawn.part:Destroy()
	end
	-- a caught or fled wild alien keeps its density slot until the respawn timer runs out; a placed
	-- (reserved) spawn never held one
	if (reason == "caught" or reason == "fled") and not spawn.reservedFor then
		table.insert(pending, {
			position = spawn.position,
			readyAt = os.clock() + rng:NextNumber(Config.SpawnRespawnMinSeconds, Config.SpawnRespawnMaxSeconds),
		})
	end
	-- each listener runs in its own thread so one failing service cannot stall a removal
	for _, callback in ipairs(removedListeners) do
		task.spawn(callback, spawn, reason)
	end
	if r19b() then
		publishDiag() -- the spacing diagnostics follow every removal too (cheap: tens of records)
	end
end

-- Catching marks an alien in an active encounter: it is never rotated away or relocated while engaged.
function Spawner.SetEngaged(spawnId: string, on: boolean)
	if on then
		engaged[spawnId] = true
	else
		engaged[spawnId] = nil
	end
end

-- Server-side hook: `callback` runs with the record and the reason every time a spawn is removed, for
-- any reason. Quests follows the Warden it summoned through this (caught, fled, lifetime, retreat).
function Spawner.OnRemoved(callback: (WildSpawn, RemoveReason) -> ())
	table.insert(removedListeners, callback)
end

function Spawner.Init()
	folder()
end

function Spawner.Start()
	if Place.IsHome() then
		print(("[%s] Spawner: this is the home planet; no wild spawns"):format(Config.WorkingTitle))
		return
	end
	task.spawn(function()
		while true do
			tick()
			task.wait(Config.SpawnTickSeconds)
		end
	end)
	if Flags.Round19C and r19b() then
		task.spawn(function()
			while true do
				task.wait(SafetyData.Spacing.DiagSeconds)
				publishSpacing()
			end
		end)
	end
end

return Spawner
