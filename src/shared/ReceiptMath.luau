--!strict
-- The decisions behind Monetization's ProcessReceipt, pure so the headless specs can check every case (tests/ReceiptMath.spec.luau).
-- A receipt for an item with several grants is applied part by part (each part belongs to another service), so a retry after a
-- crash or a failed save must not repeat the parts already handed over. Progress rides in profile.shop.receipts itself, no new
-- schema field: a finished part is the key "<PurchaseId>#<n>" -> os.time(), the finished receipt is "<PurchaseId>" -> os.time().
-- Both live in the same table, so they are saved together and pruned together (the oldest go first, Config.ReceiptMemory).
local ReceiptMath = {}

export type Receipts = { [string]: number }
export type Verdict = "Grant" | "AlreadyGranted" | "Retry"

function ReceiptMath.PartKey(purchaseId: string, part: number): string
	return purchaseId .. "#" .. tostring(part)
end

-- Mode and claim marks of a `once` product's receipt (ProductPolicy.ClaimMode): "<id>#mode" -> 1 (Primary) or 2 (MakeGood), and
-- "claim:<item>:<id>" -> os.time() for the receipt that took the item's one primary grant. Same table, so saved and pruned with the rest.
function ReceiptMath.ModeKey(purchaseId: string): string
	return purchaseId .. "#mode"
end

function ReceiptMath.ClaimKey(itemId: string, purchaseId: string): string
	return "claim:" .. itemId .. ":" .. purchaseId
end

-- Is this receipt finished (all parts granted and the id recorded)?
function ReceiptMath.IsRecorded(receipts: Receipts, purchaseId: string): boolean
	return receipts[purchaseId] ~= nil
end

-- Parts 1..n already handed over (the first gap ends the run, so parts are always applied in order).
function ReceiptMath.PartsDone(receipts: Receipts, purchaseId: string): number
	local done = 0
	while receipts[ReceiptMath.PartKey(purchaseId, done + 1)] ~= nil do
		done += 1
	end
	return done
end

function ReceiptMath.MarkPart(receipts: Receipts, purchaseId: string, part: number, now: number)
	receipts[ReceiptMath.PartKey(purchaseId, part)] = now
end

-- Keeps the newest `memory` entries, never the ones in `protect`. Oldest first out; equal times go by key so it is deterministic.
function ReceiptMath.Prune(receipts: Receipts, memory: number, protect: { [string]: boolean }?)
	local keys: { string } = {}
	local total = 0
	for key in pairs(receipts) do
		total += 1
		if not (protect and protect[key]) then
			table.insert(keys, key)
		end
	end
	local excess = total - memory
	if excess <= 0 then
		return
	end
	table.sort(keys, function(a, b)
		local ta, tb = receipts[a], receipts[b]
		if ta ~= tb then
			return ta < tb
		end
		return a < b
	end)
	for index = 1, math.min(excess, #keys) do
		receipts[keys[index]] = nil
	end
end

-- The receipt is whole: record the id, drop its part marks, prune. One call, no yield, so it lands in one save.
function ReceiptMath.Finish(receipts: Receipts, purchaseId: string, parts: number, now: number, memory: number)
	for part = 1, parts do
		receipts[ReceiptMath.PartKey(purchaseId, part)] = nil
	end
	receipts[ReceiptMath.ModeKey(purchaseId)] = nil
	receipts[purchaseId] = now
	ReceiptMath.Prune(receipts, memory, { [purchaseId] = true })
end

export type Facts = {
	itemKnown: boolean, -- the product id maps to a sold item
	playerHere: boolean, -- the buyer is in this server
	leaving: boolean, -- the buyer's leave save is running
	profileLoaded: boolean,
	recorded: boolean, -- the receipt id is already in the profile
	inFlight: boolean, -- another ProcessReceipt for this id is still running
}

-- Grant: apply the item. AlreadyGranted: the id is recorded, only the save must be confirmed. Retry: answer NotProcessedYet
-- (Roblox asks again), with the reason for the log.
function ReceiptMath.Decide(facts: Facts): (Verdict, string?)
	if facts.inFlight then
		return "Retry", "InFlight"
	end
	if not facts.itemKnown then
		return "Retry", "UnknownProduct"
	end
	if not facts.playerHere then
		return "Retry", "PlayerNotHere"
	end
	if facts.leaving then
		return "Retry", "Leaving"
	end
	if not facts.profileLoaded then
		return "Retry", "NoProfile"
	end
	if facts.recorded then
		return "AlreadyGranted", nil
	end
	return "Grant", nil
end

return ReceiptMath
