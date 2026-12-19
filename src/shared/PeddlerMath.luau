--!strict
-- Shared.PeddlerMath: the Peddler's per-profile rules as pure functions (Services/Peddler decides, tests/PeddlerMath.spec
-- checks). The shared schedule is not touched here; this is only who may take the free gift today and who is shown the
-- introductory offer.

local PeddlerMath = {}

-- The UTC day number of `now` (os.time()), `daySeconds` long. The free gift is stored as this number in the profile
-- (profile.peddler.freeDay), so a server hop, a rejoin or a second visit the same day cannot claim it again.
function PeddlerMath.DayKey(now: number, daySeconds: number): number
	return math.floor(now / daySeconds)
end

-- Whether the profile's free gift is available: it was last taken on an earlier day than today (0 = never).
function PeddlerMath.FreeAvailable(freeDay: number, now: number, daySeconds: number): boolean
	return freeDay < PeddlerMath.DayKey(now, daySeconds)
end

-- Whether an offer is a free claim (priced 0): those are limited to one a day per profile.
function PeddlerMath.IsFree(scrap: number): boolean
	return scrap <= 0
end

-- The introductory offer is for a profile that has never bought from the Peddler.
function PeddlerMath.IntroEligible(met: boolean): boolean
	return not met
end

return PeddlerMath
