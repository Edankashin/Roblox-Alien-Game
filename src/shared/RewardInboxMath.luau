--!strict
-- Shared.RewardInboxMath: the rules of the durable reward inbox as pure functions (server/Services/RewardInbox does the DataStore
-- calls, tests/RewardInboxMath.spec checks these). An inbox is { v, entries = { [entryKey] = Entry } }. An entry key is unique per
-- prize (the Catch Rush uses its settle time, the server's job id and a counter), so a deposit made twice stores once, and a
-- claim is recorded in the profile's shop.receipts ("inbox:" .. key) in the same step as the credit, so an entry applies once.
local RewardInboxMath = {}

export type Reward = { kind: string, id: string?, amount: number }
export type Entry = { rewards: { Reward }, at: number, exp: number, reason: string, rank: number, catches: number }
export type Inbox = { v: number, entries: { [string]: Entry } }

local CLAIM_PREFIX = "inbox:"

local function finite(n: any): boolean
	return type(n) == "number" and n == n and n ~= math.huge and n ~= -math.huge
end

-- A well-formed inbox from whatever the store held (nil, an old shape, a damaged entry): bad entries are dropped.
function RewardInboxMath.Normalize(raw: any): Inbox
	local out: Inbox = { v = 1, entries = {} }
	if type(raw) ~= "table" or type(raw.entries) ~= "table" then
		return out
	end
	for key, entry in pairs(raw.entries) do
		if type(key) == "string" and type(entry) == "table" and type(entry.rewards) == "table" and finite(entry.at) and finite(entry.exp) then
			local rewards: { Reward } = {}
			for _, reward in ipairs(entry.rewards) do
				if type(reward) == "table" and type(reward.kind) == "string" and finite(reward.amount) and reward.amount > 0 then
					table.insert(rewards, { kind = reward.kind, id = if type(reward.id) == "string" then reward.id else nil, amount = reward.amount })
				end
			end
			if #rewards > 0 then
				out.entries[key] = {
					rewards = rewards,
					at = entry.at,
					exp = entry.exp,
					reason = if type(entry.reason) == "string" then entry.reason else "",
					rank = if finite(entry.rank) then entry.rank else 0,
					catches = if finite(entry.catches) then entry.catches else 0,
				}
			end
		end
	end
	return out
end

-- Keys sorted oldest first (equal times by key), so every reader agrees on the order.
local function sortedKeys(inbox: Inbox): { string }
	local keys: { string } = {}
	for key in pairs(inbox.entries) do
		table.insert(keys, key)
	end
	table.sort(keys, function(a: string, b: string): boolean
		local ta, tb = inbox.entries[a].at, inbox.entries[b].at
		if ta ~= tb then
			return ta < tb
		end
		return a < b
	end)
	return keys
end

-- Drops expired entries; answers their keys.
function RewardInboxMath.Prune(inbox: Inbox, now: number): { string }
	local gone: { string } = {}
	for key, entry in pairs(inbox.entries) do
		if now >= entry.exp then
			table.insert(gone, key)
		end
	end
	for _, key in ipairs(gone) do
		inbox.entries[key] = nil
	end
	return gone
end

-- Adds `entry` under `key`. "Duplicate" when the key is already there (nothing changes: a retried deposit stores once). At
-- `max` entries the oldest goes first, expired ones before any live one.
function RewardInboxMath.Deposit(inbox: Inbox, key: string, entry: Entry, now: number, max: number): "Added" | "Duplicate"
	if inbox.entries[key] ~= nil then
		return "Duplicate"
	end
	RewardInboxMath.Prune(inbox, now)
	local keys = sortedKeys(inbox)
	local excess = #keys + 1 - math.max(1, max)
	for i = 1, math.max(0, excess) do
		inbox.entries[keys[i]] = nil
	end
	inbox.entries[key] = entry
	return "Added"
end

-- Entries still alive at `now`, oldest first, as { key, entry } pairs; and the keys of the expired ones (to remove).
function RewardInboxMath.Due(inbox: Inbox, now: number): ({ { key: string, entry: Entry } }, { string })
	local due: { { key: string, entry: Entry } } = {}
	local expired: { string } = {}
	for _, key in ipairs(sortedKeys(inbox)) do
		local entry = inbox.entries[key]
		if now >= entry.exp then
			table.insert(expired, key)
		else
			table.insert(due, { key = key, entry = entry })
		end
	end
	return due, expired
end

function RewardInboxMath.Remove(inbox: Inbox, keys: { string })
	for _, key in ipairs(keys) do
		inbox.entries[key] = nil
	end
end

function RewardInboxMath.Count(inbox: Inbox): number
	local n = 0
	for _ in pairs(inbox.entries) do
		n += 1
	end
	return n
end

-- The claim record of an entry in the profile (shop.receipts): written in the same step as the credit.
function RewardInboxMath.ClaimKey(entryKey: string): string
	return CLAIM_PREFIX .. entryKey
end

-- Records the claim unless it is already there: true when new (apply the credit), false when this entry was already applied. Only
-- "inbox:" keys are pruned here (oldest first, never the one just claimed), so a Robux receipt id is never pushed out.
function RewardInboxMath.Claim(receipts: { [string]: number }, entryKey: string, now: number, memory: number): boolean
	local key = RewardInboxMath.ClaimKey(entryKey)
	if receipts[key] ~= nil then
		return false
	end
	receipts[key] = now
	local keys: { string } = {}
	for k in pairs(receipts) do
		if string.sub(k, 1, #CLAIM_PREFIX) == CLAIM_PREFIX and k ~= key then
			table.insert(keys, k)
		end
	end
	local excess = #keys + 1 - memory
	if excess > 0 then
		table.sort(keys, function(a: string, b: string): boolean
			if receipts[a] ~= receipts[b] then
				return receipts[a] < receipts[b]
			end
			return a < b
		end)
		for i = 1, math.min(excess, #keys) do
			receipts[keys[i]] = nil
		end
	end
	return true
end

-- Takes a claim back (the credit that followed it was refused, so nothing was applied).
function RewardInboxMath.Unclaim(receipts: { [string]: number }, entryKey: string)
	receipts[RewardInboxMath.ClaimKey(entryKey)] = nil
end

return RewardInboxMath
