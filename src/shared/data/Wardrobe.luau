--!strict
-- ReplicatedStorage.Shared.data.Wardrobe: the Ship Wardrobe catalog, the late-game Scrap sink (docs/production/reviews/2026-12-19_progression.md,
-- "Ship Wardrobe"). Cosmetics only: nothing here changes income, luck, speed or any gate. Scrap only, never Robux; no random drops, no
-- timers, no rotation, no limited items. Every number is here: prices, the rate limit, the unlock rule. Names are strings (nameKey).
-- Services/Wardrobe decides every buy and equip; Shared/WardrobeMath holds the pure rules; UI/WardrobeScreen shows them;
-- World/WardrobeFx draws the paint, flag, trail and fanfare on the camp ship. Colours are hex strings (Color3.fromHex on the client).
-- Slots drawn today: Paint (hull tint), Flag (a pole and pennant on the hull), Trail (a Trail behind the lifting ship), Fanfare
-- (a coloured burst at lift-off). Decal, Pose and WindowLight are owned and equipped but not drawn yet (they need art).

export type Slot = "Paint" | "Decal" | "Flag" | "Trail" | "Fanfare" | "Pose" | "WindowLight"
-- setOnly: a Set reward (data/Mastery): never sold, scrap is 0 and WardrobeMath.CanBuy refuses it with the reason "SetOnly"; Services/Mastery grants it.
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
	TrailWidth = 3, -- studs
	BurstCount = 60, -- particles in a fanfare burst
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
