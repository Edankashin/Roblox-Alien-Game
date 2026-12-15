--!strict
-- The ship-completion celebration's numbers (behind data/Flags.ShipCelebration). Presentation only: it grants nothing.
-- Shared/ShipCelebrationMath reads Timeline; UI/ShipCelebration reads the rest. Colours are Theme.Colors keys.
return {
	Timeline = { -- seconds from the start of the presentation (the spec's 0-0.6 settle, 0.6-1.5 cheer, 1.5-2.8 headline, 2.8-4 next action)
		SettleEnd = 0.6,
		CheerEnd = 1.5,
		HeadlineEnd = 2.8,
		TotalSeconds = 3.8,
	},
	ReducedSeconds = 3, -- Reduced Motion: a banner with a gentle pulse, this long
	PulseSeconds = 0.9, -- one gentle pulse of the headline (a slow scale up and back)
	PulseScale = 1.04,
	FadeSeconds = 0.25,
	CheerCap = 4, -- most workers that cheer at once (the Celebrate hook)
	CheerRadius = 45, -- studs from the ship a worker counts as nearby (world 1's stations stand 34 to 42 studs out: at 40 the fourth worker stood still, 2026-12-15)
	QueueWaitSeconds = 20, -- a celebration blocked by a reveal or capture waits this long, then falls back to a toast
	QueuePollSeconds = 0.5,
	ReceiptRatePerSecond = 2, -- ShipCelebrated and ShipNotice calls per player per second (Decision B76)
	SoundEnabled = true, -- plays Sounds.ModuleComplete (existing asset)
	DisplayOrder = 44, -- under the notification card (45) and toasts' banners (40 is below): never above a modal
	HeadlineY = 0.60, -- below the goal plate and the toast stack on every screen (at 0.28 it sat on both on a 667x375 phone; Studio, 2026-12-07)
	NextY = 0.71, -- above the thumbstick and jump button
	HeadlineSize = 54,
	NextSize = 26,
	HeadlineWidth = 0.8,
	NextWidth = 0.6,
	HeadlineColor = "Featured",
	NextColor = "White",
	BurstColor = "Featured",
}
