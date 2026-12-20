--!strict
-- ReplicatedStorage.Shared.Place: which world this place runs. Every world is its own Roblox place in
-- one universe running the same code (GAME_DESIGN sections 8 and 17); the place says which world it is
-- through the Workspace attribute WorldId, set per place by its Rojo project file (default.project.json
-- is World 1, world2.project.json is World 2). Everything that used to be hard-wired to World 1 (the
-- world builder, node scatter, the Field Notes chain, the warden, egg species, the weather list) asks
-- here instead. Shared, so the client's biome chip and renderers read the same answer as the server.

local Workspace = game:GetService("Workspace")

local Worlds = require(script.Parent.data.Worlds)
local Layouts = require(script.Parent.data.Layouts)
local QaPlaces = require(script.Parent.data.QaPlaces)

local Place = {}

local ATTRIBUTE = "WorldId"
local DEFAULT_WORLD = 1 -- a place with no attribute, or one naming a world that does not exist, is World 1

local cached: number? = nil

-- The world id this place runs: the WorldId attribute when it is a number naming a world in
-- data/Worlds.luau, else 1. Read once and cached: a place never changes world while it runs.
function Place.WorldId(): number
	local known = cached
	if known then
		return known
	end
	local value = Workspace:GetAttribute(ATTRIBUTE)
	local id = DEFAULT_WORLD
	if type(value) == "number" and Worlds[value] ~= nil then
		id = value
	end
	cached = id
	return id
end

-- Whether this server runs a QA build in the private QA experience (data/QaPlaces; Round 9): the build's QaBuild attribute is
-- set and the universe is a real one other than production. False in Studio for an unpublished file (GameId 0).
function Place.IsQaUniverse(): boolean
	return Workspace:GetAttribute(QaPlaces.BuildAttribute) == true and game.GameId ~= 0 and game.GameId ~= QaPlaces.ProductionUniverseId
end

-- QA mode's world -> place map, read once from this universe's own places ("QA World <n>"). Server only (AssetService).
local qaMap: { [number]: number }? = nil

-- The QA map, read once (a failed read is retried on the next call). Names come from the Creator Dashboard / Publish dialog.
local function qaPlaces(): { [number]: number }
	local known = qaMap
	if known then
		return known
	end
	local found: { [number]: number } = {}
	local ok = pcall(function()
		local pages = game:GetService("AssetService"):GetGamePlacesAsync()
		while true do
			for _, entry in ipairs(pages:GetCurrentPage()) do
				local name = tostring(entry.Name)
				if string.sub(name, 1, #QaPlaces.PlaceNamePrefix) == QaPlaces.PlaceNamePrefix then
					local worldId = tonumber(string.sub(name, #QaPlaces.PlaceNamePrefix + 1))
					if worldId and Worlds[worldId] ~= nil then
						found[worldId] = entry.PlaceId
					end
				end
			end
			if pages.IsFinished then
				break
			end
			pages:AdvanceToNextPageAsync()
		end
	end)
	if ok then
		qaMap = found
	end
	return found
end

-- The Roblox place that runs a world, for teleports: in QA mode the QA universe's own "QA World <n>" place (0, not live, when
-- it has none), else data/Worlds' production place id. Every teleport target goes through here. May yield in QA mode.
function Place.PlaceIdFor(worldId: number): number
	if Place.IsQaUniverse() then
		return qaPlaces()[worldId] or 0
	end
	local world = Worlds[worldId]
	return if world then world.placeId else 0
end

-- Whether this place is the home planet (world 0): no wild spawns, nodes, Field Notes, Peddler, sightings or
-- launches here; the camp's stations still pay. Every service that is about a wild world checks this once.
function Place.IsHome(): boolean
	return Place.WorldId() == 0
end

-- The layout the world builder, Biomes and the node scatter read for this place. A world whose layout
-- is not written yet (data/Layouts.luau lists them) falls back to World 1's so the place still boots.
function Place.Layout(): Layouts.Layout
	local id = Place.WorldId()
	local layout = Layouts[id]
	if layout == nil then
		warn(("Place: no layout for world %d; building World %d's"):format(id, DEFAULT_WORLD))
		return Layouts[DEFAULT_WORLD]
	end
	return layout
end

return Place
