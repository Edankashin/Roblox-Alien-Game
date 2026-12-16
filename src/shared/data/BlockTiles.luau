--!strict
-- ReplicatedStorage.Shared.data.BlockTiles: the block-cell ground tiles (B44) the generated worlds wear. One PNG per key at
-- assets/textures/blocky_tiles/<Key>.png, 64 x 64 px, one tile = 2 x 2 studs at the world cell of 0.25 studs (8 cells of 8 px),
-- made by the props worker with tools/blocky/cells.py. The keys are shared with the props worker; data/WorldKit's ground kinds name
-- them per face (top, side, body). Ids are Decal/Image asset ids, 0 until the uploader fills them in: while a key's id is 0,
-- Services/Meadow gives that face no Texture and the part keeps its kind's plain colour and fitting Material (data/WorldKit), so the
-- world reads the same, flatter, with or without the tiles. tools/upload_assets.py fills each row's id (the `<Key> = { id = 0 }`
-- convention) from assets/textures/blocky_tiles/asset_ids.json. MoonPath, MoonGrass and GlowWater are the Starhollow Forest's
-- (B48): the pale lavender path, the moonlit grass and the glowing water.

local Ids: { [string]: { id: number } } = {
	GrassTop = { id = 122157621634042 },
	GrassSide = { id = 85402672218901 },
	Dirt = { id = 87039096831974 },
	Path = { id = 114301958058578 },
	Stone = { id = 78423019219887 },
	Sand = { id = 92025485252134 },
	Water = { id = 97411225063277 },
	WoodPlank = { id = 74331885950873 },
	Snow = { id = 81900410980982 },
	SnowSide = { id = 101995460155466 },
	PackedSnow = { id = 85243641260203 },
	Ice = { id = 117869840481831 },
	FrozenWater = { id = 77491655426458 },
	Rock = { id = 132549908191567 },
	MoonPath = { id = 83599135331067 },
	MoonGrass = { id = 111155293601459 },
	GlowWater = { id = 99487710748544 },
	-- Neon Nexus (World 3 pilot kit): no tile art yet, so id 0 and the kinds' plain colours and Materials stand in
	-- World 1 Verdant's own earth, rock and water (B64, 2026-12-03): the Frostbyte world keeps Dirt, Rock and Water
	VerdantRock = { id = 76520921202683 },
	VerdantDirt = { id = 116761899453514 },
	VerdantWater = { id = 100345459618776 },
	CityDeck = { id = 0 },
	CityWalk = { id = 0 },
	CityRoof = { id = 0 },
	CityUnder = { id = 0 },
	-- Pearlreef (World 5 pilot): no tile art yet, so id 0 and the kinds' colours and Materials stand in (tint on: one key serves every coral colour)
	ReefSand = { id = 0 },
	ReefRock = { id = 0 },
	ReefKelp = { id = 0 },
	ReefPearl = { id = 0 },
	ReefWater = { id = 0 },
	ReefDeep = { id = 0 },
	-- Dreamdrift (World 6 pilot): no tile art yet, so id 0 and the kinds' pastel colours and Materials stand in (tint on: a few keys serve every candy colour)
	DreamCloud = { id = 0 },
	DreamCandy = { id = 0 },
	DreamStone = { id = 0 },
	DreamGrass = { id = 0 },
	-- Verdant and Starhaven: the grass pictures recoloured by each ground kind to the boards' warm greens (Borrow)
	VerdantGrass = { id = 0 },
	VerdantPath = { id = 0 },
	FrostShade = { id = 0 },
	VerdantGrassSide = { id = 0 },
	HavenGrass = { id = 0 },
	HavenGrassSide = { id = 0 },
	DreamWater = { id = 0 },
	DreamGold = { id = 0 },
	-- Emberfall (World 4 pilot) and The Eclipse (World 7 pilot): no tile art yet, so id 0 and the kinds' colours and Materials stand in
	EmberBasalt = { id = 0 },
	EmberAsh = { id = 0 },
	EmberLava = { id = 0 },
	EmberObsidian = { id = 0 },
	EmberStone = { id = 0 },
	EmberPath = { id = 0 },
	EclipseVoid = { id = 0 },
	EclipseStone = { id = 0 },
	EclipseGold = { id = 0 },
	EclipseGlow = { id = 0 },
}

-- A key that wears another key's uploaded picture, recoloured: the Texture's Color3 is the colour the kind asks for on that face
-- (data/WorldKit color, sideColor, bodyColor) over the picture's own mean colour, so one grey rock tile is Verdant's mauve cliff,
-- Emberfall's basalt and the Eclipse's ivory. Worlds 3 to 7 get block-cell faces this way with no tile art of their own; a key that gets its
-- own picture later loses its row here. VerdantRock has a picture, but it reads far bluer than the board's grey-mauve stone (2026-12-16).
local Borrow: { [string]: { tile: string, mean: string } } = {
	VerdantRock = { tile = "Rock", mean = "A3B0B9" },
	VerdantGrass = { tile = "GrassTop", mean = "4C9C3A" },
	FrostShade = { tile = "Snow", mean = "E8ECF0" }, -- snow in shade: the Snow picture itself ignores a ground kind's colour
	VerdantPath = { tile = "Stone", mean = "A6A2BC" }, -- the board's sandy flagstones
	VerdantGrassSide = { tile = "GrassSide", mean = "697B35" },
	HavenGrass = { tile = "GrassTop", mean = "4C9C3A" },
	HavenGrassSide = { tile = "GrassSide", mean = "697B35" },
	CityDeck = { tile = "PackedSnow", mean = "AFC0D0" },
	CityWalk = { tile = "Stone", mean = "A6A2BC" },
	CityRoof = { tile = "PackedSnow", mean = "AFC0D0" },
	CityUnder = { tile = "Rock", mean = "A3B0B9" },
	ReefSand = { tile = "Sand", mean = "E5D09D" },
	ReefRock = { tile = "Rock", mean = "A3B0B9" },
	ReefKelp = { tile = "PackedSnow", mean = "AFC0D0" },
	ReefPearl = { tile = "Snow", mean = "E8ECF0" },
	DreamCloud = { tile = "Snow", mean = "E8ECF0" },
	DreamCandy = { tile = "PackedSnow", mean = "AFC0D0" },
	DreamStone = { tile = "MoonPath", mean = "B9B1DC" },
	DreamGrass = { tile = "PackedSnow", mean = "AFC0D0" },
	DreamGold = { tile = "Snow", mean = "E8ECF0" },
	EmberBasalt = { tile = "Rock", mean = "A3B0B9" },
	EmberAsh = { tile = "PackedSnow", mean = "AFC0D0" },
	EmberObsidian = { tile = "Rock", mean = "A3B0B9" },
	EmberStone = { tile = "Stone", mean = "A6A2BC" },
	EmberPath = { tile = "Stone", mean = "A6A2BC" },
	EclipseVoid = { tile = "Rock", mean = "A3B0B9" },
	EclipseStone = { tile = "Rock", mean = "A3B0B9" },
	EclipseGold = { tile = "Snow", mean = "E8ECF0" },
}

-- The Roblox Material a face falls back to while its tile id is 0 (a cap uses its kind's own Material, data/WorldKit; a body and a
-- solid's sides use their tile's).
local FallbackMaterial: { [string]: string } = {
	GrassTop = "Grass",
	GrassSide = "Grass",
	Dirt = "Ground",
	Path = "Cobblestone",
	Stone = "Slate",
	Sand = "Sand",
	Water = "SmoothPlastic",
	WoodPlank = "WoodPlanks",
	Snow = "Snow",
	SnowSide = "Snow",
	PackedSnow = "Sand",
	Ice = "Ice",
	FrozenWater = "Ice",
	Rock = "Slate",
	VerdantRock = "Slate",
	VerdantDirt = "Ground",
	VerdantWater = "SmoothPlastic",
	MoonPath = "SmoothPlastic",
	MoonGrass = "Grass",
	GlowWater = "Neon",
	ReefSand = "Sand",
	ReefRock = "Slate",
	ReefKelp = "Sand",
	ReefPearl = "SmoothPlastic",
	ReefWater = "SmoothPlastic",
	ReefDeep = "SmoothPlastic",
	DreamCloud = "SmoothPlastic",
	DreamCandy = "SmoothPlastic",
	DreamStone = "SmoothPlastic",
	DreamGrass = "Grass",
	VerdantGrass = "Grass",
	VerdantPath = "Cobblestone",
	FrostShade = "Snow",
	VerdantGrassSide = "Grass",
	HavenGrass = "Grass",
	HavenGrassSide = "Grass",
	DreamWater = "SmoothPlastic",
	DreamGold = "SmoothPlastic",
	EmberBasalt = "Slate",
	EmberAsh = "Concrete",
	EmberLava = "Neon",
	EmberObsidian = "Slate",
	EmberStone = "Slate",
	EmberPath = "SmoothPlastic",
	EclipseVoid = "SmoothPlastic",
	EclipseStone = "Slate",
	EclipseGold = "SmoothPlastic",
	EclipseGlow = "Neon",
}

return {
	Ids = Ids,
	Borrow = Borrow,
	FallbackMaterial = FallbackMaterial,
	-- The Material under a tile picture. Matte: on SmoothPlastic every lamp left a white smear on the floor at night (seen 2026-12-16).
	TexturedMaterial = "Plaster",
	StudsPerTile = 2, -- a tile covers 2 x 2 studs: one ground block's top, 8 cells across
	-- A cap is 1 stud tall, so its side shows the top half of the side tile (the grass fringe over the first dirt rows): the tile's top
	-- edge is pinned to the cap's top. A body's side tile is pinned to the world's 2-stud rows so neighbouring bodies line up.
	WaterTransparency = 0.35, -- the water tile over the translucent water part
	-- The client's water drift (World.WorldFx): studs a second the water tile slides, and the waterfall's tile, downwards.
	WaterDrift = 0.25,
	FallDrift = 3,
	WaterTag = "WorldWater", -- CollectionService tags the server puts on the generated water and waterfall parts
	FallTag = "WorldFall",
	WaterRefreshSeconds = 2, -- how often the client re-collects the water and waterfall textures it animates (not every frame)
	WaterAnimateStuds = 320, -- only water this close to the camera is animated; farther tiles hold still
}
