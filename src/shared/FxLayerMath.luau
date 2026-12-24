--!strict
-- ReplicatedStorage.Shared.FxLayerMath: turns a recipe (data/FxLayers) into the list of layers to draw for one play, under the
-- player's comfort settings and the particle budgets. Pure: no Instance, clock or camera, so tests/FxLayerMath.spec runs it headless.
-- Resolve(recipe, ctx):
--   Particles setting   counts are scaled by ctx.particleScale, never below Budget.MeaningfulMin (a layer still reads)
--   Reduced Motion      only Budget.ReducedKinds survive and their counts are halved; no energy beam
--   Flashes off         the glow's peak is softened and it lasts longer (a slow fade, never a pulse)
--   per-play budget     over Budget.ParticlesPerPlay[name], the last (heaviest) layers are dropped until it fits, but never the
--                       first layer; also capped at MaxLayers
--   live budget         ctx.liveParticles + this play must fit Budget.LiveParticles, same rule
-- Also: RecipeName (species and tier to a recipe key), TotalSeconds.

local FxLayers = require(script.Parent.data.FxLayers)

export type Ctx = { particleScale: number, reducedMotion: boolean, flashes: boolean, liveParticles: number }
export type Resolved = {
	form: string,
	delay: number,
	count: number,
	life: number,
	size: number,
	speed: number,
	tintMix: number,
	soft: boolean, -- a glow drawn softened (Flashes off)
}
export type Result = { layers: { Resolved }, particles: number, seconds: number, dropped: number }

local FxLayerMath = {}

-- The recipe key for a species id and/or tier: a species with its own recipe wins; an unknown tier falls back to Common.
function FxLayerMath.RecipeName(speciesId: string?, tier: string?): string
	if speciesId ~= nil then
		local own = FxLayers.SpeciesRecipes[speciesId]
		if own ~= nil then
			return own
		end
	end
	if tier ~= nil and FxLayers.Recipes[tier] ~= nil then
		return tier
	end
	return "Common"
end

function FxLayerMath.TotalSeconds(layers: { Resolved }): number
	local longest = 0
	for _, layer in layers do
		longest = math.max(longest, layer.delay + layer.life)
	end
	return longest
end

local function total(layers: { Resolved }): number
	local sum = 0
	for _, layer in layers do
		sum += layer.count
	end
	return sum
end

function FxLayerMath.Resolve(name: string, ctx: Ctx): Result
	local recipe = FxLayers.Recipes[name] or FxLayers.Recipes.Common
	local budget = FxLayers.Budget
	local out: { Resolved } = {}
	for _, layer in recipe.layers do
		local skip = ctx.reducedMotion and not budget.ReducedKinds[layer.form]
		if not skip and #out < budget.MaxLayers then
			local scale = ctx.particleScale * (if ctx.reducedMotion then budget.ReducedCountFactor else 1)
			local count = layer.count
			if layer.form == "sparks" or layer.form == "motes" then
				count = math.max(budget.MeaningfulMin, math.floor(layer.count * scale + 0.5))
			end
			local isGlow = layer.form == "glow"
			local soft = isGlow and not ctx.flashes
			table.insert(out, {
				form = layer.form,
				delay = layer.delay,
				count = count,
				life = if soft then math.max(layer.life, budget.GlowSoftLife) else layer.life,
				size = if isGlow then math.min(layer.size, budget.GlowMaxStuds) else layer.size,
				speed = if ctx.reducedMotion then layer.speed * 0.5 else layer.speed,
				tintMix = layer.tintMix,
				soft = soft,
			})
		end
	end
	local perPlay = budget.ParticlesPerPlay[name] or budget.ParticlesPerPlay.Common
	local live = math.max(0, budget.LiveParticles - ctx.liveParticles)
	local cap = math.min(perPlay, live)
	local dropped = 0
	while #out > 1 and total(out) > cap do
		table.remove(out)
		dropped += 1
	end
	return { layers = out, particles = total(out), seconds = FxLayerMath.TotalSeconds(out), dropped = dropped }
end

return FxLayerMath
