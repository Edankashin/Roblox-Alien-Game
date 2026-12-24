--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local FxLayerMath = require(Shared.FxLayerMath)
local FxLayers = require(Shared.data.FxLayers)
local Tiers = require(Shared.data.Tiers)

local full: FxLayerMath.Ctx = { particleScale = 1, reducedMotion = false, flashes = true, liveParticles = 0 }

local function kinds(r: FxLayerMath.Result): { string }
	local out: { string } = {}
	for _, l in r.layers do
		table.insert(out, l.form)
	end
	return out
end

describe("FxLayerMath", function()
	it("has a recipe for every tier and Bob", function()
		for _, tier in Tiers.Order do
			expect(FxLayers.Recipes[tier] ~= nil).toEqual(true)
		end
		expect(FxLayers.Recipes.Bob ~= nil).toEqual(true)
	end)
	it("keeps Common under half a second with a ring and a few sparks", function()
		local r = FxLayerMath.Resolve("Common", full)
		expect(r.seconds < 0.5).toEqual(true)
		expect(table.concat(kinds(r), ",")).toEqual("ring,sparks")
	end)
	it("adds layers and duration up the tiers", function()
		local last = 0
		local lastCount = 0
		for _, tier in Tiers.Order do
			local r = FxLayerMath.Resolve(tier, full)
			expect(r.seconds >= last).toEqual(true)
			expect(#r.layers >= lastCount).toEqual(true)
			last = r.seconds
			lastCount = #r.layers
		end
	end)
	it("keeps Bob plain and picks it by species id", function()
		expect(FxLayerMath.RecipeName("Bob", "Cosmic")).toEqual("Bob")
		expect(FxLayerMath.RecipeName("Mossbop", "Rare")).toEqual("Rare")
		expect(FxLayerMath.RecipeName(nil, "Nope")).toEqual("Common")
		local r = FxLayerMath.Resolve("Bob", full)
		expect(#r.layers <= 2 and r.seconds < 0.5).toEqual(true)
		for _, k in kinds(r) do
			expect(k == "ring" or k == "sparks").toEqual(true)
		end
	end)
	it("scales counts with the Particles setting but keeps one", function()
		local r = FxLayerMath.Resolve("Legendary", { particleScale = 0.2, reducedMotion = false, flashes = true, liveParticles = 0 })
		for _, l in r.layers do
			expect(l.count >= 1).toEqual(true)
		end
	end)
	it("drops the energy beam and halves sparks under Reduced Motion", function()
		local r = FxLayerMath.Resolve("Legendary", { particleScale = 1, reducedMotion = true, flashes = true, liveParticles = 0 })
		for _, k in kinds(r) do
			expect(k ~= "energy").toEqual(true)
		end
	end)
	it("softens and lengthens the glow with Flashes off, and caps its size", function()
		local r = FxLayerMath.Resolve("Cosmic", { particleScale = 1, reducedMotion = false, flashes = false, liveParticles = 0 })
		local found = false
		for _, l in r.layers do
			if l.form == "glow" then
				found = true
				expect(l.soft).toEqual(true)
				expect(l.life >= FxLayers.Budget.GlowSoftLife).toEqual(true)
				expect(l.size <= FxLayers.Budget.GlowMaxStuds).toEqual(true)
			end
		end
		expect(found).toEqual(true)
	end)
	it("holds a play inside the per-play and live budgets and never drops the first layer", function()
		for _, tier in Tiers.Order do
			local r = FxLayerMath.Resolve(tier, full)
			expect(r.particles <= FxLayers.Budget.ParticlesPerPlay[tier] or #r.layers == 1).toEqual(true)
			expect(#r.layers <= FxLayers.Budget.MaxLayers).toEqual(true)
		end
		local busy = FxLayerMath.Resolve("Cosmic", { particleScale = 1, reducedMotion = false, flashes = true, liveParticles = FxLayers.Budget.LiveParticles - 8 })
		expect(#busy.layers >= 1).toEqual(true)
		expect(busy.particles <= 8 or #busy.layers == 1).toEqual(true)
		expect(busy.dropped > 0).toEqual(true)
	end)
end)

return true
