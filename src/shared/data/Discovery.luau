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
