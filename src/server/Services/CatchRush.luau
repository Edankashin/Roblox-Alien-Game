--!strict
-- ServerScriptService.Server.Services.CatchRush: the Catch Rush on a fixed server clock.
-- A round starts at every multiple of CatchRushData.IntervalSeconds of os.time() (the wall clock, shared
-- by every server, like the Meteor Shower in Events) and runs for CatchRushData.DurationSeconds, so the
-- state of the round needs no save: it is a pure function of the time. While a round runs every wild
-- catch counts (Catching calls CatchRush.OnCatch beside Leaderboard.OnCatch; eggs and shop aliens do
-- not). When SkipDuringShower is set and a Meteor Shower is running at the moment a round would start,
-- that round is skipped and the slot stays inactive (a server that boots mid-slot decides at boot).
-- Ranking: every player with at least MinCatches, by catches descending, then by who reached that count
-- first (TieBreak "earliest", an os.clock() stamp taken at each catch; Shared/RushMath.Rank). Counts are keyed by user id and
-- live in memory for the one round only, cleared at its end. A player who leaves mid-round KEEPS their tally
-- and their place: a rejoin in the same server continues the same count (never a fresh one), and at the end the places are
-- worked out over everyone who qualified (at least MinCatches catches; no catch, no prize, not even Participation).
-- A leaver's prize (a ranked player not in the server at settle) goes to the durable reward inbox (Services/RewardInbox: its own
-- DataStore, one key per user id, an entry per round with a unique key and an expiry). The player's own server, wherever they are
-- or whenever they next join, credits it into their profile exactly once (the claim is recorded in the profile in the same step as
-- the credit) and then tells their client the result. No server memory holds a prize, so a shutdown or a player in another server
-- loses nothing. A present player whose grant is refused (no profile yet) goes to the inbox the same way.
-- A server that shuts down while a round runs settles it early (settleForShutdown): the ranking at that moment pays as normal once
-- the round has run ShutdownMinSeconds, otherwise everyone ranked gets Participation (RushMath.ShutdownRank). The tallies live in
-- memory only, so the alternative (leave it pending) would lose every catch of the round with the server; nobody can force a
-- shutdown, so the early rule cannot be farmed. Present players are credited before their leave save starts (PlayerData's
-- OnReleasing hook runs first), the away ones are written to the inbox inside BindToClose, which waits for those writes.
-- At the end the ranked players present are paid through Gifts.GrantRewards (Rewards by rank up to TopCount,
-- Participation for the rest), each player present hears CatchRushResult, the winner is announced to
-- everyone through the Announcement event (kind "rush"), and Analytics gets a CatchRush event per ranked
-- player plus the Scrap paid as economy source Rush (GrantRewards reports nothing itself, so no double count).
-- Clients hear CatchRushChanged (FireAllClients) at every start and end, every PushSeconds while a round
-- runs or is within WarnSeconds of starting, and on every count change while it runs (at most one push a
-- second), and a late joiner asks GetCatchRush once; that reply also carries the asker's own row when
-- they have catches outside the top. The client only renders.
-- CatchRush.Force and CatchRush.ForceNext (Studio commands, guarded by Dev) override the clock like
-- Events.Force and Events.ForceNext: a forced round runs DurationSeconds from now; a forced end settles
-- the round at once and mutes the clock's own round until it would have ended.
--
-- Requires run one way: this module requires Gifts, Events, Analytics, PlayerData, Net and shared data.
-- Catching requires this module; nothing Gifts requires comes back here.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.types.Types)
local Config = require(Shared.data.Config)
local Data = require(Shared.data.CatchRush)
local AnalyticsData = require(Shared.data.Analytics)
local Net = require(Shared.Net)
local RushMath = require(Shared.RushMath)
local RushPayKey = require(Shared.RushPayKey)
local InboxData = require(Shared.data.RewardInbox)
local Place = require(Shared.Place)
local Flags = require(Shared.data.Flags)
local TutorialData = require(Shared.data.Tutorial)
local OnboardingData = require(Shared.data.Onboarding) -- Round 19C (Flags.Round19C): the Catch Rush unlock
local OnboardingMath = require(Shared.OnboardingMath)
local PlayerData = require(script.Parent.PlayerData)
local Analytics = require(script.Parent.Analytics)
local Events = require(script.Parent.Events)
local Gifts = require(script.Parent.Gifts)
local RewardInbox = require(script.Parent.RewardInbox)

local CatchRush = {}

type Clock = { active: boolean, secondsLeft: number, nextInSeconds: number }
type Tally = { name: string, catches: number, reachedAt: number } -- reachedAt: os.clock() when the count last went up; name: last display name seen

local SNAPSHOT_RATE_PER_SECOND = 2 -- GetCatchRush calls per player per second
local TICK_SECONDS = 1 -- how often the loop looks at the clock; a start or end is seen within this
local COUNT_PUSH_GAP_SECONDS = 1 -- a count change reaches clients at most this often
local SLOTS_AHEAD = 3 -- how many slots secondsToNextRun looks past the current one for a round that will run

local counts: { [number]: Tally } = {} -- this round's catches by user id; a leaver's tally stays until the round ends
local settleSerial = 0 -- rounds this server has settled; part of every inbox key, so two settles in one second never share a key
local shutdownDone = false -- settleForShutdown ran: this server is closing and takes no more rounds
local wasActive = false -- the last state the loop acted on
local dirty = false -- a count changed since the last broadcast
local lastPush = 0 -- os.clock() of the last CatchRushChanged broadcast
local forcedEndsAt: number? = nil -- os.time() a forced round ends (CatchRush.Force); beats the clock while in the future
local mutedUntil: number? = nil -- os.time() until which the clock's own round is ignored (a forced end)
local forcedStartAt: number? = nil -- os.time() a forced round starts (CatchRush.ForceNext); it then runs its normal length
local decidedSlot: number? = nil -- os.time() start of the clock slot whose run-or-skip was decided
local slotRuns = false -- that decision: true runs the round, false skips it for a shower

-- Clock maths -------------------------------------------------------------
-- phase = seconds since the most recent start (os.time() modulo the interval). A round is active for the
-- first DurationSeconds of every interval unless its slot was skipped; the next start is interval - phase
-- away, or one interval further when a Meteor Shower will take that slot (secondsToNextRun). Expired
-- overrides are simply ignored here, so nothing needs clearing.

-- Whether the slot that began at `start` runs. Decided once, the first time the slot is looked at (the
-- loop looks every second, so on a running server that is its start), and then kept for the whole slot.
local function slotIsRun(start: number): boolean
	if decidedSlot ~= start then
		decidedSlot = start
		slotRuns = not (Data.SkipDuringShower and Events.IsShowerActive())
	end
	return slotRuns
end

-- Seconds from `now` (which is `p` seconds into its slot) to the next round that will actually run: the next slot
-- start, or the one after it when SkipDuringShower will skip that round because a Meteor Shower starts at the same
-- moment (the shower clock is a pure function of the time, so the skip is known ahead; Dev overrides are not). The
-- chip and the "What's on" card count to this, so neither promises a round that then does not happen.
local function secondsToNextRun(now: number, p: number): number
	local slot = now - p
	for _ = 1, SLOTS_AHEAD do
		slot += Data.IntervalSeconds
		if not (Data.SkipDuringShower and Events.ClockShowerAt(slot)) then
			break
		end
	end
	return slot - now
end

local function readClock(): Clock
	local now = os.time()
	local forcedStart = forcedStartAt
	if forcedStart then
		if now < forcedStart then
			return { active = false, secondsLeft = 0, nextInSeconds = forcedStart - now }
		elseif now < forcedStart + Data.DurationSeconds then
			return { active = true, secondsLeft = forcedStart + Data.DurationSeconds - now, nextInSeconds = 0 }
		end
		forcedStartAt = nil -- ran its course; the clock takes over again
	end
	local forcedEnd = forcedEndsAt
	if forcedEnd and now < forcedEnd then
		return { active = true, secondsLeft = forcedEnd - now, nextInSeconds = 0 }
	end
	local p = now % Data.IntervalSeconds
	local active = p < Data.DurationSeconds and slotIsRun(now - p)
	local muted = mutedUntil
	if muted and now < muted then
		active = false
	end
	return {
		active = active,
		secondsLeft = if active then Data.DurationSeconds - p else 0,
		nextInSeconds = if active then 0 else secondsToNextRun(now, p),
	}
end

-- Round 19C: the introductory restriction ----------------------------------
-- Under Flags.Round19C a player takes part (their catches count, a prize can be owed) only after the first ship repair is COMPLETED. It is
-- derived from the profile, never saved: a completed module, a launched world or a finished tutorial all read as eligible, so no existing
-- player loses it. It is judged at the catch (OnCatch) and never at the payout: a tally that exists is always paid (RushMath.Route).
local function restrictionOn(): boolean
	return Flags.Round19C and Flags.Round19B
end

local function eligible(player: Player): boolean
	if not restrictionOn() then
		return true
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return false
	end
	local completed = 0
	for _, world in pairs(profile.modules) do
		for _, state in pairs(world) do
			if state.completedAt ~= nil then
				completed += 1
			end
		end
	end
	return OnboardingMath.RushEligible(true, completed, #profile.world.unlocked, profile.tutorialStep, #TutorialData.Steps)
end

-- The player attribute the HUD reads to say, in one keyed line, that the Rush unlocks after the first repair. Refreshed at every broadcast
-- (start, end, every PushSeconds) and at load, so a repair that completes unlocks it within one push.
local function markLock(player: Player)
	local locked = restrictionOn() and not eligible(player)
	if (player:GetAttribute(OnboardingData.Round19C.Rush.LockedAttribute) == true) ~= locked then
		player:SetAttribute(OnboardingData.Round19C.Rush.LockedAttribute, locked)
	end
end

-- Counts and ranking ------------------------------------------------------

-- Every player with at least MinCatches, best first (RushMath.Rank), present or not.
local function ranked(): { RushMath.Tally }
	local list: { RushMath.Tally } = {}
	for userId, tally in pairs(counts) do
		table.insert(list, { userId = userId, name = tally.name, catches = tally.catches, reachedAt = tally.reachedAt })
	end
	return RushMath.Rank(list, Data.MinCatches)
end

local function rowOf(userId: number, name: string, catches: number): Types.CatchRushRow
	return { userId = userId, name = name, catches = catches }
end

-- The state a client renders: the clock plus the top TopCount rows and, for a late joiner (`asker`), their
-- own row after them when they have catches and are outside the top.
local function buildState(clock: Clock, asker: Player?): Types.CatchRushState
	local rows: { Types.CatchRushRow } = {}
	local askerInTop = false
	for index, entry in ipairs(ranked()) do
		if index > Data.TopCount then
			break
		end
		table.insert(rows, rowOf(entry.userId, entry.name, entry.catches))
		if asker and entry.userId == asker.UserId then
			askerInTop = true
		end
	end
	if asker and not askerInTop then
		local tally = counts[asker.UserId]
		if tally and tally.catches > 0 then
			table.insert(rows, rowOf(asker.UserId, asker.DisplayName, tally.catches))
		end
	end
	return { active = clock.active, secondsLeft = clock.secondsLeft, nextInSeconds = clock.nextInSeconds, rows = rows }
end

local function broadcast(clock: Clock)
	if restrictionOn() then
		for _, player in ipairs(Players:GetPlayers()) do
			markLock(player)
		end
	end
	Net.event("CatchRushChanged"):FireAllClients(buildState(clock, nil))
	lastPush = os.clock()
	dirty = false
end

-- The end of a round ------------------------------------------------------

-- The rewards of a place: Rewards[rank] up to TopCount, Participation for any other ranked place.
local function rewardsFor(rank: number): { any }
	local granted = if rank <= Data.TopCount then Data.Rewards[rank] else nil
	return granted or Data.Participation
end

-- Reports a settled prize that is now in the profile: the Analytics rows and the client's result.
local function report(player: Player, catches: number, rank: number, rewards: { any })
	local scrap = 0
	for _, reward in ipairs(rewards) do
		if reward.kind == "scrap" then
			scrap += reward.amount
		end
	end
	local live = PlayerData.Get(player)
	if scrap > 0 and live then
		Analytics.Economy(player, "Source", scrap, live.scrap, "Gameplay", AnalyticsData.Economy.Sources.Rush)
	end
	if rank >= 1 then
		Analytics.Event(player, AnalyticsData.Events.CatchRush, catches, { rank = tostring(rank) })
	end
	local result: Types.CatchRushResult = { rank = rank, catches = catches, rewards = rewards }
	Net.event("CatchRushResult"):FireClient(player, result)
end

-- A ranked player's prize into the durable inbox (they are away, or their grant was refused). Yields.
local function toInbox(userId: number, rank: number, catches: number, key: string)
	RewardInbox.Deposit(userId, key, { rewards = rewardsFor(rank), reason = "rush", rank = rank, catches = catches })
end

local function nextKey(settledAt: number): string
	settleSerial += 1
	return RushPayKey.Key(settledAt, game.JobId) .. ":" .. tostring(settleSerial)
end

-- Pay and tell one player present. `rank` is 0 for anyone not ranked (nothing paid). A refused grant goes to the inbox, and the
-- result reaches the client when that entry is applied.
local function settlePlayer(player: Player, catches: number, rank: number, key: string)
	if rank >= 1 then
		local rewards = rewardsFor(rank)
		local granted = Gifts.GrantRewards(player, rewards)
		if RushMath.Route(rank, true, granted) == "paid" then
			report(player, catches, rank, rewards)
		else
			toInbox(player.UserId, rank, catches, key .. ":" .. tostring(player.UserId))
		end
		return
	end
	report(player, catches, 0, {})
end

-- The round is over: rank, pay, tell everyone, clear. The table is taken and cleared first so nothing
-- below can see a half-settled round, and each player is settled in a thread of their own so one failing
-- grant cannot stall the clock or the other players.
local function settle()
	local order = ranked()
	local tallies = counts
	counts = {} -- taken and cleared first, as before: the table is empty once the round is over, and nothing can pay twice
	local rankOf: { [number]: number } = {}
	for index, entry in ipairs(order) do
		rankOf[entry.userId] = index
	end
	local winner = order[1]
	if winner then
		local note: Types.Announcement = {
			kind = "rush",
			playerName = winner.name,
			species = "",
			tier = "Common",
			overlay = "None",
			catches = winner.catches,
		}
		Net.event("Announcement"):FireAllClients(note)
	end
	local now = os.time()
	local key = nextKey(now)
	local present: { [number]: boolean } = {}
	for _, player in ipairs(Players:GetPlayers()) do
		present[player.UserId] = true
		local tally = tallies[player.UserId]
		task.spawn(settlePlayer, player, if tally then tally.catches else 0, rankOf[player.UserId] or 0, key)
	end
	-- Ranked players who are away: durable inbox, credited by whichever server holds them next.
	for _, entry in ipairs(order) do
		if not present[entry.userId] then
			task.spawn(toInbox, entry.userId, rankOf[entry.userId], entry.catches, key .. ":" .. tostring(entry.userId))
		end
	end
end

-- The server is closing (BindToClose, or the first leave save of a shutdown): settle a running round now. No yield until every
-- present player has their prize in their profile (their leave save writes it), then the away ones are written to the inbox in
-- threads that BindToClose waits for (RewardInbox.Flush). Once only.
local function settleForShutdown()
	if shutdownDone then
		return
	end
	shutdownDone = true
	local clock = readClock()
	local round = wasActive
	wasActive = false
	local tallies = counts
	counts = {}
	if not round then
		return
	end
	local elapsed = if clock.active then Data.DurationSeconds - clock.secondsLeft else Data.DurationSeconds
	local list: { RushMath.Tally } = {}
	for userId, tally in pairs(tallies) do
		table.insert(list, { userId = userId, name = tally.name, catches = tally.catches, reachedAt = tally.reachedAt })
	end
	local order = RushMath.Rank(list, Data.MinCatches)
	local now = os.time()
	local key = nextKey(now)
	for index, entry in ipairs(order) do
		local rank = RushMath.ShutdownRank(index, elapsed, Data.ShutdownMinSeconds, Data.TopCount)
		local player = Players:GetPlayerByUserId(entry.userId)
		if player then
			task.spawn(settlePlayer, player, entry.catches, rank, key)
		else
			task.spawn(toInbox, entry.userId, rank, entry.catches, key .. ":" .. tostring(entry.userId))
		end
	end
end

-- The loop ----------------------------------------------------------------

local function tick()
	if shutdownDone then
		return
	end
	local clock = readClock()
	if clock.active ~= wasActive then
		wasActive = clock.active
		if clock.active then
			counts = {} -- a fresh round
		else
			settle()
		end
		broadcast(clock)
		return
	end
	local gap = os.clock() - lastPush
	local watching = clock.active or clock.nextInSeconds <= Data.WarnSeconds
	if (watching and gap >= Data.PushSeconds) or (clock.active and dirty and gap >= COUNT_PUSH_GAP_SECONDS) then
		broadcast(clock)
	end
end

-- Remotes ----------------------------------------------------------------

-- GetCatchRush() -> CatchRushState. The round for a late joiner, with their own row when they are outside
-- the top; nil only when rate limited.
local function onGetCatchRush(player: Player): Types.CatchRushState?
	if not Net.allow(player, "GetCatchRush", SNAPSHOT_RATE_PER_SECOND) then
		return nil
	end
	return buildState(readClock(), player)
end

-- Public API -------------------------------------------------------------

-- One wild catch by `player`. Counts only while a round is active; the clock is looked at first so a
-- catch in the first or last moments of a round lands on the right side of it.
function CatchRush.OnCatch(player: Player)
	tick()
	if not wasActive then
		return
	end
	if not eligible(player) then
		markLock(player) -- Round 19C: before the first repair a catch pays its normal Scrap only (Economy), and no Rush tally starts
		return
	end
	local tally = counts[player.UserId]
	if tally then
		tally.catches += 1
		tally.reachedAt = os.clock()
		tally.name = player.DisplayName
	else
		counts[player.UserId] = { name = player.DisplayName, catches = 1, reachedAt = os.clock() }
	end
	dirty = true
	if os.clock() - lastPush >= COUNT_PUSH_GAP_SECONDS then
		broadcast(readClock())
	end
end

-- The round right now, computed from os.time(): active, secondsLeft (0 when not active), nextInSeconds
-- to the next start (0 while active) and the top rows so far.
function CatchRush.GetState(): Types.CatchRushState
	if Place.IsHome() then
		return { active = false, secondsLeft = 0, nextInSeconds = 0, rows = {} } -- no rounds at home: the clock's slot is not a round here
	end
	return buildState(readClock(), nil)
end


-- Developer override (Studio commands): true starts a round now that ends DurationSeconds later (a
-- running one is extended to that); false ends the current round now, whether forced or from the clock
-- (it is settled and paid at once), and mutes the clock's own round until the moment it would have ended.
function CatchRush.Force(active: boolean)
	local now = os.time()
	forcedStartAt = nil
	if active then
		forcedEndsAt = now + Data.DurationSeconds
		mutedUntil = nil
	else
		forcedEndsAt = nil
		local p = now % Data.IntervalSeconds
		if p < Data.DurationSeconds then
			mutedUntil = now + (Data.DurationSeconds - p)
		end
	end
	tick()
end

-- Developer override: the next round starts `seconds` from now (so the countdown chip and its pushes can
-- be seen without waiting for the next mark) and then runs its normal length. The clock is pushed at once, even
-- when the start is beyond the warning window, so the "What's on" card counts to the forced start.
function CatchRush.ForceNext(seconds: number)
	forcedEndsAt = nil
	forcedStartAt = os.time() + math.max(1, math.floor(seconds))
	tick()
	broadcast(readClock())
end

function CatchRush.Init()
	Net.event("CatchRushChanged")
	Net.event("CatchRushResult")
	Net.func("GetCatchRush").OnServerInvoke = onGetCatchRush
	if restrictionOn() then
		PlayerData.OnLoaded(function(player: Player, _profile: Types.Profile)
			markLock(player)
		end)
	end
	-- A leaver keeps their tally (see the header), so nothing is dropped on PlayerRemoving. Prizes for players who were away at
	-- settle arrive through the reward inbox: when RewardInbox credits one of ours, this reports it and tells the client.
	RewardInbox.OnApplied(function(player: Player, entry)
		if entry.reason == "rush" then
			report(player, entry.catches, entry.rank, entry.rewards)
		end
	end)
	-- A shutdown: the first leave save settles a running round before any profile is written (PlayerData runs this first).
	PlayerData.OnReleasing(function(_player: Player)
		if PlayerData.IsShuttingDown() then
			settleForShutdown()
		end
	end)
end

function CatchRush.Start()
	-- No rounds on the home planet: nothing spawns there, so nothing could be caught.
	if Place.IsHome() then
		print(("[%s] CatchRush: none on world %d (nothing spawns at home)"):format(Config.WorkingTitle, Place.WorldId()))
		return
	end
	-- A server that boots mid-round joins it at once (with empty counts); otherwise the loop sees the next start.
	local clock = readClock()
	wasActive = clock.active
	lastPush = os.clock()

	game:BindToClose(function()
		settleForShutdown()
		RewardInbox.Flush(InboxData.ShutdownWaitSeconds)
	end)

	if restrictionOn() then
		-- a completed repair (or a tutorial step that unlocks the Rush) clears the lock within a second: only players still locked are re-read
		task.spawn(function()
			while true do
				task.wait(TICK_SECONDS)
				for _, player in ipairs(Players:GetPlayers()) do
					if player:GetAttribute(OnboardingData.Round19C.Rush.LockedAttribute) ~= false then
						markLock(player)
					end
				end
			end
		end)
	end
	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			tick()
		end
	end)

	if clock.active then
		print(("[%s] CatchRush: round active now, %ds left; every %ss for %ss"):format(
			Config.WorkingTitle,
			clock.secondsLeft,
			tostring(Data.IntervalSeconds),
			tostring(Data.DurationSeconds)
		))
	else
		print(("[%s] CatchRush: every %ss for %ss, next start in %ds"):format(
			Config.WorkingTitle,
			tostring(Data.IntervalSeconds),
			tostring(Data.DurationSeconds),
			clock.nextInSeconds
		))
	end
end

return CatchRush
