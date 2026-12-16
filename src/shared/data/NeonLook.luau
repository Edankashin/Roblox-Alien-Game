--!strict
-- ReplicatedStorage.Shared.data.NeonLook: how far a glowing block's colour is deepened before it is built (Shared/NeonTone). The engine
-- brightens Neon, so a pale colour (a lamp, a crystal) burns out to white or plain yellow; the boards show amber, pink and cyan. Chosen
-- in Studio beside the boards on 2026-12-16.

return {
	GreyBelow = 0.06, -- under this saturation a colour counts as white: it is only dimmed
	GreyValue = 0.75,
	SaturationScale = 1.2,
	SaturationAdd = 0.08,
	Value = 0.78,
	-- A warm light drifts to yellow as its green clips, so its hue starts nearer orange.
	WarmFrom = 0.08,
	WarmTo = 0.17,
	WarmShift = -0.02,
}
