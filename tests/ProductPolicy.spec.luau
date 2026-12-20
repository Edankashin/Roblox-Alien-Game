--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local ProductPolicy = require(Shared.ProductPolicy)
local ReceiptMath = require(Shared.ReceiptMath)
local Shop = require(Shared.data.Shop)

describe("ProductPolicy.ReceiptMode", function()
	it("a once product already owned is a make-good; a repeatable one never is", function()
		expect(ProductPolicy.ReceiptMode(true, 0)).toEqual("Primary")
		expect(ProductPolicy.ReceiptMode(true, 1)).toEqual("MakeGood")
		expect(ProductPolicy.ReceiptMode(false, 5)).toEqual("Primary")
	end)
end)

describe("ProductPolicy.ClaimMode (the race)", function()
	it("the first of two receipts for a once item is primary, the second the make-good", function()
		local receipts: ReceiptMath.Receipts = {}
		local purchases: { [string]: number } = {}
		expect(ProductPolicy.ClaimMode(receipts, purchases, "StarterPack", "A", true, 1)).toEqual("Primary")
		expect(ProductPolicy.ClaimMode(receipts, purchases, "StarterPack", "B", true, 2)).toEqual("MakeGood")
	end)
	it("a retry keeps its mode, before and after the other receipt finishes", function()
		local receipts: ReceiptMath.Receipts = {}
		local purchases: { [string]: number } = {}
		ProductPolicy.ClaimMode(receipts, purchases, "StarterPack", "A", true, 1)
		ProductPolicy.ClaimMode(receipts, purchases, "StarterPack", "B", true, 2)
		purchases.StarterPack = 1
		expect(ProductPolicy.ClaimMode(receipts, purchases, "StarterPack", "A", true, 3)).toEqual("Primary")
		expect(ProductPolicy.ClaimMode(receipts, purchases, "StarterPack", "B", true, 3)).toEqual("MakeGood")
	end)
	it("a saved purchase (another server finished first, then the save landed) makes a new receipt the make-good", function()
		local receipts: ReceiptMath.Receipts = {}
		expect(ProductPolicy.ClaimMode(receipts, { StarterPack = 1 }, "StarterPack", "C", true, 1)).toEqual("MakeGood")
	end)
	it("repeatable products take no claim and leave no marks", function()
		local receipts: ReceiptMath.Receipts = {}
		expect(ProductPolicy.ClaimMode(receipts, { SpeedBurstx5 = 3 }, "SpeedBurstx5", "D", false, 1)).toEqual("Primary")
		expect(next(receipts)).toEqual(nil)
	end)
	it("Finish removes the mode mark so the receipt table stays small", function()
		local receipts: ReceiptMath.Receipts = {}
		ProductPolicy.ClaimMode(receipts, {}, "StarterPack", "A", true, 1)
		ReceiptMath.Finish(receipts, "A", 4, 2, 100)
		expect(receipts[ReceiptMath.ModeKey("A")]).toEqual(nil)
		expect(receipts.A).toEqual(2)
	end)
end)

describe("ProductPolicy pending entitlements", function()
	it("round-trips a key and rejects look-alikes", function()
		local key = ProductPolicy.PendingKey("StarterPack", 3, true)
		local item, part, dup = ProductPolicy.ParsePendingKey(key)
		expect(item).toEqual("StarterPack")
		expect(part).toEqual(3)
		expect(dup).toEqual(true)
		expect(ProductPolicy.IsPendingKey("StarterPack")).toEqual(false)
		expect(ProductPolicy.IsPendingKey("pending:X:y:p")).toEqual(false)
	end)
	it("counts owed copies, lists them in a fixed order and clears them one at a time", function()
		local p: { [string]: number } = { StarterPack = 1 }
		ProductPolicy.AddPending(p, "Spins5", 1, false)
		ProductPolicy.AddPending(p, "ExplorerPack", 2, false)
		ProductPolicy.AddPending(p, "ExplorerPack", 2, false)
		local list = ProductPolicy.PendingList(p)
		expect(#list).toEqual(2)
		expect(list[1].itemId).toEqual("ExplorerPack")
		expect(list[1].count).toEqual(2)
		ProductPolicy.ClearPending(p, list[1].key)
		expect(p[list[1].key]).toEqual(1)
		ProductPolicy.ClearPending(p, list[1].key)
		expect(p[list[1].key]).toEqual(nil)
		expect(ProductPolicy.OwnedCount(p, "StarterPack")).toEqual(1)
	end)
	it("only a lost profile is transient; a full cap or unknown id is owed, never retried forever", function()
		expect(ProductPolicy.IsTransient("NoProfile")).toEqual(true)
		for _, reason in ipairs({ "Full", "Unknown", "WrongTier", "NoGranter", "BadGrant", "AtCap" }) do
			expect(ProductPolicy.IsTransient(reason)).toEqual(false)
		end
		expect(ProductPolicy.IsTransient(nil)).toEqual(false)
	end)
end)

describe("ProductPolicy.PromptRefusal", function()
	local function facts(over: { [string]: any }): ProductPolicy.PromptFacts
		local f: any = { kind = "product", once = false, savedCount = 0, passOwnedLive = false, receiptBusy = false, live = true }
		for k, v in pairs(over) do
			f[k] = v
		end
		return f
	end
	it("refuses an owned once product from saved ownership", function()
		expect(ProductPolicy.PromptRefusal(facts({ once = true, savedCount = 1 }))).toEqual("AlreadyOwned")
		expect(ProductPolicy.PromptRefusal(facts({ once = true }))).toEqual(nil)
	end)
	it("a repeatable product is never owned", function()
		expect(ProductPolicy.PromptRefusal(facts({ savedCount = 9 }))).toEqual(nil)
	end)
	it("refuses a pass owned live or recorded", function()
		expect(ProductPolicy.PromptRefusal(facts({ kind = "pass", passOwnedLive = true }))).toEqual("AlreadyOwned")
		expect(ProductPolicy.PromptRefusal(facts({ kind = "pass", savedCount = 1 }))).toEqual("AlreadyOwned")
	end)
	it("waits while a receipt is being granted, and refuses off-sale or placeholder items", function()
		expect(ProductPolicy.PromptRefusal(facts({ receiptBusy = true }))).toEqual("Busy")
		expect(ProductPolicy.PromptRefusal(facts({ live = false }))).toEqual("NotLive")
	end)
end)

describe("Shop data policy", function()
	it("every SELLABLE once product has a make-good row, and a make-good never sells or grants Scrap", function()
		for _, item in ipairs(Shop.Items) do
			if item.once and (item.productId or 0) ~= 0 then
				local rows = Shop.DuplicateGrants[item.id]
				expect(rows ~= nil and #rows > 0).toEqual(true)
				for _, grant in ipairs(rows or {}) do
					expect(grant.kind ~= "passFlag").toEqual(true)
					expect(grant.id ~= "Scrap").toEqual(true)
				end
			end
		end
	end)
	it("RadarMk1Unlock stays a once (non-repeatable) product; with no make-good row a second receipt is finished with nothing granted", function()
		local radar
		for _, item in ipairs(Shop.Items) do
			if item.id == "RadarMk1Unlock" then
				radar = item
			end
		end
		expect(radar ~= nil).toEqual(true)
		expect(radar.once).toEqual(true)
		expect(radar.kind).toEqual("product")
		-- Not sellable yet: no live id and no rows, so a real receipt can never map to it. If a row is ever added, a make-good must come with it.
		if (radar.productId or 0) ~= 0 or Shop.Grants.RadarMk1Unlock ~= nil then
			expect(Shop.DuplicateGrants.RadarMk1Unlock ~= nil).toEqual(true)
		end
		-- The decision path: first receipt primary, any other a make-good (even with no row, GrantItem finishes it and warns), never repeatable.
		local receipts: ReceiptMath.Receipts = {}
		local purchases: { [string]: number } = {}
		expect(ProductPolicy.ClaimMode(receipts, purchases, "RadarMk1Unlock", "A", radar.once == true, 1)).toEqual("Primary")
		purchases.RadarMk1Unlock = 1
		expect(ProductPolicy.ClaimMode(receipts, purchases, "RadarMk1Unlock", "B", radar.once == true, 2)).toEqual("MakeGood")
		expect(ProductPolicy.PromptRefusal({ kind = "product", once = true, savedCount = 1, passOwnedLive = false, receiptBusy = false, live = true })).toEqual("AlreadyOwned")
	end)
	it("make-goods exist only for once products, and a pass never carries once", function()
		for id in pairs(Shop.DuplicateGrants) do
			local found = false
			for _, item in ipairs(Shop.Items) do
				if item.id == id then
					found = item.once == true
				end
			end
			expect(found).toEqual(true)
		end
		for _, item in ipairs(Shop.Items) do
			if item.kind == "pass" then
				expect(item.once).toEqual(nil)
			end
		end
	end)
	it("a permanent benefit is a pass or a once product; every repeatable product's grant is a consumable", function()
		local consumable = { powerUp = true, serverLuck = true, spins = true }
		for _, item in ipairs(Shop.Items) do
			if item.kind == "product" and not item.once then
				for _, grant in ipairs(Shop.Grants[item.id] or {}) do
					expect(consumable[grant.kind]).toEqual(true)
				end
			end
		end
	end)
end)

describe("ProductPolicy receipt simulator helpers", function()
	it("parses /receipt item and scenario", function()
		local item, scenario = ProductPolicy.ParseReceiptCommand("/receipt StarterPack")
		expect(item).toEqual("StarterPack")
		expect(scenario).toEqual("first")
		item, scenario = ProductPolicy.ParseReceiptCommand("/receipt RadarMk1Unlock dup")
		expect(item).toEqual("RadarMk1Unlock")
		expect(scenario).toEqual("dup")
		item, scenario = ProductPolicy.ParseReceiptCommand("/receipt X nonsense")
		expect(item).toEqual("X")
		expect(scenario).toEqual(nil)
		item = ProductPolicy.ParseReceiptCommand("/receipt")
		expect(item).toEqual(nil)
	end)
	it("injects the fault on the last real part: owed for partial, transient for leave", function()
		local rows = Shop.Grants.StarterPack
		local kind, reason = ProductPolicy.FaultFor(rows, "partial")
		expect(kind).toEqual("cosmetic")
		expect(reason).toEqual("Full")
		expect(ProductPolicy.IsTransient(reason)).toEqual(false)
		kind, reason = ProductPolicy.FaultFor(rows, "leave")
		expect(ProductPolicy.IsTransient(reason)).toEqual(true)
		expect(ProductPolicy.FaultFor(rows, "dup")).toEqual(nil)
		expect(ProductPolicy.FaultFor({ { kind = "passFlag" } }, "partial")).toEqual(nil)
	end)
	it("diffs two snapshots and names purchase ids uniquely", function()
		local lines = ProductPolicy.DiffKeys({ a = 1, b = 2 }, { a = 1, b = 3, c = 1 })
		expect(#lines).toEqual(2)
		expect(lines[1]).toEqual("b: 2 -> 3")
		expect(lines[2]).toEqual("c: - -> 1")
		expect(#ProductPolicy.DiffKeys({ a = 1 }, { a = 1 })).toEqual(0)
		expect(ProductPolicy.SimPurchaseId(5, "X", 1) ~= ProductPolicy.SimPurchaseId(5, "X", 2)).toEqual(true)
	end)
	it("a retry of a finished receipt changes nothing in the marks (Finish then IsRecorded)", function()
		local receipts: ReceiptMath.Receipts = {}
		ReceiptMath.Finish(receipts, "sim:1:X:1", 2, 5, 100)
		expect(ReceiptMath.IsRecorded(receipts, "sim:1:X:1")).toEqual(true)
	end)
end)

return true
