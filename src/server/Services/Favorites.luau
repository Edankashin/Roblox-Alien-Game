--!strict
-- ServerScriptService.Server.Services.Favorites: the Alien Index's stars (Decision B76, behind data/Flags.AlienIndex: with the flag off
-- Init creates nothing). SetFavorite(speciesId, on) -> (ok, reason) writes profile.favorites[speciesId] and pushes the whole map back
-- (FavoritesChanged) so the client shows what was saved. Only a species the player has caught can be starred. An unknown id and an
-- uncaught one get the same refusal ("NotCaught"), so a Secret's existence cannot be probed through this remote.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Flags = require(Shared.data.Flags)
local Config = require(Shared.data.Config)
local Species = require(Shared.data.Species)
local Net = require(Shared.Net)
local PlayerData = require(script.Parent.PlayerData)

local Favorites = {}

-- Reasons: BadArgs (a non-string id or a non-boolean `on`), RateLimited, NotCaught (unknown and uncaught alike), NoProfile.
local function onSetFavorite(player: Player, speciesId: any, on: any): (boolean, string?)
	if not Net.allow(player, "SetFavorite", Config.FavoriteRatePerSecond) then
		return false, "RateLimited"
	end
	if type(speciesId) ~= "string" or type(on) ~= "boolean" or #speciesId > 64 then
		return false, "BadArgs"
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return false, "NoProfile"
	end
	local entry = if Species.ById[speciesId] then profile.codex[speciesId] else nil
	if entry == nil or entry.count <= 0 then
		return false, "NotCaught"
	end
	local value: boolean = on
	local ok = PlayerData.Update(player, function(p)
		if value then
			p.favorites[speciesId] = true
		else
			p.favorites[speciesId] = nil
		end
	end)
	if not ok then
		return false, "NoProfile"
	end
	local saved = PlayerData.Get(player)
	if saved then
		local copy: { [string]: boolean } = {}
		for id in pairs(saved.favorites) do
			copy[id] = true
		end
		Net.event("FavoritesChanged"):FireClient(player, copy)
	end
	return true, nil
end

function Favorites.Init()
	if not Flags.AlienIndex then
		return
	end
	Net.event("FavoritesChanged")
	Net.func("SetFavorite").OnServerInvoke = onSetFavorite
end

return Favorites
