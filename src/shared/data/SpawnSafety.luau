--!strict
-- ReplicatedStorage.Shared.data.SpawnSafety: the numbers of the Round 19C (Flags.Round19C) tutorial-trainee ground check and the
-- same-species spacing diagnostics. The logic is Shared/HabitatMath (ClearTraineeSpotGrounded, WalkLineClear, SpacingViolations); the ground
-- probe itself is Services/Tutorial (a raycast down on the server). Every number here, never in code.
return {
	Trainee = {
		ProbeHeight = 60, -- studs above the wreck ground the downward ray starts
		ProbeDepth = 160, -- studs the ray reaches down
		GroundTolerance = 0.9, -- the ray's hit must be within this of the Meadow surface height there (a higher hit is a prop, a lower one a pit)
		MinNormalY = 0.92, -- a near-flat surface (the normal's Y, 1 = flat)
		FootprintHalfStuds = 2.5, -- the centre and four points this far out must all be on ground
		FootprintSpread = 0.6, -- ... at heights within this of each other
		MaxStepStuds = 3.5, -- the spot's height above or below the wreck ground, and between neighbouring walk samples (a cliff is taller)
		WalkSampleStuds = 3, -- spacing of the samples along the straight walk line from the wreck spawn
		RingStepStuds = 3, -- search outward from the first spot in rings this wide
		MaxReachStuds = 30, -- up to this far from the first spot
		Angles = 16, -- points per ring
	},
	Spacing = {
		RoamMargin = true, -- placement keeps minSameSpeciesStuds + 2 x roamHomeStuds between anchors, so two wanderers' visible bodies stay >= the rule
		DiagSeconds = 10, -- how often the Workspace.World.Wild spacing attributes are refreshed
	},
}
