--!strict
-- ServerScriptService.Server.Services.Mounts: the dedicated mount slot (decision B63, data/Mounts Slot). A mount here is
-- not a companion: riding it costs no companion slot. Every player earns the Starter mount when the Hull Frame finishes
-- (Economy calls OnModuleComplete; the v19 migration gives it to a profile that finished the Hull Frame already).
-- profile.mounts holds what is owned and the remembered pick (`active`); which mount is ridden right now is runtime state kept
-- by Companions (slotRiding), so the one CompanionsChanged snapshot carries it to every client and a rejoin starts on foot.
-- A slot mount and a companion mount are exclusive: SetSlotMount ends a companion ride first, and Companions.SetRiding
-- ends the slot mount. Shop reads Companions.SlotRiding for speed, hips and jump. Requires only PlayerData, Companions,
-- Analytics and shared code, so Economy can require it. The client renders and asks; it never decides who may ride.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.types.Types)
local MountsData = require(Shared.data.Mounts)
local AnalyticsData = require(Shared.data.Analytics)
local Net = require(Shared.Net)
local PlayerData = require(script.Parent.PlayerData)
local Analytics = require(script.Parent.Analytics)
local Companions = require(script.Parent.Companions)
local Flight = require(script.Parent.Parent.Flight)

local Mounts = {}

local REMOTE_RATE_PER_SECOND = 4 -- SetSlotMount calls per player per second

local function pushMounts(player: Player, profile: Types.Profile)
	Net.event("MountsChanged"):FireClient(player, profile.mounts)
end

-- Gives the player this slot mount. Idempotent: a second call changes nothing and fires no moment. The first time it saves
-- soon, pushes MountsChanged and fires MountGranted (the client's one-time grant moment). False for an unknown id or no profile.
function Mounts.Grant(player: Player, mountId: string): boolean
	if MountsData.Slot[mountId] == nil then
		return false
	end
	local first = false
	local ok = PlayerData.Update(player, function(profile)
		if not profile.mounts.owned[mountId] then
			profile.mounts.owned[mountId] = true
			first = true
		end
	end)
	if not ok then
		return false
	end
	local profile = PlayerData.Get(player)
	if first and profile then
		PlayerData.SaveSoon(player)
		Analytics.Event(player, AnalyticsData.Events.Mount, 1, { action = "grant", species = mountId, traversal = MountsData.Slot[mountId].traversal })
		pushMounts(player, profile)
		Net.event("MountGranted"):FireClient(player, mountId)
	end
	return true
end

-- Economy calls this for every module that finishes: each Slot row granted on that module is given.
function Mounts.OnModuleComplete(player: Player, moduleId: string)
	for id, row in pairs(MountsData.Slot) do
		if row.grantOnModule == moduleId then
			Mounts.Grant(player, id)
		end
	end
end

-- Rides the owned slot mount, or gets off with nil. Reasons: NoProfile, NotOwned, BadArgs (unknown id). The remote validates
-- the argument types and the rate limit; Dev may call this directly.
function Mounts.SetSlotMount(player: Player, mountId: string?): (boolean, string?)
	local profile = PlayerData.Get(player)
	if not profile then
		return false, "NoProfile"
	end
	if mountId == nil then
		local current = Companions.SlotRiding(player)
		if current ~= nil then
			Analytics.Event(player, AnalyticsData.Events.Mount, 1, { action = "dismount", species = current, traversal = MountsData.Slot[current].traversal })
			Companions.SetSlotRiding(player, nil)
		end
		return true, nil
	end
	local row = MountsData.Slot[mountId]
	if row == nil then
		return false, "BadArgs"
	end
	if not profile.mounts.owned[mountId] then
		return false, "NotOwned"
	end
	if Companions.SlotRiding(player) == mountId then
		return true, nil
	end
	Companions.SetRiding(player, nil) -- a companion ride ends first
	PlayerData.Update(player, function(p)
		p.mounts.active = mountId
	end)
	Analytics.Event(player, AnalyticsData.Events.Mount, 1, { action = "mount", species = mountId, traversal = row.traversal })
	Companions.SetSlotRiding(player, mountId)
	pushMounts(player, profile)
	return true, nil
end

-- SetSlotMount(mountId | nil) -> (ok, reason). Reasons: BadArgs, RateLimited, InFlight, NoProfile, NotOwned (an id the profile does not hold is refused here, never granted).
local function onSetSlotMount(player: Player, mountId: any): (boolean, string?)
	if mountId ~= nil and type(mountId) ~= "string" then
		return false, "BadArgs"
	end
	if not Net.allow(player, "SetSlotMount", REMOTE_RATE_PER_SECOND) then
		return false, "RateLimited"
	end
	if mountId ~= nil and Flight.IsInFlight(player.UserId) then
		return false, "InFlight" -- no new ride while the ship lifts off (getting off stays allowed)
	end
	return Mounts.SetSlotMount(player, mountId)
end

function Mounts.Init()
	Net.event("MountsChanged")
	Net.event("MountGranted")
	Net.func("SetSlotMount").OnServerInvoke = onSetSlotMount
end

function Mounts.Start()
	-- The profile's mounts reach the client at load (a client not listening yet reads them from the join payload).
	PlayerData.OnLoaded(function(player: Player, profile: Types.Profile)
		pushMounts(player, profile)
	end)
	for _, player in ipairs(Players:GetPlayers()) do
		local profile = PlayerData.Get(player)
		if profile then
			pushMounts(player, profile)
		end
	end
end

return Mounts
