--!strict
-- Shared.data.Discovery: the numbers of the first-discovery console card (Round 18, owner feedback O07; client/UI/DiscoveryCard).
-- Layout values are fractions of the screen unless the comment says a fraction of the part they sit in. Species rows hold the 20%
-- of the card that is the creature's own (motif, accent, framing, motion); the other 80% is one template.

local Discovery = {}

Discovery.Layout = {
	TrayX = 0.5, -- centre of the tray
	TrayTop = 0.6,
	TrayBottom = 0.945,
	TrayWidth = 0.72,
	WellTop = 0.07, -- of the tray's height: the dark well the model stands in
	WellHeight = 0.34,
	StageLeft = 0.1, -- the model's view
	StageRight = 0.47,
	StageTop = 0.12,
	StageBottom = 0.69,
	PlateX = 0.65, -- centre of the name plate
	PlateY = 0.425,
	PlateWidth = 0.37,
	PlateHeight = 0.38,
	PlateTilt = -4, -- degrees
	StampY = 0.2, -- centre of the stamp, of the screen
	StampWidth = 0.34,
	StampHeight = 0.2,
	StampTilt = -3,
	StampTightScale = 0.8, -- on a screen shorter than TightHeightPx the stamp shrinks first
	TightHeightPx = 420,
	DimTransparency = 0.6, -- plum dim: 40 percent
	ToastWidth = 0.3,
	ToastHeight = 0.1,
	ToastY = 0.16,
}

-- Round 19A (Flags.Round19A with Round18): the cleaned first-discovery card. Fractions of the tray (x, y, w, h) unless it says screen.
-- The tray's dark well, its two amber lamps and bolts, the mint leaf capsules, the star badge and the rays are gone; the well's place
-- holds the real content: one line, two chips (the one-time catch reward and the ongoing rate) and the buttons.
Discovery.Layout19A = {
	Line = { 0.4, 0.235, 0.57, 0.14 }, -- right of the pedestal (it reaches 0.38 of the tray): centred on the tray, the pedestal stood on its first word at 568x320
	RewardChip = { 0.06, 0.405, 0.43, 0.13 }, -- cream, with the Scrap picture: the one-time catch payout
	RateChip = { 0.51, 0.405, 0.43, 0.13 }, -- mint: what the worker pays on, over and over
	ViewCrew = { 0.06, 0.61, 0.32, 0.28 }, -- the buttons end at 0.89 of the tray: above its lip (the face is 0.93 of the height)
	Primary = { 0.42, 0.61, 0.52, 0.28 },
	-- The pedestal under the alien (owner review of the first v2 card: a wide pill inside the tray read as an empty progress bar). A round
	-- disc: an ellipse 1.1 x the alien's on-screen width (it is about 0.22 of the screen wide, so 0.245), 0.22 as tall as wide, a cream top with
	-- a gold rim, a darker side band, a soft glow behind. It sits at the alien's feet, BEHIND the model (z 4 under the stage's 5), and is moved
	-- up, never squashed, so its side ends above the line of text under it (BaseMaxBottom).
	BaseX = 0.285, -- centre x, of the screen (the model's view is StageLeft..StageRight)
	BaseY = 0.655, -- the feet's line (the top face's centre), of the screen
	BaseWidth = 0.245,
	BaseHeightOfWidth = 0.22,
	BaseSideDrop = 0.3, -- the side band, of the top face's height
	BaseMaxBottom = 0.69, -- the side's lowest edge: the tray's work line starts about here
	BaseRimPx = 3, -- the gold rim (px at the reference height)
	GlowGrow = 1.35, -- the soft glow's size over the disc's
	GlowTransparency = 0.72,
	TrayFaceShare = 0.93, -- ConsoleKit-style: the tray's face is this much of its height, the rest is the lip
	Cue = { FillTransparency = 0.6, TagStuds = { 11, 2.4 }, TagLiftStuds = 5, WaypointLiftStuds = 3 }, -- the worker cue: highlight fill, console tag size (studs), tag and waypoint lift above the pivot
	HighlightSeconds = 6, -- how long "See <name> at work" keeps the worker lit in the camp
	FindSeconds = 3, -- how long it waits for that worker to be drawn
	PerMinuteDecimals = 10, -- the rate shows one decimal under this many Scrap a minute, whole numbers from it
}

Discovery.Timing = {
	InputGuardSeconds = 0.35, -- a key held from the catch cannot dismiss the card
	RiseSeconds = 0.4,
	PopSeconds = 0.35,
	CloseSeconds = 0.18,
	ToastSeconds = 1.5,
	ToastInSeconds = 0.2,
	ToastOutSeconds = 0.25,
	OrbitRadiansPerSecond = 0.5,
	PeekSeconds = 0.5,
	PeekDrop = 0.45, -- of the stage's height: where the model starts below the tray edge
	LeafDelaySeconds = 0.35,
	SweepSeconds = 1.0,
	SweepFromDegrees = -40,
	SweepToDegrees = 18,
	ScanSegments = 12,
	ScanLightSeconds = 0.5,
	ScanHoldSeconds = 0.5,
	ScanFadeSeconds = 0.6,
	StillSeconds = 0.8, -- Bob: one beat of stillness
	BlinkSquash = 0.06,
	BlinkSeconds = 0.09,
	HaloInSeconds = 0.4,
	HaloHoldSeconds = 0.9,
	HaloOutSeconds = 0.7,
}

Discovery.Camera = {
	FarFactor = 1, -- 1 = the distance that frames the model's box (client/UI/SpeciesThumb)
}

-- Tiers whose pill takes the plum-violet ground instead of the tier colour (Common is grey, Secret near black: neither reads on cream).
Discovery.PlumPillTiers = { Common = true, Secret = true }

-- motion: "Orbit" (default), "Peek" (Moop), "Scan" (Otis), "Still" (Bob).
-- framing: distance = camera distance factor, yaw = degrees about the model, height = where the camera aims, of the box's height from its centre.
Discovery.Default = { motif = "None", motion = "Orbit", framing = { distance = 1, yaw = 0, height = 0 } }

Discovery.Species = {
	Mossbop = { motif = "Leaves", motion = "Peek", framing = { distance = 0.92, yaw = 0, height = 0.05 } }, -- Moop
	Otis = { motif = "ScanRing", motion = "Scan", framing = { distance = 1.0, yaw = 0, height = 0 } },
	Bob = { motif = "Halo", motion = "Still", framing = { distance = 0.95, yaw = 10, height = 0 } }, -- Bob has no roster row yet; the entry waits for it
}

return Discovery
