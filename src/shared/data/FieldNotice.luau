--!strict
-- ReplicatedStorage.Shared.data.FieldNotice: the numbers of the Field HUD notice strip and the HUD-aware world-label pass
-- (Round 14, behind data/Flags.FieldHud). Sizes are fractions of the screen. Read by UI/FieldNotice and World/LabelGate.
return {
	PollSeconds = 0.2, -- the one loop that reads FieldState.ReadNotice (about five times a second)
	LabelPassSeconds = 0.1, -- the one loop that tests every world label against the reserved HUD rectangles
	LabelMaxHeight = 0.16, -- a world label drawn taller than this share of the screen height is hidden (the camera is on top of it)
	LabelPassMaxFov = 120, -- a camera field of view outside 1..this is ignored (no label is gated)
	HeldToastMaxAgeSeconds = 20, -- a toast held behind an open panel is dropped when it is older than this once the panel closes
	HeldToastCap = 3, -- toasts held behind an open panel at most; the newest are kept
	DisplayOrder = 38, -- under the toasts and banners (40), over the HUD
	Top = 0.17, -- the strip's top edge at the least, under the objective card
	Gap = 0.012, -- between the objective plate's bottom and the strip (seen in Studio: a fixed top covered the quest line, which is taller on a phone)
	MaxTop = 0.5, -- an objective plate reaching lower than this is not followed
	FollowMinShare = 0.004, -- the toast stack re-places itself when the objective card's bottom moved more than this share of the screen
	Height = 0.09, -- 29 px at 568x320 (0.06 was 19 px: under the 14 px text floor plus its outline)
	Width = 0.42, -- the toasts' width, so the strip and the stack share one column
	TextSize = 22,
	StripAlpha = 0, -- background transparency of the strip: solid, the house style has no see-through panels
	FadeSeconds = 0.15,
	Banners = { -- ids routed to the inbox with the flag on (init.client notify), the others keep their own banner
		warden = true,
		sighting = true,
		serverluck = true,
		announce = true,
		peddler = true,
	},
}
