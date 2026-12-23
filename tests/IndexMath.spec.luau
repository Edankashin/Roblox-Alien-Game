--!strict
-- Shared.IndexMath (the Alien Index behind data/Flags.AlienIndex): visibility (reached worlds, Secrets only once owned), the counts, the
-- filters, the three sorts, the cycling helpers and the empty results.
local Shared = game:GetService("ReplicatedStorage").Shared
local IndexMath = require(Shared.IndexMath)
local Flags = require(Shared.data.Flags)

local ENTRIES: { IndexMath.Entry } = {
	{ id = "Zed", name = "Zed", tier = "Rare", world = 1 },
	{ id = "Bud", name = "bud", tier = "Common", world = 1 },
	{ id = "Ace", name = "Ace", tier = "Epic", world = 1 },
	{ id = "Cub", name = "Cub", tier = "Common", world = 2 },
	{ id = "Shade", name = "Shade", tier = "Secret", world = 1 },
	{ id = "Fog", name = "Fog", tier = "Secret", world = 2 },
	{ id = "Far", name = "Far", tier = "Rare", world = 3 },
}
local REACHED = { [1] = true, [2] = true }

local function filter(overrides: any?): IndexMath.Filter
	local f: any = { scope = "all", world = nil, rarity = nil, sort = "registry" }
	for key, value in pairs(overrides or {}) do
		f[key] = value
	end
	return f
end

local function joined(list: { string }): string
	return table.concat(list, ",")
end

describe("Alien Index flag", function()
	it("is on for the release (Decisions B83)", function()
		expect(Flags.AlienIndex).toEqual(true)
	end)
end)

describe("IndexMath favourites scope", function()
	local function withFavorites(ids: { string }): { IndexMath.Entry }
		local mark: { [string]: boolean } = {}
		for _, id in ipairs(ids) do
			mark[id] = true
		end
		local out: { IndexMath.Entry } = {}
		for _, entry in ipairs(ENTRIES) do
			table.insert(out, { id = entry.id, name = entry.name, tier = entry.tier, world = entry.world, favorite = mark[entry.id] == true })
		end
		return out
	end
	it("lists only caught favourites and keeps the world's denominator", function()
		local entries = withFavorites({ "Zed", "Cub", "Ace" })
		local result = IndexMath.Build(entries, { Zed = 1, Ace = 2 }, REACHED, filter({ scope = "favorites" }))
		expect(joined(result.list)).toEqual("Zed,Ace")
		expect(result.total).toEqual(4)
		expect(result.found).toEqual(2)
	end)
	it("an uncaught favourite never shows, and an uncaught Secret stays hidden", function()
		local entries = withFavorites({ "Shade", "Fog" })
		local result = IndexMath.Build(entries, { Bud = 1 }, REACHED, filter({ scope = "favorites" }))
		expect(#result.list).toEqual(0)
		expect(result.total).toEqual(4)
	end)
	it("no favourites at all is an empty list", function()
		local result = IndexMath.Build(withFavorites({}), { Zed = 1 }, REACHED, filter({ scope = "favorites" }))
		expect(#result.list).toEqual(0)
	end)
end)

describe("IndexMath counts", function()
	it("counts distinct species: a duplicate never raises the count", function()
		local one = IndexMath.Build(ENTRIES, { Zed = 1 }, REACHED, filter())
		local many = IndexMath.Build(ENTRIES, { Zed = 40 }, REACHED, filter())
		expect(one.found).toEqual(1)
		expect(many.found).toEqual(1)
	end)
	it("ignores ids no species has, and zero counts", function()
		local result = IndexMath.Build(ENTRIES, { Ghost = 3, Zed = 0, Bud = 2 }, REACHED, filter())
		expect(result.found).toEqual(1)
		expect(result.total).toEqual(4) -- Zed Bud Ace Cub; no Secret, no unreached world
	end)
	it("never counts, lists or offers an uncaught Secret", function()
		local result = IndexMath.Build(ENTRIES, { Bud = 1 }, REACHED, filter())
		expect(result.total).toEqual(4)
		expect(joined(result.list):find("Shade") == nil).toEqual(true)
		expect(joined(result.list):find("Fog") == nil).toEqual(true)
		for _, tier in ipairs(result.rarities) do
			expect(tier ~= "Secret").toEqual(true)
		end
		local found, total = IndexMath.Count(ENTRIES, { Bud = 1 }, REACHED)
		expect(found).toEqual(1)
		expect(total).toEqual(4)
	end)
	it("shows an owned Secret and counts it in both numbers", function()
		local result = IndexMath.Build(ENTRIES, { Bud = 1, Shade = 1 }, REACHED, filter())
		expect(result.found).toEqual(2)
		expect(result.total).toEqual(5)
		expect(joined(result.list):find("Shade") ~= nil).toEqual(true)
		expect(result.rarities[#result.rarities]).toEqual("Secret")
		local found, total = IndexMath.Count(ENTRIES, { Shade = 1 }, REACHED)
		expect(found).toEqual(1)
		expect(total).toEqual(5)
	end)
	it("never lists an uncaught species of a world not reached (Round 14: an owned one always shows)", function()
		local result = IndexMath.Build(ENTRIES, {}, REACHED, filter())
		expect(joined(result.list):find("Far") == nil).toEqual(true)
		expect(result.found).toEqual(0)
	end)
end)

describe("IndexMath filters", function()
	it("filters by world and falls back to every world for one not reached", function()
		local one = IndexMath.Build(ENTRIES, {}, REACHED, filter({ world = 2 }))
		expect(joined(one.list)).toEqual("Cub")
		expect(one.total).toEqual(1)
		local unreached = IndexMath.Build(ENTRIES, {}, REACHED, filter({ world = 3 }))
		expect(unreached.filter.world == nil).toEqual(true)
		expect(#unreached.list).toEqual(4)
	end)
	it("offers only reached worlds, ascending", function()
		local result = IndexMath.Build(ENTRIES, {}, REACHED, filter())
		expect(joined({ table.unpack(result.worlds) } :: any)).toEqual("1,2")
	end)
	it("scope Owned keeps owned species and keeps the world's denominator", function()
		local result = IndexMath.Build(ENTRIES, { Ace = 2 }, REACHED, filter({ scope = "owned", world = 1 }))
		expect(joined(result.list)).toEqual("Ace")
		expect(result.found).toEqual(1)
		expect(result.total).toEqual(3)
		expect(joined(result.rarities)).toEqual("Epic")
	end)
	it("filters by rarity, and drops a rarity that is not offered", function()
		local rare = IndexMath.Build(ENTRIES, {}, REACHED, filter({ rarity = "Rare" }))
		expect(joined(rare.list)).toEqual("Zed")
		local gone = IndexMath.Build(ENTRIES, {}, REACHED, filter({ rarity = "Secret" }))
		expect(gone.filter.rarity == nil).toEqual(true)
		expect(#gone.list).toEqual(4)
	end)
	it("offers rarities in tier order", function()
		local result = IndexMath.Build(ENTRIES, {}, REACHED, filter())
		expect(joined(result.rarities)).toEqual("Common,Rare,Epic")
	end)
end)

describe("IndexMath sorts", function()
	it("registry keeps the table's order", function()
		expect(joined(IndexMath.Build(ENTRIES, {}, REACHED, filter()).list)).toEqual("Zed,Bud,Ace,Cub")
	end)
	it("name sorts without regard to case", function()
		expect(joined(IndexMath.Build(ENTRIES, {}, REACHED, filter({ sort = "name" })).list)).toEqual("Ace,Bud,Cub,Zed")
	end)
	it("rarity sorts Common first, then by name", function()
		expect(joined(IndexMath.Build(ENTRIES, {}, REACHED, filter({ sort = "rarity" })).list)).toEqual("Bud,Cub,Zed,Ace")
	end)
end)

describe("IndexMath empty results", function()
	it("returns an empty list, not an error, for Owned with nothing caught", function()
		local result = IndexMath.Build(ENTRIES, {}, REACHED, filter({ scope = "owned" }))
		expect(#result.list).toEqual(0)
		expect(#result.rarities).toEqual(0)
		expect(result.found).toEqual(0)
		expect(result.total).toEqual(4)
	end)
	it("returns an empty list for no reached world", function()
		local result = IndexMath.Build(ENTRIES, {}, {}, filter())
		expect(#result.list).toEqual(0)
		expect(result.total).toEqual(0)
	end)
end)

describe("IndexMath cycling", function()
	it("cycles a world filter through each world, then every world", function()
		expect(IndexMath.NextWorld({ 1, 2 }, 1)).toEqual(2)
		expect(IndexMath.NextWorld({ 1, 2 }, 2) == nil).toEqual(true)
		expect(IndexMath.NextWorld({ 1, 2 }, nil)).toEqual(1)
	end)
	it("cycles a rarity filter through any and each offered tier", function()
		expect(IndexMath.NextRarity({ "Common", "Rare" }, nil)).toEqual("Common")
		expect(IndexMath.NextRarity({ "Common", "Rare" }, "Rare") == nil).toEqual(true)
		expect(IndexMath.NextRarity({}, nil) == nil).toEqual(true)
	end)
	it("cycles scopes and sorts and wraps", function()
		expect(IndexMath.NextScope("all")).toEqual("owned")
		expect(IndexMath.NextScope("owned")).toEqual("favorites")
		expect(IndexMath.NextScope("favorites")).toEqual("all")
		expect(IndexMath.NextSort("rarity")).toEqual("registry")
	end)
end)

describe("IndexMath owned species and locked pages", function()
	it("an owned species shows and counts even in a world not reached", function()
		local result = IndexMath.Build(ENTRIES, { Far = 1 }, REACHED, filter())
		expect(joined(result.list):find("Far", 1, true) ~= nil).toEqual(true)
		expect(result.found).toEqual(1)
		local found, total = IndexMath.Count(ENTRIES, { Far = 2 }, { [1] = true })
		expect(found).toEqual(1)
		expect(total).toEqual(4) -- Zed, Bud, Ace, Far (Shade uncaught, hidden)
	end)
	it("an uncaught Secret in an unreached world stays hidden", function()
		local result = IndexMath.Build(ENTRIES, {}, { [1] = true }, filter(), { [1] = true, [2] = true })
		expect(joined(result.list):find("Fog", 1, true)).toEqual(nil)
	end)
	it("offers a built world that is not reached as a locked page with no tiles and no counts", function()
		local result = IndexMath.Build(ENTRIES, {}, { [1] = true }, filter({ world = 2 }), { [1] = true, [2] = true })
		expect(joined({ table.unpack(result.worlds) } :: any)).toEqual("1,2")
		expect(result.locked).toEqual(true)
		expect(#result.list).toEqual(0)
		expect(result.total).toEqual(0)
	end)
	it("without pages an unreached world still falls back to every world", function()
		local result = IndexMath.Build(ENTRIES, {}, { [1] = true }, filter({ world = 2 }))
		expect(result.filter.world).toEqual(nil)
		expect(result.locked).toEqual(false)
	end)
	it("a reached world with nothing caught lists its silhouettes and is not locked", function()
		local result = IndexMath.Build(ENTRIES, {}, REACHED, filter({ world = 2 }), { [1] = true, [2] = true })
		expect(result.locked).toEqual(false)
		expect(result.found).toEqual(0)
		expect(result.total).toEqual(1)
	end)
end)

return true
