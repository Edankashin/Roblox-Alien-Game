--!strict
-- The Power Node shortcuts of Neon Nexus (decision B67). Which shortcuts exist, where their node and their prop stand, and what each
-- one is, come from the generated world (data/WorldGen<id> Shortcuts: CoolantBridge, FarmLift, SkyBridge, SpireLift); this table holds
-- the rules and the numbers.
--
-- B67, followed exactly: each PowerNode a player switches on opens its shortcut for THAT player for the rest of the session (so it is
-- session state on the server, not a saved field: it is gone when the player leaves), and during a Power Surge (the world's special
-- weather, data/Worlds[3].weather.special) every shortcut is lit for everyone. B67 names no price and no requirement, so switching a
-- node on is free: nothing here touches Scrap, and there is no cost field.
-- B67 leaves these numbers open, so they are PROVISIONAL (marked below) until Ethan has tried them in Play.

local Shortcuts = {
	SurgeOpensAll = true, -- B67: during a Power Surge every shortcut is open for everyone
	-- the node's interaction reach, flat studs from its centre (the contextual action button offers Power up inside it); PROVISIONAL
	NodeRadiusStuds = 6,
	-- the server accepts a request this much further out than the client offers it, for lag; PROVISIONAL
	NodeSlackStuds = 3,
	PowerUpSeconds = 1.2, -- the client's power-up tween: the ghost firms into the solid prop; PROVISIONAL
	PulseColor = "FFC93C", -- the node's pulse ring when it is switched on
	PulseRadiusStuds = 7,
	PulseThicknessStuds = 0.3,
	-- a lift (data/WorldGen<id> Shortcuts kind "lift") shuttles between its foot and `toY` studs up; PROVISIONAL
	LiftSpeedStudsPerSecond = 6,
	LiftDwellSeconds = 4, -- it waits this long at each end so a rider can step on or off
	-- the ids this table answers to, for the strings (SHORTCUT_<id>) and the headless specs
	Ids = { "CoolantBridge", "FarmLift", "SkyBridge", "SpireLift" },
}

return Shortcuts
