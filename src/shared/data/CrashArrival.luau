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
