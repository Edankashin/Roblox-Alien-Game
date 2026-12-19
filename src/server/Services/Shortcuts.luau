--!strict
-- ServerScriptService.Server.Services.Shortcuts: the Power Node shortcuts of Neon Nexus (decision B67). Authority over which shortcuts a
-- player has switched on. B67 says a node opens its shortcut for that player "for the rest of the session", so the state is memory only
-- (a table per player, dropped when they leave): nothing is saved and the profile schema does not change. During a Power Surge (the
-- world's special weather) every shortcut counts as open for everyone. Switching a node on is free (B67 names no price), so nothing
-- here touches Scrap, catches or spawns. Only a world whose generated data lists Shortcuts uses it; elsewhere every call answers
-- NoShortcut.
--
-- Remotes: OpenShortcut(shortcutId) -> (ok, reason) validated by Shared/ShortcutMath.CanOpen; GetShortcuts() -> { ids } the caller has
-- opened (a late joiner or a rejoin asks once); ShortcutOpened(id) is pushed to the one player who opened it, never to the others.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)
local Place = require(Shared.Place)
local ShortcutData = require(Shared.data.Shortcuts)
local ShortcutMath = require(Shared.ShortcutMath)
local Types = require(Shared.types.Types)
local WorldGrid = require(Shared.WorldGrid)
local Flight = require(script.Parent.Parent.Flight)
local MoveGuard = require(script.Parent.Parent.MoveGuard)
local WorldClock = require(script.Parent.WorldClock)

local Shortcuts = {}

local REMOTE_RATE_PER_SECOND = 4

local byId: { [string]: Types.WorldShortcut } = {}
local opened: { [number]: { [string]: boolean } } = {} -- UserId -> shortcut ids switched on this session

local function surgeOn(): boolean
	return WorldClock.GetWeather() == WorldClock.GetSpecialWeather().id
end

local function rootPosition(player: Player): Vector3?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root.Position else nil
end

-- OpenShortcut(shortcutId) -> (ok, reason). Reasons: BadArgs, RateLimited, Dead, Moving (MoveGuard), NoShortcut (an id this world does not have), InFlight, AlreadyOpen, NoCharacter, TooFar.
local function onOpenShortcut(player: Player, shortcutId: any): (boolean, string?)
	if type(shortcutId) ~= "string" then
		return false, "BadArgs"
	end
	if not Net.allow(player, "OpenShortcut", REMOTE_RATE_PER_SECOND) then
		return false, "RateLimited"
	end
	local canAct, actReason = MoveGuard.CanAct(player) -- a node is opened by standing at it: not dead, not just teleported
	if not canAct then
		return false, actReason
	end
	local row = byId[shortcutId]
	local mine = opened[player.UserId]
	local at = rootPosition(player)
	local ok, reason = ShortcutMath.CanOpen({
		known = row ~= nil and mine ~= nil,
		inFlight = Flight.IsInFlight(player.UserId),
		distance = if at and row then ShortcutMath.FlatDistance(at.X, at.Z, row.nodeX, row.nodeZ) else nil,
		reach = ShortcutData.NodeRadiusStuds + ShortcutData.NodeSlackStuds,
		alreadyOpen = mine ~= nil and ShortcutMath.IsOpen(mine, shortcutId, surgeOn(), ShortcutData.SurgeOpensAll),
	})
	if not ok then
		return false, reason
	end
	(mine :: { [string]: boolean })[shortcutId] = true
	Net.event("ShortcutOpened"):FireClient(player, shortcutId)
	return true, nil
end

-- GetShortcuts() -> the ids this player has switched on (a Power Surge is the client's own read of the weather).
local function onGetShortcuts(player: Player): { string }
	local out: { string } = {}
	if not Net.allow(player, "GetShortcuts", REMOTE_RATE_PER_SECOND) then
		return out
	end
	for id in pairs(opened[player.UserId] or {}) do
		table.insert(out, id)
	end
	table.sort(out)
	return out
end

-- Whether a shortcut is open for a player right now (their own switch, or a Power Surge).
function Shortcuts.IsOpen(player: Player, shortcutId: string): boolean
	local mine = opened[player.UserId]
	return mine ~= nil and ShortcutMath.IsOpen(mine, shortcutId, surgeOn(), ShortcutData.SurgeOpensAll)
end

function Shortcuts.Init()
	Net.event("ShortcutOpened")
	local grid = WorldGrid.For(Place.WorldId())
	local list = if grid then grid.gen.Shortcuts else nil
	for _, row in ipairs(list or {}) do
		byId[row.id] = row
	end
	local function track(player: Player)
		if next(byId) ~= nil then -- only a world with shortcuts keeps a set per player
			opened[player.UserId] = {}
		end
	end
	for _, player in ipairs(Players:GetPlayers()) do
		track(player)
	end
	Players.PlayerAdded:Connect(track)
	Players.PlayerRemoving:Connect(function(player: Player)
		opened[player.UserId] = nil
	end)
	Net.func("OpenShortcut").OnServerInvoke = onOpenShortcut
	Net.func("GetShortcuts").OnServerInvoke = onGetShortcuts
end

return Shortcuts
