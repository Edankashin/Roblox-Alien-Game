--!strict
-- Lands every Config.PeddlerIntervalSeconds with three offers drawn from this pool (weights).
-- Priced in Scrap only, so these never fall under paid random item rules.
-- ScrapBundleSmall (price 0) is the Peddler's free gift: one claim per profile per UTC day (profile.peddler.freeDay), so
-- hopping servers cannot farm it. IntroOffer is added after the shared offers for a profile that has never bought from
-- the Peddler (profile.peddler.met): a cheap lure within a new player's first minutes of Scrap. The shared schedule and
-- the shared offers are unchanged.
export type PeddlerOffer = { id: string, kind: string, weight: number, scrap: number, amount: number?, tier: string? }

local Pool: { PeddlerOffer } = {
	{ id = "Lure1", kind = "lure", weight = 30, scrap = 120 },
	{ id = "Lure2", kind = "lure", weight = 12, scrap = 750 },
	{ id = "SpeedBurst", kind = "powerUp", weight = 20, scrap = 200 },
	{ id = "SteadyHands", kind = "powerUp", weight = 15, scrap = 350 },
	{ id = "ScrapMagnet", kind = "powerUp", weight = 10, scrap = 400 },
	{ id = "ScrapBundleSmall", kind = "scrap", weight = 10, scrap = 0, amount = 500 },
	{ id = "RareEgg", kind = "egg", weight = 3, scrap = 2500, tier = "Rare" },
	{ id = "EpicEgg", kind = "egg", weight = 1, scrap = 9000, tier = "Epic" },
}

local IntroOffer: PeddlerOffer = { id = "Lure1", kind = "lure", weight = 0, scrap = 40 }

return { OffersPerVisit = 3, Pool = Pool, IntroOffer = IntroOffer }
