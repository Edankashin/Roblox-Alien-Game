--!strict
-- ReplicatedStorage.Shared.StationNames: which strings suffix names a station in this world. Most worlds use the job id
-- (STATION_Gather); a world with its own skins (data/StationSkins: Neon Nexus) uses the skin's variant (STATION_W3_Gather).
-- Pure, so the camp renderer and the Aliens screen agree and the headless specs run it.

local StationSkins = require(script.Parent.data.StationSkins)

local StationNames = {}

-- The strings suffix of a job's station in a world: the world's variant when it has one, else the job id.
function StationNames.Variant(worldId: number, job: string): string
	local skins = StationSkins[worldId]
	local skin = if skins then skins[job] else nil
	return if skin then skin.variant else job
end

-- Round 18 (owner feedback O10): a station reads function first. The plain name ("Gather crew") is the plate's title, the old flavour
-- name ("Picnic Table", from Variant) the small subtitle, and the hint says what the crew there really does (data/Jobs: every seated
-- alien earns Scrap by its work speed, whatever the job; a Build, Spark or Tinker crew also speeds the ship parts of that job; no ship part uses Gather). The keys are STATION_PLAIN_<job> and STATION_PLAIN_HINT_<job> in strings/en. A station is not interactive: crews are
-- seated from the Aliens screen, which the hint says in its last words where room allows.
function StationNames.PlainKey(job: string): string
	return "STATION_PLAIN_" .. job
end

function StationNames.PlainHintKey(job: string): string
	return "STATION_PLAIN_HINT_" .. job
end

function StationNames.FlavourKey(worldId: number, job: string): string
	return "STATION_" .. StationNames.Variant(worldId, job)
end

return StationNames
