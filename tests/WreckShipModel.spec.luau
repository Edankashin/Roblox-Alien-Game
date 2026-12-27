--!strict
-- Round 19C: the modelled ship's rows (data/WreckShip.Round19C): the named groups, the part budget at every repair stage, one craft for every stage.
local Shared = game:GetService("ReplicatedStorage").Shared
local Data = require(Shared.data.WreckShip)
local Model = require(Shared.WreckShipModel)

local model = Data.Round19C
local pieces = Model.Pieces()

local function shownAt(piece: Data.Piece, stage: number, flying: boolean): boolean
	if piece.role == "scaffold" or piece.role == "collider" or piece.role == "smoke" or piece.role == "sparks" then
		return false
	end
	if piece.role == "plate" and not flying then
		return false
	end
	if (piece.group or "hull") ~= "hull" then
		return false
	end
	return (piece.from or 0) <= stage and (piece.to == nil or stage < piece.to)
end

local function count(stage: number, flying: boolean): number
	local n = 0
	for _, piece in ipairs(pieces) do
		if shownAt(piece, stage, flying) then
			n += 1
		end
	end
	return n
end

describe("modelled ship data", function()
	it("has every named group the owner's direction asks for", function()
		local seen: { [string]: number } = {}
		for _, piece in ipairs(pieces) do
			if piece.part then
				seen[piece.part] = (seen[piece.part] or 0) + 1
			end
		end
		for _, name in ipairs({ "Fuselage", "Nose", "Canopy", "WingL", "WingR", "FinL", "FinR", "EngineL", "EngineR", "HullPlate", "HullHole", "Skids" }) do
			expect((seen[name] or 0) > 0).toEqual(true)
		end
	end)
	it("stays inside the part budget at every stage and in flight", function()
		for stage = 0, 5 do
			expect(count(stage, false) <= model.MaxParts).toEqual(true)
			expect(count(stage, true) <= model.MaxParts).toEqual(true)
		end
		expect(#pieces <= 420).toEqual(true)
	end)
	it("gives every piece a known shape, a hex colour, a positive size and unique name", function()
		local names: { [string]: boolean } = {}
		for _, piece in ipairs(pieces) do
			expect(names[piece.name] == nil).toEqual(true)
			names[piece.name] = true
			expect(piece.shape == "Block" or piece.shape == "Wedge" or piece.shape == "CornerWedge" or piece.shape == "Cylinder" or piece.shape == "Ball").toEqual(true)
			expect(#piece.color).toEqual(6)
			for axis = 1, 3 do
				expect(piece.size[axis] > 0).toEqual(true)
			end
		end
	end)
	it("keeps the repair stages' differences in rows of the same ship", function()
		-- the open bay and the bent wing tip show only until their repair; the repaired plate, the lit engines and the straight tip after
		local function has(name: string, stage: number): boolean
			for _, piece in ipairs(pieces) do
				if piece.name == name then
					return shownAt(piece, stage, false)
				end
			end
			return false
		end
		expect(has("BayDark", 0)).toEqual(true)
		expect(has("BayDark", 1)).toEqual(false)
		expect(has("PanelOn", 0)).toEqual(false)
		expect(has("PanelOn", 1)).toEqual(true)
		expect(has("WingTipBentL", 4)).toEqual(true)
		expect(has("WingTipBentL", 5)).toEqual(false)
		expect(has("WingTipL", 5)).toEqual(true)
		expect(has("Crack1", 2)).toEqual(true)
		expect(has("Crack1", 3)).toEqual(false)
		expect(has("HullPlateSlab", 0)).toEqual(false) -- the wreck's plate is the real pickup
	end)
	it("draws the striped plate only on the flying ship, and only before the Hull Frame", function()
		local plateRows = 0
		for _, piece in ipairs(pieces) do
			if piece.role == "plate" then
				plateRows += 1
				expect(piece.part).toEqual("HullPlate")
				expect(shownAt(piece, 0, true)).toEqual(true)
				expect(shownAt(piece, 1, true)).toEqual(false)
			end
		end
		expect(plateRows >= 2).toEqual(true)
		expect(model.HullPlate.Size[1]).toEqual(3.9)
	end)
	it("keeps the 19B envelope: the thruster tails, wing tip, bay and door the scaffolds and the cinematic anchor to", function()
		local function at(name: string): { number }?
			for _, piece in ipairs(pieces) do
				if piece.name == name then
					return piece.at
				end
			end
			return nil
		end
		local coreL = at("EngineCoreL") :: { number }
		expect(coreL[3]).toEqual(2.8)
		expect(coreL[1] + 0.2 <= 18.2).toEqual(true)
		expect(at("WingTipL") ~= nil).toEqual(true)
		expect(at("DoorGlow") ~= nil).toEqual(true)
		expect(at("Ramp") ~= nil).toEqual(true)
	end)
	it("leaves the 19B list untouched", function()
		expect(#Data.Pieces >= 220).toEqual(true)
		expect(#Data.Pieces <= 380).toEqual(true)
	end)
end)
return true
