--!strict
-- data/MoopCurious: the Round 19C curious approach and grounded idle of Moop (Flags.Round19C; owner direction 2026-12-27). Cosmetic only and
-- client only: the server part never moves. WildBehavior reads the distances and the body numbers, RigAnimator the head, leaf and blink ones.
-- Every number here is a presentation number; nothing decides an outcome.
local MoopCurious = {
	-- the species that get it (a wild one that is not the catch encounter)
	species = { Mossbop = true } :: { [string]: boolean },
	notice = {
		radiusStuds = 22, -- the local player comes this close: it notices
		releaseStuds = 28, -- and it relaxes again past this (hysteresis, so it never flickers at the edge)
		minStuds = 7, -- closer than this the catch layer takes over: the reaction eases off (the catch range freeze is in data/Behavior)
		easeInSeconds = 0.45,
		easeOutSeconds = 0.9,
		cooldownSeconds = 12, -- before the hop and the double blink play again
	},
	body = {
		turnMaxDegrees = 55, -- the most it turns toward the player
		leanDegrees = 9, -- a lean toward the player (pitch about the feet)
		tiltDegrees = 8, -- a head tilt (roll)
		approachStuds = 0.5, -- the cosmetic step toward the player; always far below data/Behavior.MaxDriftStuds
		hopStuds = 0.28, -- the one small hop when it notices; the only moment its feet leave the ground
		hopSeconds = 0.42,
	},
	rig = {
		leafTiltDegrees = 14, -- leafL leans toward the player, leafR the other way (smaller)
		leafRatio = -0.55,
		squashShare = 0.06, -- a quick stretch up when it notices, about its feet
		blinkAt = { 0.25, 0.6 }, -- seconds after the notice: two blinks
		blinkSeconds = 0.14,
	},
	-- grounded idle: no floating bob; a wild Moop standing still keeps its feet on the ground (the rig squashes and stretches about the feet)
	groundedIdle = {
		enabled = true,
	},
}

return MoopCurious
