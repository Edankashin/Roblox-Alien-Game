--!strict
-- Shared/ShipArtMath and data/ShipArt: the three Part-ship prototypes are valid, match their world's module list and reveal in steps.
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.ShipArtMath)
local Data = require(Shared.data.ShipArt)
local Modules = require(Shared.data.Modules)
local Flags = require(Shared.data.Flags)

local function moduleIds(world: number): { string }
	local ids: { string } = {}
	for _, def in ipairs(Modules.Worlds[world]) do
		table.insert(ids, def.id)
	end
	return ids
end

local function joined(list: { string }): string
	return table.concat(list, "; ")
end

describe("ShipArt flag", function()
	it("is off by default", function()
		expect(Flags.ShipArt).toEqual(false)
	end)
end)

for _, name in ipairs(Data.Names) do
	describe("ShipArt " .. name, function()
		local ship = Data.Ships[name]
		it("passes every validation", function()
			expect(joined(Math.Validate(ship, moduleIds(ship.world)))).toEqual("")
		end)
		it("shows more pieces with every module and all of them at the end", function()
			local last = -1
			for n = 0, #ship.steps do
				local count = #Math.VisibleIndices(ship, n)
				expect(count > last or n == 0).toEqual(true)
				last = count
			end
			expect(last).toEqual(#ship.pieces)
		end)
		it("a step adds only its own pieces and removing it takes them back", function()
			for n = 1, #ship.steps do
				local added, removed = Math.Delta(ship, n - 1, n)
				expect(#removed).toEqual(0)
				for _, index in ipairs(added) do
					expect(ship.pieces[index].module).toEqual(n)
				end
				local back, gone = Math.Delta(ship, n, n - 1)
				expect(#back).toEqual(0)
				expect(#gone).toEqual(#added)
			end
		end)
		it("keeps the pad on the ground and out of the step count", function()
			expect(#ship.pad > 0).toEqual(true)
			expect(Math.PartCount(ship, 0)).toEqual(#ship.pad + #Math.VisibleIndices(ship, 0))
			expect(Math.PartCount(ship, nil)).toEqual(#ship.pad + #ship.pieces)
		end)
	end)
end

describe("ShipArtMath", function()
	it("the world of each ship has the steps it names", function()
		expect(#Data.Ships.SproutHopper.steps).toEqual(5)
		expect(#Data.Ships.Icebreaker.steps).toEqual(5)
		expect(#Data.Ships.HaloSkiff.steps).toEqual(6)
	end)
	it("rotates a box by 90 degrees about Z", function()
		local box = Math.PieceBox({ module = 0, shape = "Block", size = { 4, 2, 1 }, offset = { 0, 5, 0 }, rotation = { 0, 0, 90 }, color = "#000000", material = "Neon" })
		expect(math.floor(box.max[2] - box.min[2] + 0.5)).toEqual(4)
		expect(math.floor(box.max[1] - box.min[1] + 0.5)).toEqual(2)
	end)
	it("the ships carry a budget, a collider and (the Halo Skiff) the experimental mark", function()
		for _, name in ipairs(Data.Names) do
			expect(Data.Ships[name].budget >= Math.MinParts and Data.Ships[name].budget <= Math.MaxParts).toEqual(true)
			expect(#Data.Ships[name].collider.size).toEqual(3)
		end
		expect(Data.Ships.HaloSkiff.experimental).toEqual(true)
		expect(Data.Ships.SproutHopper.experimental).toEqual(nil)
		expect(Data.Ships.SproutHopper.frameFirst).toEqual(true)
	end)
	it("catches a piece under the ground and a module that reveals nothing", function()
		local ship = {
			name = "Bad",
			display = "Bad",
			world = 1,
			budget = 100,
			collider = { size = { 2, 2, 2 }, offset = { 0, 1, 0 } },
			pad = {},
			pieces = { { module = 1, shape = "Block", size = { 1, 1, 1 }, offset = { 0, 0, 0 }, rotation = { 0, 0, 0 }, color = "#FFFFFF", material = "Neon" } },
			decalAnchors = {},
			steps = { { module = 1, moduleId = "A", group = "x" } },
		}
		local text = joined(Math.Validate(ship, { "A", "B" }))
		expect(string.find(text, "intersects the ground", 1, true) ~= nil).toEqual(true)
		expect(string.find(text, "reveals no piece", 1, true) ~= nil).toEqual(true)
		expect(string.find(text, "no decal anchors", 1, true) ~= nil).toEqual(true)
	end)
end)

for _, name in ipairs(Data.Names) do
	describe("ShipArt audit " .. name, function()
		local ship = Data.Ships[name]
		it("passes the Round 16 audit (budget, proportions, ground, underside, engine, stages, collider)", function()
			expect(joined(Math.Audit(ship))).toEqual("")
		end)
		it("stays under its part budget at every stage, counting the root and the collider", function()
			for n = 0, #ship.steps do
				expect(Math.PartTotal(ship, n) <= ship.budget).toEqual(true)
			end
			expect(Math.PartTotal(ship, nil)).toEqual(Math.PartCount(ship, nil) + Math.ExtraParts)
		end)
		it("grows by at least a few pieces per module and never loses a piece", function()
			local last = Math.PartTotal(ship, 0)
			for n = 1, #ship.steps do
				local now = Math.PartTotal(ship, n)
				expect(now - last >= Math.Limits.MinStageParts).toEqual(true)
				last = now
			end
		end)
		it("keeps every piece named by a string when it has a name, and a Window name only on glass or neon", function()
			for _, piece in ipairs(ship.pieces) do
				if piece.name ~= nil then
					expect(type(piece.name)).toEqual("string")
					if string.lower(piece.name) == "window" then
						expect(piece.material == "Glass" or piece.material == "Neon").toEqual(true)
					end
				end
			end
		end)
	end)
end

describe("ShipArtMath audit rules", function()
	local function slab(): any
		return {
			name = "Slab",
			display = "Slab",
			world = 1,
			budget = 100,
			collider = { size = { 4, 2, 10 }, offset = { 0, 2, 0 } },
			pad = {},
			pieces = {
				{ module = 1, shape = "Block", size = { 4, 2, 10 }, offset = { 0, 2, 0 }, rotation = { 0, 0, 0 }, color = "#FFFFFF", material = "SmoothPlastic" },
				{ module = 1, shape = "Block", size = { 1, 1, 1 }, offset = { 0, 4, 0 }, rotation = { 0, 0, 0 }, color = "#FFFFFF", material = "SmoothPlastic" },
				{ module = 1, shape = "Block", size = { 4, 0.4, 10 }, offset = { 0, 0.5, 0 }, rotation = { 0, 0, 0 }, color = "#FFFFFF", material = "SmoothPlastic" },
			},
			decalAnchors = {},
			steps = { { module = 1, moduleId = "A", group = "x" } },
		}
	end
	it("flags a flat slab: no detail below the mid-plane, one colour, no engine, a stage-1 block", function()
		local text = joined(Math.Audit(slab()))
		expect(string.find(text, "underside pieces", 1, true) ~= nil).toEqual(true)
		expect(string.find(text, "underside has", 1, true) ~= nil).toEqual(true)
		expect(string.find(text, "a slab", 1, true) ~= nil).toEqual(true)
		expect(string.find(text, "engine has", 1, true) ~= nil).toEqual(true)
		expect(string.find(text, "stage 1 has", 1, true) ~= nil).toEqual(true)
	end)
	it("measures coverage as a share of the hull footprint", function()
		local ship = slab()
		local under = Math.Underside(ship, nil)
		expect(math.floor(under.largestShare * 100 + 0.5)).toEqual(100)
		expect(math.floor(under.coverage * 100 + 0.5)).toEqual(100)
	end)
	it("flags a ship over its budget and a collider under the ground", function()
		local ship = slab()
		ship.budget = 1
		ship.collider = { size = { 4, 2, 10 }, offset = { 0, 0, 0 } }
		local text = joined(Math.Audit(ship))
		expect(string.find(text, "over its budget", 1, true) ~= nil).toEqual(true)
		expect(string.find(text, "collider is under the landing plane", 1, true) ~= nil).toEqual(true)
	end)
	it("a rotated-piece shadow rule: glass and neon never cast, small pieces never cast", function()
		expect(Math.CastsShadow({ module = 0, shape = "Block", size = { 4, 1, 1 }, offset = { 0, 0, 0 }, rotation = { 0, 0, 0 }, color = "#000000", material = "Glass" })).toEqual(false)
		expect(Math.CastsShadow({ module = 0, shape = "Block", size = { 1, 1, 1 }, offset = { 0, 0, 0 }, rotation = { 0, 0, 0 }, color = "#000000", material = "SmoothPlastic" })).toEqual(false)
		expect(Math.CastsShadow({ module = 0, shape = "Block", size = { 3, 1, 1 }, offset = { 0, 0, 0 }, rotation = { 0, 0, 0 }, color = "#000000", material = "SmoothPlastic" })).toEqual(true)
	end)
end)

describe("ShipArtMath live ship", function()
	it("maps world 1 to SproutHopper and world 2 to Icebreaker, never the experimental Halo Skiff", function()
		expect(Math.ShipForWorld(Data.Ships, Data.Names, 1)).toEqual("SproutHopper")
		expect(Math.ShipForWorld(Data.Ships, Data.Names, 2)).toEqual("Icebreaker")
		expect(Math.ShipForWorld(Data.Ships, Data.Names, 3)).toEqual(nil)
		expect(Math.ShipForWorld(Data.Ships, Data.Names, 99)).toEqual(nil)
	end)
	it("derives the stage from the installed count, clamped to the step count", function()
		local ship = Data.Ships.SproutHopper
		expect(Math.Stage(ship, 0)).toEqual(0)
		expect(Math.Stage(ship, 2)).toEqual(2)
		expect(Math.Stage(ship, 2.9)).toEqual(2)
		expect(Math.Stage(ship, -3)).toEqual(0)
		expect(Math.Stage(ship, 99)).toEqual(#ship.steps)
		expect(Math.Stage(ship, 0 / 0)).toEqual(0)
	end)
end)

return {}
