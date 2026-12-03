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

return StationNames
