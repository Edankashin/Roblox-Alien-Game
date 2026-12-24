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
	name: string?, -- the part's name in the model; nil = "Piece<n>"
	role: string?, -- "engine" or "thruster" (audited), nil otherwise
}
export type Collider = { size: { number }, offset: { number } }
export type Anchor = { name: string, offset: { number }, facing: { number } }
export type Step = { module: number, moduleId: string, group: string }
export type ShipData = {
	name: string,
	display: string,
	world: number,
	budget: number,
	experimental: boolean?,
	frameFirst: boolean?,
	collider: Collider,
	pad: { Piece },
	pieces: { Piece },
	decalAnchors: { Anchor },
	steps: { Step },
}
export type Box = { min: { number }, max: { number } }

ShipArtMath.GroundTolerance = 0.05 -- studs a piece may sit below y = 0 (pad pieces may also float this far above it)
ShipArtMath.AnchorTolerance = 0.6 -- studs a decal anchor may lie outside the hull's bounding box
ShipArtMath.MinParts = 80
ShipArtMath.MaxParts = 400 -- the ceiling for any ship's own budget (data/ShipArt budget)
ShipArtMath.ExtraParts = 2 -- the invisible root and the hull collider the builder adds to the pad and the pieces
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

-- The name of the ship that stands on the live landing pad of `world`: the first name in `names` whose ship belongs to that world and is not
-- experimental, or nil (the camp keeps its plain stages). `ships` is data/ShipArt.Ships, `names` data/ShipArt.Names (a stable order).
function ShipArtMath.ShipForWorld(ships: { [string]: ShipData }, names: { string }, world: number): string?
	for _, name in ipairs(names) do
		local ship = ships[name]
		if ship and ship.world == world and not ship.experimental then
			return name
		end
	end
	return nil
end

-- The build stage for `installed` modules: whole, clamped to 0..#steps (a bad count never builds past the last stage).
function ShipArtMath.Stage(ship: ShipData, installed: number): number
	if installed ~= installed then
		return 0
	end
	return math.clamp(math.floor(installed), 0, #ship.steps)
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
	local count = ShipArtMath.PartTotal(ship, nil)
	if ship.budget > ShipArtMath.MaxParts or ship.budget < ShipArtMath.MinParts then
		table.insert(errors, name .. ": budget " .. ship.budget .. " outside " .. ShipArtMath.MinParts .. " to " .. ShipArtMath.MaxParts)
	end
	if count < ShipArtMath.MinParts or count > ship.budget then
		table.insert(errors, name .. ": " .. count .. " parts, outside " .. ShipArtMath.MinParts .. " to its budget " .. ship.budget)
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

-- Round 16 audit ---------------------------------------------------------------------------------------------------------------------------
-- The checks the art cannot be eyeballed for (no Studio here): budget, proportions, ground, underside, engine, construction stages and the
-- collider. Thresholds live in ShipArtMath.Limits (art-direction numbers, not gameplay); tests/ShipArtMath.spec runs Audit on every ship.
ShipArtMath.Limits = {
	MinStageParts = 3, -- every module must add at least this many pieces
	ShadowSide = 2.5, -- studs: only a piece with a side this long casts a shadow (World/ShipArtBuilder reads this too)
	MaxShadowCasters = 70,
	MinHeightToLength = 0.3,
	MaxHeightToLength = 0.9,
	MaxWidthToLength = 1.0,
	HullPieceSide = 5, -- a non-engine piece with a horizontal side this long belongs to the hull band (sets the mid-plane and footprint)
	UnderMinPieces = 10, -- pieces whose centre lies below the hull mid-plane
	UnderMinColors = 3,
	UnderMinCoverage = 0.45, -- share of the hull footprint those pieces cover (0.5 stud cells)
	UnderMaxSingleShare = 0.45, -- no one piece may cover more than this share (that would be a slab)
	EngineMinParts = 6,
	EngineMinDepth = 2.5, -- studs along Z from the housing to the last nozzle ring
	EngineMinRings = 2, -- cylinders (nozzle rings)
	EngineMinGlow = 1, -- Neon pieces
	FrameMaxFill = 0.35, -- stage 1 of a frameFirst ship: pieces' volume over the bounding box
	FrameMinPieces = 12,
	FrameMinColors = 2,
	FrameMaxSingleShare = 0.3,
	FirstStageMinFootprint = 0.4, -- stage 1's footprint over the finished ship's
}

local function visiblePieces(ship: ShipData, modules: number?): { Piece }
	local list: { Piece } = {}
	for _, piece in ipairs(ship.pieces) do
		if modules == nil or ShipArtMath.Visible(piece, modules) then
			table.insert(list, piece)
		end
	end
	return list
end

-- Parts a ship builds at `modules` installed: pad + pieces + the root and the collider.
function ShipArtMath.PartTotal(ship: ShipData, modules: number?): number
	return ShipArtMath.PartCount(ship, modules) + ShipArtMath.ExtraParts
end

-- Does a piece cast a shadow? Only a big, solid one (the builder uses this too).
function ShipArtMath.CastsShadow(piece: Piece): boolean
	if piece.material == "Neon" or piece.material == "Glass" then
		return false
	end
	return math.max(piece.size[1], piece.size[2], piece.size[3]) >= ShipArtMath.Limits.ShadowSide
end

function ShipArtMath.ShadowCasters(ship: ShipData): number
	local count = 0
	for _, piece in ipairs(ship.pad) do
		if ShipArtMath.CastsShadow(piece) then
			count += 1
		end
	end
	for _, piece in ipairs(ship.pieces) do
		if ShipArtMath.CastsShadow(piece) then
			count += 1
		end
	end
	return count
end

export type Dimensions = { width: number, height: number, length: number }
function ShipArtMath.Dimensions(ship: ShipData, modules: number?): Dimensions
	local box = ShipArtMath.Bounds(ship, modules)
	if box == nil then
		return { width = 0, height = 0, length = 0 }
	end
	return { width = box.max[1] - box.min[1], height = box.max[2] - box.min[2], length = box.max[3] - box.min[3] }
end

export type Underside = { pieces: number, colors: number, coverage: number, largestShare: number, midY: number, footprint: number }
-- The hull band is the non-engine pieces with a horizontal side of Limits.HullPieceSide or more; its footprint is their XZ bounding box and
-- the mid-plane the middle of their height. The underside is every shown piece whose centre lies below that plane: how many, in how many
-- colours, what share of the footprint they cover (union of boxes on a 0.5 stud grid) and the biggest one's share (a slab shows up here).
function ShipArtMath.Underside(ship: ShipData, modules: number?): Underside
	local hullMinX, hullMaxX, hullMinZ, hullMaxZ, hullMinY, hullMaxY = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
	local found = false
	for _, piece in ipairs(visiblePieces(ship, modules)) do
		local box = ShipArtMath.PieceBox(piece)
		local dx, dz = box.max[1] - box.min[1], box.max[3] - box.min[3]
		if piece.role == nil and math.max(dx, dz) >= ShipArtMath.Limits.HullPieceSide then
			found = true
			hullMinX, hullMaxX = math.min(hullMinX, box.min[1]), math.max(hullMaxX, box.max[1])
			hullMinZ, hullMaxZ = math.min(hullMinZ, box.min[3]), math.max(hullMaxZ, box.max[3])
			hullMinY, hullMaxY = math.min(hullMinY, box.min[2]), math.max(hullMaxY, box.max[2])
		end
	end
	if not found then
		return { pieces = 0, colors = 0, coverage = 0, largestShare = 0, midY = 0, footprint = 0 }
	end
	local midY = (hullMinY + hullMaxY) / 2
	local footprint = (hullMaxX - hullMinX) * (hullMaxZ - hullMinZ)
	local cell = 0.5
	local cols, rows = math.max(1, math.ceil((hullMaxX - hullMinX) / cell)), math.max(1, math.ceil((hullMaxZ - hullMinZ) / cell))
	local covered: { [number]: boolean } = {}
	local count, colorSet, largest = 0, {} :: { [string]: boolean }, 0
	local colorCount = 0
	for _, piece in ipairs(visiblePieces(ship, modules)) do
		if piece.offset[2] < midY then
			count += 1
			if not colorSet[piece.color] then
				colorSet[piece.color] = true
				colorCount += 1
			end
			local box = ShipArtMath.PieceBox(piece)
			local x0, x1 = math.max(box.min[1], hullMinX), math.min(box.max[1], hullMaxX)
			local z0, z1 = math.max(box.min[3], hullMinZ), math.min(box.max[3], hullMaxZ)
			if x1 > x0 and z1 > z0 then
				largest = math.max(largest, (x1 - x0) * (z1 - z0) / footprint)
				for i = math.floor((x0 - hullMinX) / cell), math.ceil((x1 - hullMinX) / cell) - 1 do
					for j = math.floor((z0 - hullMinZ) / cell), math.ceil((z1 - hullMinZ) / cell) - 1 do
						if i >= 0 and i < cols and j >= 0 and j < rows then
							covered[i * rows + j] = true
						end
					end
				end
			end
		end
	end
	local filled = 0
	for _ in pairs(covered) do
		filled += 1
	end
	return { pieces = count, colors = colorCount, coverage = filled / (cols * rows), largestShare = largest, midY = midY, footprint = footprint }
end

export type Engine = { parts: number, depth: number, rings: number, glow: number }
-- The pieces with role "engine": how many, how deep along Z (housing to last ring), how many cylinders (rings) and Neon pieces (glow).
function ShipArtMath.Engine(ship: ShipData): Engine
	local parts, rings, glow = 0, 0, 0
	local minZ, maxZ = math.huge, -math.huge
	for _, piece in ipairs(ship.pieces) do
		if piece.role == "engine" then
			parts += 1
			if piece.shape == "Cylinder" then
				rings += 1
			end
			if piece.material == "Neon" then
				glow += 1
			end
			local box = ShipArtMath.PieceBox(piece)
			minZ, maxZ = math.min(minZ, box.min[3]), math.max(maxZ, box.max[3])
		end
	end
	return { parts = parts, depth = if parts > 0 then maxZ - minZ else 0, rings = rings, glow = glow }
end

export type Frame = { pieces: number, colors: number, fill: number, largestShare: number }
-- How "built" a stage looks: piece count, colours, the pieces' summed volume over the bounding box (a block is near 1, a rib cage is low)
-- and the biggest piece's share of that volume.
function ShipArtMath.Frame(ship: ShipData, modules: number): Frame
	local box = ShipArtMath.Bounds(ship, modules)
	if box == nil then
		return { pieces = 0, colors = 0, fill = 0, largestShare = 0 }
	end
	local total, largest, colorCount = 0, 0, 0
	local colorSet: { [string]: boolean } = {}
	local pieces = visiblePieces(ship, modules)
	for _, piece in ipairs(pieces) do
		local volume = piece.size[1] * piece.size[2] * piece.size[3]
		total += volume
		largest = math.max(largest, volume)
		if not colorSet[piece.color] then
			colorSet[piece.color] = true
			colorCount += 1
		end
	end
	local boxVolume = (box.max[1] - box.min[1]) * (box.max[2] - box.min[2]) * (box.max[3] - box.min[3])
	return { pieces = #pieces, colors = colorCount, fill = total / math.max(boxVolume, 0.001), largestShare = largest / math.max(total, 0.001) }
end

function ShipArtMath.Footprint(ship: ShipData, modules: number?): number
	local d = ShipArtMath.Dimensions(ship, modules)
	return d.width * d.length
end

-- Every audit problem of one ship (empty = passes): see Limits. Stage checks run for 0..N (N = modules).
function ShipArtMath.Audit(ship: ShipData): { string }
	local L = ShipArtMath.Limits
	local problems: { string } = {}
	local name = ship.name
	local total = ShipArtMath.PartTotal(ship, nil)
	if total > ship.budget then
		table.insert(problems, name .. ": " .. total .. " parts over its budget " .. ship.budget)
	end
	if ShipArtMath.ShadowCasters(ship) > L.MaxShadowCasters then
		table.insert(problems, name .. ": " .. ShipArtMath.ShadowCasters(ship) .. " shadow casters, over " .. L.MaxShadowCasters)
	end
	-- proportions of the finished ship
	local d = ShipArtMath.Dimensions(ship, nil)
	local ratioH, ratioW = d.height / math.max(d.length, 0.001), d.width / math.max(d.length, 0.001)
	if ratioH < L.MinHeightToLength or ratioH > L.MaxHeightToLength then
		table.insert(problems, string.format("%s: height/length %.2f outside %.2f to %.2f", name, ratioH, L.MinHeightToLength, L.MaxHeightToLength))
	end
	if ratioW > L.MaxWidthToLength then
		table.insert(problems, string.format("%s: width/length %.2f over %.2f", name, ratioW, L.MaxWidthToLength))
	end
	-- the landing plane
	local box = ShipArtMath.Bounds(ship, nil)
	if box and box.min[2] < -ShipArtMath.GroundTolerance then
		table.insert(problems, string.format("%s: lowest piece %.2f is under the landing plane", name, box.min[2]))
	end
	-- underside
	local under = ShipArtMath.Underside(ship, nil)
	if under.pieces < L.UnderMinPieces then
		table.insert(problems, name .. ": only " .. under.pieces .. " underside pieces (need " .. L.UnderMinPieces .. ")")
	end
	if under.colors < L.UnderMinColors then
		table.insert(problems, name .. ": underside has " .. under.colors .. " colours (need " .. L.UnderMinColors .. ")")
	end
	if under.coverage < L.UnderMinCoverage then
		table.insert(problems, string.format("%s: underside covers %.2f of the footprint (need %.2f)", name, under.coverage, L.UnderMinCoverage))
	end
	if under.largestShare > L.UnderMaxSingleShare then
		table.insert(problems, string.format("%s: one underside piece covers %.2f of the footprint (a slab)", name, under.largestShare))
	end
	-- engine
	local engine = ShipArtMath.Engine(ship)
	if engine.parts < L.EngineMinParts or engine.depth < L.EngineMinDepth or engine.rings < L.EngineMinRings or engine.glow < L.EngineMinGlow then
		table.insert(problems, string.format("%s: engine has %d parts, depth %.2f, %d rings, %d glow (need %d, %.1f, %d, %d)", name, engine.parts, engine.depth, engine.rings, engine.glow, L.EngineMinParts, L.EngineMinDepth, L.EngineMinRings, L.EngineMinGlow))
	end
	-- construction stages
	local finalFootprint = ShipArtMath.Footprint(ship, nil)
	local lastParts = -1
	local lastBox: Box? = nil
	for n = 0, #ship.steps do
		local parts = ShipArtMath.PartTotal(ship, n)
		if n > 0 and parts - lastParts < L.MinStageParts then
			table.insert(problems, name .. ": stage " .. n .. " adds only " .. (parts - lastParts) .. " parts")
		end
		lastParts = parts
		local now = ShipArtMath.Bounds(ship, n)
		if now and lastBox then
			for axis = 1, 3 do
				if now.min[axis] > lastBox.min[axis] + 0.001 or now.max[axis] < lastBox.max[axis] - 0.001 then
					table.insert(problems, name .. ": stage " .. n .. " does not contain stage " .. (n - 1))
					break
				end
			end
		end
		lastBox = now
	end
	if ShipArtMath.Footprint(ship, 1) < finalFootprint * L.FirstStageMinFootprint then
		table.insert(problems, name .. ": stage 1 covers under " .. L.FirstStageMinFootprint .. " of the finished footprint")
	end
	local one = ShipArtMath.Frame(ship, 1)
	if ship.frameFirst then
		if one.pieces < L.FrameMinPieces or one.colors < L.FrameMinColors or one.fill > L.FrameMaxFill or one.largestShare > L.FrameMaxSingleShare then
			table.insert(problems, string.format("%s: stage 1 is not an open frame (%d pieces, %d colours, fill %.2f, biggest %.2f)", name, one.pieces, one.colors, one.fill, one.largestShare))
		end
	elseif one.pieces < L.FrameMinPieces or one.colors < L.FrameMinColors then
		table.insert(problems, name .. ": stage 1 has " .. one.pieces .. " pieces in " .. one.colors .. " colours")
	end
	-- the collider: a simple box standing on or above the ground, inside the ship
	local c = ship.collider
	if #c.size ~= 3 or #c.offset ~= 3 or c.size[1] <= 0 or c.size[2] < 1 or c.size[3] <= 0 then
		table.insert(problems, name .. ": collider needs a positive size, at least 1 stud tall")
	elseif box then
		if c.offset[2] - c.size[2] / 2 < -ShipArtMath.GroundTolerance then
			table.insert(problems, name .. ": collider is under the landing plane")
		end
		for axis = 1, 3 do
			if c.offset[axis] - c.size[axis] / 2 < box.min[axis] - 0.5 or c.offset[axis] + c.size[axis] / 2 > box.max[axis] + 0.5 then
				table.insert(problems, name .. ": collider leaves the ship's bounding box")
				break
			end
		end
	end
	return problems
end

-- One line per stage for the report: modules, pieces shown, total parts built, bounding box.
function ShipArtMath.StageTable(ship: ShipData): { string }
	local lines: { string } = {}
	for n = 0, #ship.steps do
		local d = ShipArtMath.Dimensions(ship, n)
		table.insert(lines, string.format("stage %d: %d pieces, %d parts, %.1f x %.1f x %.1f", n, #ShipArtMath.VisibleIndices(ship, n), ShipArtMath.PartTotal(ship, n), d.width, d.height, d.length))
	end
	return lines
end

return ShipArtMath
