--!strict
-- ServerScriptService.Server.Services.ShipCelebration: tells one player their ship just became complete, so the client can
-- celebrate (UI/ShipCelebration). Behind data/Flags.ShipCelebration: with the flag off Init creates nothing and every call
-- returns at once. It grants nothing and changes no profile field: Economy (and /complete in Dev) commit the build first, then
-- call OnModulesCompleted with the modules that finished in that commit. A celebration fires only when this call finished
-- modules AND Shared/Economy.activeModuleIndex is now nil for that world (the same test Launch uses), so partial progress and
-- alien collection never trigger it. Dedupe is session memory (Shared/ShipCelebrationMath.Ledger, once per player and ship id),
-- not saved. The saved receipt (Decision B76, profile.shipCelebrated) covers the rest: the client acknowledges a presentation that
-- finished or was skipped (ShipCelebrated), and a join with a complete ship and no receipt (finished offline, or an interrupted
-- presentation) gets one non-blocking notice (ShipNotice, pulled by the client once its profile is in) and the receipt at once, so it
-- is said at most once. No reward, no currency. /celebrate (DevReplay) neither writes nor needs a receipt.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Flags = require(Shared.data.Flags)
local Economy = require(Shared.Economy)
local Net = require(Shared.Net)
local Place = require(Shared.Place)
local Data = require(Shared.data.ShipCelebration)
local Math = require(Shared.ShipCelebrationMath)
local PlayerData = require(script.Parent.PlayerData)

local ShipCelebration = {}

local ledger = Math.Ledger()
local listeners: { (player: Player, worldId: number) -> () } = {}

-- Runs `listener` after every commit that finished modules, whatever Flags.ShipCelebration says: a service whose state follows
-- the ship (the Wardrobe opens when the first ship is whole) pushes it then, instead of waiting for the next join.
function ShipCelebration.OnShipProgress(listener: (player: Player, worldId: number) -> ())
	table.insert(listeners, listener)
end

function ShipCelebration.OnModulesCompleted(player: Player, worldId: number, completed: { string })
	if #completed == 0 then
		return
	end
	for _, listener in ipairs(listeners) do
		task.spawn(listener, player, worldId)
	end
	if not Flags.ShipCelebration then
		return
	end
	local profile = PlayerData.Get(player)
	if not profile or Economy.activeModuleIndex(profile, worldId) ~= nil then
		return
	end
	local shipId = Math.ShipId(worldId)
	if ledger.Offer(player.UserId, shipId) then
		Net.event("ShipComplete"):FireClient(player, shipId, worldId)
	end
end

-- Dev (/celebrate): forget this ship so the next fire plays again, then fire for the current world.
function ShipCelebration.DevReplay(player: Player, worldId: number)
	if not Flags.ShipCelebration then
		return
	end
	local shipId = Math.ShipId(worldId)
	ledger.Reset(player.UserId, shipId)
	ledger.Offer(player.UserId, shipId)
	Net.event("ShipComplete"):FireClient(player, shipId, worldId, true) -- true: a replay, so the client's seen-before filter lets it through
end

-- Writes the receipt for this place's ship (the server's own record that the player was told).
local function writeReceipt(player: Player, shipId: string): boolean
	return PlayerData.Update(player, function(profile)
		profile.shipCelebrated[shipId] = true
	end)
end

-- ShipCelebrated(shipId) -> ok: the presentation finished or was skipped. Accepted only for this place's ship, and only when it really is
-- complete (the same test Launch uses).
local function onCelebrated(player: Player, shipId: any): boolean
	if not Net.allow(player, "ShipCelebrated", Data.ReceiptRatePerSecond) then
		return false
	end
	local profile = PlayerData.Get(player)
	if not profile or Place.IsHome() then
		return false
	end
	local worldId = Place.WorldId()
	if not Math.AcceptReceipt(worldId, shipId, Economy.activeModuleIndex(profile, worldId) == nil) then
		return false
	end
	return writeReceipt(player, shipId :: string)
end

-- ShipNotice() -> shipId?: the join-time pull. A complete ship with no receipt answers its id once and writes the receipt now.
local function onNotice(player: Player): string?
	if not Net.allow(player, "ShipNotice", Data.ReceiptRatePerSecond) then
		return nil
	end
	local profile = PlayerData.Get(player)
	if not profile or Place.IsHome() then
		return nil
	end
	local worldId = Place.WorldId()
	local shipId = Math.NoticeShip(worldId, Economy.activeModuleIndex(profile, worldId) == nil, profile.shipCelebrated)
	if shipId == nil or not writeReceipt(player, shipId) then
		return nil
	end
	ledger.Offer(player.UserId, shipId) -- a live completion this session cannot repeat what the notice just said
	return shipId
end

function ShipCelebration.Init()
	if not Flags.ShipCelebration then
		return
	end
	Net.event("ShipComplete")
	Net.func("ShipCelebrated").OnServerInvoke = onCelebrated
	Net.func("ShipNotice").OnServerInvoke = onNotice
	Players.PlayerRemoving:Connect(function(player: Player)
		ledger.Forget(player.UserId)
	end)
end

return ShipCelebration
