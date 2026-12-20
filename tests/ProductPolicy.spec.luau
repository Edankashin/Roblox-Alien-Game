--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local ProductPolicy = require(Shared.ProductPolicy)
local ReceiptMath = require(Shared.ReceiptMath)
local Shop = require(Shared.data.Shop)
local Radar = require(Shared.data.Radar)
local ShelfMath = require(Shared.ShelfMath)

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
	it("RadarMk1Unlock is a once product held off sale with no live id, a Radar1 gear grant and a gear make-good (no Scrap)", function()
		local radar
		for _, item in ipairs(Shop.Items) do
			if item.id == "RadarMk1Unlock" then
				radar = item
			end
		end
		expect(radar ~= nil).toEqual(true)
		expect(radar.once).toEqual(true)
		expect(radar.kind).toEqual("product")
		expect(radar.offSale).toEqual(true)
		expect(radar.productId).toEqual(0) -- nothing live
		local grants = Shop.Grants.RadarMk1Unlock
		expect(#grants).toEqual(1)
		expect(grants[1].kind).toEqual("gear")
		expect(grants[1].id).toEqual("Radar1")
		local goods = Shop.DuplicateGrants.RadarMk1Unlock
		expect(#goods).toEqual(2)
		expect(goods[1].kind).toEqual("powerUp")
		expect(goods[1].id).toEqual("SteadyHands")
		expect(goods[1].amount).toEqual(3)
		expect(goods[2].kind).toEqual("powerUp")
		expect(goods[2].id).toEqual("SpeedBurst")
		expect(goods[2].amount).toEqual(5)
		expect(ShelfMath.IsSellable(radar, grants)).toEqual(false)
	end)
	it("Scrap is never sold or made good: no grant row, Grants or DuplicateGrants, carries a scrap kind", function()
		for _, table_ in ipairs({ Shop.Grants, Shop.DuplicateGrants }) do
			for _, rows in pairs(table_) do
				for _, grant in ipairs(rows) do
					expect((grant.kind :: string) ~= "scrap").toEqual(true)
				end
			end
		end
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


-- The RadarMk1Unlock make-good through the same pure steps Monetization runs (ClaimMode, PartsDone, MarkPart, AddPending, Finish).
-- `profile` is shaped like the saved profile; `deliver` mirrors GrantItem for the gear make-good: decide the mode, hand over each
-- powerUp part (the granter adds to inventory.powerUps, which never expires) and mark it, then record. The two make-good rows are
-- parts 1 and 2 of the receipt.
local GOODS = Shop.DuplicateGrants.RadarMk1Unlock
type Sim = { powerUps: { [string]: number }, scrap: number, purchases: { [string]: number }, shop: { receipts: ReceiptMath.Receipts }, radar: number }
local function newProfile(radar: number): Sim
	return { powerUps = {}, scrap = 0, purchases = {}, shop = { receipts = {} }, radar = radar }
end
-- One delivery attempt. `crashAfterPart` = n models the buyer leaving after part n landed but before Finish (NotProcessedYet);
-- `refuse` = n models part n refused for good (owed, saved as pending, marked done).
local function deliver(profile: Sim, id: string, crashAfterPart: number?, refuse: number?): string
	if ReceiptMath.IsRecorded(profile.shop.receipts, id) then
		return "AlreadyGranted"
	end
	local mode = ProductPolicy.ClaimMode(profile.shop.receipts, profile.purchases, "RadarMk1Unlock", id, true, #GOODS)
	local rows = if mode == "MakeGood" then GOODS else Shop.Grants.RadarMk1Unlock
	local done = ReceiptMath.PartsDone(profile.shop.receipts, id)
	for index, grant in ipairs(rows) do
		if index > done then
			if refuse == index then
				ProductPolicy.AddPending(profile.purchases, "RadarMk1Unlock", index, mode == "MakeGood")
			elseif grant.kind == "gear" then
				profile.radar = math.max(profile.radar, 1) -- Shop.GrantGear: raises, never lowers
			else
				profile.powerUps[grant.id :: string] = (profile.powerUps[grant.id :: string] or 0) + (grant.amount or 0)
			end
			ReceiptMath.MarkPart(profile.shop.receipts, id, index, 1)
			if crashAfterPart == index then
				return "NotProcessedYet"
			end
		end
	end
	profile.purchases.RadarMk1Unlock = (profile.purchases.RadarMk1Unlock or 0) + 1
	ReceiptMath.Finish(profile.shop.receipts, id, #rows, 1, 100)
	return "PurchaseGranted"
end
-- The next-load delivery of owed parts (Monetization.deliverPending): one grant per pending count, the count cleared with it.
local function deliverPending(profile: Sim): number
	local delivered = 0
	for _, owed in ipairs(ProductPolicy.PendingList(profile.purchases)) do
		local grant = (if owed.dup then Shop.DuplicateGrants else Shop.Grants)[owed.itemId][owed.part]
		for _ = 1, owed.count do
			profile.powerUps[grant.id :: string] = (profile.powerUps[grant.id :: string] or 0) + (grant.amount or 0)
			ProductPolicy.ClearPending(profile.purchases, owed.key)
			delivered += 1
		end
	end
	return delivered
end

describe("RadarMk1Unlock receipts", function()
	it("first purchase grants Mk1 and no gear, no Scrap", function()
		local p = newProfile(0)
		expect(deliver(p, "A")).toEqual("PurchaseGranted")
		expect(p.radar).toEqual(1)
		expect(p.scrap).toEqual(0)
		expect(p.powerUps.SteadyHands).toEqual(nil)
	end)
	it("a duplicate payment (another PurchaseId) hands over 3 Steady Hands and 5 Speed Bursts once and never Scrap", function()
		local p = newProfile(0)
		deliver(p, "A")
		expect(deliver(p, "B")).toEqual("PurchaseGranted")
		expect(p.powerUps.SteadyHands).toEqual(3)
		expect(p.powerUps.SpeedBurst).toEqual(5)
		expect(p.scrap).toEqual(0)
		expect(p.radar).toEqual(1)
		expect(p.purchases.RadarMk1Unlock).toEqual(2)
	end)
	it("a replay of the same PurchaseId never pays twice", function()
		local p = newProfile(0)
		deliver(p, "A")
		deliver(p, "B")
		expect(deliver(p, "B")).toEqual("AlreadyGranted")
		expect(deliver(p, "A")).toEqual("AlreadyGranted")
		expect(p.powerUps.SteadyHands).toEqual(3)
		expect(p.powerUps.SpeedBurst).toEqual(5)
	end)
	it("two simultaneous sessions (both claim a receipt before either saved) make-good once per PurchaseId", function()
		-- the second receipt sees the first one's claim in the shared receipts/purchases, so it is the make-good, not a second primary
		local p = newProfile(0)
		ProductPolicy.ClaimMode(p.shop.receipts, p.purchases, "RadarMk1Unlock", "A", true, #GOODS)
		expect(ProductPolicy.ClaimMode(p.shop.receipts, p.purchases, "RadarMk1Unlock", "B", true, #GOODS)).toEqual("MakeGood")
		expect(deliver(p, "A")).toEqual("PurchaseGranted")
		expect(deliver(p, "B")).toEqual("PurchaseGranted")
		expect(deliver(p, "B")).toEqual("AlreadyGranted")
		expect(p.powerUps.SteadyHands).toEqual(3)
		expect(p.powerUps.SpeedBurst).toEqual(5)
	end)
	it("leaving mid make-good (after either part) then a redelivery pays each part exactly once", function()
		for part = 1, #GOODS do
			local p = newProfile(0)
			deliver(p, "A")
			expect(deliver(p, "B", part)).toEqual("NotProcessedYet")
			expect(deliver(p, "B")).toEqual("PurchaseGranted")
			expect(deliver(p, "B")).toEqual("AlreadyGranted")
			expect(p.powerUps.SteadyHands).toEqual(3)
			expect(p.powerUps.SpeedBurst).toEqual(5)
		end
	end)
	it("a refused part (storage or save failure) is owed once and delivered once on the next load; rejoining pays nothing more", function()
		local p = newProfile(0)
		deliver(p, "A")
		expect(deliver(p, "B", nil, 2)).toEqual("PurchaseGranted")
		expect(p.powerUps.SteadyHands).toEqual(3)
		expect(p.powerUps.SpeedBurst).toEqual(nil) -- owed, not yet in the inventory
		local key = ProductPolicy.PendingKey("RadarMk1Unlock", 2, true)
		expect(p.purchases[key]).toEqual(1)
		expect(deliverPending(p)).toEqual(1)
		expect(p.powerUps.SpeedBurst).toEqual(5)
		expect(p.purchases[key]).toEqual(nil)
		expect(deliverPending(p)).toEqual(0) -- a rejoin delivers nothing again
		expect(deliver(p, "B")).toEqual("AlreadyGranted")
		expect(p.powerUps.SpeedBurst).toEqual(5)
	end)
	it("an owner of Mk2 or Mk3 who buys it keeps the higher tier and still gets the make-good on a duplicate", function()
		for _, tier in ipairs({ 2, 3 }) do
			local p = newProfile(tier)
			expect(deliver(p, "A")).toEqual("PurchaseGranted")
			expect(p.radar).toEqual(tier)
			expect(deliver(p, "B")).toEqual("PurchaseGranted")
			expect(p.radar).toEqual(tier)
			expect(p.powerUps.SteadyHands).toEqual(3)
			expect(p.powerUps.SpeedBurst).toEqual(5)
			expect(p.scrap).toEqual(0)
		end
	end)
	it("the make-good gear is sellable power-ups from data/PowerUps and is valued under the 149 Robux paid", function()
		local price = { SteadyHands = 79 / 3, SpeedBurst = 49 / 5 } -- per unit from SteadyHandsx3 and SpeedBurstx5
		local value = 0
		for _, grant in ipairs(GOODS) do
			expect(grant.kind).toEqual("powerUp")
			value += (price[grant.id :: string] or math.huge) * (grant.amount or 0)
		end
		expect(value <= 149).toEqual(true)
	end)
	it("the simulator knows the make-good scenarios and faults the last make-good part", function()
		for _, word in ipairs({ "dupretry", "dupleave", "duppartial" }) do
			local item, scenario = ProductPolicy.ParseReceiptCommand("/receipt RadarMk1Unlock " .. word)
			expect(item).toEqual("RadarMk1Unlock")
			expect(scenario).toEqual(word)
		end
		local kind, reason = ProductPolicy.FaultFor(Shop.DuplicateGrants.RadarMk1Unlock, "duppartial")
		expect(kind).toEqual("powerUp")
		expect(reason).toEqual("Full")
		kind, reason = ProductPolicy.FaultFor(Shop.DuplicateGrants.RadarMk1Unlock, "dupleave")
		expect(kind).toEqual("powerUp")
		expect(ProductPolicy.IsTransient(reason)).toEqual(true)
	end)
end)

return true
