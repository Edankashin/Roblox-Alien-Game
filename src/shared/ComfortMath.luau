--!strict
-- Shared.ComfortMath: the pure arithmetic of the Particles comfort setting (data/Settings "Particles" levels, Comfort.*). The client's
-- Prefs reads the player's level and calls these; nothing here reads a setting itself, so the rules are testable.
local ComfortMath = {}

-- A particle count scaled by `multiplier` (0..1), rounded to the nearest whole particle. An effect that carries meaning (a catch
-- result, a module finishing) never scales below `meaningfulMin`; a count of 0 stays 0.
function ComfortMath.ParticleCount(count: number, multiplier: number, meaningful: boolean, meaningfulMin: number): number
	if count <= 0 then
		return 0
	end
	local scaled = math.floor(count * math.clamp(multiplier, 0, 1) + 0.5)
	if meaningful then
		return math.max(scaled, math.min(meaningfulMin, count))
	end
	return scaled
end

-- A particles-per-second rate scaled by `multiplier` (0..1). Rates may be fractional, so nothing rounds.
function ComfortMath.ParticleRate(rate: number, multiplier: number): number
	if rate <= 0 then
		return 0
	end
	return rate * math.clamp(multiplier, 0, 1)
end

return ComfortMath
