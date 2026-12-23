--!strict
-- ReplicatedStorage.Shared.ShipArtMath: pure helpers for the Part-built ship prototypes in data/ShipArt (Round 14, task T-R14-SHIPART, behind
-- Flags.ShipArt). Which pieces show at N installed modules, which pieces a change of N adds or removes, bounding boxes, part counts and the
-- validation the spec runs for every ship. No Roblox types, so tests/ShipArtMath.spec runs it headless.
local ShipArtMath = {}

export type Piece = {
	module: number,
	shape: string,
	size: { number },
	offset: { number },
	rotation: { number },
	color: string,
	material: string,
	transparency: number?,
}
export type Anchor = { name: string, offset: { number }, facing: { number } }
export type Step = { module: number, moduleId: string, group: string }
export type ShipData = { name: string, display: string, world: number, pad: { Piece }, pieces: { Piece }, decalAnchors: { Anchor }, steps: { Step } }
export type Box = { min: { number }, max: { number } }

ShipArtMath.GroundTolerance = 0.05 -- studs a piece may sit below y = 0 (pad pieces may also float this far above it)
ShipArtMath.AnchorTolerance = 0.6 -- studs a decal anchor may lie outside the hull's bounding box
ShipArtMath.MinParts = 80
ShipArtMath.MaxParts = 160
ShipArtMath.MinLength = 14 -- the ship's longest bounding-box side, studs
ShipArtMath.MaxLength = 22

local SHAPES: { [string]: boolean } = { Block = true, Wedge = true, Cylinder = true, Ball = true, CornerWedge = true }
local MATERIALS: { [string]: boolean } = { SmoothPlastic = true, Neon = true, Metal = true, Glass = true }

-- The rotation matrix of Studio's Orientation (degrees): Y, then X, then Z (CFrame.fromOrientation), rows of the 3x3.
function ShipArtMath.Rotation(rotation: { number }): { { number } }
	local rx, ry, rz = math.rad(rotation[1]), math.rad(rotation[2]), math.rad(rotation[3])
	local cx, sx, cy, sy, cz, sz = math.cos(rx), math.sin(rx), math.cos(ry), math.sin(ry), math.cos(rz), math.sin(rz)
	-- R = Ry * Rx * Rz
	return {
		{ cy * cz + sy * sx * sz, -cy * sz + sy * sx * cz, sy * cx },
		{ cx * sz, cx * cz, -sx },
		{ -sy * cz + cy * sx * sz, sy * sz + cy * sx * cz, cy * cx },
	}
end

-- The axis-aligned box that holds the piece (its full rotated box, so a cylinder or ball is held with a little room).
function ShipArtMath.PieceBox(piece: Piece): Box
	local matrix = ShipArtMath.Rotation(piece.rotation)
	local min, max = {}, {}
	for axis = 1, 3 do
		local half = 0
		for column = 1, 3 do
			half += math.abs(matrix[axis][column]) * piece.size[column] / 2
		end
		min[axis] = piece.offset[axis] - half
		max[axis] = piece.offset[axis] + half
	end
	return { min = min, max = max }
end

function ShipArtMath.Visible(piece: Piece, modules: number): boolean
	return piece.module <= modules
end

-- The indices into ship.pieces that show with `modules` installed (the pad is separate and always shows).
function ShipArtMath.VisibleIndices(ship: ShipData, modules: number): { number }
	local out: { number } = {}
	for index, piece in ipairs(ship.pieces) do
		if ShipArtMath.Visible(piece, modules) then
			table.insert(out, index)
		end
	end
	return out
end

-- What a change from `from` to `to` installed modules adds and removes: piece indices only, so the builder touches nothing else.
function ShipArtMath.Delta(ship: ShipData, from: number, to: number): ({ number }, { number })
	local added: { number } = {}
	local removed: { number } = {}
	for index, piece in ipairs(ship.pieces) do
		local was, now = ShipArtMath.Visible(piece, from), ShipArtMath.Visible(piece, to)
		if now and not was then
			table.insert(added, index)
		elseif was and not now then
			table.insert(removed, index)
		end
	end
	return added, removed
end

function ShipArtMath.PartCount(ship: ShipData, modules: number?): number
	local count = #ship.pad
	for _, piece in ipairs(ship.pieces) do
		if modules == nil or ShipArtMath.Visible(piece, modules) then
			count += 1
		end
	end
	return count
end

-- The box that holds the ship pieces visible at `modules` (nil = all), pad excluded. Nil when none show.
function ShipArtMath.Bounds(ship: ShipData, modules: number?): Box?
	local box: Box? = nil
	for _, piece in ipairs(ship.pieces) do
		if modules == nil or ShipArtMath.Visible(piece, modules) then
			local one = ShipArtMath.PieceBox(piece)
			if box == nil then
				box = one
			else
				for axis = 1, 3 do
					box.min[axis] = math.min(box.min[axis], one.min[axis])
					box.max[axis] = math.max(box.max[axis], one.max[axis])
				end
			end
		end
	end
	return box
end

-- The longest side of the ship's bounding box.
function ShipArtMath.Length(ship: ShipData): number
	local box = ShipArtMath.Bounds(ship, nil)
	if box == nil then
		return 0
	end
	local longest = 0
	for axis = 1, 3 do
		longest = math.max(longest, box.max[axis] - box.min[axis])
	end
	return longest
end

local function isHex(color: string): boolean
	return string.match(color, "^#%x%x%x%x%x%x$") ~= nil
end

local function checkPiece(piece: Piece, label: string, errors: { string })
	if not SHAPES[piece.shape] then
		table.insert(errors, label .. ": unknown shape " .. piece.shape)
	end
	if not MATERIALS[piece.material] then
		table.insert(errors, label .. ": unknown material " .. piece.material)
	end
	if not isHex(piece.color) then
		table.insert(errors, label .. ": colour is not #RRGGBB")
	end
	if #piece.size ~= 3 or #piece.offset ~= 3 or #piece.rotation ~= 3 then
		table.insert(errors, label .. ": size, offset and rotation need three numbers")
		return
	end
	for axis = 1, 3 do
		if not (piece.size[axis] > 0) then
			table.insert(errors, label .. ": size must be positive")
			break
		end
	end
	if piece.transparency ~= nil and (piece.transparency < 0 or piece.transparency > 1) then
		table.insert(errors, label .. ": transparency outside 0..1")
	end
end

-- Every problem with a ship's data (an empty list = valid). moduleIds is the world's module list, in order (data/Modules).
function ShipArtMath.Validate(ship: ShipData, moduleIds: { string }): { string }
	local errors: { string } = {}
	local name = ship.name
	for index, piece in ipairs(ship.pad) do
		local label = name .. " pad " .. index
		checkPiece(piece, label, errors)
		if piece.module ~= 0 then
			table.insert(errors, label .. ": pad pieces are always there (module 0)")
		end
		if #piece.size == 3 and #piece.offset == 3 and #piece.rotation == 3 then
			local box = ShipArtMath.PieceBox(piece)
			if math.abs(box.min[2]) > ShipArtMath.GroundTolerance then
				table.insert(errors, label .. ": bottom is not on the ground")
			end
		end
	end
	local reveals: { [number]: number } = {}
	for index, piece in ipairs(ship.pieces) do
		local label = name .. " piece " .. index
		checkPiece(piece, label, errors)
		if piece.module < 0 or piece.module > #moduleIds or piece.module % 1 ~= 0 then
			table.insert(errors, label .. ": module index outside 0 to " .. #moduleIds)
		end
		reveals[piece.module] = (reveals[piece.module] or 0) + 1
		if #piece.size == 3 and #piece.offset == 3 and #piece.rotation == 3 then
			local box = ShipArtMath.PieceBox(piece)
			if box.min[2] < -ShipArtMath.GroundTolerance then
				table.insert(errors, label .. ": intersects the ground")
			end
		end
	end
	if #ship.steps ~= #moduleIds then
		table.insert(errors, name .. ": steps list " .. #ship.steps .. " but the world has " .. #moduleIds .. " modules")
	end
	for index, id in ipairs(moduleIds) do
		local step = ship.steps[index]
		if step == nil or step.module ~= index or step.moduleId ~= id then
			table.insert(errors, name .. ": step " .. index .. " does not match module " .. id)
		end
		if (reveals[index] or 0) < 1 then
			table.insert(errors, name .. ": module " .. index .. " (" .. id .. ") reveals no piece")
		end
	end
	local count = ShipArtMath.PartCount(ship, nil)
	if count < ShipArtMath.MinParts or count > ShipArtMath.MaxParts then
		table.insert(errors, name .. ": " .. count .. " parts, outside " .. ShipArtMath.MinParts .. " to " .. ShipArtMath.MaxParts)
	end
	local length = ShipArtMath.Length(ship)
	if length < ShipArtMath.MinLength or length > ShipArtMath.MaxLength then
		table.insert(errors, name .. ": longest side " .. length .. " studs, outside " .. ShipArtMath.MinLength .. " to " .. ShipArtMath.MaxLength)
	end
	local box = ShipArtMath.Bounds(ship, nil)
	if #ship.decalAnchors == 0 then
		table.insert(errors, name .. ": no decal anchors")
	end
	for _, anchor in ipairs(ship.decalAnchors) do
		local magnitude = math.sqrt(anchor.facing[1] ^ 2 + anchor.facing[2] ^ 2 + anchor.facing[3] ^ 2)
		if math.abs(magnitude - 1) > 0.01 then
			table.insert(errors, name .. " anchor " .. anchor.name .. ": facing is not a unit direction")
		end
		if box then
			for axis = 1, 3 do
				local p = anchor.offset[axis]
				if p < box.min[axis] - ShipArtMath.AnchorTolerance or p > box.max[axis] + ShipArtMath.AnchorTolerance then
					table.insert(errors, name .. " anchor " .. anchor.name .. ": away from the hull")
					break
				end
			end
		end
	end
	return errors
end

return ShipArtMath
