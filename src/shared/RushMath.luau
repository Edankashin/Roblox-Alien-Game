--!strict
-- Shared.RushMath: the Catch Rush's ranking and its pending-prize book as pure functions (Services/CatchRush uses them,
-- tests/RushMath.spec checks them). Tallies are keyed by user id, not by Player, so a player who leaves keeps their
-- count and a rejoin continues the same one.

local RushMath = {}

export type Tally = { userId: number, name: string, catches: number, reachedAt: number }
-- What a player who was not in the server at settle is owed: the place they held and the catches behind it.
export type Pending = { rank: number, catches: number, at: number }
export type Book = { [number]: { Pending } }

-- Everyone with at least `minCatches`, best first: catches descending, then the earlier count, then user id.
-- A qualifying catch is the only way in: no catch, no place, no participation prize.
function RushMath.Rank(tallies: { Tally }, minCatches: number): { Tally }
	local list: { Tally } = {}
	for _, tally in ipairs(tallies) do
		if tally.catches >= math.max(1, minCatches) then
			table.insert(list, tally)
		end
	end
	table.sort(list, function(a: Tally, b: Tally): boolean
		if a.catches ~= b.catches then
			return a.catches > b.catches
		end
		if a.reachedAt ~= b.reachedAt then
			return a.reachedAt < b.reachedAt
		end
		return a.userId < b.userId
	end)
	return list
end

-- Drops results older than `ttl` seconds (and empty lists) from the book.
function RushMath.Prune(book: Book, now: number, ttl: number)
	for userId, list in pairs(book) do
		local kept: { Pending } = {}
		for _, item in ipairs(list) do
			if now - item.at <= ttl then
				table.insert(kept, item)
			end
		end
		if #kept > 0 then
			book[userId] = kept
		else
			book[userId] = nil
		end
	end
end

-- Adds a result for a user who was away at settle; at most `max` per user (the oldest goes).
function RushMath.Add(book: Book, userId: number, rank: number, catches: number, now: number, max: number)
	local list: { Pending } = book[userId] or {}
	book[userId] = list
	table.insert(list, { rank = rank, catches = catches, at = now })
	while #list > max do
		table.remove(list, 1)
	end
end

-- Takes (removes and returns) what `userId` is owed that has not expired. Taking twice returns nothing the second time,
-- which is what keeps a prize from paying twice.
function RushMath.Take(book: Book, userId: number, now: number, ttl: number): { Pending }
	local list = book[userId]
	book[userId] = nil
	local out: { Pending } = {}
	if list then
		for _, item in ipairs(list) do
			if now - item.at <= ttl then
				table.insert(out, item)
			end
		end
	end
	return out
end

-- The place a prize is paid for when a server shuts down while a round still runs and the round is settled early: the normal rank
-- once the round has run `minSeconds` (enough play for the order to mean something), otherwise participation for everyone ranked
-- (a place past `topCount`), so a few seconds of play never pays a top prize.
function RushMath.ShutdownRank(rank: number, elapsedSeconds: number, minSeconds: number, topCount: number): number
	if rank < 1 then
		return 0
	end
	if elapsedSeconds >= minSeconds then
		return rank
	end
	return math.max(rank, topCount + 1)
end

-- The client's announcement of a finished round (Round 16) --------------------------------------------------------------
-- One line per rush for the player. Their own result (`CatchRushResult`) is the one that shows; the winner's server-wide line is only
-- for a player with no result of their own. The string key follows the count, so one catch reads "1 catch", never "1 catches".

-- The string key of the player's own result line, and whether it is a plain "nothing to show" (rank 0).
function RushMath.ResultKey(rank: number, catches: number, topCount: number): string
	if rank >= 1 and rank <= topCount then
		return if catches == 1 then "RUSH_RESULT_ONE" else "RUSH_RESULT"
	elseif rank > topCount then
		return if catches == 1 then "RUSH_PART_ONE" else "RUSH_PART"
	end
	return "RUSH_NONE"
end

-- The string key of the winner's line for everyone else.
function RushMath.AnnounceKey(catches: number): string
	return if catches == 1 then "ANNOUNCE_RUSH_ONE" else "ANNOUNCE_RUSH"
end

export type Guard = {
	Claim: (kind: string, now: number) -> boolean, -- true once per `kind` per window; the repeat inside the window answers false
	Seen: (kind: string, now: number) -> boolean, -- whether `kind` was claimed inside the window
}

-- Remembers which lines this client already showed for the round running now. A round is `windowSeconds` wide (rounds start at least
-- IntervalSeconds apart, so half of that keeps two rounds apart and still catches a repeated send). Time is passed in.
function RushMath.Guard(windowSeconds: number): Guard
	local at: { [string]: number } = {}
	local function seen(kind: string, now: number): boolean
		local last = at[kind]
		return last ~= nil and now - last >= 0 and now - last < windowSeconds
	end
	return {
		Claim = function(kind: string, now: number): boolean
			if seen(kind, now) then
				return false
			end
			at[kind] = now
			return true
		end,
		Seen = seen,
	}
end

-- Round 19C: where an owed prize goes. A ranked place (rank >= 1) is ALWAYS paid or deposited, whatever else is true of the player now
-- (eligibility is judged at the catch, never at the payout, so a prize earned is never withdrawn): "paid" when the grant landed in a live
-- profile, "inbox" when the player is away or the grant was refused, "none" only for an unranked player.
function RushMath.Route(rank: number, present: boolean, granted: boolean): string
	if rank < 1 then
		return "none"
	end
	if present and granted then
		return "paid"
	end
	return "inbox"
end

return RushMath
