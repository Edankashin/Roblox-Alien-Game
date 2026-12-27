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
	WaitForCharacterSeconds = 10,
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
		Captions = { chase = "CRASH_CAPTION_1", hold = "CRASH_CAPTION_2" },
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
