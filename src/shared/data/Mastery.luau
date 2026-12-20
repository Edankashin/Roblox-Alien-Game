--!strict
-- ReplicatedStorage.Shared.data.Mastery: species mastery stars and Sets (docs/production/reviews/2026-12-19_progression.md, "Species mastery stars
-- with Sets"). Three stars per species, shown in the Codex: Star 1 caught at least once (the profile's codex entry); Star 2 caught in every
-- labelled size band (data/Sizes label = true: Tiny, Big, Huge; Normal and Small are free); Star 3 a copy reached Elder (data/Growth) or was
-- fused to FusionLevel. A Set is one Codex page (a world): every species of the page at a star. Set rewards are cosmetic only (Wardrobe items
-- marked setOnly, a "Master" frame on the page): no Scrap, no currency, no power. The +5% luck of a page at Star 1 is data/Luck CodexPagePermanent
-- and is not touched here. No decay, no streaks, no timers. Pure rules: Shared/MasteryMath. The server records and grants (Services/Mastery).
-- A Secret species and an event or limited one are not part of a Set (an uncaught Secret has no tile, and an event species can be missed for good).

-- star -> data/Wardrobe id (setOnly) granted when every species of the page is at that star. The last star also earns the Master frame.
export type SetRewards = { [number]: string }

local Mastery = {
	Stars = 3,
	StarCaught = 1, -- the star numbers: caught, every labelled size, Elder or the fusion level
	StarSizes = 2,
	StarElder = 3,
	FusionLevel = 3, -- a copy at this level or higher counts for Star 3 (an alien's level is 1 plus its fusions, data/Fusion)
	ElderStage = "Elder", -- the data/Growth stage id that counts for Star 3
	-- Set rewards by world id (the Codex page). A world without a row has a Set with progress and no reward yet.
	SetRewards = {
		[1] = { [2] = "SetVerdantFlag", [3] = "SetVerdantTrail" },
		[2] = { [2] = "SetFrostFlag", [3] = "SetFrostTrail" },
		-- World 3's page (Dot, Mags, Kevin: MasteryMath.Roster takes every non-Secret species of the world from data/Species, so the page exists
		-- already, with progress and the +5% page luck). Its Star 2 and 3 rewards are NOT set: they need two setOnly Wardrobe items
		-- (SetNeonFlag, SetNeonTrail in data/Wardrobe, Wardrobe lane). Once they exist add [3] = { [2] = "SetNeonFlag", [3] = "SetNeonTrail" }.
	} :: { [number]: SetRewards },
	-- Secret-tier route (docs/GAME_DESIGN.md: Chimera as a Set reward): NOT built. The Secret roster for worlds 3 and up is waiting on the
	-- owner, so no species is added here. When it is decided, a row like { world = 1, star = 3, secretSpecies = "<id>" } belongs in this table
	-- and Services/Mastery grants it through the same idempotent setsClaimed path as the Wardrobe items.
	SecretHooks = {} :: { { world: number, star: number, secretSpecies: string } },
}

return Mastery
