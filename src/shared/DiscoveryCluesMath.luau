--!strict
-- ReplicatedStorage.Shared.DiscoveryCluesMath: the pure rules of the Round 19C discovery clues (data/DiscoveryClues, Client/World/DiscoveryClues).
-- Which clue a species leaves, how visible it is at a distance, which candidates are drawn, and where a trail's prints go. No Roblox services.

local DiscoveryCluesMath = {}

export type Data = {
	Tiers: { [string]: boolean },
	Band: { ShowFrom: number, FullBy: number, FadeFrom: number, GoneBy: number },
	BySpecies: { [string]: string },
	ByHabitatKind: { [string]: string },
	ByLocomotion: { [string]: string },
	Fallback: string,
}

-- Whether a tier leaves clues (Uncommon and rarer).
function DiscoveryCluesMath.Eligible(tier: string, data: Data): boolean
	return data.Tiers[tier] == true
end

-- The clue kind: a species row, else the habitat kind it stands in, else its locomotion, else the fallback.
function DiscoveryCluesMath.KindFor(speciesId: string, habitatKind: string?, locomotion: string?, data: Data): string
	local own = data.BySpecies[speciesId]
	if own ~= nil then
		return own
	end
	if habitatKind ~= nil and data.ByHabitatKind[habitatKind] ~= nil then
		return data.ByHabitatKind[habitatKind]
	end
	if locomotion ~= nil and data.ByLocomotion[locomotion] ~= nil then
		return data.ByLocomotion[locomotion]
	end
	return data.Fallback
end

-- 0 to 1 visibility at `distance`: 0 beyond ShowFrom, up to 1 at FullBy, 1 until FadeFrom, down to 0 at GoneBy and inside it.
function DiscoveryCluesMath.Alpha(distance: number, band: { ShowFrom: number, FullBy: number, FadeFrom: number, GoneBy: number }): number
	if distance >= band.ShowFrom or distance <= band.GoneBy then
		return 0
	end
	if distance > band.FullBy then
		return (band.ShowFrom - distance) / math.max(band.ShowFrom - band.FullBy, 1e-6)
	end
	if distance >= band.FadeFrom then
		return 1
	end
	return (distance - band.GoneBy) / math.max(band.FadeFrom - band.GoneBy, 1e-6)
end

export type Candidate = { id: string, distance: number }
-- The ids to draw: those with any visibility, nearest first, at most `cap`.
function DiscoveryCluesMath.Select(candidates: { Candidate }, band: { ShowFrom: number, FullBy: number, FadeFrom: number, GoneBy: number }, cap: number): { string }
	local visible: { Candidate } = {}
	for _, c in ipairs(candidates) do
		if DiscoveryCluesMath.Alpha(c.distance, band) > 0 then
			table.insert(visible, c)
		end
	end
	table.sort(visible, function(a: Candidate, b: Candidate): boolean
		if a.distance ~= b.distance then
			return a.distance < b.distance
		end
		return a.id < b.id
	end)
	local out: { string } = {}
	for i = 1, math.min(cap, #visible) do
		out[i] = visible[i].id
	end
	return out
end

-- A stable number in [0, 1) from an id and a salt, so a clue looks the same every time it is drawn.
function DiscoveryCluesMath.Unit(id: string, salt: number): number
	local h = 2166136261 + salt * 16777619
	for i = 1, #id do
		h = (h * 31 + string.byte(id, i)) % 4294967296
	end
	return (h % 100003) / 100003
end

export type Print = { x: number, z: number, yaw: number }
-- `count` prints from (sx, sz) toward (ex, ez), `spacing` apart, alternating sides by `side` studs with a stable jitter; the trail ends
-- `endShort` studs before (ex, ez). yaw is the heading in radians (0 = +z).
function DiscoveryCluesMath.Trail(sx: number, sz: number, ex: number, ez: number, count: number, spacing: number, endShort: number, side: number, jitter: number, id: string): { Print }
	local dx, dz = ex - sx, ez - sz
	local length = math.sqrt(dx * dx + dz * dz)
	local out: { Print } = {}
	if length < 1e-6 then
		return out
	end
	local ux, uz = dx / length, dz / length
	local px, pz = -uz, ux
	local reach = math.max(length - endShort, 0)
	for i = 1, count do
		local along = math.min(reach, (i - 1) * spacing)
		local lateral = (if i % 2 == 0 then side else -side) + (DiscoveryCluesMath.Unit(id, i) - 0.5) * 2 * jitter
		table.insert(out, { x = sx + ux * along + px * lateral, z = sz + uz * along + pz * lateral, yaw = math.atan2(ux, uz) + (DiscoveryCluesMath.Unit(id, i + 50) - 0.5) * 0.3 })
	end
	return out
end

return DiscoveryCluesMath
