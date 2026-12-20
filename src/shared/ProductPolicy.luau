--!strict
-- The purchase policy decisions behind Monetization (pure, so tests/ProductPolicy.spec.luau checks each one).
-- Owner rule: a player who paid is never left without fulfilment. A receipt is never answered PurchaseGranted for an undelivered
-- benefit, is never discarded and never stays NotProcessedYet for a reason that will not change. So:
--   * a `once` product that is already owned is fulfilled again with its make-good (data/Shop DuplicateGrants), never refused;
--   * a grant part its owner refuses for good (storage full, unknown id, no granter) is saved as a PENDING entitlement in
--     profile.purchases ("pending:<item>:<part>:<p|d>" -> copies owed) and delivered on a later load; the receipt is finished;
--   * only a refusal that a retry can fix (the buyer left, no profile) answers NotProcessedYet.
-- Pending entries live in profile.purchases (a plain string -> number map every schema version already saves), so no schema field
-- and no migration is needed. See docs/production/reviews/2026-12-19_purchase_policy.md.
local ReceiptMath = require(script.Parent.ReceiptMath)

local ProductPolicy = {}

export type Mode = "Primary" | "MakeGood"
export type Pending = { key: string, itemId: string, part: number, dup: boolean, count: number }

local PENDING_PREFIX = "pending:"

-- Primary: the item's own grants. MakeGood: a `once` product that is already owned; the player paid again, so they get the
-- product's duplicate grants instead (ownership is decided here, from saved purchases, never from UI state).
function ProductPolicy.ReceiptMode(once: boolean, ownedCount: number): Mode
	if once and ownedCount > 0 then
		return "MakeGood"
	end
	return "Primary"
end

-- Decides, and remembers, whether this receipt is the primary purchase or a make-good. ONE call with no yield, meant to run inside
-- the same PlayerData.Update that writes the marks, so the decision and the claim land in one save: the first receipt for a `once`
-- item claims it ("claim:<item>:<id>"), any other receipt for it (whichever finishes first) sees the claim or the saved count and
-- becomes the make-good. The answer is stored on the receipt ("<id>#mode"), so a retry after a failure keeps its mode.
function ProductPolicy.ClaimMode(receipts: ReceiptMath.Receipts, purchases: { [string]: number }, itemId: string, purchaseId: string, once: boolean, now: number): Mode
	if not once then
		return "Primary"
	end
	local stored = receipts[ReceiptMath.ModeKey(purchaseId)]
	if stored ~= nil then
		return if stored == 2 then "MakeGood" else "Primary"
	end
	local mine = ReceiptMath.ClaimKey(itemId, purchaseId)
	local taken = (purchases[itemId] or 0) > 0
	if not taken then
		local prefix = "claim:" .. itemId .. ":"
		for key in pairs(receipts) do
			if key ~= mine and string.sub(key, 1, #prefix) == prefix then
				taken = true
				break
			end
		end
	end
	if taken then
		receipts[ReceiptMath.ModeKey(purchaseId)] = 2
		return "MakeGood"
	end
	receipts[mine] = now
	receipts[ReceiptMath.ModeKey(purchaseId)] = 1
	return "Primary"
end

-- Reasons a retry can fix: the profile is gone (the buyer left or has not loaded). Every other refusal repeats forever.
local TRANSIENT: { [string]: boolean } = { NoProfile = true, Leaving = true, PlayerNotHere = true }

function ProductPolicy.IsTransient(reason: string?): boolean
	return reason ~= nil and TRANSIENT[reason] == true
end

function ProductPolicy.PendingKey(itemId: string, part: number, dup: boolean): string
	return PENDING_PREFIX .. itemId .. ":" .. tostring(part) .. ":" .. (if dup then "d" else "p")
end

function ProductPolicy.ParsePendingKey(key: string): (string?, number?, boolean?)
	local itemId, part, which = string.match(key, "^pending:([%w_]+):(%d+):([pd])$")
	local number = if part then tonumber(part) else nil
	if not itemId or not number or not which then
		return nil, nil, nil
	end
	return itemId, number, which == "d"
end

function ProductPolicy.IsPendingKey(key: string): boolean
	return (ProductPolicy.ParsePendingKey(key)) ~= nil
end

function ProductPolicy.AddPending(purchases: { [string]: number }, itemId: string, part: number, dup: boolean)
	local key = ProductPolicy.PendingKey(itemId, part, dup)
	purchases[key] = (purchases[key] or 0) + 1
end

-- One copy delivered: the count goes down and the entry disappears at 0.
function ProductPolicy.ClearPending(purchases: { [string]: number }, key: string)
	local left = (purchases[key] or 0) - 1
	if left > 0 then
		purchases[key] = left
	else
		purchases[key] = nil
	end
end

-- Every owed part, in a fixed order (item, then part), so delivery is deterministic.
function ProductPolicy.PendingList(purchases: { [string]: number }): { Pending }
	local out: { Pending } = {}
	for key, count in pairs(purchases) do
		local itemId, part, dup = ProductPolicy.ParsePendingKey(key)
		if itemId and part and dup ~= nil and count > 0 then
			table.insert(out, { key = key, itemId = itemId, part = part, dup = dup, count = count })
		end
	end
	table.sort(out, function(a, b)
		if a.itemId ~= b.itemId then
			return a.itemId < b.itemId
		end
		if a.part ~= b.part then
			return a.part < b.part
		end
		return (not a.dup) and b.dup
	end)
	return out
end

-- The saved purchase count that means "this item is owned": ignores pending entries.
function ProductPolicy.OwnedCount(purchases: { [string]: number }, itemId: string): number
	return purchases[itemId] or 0
end

export type PromptFacts = {
	kind: string, -- "product" | "pass"
	once: boolean,
	savedCount: number, -- profile.purchases[item]: saved ownership, not UI state
	passOwnedLive: boolean, -- Roblox says the pass is owned this session
	receiptBusy: boolean, -- a receipt for this buyer is being granted right now
	live: boolean,
}

-- nil: the prompt may open. Otherwise the refusal reason the client already understands.
function ProductPolicy.PromptRefusal(facts: PromptFacts): string?
	if facts.kind == "pass" then
		if facts.passOwnedLive or facts.savedCount > 0 then
			return "AlreadyOwned"
		end
	elseif facts.once and facts.savedCount > 0 then
		return "AlreadyOwned"
	end
	if facts.receiptBusy then
		return "Busy" -- the last purchase is still being handed over; ask again in a moment
	end
	if not facts.live then
		return "NotLive"
	end
	return nil
end

-- Studio receipt simulator helpers (Dev "/receipt <itemId> [dup|retry|partial|leave]"). Pure, so tests/ProductPolicy.spec checks them.
export type Scenario = "first" | "dup" | "retry" | "partial" | "leave" | "dupretry" | "dupleave" | "duppartial"
-- dupretry: the make-good's own PurchaseId delivered twice; dupleave: the buyer leaves mid make-good, then returns; duppartial: the
-- make-good part is refused for good (owed) and delivered on the next load. All three need the item bought once first.
local SCENARIOS: { [string]: boolean } = { first = true, dup = true, retry = true, partial = true, leave = true, dupretry = true, dupleave = true, duppartial = true }

-- "/receipt StarterPack dup" -> "StarterPack", "dup". No scenario word means "first". nil item when the text has none; nil scenario
-- when the word is not one of the five (the caller prints the usage).
function ProductPolicy.ParseReceiptCommand(text: string): (string?, Scenario?)
	local item, word = string.match(text, "^/%S+%s+([%w_]+)%s*(%S*)")
	if not item or not word then
		return nil, nil
	end
	if word == "" then
		return item, "first"
	end
	if SCENARIOS[word] then
		return item, word :: Scenario
	end
	return item, nil
end

function ProductPolicy.SimPurchaseId(userId: number, itemId: string, serial: number): string
	return ("sim:%d:%s:%d"):format(userId, itemId, serial)
end

-- A Scrap part of a make-good, as ONE step with no yield (meant to run inside one PlayerData.Update): adds the Scrap and marks the part
-- done together, so a save can never land the Scrap without the mark (or the mark without the Scrap). A part already marked pays
-- nothing, so a retry after a disconnect or a redelivery of the same PurchaseId cannot pay twice. Returns the Scrap paid (0 when done).
-- `ledger` is shaped like the profile (profile.scrap, profile.shop.receipts, profile.purchases), so the caller passes the profile itself.
export type ScrapLedger = { scrap: number, shop: { receipts: ReceiptMath.Receipts, starterSpecies: string? }, purchases: { [string]: number } }
function ProductPolicy.PayScrapPart(ledger: ScrapLedger, purchaseId: string, part: number, amount: number, now: number): number
	if ledger.shop.receipts[ReceiptMath.PartKey(purchaseId, part)] ~= nil or amount <= 0 then
		return 0
	end
	ledger.scrap += amount
	ReceiptMath.MarkPart(ledger.shop.receipts, purchaseId, part, now)
	return amount
end

-- An owed Scrap part delivered on a load: pays one copy and clears one pending count in the same step. Returns the Scrap paid
-- (0 when nothing is owed under `key`).
function ProductPolicy.PayPendingScrap(ledger: ScrapLedger, key: string, amount: number): number
	if (ledger.purchases[key] or 0) <= 0 or amount <= 0 then
		return 0
	end
	ledger.scrap += amount
	ProductPolicy.ClearPending(ledger.purchases, key)
	return amount
end

-- The grant kind a fault is injected on, and the reason it refuses with: partial = a permanent refusal (the part is owed), leave =
-- the buyer vanishing (NoProfile, transient). The LAST part, so earlier parts of a bundle are already marked done when it hits.
function ProductPolicy.FaultFor(rows: { any }, scenario: string): (string?, string?)
	local dupScenario = scenario == "dupleave" or scenario == "duppartial"
	if scenario ~= "partial" and scenario ~= "leave" and not dupScenario then
		return nil, nil
	end
	for index = #rows, 1, -1 do
		local kind: string = rows[index].kind
		if kind ~= "passFlag" then
			return kind, if scenario == "partial" or scenario == "duppartial" then "Full" else "NoProfile"
		end
	end
	return nil, nil
end

-- The keys that differ between two snapshots, sorted, as "key: before -> after" lines ("-" = absent).
function ProductPolicy.DiffKeys(before: { [string]: number }, after: { [string]: number }): { string }
	local keys: { string } = {}
	local seen: { [string]: boolean } = {}
	for _, map in ipairs({ before, after }) do
		for key in pairs(map) do
			if not seen[key] and before[key] ~= after[key] then
				seen[key] = true
				table.insert(keys, key)
			end
		end
	end
	table.sort(keys)
	local lines: { string } = {}
	for _, key in ipairs(keys) do
		table.insert(lines, ("%s: %s -> %s"):format(key, tostring(before[key] or "-"), tostring(after[key] or "-")))
	end
	return lines
end

return ProductPolicy
