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

-- The world-1 wild cap under the flag.
function HabitatMath.ScaledCap(base: number, scaled: boolean): number
	return if scaled then math.floor(base * Data.wildCapScale + 0.5) else base
end

return HabitatMath
