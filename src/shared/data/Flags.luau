--!strict
-- ReplicatedStorage.Shared.data.Flags: development switches for features that are built but not yet released. Every flag
-- is false until the owner turns it on; with a flag off the feature's remotes are never created, its listeners never
-- connect and nothing it adds runs. The owner turned on all six features on 2026-12-16 (Decisions B83). Read on both sides (server and client share this table).
local flags = {
	AlienIndex = true, -- the unified Alien Index: the Codex with a filter row, no tiles for uncaught Secrets and distinct-species progress (shared/IndexMath, UI/CodexScreen)
	ShipCelebration = true, -- the "SHIP COMPLETE!" presentation (data/ShipCelebration, Services/ShipCelebration, UI/ShipCelebration)
	CubeModels = true, -- the 35 live species use the cube models (data/CubeAssets, data/RigsCube) in place of the B46 ones: Services/Models loads them, Shared/RigSource picks their rig rows
	DevModelOverride = false, -- Studio only: true also asks Services/Models for the dev Part models (ReplicatedStorage.DevModels, built by dev.*.project.json; the folder alone switches them on), see docs/vault/06-art-pipelines/Dev-Model-Override.md
	AlienStates = true, -- per-alien presentation states over the procedural rigs (data/AlienStates, shared/AlienStateMath, World.RigAnimator.SetState)
	AlienDetail = true, -- the animated detail view of a caught Index entry (data/Collection, UI/AlienDetail, shared/GalleryMath); needs AlienIndex
	CollectionGallery = true, -- the favourites gallery opened from the Index (data/Collection, UI/GalleryScreen, shared/GalleryMath); needs AlienIndex
	CityAlive = true, -- DEV: the Neon Nexus city-comes-alive prototype (data/CityAlive, shared/CityAliveMath, World/CityAliveRenderer); false removes it and leaves the city as built
	FieldHud = false, -- DEV (Round 14, owner's Field UI trial): the compact exploring HUD, the one-notice inbox, HUD-aware world labels and the Ship row states (shared/FieldPolicy, UI/FieldHud). false = the interface exactly as before; nothing of it is built or connected
	ShipArt = false, -- DEV (Round 14): the Part-built ship prototypes (data/ShipArt, shared/ShipArtMath, World/ShipArtBuilder); false = the camp ship exactly as before and nothing is built. Studio preview only (Workspace attributes DevShipArt, DevShipArtStep), the live ship is not replaced
	EconTrial = false, -- DEV (Round 17): the development economy: data/EconomyTrial's ship part prices and assembly times, and the Crew Combo (data/CrewCombo). false = the ship parts exactly as data/Modules lists them and no combo
	Round18 = false, -- DEV (Round 18, owner's visual direction): the Verdant first-play pass: deliberate catch start with a Leave exit, the trial catch-zone table, the discovery console card, the cream/plum/mint console pieces, the crash site set and the crash arrival. false = everything exactly as Round 17 left it
	Round19A = false, -- DEV (Round 19A, owner's Verdant redesign): the larger Verdant ground with habitats and routes (data/WorldGen1R19), habitat-tied spawns and grounded creatures, the illustrated HUD art (UI/Art) and the mission briefing that states the loop. Needs Round18. false = everything exactly as Round 18 left it
	Round19B = false, -- DEV (Round 19B, owner's quality overhaul after playing 19A): mossy stone and the dressed landmarks of data/WorldGen1R19, the day and night look, mixed-species habitats with outward rewards, the crash cinematic with one spacecraft, the console style on every panel. Needs Round19A. false = everything exactly as Round 19A left it
	Round19C = false, -- DEV (Round 19C, artistic quality and gameplay polish): the Verdant environment art system (island variant 1R19C), refined pilot aliens and Moop reactions, the modelled ship and recomposed first encounter, the Catch Rush introductory restriction, discovery clues, the remaining console screens and the circular spin wheel. Needs Round19B. false = everything exactly as Round 19B left it
	FailArtModels = false, -- Round 17 test knob: true makes the articulated candidate load fail on purpose, to prove the two-part fallback (Studio only; set on DevFlags by hand)
	StudioNoPasses = false, -- QA switch, Studio only: a session does not ask Roblox which passes the player owns, so the creator's account can play as a non-paying player (Services/Monetization checkPasses). No effect outside Studio.
}

-- Round 16: local development turns flags on without changing the defaults above. The dev.*.project.json places (and the
-- private QA places) carry a ReplicatedStorage.DevFlags folder whose Bool attributes override the table; the production
-- project files have no such folder, so a published production place always runs the defaults. Rollback for a dev place:
-- set the attribute to false in the project file (or delete the folder in Studio before Play). Headless specs have no
-- `game`, so they see the defaults.
local ok, folder = pcall(function(): Instance?
	return game:GetService("ReplicatedStorage"):FindFirstChild("DevFlags")
end)
if ok and folder ~= nil then
	for name, value in (folder :: Instance):GetAttributes() do
		if typeof(value) == "boolean" and (flags :: { [string]: boolean })[name] ~= nil then
			(flags :: { [string]: boolean })[name] = value
		end
	end
end

return flags
