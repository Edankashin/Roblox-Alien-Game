--!strict
-- The sound identities (Round 16 "eyes closed" pass): one named cue per game event, built only from the asset ids already in
-- data/Sounds (no new ids). A cue is a stack of layers, each a Sounds key (a path such as "CatchHit" or "Reveal.Legendary"),
-- a PlaybackSpeed, a volume (1 = the default one-shot level Builder.playSound uses) and a delay in seconds, so two events that
-- share one asset still differ by pitch, layering or weight. World/SoundCues plays them through Builder.playSoundShaped (the
-- player's Sounds level and mute apply) after Shared/SoundPolicy decides. Every number is here; the policy only reads it.
-- Owner rule: no species voices.

export type Layer = { sound: string, speed: number, volume: number, delay: number }
export type Duck = { seconds: number, level: number }
export type Cue = {
	layers: { Layer },
	priority: number, -- 0..100: higher wins when the cap is full and survives a duck
	length: number, -- seconds the cue stays audible (its concurrency slot is held this long)
	minGap: number?, -- seconds between two starts of this cue (Policy.DefaultGap when nil)
	pitchJitter: number?, -- +- fraction of random PlaybackSpeed variation, for cues that repeat
	duck: Duck?, -- a big moment: lesser cues play at `level` of their gain for `seconds`
}

local Policy = {
	DefaultGap = 0.05,
	MaxOneShots = 6, -- cues sounding at once; one below ProtectPriority is dropped when the cap is full
	ProtectPriority = 60, -- at or above this a cue ignores the cap
	MasterCeiling = 1.6, -- the layers of one cue are scaled so their volumes never add past this
	DuckBelow = 60, -- during a duck, cues under this priority play at the duck level
	DropBelow = 20, -- ... and cues under this are dropped (Scrap ticks, ambience-grade noise)
}

local Cues: { [string]: Cue } = {
	-- UI
	Click = { layers = { { sound = "Click", speed = 1, volume = 1, delay = 0 } }, priority = 30, length = 0.3, pitchJitter = 0.03 },
	Back = { layers = { { sound = "Click", speed = 0.78, volume = 0.85, delay = 0 } }, priority = 30, length = 0.3 }, -- close or cancel: the same click, lower
	-- the catch bar
	Catch = { layers = { { sound = "CatchHit", speed = 1, volume = 1, delay = 0 } }, priority = 60, length = 0.8 },
	Perfect = { layers = { { sound = "Perfect", speed = 1, volume = 1, delay = 0 }, { sound = "CatchHit", speed = 1.5, volume = 0.5, delay = 0.04 }, { sound = "ToastDing", speed = 1.6, volume = 0.4, delay = 0.12 } }, priority = 70, length = 1.2 },
	Miss = { layers = { { sound = "Miss", speed = 1, volume = 1, delay = 0 } }, priority = 50, length = 0.8 },
	Wiggle = { layers = { { sound = "CatchHit", speed = 0.7, volume = 0.6, delay = 0 } }, priority = 45, length = 0.8 }, -- was silent: a dull "not yet" thud
	Fled = { layers = { { sound = "Fled", speed = 1, volume = 1, delay = 0 } }, priority = 50, length = 1 },
	-- discoveries and encounters
	NewSpecies = { layers = { { sound = "Reveal.Uncommon", speed = 1, volume = 0.8, delay = 0 }, { sound = "ToastDing", speed = 1.35, volume = 0.6, delay = 0.25 }, { sound = "GiftClaim", speed = 1.2, volume = 0.4, delay = 0.45 } }, priority = 75, length = 2 },
	RareEncounter = { layers = { { sound = "BarOpen", speed = 0.8, volume = 0.8, delay = 0 }, { sound = "Banner", speed = 1.25, volume = 0.45, delay = 0.12 } }, priority = 70, length = 1.5 },
	CrewAssign = { layers = { { sound = "PartSnap", speed = 1.5, volume = 0.6, delay = 0 }, { sound = "Click", speed = 1.2, volume = 0.6, delay = 0.08 } }, priority = 55, length = 0.8 },
	-- Scrap: a tick that repeats, so it is spaced, pitch-jittered and the first thing a big moment silences
	ScrapCollect = { layers = { { sound = "ScrapTick", speed = 1, volume = 0.7, delay = 0 } }, priority = 10, length = 0.3, minGap = 0.09, pitchJitter = 0.1 },
	-- the ship
	PartStart = { layers = { { sound = "PartSnap", speed = 0.75, volume = 0.7, delay = 0 }, { sound = "WheelTick", speed = 0.6, volume = 0.5, delay = 0.1 } }, priority = 55, length = 1 },
	PartComplete = { layers = { { sound = "PartSnap", speed = 1, volume = 1, delay = 0 }, { sound = "ToastDing", speed = 1.25, volume = 0.6, delay = 0.1 } }, priority = 65, length = 1.2 },
	ShipComplete = {
		layers = { { sound = "ModuleComplete", speed = 0.9, volume = 1, delay = 0 }, { sound = "Reveal.Legendary", speed = 1, volume = 0.6, delay = 0.3 }, { sound = "Launch", speed = 1.1, volume = 0.4, delay = 0.8 } },
		priority = 100,
		length = 5,
		duck = { seconds = 3.5, level = 0.35 },
	},
	LegendaryReveal = {
		layers = { { sound = "Reveal.Legendary", speed = 1, volume = 1, delay = 0 }, { sound = "LegendaryRumble", speed = 1, volume = 0.6, delay = 0 } },
		priority = 90,
		length = 3,
		duck = { seconds = 2.5, level = 0.4 },
	},
	WorldArrival = {
		layers = { { sound = "Arrival", speed = 1, volume = 1, delay = 0 }, { sound = "RestStart", speed = 0.7, volume = 0.4, delay = 0.3 }, { sound = "WheelStop", speed = 1.2, volume = 0.4, delay = 0.6 } },
		priority = 80,
		length = 3,
		duck = { seconds = 2, level = 0.5 },
	},
}

-- The tiers whose catch bar opens with the RareEncounter cue (UI/CaptureBar): Common and Uncommon keep the plain bar sound, so the
-- cue stays an event. Bob (Secret) is left out on purpose: the collector's alien stays plain.
local RareEncounterTiers: { [string]: boolean } = { Rare = true, Epic = true, Legendary = true, Cosmic = true }

return { Policy = Policy, Cues = Cues, RareEncounterTiers = RareEncounterTiers }
