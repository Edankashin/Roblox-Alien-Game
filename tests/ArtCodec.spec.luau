--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local ArtCodec = require(Shared.ArtCodec)

-- A 4 x 3 picture made by tools/art/png_to_luau.py: row 1 clear, row 2 four red pixels, row 3 half-alpha blue, two clear, green.
local SAMPLE: ArtCodec.Packed = {
	width = 4,
	height = 3,
	palette = "00000000FF0000FF0000FF8000FF00FF",
	data = "###&#$#&#%#####$#&##",
}

-- The pixel's four bytes as one string, so toEqual compares values (it compares tables by reference).
local function pixel(buf: buffer, index: number): string
	local o = index * 4
	return table.concat({ buffer.readu8(buf, o), buffer.readu8(buf, o + 1), buffer.readu8(buf, o + 2), buffer.readu8(buf, o + 3) }, ",")
end

describe("ArtCodec.Decode", function()
	it("round-trips a small known picture", function()
		local buf, reason = ArtCodec.Decode(SAMPLE)
		expect(reason).toEqual(nil)
		local b = buf :: buffer
		expect(buffer.len(b)).toEqual(48)
		expect(pixel(b, 0)).toEqual("0,0,0,0")
		expect(pixel(b, 4)).toEqual("255,0,0,255")
		expect(pixel(b, 7)).toEqual("255,0,0,255")
		expect(pixel(b, 8)).toEqual("0,0,255,128")
		expect(pixel(b, 9)).toEqual("0,0,0,0")
		expect(pixel(b, 11)).toEqual("0,255,0,255")
	end)
	it("rejects a picture with too few or too many pixels", function()
		local short = ArtCodec.Decode({ width = 4, height = 4, palette = SAMPLE.palette, data = SAMPLE.data })
		expect(short).toEqual(nil)
		local long = ArtCodec.Decode({ width = 2, height = 2, palette = SAMPLE.palette, data = SAMPLE.data })
		expect(long).toEqual(nil)
	end)
	it("rejects a bad palette index and a bad character", function()
		expect((ArtCodec.Decode({ width = 1, height = 1, palette = "00000000", data = "#%##" }))).toEqual(nil)
		expect((ArtCodec.Decode({ width = 1, height = 1, palette = "00000000", data = "\\###" }))).toEqual(nil)
	end)
end)

return true
