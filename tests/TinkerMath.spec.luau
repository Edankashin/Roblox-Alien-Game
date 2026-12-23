--!strict
-- Shared/TinkerMath: the Gadget Nook's work cycle, Dot's hop trigger, the signs' lighting order and the hop arc; and the World 3 data it reads
-- (data/Tinker, the Tinker job, the first three species and the Link Array module).
local Shared = game:GetService("ReplicatedStorage").Shared
local TinkerMath = require(Shared.TinkerMath)
local Data = require(Shared.data.Tinker)
local Species = require(Shared.data.Species)
local Jobs = require(Shared.data.Jobs)
local Modules = require(Shared.data.Modules)
local Economy = require(Shared.Economy)

local function hop(over: { [string]: any }): TinkerMath.IntroInput
	local base = { codexHasSpecies = false, spawnActive = false, distance = 10, radius = 18, sinceLeft = nil, retrySeconds = 20 }
	for key, value in pairs(over) do
		base[key] = value
	end
	return base :: any
end

describe("TinkerMath.Advance", function()
	it("banks work at the station's speed until a cycle is whole", function()
		local progress, cycles = TinkerMath.Advance(0, 1, 1, 40, 5, 1)
		expect(progress).toEqual(1)
		expect(cycles).toEqual(0)
		progress, cycles = TinkerMath.Advance(39.5, 1, 1, 40, 5, 1)
		expect(cycles).toEqual(1)
		expect(math.abs(progress - 0.5) < 1e-9).toEqual(true)
	end)
	it("a faster crew finishes sooner", function()
		local _, slow = TinkerMath.Advance(38, 1, 1, 40, 5, 1)
		local _, fast = TinkerMath.Advance(38, 1, 3, 40, 5, 1)
		expect(slow).toEqual(0)
		expect(fast).toEqual(1)
	end)
	it("nobody seated or a zero cycle banks and fires nothing", function()
		local progress, cycles = TinkerMath.Advance(12, 1, 0, 40, 5, 1)
		expect(progress).toEqual(12)
		expect(cycles).toEqual(0)
		_, cycles = TinkerMath.Advance(12, 1, 2, 0, 5, 1)
		expect(cycles).toEqual(0)
	end)
	it("a stalled step is clamped and the cycle count is capped, never a burst", function()
		local progress, cycles = TinkerMath.Advance(0, 1000, 1, 40, 5, 1)
		expect(cycles).toEqual(0)
		expect(progress).toEqual(5)
		_, cycles = TinkerMath.Advance(0, 5, 100, 40, 5, 1)
		expect(cycles).toEqual(1)
		local rest = TinkerMath.Advance(30, -4, 1, 40, 5, 1)
		expect(rest).toEqual(30) -- a negative dt adds nothing
	end)
	it("the rest always stays under one cycle", function()
		local rest = TinkerMath.Advance(39, 5, 50, 40, 5, 1)
		expect(rest < 40).toEqual(true)
	end)
end)

describe("TinkerMath.ShouldHop", function()
	it("hops for a player near the light who has not met Dot", function()
		expect(TinkerMath.ShouldHop(hop({}))).toEqual(true)
	end)
	it("not once caught, while one is out, far away or without a character", function()
		expect(TinkerMath.ShouldHop(hop({ codexHasSpecies = true }))).toEqual(false)
		expect(TinkerMath.ShouldHop(hop({ spawnActive = true }))).toEqual(false)
		expect(TinkerMath.ShouldHop(hop({ distance = 40 }))).toEqual(false)
		local away = hop({})
		away.distance = nil
		expect(TinkerMath.ShouldHop(away)).toEqual(false)
	end)
	it("waits after a Dot that left uncaught, then tries again", function()
		expect(TinkerMath.ShouldHop(hop({ sinceLeft = 5 }))).toEqual(false)
		expect(TinkerMath.ShouldHop(hop({ sinceLeft = 21 }))).toEqual(true)
	end)
end)

describe("TinkerMath.SignsLit", function()
	it("lights one more sign each step, in order", function()
		expect(TinkerMath.SignsLit(-1, 5, 0.25, 12)).toEqual(0)
		expect(TinkerMath.SignsLit(0, 5, 0.25, 12)).toEqual(1)
		expect(TinkerMath.SignsLit(0.5, 5, 0.25, 12)).toEqual(3)
		expect(TinkerMath.SignsLit(5, 5, 0.25, 12)).toEqual(5)
	end)
	it("all go dark together after the lit time", function()
		expect(TinkerMath.SignsLit(1 + 12 - 0.01, 5, 0.25, 12)).toEqual(5)
		expect(TinkerMath.SignsLit(1 + 12, 5, 0.25, 12)).toEqual(0)
	end)
end)

describe("TinkerMath.HopPoint and SlotPoint", function()
	it("starts and ends on the endpoints and peaks at the height", function()
		local x0, y0, z0 = TinkerMath.HopPoint(0, 10, 0, 6, 0, 8, 5, 0)
		expect(x0 == 0 and y0 == 10 and z0 == 0).toEqual(true)
		local x1, y1, z1 = TinkerMath.HopPoint(0, 10, 0, 6, 0, 8, 5, 1)
		expect(x1 == 6 and y1 == 0 and z1 == 8).toEqual(true)
		local _, ym = TinkerMath.HopPoint(0, 0, 0, 0, 0, 0, 5, 0.5)
		expect(ym).toEqual(5)
	end)
	it("a slot sits along the station's slot direction", function()
		local x, z = TinkerMath.SlotPoint(-8, 27, -1, 0, 3.5, 3, 2)
		expect(x).toEqual(-14.5)
		expect(z).toEqual(27)
	end)
end)

describe("World 3 data", function()
	it("the Tinker job is in the order and unlocks with World 3", function()
		expect(table.find(Jobs.Order, "Tinker") ~= nil).toEqual(true)
		expect(Jobs.Jobs.Tinker.unlockWorld).toEqual(3)
	end)
	it("Dot is the Common Tinker worker, Mags an Uncommon, Kevin an Epic, all World 3, Dot and Mags marked DEV ART in data", function()
		expect(Species.ById.Dot.tier).toEqual("Common")
		expect(Species.ById.Dot.jobs[1].job).toEqual("Tinker")
		expect(Species.ById.Mags.tier).toEqual("Uncommon")
		expect(Species.ById.Kevin.tier).toEqual("Epic")
		for _, id in ipairs({ "Dot", "Mags", "Kevin" }) do
			expect(Species.ById[id].world).toEqual(3)
		end
		expect(Species.ById[Data.Intro.Species] ~= nil).toEqual(true)
	end)
	it("a Dot can work the Tinker job only once the ship has reached World 3", function()
		local dot = Species.ById.Dot
		expect(#Economy.jobsFor(dot, 2)).toEqual(0)
		expect(Economy.jobsFor(dot, 3)[1]).toEqual("Tinker")
	end)
	it("the ship of World 3 is six parts (R12 added Light Up Neon Nexus), none needs an Epic, a Chase or a weather material but the Warden's Core", function()
		local list = Modules.Worlds[3]
		expect(#list).toEqual(6)
		local KeyMaterials = require(Shared.data.KeyMaterials)
		local quest = 0
		for _, def in ipairs(list) do
			local material = KeyMaterials[def.keyMaterial]
			expect(material.world).toEqual(3)
			if material.condition == "Quest" then
				quest += 1
			else
				expect(material.condition).toEqual("Any")
			end
		end
		expect(quest).toEqual(1)
		expect(list[4].job).toEqual("Tinker")
	end)
	it("the signs and the light fit the plan: the row has a colour per sign", function()
		expect(#Data.Signs.LitColors >= Data.Signs.Count).toEqual(true)
		expect(#Data.Intro.Blink).toEqual(#Data.Intro.LensColors)
	end)
end)

return {}
