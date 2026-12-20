--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.RewardInboxMath)
local RushMath = require(Shared.RushMath)

local function entry(at: number, exp: number): Math.Entry
	return { rewards = { { kind = "scrap", amount = 50 } }, at = at, exp = exp, reason = "rush", rank = 4, catches = 3 }
end

describe("RewardInboxMath.Deposit", function()
	it("stores once: the same key twice is a duplicate and changes nothing", function()
		local inbox = Math.Normalize(nil)
		expect(Math.Deposit(inbox, "k1", entry(10, 1000), 10, 5)).toEqual("Added")
		expect(Math.Deposit(inbox, "k1", entry(99, 5000), 99, 5)).toEqual("Duplicate")
		expect(Math.Count(inbox)).toEqual(1)
		expect(inbox.entries.k1.at).toEqual(10)
	end)
	it("at the cap the oldest goes", function()
		local inbox = Math.Normalize(nil)
		for i = 1, 4 do
			Math.Deposit(inbox, "k" .. i, entry(i, 1000), i, 3)
		end
		expect(Math.Count(inbox)).toEqual(3)
		expect(inbox.entries.k1).toEqual(nil)
		expect(inbox.entries.k4 ~= nil).toEqual(true)
	end)
	it("drops expired entries before a live one", function()
		local inbox = Math.Normalize(nil)
		Math.Deposit(inbox, "old", entry(1, 50), 1, 2)
		Math.Deposit(inbox, "live", entry(2, 5000), 2, 2)
		Math.Deposit(inbox, "new", entry(100, 5000), 100, 2)
		expect(inbox.entries.old).toEqual(nil)
		expect(inbox.entries.live ~= nil).toEqual(true)
	end)
end)

describe("RewardInboxMath.Due and Remove", function()
	it("lists live entries oldest first and the expired keys apart", function()
		local inbox = Math.Normalize(nil)
		inbox.entries.b = entry(20, 1000)
		inbox.entries.a = entry(10, 1000)
		inbox.entries.z = entry(5, 50)
		local due, expired = Math.Due(inbox, 100)
		expect(#due).toEqual(2)
		expect(due[1].key).toEqual("a")
		expect(expired[1]).toEqual("z")
		Math.Remove(inbox, { "a", "z" })
		expect(Math.Count(inbox)).toEqual(1)
	end)
end)

describe("RewardInboxMath.Normalize", function()
	it("drops damaged entries and keeps good ones", function()
		local inbox = Math.Normalize({
			entries = {
				good = { rewards = { { kind = "scrap", amount = 5 } }, at = 1, exp = 2 },
				noRewards = { rewards = {}, at = 1, exp = 2 },
				badAmount = { rewards = { { kind = "scrap", amount = 0 / 0 } }, at = 1, exp = 2 },
				notTable = 5,
			},
		})
		expect(Math.Count(inbox)).toEqual(1)
		expect(inbox.entries.good.rank).toEqual(0)
		expect(Math.Count(Math.Normalize("junk"))).toEqual(0)
	end)
end)

describe("RewardInboxMath.Claim", function()
	it("applies an entry once however often it is read", function()
		local receipts: { [string]: number } = {}
		expect(Math.Claim(receipts, "e1", 10, 5)).toEqual(true)
		expect(Math.Claim(receipts, "e1", 11, 5)).toEqual(false)
	end)
	it("keeps the newest claims and never touches other receipt ids", function()
		local receipts: { [string]: number } = { ["robux-1"] = 1, ["rush:1:j"] = 1 }
		for i = 1, 6 do
			Math.Claim(receipts, "e" .. i, 10 + i, 3)
		end
		expect(receipts["robux-1"]).toEqual(1)
		expect(receipts["rush:1:j"]).toEqual(1)
		expect(receipts["inbox:e6"] ~= nil).toEqual(true)
		expect(receipts["inbox:e1"]).toEqual(nil)
	end)
	it("a refused credit can take its claim back and be tried again", function()
		local receipts: { [string]: number } = {}
		Math.Claim(receipts, "e1", 10, 5)
		Math.Unclaim(receipts, "e1")
		expect(Math.Claim(receipts, "e1", 12, 5)).toEqual(true)
	end)
end)

describe("drain simulation (server crash points)", function()
	-- The drain loop of Services/RewardInbox over the pure parts: claim + credit in the profile, then remove from the inbox.
	local function drain(inbox: Math.Inbox, profile: { scrap: number, receipts: { [string]: number } }, now: number, removeLands: boolean): number
		local due = Math.Due(inbox, now)
		local done: { string } = {}
		local credited = 0
		for _, item in ipairs(due) do
			if Math.Claim(profile.receipts, item.key, now, 40) then
				profile.scrap += item.entry.rewards[1].amount
				credited += 1
			end
			table.insert(done, item.key)
		end
		if removeLands then
			Math.Remove(inbox, done)
		end
		return credited
	end
	it("a removal that never lands cannot pay twice", function()
		local inbox = Math.Normalize(nil)
		Math.Deposit(inbox, "r1", entry(10, 1000), 10, 60)
		local profile = { scrap = 0, receipts = {} :: { [string]: number } }
		expect(drain(inbox, profile, 20, false)).toEqual(1)
		expect(drain(inbox, profile, 30, false)).toEqual(0)
		expect(drain(inbox, profile, 40, true)).toEqual(0)
		expect(profile.scrap).toEqual(50)
		expect(Math.Count(inbox)).toEqual(0)
	end)
	it("a crash before the profile save (claim lost with it) pays once from the inbox", function()
		local inbox = Math.Normalize(nil)
		Math.Deposit(inbox, "r1", entry(10, 1000), 10, 60)
		local saved = { scrap = 0, receipts = {} :: { [string]: number } }
		local lost = { scrap = 0, receipts = {} :: { [string]: number } } -- the live profile that crashed: never saved
		drain(inbox, lost, 20, false)
		expect(drain(inbox, saved, 30, true)).toEqual(1)
		expect(saved.scrap).toEqual(50)
	end)
	it("a depositor that retried after a success stores one entry", function()
		local inbox = Math.Normalize(nil)
		Math.Deposit(inbox, "r1", entry(10, 1000), 10, 60)
		Math.Deposit(inbox, "r1", entry(11, 1001), 11, 60)
		expect(Math.Count(inbox)).toEqual(1)
	end)
end)

describe("RushMath.ShutdownRank", function()
	it("keeps the place once the round has run long enough", function()
		expect(RushMath.ShutdownRank(1, 40, 30, 3)).toEqual(1)
	end)
	it("pays participation to everyone ranked in a round shut down early", function()
		expect(RushMath.ShutdownRank(1, 5, 30, 3)).toEqual(4)
		expect(RushMath.ShutdownRank(7, 5, 30, 3)).toEqual(7)
	end)
	it("an unranked player stays unranked", function()
		expect(RushMath.ShutdownRank(0, 80, 30, 3)).toEqual(0)
	end)
end)

return {}
