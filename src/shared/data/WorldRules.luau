--!strict
-- The generic world rule (Services/WorldRules): keyed by Worlds[id].rule. A rule says which weather condition powers it, which special
-- area (data/Traversal<N> SpecialAreas id) it boosts, and by how much. World 3 is PowerSurge; worlds 4 to 7 add a row.
-- Luck multiplies the tier odds of a spawn that lands in the area (on top of a rare spot there); density multiplies how many wild aliens
-- the Spawner keeps around a player standing in it, which is "spawns faster": the top-up refills sooner. PROVISIONAL until played.
export type RuleDef = {
	condition: string, -- the weather/clock condition that switches it on
	areaId: string?, -- the special area it boosts; nil = the whole world
	areaLuck: number, -- luck multiplier inside the area while the condition holds
	areaDensity: number, -- spawn density multiplier inside the area while it holds
	nightDensity: number, -- world-wide density multiplier at night: "night is busy" (a fixed-clock world is always night)
	nightLuck: number, -- world-wide luck multiplier at night
}
local Rules: { [string]: RuleDef } = {
	-- 2.0x luck is on top of the Server Farm spot's 2.5x (5x, under Config.LuckCap 8); 2.0x density doubles the aliens kept near a
	-- player in the core room; the world is always night, so the 1.25x busy-night density is always on (9 -> 11 wild near a player).
	PowerSurge = { condition = "PowerSurge", areaId = "ServerFarmCore", areaLuck = 2.0, areaDensity = 2.0, nightDensity = 1.25, nightLuck = 1.0 },
}
return { Rules = Rules }
