--!strict
-- data/WreckShip and data/ExpeditionStations (Round 18): the wreck's rows are valid and cover every repair stage.
local Shared = game:GetService("ReplicatedStorage").Shared
local Data = require(Shared.data.WreckShip)
local Stations = require(Shared.data.ExpeditionStations)
local Flags = require(Shared.data.Flags)

local function isHex(value: string): boolean
	return #value == 6 and string.match(value, "^%x%x%x%x%x%x$") ~= nil
end

describe("WreckShip data", function()
	it("has six stage poses and a level ship from the first repair", function()
		expect(#Data.Stages).toEqual(6)
		expect(Data.Stages[1].roll > 0).toEqual(true)
		expect(Data.Stages[2].roll).toEqual(0)
	end)
	it("has 220 to 380 pieces with unique names", function()
		expect(#Data.Pieces >= 220).toEqual(true)
		expect(#Data.Pieces <= 380).toEqual(true)
		local seen: { [string]: boolean } = {}
		local duplicates = 0
		for _, piece in ipairs(Data.Pieces) do
			if seen[piece.name] then
				duplicates += 1
			end
			seen[piece.name] = true
		end
		expect(duplicates).toEqual(0)
	end)
	it("gives every piece a valid shape, size, colour and stage window", function()
		local shapes: { [string]: boolean } = { Block = true, Wedge = true, Cylinder = true, Ball = true }
		local bad: { string } = {}
		for _, piece in ipairs(Data.Pieces) do
			local to = piece.to
			if not shapes[piece.shape] or not isHex(piece.color) or #piece.size ~= 3 or #piece.at ~= 3 then
				table.insert(bad, piece.name)
			elseif to ~= nil and to <= (piece.from or 0) then
				table.insert(bad, piece.name)
			elseif piece.shape == "Wedge" and piece.face == nil then
				table.insert(bad, piece.name)
			elseif piece.group ~= nil and piece.group ~= "hull" and piece.group ~= "ground" and Data.Groups[piece.group] == nil then
				table.insert(bad, piece.name)
			end
		end
		expect(table.concat(bad, ", ")).toEqual("")
	end)
	it("has scaffolds for each of the five modules", function()
		local found: { [number]: boolean } = {}
		for _, piece in ipairs(Data.Pieces) do
			if piece.role == "scaffold" and piece.module then
				found[piece.module] = true
			end
		end
		for module = 1, 5 do
			expect(found[module]).toEqual(true)
		end
	end)
	it("has a fund crate with slots", function()
		expect(#Data.Fund.Slots >= 10).toEqual(true)
	end)
end)

describe("ExpeditionStations data", function()
	it("covers the three World 1 stations with working equipment", function()
		for _, job in ipairs({ "Gather", "Build", "Spark" }) do
			local look = Stations[1][job]
			expect(look ~= nil).toEqual(true)
			local reacts = 0
			for _, piece in ipairs(look.pieces) do
				expect(isHex(piece.color)).toEqual(true)
				if piece.on or piece.loop or piece.light then
					reacts += 1
				end
			end
			expect(reacts >= 3).toEqual(true)
		end
	end)
end)

describe("Round18 flag", function()
	it("is off by default", function()
		expect(Flags.Round18).toEqual(false)
	end)
end)

return {}
