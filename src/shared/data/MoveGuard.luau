--!strict
-- Every number of server/MoveGuard (the movement sanity check). The server samples each character's root position; a move that
-- no legitimate speed explains is a "jump", and position-dependent actions (a catch start, a material pickup, a Peddler buy) are
-- refused for RefuseSeconds after one. Nothing is ever kicked: a flag is logged (warn plus the SuspectMove analytics event).
-- The speeds are DERIVED in MoveMath.MaxHorizontal from the same tables the game plays by, so a new mount or gear row is covered
-- without touching this file; only the values with no table of their own are here and marked PROVISIONAL until Ethan has played.
return {
	SampleSeconds = 0.25, -- how often each character is sampled
	-- Latency slack: the token bucket may hold this many seconds of top speed, so a stall followed by a burst of replicated
	-- movement (a 300 ms lag spike) never flags, while one 300 stud hop (7+ s of top speed) always does.
	SlackSeconds = 1.0, -- review R5 (was 0.6): the bucket holds a second at the global top speed (about 90 studs), so a phone stalling about 1.5 s at a real top speed of about 59 studs/s is not flagged; more slack lets repeated hops run for seconds
	FixedSlackStuds = 5, -- extra studs per sample: root jitter, a physics shove, a step onto a moving deck
	-- The fastest horizontal walk is Gear.BaseWalkSpeed x the best of (gear, a companion mount's tier speed x its traversal
	-- speedScale, a slot mount) x the best speed power-up; train riders add the hover train's cruise speed on top (the deck carries
	-- them while they run on it). MoveMath.MaxHorizontal multiplies these by SpeedHeadroom.
	SpeedHeadroom = 1.1, -- PROVISIONAL: 10% over the computed fastest legitimate speed
	GlideStudsPerSecond = 70, -- PROVISIONAL: the Glider Pack and Jet Boost have no flight code yet (Gear speedMultiplier 1.0); this is the horizontal top speed a glide may reach
	-- Vertical limits, studs per second. Up: the best jump power (Mounts.BaseJumpPower x the largest traversal jumpScale) as a launch
	-- speed, doubled for a bounce pad; down: Roblox terminal fall speed with the world's gravity, with margin.
	MaxRiseStudsPerSecond = 130, -- PROVISIONAL
	MaxFallStudsPerSecond = 320, -- sizes the vertical bucket only: drops are never judged (MoveMath.Step; Roblox falls have no terminal speed)
	-- After MoveGuard.Allow (respawn, a server teleport, a flight ending) nothing is flagged for this long (Allow takes its own seconds).
	RespawnAllowSeconds = 3,
	FlightGraceSeconds = 3, -- after a flight latch clears (Flight.IsInFlight turns false)
	RefuseSeconds = 6, -- position-dependent actions answer "Moving" for this long after a flagged jump (a big one, or a repeat; a small first one is SoftRefuseSeconds)
	SoftExcessStuds = 40, -- a flag that beat the bucket by less than this is a lag burst, not a teleport (MoveMath.RefuseSeconds)
	SoftRefuseSeconds = 2, -- the refusal after such a flag, unless another flag came within EscalateWindowSeconds before it
	EscalateWindowSeconds = 20,
	WarnEveryFlags = 5, -- the warn line logs the first flag and then every Nth, so a hopper does not flood the output
	SuspectEvent = "SuspectMove", -- Analytics event name (value: studs over the allowance; field kind): add to data/Analytics Events
}
