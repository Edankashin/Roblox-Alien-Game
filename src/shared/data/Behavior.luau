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

export type GroundStyle = {
	waitMin: number, waitMax: number, anticipate: number, hops: number, hopSeconds: number, landSeconds: number, amp: number, bow: number, landBow: number,
	spring: number, axis: string, reach: number, turn: boolean, turnSeconds: number, moveSeconds: number, bob: number, sway: number, stepSeconds: number,
	idleYaw: number, breathe: number,
}

export type HoverRow = { rest: number, amp: number, period: number, flutter: number, flutterHz: number, shadow: number, why: string }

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

	-- Round 19A (behind Flags.Round19A; owner: "Ground-based creatures appear to float"). Ground species are still most of the time and
	-- act in short deliberate actions on a per-individual schedule (Shared/GroundMath); their rest lift is exactly 0. Hoverers keep
	-- hovering on purpose, each with a height, a bob and a ground shadow of its own. Maths: Shared/GroundMath.
	grounded = {
		airborneThreshold = 0.08, -- studs of lift above which a ground creature counts as off the ground (the specs and tools/studio/ground_gap.luau)
		maxAirborneShare = 0.2, -- no ground species spends more than this share of time off the ground
		restTolerance = 0.08, -- the lowest visible point of a ground species at rest sits within this of the ground
		-- Species whose style differs from their locomotion's own name below.
		styleOf = {
			Puffpuff = "bounce", -- Pip: a springy double bounce on its stem
			Zapfinch = "hopSmall", -- the bird hops low
			Snailbyte = "slide", -- Gus: a slow glide with no bob
			Twiglet = "walk",
		} :: { [string]: string },
		-- One row per style. Hop styles use anticipate/hops/hopSeconds/landSeconds; move styles use axis/reach/turn/moveSeconds.
		styles = {
			hop = { waitMin = 3.6, waitMax = 8, anticipate = 0.22, hops = 1, hopSeconds = 0.42, landSeconds = 0.2, amp = 0.5, bow = 7, landBow = 6, spring = 0, axis = "none", reach = 0, turn = false, turnSeconds = 0, moveSeconds = 0, bob = 0, sway = 0, stepSeconds = 0.4, idleYaw = 9, breathe = 1.2 },
			hopSmall = { waitMin = 2.8, waitMax = 6, anticipate = 0.15, hops = 1, hopSeconds = 0.3, landSeconds = 0.15, amp = 0.3, bow = 5, landBow = 4, spring = 0, axis = "none", reach = 0, turn = false, turnSeconds = 0, moveSeconds = 0, bob = 0, sway = 0, stepSeconds = 0.4, idleYaw = 14, breathe = 1.2 },
			bounce = { waitMin = 4.2, waitMax = 9, anticipate = 0.25, hops = 2, hopSeconds = 0.34, landSeconds = 0.3, amp = 0.38, bow = 9, landBow = 7, spring = 6, axis = "none", reach = 0, turn = false, turnSeconds = 0, moveSeconds = 0, bob = 0, sway = 0, stepSeconds = 0.4, idleYaw = 6, breathe = 1.6 },
			trot = { waitMin = 4, waitMax = 9, anticipate = 0, hops = 0, hopSeconds = 0, landSeconds = 0, amp = 0, bow = 0, landBow = 0, spring = 0, axis = "fwd", reach = 0.6, turn = true, turnSeconds = 0.5, moveSeconds = 1.3, bob = 0.05, sway = 2, stepSeconds = 0.3, idleYaw = 16, breathe = 1 },
			scuttle = { waitMin = 2.5, waitMax = 6, anticipate = 0, hops = 0, hopSeconds = 0, landSeconds = 0, amp = 0, bow = 0, landBow = 0, spring = 0, axis = "side", reach = 0.7, turn = false, turnSeconds = 0, moveSeconds = 1.0, bob = 0.03, sway = 3, stepSeconds = 0.17, idleYaw = 5, breathe = 0.8 },
			walk = { waitMin = 3, waitMax = 7, anticipate = 0, hops = 0, hopSeconds = 0, landSeconds = 0, amp = 0, bow = 0, landBow = 0, spring = 0, axis = "fwd", reach = 0.5, turn = true, turnSeconds = 0.6, moveSeconds = 1.8, bob = 0.04, sway = 4, stepSeconds = 0.6, idleYaw = 12, breathe = 1 },
			slide = { waitMin = 4, waitMax = 9, anticipate = 0, hops = 0, hopSeconds = 0, landSeconds = 0, amp = 0, bow = 0, landBow = 0, spring = 0, axis = "fwd", reach = 0.45, turn = true, turnSeconds = 0.9, moveSeconds = 3.2, bob = 0, sway = 1, stepSeconds = 1, idleYaw = 6, breathe = 0.6 },
		} :: { [string]: GroundStyle },
		-- Intentional hoverers. rest: studs the body floats at; amp: the bob; period: seconds per bob; flutter: degrees of fast wing or glow
		-- shimmer at flutterHz; shadow: studs across the ground disc (never smaller than the body); why: one line.
		hover = {
			Glimmo = { rest = 1.4, amp = 0.16, period = 3.2, flutter = 1.5, flutterHz = 5, shadow = 2.4, why = "a jelly firefly: a lazy glow drift at firefly height" },
			Buzzlebee = { rest = 1.6, amp = 0.22, period = 1.7, flutter = 3, flutterHz = 11, shadow = 2.2, why = "a bee: a quick buzzing hover with a fast wing shimmer" },
			Gloomoth = { rest = 1.3, amp = 0.2, period = 2.6, flutter = 4, flutterHz = 6, shadow = 2.6, why = "a moth: a soft fluttering hover with wide wings" },
			Radish = { rest = 1.5, amp = 0.18, period = 4.2, flutter = 0, flutterHz = 1, shadow = 3, why = "a sun disk: a slow solemn float, the biggest shadow" },
			Wisplet = { rest = 1.2, amp = 0.2, period = 2.8, flutter = 2, flutterHz = 4, shadow = 1.8, why = "a will-o'-the-wisp: a flame bobbing at lantern height" },
			Spookum = { rest = 0.6, amp = 0.08, period = 3.6, flutter = 0, flutterHz = 1, shadow = 2.4, why = "a ghost: an inch-low drift just above the ground" },
			Nebulyn = { rest = 1.6, amp = 0.2, period = 4, flutter = 1, flutterHz = 3, shadow = 3, why = "a nebula cloud: a high slow drift" },
		} :: { [string]: HoverRow },
		-- Studs a ground species' resting body is lowered into the grass so its wide body sits in it instead of reading as a ball on a tiny
		-- stem (Puffpuff: a puff on a 0.31-stud stem, the underside about 0.7 studs up). Applied to the rest pose and every frame of it; the
		-- model's lowest visible part is then this far under the ground on purpose. Species to eyeball for the same look are in the review.
		seat = { Puffpuff = 0.4 } :: { [string]: number },
		-- Where a ground creature stands on the stepped ground (Round 19A item 5; maths in Shared/GroundMath.Stand, StepToward, TooDeep).
		ground = {
			stepStuds = 2, -- one block of the stepped ground
			stepSeconds = 0.25, -- the ground under a creature moves by at most one block in this long ...
			movingRate = 2, -- ... or this many times faster while it is walking
			regroundSeconds = 0.12, -- a walker re-reads the ground under it this often (a still one reads it once, when it appears)
			straddleTol = 0.25, -- a ray this much above the centre one is a higher step
			highMajority = 3, -- of the five rays, this many on the higher step: it stands on the higher step, else on its own column
			nudgeStuds = 0.8, -- the rest position moves this far toward the lower side when the body straddles a step (within MaxDriftStuds)
			nudgeSeconds = 0.3, -- and eases there
			waterDepthShare = 0.6, -- water deeper than this share of the body's height: it stands on the bank, else with the body breaking the surface
			floorSlackStuds = 0.05,
		},
		hoverRestMin = 0.5, -- every hoverer rests within this range, the shadow under it always present
		hoverRestMax = 1.8,
		-- The contact shadow under every creature (a soft disc, Transparency 1 is invisible), sized from the body and faded where the
		-- surroundings are dark.
		contact = {
			transparency = 0.45, -- a ground creature's disc (Round 19A item 3: stronger, was 0.6)
			bodyShare = 1.0, -- disc diameter as a share of the body's footprint
			minBodyShare = 0.8, -- never narrower than this share of the body's width, even past maxStuds, and not at the top of a hop
			minStuds = 1.2,
			maxStuds = 5,
			liftShrink = 0.15, -- the disc shrinks by this share at the top of a hop (1 - this stays above minBodyShare)
			biomeFade = { Forest = 0.55, Cave = 0.7 } :: { [string]: number }, -- 1 minus the transparency's gap, so darker ground shows less
			thicknessStuds = 0.05,
			groundLiftStuds = 0.04,
		},
		footTolerance = 0.02, -- an invisible part lower than the lowest visible one is ignored when it differs by more than this
		visibleBelow = 0.9, -- a part with Transparency under this counts as visible for the foot
	},

	-- Round 19A rarity cues (Flags.Round19A): the rarer the alien, the more interesting its discovery. Visual only, client side.
	rarity = {
		Uncommon = {
			popStuds = 30, -- hidden until the player comes this close
			sinkStuds = 1.1, -- ducked down by this much (never beyond the drift limit)
			sinkShare = 0.6, -- and never more than this share of the body's height
			duckPitch = 38, -- degrees of bow
			popSeconds = 0.35,
			popHop = 0.45,
		},
		Rare = {
			clueStuds = 70, -- the trail exists once the player is within this
			trailCount = 6,
			trailSpacing = 2.1,
			trailStartStuds = 2.6, -- the last print is this far from the alien
			trailSide = 0.35,
			trailSizeStuds = 0.55,
			trailTransparency = 0.3,
			skittishStuds = 24, -- the player this close (and outside the freeze radius) makes it back off
			backStuds = 1.3, -- how far it backs off, always within MaxDriftStuds
			backSeconds = 0.8,
			settleSeconds = 4,
		},
		Epic = { -- Epic and above: a slow light shaft over the spot
			heightStuds = 44,
			radiusStuds = 0.7,
			transparency = 0.78,
			pulseSeconds = 5,
			pulseSwing = 0.08,
			sparkleRate = 5,
			tiers = { Epic = true, Legendary = true, Cosmic = true, Secret = true } :: { [string]: boolean },
		},
	},

	-- Round 19A nameplates (Flags.Round19A; reference package: "hide other labels during the tutorial, suppress world nameplates while
	-- catching and during reveals"). Maths: Shared/PlateMath.Collapse and OnlyGuided; the renderer applies them in judgePlates.
	plates = {
		collapseStuds = 18, -- aliens of one species within this of a nearer one lose their plate (a group of four Pips shows one); 10 left two Clod plates in one cave group (Studio 2026-12-26)
		maxShown = 2, -- at most this many wild plates at once: the nearest alien and one other species (five plates lay on one another in the cave)
		guidedStepMax = 1, -- while the tutorial is at or before this step (the first catch) only the guided alien wears a plate
		suppressPollSeconds = 0.1, -- how often the client re-reads "a catch, reveal or discovery card is open" to hide every plate
	},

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
