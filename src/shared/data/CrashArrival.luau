--!strict
-- Round 18 (D1 into D2, owner's choice): the first-visit crash arrival in the tutorial world (UI/CrashArrival's client module
-- World/CrashArrival). A small shuttle falls across the meadow trailing smoke, hits the wreck's spot, the screen dips to white,
-- and the camera is behind the player with the real wreck ahead. Only runs behind Flags.Round18. Every number and colour of it.
-- Shared/CinematicMath does the timeline arithmetic (CrashPhase, Bezier, FallProgress) and tests/CrashArrivalMath.spec.luau
-- checks it. Seconds unless a name says otherwise; offsets are studs from the wreck (the camp ship's ground position) unless a
-- name says "Camera" (from the player's root part).

export type Offset = { x: number, y: number, z: number }

local CrashArrival = {
	-- The timeline: flight + impact + dip is the whole moment (4 to 6 seconds); control returns at the end of the dip, and the
	-- white then fades away over OutSeconds on the gameplay camera.
	FlightSeconds = 3.4, -- the shuttle falls
	ImpactSeconds = 0.8, -- flash, dust and a shake at the wreck while the camera holds
	DipSeconds = 0.4, -- the screen goes to white; the cut to the behind-the-player seat is at its end
	OutSeconds = 0.45, -- the white clears
	ReducedOutSeconds = 0.5, -- Reduced Motion: no flight at all, a calm fade from white into the behind-the-player seat
	WaitForLoadingSeconds = 3, -- at most this long for the loading screen to leave before the moment starts
	WaitForCharacterSeconds = 45, -- was 10: twice (2026-12-27 and 28, both the first Play after the place was opened) the arrival ended without a word before its first shot and the player got the HUD and no opening; the end state matched the no-character exit after this wait (probable cause, not proven: that exit now prints). The loading screen stays up while this waits (its own caps still apply); the watchdog's MaxSeconds (90) is the outer bound.
	RewaitForCharacterSeconds = 8, -- a second, short wait when the character is between two spawns as the loading screen leaves (2026-12-28: the avatar is replaced while it loads on the first Play after opening the place; the watchdog used to end the arrival there)
	WaitForSiteSeconds = 6, -- at most this long for the crash site to stream in before the loading screen is let go
	SiteFolder = "CrashSite", -- Workspace.World.<this>
	SiteMinParts = 200,
	StartDelaySeconds = 0.35, -- a breath after the loading screen is gone

	-- The shuttle's path: a quadratic Bezier from Start through Control to the rest point, so it comes in on a shallow dive.
	Start = { x = 96, y = 78, z = -70 },
	Control = { x = 44, y = 30, z = -22 },
	Rest = { x = 0, y = 3.2, z = 0 },
	FallPower = 1.35, -- progress = t ^ this: it speeds up as it falls
	RollDegrees = 9, -- the lean it holds along the path
	LengthStuds = 34,

	-- The D1 camera: high over the meadow, off the player's left shoulder, drifting toward the wreck.
	CameraOffset = { x = 14, y = 17, z = 30 }, -- from the player's root part
	CameraDollyStuds = 9, -- it creeps this far toward the wreck during the flight
	CameraFov = 64,
	LookAtWreckLift = 14, -- the camera looks at the wreck this high up, pulled toward the shuttle by LookFollowShuttle
	LookFollowShuttle = 0.3, -- 0 never follows the shuttle, 1 locks onto it
	ShakeStuds = 0.9, -- the impact shake's first amplitude (skipped under Reduced Motion or with Screen Shake off)

	-- The D2 camera (the same seat the old crash opener ended in): behind the player, a little above, looking ahead.
	SeatBehind = 12,
	SeatAbove = 6,
	SeatLookAhead = 10, -- it looks at the point this far ahead of the player...
	SeatLookUp = 3, -- ...and this high

	-- The shuttle prop: hex strings, so the headless runner reads them.
	Colors = {
		Hull = "F2E8D5",
		Canopy = "1E3A6B",
		Stripe = "5FA83A",
		EngineRing = "FF8A1F",
		Scorch = "3A332E",
		Flash = "FFF6D6",
		Dust = "C9B48F",
		Smoke = "2B2723",
		Spark = "FFB347",
	},
	-- Part sizes (studs) of the shuttle, nose toward -Z: hull, nose wedge, canopy, stripe, engine ring, a fin.
	Parts = {
		Hull = { x = 7, y = 5, z = 18 },
		Nose = { x = 6.4, y = 4.4, z = 8 },
		Canopy = { x = 4.6, y = 1.6, z = 7 },
		Stripe = { x = 7.2, y = 0.9, z = 15 },
		Engine = { x = 5.6, y = 5.6, z = 2.4 },
		Fin = { x = 0.7, y = 4.5, z = 5 },
	},

	Smoke = {
		Rate = 34,
		Lifetime = 2.6,
		SizeFrom = 3,
		SizeTo = 11,
		Transparency = 0.15,
		Speed = 2,
		Texture = "rbxasset://textures/particles/smoke_main.dds",
	},
	Sparks = { Rate = 22, Lifetime = 0.7, Speed = 16, Size = 0.6, Texture = "rbxasset://textures/particles/sparkles_main.dds" },
	Light = { Range = 26, Brightness = 3 },
	Flash = { StartSize = 4, EndSize = 30, Seconds = 0.4, Transparency = 0.2 },
	Dust = { Count = 36, Lifetime = 1.6, Speed = 22, SizeFrom = 4, SizeTo = 14, Texture = "rbxasset://textures/particles/smoke_main.dds" },
	Smoulder = { Seconds = 9, Rate = 12, SizeFrom = 4, SizeTo = 12, Lifetime = 3.2, HeightStuds = 5 }, -- bridges to the wreck's own smoke
	ParticleCap = 120, -- a hard ceiling on emitted particles scaled by the player's Particles level

	-- Round 19B (Flags.Round19B, owner's storyboard Crash.png): the staged cinematic, 6.5 s in four shots. The real ship of data/WreckShip
	-- (World/WreckShip.BuildFlightModel, the stage the player actually has: the first arrival's is 0, the wreck) flies in, loses a thruster,
	-- brushes a blossom branch, skids in as the wreck the player then repairs, and the camera holds on it before easing to the player's own.
	-- Path points are studs from the wreck's pivot at rest (the ship is moving toward -X, the way its nose points on the pad).
	Round19B = {
		Timeline = { chase = 1.6, brush = 1.4, skid = 1.8, hold = 1.7 }, -- 6.5 s in all
		-- The ship model's nose is -X; the flight code poses with -Z forward, so the model is turned this many degrees about Y.
		NoseYawDegrees = -90,
		PivotLocal = { x = -1, y = 4, z = 0 }, -- ship-local point the model's pivot sits at (about the middle of the hull)
		-- Ship-local points of the two thrusters' rear faces, where each exhaust starts (data/WreckShip ThrusterCore P and N).
		Tails = { { x = 18.2, y = 3.8, z = 2.8 }, { x = 18.2, y = 3.8, z = -2.8 } },
		FailingTail = 1, -- the index in Tails of the thruster that cuts out
		WingTipLocal = { x = 5.05, y = 2.6, z = 10.45 }, -- ship-local point of the door-side wing tip, where the branch is brushed
		BayLocal = { x = 5.5, y = 4.1, z = 4.2 }, -- ship-local point of the open bay the plate comes away from
		StageShown = 0, -- the repair stage the flying ship is built at when the wreck's own stage cannot be read
		Path = {
			Start = { x = 150, y = 70, z = 14 },
			ChaseEnd = { x = 96, y = 26, z = 7 },
			BrushEnd = { x = 50, y = 2.8, z = 1 }, -- just above the ground: the belly meets it a moment into the skid (TouchAt)
			FinalHeading = { x = -1, y = 0, z = 0 }, -- the way the ship lies at rest
		},
		Bank = { ChaseBank = -6, BrushBank = 16 }, -- degrees of roll: a slight bank in the chase, then toward the branch
		-- Camera rules (see Shared/CinematicMath). Fov is degrees.
		ChaseCamera = { Behind = 30, BehindEnd = 22, Above = 22, LookAhead = 40, LookBelow = 24, Side = 3, Fov = 64 },
		SideCamera = { Side = 26, SideDrift = 6, Up = 3, Lead = 6, LookAhead = 8, Fov = 56 },
		WideCamera = { Eye = { x = 4, y = 3, z = 31 }, FocusBlend = 0.5, Lift = 3, Dolly = 4, Fov = 62 },
		HoldCamera = { Behind = 9, Up = 2.2, FocusBlend = 0.55, FocusLift = 3, Drift = { x = -6, y = 1, z = -4 }, Fov = 50, SeatFrom = 0.55 },
		ShakeStuds = { Sputter = 0.35, Brush = 0.5, Skid = 0.6 }, -- Screen Shake on only; none under Reduced Motion
		-- The sputter: the failing thruster stutters on and off (Hz) for this long from this fraction of the chase, then stays out.
		Sputter = { At = 0.45, Seconds = 0.55, Hz = 14, Rate = 26 },
		-- The branch the wing brushes: a small blossom tree beside the path, spawned for the shot and destroyed with it.
		Branch = {
			At = 0.45, -- the contact, as a fraction of the brush shot
			TrunkSize = { x = 1.6, z = 1.6 }, -- footprint; the height runs from the ground to the branch
			TrunkOut = 9, -- studs beyond the wing tip, along the door side, the trunk stands
			BranchSize = 0.9, -- thickness
			BlossomCount = 9,
			BlossomSize = { 1.6, 3.2 }, -- the smallest and largest cube
			BlossomSpread = 3.4, -- studs around the branch tip
			TrunkColor = "6B4A33",
			BlossomColors = { "F7A8C4", "F9BBD1", "EE8DB0" },
			SnapDegrees = 22, -- the branch dips this far where it is struck
		},
		Petals = { Count = 26, Lifetime = 1.6, Speed = 12, Size = 0.9, Colors = { "F9BBD1", "F7A8C4" }, Gravity = -6, TrailRate = 40, TrailSeconds = 0.5 },
		WingSparks = { Count = 7 },
		BrushSoundDelay = 0.3, -- the engines' cut is left to hang this long (seconds of quiet) before the brush is heard
		-- The skid: the furrow, the lifted turf and the plate coming free.
		TouchAt = 0.1, -- the fraction of the skid at which the hull digs in (impact sound, furrow, dirt)
		Furrow = { Width = 6, Color = "5A3E28", Height = 0.12, FadeSeconds = 0.9 },
		Dirt = { Rate = 70, Lifetime = 1.1, Speed = 16, SizeFrom = 2, SizeTo = 5, Color = "7A5A3C", Spread = 55 },
		Turf = { Count = 16, Size = { 0.6, 1.6 }, Seconds = 1.1, Gravity = 55, Up = { 14, 26 }, Out = { 6, 16 }, Colors = { "5E8F3A", "6B4A30", "7A5A3C" } },
		Plate = {
			Size = { x = 5.2, y = 0.4, z = 3.6 },
			StripeSize = { x = 4.6, y = 0.06, z = 0.9 },
			DetachAt = 0.2, -- the fraction of the skid at which it comes free
			Seconds = 1.2, -- to cross to its pickup point
			Arc = 6, -- the height of its throw, studs
			Turns = { 1, 2 }, -- full turns on the way (it lands flat)
			LiftOff = 0.45, -- studs it rests above the ground, then settles
			FallbackLocal = { x = -12, y = 0, z = 16 }, -- from the wreck, when no Wreck Plate node can be found
			Material = "WreckPlate", -- the MaterialId of the collectible it lands on
			NodeFolder = "Materials", -- Workspace.World.<this>
			TutorialPoint = 1, -- when no node is found, data/Tutorial PlatePoints[this]
		},
		Impact = { Sound = "PartSnap", Speed = 0.5, Volume = 1.4 }, -- one short low thud when the hull digs in
		Sounds = { Sputter = "Miss", SputterSpeed = 1.6, Brush = "Fled", BrushSpeed = 1.2 }, -- keys of data/Sounds (existing ids only)
		Settle = { Dust = 24, Seconds = 3.2 }, -- dust at the ship's rest and where the plate lands (Prefs.ParticleCount scales it)
		Exhaust = { Rate = 70, Lifetime = 0.5, Speed = 26, SizeFrom = 3.2, SizeTo = 0.4, Color = "FFB347" },
		TrailSmoke = { Rate = 60, Lifetime = 2.6, SizeFrom = 3, SizeTo = 10, Color = "1B1815" },
		-- Captions (strings keys): the chase's emergency-landing line, then the premise through the hold; the premise stays up after the
		-- hold and fades (a plain label, no panel), so no text ever blocks.
		Captions = { chase = "CRASH_CAPTION_1", hold = "CRASH_CAPTION_2", holdShort = "CRASH_CAPTION_2_SHORT" }, -- holdShort: where the screen is no taller than Round19C.Objective.PhoneMaxHeightPx (2026-12-28: the second row was cut at 568x320)
		Caption = { Position = { x = 0.5, y = 0.82 }, Size = { x = 0.7, y = 0.1 }, TextSize = 36, GuiOrder = 57, TailSeconds = 2.4, FadeSeconds = 0.6 },
		-- Reduced Motion: one stable shot of the wreck that is already on the ground, no motion, no flash, then out.
		Reduced = { Seconds = 2.4, Fov = 58 },
		-- Input: the skip keys are sunk (CAS) for the run and for this long after it, so the press that skipped can never start a catch.
		SkipGuardSeconds = 0.6,
		SkipPriority = 3000,
		GroundRayUp = 60,
		GroundRayDown = 160,
		MoopSpecies = "Mossbop", -- data/Species id of Moop
		MoopSearchStuds = 70, -- the nearest live Moop within this of the wreck
		MaxExtraSeconds = 2, -- the loop gives up this long after the timeline's end (it never runs on)
	},

	-- Round 19C (Flags.Round19C, owner's direction): the modelled ship (data/WreckShip.Round19C) and the plate, effects, Moop shot and first-encounter
	-- framing below. With the flag off none of this is read. Needs Round19B (the staged sequence it extends).
	Round19C = {
		-- The interrupted-arrival guard: finish at once (as a skip) when the character is gone this long, frames stall this long, or the run outlasts MaxSeconds.
		Watchdog = { NoCharacterSeconds = 1.5, StallSeconds = 10, MaxSeconds = 90 }, -- 3 s of stall ended the arrival during ordinary world-building hitches at join (seen in Studio, 19C); a paused window is far longer
		-- The hull plate (WreckShip's HullPlate group) comes off the open bay and is thrown to the real Wreck Plate pickup.
		Handover = { MinOffDegrees = 25, MaxWreckDegrees = 70, OffAxisDegrees = 35, Behind = 13, Above = 5.5, LookAhead = 6, MinSeparationDegrees = 20, StepDegrees = 10, MaxDegrees = 80 }, -- the player's first view: Moop at least MinOff degrees off the view axis, the wreck within MaxWreck; else a camera behind the avatar on an axis with Moop OffAxis to one side
		SkidSeconds = 2.6, -- the skid is longer than 19B's 1.8 s so the plate's flight (1.0 s) and landing both fit inside it
		PlateShot = { Back = 0.9, MinBack = 15, MaxBack = 23, Up = 0.28, Fov = 62, EaseSeconds = 0.3 }, -- the plate's throw seen close: eye about Back x the bay-to-pickup span (clamped) out to the side, Up x that high; both ends in frame (CrashArrival)
		Plate = {
			DetachAt = 0.08, -- the fraction of the skid at which it tears free
			Seconds = 1.0, -- the throw's length; it is exactly on the pickup at the end
			Gravity = 40, -- studs a second squared of the throw (the model's own; the world's is not used)
			Turns = { 1.5, 2.5 }, -- full turns unwound on the way (it lands flat)
			Rest = 0.12, -- studs of its centre above the ground at rest (half its thickness)
			Bounce = { Seconds = 0.7, Height = 0.9 }, -- the hops after the first touch
			Trail = { Every = 0.05, Count = 3, SizeTo = 2.2, Seconds = 0.5 }, -- a dust and spark trail behind the plate while it is airborne
			LandDust = 18,
			Sound = "PartSnap",
		},
		-- Engine failure: the failing engine (WreckShip EngineL) flickers, its glow dies, then a smoke trail replaces the flame.
		Engine = {
			FlickerHz = 17,
			GlowFloor = 0.12, -- the glow it dies to (0 out .. 1 full)
			DieSeconds = 0.8,
			TrailRate = 16, -- grey smoke after the failure (a thin rising trail, not a wall: take 3 showed a black blob over the plate's landing)
			LingerRate = 10, -- the grey smoke column that stands from the engines after the stop
			Smoke = { Color = "8D8D95", SizeFrom = 1.2, SizeTo = 4.5, Transparency = 0.6, LingerFrom = 1.2, LingerTo = 5, LingerTransparency = 0.65 }, -- the smoke's look under Round 19C
			LingerSeconds = 5.5,
			BackfireCount = 8,
		},
		-- Dirt: furrow blocks pushed up along the skid path, clods that settle.
		Dirt = {
			Blocks = 24, -- pooled; recycled along the path
			BlockSize = { x = 1.4, y = 0.7, z = 1.8 },
			Lift = { 0.5, 1.1 }, -- how high a block is pushed (studs)
			Spread = 3.1, -- studs either side of the track
			Colors = { "6B452C", "7A5238", "5E8F3A" },
			Settle = 0.9, -- seconds a block takes to sink back to a low mound
			MoundHeight = 0.28,
			Clods = { Count = 12, Size = { 0.4, 1.0 }, Up = { 8, 17 }, Out = { 3, 11 }, Seconds = 1.15, Gravity = 48 },
		},
		-- Sparks where the belly and wing meet the ground; dust that expands and fades.
		Contact = { Sparks = 16, SparkRate = 50, SparkSeconds = 1.4, NoseLocal = { x = -19.5, y = 2.4, z = 0 } }, -- sparks from the nose scraping the ground while it slides
		DustCloud = { Count = 30, SizeFrom = 3, SizeTo = 17, Seconds = 2.2, Rings = 2 },
		-- Environmental reactions: ground cover near the track shakes, petals blow, small things scatter.
		Reactions = {
			Radius = 26, -- studs from the skid path
			Shake = { Degrees = 9, Seconds = 0.7, MaxParts = 40 },
			Leaves = { Count = 16, Size = { 0.5, 1.2 }, Height = { 7, 15 }, Seconds = 1.7, Colors = { "5E8F3A", "6FCB3F", "4E9E3C" } },
			SoilRing = { Count = 12, Radius = 6, Size = { x = 1.5, y = 0.8, z = 1.5 }, Lift = 0.7, Seconds = 0.5, Colors = { "6B452C", "7A5238", "5A3E28" } },
			Snap = { Seconds = 1.1, Length = 4, Thickness = 0.7, Color = "6B4A33" },
			Birds = { Count = 6, Seconds = 1.8, Up = 22, Out = 16, Size = 0.5, Color = "2C2C34" },
			Fireflies = { Count = 8, Seconds = 2.4, Color = "FFE38A", Size = 0.35 },
		},
		-- The Moop shot: the hold frames Moop big, it peeks, steps out, then the camera eases to the player's.
		Moop = {
			FrameFraction = 0.3, -- of the frame's height; the eye stands on the player's side of Moop and the avatar is hidden for the shot
			MinHeight = 1.0, -- the least height the measured model may count as
			Height = 3.2, -- studs tall (the Mossbop's rendered height, for the camera's distance)
			Up = 1.6, -- studs above its feet the eye stands
			FocusLift = 1.3,
			Side = 0,
			Facing = { Radius = 8, YawOffsetDegrees = 0 }, -- the renderer turns the real Moop to face the camera for the shot (WildRenderer.SetFacing)
			Peek = { At = 0.05, Seconds = 0.35, Hide = 1.6 }, -- the stand-in slides from behind the clover; a real Moop is left to move itself
			StepOut = { At = 0.4, Seconds = 0.45, Studs = 1.6 },
			StandIn = { Color = "7DBB5A", Belly = "CFE8A8", Eye = "1E2A22", Size = { x = 2.6, y = 2.4, z = 2.4 } },
			ClearStuds = 9, -- the real/stand-in Moop is drawn this far from the wreck at least (clover patch)
			LookSeconds = 0.5, -- the camera arrives this long before the peek
		},
		-- The first encounter's framing (pure maths in Shared/CinematicMath.EncounterSolve; tests/EncounterLayout.spec.luau).
		Encounter = {
			Fov = 72,
			Aboves = { 5.5, 8, 13, 18 },
			LookAhead = 30,
			LookUp = 0.5,
			FacingBlend = 0.55, -- the avatar faces this far from Moop toward the wreck
			Yaws = { 0, -10, 10, -20, 20, -30, 30, -40, 40, -50, 50, -60, 60, -70, 70, -80, 80, -90, 90, -100, 100, -110, 110, -120, 120, -130, 130 },
			Behinds = { 14, 18, 10, 24, 32, 8 },
			Sides = { 0, -3, 3, -6, 6 },
			Sizes = { Avatar = { x = 2.2, y = 5.4, z = 1.6 }, Moop = { x = 2.8, y = 3.2, z = 2.8 }, Wreck = { x = 37, y = 10, z = 10 }, Plate = { x = 3.6, y = 0.4, z = 4.4 } },
			PromptLift = 0.8,
			Prompt = { w = 0.12, h = 0.06 }, -- the prompt chip over Moop, in screen fractions (width, height of its box)
			WideAspect = 1.5,
			ObjectiveWide = { u0 = 0.66, v0 = 0.03, u1 = 0.98, v1 = 0.2 }, -- the top-right objective plate
			ObjectiveNarrow = { u0 = 0.55, v0 = 0.03, u1 = 0.98, v1 = 0.3 },
			Safe = { u0 = 0.03, v0 = 0.05, u1 = 0.97, v1 = 0.95 },
			OverlapMargin = 0.0,
			NoOverlap = { { "avatar", "moop" }, { "avatar", "plate" }, { "avatar", "prompt" }, { "moop", "plate" }, { "moop", "wreck" }, { "plate", "wreck" }, { "prompt", "plate" }, { "prompt", "wreck" }, { "prompt", "objective" }, { "objective", "avatar" }, { "objective", "moop" }, { "objective", "plate" }, { "objective", "wreck" } },
			MoopMinU = 0.12,
			MoopMaxU = 0.46,
			MoopTargetU = 0.3,
			WreckMinU = 0.55,
			-- The two screens the spec checks and the nominal world points the layout is designed on (World 1 under Round19C: data/CrashSite.Round19C's spawn and Moop
			-- point, the camp's ship pad, and where the first Wreck Plate node should stand: beyond Moop, left of the wreck's nose). The run uses the real positions.
			Screens = { { name = "16:9", aspect = 1.7778 }, { name = "568x320", aspect = 1.775 } },
			Nominal = {
				avatar = { x = -8, y = 0, z = 18 },
				moop = { x = -13.5, y = 0, z = 5 },
				wreck = { x = 0, y = 0, z = -20 },
				plate = { x = 22, y = 0, z = -8 },
			},
		},
		-- Line of sight for every scripted camera pose (CinematicMath.ClearView; rays and a near-clearance test in World/CrashArrival).
		View = {
			Yaws = { 0, 15, -15, 30, -30, 50, -50, 75, -75, 110, -110, 150, -150, 180 },
			Scales = { 1, 0.75, 1.3 },
			Heights = { 0, 2.5, 5, 9 },
			NearClear = 3, -- studs: nothing opaque within this of the eye
			HitSlack = 2.5, -- a ray that ends this close to its target is not blocked (it reached the subject)
			Tiny = 1.6, -- parts smaller than this (size magnitude) never block
			ShipTargets = { { 0, 4, 0 }, { -18, 3, 0 } }, -- ship-local points a ship shot must see: the middle and the nose
			MoopHead = 3, -- studs above Moop's feet the head ray aims at
			Corridor = { Pad = 0.9, MoopPad = 2.5, Fan = 8, FanPad = 1.4, KeepRadius = 1.2 }, -- the eye-to-target line, grown by Pad, hides every part it crosses in the scene index (CrashArrival.fadeOccluders)
			IndexPad = 0.6, -- the same test as a sight line: a box this close to the line blocks it
			EyePad = 1.2, EyeBelowSlack = 0.8, -- the lens keeps this far from any part (ground that is under it by more than the slack does not count)
			IndexRadius = 150, IndexChunk = 2500, IndexRefreshSeconds = 3, -- the one-time index: parts within this of the wreck, this many per frame
		},
		Caption = { Position = { x = 0.3, y = 0.9 }, Size = { x = 0.56, y = 0.08 } }, -- lower-left third, clear of the Skip button and the hull
		-- The chase shot, pulled back to a rear three-quarter view so the ship is about 40% of the frame's height and both engines read.
		ChaseCamera = { Behind = 24, BehindEnd = 19, Above = 8, LookAhead = 14, LookBelow = 2, Side = 5, Fov = 60 },
		SeatFrom = 0.68,
		HoldSeconds = 7.0, -- plate beat 0.9 s + Moop about 3.9 s with its face to the camera, then the 2.2 s hand-over arc (the 5 s hold gave Moop 2.4 s)
		PlateBeat = 0.9, -- the hold opens on the plate's resting place this long (the plate has landed) before the camera moves to Moop
		Handback = { Lift = 5, AvoidRadius = 8, UnhideAt = 0.5, BlendSeconds = 0.45 }, -- the arc to the player's view never passes within AvoidRadius of the avatar; a short blend into the follow camera
		Objective = { Watched = "FG_APPROACH_LINE_C", Skipped = "ONB_PREMISE_1", PremiseHoldSeconds = 6, PremiseShortKey = "ONB_PREMISE_1_SHORT", CompactTouchMaxHeightPx = 360, PhoneMaxHeightPx = 430, MaxRows = 2 }, -- string keys: CrashArrival.ObjectiveLineKey() picks one
		CoverColor = "2A2F55", -- the opaque cover before the first shot is the loader's own night colour, never white -- the hold shot is longer than 19B's 1.7 s: Moop peeks, steps out, then the camera eases to the player's
		CaptionClearAt = 0.3, -- the premise caption leaves this far into the hold: the Moop beat has no text
		Spacing = 3.2, -- studs the ship travels between furrow blocks
		Reduced = { Seconds = 2.2, Fade = 0.35 }, -- a calm still of the finished scene (wreck, plate, Moop), one short fade; then a static cut to the locked Moop face view, the same Seconds
		Wait = { LookSeconds = 0.4 },
	},

	-- Input that skips (fresh presses; the Skip button is the visible one). Names of Enum.KeyCode.
	SkipKeys = { "E", "Space", "Return", "ButtonA", "ButtonB" },
	FlashGuiOrder = 60, -- over the Arrival title (55) and the launch fade (50)
	-- The camp's yellow spawn pad (Meadow's CampSpawn) is hidden on the client behind the flag: it has no use for a player, and
	-- an unexplained yellow square under the avatar is O01.
	HideSpawnPad = true,
	SpawnPadName = "CampSpawn",
	SpawnPadWaitSeconds = 20,
}

return CrashArrival
