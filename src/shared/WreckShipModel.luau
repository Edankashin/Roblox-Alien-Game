--!strict
-- ReplicatedStorage.Shared.WreckShipModel (Round 19C): builds the modelled ship's piece rows procedurally (the data lint reads data/ as literals only).
-- Pieces() is memoised; it starts from data/WreckShip.Pieces (the 19B rows it reuses for the door, bay, mast and ground set).
local WreckShip = require(script.Parent.data.WreckShip)

type Piece = WreckShip.Piece
local Pieces: { Piece } = WreckShip.Pieces

-- Round 19C (Flags.Round19C): the modelled ship ---------------------------------------------------------------------------------------
-- One craft for every stage: the flight, the wreck on the pad, each repair stage and the launch lift all build from `Round19C.Pieces`, with the
-- state differences in the rows (`to`/`from` stages, variants) and in the builder (the wreck tilt, the flying ship's lit engines). Reference: the
-- owner's Shuttle.png: cream shell, ONE continuous green stripe, dark teal canopy bubble, twin swept fins, stub wings with green tips, matching round
-- engines. Ship-local axes as above (nose -X, door side +Z). `part` names the group: Fuselage, Nose, Canopy, WingL (+Z), WingR (-Z), FinL, FinR,
-- EngineL (+Z), EngineR, HullPlate, HullHole (the open bay under the plate), Skids, Details. L and R are the pilot's, facing the nose.
-- The envelope matches the 19B ship (door, bay, thruster tails, wing tips) so the repair scaffolds, the ramp and the cinematic's anchors stay valid.
local NOSE_DARK = "2B2A33"
local CREAM, CREAM_LIGHT, STRIPE, STRIPE_LIT, DARK, SEAM = "EDE6D3", "F4EEDD", "4FA85A", "45D468", "3B4452", "5E5648"
local function addPiece(list: { Piece }, row: Piece)
	table.insert(list, row)
end

local function modelledHull(): { Piece }
	local rows: { Piece } = {}
	-- A rounded fuselage ring: two crossed boxes and four 45-degree corner bars (an octagon section), `len` long, centred at x.
	-- y0..y1 is the section's bottom and top; w its width; c the chamfer.
	local function ring(tag: string, group: string, x: number, len: number, w: number, y0: number, y1: number, c: number, color: string)
		local h = y1 - y0
		local cy = (y0 + y1) / 2
		addPiece(rows, { name = tag .. "Core", part = group, shape = "Block", size = { len, h, w - 2 * c }, at = { x, cy, 0 }, color = color, material = "SmoothPlastic" })
		addPiece(rows, { name = tag .. "Wide", part = group, shape = "Block", size = { len, h - 2 * c, w }, at = { x, cy, 0 }, color = color, material = "SmoothPlastic" })
		local bar = c * 1.4142
		for _, sy in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				local name = tag .. (if sy > 0 then "Top" else "Low") .. (if sz > 0 then "L" else "R")
				addPiece(rows, { name = name, part = group, shape = "Block", size = { len, bar, bar }, at = { x, cy + sy * (h / 2 - c), sz * (w / 2 - c) }, rot = { 45, 0, 0 }, color = color, material = "SmoothPlastic" })
			end
		end
	end
	-- Stations from the nose-side of the cabin to the tail: x, length, width, bottom, top.
	local stations = {
		{ -10.5, 4, 6.5, 1.5, 6.1 },
		{ -6.5, 4, 8, 1.1, 6.9 },
		{ -2.5, 4, 9, 1.0, 7.4 },
		{ 1.5, 4, 9, 1.0, 7.4 },
		{ 5.5, 4, 8.2, 1.1, 7.1 },
		{ 9.5, 4, 7, 1.2, 6.6 },
		{ 13, 3, 5.8, 1.3, 6.1 },
	}
	for index, st in ipairs(stations) do
		ring("Hull" .. index, "Fuselage", st[1], st[2], st[3], st[4], st[5], math.min(1.7, st[3] / 4), CREAM)
	end
	-- The nose steps down and in; the dark tip cap closes it.
	ring("Nose1", "Nose", -14.6, 4.2, 5.6, 1.4, 4.4, 0.8, CREAM)
	ring("Nose2", "Nose", -17.3, 1.8, 4.2, 1.7, 4.0, 0.8, NOSE_DARK)
	ring("Nose3", "Nose", -18.9, 1.0, 2.8, 2.0, 3.7, 0.6, NOSE_DARK)
	addPiece(rows, { name = "NoseCap", part = "Nose", shape = "Block", size = { 0.7, 1.3, 1.7 }, at = { -19.75, 2.85, 0 }, color = NOSE_DARK, material = "Metal" })
	-- The belly curve: a dark keel under the whole length, a fairing at each end.
	addPiece(rows, { name = "Keel", part = "Fuselage", shape = "Block", size = { 25, 0.3, 5.2 }, at = { 0.5, 0.95, 0 }, color = DARK, material = "Metal" })
	addPiece(rows, { name = "KeelNose", part = "Fuselage", shape = "Wedge", size = { 3, 0.7, 4.4 }, at = { -14.5, 1.25, 0 }, face = "-X", color = DARK, material = "Metal" })
	addPiece(rows, { name = "KeelTail", part = "Fuselage", shape = "Wedge", size = { 3, 0.7, 4.4 }, at = { 14.5, 1.25, 0 }, face = "+X", color = DARK, material = "Metal" })
	-- Joint rings: the dark panel lines between stations (slightly proud of the shell).
	for index, st in ipairs(stations) do
		if index < #stations then
			addPiece(rows, { name = "Line" .. index, part = "Fuselage", shape = "Block", size = { 0.14, st[5] - st[4] + 0.1, st[3] + 0.1 }, at = { st[1] + st[2] / 2, (st[4] + st[5]) / 2, 0 }, color = SEAM, material = "SmoothPlastic" })
		end
	end
	-- The one green stripe: along both flanks (and over the nose bridge by two short bands), following the taper.
	for index, st in ipairs(stations) do
		local y = st[4] + 2.35
		for _, sz in ipairs({ -1, 1 }) do
			addPiece(rows, { name = "Stripe" .. index .. (if sz > 0 then "L" else "R"), part = "Fuselage", shape = "Block", size = { st[2], 1.1, 0.1 }, at = { st[1], y, sz * (st[3] / 2 + 0.04) }, color = STRIPE, material = "SmoothPlastic", variants = { { color = STRIPE_LIT, from = 5 } } })
		end
	end
	for _, sz in ipairs({ -1, 1 }) do
		addPiece(rows, { name = "StripeNose" .. (if sz > 0 then "L" else "R"), part = "Nose", shape = "Block", size = { 4, 0.8, 0.07 }, at = { -14.6, 2.9, sz * 2.83 }, color = STRIPE, material = "SmoothPlastic", variants = { { color = STRIPE_LIT, from = 5 } } })
	end
	-- Roof plates (lighter) and the cabin's rear shoulder.
	for index = 2, 6 do
		local st = stations[index]
		addPiece(rows, { name = "Deck" .. index, part = "Fuselage", shape = "Block", size = { st[2] - 0.3, 0.12, st[3] - 3.2 }, at = { st[1], st[5] + 0.02, 0 }, color = CREAM_LIGHT, material = "SmoothPlastic" })
	end
	addPiece(rows, { name = "DeckStripe", part = "Fuselage", shape = "Block", size = { 15, 0.06, 1.0 }, at = { 1.5, 7.46, 0 }, color = STRIPE, material = "SmoothPlastic", variants = { { color = STRIPE_LIT, from = 5 } } })
	-- Canopy: a raised dark-teal bubble, framed, with its highlight and the pilot's seat.
	-- A large raked glass canopy (about a quarter of the hull): stepped panes rising toward the tail, a sloped front pane, frame ribs and a bright highlight.
	local glass = { color = "1E5560", material = "Glass", transparency = 0.2, variants = { { color = "36C8C0", transparency = 0.45, from = 3 } } }
	local function pane(name: string, shape: string, size: { number }, at: { number }, face: string?)
		addPiece(rows, { name = name, part = "Canopy", shape = shape, size = size, at = at, face = face, color = glass.color, material = glass.material, transparency = glass.transparency, variants = glass.variants })
	end
	pane("CanopyFront", "Wedge", { 3.2, 1.7, 4.2 }, { -16.2, 5.25, 0 }, "+X")
	pane("CanopyStep1", "Block", { 3.0, 2.2, 4.8 }, { -13.7, 5.5, 0 })
	pane("CanopyStep2", "Block", { 3.0, 3.0, 5.0 }, { -10.9, 5.9, 0 })
	pane("CanopyStep3", "Block", { 2.4, 1.6, 4.4 }, { -8.5, 6.9, 0 })
	pane("CanopyRoof", "Block", { 5.6, 0.5, 3.4 }, { -11.6, 7.65, 0 })
	addPiece(rows, { name = "CanopySill", part = "Canopy", shape = "Block", size = { 9.6, 0.4, 5.2 }, at = { -12.4, 4.55, 0 }, color = CREAM_LIGHT, material = "SmoothPlastic" })
	for index, x in ipairs({ -15.2, -12.2, -9.5 }) do
		addPiece(rows, { name = "CanopyRib" .. index, part = "Canopy", shape = "Block", size = { 0.3, 0.3, 5.1 }, at = { x, 5.2 + index * 0.6, 0 }, color = CREAM_LIGHT, material = "SmoothPlastic" })
	end
	for _, sz in ipairs({ -1, 1 }) do
		addPiece(rows, { name = "CanopyRail" .. (if sz > 0 then "L" else "R"), part = "Canopy", shape = "Block", size = { 8.6, 0.25, 0.25 }, at = { -12.2, 5.0, sz * 2.55 }, color = CREAM_LIGHT, material = "SmoothPlastic" })
	end
	addPiece(rows, { name = "CanopyShine", part = "Canopy", shape = "Block", size = { 3.4, 0.14, 0.7 }, at = { -12.4, 7.95, 0.9 }, rot = { 0, 10, 0 }, color = "E6FBFF", material = "SmoothPlastic", transparency = 0.25 })
	addPiece(rows, { name = "CanopyShine2", part = "Canopy", shape = "Block", size = { 0.8, 0.14, 0.4 }, at = { -9.4, 7.95, 1.2 }, color = "E6FBFF", material = "SmoothPlastic", transparency = 0.25 })
	addPiece(rows, { name = "PilotSeat", part = "Canopy", shape = "Block", size = { 1.4, 1.6, 1.6 }, at = { -12.4, 5.5, 0 }, color = "23323A", material = "SmoothPlastic" })
	for index, crack in ipairs({ { -14.3, 6.5, 20 }, { -12.4, 5.6, -30 }, { -13.2, 7.0, 75 } }) do
		addPiece(rows, { name = "Crack" .. index, part = "Canopy", shape = "Block", size = { 1.9, 0.05, 0.05 }, at = { crack[1] + 1.2, crack[2] + 0.4, 2.52 }, rot = { 0, 0, crack[3] }, color = "B8D0D6", material = "SmoothPlastic", to = 3 })
	end
	-- Wings: root fairing, swept main spar, step, green tip. L is the door side (+Z), R the far side. The door-side tip is bent until the Engine Core.
	for _, side in ipairs({ { tag = "L", sz = 1 }, { tag = "R", sz = -1 } }) do
		local tag, sz = side.tag, side.sz
		local group = "Wing" .. tag
		addPiece(rows, { name = "WingRoot" .. tag, part = group, shape = "Block", size = { 4.4, 0.95, 1.2 }, at = { 2.4, 2.5, sz * 4.5 }, color = CREAM_LIGHT, material = "SmoothPlastic" })
		addPiece(rows, { name = "WingFillet" .. tag, part = group, shape = "CornerWedge", size = { 2.2, 0.9, 2.2 }, at = { 0.9, 2.4, sz * 5.5 }, face = if sz > 0 then "+Z" else "-Z", color = CREAM, material = "SmoothPlastic" })
		addPiece(rows, { name = "Wing" .. tag, part = group, shape = "Block", size = { 5, 0.7, 7 }, at = { 3.25, 2.6, sz * 7.331 }, rot = { 0, sz * 30, 0 }, color = CREAM, material = "SmoothPlastic" })
		addPiece(rows, { name = "WingMid" .. tag, part = group, shape = "Block", size = { 4.2, 0.6, 2.6 }, at = { 4.6, 2.6, sz * 9.4 }, rot = { 0, sz * 30, 0 }, color = CREAM_LIGHT, material = "SmoothPlastic" })
		addPiece(rows, { name = "WingEdge" .. tag, part = group, shape = "Block", size = { 0.22, 0.5, 6 }, at = { 0.55, 2.6, sz * 7.4 }, rot = { 0, sz * 30, 0 }, color = SEAM, material = "SmoothPlastic" })
		if sz > 0 then
			addPiece(rows, { name = "WingTipBent" .. tag, part = group, shape = "Block", size = { 3.4, 0.6, 2.2 }, at = { 4.85, 1.9, 10.649 }, rot = { 20, 30, 0 }, color = "3F8A49", material = "SmoothPlastic", to = 5 })
			addPiece(rows, { name = "WingTip" .. tag, part = group, shape = "Block", size = { 3.6, 0.7, 2.6 }, at = { 5.05, 2.6, 10.449 }, rot = { 0, 30, 0 }, color = STRIPE, material = "SmoothPlastic", from = 5, variants = { { color = STRIPE_LIT, from = 5 } } })
		else
			addPiece(rows, { name = "WingTip" .. tag, part = group, shape = "Block", size = { 3.6, 0.7, 2.6 }, at = { 5.05, 2.6, -10.449 }, rot = { 0, -30, 0 }, color = STRIPE, material = "SmoothPlastic", variants = { { color = STRIPE_LIT, from = 5 } } })
		end
	end
	-- Twin swept tail fins, canted outward a few degrees, each with a green band and a dark leading cap.
	for _, side in ipairs({ { tag = "L", sz = 1 }, { tag = "R", sz = -1 } }) do
		local tag, sz = side.tag, side.sz
		local group = "Fin" .. tag
		addPiece(rows, { name = "FinBase" .. tag, part = group, shape = "Block", size = { 3.6, 0.6, 1.0 }, at = { 11.4, 6.5, sz * 2.4 }, color = CREAM_LIGHT, material = "SmoothPlastic" })
		addPiece(rows, { name = "Fin" .. tag, part = group, shape = "Wedge", size = { 5.2, 7.2, 0.6 }, at = { 11.5, 10.0, sz * 2.7 }, rot = { sz * 9, 0, 0 }, face = "+X", color = CREAM, material = "SmoothPlastic" })
		addPiece(rows, { name = "FinBand" .. tag, part = group, shape = "Block", size = { 2.6, 1.1, 0.08 }, at = { 12.9, 11.6, sz * 3.04 }, rot = { sz * 9, 0, 0 }, color = STRIPE, material = "SmoothPlastic", variants = { { color = STRIPE_LIT, from = 5 } } })
		addPiece(rows, { name = "FinCap" .. tag, part = group, shape = "Block", size = { 0.5, 1.4, 0.7 }, at = { 14.2, 13.4, sz * 3.2 }, rot = { sz * 9, 0, 0 }, color = DARK, material = "Metal" })
	end
	-- Engines: a round nacelle each, with an intake ring, a collar, the orange nozzle bell and its ring, and the glow core (cold until the Thrusters part).
	for _, side in ipairs({ { tag = "L", sz = 1 }, { tag = "R", sz = -1 } }) do
		local tag, sz = side.tag, side.sz
		local group = "Engine" .. tag
		local zc = sz * 2.8
		addPiece(rows, { name = "Pylon" .. tag, part = group, shape = "Block", size = { 3.4, 1.0, 1.7 }, at = { 12.6, 3.8, sz * 1.9 }, color = CREAM, material = "SmoothPlastic" })
		addPiece(rows, { name = "Nacelle" .. tag, part = group, shape = "Cylinder", size = { 3.8, 3.7, 3.7 }, at = { 14.2, 3.8, zc }, color = CREAM, material = "SmoothPlastic" })
		addPiece(rows, { name = "Intake" .. tag, part = group, shape = "Cylinder", size = { 0.5, 3.95, 3.95 }, at = { 12.4, 3.8, zc }, color = DARK, material = "Metal" })
		addPiece(rows, { name = "NacelleBand" .. tag, part = group, shape = "Cylinder", size = { 0.4, 3.85, 3.85 }, at = { 14.2, 3.8, zc }, color = STRIPE, material = "SmoothPlastic", variants = { { color = STRIPE_LIT, from = 5 } } })
		addPiece(rows, { name = "Collar" .. tag, part = group, shape = "Cylinder", size = { 1.6, 4.4, 4.4 }, at = { 16.2, 3.8, zc }, color = "E8741F", material = "SmoothPlastic", variants = { { color = "FF9A3A", from = 2 } } })
		addPiece(rows, { name = "Bell" .. tag, part = group, shape = "Cylinder", size = { 1.5, 3.7, 3.7 }, at = { 17.4, 3.8, zc }, color = "2B2A33", material = "Metal" })
		addPiece(rows, { name = "NozzleRing" .. tag, part = group, shape = "Cylinder", size = { 0.45, 4.1, 4.1 }, at = { 18.0, 3.8, zc }, color = "26252C", material = "Metal" })
		addPiece(rows, { name = "EngineCore" .. tag, part = group, shape = "Cylinder", size = { 0.4, 2.7, 2.7 }, at = { 18.0, 3.8, zc }, color = "26252C", material = "Metal", variants = { { color = "FF8A2B", material = "Neon", from = 2 } }, light = { color = "FF8A2B", range = 16, brightness = 1.6, from = 2 } })
	end
	addPiece(rows, { name = "SootL", part = "EngineL", shape = "Block", size = { 1.6, 0.05, 1.8 }, at = { 15.2, 5.68, 2.8 }, color = "2B2622", material = "SmoothPlastic", to = 2 })
	addPiece(rows, { name = "SootR", part = "EngineR", shape = "Block", size = { 1.2, 0.05, 1.4 }, at = { 15.0, 5.68, -2.8 }, color = "2B2622", material = "SmoothPlastic", to = 2 })
	-- Landing skids and struts.
	for _, x in ipairs({ -6, 6 }) do
		for _, sz in ipairs({ -1, 1 }) do
			addPiece(rows, { name = "Skid" .. x .. (if sz > 0 then "L" else "R"), part = "Skids", shape = "Block", size = { 6, 0.4, 1.1 }, at = { x, 0.7, sz * 2.9 }, color = "4B5563", material = "Metal" })
			addPiece(rows, { name = "Strut" .. x .. (if sz > 0 then "L" else "R"), part = "Skids", shape = "Block", size = { 0.5, 0.7, 0.5 }, at = { x, 1.05, sz * 2.9 }, color = "3A3F4A", material = "Metal" })
		end
	end
	return rows
end

-- The rest of the 19B ship's rows that are not the hull: the door, ramp, bay interior, repairs' panel and mast, the roles and the ground set.
local HULL_ROW_PREFIXES = { "Fuselage", "Belly", "Roof", "Joint", "Seam", "Plate", "Stripe", "Porthole", "NoseCone", "NoseCap", "Nose", "Canopy", "Crack", "Chin", "Rcs", "Wing", "Fin", "Thruster", "Rust", "Scuff", "Vent", "Skid", "LoosePanel", "LooseStripe", "LooseBolt" }
local function isHullRow(name: string): boolean
	if name == "PanelOn" or name == "PanelOnStripe" or string.sub(name, 1, 9) == "PanelBolt" then
		return false
	end
	for _, prefix in ipairs(HULL_ROW_PREFIXES) do
		if string.sub(name, 1, #prefix) == prefix then
			return true
		end
	end
	return false
end

-- The yellow door is a small hatch with a frame; the open machinery bay is larger (the plate that covers it matches).
local OVERRIDES: { [string]: { size: { number }?, at: { number }? } } = {
	DoorGlow = { size = { 1.3, 2.0, 0.1 }, at = { -2.5, 3.1, 4.55 } },
	DoorFrameL = { size = { 0.3, 2.4, 0.35 }, at = { -3.3, 3.1, 4.6 } },
	DoorFrameR = { size = { 0.3, 2.4, 0.35 }, at = { -1.7, 3.1, 4.6 } },
	DoorFrameT = { size = { 1.9, 0.3, 0.35 }, at = { -2.5, 4.4, 4.6 } },
	DoorSill = { size = { 1.9, 0.25, 0.5 }, at = { -2.5, 1.95, 4.72 } },
	BayDark = { size = { 3.9, 5.2, 0.12 } , at = { 5.5, 4.1, 4.14 } },
	BayFrameV1 = { size = { 0.25, 5.4, 0.3 }, at = { 3.55, 4.1, 4.22 } },
	BayFrameV2 = { size = { 0.25, 5.4, 0.3 }, at = { 7.45, 4.1, 4.22 } },
	BayFrameT = { size = { 3.9, 0.25, 0.3 }, at = { 5.5, 6.75, 4.22 } },
	BayFrameB = { size = { 3.9, 0.25, 0.3 }, at = { 5.5, 1.45, 4.22 } },
	PanelOn = { size = { 3.9, 5.2, 0.14 }, at = { 5.5, 4.1, 4.17 } },
	PanelOnStripe = { size = { 3.7, 1.0, 0.05 }, at = { 5.5, 3.1, 4.265 } },
}

local function modelledPieces(): { Piece }
	local list = modelledHull()
	for _, piece in ipairs(Pieces) do
		if not isHullRow(piece.name) then
			local row = table.clone(piece)
			local skip = piece.name == "DoorShelf1" or piece.name == "DoorShelf2" or piece.name == "DoorCrate"
			local fix = OVERRIDES[piece.name]
			if fix then
				row.size = fix.size or row.size
				row.at = fix.at or row.at
			end
			if skip then
				continue
			end
			if piece.to == 1 and (string.sub(piece.name, 1, 3) == "Bay" or string.sub(piece.name, 1, 4) == "Pipe" or piece.name == "Gear" or string.sub(piece.name, 1, 4) == "Torn") then
				row.part = "HullHole" -- the open bay under the hull plate (shown through stage 0)
			elseif piece.name == "PanelOn" or piece.name == "PanelOnStripe" or string.sub(piece.name, 1, 9) == "PanelBolt" then
				row.part = "HullPlate" -- the same plate, bolted back on from the Hull Frame
			elseif piece.name == "CabinGlow" then
				row.part = "Canopy"
			elseif piece.name == "Mast" or piece.name == "MastBase" or string.sub(piece.name, 1, 4) == "Dish" or piece.name == "MastLamp" then
				row.part = "Details"
			end
			table.insert(list, row)
		end
	end
	-- The plate on the flying ship: the striped panel that closes the bay until the impact (never drawn on the wreck, whose plate is the real pickup).
	table.insert(list, { name = "HullPlateSlab", part = "HullPlate", shape = "Block", size = { 3.9, 5.2, 0.14 }, at = { 5.5, 4.1, 4.27 }, color = CREAM, material = "SmoothPlastic", role = "plate", to = 1 })
	table.insert(list, { name = "HullPlateStripe", part = "HullPlate", shape = "Block", size = { 3.7, 1.0, 0.05 }, at = { 5.5, 3.1, 4.365 }, color = STRIPE, material = "SmoothPlastic", role = "plate", to = 1 })
	for _, bolt in ipairs({ { 3.85, 1.7 }, { 3.85, 6.5 }, { 7.15, 1.7 }, { 7.15, 6.5 } }) do
		table.insert(list, { name = ("HullPlateBolt%.2f_%.2f"):format(bolt[1], bolt[2]), part = "HullPlate", shape = "Block", size = { 0.3, 0.3, 0.1 }, at = { bolt[1], bolt[2], 4.38 }, color = "7C8794", material = "Metal", role = "plate", to = 1 })
	end
	-- the plate's bent, torn corner (a tilted flap), and more machinery inside the open bay: pipes, boxes and an amber lamp
	table.insert(list, { name = "HullPlateBend", part = "HullPlate", shape = "Block", size = { 1.1, 1.3, 0.14 }, at = { 6.9, 6.3, 4.4 }, rot = { 25, 0, -20 }, color = CREAM, material = "SmoothPlastic", role = "plate", to = 1 })
	table.insert(list, { name = "HullPlateBendBand", part = "HullPlate", shape = "Block", size = { 0.9, 0.35, 0.06 }, at = { 6.9, 6.3, 4.49 }, rot = { 25, 0, -20 }, color = STRIPE, material = "SmoothPlastic", role = "plate", to = 1 })
	table.insert(list, { name = "BayGlow", part = "HullHole", shape = "Block", size = { 0.9, 0.7, 0.2 }, at = { 6.1, 4.6, 4.3 }, color = "FFB74A", material = "Neon", to = 1, light = { color = "FFB74A", range = 12, brightness = 1.2 } })
	for index, pipe in ipairs({ { 4.4, 2.6, 0.4, 1.6 }, { 6.8, 2.2, 0.4, 1.2 }, { 5.2, 6.0, 0.35, 1.4 } }) do
		table.insert(list, { name = "BayPipe" .. index, part = "HullHole", shape = "Cylinder", size = { pipe[4], pipe[3], pipe[3] }, at = { pipe[1], pipe[2], 4.5 }, axis = if index == 3 then nil else "Y", color = "C8743A", material = "Metal", to = 1 })
	end
	table.insert(list, { name = "BayBoxA", part = "HullHole", shape = "Block", size = { 1.0, 0.9, 0.5 }, at = { 4.6, 4.4, 4.4 }, color = "4B5563", material = "Metal", to = 1 })
	table.insert(list, { name = "BayBoxB", part = "HullHole", shape = "Block", size = { 0.8, 1.1, 0.5 }, at = { 6.8, 3.4, 4.4 }, color = "3A3F4A", material = "Metal", to = 1 })
	return list
end

local cached: { Piece }? = nil

local WreckShipModel = {}

function WreckShipModel.Pieces(): { Piece }
	local list = cached
	if list == nil then
		list = modelledPieces()
		cached = list
	end
	return list :: { Piece }
end

return WreckShipModel
