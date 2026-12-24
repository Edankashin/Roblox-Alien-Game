--!strict
-- ReplicatedStorage.Shared.data.Greet: the numbers behind the first Moop (Round 16, Flags.FieldHud) in one place. Presentation only:
-- nothing here decides an outcome. Read by Shared/GreetMath (decisions, headless-tested), World/WildRenderer (the notice and the idle),
-- World/Waypoint (the arrow hands over to the nameplate) and World/CampRenderer (the crew's first sequence and Scrap pops).

export type Notice = {
	NoticeStuds: number, -- the tutorial alien notices a player this near (flat distance)
	SettleStuds: number, -- and settles again once the player is this far (past NoticeStuds, so it does not flicker at the edge)
	ForgetSeconds: number, -- it greets the same player again only after they were out of range this long
	State: string, -- the presentation state it plays (data/AlienStates): a hop
	Recipe: string, -- the small puff (data/StateFx Recipes) played as it perks up
}
export type Idle = {
	RadiusStuds: number, -- inside this the personality idle runs; farther it costs nothing
	FirstSeconds: number, -- the first idle beat comes this long after the player gets in range
	EverySeconds: { number }, -- then one beat every this many seconds (min, max; picked from the alien's seed)
	States: { string }, -- the beats in turn (data/AlienStates): a hop, a look about, a little wiggle
	QuietAfterNoticeSeconds: number, -- no idle beat this soon after a notice hop
}
export type Markers = {
	PlateStuds: number, -- the tutorial alien's nameplate shows within this distance (the waypoint arrow carries the far view)
	PlateExitStuds: number, -- and hides again past this
	HandoffStuds: number, -- the waypoint billboard over it hides within this distance (the nameplate takes over)
	ReturnStuds: number, -- and comes back past this
	TargetTolerance: number, -- studs: a waypoint target this close to a wild part reserved for the player is that alien
}

local notice: Notice = {
	NoticeStuds = 22,
	SettleStuds = 27,
	ForgetSeconds = 6,
	State = "Celebrate",
	Recipe = "NoticePuff",
}

local idle: Idle = {
	RadiusStuds = 40,
	FirstSeconds = 1.2,
	EverySeconds = { 4.5, 7 },
	States = { "Celebrate", "Inspect", "Interact", "Inspect" },
	QuietAfterNoticeSeconds = 2.5,
}

local markers: Markers = {
	PlateStuds = 16,
	PlateExitStuds = 19,
	HandoffStuds = 16,
	ReturnStuds = 19,
	TargetTolerance = 6,
}

return { Notice = notice, Idle = idle, Markers = markers }
