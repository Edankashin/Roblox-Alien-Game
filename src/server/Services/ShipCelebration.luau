--!strict
-- ServerScriptService.Server.Services.ShipCelebration: tells one player their ship just became complete, so the client can
-- celebrate (UI/ShipCelebration). Behind data/Flags.ShipCelebration: with the flag off Init creates nothing and every call
-- returns at once. It grants nothing and changes no profile field: Economy (and /complete in Dev) commit the build first, then
-- call OnModulesCompleted with the modules that finished in that commit. A celebration fires only when this call finished
-- modules AND Shared/Economy.activeModuleIndex is now nil for that world (the same test Launch uses), so partial progress and
-- alien collection never trigger it. Dedupe is session memory (Shared/ShipCelebrationMath.Ledger, once per player and ship id),
-- not saved: a rejoin after an interrupted presentation shows nothing (a persisted receipt would be needed for that).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Flags = require(Shared.data.Flags)
local Economy = require(Shared.Economy)
local Net = require(Shared.Net)
local Math = require(Shared.ShipCelebrationMath)
local PlayerData = require(script.Parent.PlayerData)

local ShipCelebration = {}

local ledger = Math.Ledger()

function ShipCelebration.OnModulesCompleted(player: Player, worldId: number, completed: { string })
	if not Flags.ShipCelebration or #completed == 0 then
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

function ShipCelebration.Init()
	if not Flags.ShipCelebration then
		return
	end
	Net.event("ShipComplete")
	Players.PlayerRemoving:Connect(function(player: Player)
		ledger.Forget(player.UserId)
	end)
end

return ShipCelebration
