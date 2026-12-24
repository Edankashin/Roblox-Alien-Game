--!strict
-- ReplicatedStorage.Shared.data.CrewWork: the numbers of the crew's first-work sequence and the Scrap pops (Round 16, Flags.FieldHud).
-- Presentation only. Read by Shared/CrewWorkMath (headless-tested) and World/CampRenderer. The pop shows a REAL amount: the Scrap the
-- server's income tick paid (ScrapChanged's third argument), never an invented one.

export type Intro = {
	CheerSeconds: number, -- the hop when an alien is assigned (state Celebrate), at the arrival point
	WalkSeconds: number, -- then it walks to its slot (state Move)
	NodSeconds: number, -- then a nod at the workstation (state Inspect) before it settles into Work
	ArrivalStuds: number, -- the arrival point: this far from the slot, back along the row away from the station
}
export type Pop = {
	FirstSeconds: number, -- the very first production event pops at once, whatever the gap below
	EverySeconds: number, -- after that at most one pop this often; the Scrap paid in between is added up into it
	MaxDistance: number, -- studs from the camera past which no pop is drawn (the sum still counts)
	RiseStuds: number, -- how far the "+N" rises
	Seconds: number, -- how long it lasts
	LiftStuds: number, -- where it starts above the worker's head
	WidthStuds: number, -- the billboard's size in the world
	HeightStuds: number,
}

local intro: Intro = {
	CheerSeconds = 1.6, -- matches the Celebrate pass (data/AlienStates), so Move can take over after it
	WalkSeconds = 1.6,
	NodSeconds = 1.8, -- matches the Inspect pass (data/AlienStates)
	ArrivalStuds = 7,
}

local pop: Pop = {
	FirstSeconds = 0,
	EverySeconds = 9,
	MaxDistance = 90,
	RiseStuds = 3,
	Seconds = 1.6,
	LiftStuds = 1,
	WidthStuds = 5,
	HeightStuds = 2,
}

return { Intro = intro, Pop = pop, ProducerTag = "Crew" }
