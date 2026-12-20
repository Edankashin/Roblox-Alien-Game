--!strict
-- ServerScriptService.Server.Services.RewardInbox: prizes earned in a server the player had already left, kept durably until the
-- player's own server moves them into the profile. The Catch Rush settles in the server a round ran in; a leaver may by then be
-- in another server (their save is locked there, so a write to it is refused), offline, or never come back to this one. A direct
-- profile write cannot be made safe in those cases, so the prize goes to its own DataStore ("RewardInbox", one key per user id,
-- UpdateAsync, entries with a unique key and an expiry; shared/RewardInboxMath). It needs no session lock: two servers can deposit
-- to one key and UpdateAsync serialises them.
-- Drain: when a player's profile loads (after DrainDelaySeconds) and every PollSeconds for every player present, the server reads
-- the key; each live entry is CLAIMED in the profile (shop.receipts "inbox:<key>", in the same step as the credit, no yield
-- between), credited through Gifts.GrantRewards, the profile is saved (SaveNow), and only then are the entries removed from the
-- inbox. A crash between the save and the removal re-reads the entry, finds its claim in the profile and removes it without
-- paying; a crash before the save re-pays from the inbox. So a prize applies exactly once and is never lost to either.
-- A deposit that fails (store error, throttle) is queued in memory and retried every RetryQueueSeconds; BindToClose waits for
-- deposits still writing and tries the queue once more (Flush). Studio without API access keeps the inbox in memory (a player
-- who rejoins the same server still drains it).
-- Requires PlayerData, Gifts, Analytics, shared code. Nothing Gifts requires comes back here; CatchRush requires this module.
-- Registration: a Service (Init/Start); it is not in server/init.server.luau ORDER, so it starts in the alphabetical tail after Dev,
-- which is fine: its PlayerData.OnLoaded hook only schedules the drain, and CatchRush (in ORDER) requires it directly.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.types.Types)
local Config = require(Shared.data.Config)
local Data = require(Shared.data.RewardInbox)
local Math = require(Shared.RewardInboxMath)
local SaveRetry = require(Shared.SaveRetry)
local PlayerData = require(script.Parent.PlayerData)
local Gifts = require(script.Parent.Gifts)

local RewardInbox = {}

export type Prize = { rewards: { Math.Reward }, reason: string, rank: number, catches: number }
type Queued = { userId: number, key: string, prize: Prize, at: number }

local store: DataStore? = nil
local memory: { [number]: Math.Inbox } = {} -- the inbox of a memory-only (Studio) server
local queue: { Queued } = {} -- deposits that did not land yet
local writing = 0 -- deposits (and queue retries) inside a DataStore call right now
local draining: { [number]: boolean } = {}
local listeners: { (Player, Math.Entry) -> () } = {}
local shuttingDown = false

local function storeKey(userId: number): string
	return Data.KeyPrefix .. tostring(userId)
end

local function entryOf(prize: Prize, now: number): Math.Entry
	local rewards: { Math.Reward } = {}
	for _, reward in ipairs(prize.rewards) do
		table.insert(rewards, { kind = reward.kind, id = reward.id, amount = reward.amount })
	end
	return { rewards = rewards, at = now, exp = now + Data.ExpirySeconds, reason = prize.reason, rank = prize.rank, catches = prize.catches }
end

-- One attempt to put the entry in the inbox. true: it is there (written now or already). false: error or refused.
local function depositOnce(userId: number, key: string, entry: Math.Entry): boolean
	if not store then
		local inbox = memory[userId] or Math.Normalize(nil)
		memory[userId] = inbox
		Math.Deposit(inbox, key, entry, os.time(), Data.MaxEntries)
		return true
	end
	local ds = store :: DataStore
	local ok, err = pcall(function()
		ds:UpdateAsync(storeKey(userId), function(old)
			local inbox = Math.Normalize(old)
			if Math.Deposit(inbox, key, entry, os.time(), Data.MaxEntries) == "Duplicate" then
				return nil -- already stored by an earlier attempt that landed: nothing to write
			end
			return inbox
		end)
	end)
	if not ok then
		warn(("[%s] RewardInbox deposit for %d failed: %s"):format(Config.WorkingTitle, userId, tostring(err)))
	end
	return ok
end

-- Reads one inbox: the normalized inbox (possibly empty), or nil when the store could not be read.
local function read(userId: number): Math.Inbox?
	if not store then
		return memory[userId] or Math.Normalize(nil)
	end
	local ds = store :: DataStore
	local ok, result = pcall(function(): any
		return ds:GetAsync(storeKey(userId))
	end)
	if not ok then
		warn(("[%s] RewardInbox read for %d failed: %s"):format(Config.WorkingTitle, userId, tostring(result)))
		return nil
	end
	return Math.Normalize(result)
end

-- Removes entries by key (they are in the profile now, or expired). Failure is harmless: the next drain finds each claim in the
-- profile and removes it again without paying.
local function removeKeys(userId: number, keys: { string }): boolean
	if #keys == 0 then
		return true
	end
	if not store then
		local inbox = memory[userId]
		if inbox then
			Math.Remove(inbox, keys)
		end
		return true
	end
	local ds = store :: DataStore
	local ok, err = pcall(function()
		ds:UpdateAsync(storeKey(userId), function(old)
			local inbox = Math.Normalize(old)
			Math.Remove(inbox, keys)
			return inbox
		end)
	end)
	if not ok then
		warn(("[%s] RewardInbox remove for %d failed: %s"):format(Config.WorkingTitle, userId, tostring(err)))
	end
	return ok
end

-- Applies what is in `player`'s inbox to their profile. Yields. Safe to call at any time and from several places (one drain per
-- player at a time). Returns how many entries were credited.
function RewardInbox.Drain(player: Player): number
	local userId = player.UserId
	if draining[userId] or shuttingDown then
		return 0
	end
	draining[userId] = true
	local credited = 0
	local inbox = read(userId)
	if inbox and PlayerData.Get(player) and not PlayerData.IsReleasing(player) then
		local now = os.time()
		local due, expired = Math.Due(inbox, now)
		local done: { string } = {}
		for _, key in ipairs(expired) do
			table.insert(done, key)
		end
		local profile = PlayerData.Get(player)
		for _, item in ipairs(due) do
			if not profile or player.Parent ~= Players or PlayerData.IsReleasing(player) then
				break
			end
			-- No yield between the claim and the credit: both are in the profile or neither.
			if Math.Claim(profile.shop.receipts, item.key, now, Data.ClaimMemory) then
				if Gifts.GrantRewards(player, item.entry.rewards) then
					credited += 1
					table.insert(done, item.key)
					for _, listener in ipairs(listeners) do
						local ok, err = (pcall :: any)(listener, player, item.entry)
						if not ok then
							warn(("[%s] RewardInbox listener failed: %s"):format(Config.WorkingTitle, tostring(err)))
						end
					end
				else
					Math.Unclaim(profile.shop.receipts, item.key)
					break
				end
			else
				table.insert(done, item.key) -- applied by an earlier drain whose removal did not land
			end
		end
		if #done > 0 then
			if PlayerData.SaveNow(player) then
				removeKeys(userId, done)
			end
		end
	end
	draining[userId] = nil
	return credited
end

-- Registers a callback run (on the drain thread, after the credit, must not yield) for each entry applied to a player present,
-- so the owner of the prize (the Catch Rush) can tell the client and report analytics.
function RewardInbox.OnApplied(callback: (Player, Math.Entry) -> ())
	table.insert(listeners, callback)
end

-- Puts a prize in `userId`'s inbox under `key` (unique per prize; a repeat stores once). Yields up to DepositRetries attempts;
-- then queues it for the retry loop. Answers true when it is stored now. A player present in this server is drained at once.
function RewardInbox.Deposit(userId: number, key: string, prize: Prize): boolean
	local entry = entryOf(prize, os.time())
	writing += 1
	local stored = false
	local pause = Data.DepositRetryPauseSeconds
	for attempt = 1, Data.DepositRetries do
		if depositOnce(userId, key, entry) then
			stored = true
			break
		end
		if attempt < Data.DepositRetries then
			task.wait(pause)
			pause = SaveRetry.Backoff(attempt + 1, Data.DepositRetryPauseSeconds, Config.ReleaseSaveRetryCapSeconds)
		end
	end
	writing -= 1
	if not stored then
		table.insert(queue, { userId = userId, key = key, prize = prize, at = entry.at })
		while #queue > Data.RetryQueueMax do
			table.remove(queue, 1)
		end
		return false
	end
	local here = Players:GetPlayerByUserId(userId)
	if here and PlayerData.Get(here) and not shuttingDown then
		task.spawn(RewardInbox.Drain, here)
	end
	return true
end

-- One pass over the queued deposits (each tried once). Returns how many remain.
local function retryQueue(): number
	local pending = queue
	queue = {}
	for _, item in ipairs(pending) do
		writing += 1
		local ok = depositOnce(item.userId, item.key, entryOf(item.prize, item.at))
		writing -= 1
		if not ok then
			table.insert(queue, item)
		end
	end
	return #queue
end

-- BindToClose: waits for deposits still writing, then tries the queue once more, all inside `seconds`.
function RewardInbox.Flush(seconds: number)
	local deadline = os.clock() + seconds
	while writing > 0 and os.clock() < deadline do
		task.wait(0.25)
	end
	if #queue > 0 and os.clock() < deadline then
		retryQueue()
	end
end

function RewardInbox.Pending(): number
	return #queue + writing
end

function RewardInbox.Init()
	if PlayerData.IsMemoryOnly() then
		print(("[%s] RewardInbox: in-memory (no DataStore in this server)"):format(Config.WorkingTitle))
	else
		local ok, result = pcall(function()
			return DataStoreService:GetDataStore(Data.StoreName)
		end)
		if ok then
			store = result
		else
			warn(("[%s] RewardInbox: DataStore unavailable (%s); in memory only"):format(Config.WorkingTitle, tostring(result)))
		end
	end
	PlayerData.OnLoaded(function(player: Player, _profile: Types.Profile)
		task.delay(Data.DrainDelaySeconds, function()
			if player.Parent == Players and PlayerData.Get(player) then
				RewardInbox.Drain(player)
			end
		end)
	end)
end

function RewardInbox.Start()
	game:BindToClose(function()
		shuttingDown = true
	end)
	-- Retry loop and poll in one: a queued deposit is retried, then every present player's inbox is read (spread over the
	-- interval so the reads do not land at once; each read waits when the GetAsync budget is low).
	task.spawn(function()
		local sincePoll = 0
		while true do
			task.wait(Data.RetryQueueSeconds)
			if shuttingDown then
				return
			end
			if #queue > 0 then
				retryQueue()
			end
			sincePoll += Data.RetryQueueSeconds
			if sincePoll >= Data.PollSeconds then
				sincePoll = 0
				local list = Players:GetPlayers()
				for index, player in ipairs(list) do
					task.delay((index - 1) * (Data.RetryQueueSeconds / math.max(1, #list)), function()
						if shuttingDown or not PlayerData.Get(player) then
							return
						end
						local ok, budget = pcall(function(): number
							return DataStoreService:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.GetAsync)
						end)
						if store and SaveRetry.ShouldDefer(if ok then budget else nil, Data.ReadBudgetFloor, false) then
							return
						end
						RewardInbox.Drain(player)
					end)
				end
			end
		end
	end)
end

return RewardInbox
