--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local RushMath = require(Shared.RushMath)

local TTL = 100

local function tally(userId: number, catches: number, reachedAt: number): RushMath.Tally
	return { userId = userId, name = "p" .. tostring(userId), catches = catches, reachedAt = reachedAt }
end

describe("RushMath.Rank", function()
	it("orders by catches, then the earlier count, then user id", function()
		local list = RushMath.Rank({ tally(3, 2, 5), tally(1, 2, 5), tally(2, 2, 1), tally(4, 9, 50) }, 1)
		expect(list[1].userId).toEqual(4)
		expect(list[2].userId).toEqual(2)
		expect(list[3].userId).toEqual(1)
		expect(list[4].userId).toEqual(3)
	end)
	it("leaves out anyone without a qualifying catch, even when MinCatches is set to 0", function()
		expect(#RushMath.Rank({ tally(1, 0, 0), tally(2, 1, 1) }, 0)).toEqual(1)
		expect(#RushMath.Rank({ tally(1, 2, 0), tally(2, 3, 1) }, 3)).toEqual(1)
	end)
	it("a leaver's tally ranks the same as anyone's", function()
		local list = RushMath.Rank({ tally(1, 5, 9), tally(2, 4, 1) }, 1) -- user 1 may be long gone
		expect(list[1].userId).toEqual(1)
	end)
end)

describe("RushMath pending book", function()
	it("pays a result once: the second take finds nothing", function()
		local book: RushMath.Book = {}
		RushMath.Add(book, 7, 2, 11, 0, 3)
		local first = RushMath.Take(book, 7, 10, TTL)
		expect(#first).toEqual(1)
		expect(first[1].rank).toEqual(2)
		expect(first[1].catches).toEqual(11)
		expect(#RushMath.Take(book, 7, 10, TTL)).toEqual(0)
	end)
	it("an expired result is not paid", function()
		local book: RushMath.Book = {}
		RushMath.Add(book, 7, 1, 5, 0, 3)
		expect(#RushMath.Take(book, 7, TTL + 1, TTL)).toEqual(0)
	end)
	it("keeps at most `max` per player, dropping the oldest, and Prune clears expired ones", function()
		local book: RushMath.Book = {}
		for round = 1, 5 do
			RushMath.Add(book, 7, round, round, round, 3)
		end
		expect(#book[7]).toEqual(3)
		expect(book[7][1].rank).toEqual(3)
		RushMath.Prune(book, 5 + TTL + 1, TTL)
		expect(book[7]).toEqual(nil)
	end)
	it("does not touch another player's entry", function()
		local book: RushMath.Book = {}
		RushMath.Add(book, 1, 1, 1, 0, 3)
		RushMath.Add(book, 2, 2, 2, 0, 3)
		RushMath.Take(book, 1, 1, TTL)
		expect(#RushMath.Take(book, 2, 1, TTL)).toEqual(1)
	end)
end)

describe("RushMath result lines", function()
	it("picks the singular key for one catch and the plural otherwise", function()
		expect(RushMath.ResultKey(1, 1, 3)).toEqual("RUSH_RESULT_ONE")
		expect(RushMath.ResultKey(2, 5, 3)).toEqual("RUSH_RESULT")
		expect(RushMath.ResultKey(4, 1, 3)).toEqual("RUSH_PART_ONE")
		expect(RushMath.ResultKey(4, 2, 3)).toEqual("RUSH_PART")
		expect(RushMath.ResultKey(0, 0, 3)).toEqual("RUSH_NONE")
		expect(RushMath.AnnounceKey(1)).toEqual("ANNOUNCE_RUSH_ONE")
		expect(RushMath.AnnounceKey(2)).toEqual("ANNOUNCE_RUSH")
	end)
	it("claims a line once per round and again in the next", function()
		local guard = RushMath.Guard(300)
		expect(guard.Claim("result", 10)).toEqual(true)
		expect(guard.Claim("result", 11)).toEqual(false)
		expect(guard.Seen("result", 12)).toEqual(true)
		expect(guard.Seen("winner", 12)).toEqual(false)
		expect(guard.Claim("result", 700)).toEqual(true)
	end)
	it("a ranked place is always paid or deposited, never dropped (Round 19C)", function()
		for rank = 1, 6 do
			for _, present in ipairs({ true, false }) do
				for _, granted in ipairs({ true, false }) do
					local route = RushMath.Route(rank, present, granted)
					expect(route == "paid" or route == "inbox").toEqual(true)
					expect(route == "paid").toEqual(present and granted)
				end
			end
		end
		expect(RushMath.Route(0, true, true)).toEqual("none")
	end)
end)

return true
