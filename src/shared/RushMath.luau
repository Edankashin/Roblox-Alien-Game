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

return RushMath
