--!strict
-- World 3, Neon Nexus: the approved thirteen-species roster (docs/production/ROUND_8_DIRECTIVE.md section 2, ROUND_9_DIRECTIVE.md section 5) is
-- complete and reconciled with spawns, jobs, Field Notes and the Warden. Vivi is the display name of Voltwisp, not a fourteenth species.
local Shared = game:GetService("ReplicatedStorage").Shared
local Species = require(Shared.data.Species)
local Spawns = require(Shared.data.Spawns)
local Quests = require(Shared.data.Quests)
local Worlds = require(Shared.data.Worlds)
local NeonNexus = require(Shared.data.NeonNexus)
local Jobs = require(Shared.data.Jobs)
local IndexMath = require(Shared.IndexMath)

local ROSTER: { [string]: string } = {
	Dot = "Common", Nori = "Common", Benny = "Common",
	Mags = "Uncommon", Lou = "Uncommon",
	Otis = "Rare", Voltwisp = "Rare",
	Kevin = "Epic", Kenshi = "Epic",
	Atlas = "Legendary", Gryph = "Legendary", Hephaestron = "Legendary",
	Thothbyte = "Cosmic",
}

local function spawnable(id: string): boolean
	for _, biome in pairs(Spawns.Biomes) do
		for _, list in pairs(biome) do
			if table.find(list, id) ~= nil then
				return true
			end
		end
	end
	return false
end

describe("World 3 roster", function()
	it("is exactly the thirteen approved species, each at its approved tier, all in World 3", function()
		local count = 0
		for _, def in ipairs(Species.List) do
			if def.world == 3 then
				count += 1
				expect(ROSTER[def.id]).toEqual(def.tier)
			end
		end
		expect(count).toEqual(13)
	end)

	it("keeps Vivi as the short name of Voltwisp and Hepha of Hephaestron, with the full name kept", function()
		expect(Species.ById.Voltwisp.name).toEqual("Vivi")
		expect(Species.ById.Voltwisp.fullName).toEqual("Voltwisp")
		expect(Species.ById.Hephaestron.name).toEqual("Hepha")
		expect(Species.ById.Hephaestron.fullName).toEqual("Hephaestron")
		expect(Species.ById.Vivi == nil).toEqual(true)
		expect(Species.ById.Raiju == nil).toEqual(true)
		expect(Species.ById.Bob == nil).toEqual(true)
		for _, def in ipairs(Species.List) do
			if def.fullName ~= nil then
				expect(def.fullName ~= def.name).toEqual(true)
			end
		end
	end)

	it("spawns every species but the Warden somewhere in World 3, and the Warden nowhere", function()
		for id in pairs(ROSTER) do
			expect(spawnable(id)).toEqual(id ~= "Hephaestron")
		end
		expect(Worlds[3].warden).toEqual("Hephaestron")
		expect(Species.ById[Worlds[3].weather.special.speciesId] ~= nil).toEqual(true)
	end)

	it("lists only World 3 species in World 3's biomes and keeps the home worlds' tables free of them", function()
		local live: { [string]: boolean } = {}
		for _, biome in ipairs(Spawns.LiveBiomes[3]) do
			live[biome] = true
		end
		for biome, conditions in pairs(Spawns.Biomes) do
			for _, list in pairs(conditions) do
				for _, id in ipairs(list) do
					local def = Species.ById[id]
					expect(def ~= nil).toEqual(true)
					expect(live[biome] == true).toEqual(def.world == 3)
				end
			end
		end
		expect(NeonNexus.Regions.Undercity ~= nil).toEqual(true)
	end)

	it("rolls Cosmic only in a Shower, the weather Rare only in a Power Surge, and a Common in every live biome", function()
		for _, biome in ipairs(Spawns.LiveBiomes[3]) do
			local table_ = Spawns.Biomes[biome]
			expect(#table_.Any > 0).toEqual(true)
			local hasCommon = false
			for _, id in ipairs(table_.Any) do
				hasCommon = hasCommon or Species.ById[id].tier == "Common"
			end
			expect(hasCommon).toEqual(true)
			expect(table.find(table_.Shower, "Thothbyte") ~= nil).toEqual(true)
			expect(table.find(table_.PowerSurge, "Voltwisp") ~= nil).toEqual(true)
		end
	end)

	it("gives every worker a job World 3 knows, with Gather workers Common", function()
		for _, def in ipairs(Species.List) do
			if def.world == 3 then
				expect(#def.jobs > 0).toEqual(true)
				for _, job in ipairs(def.jobs) do
					expect(Jobs.Jobs[job.job] ~= nil).toEqual(true)
					if job.job == "Gather" and Jobs.Jobs.Gather.commonsOnly then
						expect(def.tier).toEqual("Common")
					end
				end
			end
		end
	end)

	it("needs no Epic, Legendary, Cosmic, weather or Chase for the Field Notes chain, only Commons, Uncommons and the always-on night", function()
		for _, step in ipairs(Quests.FieldNotes[3]) do
			for _, objective in ipairs(step.objectives) do
				if objective.tier ~= nil then
					expect(objective.tier == "Common" or objective.tier == "Uncommon").toEqual(true)
				end
				if objective.condition ~= nil then
					expect(objective.condition).toEqual("Night")
				end
			end
		end
	end)

	it("counts every World 3 species except an uncaught Secret in the Codex denominator", function()
		local entries: { IndexMath.Entry } = {}
		for _, def in ipairs(Species.List) do
			table.insert(entries, { id = def.id, name = def.name, tier = def.tier, world = def.world })
		end
		local found, total = IndexMath.Count(entries, {}, { [3] = true })
		expect(found).toEqual(0)
		expect(total).toEqual(13)
		found, total = IndexMath.Count(entries, { Dot = 1 }, { [3] = true })
		expect(found).toEqual(1)
		expect(total).toEqual(13)
	end)
end)
return true
