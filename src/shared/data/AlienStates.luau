--!strict
-- ReplicatedStorage.Shared.data.AlienStates: the per-alien presentation states (behind data/Flags.AlienStates, off). Master prompt
-- section 4 in the form this codebase supports: there are no bones, Motor6Ds or Animator tracks on an alien; every pose is a
-- procedural function of os.clock() (World.RigAnimator, Shared/RigMath, data/Rigs). A state adds a small root-motion overlay on top of
-- the rig's own clips, chosen by the alien's locomotion family, so the creatures do not all share one bob. Presentation only: no state
-- decides an outcome, grants Scrap or touches a save. The decisions are Shared/AlienStateMath (headless-tested).
-- Capture's seconds here is only the squash/stretch beat; data/Spectacle owns the catch timing (the spiral) and nothing here changes it.
-- Overlay numbers: dy is studs of lift per stud of the alien's height; squash is the share the height gains (and the width loses by
-- half); pitch, roll and yaw are degrees; cycles is how many whole waves one pass of the state holds (an integer, so the overlay is
-- zero at both ends of a pass and a state change never pops).

export type Marker = { name: string, at: number } -- `at`: a fraction (0..1) of one cycle
export type StateRow = {
	priority: number, -- higher interrupts lower
	loop: boolean, -- true: repeats until another state is asked for; false: runs once
	seconds: number, -- one cycle (a loop) or the whole pass (a one-shot)
	returns: string, -- the state a one-shot goes back to; "Previous" is the loop it interrupted
	bounce: boolean, -- true: dy follows |sin| (hops that land); false: a signed wave
	markers: { Marker },
}
export type Overlay = { dy: number, squash: number, pitch: number, roll: number, yaw: number, cycles: number }

local ZERO: Overlay = { dy = 0, squash = 0, pitch = 0, roll = 0, yaw = 0, cycles = 1 }

local states: { [string]: StateRow } = {
	Idle = { priority = 0, loop = true, seconds = 4, returns = "Idle", bounce = false, markers = {} },
	Rest = { priority = 1, loop = true, seconds = 4, returns = "Idle", bounce = false, markers = {} },
	Move = {
		priority = 1, loop = true, seconds = 1, returns = "Idle", bounce = true,
		markers = { { name = "Footstep", at = 0 }, { name = "Footstep", at = 0.5 } },
	},
	Work = {
		priority = 2, loop = true, seconds = 1.6, returns = "Idle", bounce = false,
		markers = { { name = "WorkContact", at = 0.5 } },
	},
	Interact = {
		priority = 3, loop = false, seconds = 1.2, returns = "Previous", bounce = false,
		markers = { { name = "Signature", at = 0.5 } },
	},
	Inspect = {
		priority = 3, loop = false, seconds = 1.8, returns = "Previous", bounce = false,
		markers = { { name = "Signature", at = 0.5 } },
	},
	Celebrate = {
		priority = 4, loop = false, seconds = 1.6, returns = "Previous", bounce = true,
		markers = { { name = "Signature", at = 0.25 } },
	},
	Capture = {
		priority = 5, loop = false, seconds = 0.6, returns = "Idle", bounce = false,
		markers = { { name = "CapturePeak", at = 0.4 }, { name = "CaptureEnd", at = 1 } },
	},
}

local families: { string } = { "quadruped", "biped", "hopper", "crawler", "flyer", "swimmer", "multilegged", "serpentine", "anomaly" }

local overlay: { [string]: { [string]: Overlay } } = {
	quadruped = {
		Idle = ZERO,
		Move = { dy = 0.03, squash = 0.02, pitch = 3, roll = 2, yaw = 0, cycles = 2 },
		Work = { dy = 0.012, squash = 0.025, pitch = 8, roll = 0, yaw = 0, cycles = 2 },
		Interact = { dy = 0.02, squash = 0.03, pitch = -6, roll = 0, yaw = 6, cycles = 1 },
		Inspect = { dy = 0.0, squash = 0.01, pitch = -10, roll = 0, yaw = 8, cycles = 1 },
		Capture = { dy = 0.06, squash = 0.18, pitch = -10, roll = 0, yaw = 0, cycles = 1 },
		Celebrate = { dy = 0.22, squash = 0.06, pitch = 0, roll = 6, yaw = 0, cycles = 2 },
		Rest = { dy = 0.0, squash = 0.03, pitch = -4, roll = 0, yaw = 0, cycles = 1 },
	},
	biped = {
		Idle = ZERO,
		Move = { dy = 0.035, squash = 0.02, pitch = 2, roll = 5, yaw = 0, cycles = 2 },
		Work = { dy = 0.015, squash = 0.03, pitch = 7, roll = 0, yaw = 0, cycles = 2 },
		Interact = { dy = 0.02, squash = 0.03, pitch = -5, roll = 0, yaw = 8, cycles = 1 },
		Inspect = { dy = 0.0, squash = 0.01, pitch = -8, roll = 0, yaw = 10, cycles = 1 },
		Capture = { dy = 0.07, squash = 0.2, pitch = -8, roll = 0, yaw = 0, cycles = 1 },
		Celebrate = { dy = 0.26, squash = 0.06, pitch = 0, roll = 8, yaw = 0, cycles = 2 },
		Rest = { dy = 0.0, squash = 0.035, pitch = -5, roll = 0, yaw = 0, cycles = 1 },
	},
	hopper = {
		Idle = ZERO,
		Move = { dy = 0.16, squash = 0.1, pitch = 6, roll = 0, yaw = 0, cycles = 2 },
		Work = { dy = 0.05, squash = 0.08, pitch = 5, roll = 0, yaw = 0, cycles = 3 },
		Interact = { dy = 0.08, squash = 0.1, pitch = -4, roll = 0, yaw = 0, cycles = 1 },
		Inspect = { dy = 0.02, squash = 0.04, pitch = -6, roll = 0, yaw = 10, cycles = 1 },
		Capture = { dy = 0.08, squash = 0.24, pitch = -6, roll = 0, yaw = 0, cycles = 1 },
		Celebrate = { dy = 0.34, squash = 0.1, pitch = 0, roll = 5, yaw = 0, cycles = 3 },
		Rest = { dy = 0.0, squash = 0.05, pitch = 0, roll = 0, yaw = 0, cycles = 1 },
	},
	crawler = {
		Idle = ZERO,
		Move = { dy = 0.012, squash = 0.015, pitch = 1, roll = 4, yaw = 0, cycles = 3 },
		Work = { dy = 0.008, squash = 0.02, pitch = 5, roll = 3, yaw = 0, cycles = 3 },
		Interact = { dy = 0.015, squash = 0.03, pitch = -4, roll = 0, yaw = 6, cycles = 1 },
		Inspect = { dy = 0.01, squash = 0.01, pitch = -6, roll = 0, yaw = 10, cycles = 1 },
		Capture = { dy = 0.04, squash = 0.16, pitch = -5, roll = 0, yaw = 0, cycles = 1 },
		Celebrate = { dy = 0.14, squash = 0.05, pitch = 0, roll = 10, yaw = 0, cycles = 2 },
		Rest = { dy = 0.0, squash = 0.03, pitch = 0, roll = 0, yaw = 0, cycles = 1 },
	},
	flyer = {
		Idle = ZERO,
		Move = { dy = 0.05, squash = 0.02, pitch = 10, roll = 6, yaw = 0, cycles = 2 },
		Work = { dy = 0.03, squash = 0.02, pitch = 6, roll = 0, yaw = 0, cycles = 3 },
		Interact = { dy = 0.04, squash = 0.03, pitch = -8, roll = 0, yaw = 10, cycles = 1 },
		Inspect = { dy = 0.03, squash = 0.01, pitch = -6, roll = 0, yaw = 12, cycles = 1 },
		Capture = { dy = 0.09, squash = 0.16, pitch = -12, roll = 0, yaw = 0, cycles = 1 },
		Celebrate = { dy = 0.3, squash = 0.04, pitch = 0, roll = 12, yaw = 0, cycles = 2 },
		Rest = { dy = -0.02, squash = 0.03, pitch = 0, roll = 0, yaw = 0, cycles = 1 },
	},
	swimmer = {
		Idle = ZERO,
		Move = { dy = 0.03, squash = 0.02, pitch = 4, roll = 6, yaw = 8, cycles = 2 },
		Work = { dy = 0.02, squash = 0.02, pitch = 6, roll = 0, yaw = 6, cycles = 2 },
		Interact = { dy = 0.03, squash = 0.03, pitch = -6, roll = 0, yaw = 8, cycles = 1 },
		Inspect = { dy = 0.02, squash = 0.01, pitch = -6, roll = 0, yaw = 10, cycles = 1 },
		Capture = { dy = 0.07, squash = 0.18, pitch = -8, roll = 0, yaw = 0, cycles = 1 },
		Celebrate = { dy = 0.24, squash = 0.05, pitch = 0, roll = 8, yaw = 0, cycles = 2 },
		Rest = { dy = -0.01, squash = 0.03, pitch = 0, roll = 0, yaw = 0, cycles = 1 },
	},
	multilegged = {
		Idle = ZERO,
		Move = { dy = 0.01, squash = 0.015, pitch = 1, roll = 3, yaw = 0, cycles = 4 },
		Work = { dy = 0.01, squash = 0.02, pitch = 6, roll = 2, yaw = 0, cycles = 3 },
		Interact = { dy = 0.015, squash = 0.03, pitch = -5, roll = 0, yaw = 8, cycles = 1 },
		Inspect = { dy = 0.01, squash = 0.01, pitch = -7, roll = 0, yaw = 12, cycles = 1 },
		Capture = { dy = 0.04, squash = 0.16, pitch = -6, roll = 0, yaw = 0, cycles = 1 },
		Celebrate = { dy = 0.15, squash = 0.05, pitch = 0, roll = 8, yaw = 0, cycles = 2 },
		Rest = { dy = 0.0, squash = 0.03, pitch = 0, roll = 0, yaw = 0, cycles = 1 },
	},
	serpentine = {
		Idle = ZERO,
		Move = { dy = 0.01, squash = 0.02, pitch = 2, roll = 4, yaw = 12, cycles = 2 },
		Work = { dy = 0.01, squash = 0.02, pitch = 5, roll = 0, yaw = 10, cycles = 2 },
		Interact = { dy = 0.02, squash = 0.03, pitch = -8, roll = 0, yaw = 12, cycles = 1 },
		Inspect = { dy = 0.02, squash = 0.01, pitch = -8, roll = 0, yaw = 14, cycles = 1 },
		Capture = { dy = 0.05, squash = 0.18, pitch = -8, roll = 0, yaw = 0, cycles = 1 },
		Celebrate = { dy = 0.18, squash = 0.05, pitch = 0, roll = 10, yaw = 12, cycles = 2 },
		Rest = { dy = 0.0, squash = 0.03, pitch = 0, roll = 0, yaw = 0, cycles = 1 },
	},
	anomaly = {
		Idle = ZERO,
		Move = { dy = 0.04, squash = 0.03, pitch = 3, roll = 3, yaw = 6, cycles = 1 },
		Work = { dy = 0.03, squash = 0.04, pitch = 4, roll = 0, yaw = 8, cycles = 1 },
		Interact = { dy = 0.04, squash = 0.05, pitch = -6, roll = 0, yaw = 10, cycles = 1 },
		Inspect = { dy = 0.03, squash = 0.02, pitch = -4, roll = 0, yaw = 14, cycles = 1 },
		Capture = { dy = 0.08, squash = 0.22, pitch = -6, roll = 0, yaw = 0, cycles = 1 },
		Celebrate = { dy = 0.28, squash = 0.08, pitch = 0, roll = 6, yaw = 8, cycles = 1 },
		Rest = { dy = -0.01, squash = 0.05, pitch = 0, roll = 0, yaw = 0, cycles = 1 },
	},
}

-- Each live species id to its locomotion family, from its concept text (data/Species) and its rig row (data/Rigs). Where the concept
-- is not an animal the nearest motion is used; no species is a swimmer or serpentine yet, those families are ready for later worlds.
local family: { [string]: string } = {
	Mossbop = "hopper", -- moss ball that bops
	Pebblet = "crawler", -- pebble with legs, low and slow
	Glimmo = "flyer", -- jelly firefly
	Twiglet = "multilegged", -- stick bug
	Puffpuff = "anomaly", -- dandelion puff: drifts, no legs
	Snailbyte = "crawler", -- snail
	Buzzlebee = "flyer", -- bee
	Lanternewt = "crawler", -- newt, belly low
	Rocklobber = "multilegged", -- crab
	Zapfinch = "flyer", -- bird
	Sparkfox = "quadruped", -- fox
	Thunderhog = "quadruped", -- hedgehog
	Gloomoth = "flyer", -- moth
	Gaiabloom = "quadruped", -- stag
	Radish = "anomaly", -- radiant radish, hovers (ride = Hover)
	Panpipe = "quadruped", -- goat
	Wisplet = "anomaly", -- floating flame
	Spookum = "anomaly", -- ghost, drifts off the ground
	Nebulyn = "anomaly", -- small nebula cloud
	Flufflet = "hopper", -- snowball with mitten ears; nearest is hopper
	Snowbun = "hopper", -- snow bunny
	Pengoo = "biped", -- round penguin
	Reindazzle = "quadruped", -- reindeer
	Drippo = "biped", -- icicle drop on stubby legs
	Chipmole = "quadruped", -- mole
	Flapsicle = "flyer", -- bat
	Shellberg = "quadruped", -- tortoise
	Shimmerlynx = "quadruped", -- lynx
	Kettlepuff = "hopper", -- kettle; no legs, so it hops (nearest)
	Toastoad = "hopper", -- toad
	Emberchin = "hopper", -- urchin that hops between pools
	Capybubble = "quadruped", -- capybara
	Frostfang = "quadruped", -- sabre-tooth cub
	Skaddle = "flyer", -- snow owl
	Fenripup = "quadruped", -- puppy
	Dot = "hopper", -- tree frog (DEV ART)
	Mags = "flyer", -- floating drone-cat (DEV ART)
	Kevin = "flyer", -- floating eyeball
	Hephaestron = "quadruped", -- forge beast (DEV ART)
	Nori = "serpentine", -- caterpillar (DEV ART)
	Benny = "multilegged", -- crab (DEV ART)
	Lou = "quadruped", -- gecko (DEV ART)
	Otis = "biped", -- astronaut octopus (DEV ART)
	Voltwisp = "flyer", -- circuit wisp, Vivi (DEV ART)
	Kenshi = "multilegged", -- samurai beetle (DEV ART)
	Atlas = "biped", -- stone titan (DEV ART)
	Gryph = "flyer", -- griffin cub (DEV ART)
	Thothbyte = "flyer", -- celestial ibis (DEV ART)
}

return {
	States = states,
	Order = { "Idle", "Move", "Work", "Interact", "Inspect", "Capture", "Celebrate", "Rest" },
	Families = families,
	Overlay = overlay,
	Family = family,
	DevRadius = 60, -- studs from the local character the Studio /state command reaches
	DefaultFamily = "quadruped", -- a species with no row above
	Markers = { "Footstep", "WorkContact", "Signature", "CapturePeak", "CaptureEnd" },
	ResumeToken = "Previous", -- the `returns` value that means "the loop this one interrupted"
}
