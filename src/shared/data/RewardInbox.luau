--!strict
-- Every number of the reward inbox (server/Services/RewardInbox): a durable, per-player list of prizes that were earned in a
-- server the player had already left (the Catch Rush settles in the server the round ran in). Stored in its own DataStore, one key
-- per user id, so it never needs the profile's session lock; the player's own server moves each entry into the profile.
return {
	StoreName = "RewardInbox",
	KeyPrefix = "Inbox_", -- key = KeyPrefix .. userId (the user id is the key, so a data request for a user finds it)
	ExpirySeconds = 7 * 24 * 3600, -- an entry nobody claimed for this long is dropped (a week: a player gone longer forgot the round)
	MaxEntries = 60, -- per user; at the cap the oldest entry goes (a Catch Rush adds at most one per round, 6 an hour)
	ClaimMemory = 40, -- "inbox:" claim keys kept per profile (shop.receipts); must exceed the entries one profile can hold unclaimed in a row
	DepositRetries = 3, -- DataStore attempts per deposit before it is queued for the retry loop
	DepositRetryPauseSeconds = 1, -- pause before the second attempt; doubles, capped by Config.ReleaseSaveRetryCapSeconds
	RetryQueueSeconds = 30, -- the retry loop looks at queued deposits this often
	RetryQueueMax = 200, -- deposits kept waiting in memory (oldest dropped past this)
	PollSeconds = 90, -- a present player's inbox is read this often (one GetAsync each); a join reads it once after DrainDelaySeconds
	DrainDelaySeconds = 6, -- after a profile loads, so the client is listening for the result
	ReadBudgetFloor = 12, -- a poll waits when DataStoreService has fewer GetAsync requests than this left (a join read never waits)
	ShutdownWaitSeconds = 22, -- BindToClose waits at most this long for deposits still writing (Roblox ends the server at 30)
}
