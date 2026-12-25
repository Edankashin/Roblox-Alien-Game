--!strict
-- ReplicatedStorage.Shared.ArtCodec: the pure decoder for the packed pictures in StarterPlayerScripts.Client.UI.art (Round 19A,
-- written by tools/art/png_to_luau.py). A picture is { width, height, palette, data }. `palette` is RRGGBBAA hex, eight characters
-- a colour. `data` is run-length encoded, four characters a run: a palette index then a run length minus one, each two base-91
-- digits over the printable ASCII "#" to "~" without the backslash. Decode gives RGBA8 bytes in a buffer, row major, top row first.
-- No Roblox services: the headless specs run it (tests/ArtCodec.spec.luau).
local ArtCodec = {}

export type Packed = { width: number, height: number, palette: string, data: string }

local BASE = 91
local FIRST = 35 -- "#"
local BACKSLASH = 92

local function digit(code: number): number
	if code == BACKSLASH or code < FIRST or code > 126 then
		return -1
	end
	return if code > BACKSLASH then code - FIRST - 1 else code - FIRST
end

function ArtCodec.Palette(palette: string): { number }
	local colours = {}
	for i = 1, #palette, 8 do
		local value = tonumber(string.sub(palette, i, i + 7), 16)
		if value == nil then
			return {}
		end
		table.insert(colours, value)
	end
	return colours
end

-- Returns the RGBA8 buffer, or nil with a reason when the picture is malformed.
function ArtCodec.Decode(picture: Packed): (buffer?, string?)
	local width, height = picture.width, picture.height
	if width < 1 or height < 1 or width ~= math.floor(width) or height ~= math.floor(height) then
		return nil, "bad size"
	end
	local colours = ArtCodec.Palette(picture.palette)
	if #colours == 0 then
		return nil, "bad palette"
	end
	local total = width * height
	local out = buffer.create(total * 4)
	local data = picture.data
	local written = 0
	for i = 1, #data - 3, 4 do
		local a, b, c, d = string.byte(data, i, i + 3)
		local ia, ib, ic, id = digit(a), digit(b), digit(c), digit(d)
		if ia < 0 or ib < 0 or ic < 0 or id < 0 then
			return nil, "bad data"
		end
		local colour = colours[ia * BASE + ib + 1]
		if colour == nil then
			return nil, "index out of range"
		end
		local run = ic * BASE + id + 1
		if written + run > total then
			return nil, "too many pixels"
		end
		local r = bit32.rshift(colour, 24)
		local g = bit32.band(bit32.rshift(colour, 16), 255)
		local bl = bit32.band(bit32.rshift(colour, 8), 255)
		local al = bit32.band(colour, 255)
		local offset = written * 4
		for _ = 1, run do
			buffer.writeu8(out, offset, r)
			buffer.writeu8(out, offset + 1, g)
			buffer.writeu8(out, offset + 2, bl)
			buffer.writeu8(out, offset + 3, al)
			offset += 4
		end
		written += run
	end
	if written ~= total then
		return nil, "too few pixels"
	end
	return out
end

return ArtCodec
