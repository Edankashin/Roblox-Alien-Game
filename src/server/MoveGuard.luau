--!strict
-- ServerScriptService.Server.MoveGuard: the server's own check on where a character is. Distance checks (a catch start, a material
-- pickup, a Peddler buy) read HumanoidRootPart.Position, which the client replicates, so a client that sets its own CFrame next to a
-- far node, alien or the Peddler would pass them (Fake-Player-QA rounds 2 and 4). This service samples every character's root at a
-- steady rate (data/MoveGuard.SampleSeconds) and runs Shared/MoveMath on each step: a move no legitimate speed explains (walking with
-- the best gear, mount and speed power-up, a hover train deck, a glide, a fall, plus latency slack) is a "jump". After a jump,
-- IsTrusted answers false for data/MoveGuard.RefuseSeconds and position-dependent actions answer "Moving". A flag is logged (a warn
-- and the SuspectMove analytics event, like Catching's SuspectTiming); nobody is kicked, because a false flag must only cost a few
-- seconds of refused taps.
-- Server-made moves are not jumps: a respawn is allowed for RespawnAllowSeconds automatically, a flight (Flight.IsInFlight) pauses the
-- check and gets FlightGraceSeconds after it, and any service that PivotTos a character calls MoveGuard.Allow(player, seconds) first.
-- A plain service: it requires Flight, Analytics and shared code only, so Catching, Materials, Shortcuts and Peddler may require it.
-- Registration (server/init.server.luau): add "MoveGuard" to ORDER right after "Analytics" (Init connects the players; Start runs the loop).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.data.Config)
local Data = require(Shared.data.MoveGuard)
local Gear = require(Shared.data.Gear)
local MountsData = require(Shared.data.Mounts)
local PowerUps = require(Shared.data.PowerUps)
local HoverTrainData = require(Shared.data.HoverTrain)
local MoveMath = require(Shared.MoveMath)
local Flight = require(script.Parent.Flight)
local Analytics = require(script.Parent.Services.Analytics)

local MoveGuard = {}

type Tracked = {
	state: MoveMath.State?, -- nil until the first sample of a character
	untrustedUntil: number, -- os.clock()
	flags: number,
	lastFlagAt: number?, -- os.clock() of the previous flag
	wasInFlight: boolean,
	pendingAllow: number, -- seconds to allow from the next sample (set before a character exists)
}

local tracked: { [number]: Tracked } = {}

-- The limits come from the game's own tables, once.
local function buildLimits(): MoveMath.Limits
	local gear: { number } = {}
	for _, id in ipairs({ "Boots", "Hoverboard", "Glider", "JetBoost" }) do
		local row = (Gear :: any)[id]
		if row then
			table.insert(gear, row.speedMultiplier)
		end
	end
	local mounts: { number } = {}
	for _, tierSpeed in pairs(MountsData.SpeedByTier) do
		local best = 1
		for _, traversal in pairs(MountsData.Traversals) do
			best = math.max(best, traversal.speedScale)
		end
		table.insert(mounts, tierSpeed * best)
	end
	for _, mount in pairs(MountsData.Slot) do
		table.insert(mounts, mount.speed * (MountsData.Traversals[mount.traversal] or { speedScale = 1 }).speedScale)
	end
	local buff = 1
	for _, row in pairs(PowerUps) do
		if type(row) == "table" and row.effect == "speed" then
			buff = math.max(buff, 1 + row.value)
		end
	end
	return {
		maxHorizontal = MoveMath.MaxHorizontal({
			baseWalk = Gear.BaseWalkSpeed,
			gearMultipliers = gear,
			mountMultipliers = mounts,
			buffMultiplier = buff,
			trainSpeed = HoverTrainData.SpeedStudsPerSecond,
			glideSpeed = Data.GlideStudsPerSecond,
			headroom = Data.SpeedHeadroom,
		}),
		maxRise = Data.MaxRiseStudsPerSecond,
		maxFall = Data.MaxFallStudsPerSecond,
		slackSeconds = Data.SlackSeconds,
		fixedSlackStuds = Data.FixedSlackStuds,
	}
end

local limits: MoveMath.Limits = buildLimits()

local function trackFor(userId: number): Tracked
	local t = tracked[userId]
	if not t then
		t = { state = nil, untrustedUntil = 0, flags = 0, lastFlagAt = nil, wasInFlight = false, pendingAllow = 0 }
		tracked[userId] = t
	end
	return t
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

-- A server-made move is coming (a PivotTo, a teleport within the place): nothing flags for `seconds` (default RespawnAllowSeconds).
-- Call it BEFORE the move.
function MoveGuard.Allow(player: Player, seconds: number?)
	local t = trackFor(player.UserId)
	local s = seconds or Data.RespawnAllowSeconds
	if t.state then
		MoveMath.Allow(t.state, os.clock(), s)
	end
	t.pendingAllow = math.max(t.pendingAllow, s)
end

-- Whether position-dependent actions may trust this player's position right now (false for RefuseSeconds after a flagged jump).
function MoveGuard.IsTrusted(player: Player): boolean
	local t = tracked[player.UserId]
	return t == nil or os.clock() >= t.untrustedUntil
end

-- Whether the player is alive (a Humanoid above 0 Health). A dead character's replicated position is stale and may not act.
function MoveGuard.IsAlive(player: Player): boolean
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	return humanoid ~= nil and humanoid.Health > 0
end


local function flag(player: Player, t: Tracked, excess: number)
	t.flags += 1
	local now = os.clock()
	local refuse = MoveMath.RefuseSeconds(excess, if t.lastFlagAt then now - t.lastFlagAt else nil, Data.SoftExcessStuds, Data.SoftRefuseSeconds, Data.RefuseSeconds, Data.EscalateWindowSeconds)
	t.lastFlagAt = now
	t.untrustedUntil = now + refuse
	Analytics.Event(player, Data.SuspectEvent, math.floor(excess), { kind = "jump" })
	if t.flags == 1 or t.flags % Data.WarnEveryFlags == 0 then
		warn(("[%s] MoveGuard: %s moved %d studs more than any legitimate speed allows (%d flags; position actions refused for %d s, nothing else)"):format(Config.WorkingTitle, player.Name, math.floor(excess), t.flags, refuse))
	end
end

local function sample(player: Player)
	local t = trackFor(player.UserId)
	local inFlight = Flight.IsInFlight(player.UserId)
	local clock = os.clock()
	if inFlight then
		t.wasInFlight = true
		t.state = nil -- restart tracking when the flight ends
		return
	end
	if t.wasInFlight then
		t.wasInFlight = false
		t.pendingAllow = math.max(t.pendingAllow, Data.FlightGraceSeconds)
	end
	local root = rootOf(player)
	if not root then
		t.state = nil
		return
	end
	local p = root.Position
	local existing = t.state
	if not existing then
		local fresh = MoveMath.NewState(p.X, p.Y, p.Z, clock, limits)
		t.state = fresh
		if t.pendingAllow > 0 then
			MoveMath.Allow(fresh, clock, t.pendingAllow)
			t.pendingAllow = 0
		end
		return
	end
	local state: MoveMath.State = existing
	if t.pendingAllow > 0 then
		MoveMath.Allow(state, clock, t.pendingAllow)
		t.pendingAllow = 0
	end
	local jumped, excess = MoveMath.Step(state, p.X, p.Y, p.Z, clock, limits)
	if jumped then
		flag(player, t, excess)
	end
end

-- The one gate for a position-dependent action: (true, nil), or (false, "Dead") / (false, "Moving"). Callers return the reason as is.
-- It samples the character first (review R5): without that, a client that sets its CFrame beside a target and fires the remote in
-- the same frame is judged only at the next Heartbeat sample, after the handler has already read the new position.
function MoveGuard.CanAct(player: Player): (boolean, string?)
	if not MoveGuard.IsAlive(player) then
		return false, "Dead"
	end
	sample(player)
	if not MoveGuard.IsTrusted(player) then
		return false, "Moving"
	end
	return true, nil
end

function MoveGuard.Init()
	local function watch(player: Player)
		local t = trackFor(player.UserId)
		player.CharacterAdded:Connect(function()
			t.state = nil -- the new character starts at the spawn: a respawn is not a jump
			t.pendingAllow = math.max(t.pendingAllow, Data.RespawnAllowSeconds)
		end)
	end
	for _, player in ipairs(Players:GetPlayers()) do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player: Player)
		tracked[player.UserId] = nil
	end)
end

function MoveGuard.Start()
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < Data.SampleSeconds then
			return
		end
		elapsed = 0
		for _, player in ipairs(Players:GetPlayers()) do
			sample(player)
		end
	end)
end

return MoveGuard
