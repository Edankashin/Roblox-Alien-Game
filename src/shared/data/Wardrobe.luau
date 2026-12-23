--!strict
-- ReplicatedStorage.Shared.data.Wardrobe: the Ship Wardrobe catalog, the late-game Scrap sink (docs/production/reviews/2026-12-19_progression.md,
-- "Ship Wardrobe"). Cosmetics only: nothing here changes income, luck, speed or any gate. Scrap only, never Robux; no random drops, no
-- timers, no rotation, no limited items. Every number is here: prices, the rate limit, the unlock rule. Names are strings (nameKey).
-- Services/Wardrobe decides every buy and equip; Shared/WardrobeMath holds the pure rules; UI/WardrobeScreen shows them;
-- World/WardrobeFx draws the paint, flag, trail and fanfare on the camp ship. Colours are hex strings (Color3.fromHex on the client).
-- Slots drawn: Paint (hull tint), Decal (a pixel emblem built from small parts on the hull's camp-facing side, EmblemPatterns), Flag (a pole
-- and pennant on the hull), Trail (a Trail behind the lifting ship), Fanfare (a coloured burst at lift-off), Pose (how the hull sits at
-- camp: PoseMotion) and WindowLight (a glow row and a light on the hull). No uploaded art: every shape is parts, every number is here.

export type Slot = "Paint" | "Decal" | "Flag" | "Trail" | "Fanfare" | "Pose" | "WindowLight"
-- setOnly: a Set reward (data/Mastery): never sold, scrap is 0 and WardrobeMath.CanBuy refuses it with the reason "SetOnly"; Services/Mastery grants it.
-- One pose: hover lifts the hull (studs), tiltX/tiltZ are a fixed lean (degrees), sway tilts it back and forth (degrees about Z at swayHz),
-- bob moves it up and down (studs at bobHz). A zero Hz is a still pose.
export type Motion = { hover: number, tiltX: number, tiltZ: number, sway: number, swayHz: number, bob: number, bobHz: number }
export type TrailStyle = { widthScale: number, lightEmission: number, stops: { string }?, rate: number, size: number, speed: number, life: number, accelY: number, spread: number }
-- A fanfare burst by style: count, speed range, spread, life, size, gravity (accelY, negative falls), spin (degrees a second).
export type FanfareStyle = { count: number, speedMin: number, speedMax: number, spread: number, life: number, size: number, accelY: number, spin: number }
export type Item = { id: string, slot: Slot, scrap: number, color: string?, color2: string?, style: string?, nameKey: string, setOnly: boolean? }

local Wardrobe = {
	-- The Wardrobe opens once the first ship (Config.FirstWorldId) is whole, or the profile has launched to a later world.
	UnlockWorldId = 1,
	RatePerSecond = 4, -- BuyWardrobe / EquipWardrobe / GetWardrobe calls per player per second
	Slots = { "Paint", "Decal", "Flag", "Trail", "Fanfare", "Pose", "WindowLight" } :: { Slot },
	SlotNameKeys = {
		Paint = "WARDROBE_SLOT_PAINT", Decal = "WARDROBE_SLOT_DECAL", Flag = "WARDROBE_SLOT_FLAG", Trail = "WARDROBE_SLOT_TRAIL",
		Fanfare = "WARDROBE_SLOT_FANFARE", Pose = "WARDROBE_SLOT_POSE", WindowLight = "WARDROBE_SLOT_WINDOW",
	} :: { [string]: string },
	-- Hull paint tints the hull's own colours toward the paint by this much (0 keeps the model, 1 flat colour).
	PaintStrength = 0.55,
	TrailLifetime = 1.6, -- seconds a trail segment lasts behind the lifting ship
	TrailWidth = 6, -- studs (R11: was 3; under a 12-stud hull seen from the launch camera a 3 to 5 stud ribbon read as a thin pale column)
	TrailBrightness = 1, -- the ribbon is unlit (LightInfluence 0) at this brightness, so its colours hold by day and by night
	TrailHeadTransparency = 0.05, -- at the ship
	TrailSolidShare = 0.5, -- the ribbon keeps that transparency for this share of its length, then fades to nothing
	TrailTailWidth = 0.4, -- its width at the tail, as a share of its width at the ship
	-- R10 Studio check (bright World 1 day and night, graphics high): at full glow every trail washed to white over a bright sky
	-- (two crossed ribbons add up), and the fanfare and spark particles, sized for close-up, were dots from the launch camera
	-- (Config.LaunchCameraDistance 60 studs away). These scale the styles below for the launch shot.
	TrailLightScale = 0.05, -- times each style's lightEmission (R11: one camera-facing ribbon; was 0.35 on two crossed ones; at 0.2 purple still washed to white at night)
	BurstSizeScale = 2.2, -- times each fanfare style's size (R11: 4 made Star Burst one white blob at night; R12: 3 still did, seen in Studio; 2.2 with the cloud locked to the ship)
	BurstLockedToShip = true, -- the fanfare cloud rises with the ship, so it stays in the launch camera's frame
	BurstSpeedScale = 0.7, -- times each fanfare style's speeds: the cloud stays within about 25 studs of the ship (R12: 0.55 packed Star Burst into a blob)
	BurstBirthShare = 0.4, -- a particle is born at this share of its full size,
	BurstGrowShare = 0.15, -- reaches full size this far into its life,
	BurstHoldShare = 0.65, -- holds it until here, then shrinks to nothing
	BurstBrightness = 1.3, -- unlit (LightInfluence 0) at this brightness
	BurstLightEmission = 0.15,
	BurstZOffset = 2, -- studs toward the camera, so the hull does not hide the cloud's middle
	BurstWaves = 3, -- the burst repeats this many times in all,
	BurstWaveGapSeconds = 0.5, -- this far apart, from the rising ship
	TrailSparkSizeScale = 2, -- times each trail style's spark size
	BurstCount = 60, -- particles in a fanfare burst
	BurstFallbackSeconds = 2.0, -- the fanfare fires when the launch camera settles (CameraDirector.FollowShip onSettled); if that never comes, after this long (above Config.LaunchCameraGlideSeconds 1.5). R10: fired at lift-off it went off behind the player's avatar
	BurstLifetime = 1.8,
	BurstShortShare = 0.6, -- the shortest particle life, as a share of BurstLifetime
	BurstSpeedMin = 14, -- studs a second
	BurstSpeedMax = 30,
	BurstSpread = 180, -- degrees
	BurstSize = 1.2, -- studs at birth, shrinking to nothing
	FlagPoleHeight = 6, -- studs
	FlagPoleThickness = 0.3,
	FlagWidth = 3.2,
	FlagHeight = 1.8,
	FlagInk = "1F1F2E", -- the dark of a flag cell marked "k"
	FlagCols = 9, -- cells across the cloth; the rows are the pattern's height (FlagHeight / rows tall)
	FlagSymbolDepth = 0.12, -- studs a symbol cell stands proud of each face of the cloth
	-- What each flag style draws on the cloth (rows of FlagCols characters: "." the cloth, "o" the second colour, "w" white, "k" FlagInk). One pattern per style.
	FlagPatterns = {
		pennant = { "wwwwwwwww", ".........", ".........", ".........", "wwwwwwwww" },
		heart = { "..ww.ww..", ".wwwwwww.", ".wwwwwww.", "..wwwww..", "....w...." },
		star = { "....w....", "...www...", "wwwwwwwww", ".wwwwwww.", "..ww.ww.." },
		swirl = { "..wwwww..", ".w.....w.", ".w.www.w.", ".w...w.w.", "..wwww.w." },
		alien = { ".wwwwwww.", "wwkwwwkww", "wwkwwwkww", ".wwwwwww.", "..w...w.." },
		rainbow = { ".........", "ooooooooo", ".........", "ooooooooo", "........." },
	} :: { [string]: { string } },
	-- Trail by style: the ribbon behind the lifting ship (width x TrailWidth, glow, colours: the item's two, or `stops` when given) and the
	-- sparks it sheds (rate a second, size, speed, life, gravity up when positive, spread). Every style differs in more than colour.
	TrailStyles = {
		sparkle = { widthScale = 1, lightEmission = 1, rate = 25, size = 0.5, speed = 4, life = 1.0, accelY = 0, spread = 180 },
		rainbow = { widthScale = 1.4, lightEmission = 1, stops = { "FF6B6B", "FFD23F", "7FE38A", "6EC6FF", "9B7BFF" }, rate = 0, size = 0, speed = 0, life = 0, accelY = 0, spread = 0 },
		embers = { widthScale = 0.8, lightEmission = 1, rate = 30, size = 0.6, speed = 6, life = 1.2, accelY = 8, spread = 40 },
		frost = { widthScale = 1.2, lightEmission = 0.4, rate = 18, size = 0.4, speed = 2, life = 1.6, accelY = -4, spread = 180 },
		bubbles = { widthScale = 0.5, lightEmission = 0.2, rate = 12, size = 1.0, speed = 3, life = 1.8, accelY = 6, spread = 120 },
		cosmic = { widthScale = 1.8, lightEmission = 1, rate = 40, size = 0.35, speed = 10, life = 1.4, accelY = 0, spread = 180 },
	} :: { [string]: TrailStyle },
	-- Fanfare by style (the lift-off burst). Same shape rule: every style differs in more than colour.
	FanfareStyles = {
		confetti = { count = 70, speedMin = 10, speedMax = 24, spread = 180, life = 2.2, size = 0.6, accelY = -22, spin = 360 },
		streamers = { count = 40, speedMin = 20, speedMax = 36, spread = 45, life = 2.0, size = 1.6, accelY = -10, spin = 90 },
		fireworks = { count = 80, speedMin = 24, speedMax = 40, spread = 180, life = 1.6, size = 0.9, accelY = -6, spin = 0 },
		starburst = { count = 36, speedMin = 30, speedMax = 30, spread = 180, life = 1.2, size = 1.8, accelY = 0, spin = 180 },
		goldenrain = { count = 90, speedMin = 2, speedMax = 8, spread = 180, life = 2.6, size = 0.5, accelY = -30, spin = 0 },
	} :: { [string]: FanfareStyle },
	-- Decal emblem (pixel art of EmblemCell studs a pixel): each style is rows of equal length, "#" the item's colour, "o" its second colour (the
	-- first when it has none), "." nothing. Row 1 is the top. The emblem goes on both long sides of the ship's body (its biggest built module),
	-- EmblemAlong of the body's depth from its centre, centred EmblemHeightShare of its height up, at most EmblemFill of that height tall
	-- (EmblemCell shrinks to fit), EmblemGap studs off the body so it does not z-fight with it.
	EmblemCell = 0.7,
	EmblemDepth = 0.15,
	EmblemGap = 0.1,
	EmblemHeightShare = 0.5,
	EmblemAlong = -0.22,
	EmblemFill = 0.8,
	ModuleBuiltBelow = 0.5, -- a module part this transparent or less counts as built (ghosts are data/Camp GhostTransparency, 0.8)
	HullFallback = { x = 10, y = 8, z = 12 }, -- the hull's size when the ship has no mesh parts yet
	EmblemPatterns = {
		stars = { "...#...", "...#...", "#######", ".#####.", "..###..", ".##.##.", ".#...#." },
		stripes = { "#######", ".......", "#######", ".......", "#######", ".......", "#######" },
		checker = { "#o#o#o#", "o#o#o#o", "#o#o#o#", "o#o#o#o", "#o#o#o#", "o#o#o#o", "#o#o#o#" },
		flames = { "...#...", "..##...", ".###.#.", ".#o##o#", "##oo#oo", "#ooooo#", ".ooooo." },
		paw = { ".#...#.", "##...##", "...#...", "..###..", ".#####.", ".#####.", "..#.#.." },
		planet = { "..###..", ".#####.", "o#####o", "ooooooo", ".#####.", ".#####.", "..###.." },
	} :: { [string]: { string } },
	-- Pose motions by item style: the whole ship (slab hull, modules, drawn parts) moves as one about the slab's top.
	PoseMotion = {
		wave = { hover = 0, tiltX = 0, tiltZ = 0, sway = 1.5, swayHz = 0.35, bob = 0, bobHz = 0 },
		salute = { hover = 0.4, tiltX = -3, tiltZ = 0, sway = 0, swayHz = 0, bob = 0, bobHz = 0 },
		cheer = { hover = 0.3, tiltX = 0, tiltZ = 0, sway = 0, swayHz = 0, bob = 0.35, bobHz = 0.9 },
		dance = { hover = 0.2, tiltX = 0, tiltZ = 0, sway = 3, swayHz = 0.8, bob = 0.25, bobHz = 1.6 },
	} :: { [string]: Motion },
	-- Window light: a row of glowing panes on both long sides of the body, WindowAlong of its depth from the centre, plus a point light; parts whose
	-- name contains WindowNameMatch also take the colour.
	WindowCount = 3,
	WindowSize = { x = 1.1, y = 1.1, z = 0.15 }, -- studs
	WindowSpacing = 2.2, -- studs between pane centres
	WindowHeightShare = 0.62, -- of the body's height
	WindowAlong = 0.24,
	WindowGap = 0.1,
	WindowLightRange = 16,
	WindowLightBrightness = 1.4,
	WindowNameMatch = "window",
	Items = {
	{ id = "PaintSky", slot = "Paint", scrap = 20000, color = "6EC6FF", color2 = nil, style = nil, nameKey = "WARDROBE_PAINTSKY" },
	{ id = "PaintMint", slot = "Paint", scrap = 20000, color = "7FE3B4", color2 = nil, style = nil, nameKey = "WARDROBE_PAINTMINT" },
	{ id = "PaintSunset", slot = "Paint", scrap = 20000, color = "FF9A62", color2 = nil, style = nil, nameKey = "WARDROBE_PAINTSUNSET" },
	{ id = "PaintBerry", slot = "Paint", scrap = 20000, color = "C75BD6", color2 = nil, style = nil, nameKey = "WARDROBE_PAINTBERRY" },
	{ id = "PaintMidnight", slot = "Paint", scrap = 20000, color = "3E4A9E", color2 = nil, style = nil, nameKey = "WARDROBE_PAINTMIDNIGHT" },
	{ id = "PaintCream", slot = "Paint", scrap = 20000, color = "FFF1C9", color2 = nil, style = nil, nameKey = "WARDROBE_PAINTCREAM" },
	{ id = "PaintChrome", slot = "Paint", scrap = 250000, color = "D8E2EC", color2 = nil, style = nil, nameKey = "WARDROBE_PAINTCHROME" },
	{ id = "PaintGolden", slot = "Paint", scrap = 1000000, color = "FFC83D", color2 = nil, style = nil, nameKey = "WARDROBE_PAINTGOLDEN" },
	{ id = "DecalStars", slot = "Decal", scrap = 60000, color = "FFE066", color2 = nil, style = "stars", nameKey = "WARDROBE_DECALSTARS" },
	{ id = "DecalStripes", slot = "Decal", scrap = 60000, color = "FFFFFF", color2 = nil, style = "stripes", nameKey = "WARDROBE_DECALSTRIPES" },
	{ id = "DecalChecker", slot = "Decal", scrap = 75000, color = "1F1F2E", color2 = "FFFFFF", style = "checker", nameKey = "WARDROBE_DECALCHECKER" },
	{ id = "DecalFlames", slot = "Decal", scrap = 75000, color = "FF7A2F", color2 = "FFD23F", style = "flames", nameKey = "WARDROBE_DECALFLAMES" },
	{ id = "DecalPaw", slot = "Decal", scrap = 90000, color = "FF8FB8", color2 = nil, style = "paw", nameKey = "WARDROBE_DECALPAW" },
	{ id = "DecalPlanet", slot = "Decal", scrap = 90000, color = "7FB8FF", color2 = "FFD27F", style = "planet", nameKey = "WARDROBE_DECALPLANET" },
	{ id = "FlagPennant", slot = "Flag", scrap = 60000, color = "FF6B6B", color2 = nil, style = "pennant", nameKey = "WARDROBE_FLAGPENNANT" },
	{ id = "FlagHeart", slot = "Flag", scrap = 60000, color = "FF8FB8", color2 = nil, style = "heart", nameKey = "WARDROBE_FLAGHEART" },
	{ id = "FlagStar", slot = "Flag", scrap = 75000, color = "FFD23F", color2 = nil, style = "star", nameKey = "WARDROBE_FLAGSTAR" },
	{ id = "FlagSwirl", slot = "Flag", scrap = 75000, color = "9B7BFF", color2 = nil, style = "swirl", nameKey = "WARDROBE_FLAGSWIRL" },
	{ id = "FlagAlien", slot = "Flag", scrap = 90000, color = "7FE38A", color2 = nil, style = "alien", nameKey = "WARDROBE_FLAGALIEN" },
	{ id = "FlagRainbow", slot = "Flag", scrap = 90000, color = "FF6B6B", color2 = "6EC6FF", style = "rainbow", nameKey = "WARDROBE_FLAGRAINBOW" },
	{ id = "TrailSparkle", slot = "Trail", scrap = 200000, color = "FFF0A8", color2 = "FFD23F", style = "sparkle", nameKey = "WARDROBE_TRAILSPARKLE" },
	{ id = "TrailRainbow", slot = "Trail", scrap = 250000, color = "FF6B6B", color2 = "6EC6FF", style = "rainbow", nameKey = "WARDROBE_TRAILRAINBOW" },
	{ id = "TrailEmbers", slot = "Trail", scrap = 250000, color = "FF7A2F", color2 = "FFD23F", style = "embers", nameKey = "WARDROBE_TRAILEMBERS" },
	{ id = "TrailFrost", slot = "Trail", scrap = 300000, color = "BFEFFF", color2 = "FFFFFF", style = "frost", nameKey = "WARDROBE_TRAILFROST" },
	{ id = "TrailBubbles", slot = "Trail", scrap = 300000, color = "9FE8FF", color2 = "FFFFFF", style = "bubbles", nameKey = "WARDROBE_TRAILBUBBLES" },
	{ id = "TrailCosmic", slot = "Trail", scrap = 350000, color = "9B7BFF", color2 = "FF8FB8", style = "cosmic", nameKey = "WARDROBE_TRAILCOSMIC" },
	{ id = "FanfareConfetti", slot = "Fanfare", scrap = 200000, color = "FF6B6B", color2 = "FFD23F", style = "confetti", nameKey = "WARDROBE_FANFARECONFETTI" },
	{ id = "FanfareStreamers", slot = "Fanfare", scrap = 250000, color = "6EC6FF", color2 = "FF8FB8", style = "streamers", nameKey = "WARDROBE_FANFARESTREAMERS" },
	{ id = "FanfareFireworks", slot = "Fanfare", scrap = 300000, color = "FFD23F", color2 = "FF6B6B", style = "fireworks", nameKey = "WARDROBE_FANFAREFIREWORKS" },
	{ id = "FanfareStarBurst", slot = "Fanfare", scrap = 350000, color = "FFF0A8", color2 = "FFFFFF", style = "starburst", nameKey = "WARDROBE_FANFARESTARBURST" },
	{ id = "FanfareGoldenRain", slot = "Fanfare", scrap = 350000, color = "FFC83D", color2 = "FFF0A8", style = "goldenrain", nameKey = "WARDROBE_FANFAREGOLDENRAIN" },
	{ id = "PoseWave", slot = "Pose", scrap = 150000, color = nil, color2 = nil, style = "wave", nameKey = "WARDROBE_POSEWAVE" },
	{ id = "PoseSalute", slot = "Pose", scrap = 150000, color = nil, color2 = nil, style = "salute", nameKey = "WARDROBE_POSESALUTE" },
	{ id = "PoseCheer", slot = "Pose", scrap = 200000, color = nil, color2 = nil, style = "cheer", nameKey = "WARDROBE_POSECHEER" },
	{ id = "PoseDance", slot = "Pose", scrap = 250000, color = nil, color2 = nil, style = "dance", nameKey = "WARDROBE_POSEDANCE" },
	-- Set rewards (data/Mastery): granted by Services/Mastery when a Codex page is whole at a star; there is no price path.
	{ id = "SetVerdantFlag", slot = "Flag", scrap = 0, color = "6BCB3F", color2 = nil, style = "pennant", nameKey = "WARDROBE_SETVERDANTFLAG", setOnly = true },
	{ id = "SetVerdantTrail", slot = "Trail", scrap = 0, color = "9BE37A", color2 = "FFE066", style = "sparkle", nameKey = "WARDROBE_SETVERDANTTRAIL", setOnly = true },
	{ id = "SetFrostFlag", slot = "Flag", scrap = 0, color = "BFEFFF", color2 = nil, style = "star", nameKey = "WARDROBE_SETFROSTFLAG", setOnly = true },
	{ id = "SetFrostTrail", slot = "Trail", scrap = 0, color = "9FD8FF", color2 = "FFFFFF", style = "frost", nameKey = "WARDROBE_SETFROSTTRAIL", setOnly = true },
	{ id = "WindowWarm", slot = "WindowLight", scrap = 60000, color = "FFD98A", color2 = nil, style = "warm", nameKey = "WARDROBE_WINDOWWARM" },
	} :: { Item },
	ById = {} :: { [string]: Item },
}

for _, item in ipairs(Wardrobe.Items) do
	Wardrobe.ById[item.id] = item
end

return Wardrobe
