--!strict
-- data/EffectsCube: where data/Effects' points sit on the cube models, and Shared/EffectsMath.PlaceOn, which reads it for a model
-- carrying the CubeModel attribute. The table against data/CubeAssets, data/RigsCube and data/Effects; the placing rules.
local Shared = game:GetService("ReplicatedStorage").Shared
local EffectsMath = require(Shared.EffectsMath)
local Effects = require(Shared.data.Effects)
local EffectsCube = require(Shared.data.EffectsCube)
local CubeAssets = require(Shared.data.CubeAssets)
local RigsCube = require(Shared.data.RigsCube)

local function yes(_: string): boolean
	return true
end
local function no(_: string): boolean
	return false
end

local function cubeParts(id: string): { [string]: boolean }
	local out: { [string]: boolean } = {}
	local row = RigsCube.Species[id]
	if row then
		for _, part in ipairs(row.parts) do
			out[part.name] = true
		end
	end
	return out
end

-- The point names a species' layers use (at, to, signature).
local function usedPoints(id: string): { [string]: boolean }
	local out: { [string]: boolean } = {}
	local fx = Effects.Species[id]
	if fx then
		if fx.signature then
			out[fx.signature] = true
		end
		for _, layer in ipairs(fx.layers) do
			out[layer.at] = true
			if layer.to then
				out[layer.to] = true
			end
		end
	end
	return out
end

describe("data/EffectsCube", function()
	it("has rows only for species with a cube model, and entries only for points that species uses", function()
		for id, row in pairs(EffectsCube.Points) do
			expect((CubeAssets.AssetIds :: { [string]: number })[id] ~= nil).toEqual(true)
			expect(RigsCube.Species[id] ~= nil).toEqual(true)
			local used = usedPoints(id)
			for name in pairs(row) do
				expect(EffectsMath.IsPoint(name)).toEqual(true)
				expect(used[name]).toEqual(true)
			end
		end
	end)

	it("writes every entry as a fixed point inside the bounds or as a spot on a moving part of the cube rig row", function()
		for id, row in pairs(EffectsCube.Points) do
			local parts = cubeParts(id)
			for _, entry in pairs(row) do
				if entry.part ~= nil then
					-- a moving part of the cube row, or the static Body mesh every cube model has
					expect(entry.part == "Body" or parts[entry.part] == true).toEqual(true)
					local spot = entry.spot :: { number }
					expect(#spot).toEqual(3)
					for _, value in ipairs(spot) do
						expect(value >= -0.75 and value <= 0.75).toEqual(true)
					end
					expect(entry.x).toEqual(nil)
				else
					local x, y, z = entry.x :: number, entry.y :: number, entry.z :: number
					expect(x >= -0.5 and x <= 0.5).toEqual(true)
					expect(y >= 0 and y <= 1.25).toEqual(true)
					expect(z >= -0.5 and z <= 0.5).toEqual(true)
					expect(entry.spot).toEqual(nil)
				end
			end
		end
	end)

	it("leaves no piece of a cube species to fall back: a piece whose part the cube model lacks has an entry", function()
		for id in pairs(CubeAssets.AssetIds :: { [string]: number }) do
			local parts = cubeParts(id)
			local row = EffectsCube.Points[id] or {}
			for name in pairs(usedPoints(id)) do
				local piece = Effects.Pieces[name]
				if piece ~= nil then
					-- a piece is an old model's prop: on the cube model it needs its own place, even where a part shares the name
					expect(row[name] ~= nil).toEqual(true)
					expect(parts[piece.part] == true or row[name] ~= nil).toEqual(true)
				end
			end
		end
	end)
end)

describe("EffectsMath.PlaceOn", function()
	it("is Place for a model that is not a cube model, and for a point without an entry", function()
		local old = EffectsMath.PlaceOn("Radish", "Sunstones", false, yes)
		expect(old.part).toEqual("sunstone")
		expect(old.modelAxes).toEqual(nil)
		expect(old.point).toEqual(nil)
		local top = EffectsMath.PlaceOn("Radish", "Top", true, yes)
		expect(top.part).toEqual(nil)
		expect(top.region).toEqual("Top")
		expect(top.point).toEqual(nil)
		local none = EffectsMath.PlaceOn("Mossbop", "Top", true, yes)
		expect(none.region).toEqual("Top")
	end)

	it("hangs a part entry on the cube part along the model's axes, and falls back to the region without the part", function()
		local place = EffectsMath.PlaceOn("Radish", "Sunstones", true, yes)
		expect(place.part).toEqual("halo")
		expect(place.modelAxes).toEqual(true)
		expect(place.z).toBeClose(-0.5, 1e-9)
		local missing = EffectsMath.PlaceOn("Radish", "Sunstones", true, no)
		expect(missing.part).toEqual(nil)
		expect(missing.point).toEqual(nil)
		expect(missing.region).toEqual(Effects.Pieces.Sunstones.region)
	end)

	it("hangs a point of the static body on the Body part, and places a fixed point of a box", function()
		local place = EffectsMath.PlaceOn("Spookum", "Candles", true, yes)
		expect(place.part).toEqual("Body")
		expect(place.modelAxes).toEqual(true)
		expect(place.point).toEqual(nil)
		local x, y, z = EffectsMath.PointOffset({ x = 0.25, y = 0.5, z = -0.5 }, -1, 0, -2, 2, 3, 4)
		expect(x).toBeClose(0.5, 1e-9)
		expect(y).toBeClose(1.5, 1e-9)
		expect(z).toBeClose(-2, 1e-9)
	end)

	it("can move a plain region for one species (Reindazzle's nose light rides the nose)", function()
		local place = EffectsMath.PlaceOn("Reindazzle", "Mouth", true, yes)
		expect(place.part).toEqual("noseL")
		expect(place.region).toEqual("Mouth")
		expect(EffectsMath.PlaceOn("Sparkfox", "Mouth", true, yes).part).toEqual(nil)
	end)
end)
return true
