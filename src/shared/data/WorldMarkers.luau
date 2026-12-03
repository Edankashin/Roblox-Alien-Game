--!strict
-- ReplicatedStorage.Shared.data.WorldMarkers: how Services/Meadow draws the layout markers a generated world lists beside its ground
-- rows (data/WorldGen<id> Shortcuts and QuestSteps, written from tools/blocky/worlds/<id>.json). Static placeholders only, no mechanics:
-- a Power Node shortcut that is still closed is drawn as a see-through ghost of its prop (a PowerBridge, a LiftPad: the recipe in
-- data/WorldKit) so the preview shows where it will stand, never collidable; a quest step is a thin glowing pillar on its roof top.
local WorldMarkers = {
	-- shortcut ghosts: how see through (0 solid, 1 invisible) a closed shortcut's prop is drawn
	GhostTransparency = 0.7,
	-- a quest step's pillar: size in studs (x, y, z), glow colour, and how far it rises from the marked point
	QuestPillar = { size = { 0.6, 8, 0.6 }, color = "FFC93C" },
	QuestPillarTransparency = 0.25,
}

return WorldMarkers
