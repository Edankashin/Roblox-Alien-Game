--!strict
-- The row shapes of a world's rooftop traversal (data/Traversal<N>, generated from tools/blocky/worlds/world<N>.json by
-- tools/blocky/traversal_gen.py). Kept apart from data/Traversal so the generated file and the rules file do not require each other.
-- Heights are studs above the floor top (the camp ground is 0); the server adds Meadow.GetFloorTop.
export type Area = { id: string, x: number, z: number, r: number, y: number }
export type Vent = { id: string, x: number, z: number, y: number, tx: number, tz: number, ty: number, apex: number }
export type Zip = { id: string, ax: number, az: number, ay: number, bx: number, bz: number, by: number }
export type Pad = { id: string, x: number, z: number, y: number }
export type Arcade = {
	Id: string,
	Grate: { x: number, z: number, r: number },
	Stages: { Vent }, -- three vents, in order: the obby
	Room: { x: number, z: number, y: number, w: number, d: number, h: number },
	Exit: { x: number, z: number, y: number },
	FallBelow: number, -- under this height inside the arcade shaft a faller goes back to the first duct
}
export type TraversalWorld = {
	World: number,
	SpecialAreas: { Area },
	Vents: { Vent },
	Zips: { Zip },
	Arcade: Arcade,
	RespawnPads: { Pad },
	KillBelow: number,
}
return {}
