--!strict
-- ReplicatedStorage.Shared.data.Behavior: wild-alien behaviour numbers (Round 18, behind data/Flags.Round18; owner feedback O16 and
-- directive C1 to C4). Presentation only, client side: the server still owns where a wild alien stands for catch range, so every
-- offset here stays within MaxDriftStuds of that position and eases to zero the moment the player is in catch range or an
-- encounter starts. Read by Shared/BehaviorMath and Client/World/WildBehavior. Tune here, never in the logic.

export type Locomotion = "hop" | "trot" | "scuttle" | "hover" | "walk"

export type Style = {
	period: number, -- seconds for one hop, one step cycle, one hover bob
	amp: number, -- studs of lift (hop: arc height; trot/walk: body bob; scuttle: foot patter; hover: bob swing)
	rest: number, -- studs of lift held at the bottom of the cycle (hover only; every other style rests on the ground at 0)
	pause: number, -- 0..1 share of the cycle spent still (hop: crouched on the ground; scuttle: between shuffles)
	roll: number, -- degrees of rocking
	slide: number, -- studs of sideways shuffle along the body (scuttle only)
}

local data = {
	MaxDriftStuds = 1.5, -- the farthest a visual offset may sit from the server position
	FarStuds = 80, -- beyond this a record is refreshed at FarSeconds, from its cached pose
	FarSeconds = 0.2,
	GroundTrustStuds = 2.5, -- a ground ray that lands farther than this from the server's floor is a prop or roof, not the ground
	EaseSeconds = 0.25, -- weight in and out of the behaviour layer (a catch uses EaseSecondsFast)
	EaseSecondsFast = 0.12,
	FreezeStuds = 13.5, -- inside this the layer is off (a bit beyond Config.CaptureInteractDistance, so a catch never starts mid-pose)

	styles = {
		hop = { period = 2.6, amp = 0.55, rest = 0, pause = 0.45, roll = 0, slide = 0 },
		trot = { period = 0.7, amp = 0.1, rest = 0, pause = 0, roll = 2, slide = 0 },
		scuttle = { period = 1.9, amp = 0.05, rest = 0, pause = 0.55, roll = 3, slide = 0.9 },
		hover = { period = 3.4, amp = 0.18, rest = 1.1, pause = 0, roll = 3, slide = 0 },
		walk = { period = 1.1, amp = 0.06, rest = 0, pause = 0, roll = 1, slide = 0 },
	} :: { [string]: Style },
	hoverShadow = { transparency = 0.55, studs = 2.4 }, -- the soft disc on the ground under a hover type

	-- Locomotion per species id. World 1 is reviewed one by one; every other world is inferred from the concept text
	-- (BehaviorMath.Infer) and is listed as unreviewed.
	locomotion = {
		Mossbop = "hop", -- Moop: squash on the ground, small grounded hop
		Pebblet = "walk", -- Clod: pebble with legs
		Glimmo = "hover", -- Gloop: jelly firefly
		Twiglet = "walk", -- Sticks
		Puffpuff = "hop", -- Pip: dandelion puff, bounces
		Snailbyte = "walk", -- Gus: snail, slow steady slide
		Buzzlebee = "hover", -- Bix: bee
		Lanternewt = "walk", -- Lumi: newt
		Rocklobber = "scuttle", -- Boris: crab
		Zapfinch = "hop", -- bird that hops on the ground
		Sparkfox = "trot", -- Vixa: fox
		Thunderhog = "trot", -- Ruckus: hedgehog
		Gloomoth = "hover", -- Iris: moth
		Gaiabloom = "trot", -- Alora: stag
		Radish = "hover", -- Ra: sun disk, intentional hover
		Panpipe = "trot", -- Puck: goat
		Wisplet = "hover", -- Wick: will-o'-the-wisp
		Spookum = "hover", -- Boo: ghost, a low hover
		Nebulyn = "hover", -- Murmur: nebula cloud
	} :: { [string]: string },
	hoverRest = { Spookum = 0.6 } :: { [string]: number }, -- a lower hover for species that only drift an inch off the ground

	-- The Moop personality (peek, head tilt, joy hop). Species with a row here get it.
	personality = {
		Mossbop = true,
	} :: { [string]: boolean },
	peek = {
		triggerStuds = 28, -- the player comes this close, and is not yet in catch range
		cooldownSeconds = 40, -- before the same alien peeks again
		duckSeconds = 0.35,
		holdSeconds = 1.6,
		recoverSeconds = 0.5,
		duckPitch = 9, -- degrees of bow in the duck
		leanDegrees = 12,
		leanStuds = 0.6, -- sideways lean out from behind the anchor
		turnDegrees = 25, -- the most it turns toward the player
		tickSeconds = 0.9, -- the three "!" ticks stay this long, once per alien
		tickLiftStuds = 0.5, -- above the top of the alien
	},
	tilt = {
		stillSeconds = 1.5, -- the player stands still this long within triggerStuds
		stillSpeed = 0.6, -- studs per second that counts as still
		degrees = 12,
	},
	joy = {
		everyMin = 14, -- seconds between joy hops
		everyMax = 26,
		seconds = 1.1,
		height = 0.8,
	},

	-- C3: two foxes circle each other. Planned; off until the owner reviews it.
	chase = {
		enabled = false,
		species = "Sparkfox",
		pairStuds = 30,
		radius = 1.2, -- the circle's radius, kept under MaxDriftStuds
		seconds = 4,
		cooldownSeconds = 60,
		degreesPerSecond = 200,
	},
	-- C4: creatures drift under a shelter prop in rain and sit. Planned; off until the owner reviews it.
	shelter = {
		enabled = false,
		attribute = "RainShelter", -- Workspace prop attribute (Vector3 position is read from the instance)
		rangeStuds = 24,
		sitStuds = 1.5, -- how far it may drift (clamped to MaxDriftStuds)
		sitDip = 0.08, -- fraction the pose lowers when sitting
	},
}

-- Disabled-by-default rows are mutated after the table so the data linter sees plain literals above.
data.chase.enabled = false
data.shelter.enabled = false

return data
