--!strict
-- Shared/WorldRuleMath, data/WorldRules, data/Traversal and World 3's generated traversal, Modules.Planned, KeyMaterials and Field Notes.
local Shared = game:GetService("ReplicatedStorage").Shared
local M = require(Shared.WorldRuleMath)
local Rules = require(Shared.data.WorldRules).Rules
local Traversal = require(Shared.data.Traversal)
local T3 = require(Shared.data.Traversal3)
local Modules = require(Shared.data.Modules)
local Materials = require(Shared.data.KeyMaterials)
local Quests = require(Shared.data.Quests)
local Worlds = require(Shared.data.Worlds)
local Config = require(Shared.data.Config)

local G = Traversal.Limits.Gravity
local rule = Rules.PowerSurge

describe("world rule multipliers", function()
	it("is neutral by day with no surge, busy at night, strongest in the area during the surge", function()
		local l, d = M.Multipliers(rule, false, false, false)
		expect(l).toEqual(1)
		expect(d).toEqual(1)
		l, d = M.Multipliers(rule, false, true, true)
		expect(d).toEqual(rule.nightDensity)
		expect(l).toEqual(rule.nightLuck)
		l, d = M.Multipliers(rule, true, true, false)
		expect(d).toEqual(rule.nightDensity)
		l, d = M.Multipliers(rule, true, true, true)
		expect(l).toEqual(rule.nightLuck * rule.areaLuck)
		expect(d).toEqual(rule.nightDensity * rule.areaDensity)
	end)
	it("keeps the boosted luck under the cap with the Server Farm spot", function()
		expect(rule.areaLuck * 2.5 <= Config.LuckCap).toEqual(true)
	end)
	it("finds the core room by point", function()
		local a = M.AreaAt(T3.SpecialAreas, -66, 0, rule.areaId)
		expect(a ~= nil).toEqual(true)
		expect(M.AreaAt(T3.SpecialAreas, 0, 0, rule.areaId) == nil).toEqual(true)
	end)
	it("names an area that exists", function()
		expect(M.AreaAt(T3.SpecialAreas, -66, 0, rule.areaId :: string) ~= nil).toEqual(true)
		expect(Worlds[3].rule).toEqual("PowerSurge")
		expect(Worlds[3].weather.special.id).toEqual(rule.condition)
	end)
end)

describe("vents", function()
	it("every vent lands where it says within its flight time", function()
		local all = {}
		for _, v in ipairs(T3.Vents) do table.insert(all, v) end
		for _, v in ipairs(T3.Arcade.Stages) do table.insert(all, v) end
		for _, v in ipairs(all) do
			local vx, vy, vz, t = M.VentVelocity(v, G)
			expect(math.abs(v.x + vx * t - v.tx) < 1e-6).toEqual(true)
			expect(math.abs(v.z + vz * t - v.tz) < 1e-6).toEqual(true)
			expect(math.abs(v.y + vy * t - 0.5 * G * t * t - v.ty) < 1e-6).toEqual(true)
			expect(t <= Traversal.Limits.MaxVentSeconds).toEqual(true)
			expect(math.sqrt(vx * vx + vz * vz) <= Traversal.Limits.MaxVentHorizontal).toEqual(true)
			expect(vy <= 130).toEqual(true) -- MoveGuard MaxRiseStudsPerSecond
		end
	end)
	it("fires on the pad, not over it", function()
		expect(M.OnPad(0, 3, 0, 0, 0, 0, 3, 3, 4)).toEqual(true)
		expect(M.OnPad(0, 12, 0, 0, 0, 0, 3, 3, 4)).toEqual(false)
		expect(M.OnPad(5, 3, 0, 0, 0, 0, 3, 3, 4)).toEqual(false)
	end)
	it("keeps the jet boost under the rise limit", function()
		expect(M.JetVelocity(Traversal.JetBoost.RiseStuds, G) <= 130).toEqual(true)
	end)
end)

describe("zip lines", function()
	it("run downhill and under the length limit, and ride end to end", function()
		for _, z in ipairs(T3.Zips) do
			expect(z.by < z.ay).toEqual(true)
			expect(M.ZipLength(z) <= Traversal.Limits.MaxZipStuds).toEqual(true)
			local x, y, zz = M.ZipPoint(z, 1)
			expect(x == z.bx and y == z.by and zz == z.bz).toEqual(true)
			expect(M.ZipSeconds(z, Traversal.Zip.SpeedStudsPerSecond) > 0).toEqual(true)
		end
	end)
	it("answers requests in order", function()
		local _, r = M.CanZip(false, true, false, false, 0, 1, 12)
		expect(r).toEqual("NoZip")
		_, r = M.CanZip(true, false, false, false, 0, 1, 12)
		expect(r).toEqual("Dead")
		_, r = M.CanZip(true, true, true, false, 0, 1, 12)
		expect(r).toEqual("Busy")
		_, r = M.CanZip(true, true, false, false, 1, 1, 12)
		expect(r).toEqual("Cooldown")
		_, r = M.CanZip(true, true, false, false, 0, 99, 12)
		expect(r).toEqual("TooFar")
		expect(M.CanZip(true, true, false, false, 0, 3, 12)).toEqual(true)
	end)
end)

describe("falls", function()
	it("recovers below the plane at the nearest pad", function()
		expect(M.ShouldRecover(-20, 0, T3.KillBelow)).toEqual(true)
		expect(M.ShouldRecover(2, 0, T3.KillBelow)).toEqual(false)
		local pad = M.NearestPad(T3.RespawnPads, 52, -10)
		expect(pad ~= nil and pad.id == "Podium").toEqual(true)
		expect(M.NearestPad({}, 0, 0) == nil).toEqual(true)
	end)
	it("has pads on every roof a vent or zip lands on", function()
		for _, v in ipairs(T3.Vents) do
			local pad = M.NearestPad(T3.RespawnPads, v.tx, v.tz)
			expect(pad ~= nil and math.abs(pad.y - v.ty) <= 8).toEqual(true)
		end
	end)
end)

describe("World 3 economy data", function()
	it("keeps the World 3 modules to the pacing target while the world stays unbuilt", function()
		local total, weight = 0, 0
		local last = 0
		for _, m in ipairs(Modules.Worlds[3]) do
			total += m.scrap
			weight += m.weight
			-- R12: "Light Up Neon Nexus" splits the last stretch, so the costs rise to the Link Array and then ease for the two halves
			expect(m.scrap >= last or m.id == "CityGrid").toEqual(true)
			last = m.scrap
			expect(Materials[m.keyMaterial] ~= nil).toEqual(true)
			expect(Materials[m.keyMaterial].condition == "Any" or Materials[m.keyMaterial].condition == "Quest").toEqual(true)
		end
		expect(math.abs(weight - 1) < 1e-9).toEqual(true)
		-- 6 to 7 h at about 7,000 Scrap/min: 2.5 M to 3.3 M
		-- the owner-approved dev scale (data/Modules DevScrapScale, 2026-12-23) multiplies every World 3 cost; the table is judged unscaled
		local scale = Modules.DevScrapScale[3] or 1
		expect(total / scale >= 2500000 and total / scale <= 3300000).toEqual(true)
		expect(Worlds[3].built).toEqual(false)
		expect(Worlds[3].placeId).toEqual(0)
	end)
	it("gives Field Notes five steps with the Jet Boost at step 2", function()
		expect(#Quests.FieldNotes[3]).toEqual(5)
		expect(Quests.FieldNotes[3][2].rewards[1].id).toEqual("JetBoost")
	end)
end)

return {}
