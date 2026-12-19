--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local ReceiptMath = require(Shared.ReceiptMath)
local SaveRetry = require(Shared.SaveRetry)

local function facts(over: { [string]: boolean }): ReceiptMath.Facts
	local f = { itemKnown = true, playerHere = true, leaving = false, profileLoaded = true, recorded = false, inFlight = false }
	for k, v in pairs(over) do
		(f :: any)[k] = v
	end
	return f
end

describe("ReceiptMath.Decide", function()
	it("grants a fresh receipt for a present, loaded player", function()
		expect((ReceiptMath.Decide(facts({})))).toEqual("Grant")
	end)
	it("answers AlreadyGranted for a recorded id (Roblox's retry after a disconnect)", function()
		expect((ReceiptMath.Decide(facts({ recorded = true })))).toEqual("AlreadyGranted")
	end)
	it("retries when the product is unknown, the buyer is elsewhere, leaving, not loaded, or the id is running", function()
		for _, over in ipairs({ { itemKnown = false }, { playerHere = false }, { leaving = true }, { profileLoaded = false }, { inFlight = true } }) do
			expect((ReceiptMath.Decide(facts(over)))).toEqual("Retry")
		end
	end)
	it("never grants a recorded receipt of a player who is leaving", function()
		expect((ReceiptMath.Decide(facts({ recorded = true, leaving = true })))).toEqual("Retry")
	end)
end)

describe("ReceiptMath parts", function()
	it("counts finished parts from the first and stops at a gap", function()
		local r: ReceiptMath.Receipts = {}
		expect(ReceiptMath.PartsDone(r, "P1")).toEqual(0)
		ReceiptMath.MarkPart(r, "P1", 1, 10)
		ReceiptMath.MarkPart(r, "P1", 2, 11)
		ReceiptMath.MarkPart(r, "P1", 4, 12)
		expect(ReceiptMath.PartsDone(r, "P1")).toEqual(2)
		expect(ReceiptMath.PartsDone(r, "P2")).toEqual(0)
	end)
	it("Finish records the id and drops the part marks", function()
		local r: ReceiptMath.Receipts = {}
		ReceiptMath.MarkPart(r, "P1", 1, 10)
		ReceiptMath.MarkPart(r, "P1", 2, 11)
		ReceiptMath.Finish(r, "P1", 2, 20, 100)
		expect(ReceiptMath.IsRecorded(r, "P1")).toEqual(true)
		expect(ReceiptMath.PartsDone(r, "P1")).toEqual(0)
		expect(r["P1"]).toEqual(20)
	end)
	it("Prune keeps the newest entries and never the protected id, so history stays bounded", function()
		local r: ReceiptMath.Receipts = {}
		for i = 1, 30 do
			r["R" .. i] = i
		end
		ReceiptMath.Finish(r, "NEW", 1, 1, 10) -- older than all, but protected
		local n = 0
		for _ in pairs(r) do
			n += 1
		end
		expect(n).toEqual(10)
		expect(r["NEW"]).toEqual(1)
		expect(r["R30"]).toEqual(30)
		expect(r["R1"]).toEqual(nil)
	end)
end)

describe("SaveRetry", function()
	it("doubles the pause and stops at the cap", function()
		expect(SaveRetry.Backoff(1, 1, 8)).toEqual(1)
		expect(SaveRetry.Backoff(2, 1, 8)).toEqual(2)
		expect(SaveRetry.Backoff(4, 1, 8)).toEqual(8)
		expect(SaveRetry.Backoff(9, 1, 8)).toEqual(8)
		expect(SaveRetry.Backoff(0, 1, 8)).toEqual(1)
	end)
	it("defers only a non-urgent save under the floor", function()
		expect(SaveRetry.ShouldDefer(3, 8, false)).toEqual(true)
		expect(SaveRetry.ShouldDefer(8, 8, false)).toEqual(false)
		expect(SaveRetry.ShouldDefer(0, 8, true)).toEqual(false)
		expect(SaveRetry.ShouldDefer(nil, 8, false)).toEqual(false)
	end)
end)
return true
