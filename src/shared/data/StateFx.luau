--!strict
-- ReplicatedStorage.Shared.data.StateFx: the effects that ride the alien presentation-state markers (behind data/Flags.AlienStates,
-- off). Master prompt section 5, in what this game has: ParticleEmitters on pooled client parts, Roblox's own soft sprite (no asset id
-- anywhere here), no sounds. Drawn by the client's World.StateFx; the server never reads this table and nothing here decides an outcome.
-- Markers: which recipe each locomotion family (data/AlienStates.Families) plays on each marker; a family without a name plays nothing.
-- Signature is not a recipe of its own: it plays the species' existing flourish (data/Effects, World.SpeciesFx), so it is not repeated here.
-- Recipes: `count` particles per play (1 to 6) held under `cap` after the comfort scale; lifetime and speed are ranges; size and alpha
-- run from the first number to the second over a particle's life; spread is the emission cone in degrees; accel is studs per second
-- squared (up is positive); colour is a hex, or the species' rarity colour (Theme.Rarity) when `rarity` is true; light is LightEmission (0 to 1);
-- `flash` marks a bright pulse that Settings Flashes off turns into a plain soft puff; socket names where it hangs (Shared/StateFxMath).
-- Budget: effects played at once across the whole client, per frame and per second, a pool of reusable parts, and the distance past
-- which a marker is ignored. A phone is lower than a computer, like data/Rigs Budget.

export type Recipe = {
	count: number,
	cap: number,
	lifetime: { number },
	speed: { number },
	size: { number },
	alpha: { number },
	spread: number,
	accel: number,
	color: string, -- hex
	rarity: boolean, -- true: Theme.Rarity of the species' tier replaces `color`
	light: number,
	flash: boolean,
	socket: string,
}
export type MarkerRow = { families: { [string]: string }, reuseFlourish: boolean? }
export type BudgetRow = { PerFrame: number, PerSecond: number, Pool: number, Distance: number }

local recipes: { [string]: Recipe } = {
	GroundPuff = { count = 2, cap = 3, lifetime = { 0.35, 0.55 }, speed = { 1, 2.5 }, size = { 0.4, 0.9 }, alpha = { 0.55, 1 }, spread = 70, accel = 1, color = "F2EBDD", rarity = false, light = 0, flash = false, socket = "FX_Root" },
	HopPuff = { count = 4, cap = 5, lifetime = { 0.4, 0.6 }, speed = { 2, 4 }, size = { 0.5, 1.1 }, alpha = { 0.5, 1 }, spread = 85, accel = 1, color = "F2EBDD", rarity = false, light = 0, flash = false, socket = "FX_Root" },
	WorkChip = { count = 4, cap = 6, lifetime = { 0.25, 0.4 }, speed = { 5, 9 }, size = { 0.25, 0.05 }, alpha = { 0, 1 }, spread = 55, accel = -18, color = "FFD66B", rarity = false, light = 0.6, flash = true, socket = "FX_Work" },
	NoticePuff = { count = 3, cap = 4, lifetime = { 0.45, 0.7 }, speed = { 2, 4 }, size = { 0.5, 0.15 }, alpha = { 0, 1 }, spread = 40, accel = 3, color = "FFE066", rarity = false, light = 0.4, flash = false, socket = "FX_Head" }, -- Round 16: the first Moop's perk-up, played by World/StateFx.Burst (no marker)
	CaptureSparkle = { count = 6, cap = 6, lifetime = { 0.6, 0.9 }, speed = { 5, 7 }, size = { 0.5, 0.1 }, alpha = { 0, 1 }, spread = 180, accel = 2, color = "FFFFFF", rarity = true, light = 0.5, flash = true, socket = "FX_Capture" },
}

-- Every family named by data/AlienStates.Families has an entry in each marker row it plays on; anything missing plays nothing.
local markers: { [string]: MarkerRow } = {
	Footstep = { families = { quadruped = "GroundPuff", biped = "GroundPuff", crawler = "GroundPuff", multilegged = "GroundPuff", hopper = "HopPuff" } },
	WorkContact = { families = { quadruped = "WorkChip", biped = "WorkChip", hopper = "WorkChip", crawler = "WorkChip", flyer = "WorkChip", swimmer = "WorkChip", multilegged = "WorkChip", serpentine = "WorkChip", anomaly = "WorkChip" } },
	Signature = { families = {}, reuseFlourish = true },
	CapturePeak = { families = { quadruped = "CaptureSparkle", biped = "CaptureSparkle", hopper = "CaptureSparkle", crawler = "CaptureSparkle", flyer = "CaptureSparkle", swimmer = "CaptureSparkle", multilegged = "CaptureSparkle", serpentine = "CaptureSparkle", anomaly = "CaptureSparkle" } },
	CaptureEnd = { families = {} }, -- nothing: the spiral (World.Spectacle) owns the end of a catch
}

local budget: { Desktop: BudgetRow, Phone: BudgetRow } = {
	Desktop = { PerFrame = 3, PerSecond = 30, Pool = 10, Distance = 70 },
	Phone = { PerFrame = 1, PerSecond = 10, Pool = 4, Distance = 45 },
}

return {
	Recipes = recipes,
	Markers = markers,
	Budget = budget,
	ReducedCount = 1, -- Reduced Motion: the one soft sparkle CapturePeak plays, and the only marker that plays
	ParkY = -5000, -- where a pooled part waits (studs below the world)
	Slack = 0.2, -- seconds past a recipe's longest lifetime before its part is parked
	MaxCount = 6, -- no recipe may ask more than this
	SocketOrder = { "FX_Work", "FX_Capture", "FX_Root", "FX_Head" },
}
