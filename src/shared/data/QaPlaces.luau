--!strict
-- The private QA experience (owner, Round 9 section 3: ONE separate test experience, "Catch an Alien - Private QA").
--
-- A QA build is a place built from a qa.*.project.json file, which sets the Workspace attribute QaBuild = true. A server is
-- in QA mode only when the attribute is set AND its universe is a real one that is not production (game.GameId is neither
-- 0 nor ProductionUniverseId), so a QA build published by mistake over production still acts as production, and a
-- production build in the QA universe acts as production too (it can never teleport into the QA places, and it has no
-- dev commands).
--
-- In QA mode Place.PlaceIdFor finds each world's place among the QA universe's own places (AssetService:GetGamePlacesAsync)
-- by name: "QA World <n>", <n> the world id (0 Starhaven, 1 Verdant Wilds, 2 Frostbyte, 3 Neon Nexus). A world with no such
-- place is not live there. data/Worlds' production place ids are never read in QA mode, so a test server can never send a
-- player into the production experience. Ids, access and rollback are recorded in docs/production/QA_EXPERIENCE.md.

export type QaPlaces = { BuildAttribute: string, ProductionUniverseId: number, PlaceNamePrefix: string }

local QaPlaces: QaPlaces = {
	BuildAttribute = "QaBuild",
	ProductionUniverseId = 10769415131, -- the live experience (the universe of place 93842567264184, World 1)
	PlaceNamePrefix = "QA World ",
}

return QaPlaces
