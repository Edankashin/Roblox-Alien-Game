--!strict
-- ReplicatedStorage.Shared.data.FallFlow: the small animation of Round 19C's Stream Bend (client only, StarterPlayerScripts.Client.World.WorldFx).
-- The terrain's own waterfall sheet already drifts its water tile (data/BlockTiles FallDrift) and the plunge pool has its mist and spray
-- (data/WorldFx StreamBendSpray). On top of that the fall set (tools/blocky/worlds/pieces/w1_r19c.py) has three recipes whose parts move a little:
--   rill   pale streaks on the face of the sheet: each slides down `Travel` studs at `Speed` studs a second and wraps to the top, fading out and in
--   foam   the chunks at the plunge: a slow bob and sway, each part out of step with the next
--   glint  the cyan crystal on the first stepping stone: its neon parts pulse in transparency
-- The server tags a recipe's Model with `Tag` only in the Round 19C ground (Services/Meadow, behind Flags.Round19C). Parts are anchored and stand as
-- authored while Reduced Motion is on or the Model is farther than `Reach` studs from the camera. No Texture, no emitter, no new service.

local Recipes: { [string]: string } = {
	R19CFallRills = "rill",
	R19CFallFoam = "foam",
	R19CStepGlint = "glint",
}

return {
	Tag = "R19CFallFlow",
	Recipes = Recipes,
	Reach = 160, -- studs from the camera inside which the parts animate
	RefreshSeconds = 1, -- how often the near Models are re-picked
	Rill = {
		Speed = 8, -- studs a second down the sheet
		Travel = 21, -- the loop's length: from the highest rill's height down to the foam
		FadeFraction = 0.14, -- the share of the loop at each end over which a streak fades (in at the top, out at the foot)
		Transparency = 0.12, -- a streak's transparency between the fades
	},
	Foam = {
		BobStuds = 0.1,
		BobSeconds = 2.4,
		SwayStuds = 0.14,
		SwaySeconds = 3.3,
		PhaseStep = 1.7, -- radians between one part and the next
	},
	Glint = {
		PulseSeconds = 1.8,
		MinTransparency = 0,
		MaxTransparency = 0.55,
	},
}
