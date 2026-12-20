--!strict
-- ServerScriptService.Server.Services.Wardrobe: the Ship Wardrobe (data/Wardrobe), the late-game Scrap sink. Cosmetics only.
-- GetWardrobe() -> { unlocked, scrap, owned, equipped } seeds the client; BuyWardrobe(id) -> (ok, reason) spends Scrap exactly like
-- the Shop does (inside PlayerData.Update, the profile's own scrap, an Analytics sink with data/Analytics Sinks.Wardrobe);
-- EquipWardrobe(id, slot) -> (ok, reason) wears an owned item, or takes the slot's item off when id is nil. Every answer is followed
-- by WardrobeChanged (the whole state) so the client redraws from what the server saved, and ScrapChanged after a buy.
-- The client names an id and nothing else; the price, the unlock (first ship whole, or already launched) and ownership are read here.
-- Reasons: RateLimited, BadArgs, NoProfile, Locked, Unknown, Owned, NotEnoughScrap, NotOwned, BadSlot.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.types.Types)
local Config = require(Shared.data.Config)
local Data = require(Shared.data.Wardrobe)
local AnalyticsData = require(Shared.data.Analytics)
local Economy = require(Shared.Economy)
local Math = require(Shared.WardrobeMath)
local Net = require(Shared.Net)
local PlayerData = require(script.Parent.PlayerData)
local Analytics = require(script.Parent.Analytics)
local ShipCelebration = require(script.Parent.ShipCelebration)

local Wardrobe = {}

local BY_ID = (Data.ById :: any) :: { [string]: Math.Item }

local function unlockedFor(profile: Types.Profile): boolean
	return Math.Unlocked(Economy.shipComplete(profile, Data.UnlockWorldId), #profile.world.unlocked, Config.FirstWorldId)
end

local function copyFlags(source: { [string]: boolean }): { [string]: boolean }
	local out: { [string]: boolean } = {}
	for id, value in pairs(source) do
		if value == true and BY_ID[id] then
			out[id] = true
		end
	end
	return out
end

local function snapshot(profile: Types.Profile)
	local state = Math.Clean(BY_ID, profile.wardrobe)
	return { unlocked = unlockedFor(profile), scrap = profile.scrap, owned = copyFlags(state.owned), equipped = state.equipped }
end

local function push(player: Player)
	local profile = PlayerData.Get(player)
	if profile then
		Net.event("WardrobeChanged"):FireClient(player, snapshot(profile))
	end
end

local function onGet(player: Player): any
	if not Net.allow(player, "GetWardrobe", Data.RatePerSecond) then
		return nil
	end
	local profile = PlayerData.Get(player)
	return if profile then snapshot(profile) else nil
end

local function onBuy(player: Player, id: any): (boolean, string?)
	if not Net.allow(player, "BuyWardrobe", Data.RatePerSecond) then
		return false, "RateLimited"
	end
	if type(id) ~= "string" or #id > 64 then
		return false, "BadArgs"
	end
	local wanted = Data.ById[id]
	if wanted and not wanted.setOnly and Math.DrawSignature(wanted, Data :: any) == nil then
		return false, "NoEffect" -- never take Scrap for a cosmetic that draws nothing (a data bug the spec also fails)
	end
	local reason: string? = nil
	local paid = 0
	local ok = PlayerData.Update(player, function(profile)
		local can, why = Math.CanBuy(BY_ID, profile.wardrobe.owned, profile.scrap, id, unlockedFor(profile))
		if not can then
			reason = why
			return
		end
		local item = BY_ID[id]
		profile.scrap -= item.scrap
		profile.wardrobe.owned[id] = true
		paid = item.scrap
	end)
	if not ok then
		return false, "NoProfile"
	end
	if reason then
		return false, reason
	end
	local profile = PlayerData.Get(player)
	if profile then
		Net.event("ScrapChanged"):FireClient(player, profile.scrap)
		Analytics.Event(player, AnalyticsData.Events.WardrobeBuy, paid, { id = id, slot = BY_ID[id].slot })
		Analytics.Economy(player, "Sink", paid, profile.scrap, "Wardrobe", AnalyticsData.Economy.Sinks.Wardrobe)
	end
	push(player)
	return true, nil
end

local function onEquip(player: Player, id: any, slot: any): (boolean, string?)
	if not Net.allow(player, "EquipWardrobe", Data.RatePerSecond) then
		return false, "RateLimited"
	end
	if (id ~= nil and (type(id) ~= "string" or #id > 64)) or (id == nil and (type(slot) ~= "string" or #slot > 32)) then
		return false, "BadArgs"
	end
	local reason: string? = nil
	local ok = PlayerData.Update(player, function(profile)
		local can, why = Math.Equip(BY_ID, profile.wardrobe, id, slot, unlockedFor(profile))
		if not can then
			reason = why
		end
	end)
	if not ok then
		return false, "NoProfile"
	end
	if reason then
		return false, reason
	end
	push(player)
	return true, nil
end

-- Re-sends the whole wardrobe state to its owner: Services/Mastery calls it after it writes a Set reward into profile.wardrobe.owned (inside its own
-- PlayerData.Update), so the Wardrobe screen and the camp ship follow what the server saved.
function Wardrobe.Push(player: Player)
	push(player)
end

function Wardrobe.Init()
	Net.event("WardrobeChanged")
	Net.event("ScrapChanged")
	Net.func("GetWardrobe").OnServerInvoke = onGet
	Net.func("BuyWardrobe").OnServerInvoke = onBuy
	Net.func("EquipWardrobe").OnServerInvoke = onEquip
	-- The unlock follows the ship: push the state when a commit finishes modules, so the Menu row appears the moment the first
	-- ship is whole and not on the next join (found in Studio, 2026-12-20).
	ShipCelebration.OnShipProgress(function(player)
		push(player)
	end)
end

return Wardrobe
