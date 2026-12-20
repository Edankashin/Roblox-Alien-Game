--!strict
-- Shared/WardenCore: which key material a world's Warden catch pays (Decisions B86). It is the world's one KeyMaterials row
-- with condition "Quest" (WardenCore in World 1, SkaddleCore in World 2, HephaestronCore in World 3). Before round 8 the
-- catch always paid WardenCore, so World 2's and World 3's last modules could never be finished. tests/WorldRegression.spec
-- checks every world with ship modules against this, so a new world cannot repeat the bug.

local KeyMaterials = require(script.Parent.data.KeyMaterials)

local WardenCore = {}

local FALLBACK = "WardenCore"

-- The Quest key material of `worldId`, or nil when the world has none (no Warden reward is written for it yet).
function WardenCore.For(worldId: number): string?
	local found: string? = nil
	for id, row in pairs(KeyMaterials :: { [string]: any }) do
		if row.condition == "Quest" and row.world == worldId then
			found = id
		end
	end
	return found
end

-- What Catching pays in `worldId`: the world's own Core, else World 1's (a place running an unwritten world boots on World 1).
function WardenCore.PaidIn(worldId: number): string
	return WardenCore.For(worldId) or FALLBACK
end

return WardenCore
