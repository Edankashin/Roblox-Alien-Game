# Purchase policy (round 6, lane PAY, 2026-12-19)

Owner rule: a player who legitimately pays is never left without fulfilment. Never PurchaseGranted for an undelivered benefit, never
a discarded purchase, never a receipt NotProcessedYet forever. No live product id, price or kind in data was changed. Evidence labels:
spec (headless, tests/ProductPolicy.spec.luau, tests/ReceiptMath.spec.luau), reasoned from code. Nothing here ran in Studio or on Roblox.

## What changed

- `src/shared/ProductPolicy.luau` (new, pure): mode decision, race claim, pending entitlements, prompt refusal, transient-vs-permanent.
- `src/shared/ReceiptMath.luau`: `ModeKey`, `ClaimKey`; `Finish` also drops the mode mark.
- `src/shared/data/Shop.luau`: new `DuplicateGrants` table (make-good rows), exported next to `Grants`.
- `src/server/Services/Monetization.luau`: `GrantItem` (make-good, owed parts, default Starter pick on receipts), `deliverPending` on load,
  receipts mapped for off-sale items too, `onPromptPurchase` uses `ProductPolicy.PromptRefusal` from saved ownership.
- `src/client/UI/ShopScreen.luau`: a held once card never prompts; `Busy` refetches purchases (guard only).
- `src/shared/data/Analytics.luau`: events `ShopDuplicate`, `ShopPending`, `ShopPendingDelivered`.

## Policy table

| Item | Kind in data | Live id | Grants | Right kind? | Policy |
|---|---|---|---|---|---|
| StarterPack 199 | product, once | 3717062435 | Rare alien (the saved pick), Boots, 5 Speed Burst, HoverSkinStarter | Yes: mixed permanent and consumable, so a once product with saved ownership (purchases) | Prompt refused when saved count > 0. A second receipt is a make-good (below). |
| DirectRare 99, DirectEpic 199 | product | 0 | none | Repeatable is right (an alien each) | Not sellable (no id, no Grants): never mapped. When created, add Grants first or its receipts answer NotProcessedYet. |
| CompanionSlot4 249 | pass | 2037728282 | passFlag | Yes (permanent) | Read live from `UserOwnsGamePassAsync` on join and after a prompt. Nothing saved. |
| StorageBoost 149 | pass | 2037404298 | passFlag | Yes | Same. |
| SlotEveryStation1 399 / 2 799 | pass | 2013608394 / 2036258305 | slots +1 / +2 | Yes | One-time grant on first sight, recorded in purchases (also found on join when bought elsewhere or offline). |
| AutoCollect 199 | pass | 0 | none | Yes | Not sellable until it has an id and a Grants row. |
| AutoOptimize 299 | pass | 2014838379 | passFlag | Yes | Read live. |
| ExplorerPack 399 | pass | 2014814394 | Boots, Hoverboard, Radar1 | Yes | One-time grant, recorded. Gear already owned counts as delivered. |
| ModuleRush 59 | product | 0 | none | Unknown (benefit undefined) | Not sellable. |
| RadarMk1Unlock 149 | product | 0 | none | NO: a permanent benefit as a repeatable product; a second buy would give nothing | Recommend a pass or a once product before it is created. |
| ScannerPulse1 9, SpeedBurstx5 49, SteadyHandsx3 79, ScrapMagnetx3 99 | product | live | power-ups | Yes (consumables, repeatable) | Every receipt grants; no ownership. |
| ServerLuck2x 249 / 4x 999 | product, paidRandom | live | server luck 900 s | Yes (consumable) | Prompt hidden and refused where paid random is restricted; a receipt that still arrives is fulfilled. |
| Spins1/5/12 | product, offSale, paidRandom | live | banked spins | Yes (consumable) | Prompt closed (off sale); a receipt for a purchase made before the hold is still fulfilled (new: receipts are mapped for off-sale items). |

## The once-product hole (StarterPack bought twice)

Before: the second receipt hit `AlreadyOwned`, answered NotProcessedYet forever. Now:

(a) Prompt: `onPromptPurchase` refuses from `profile.purchases` (saved), not UI state; the client mirrors it and also refuses while a
receipt for that buyer is being granted (`Busy`), closing the window where the first purchase is paid but not yet saved.

(b) A receipt for an owned once product is fulfilled with `Shop.DuplicateGrants[item]`, the receipt id recorded, the profile saved, then
PurchaseGranted, and `ShopDuplicate` is logged. Proposed make-good for StarterPack (OWNER APPROVAL NEEDED for the content): the Rare
alien again (the saved pick), 5 Speed Burst and 3 Steady Hands, about 150 Robux of the 199 paid. No Scrap. The gear and the skin are
not repeated (owned for good, a second copy is worth nothing). If the owner wants a different make-good, only that data row changes.
A once product with no make-good row still finishes the receipt (loud warning); a spec makes that case a test failure.

(c) The race: the mode is decided and claimed in one `PlayerData.Update` with no yield (`ProductPolicy.ClaimMode`): the first receipt
for the item writes `claim:<item>:<PurchaseId>` and `<PurchaseId>#mode`; any other receipt sees the claim (or saved count) and becomes the
make-good; a retry keeps its stored mode. Per server, receipts of one buyer also take turns (`receiptBusy`). Across servers: a profile is
session locked to one server, and a receipt for a player not in that server answers NotProcessedYet, so only the server holding the
profile can grant; two servers cannot both see "not owned". A stale lock handover is the same as any save race and is covered by the saved
claim and receipt marks (saved before PurchaseGranted).

## Partial fulfilment

A part is one entry of the item's grant list. Marks (`<id>#<n>`) skip finished parts on retry (round 5). Now:
- Transient refusal (`NoProfile`: the buyer left): the call fails, NotProcessedYet, resumes on return.
- Any other refusal (a full cap, unknown id, no granter, wrong tier): the part is saved as `pending:<item>:<part>:<p|d>` in
  `profile.purchases` (owed copies), the part is marked done, the receipt finishes and `ShopPending` is logged. `deliverPending` retries
  every owed part on each load (after the pass check) and logs `ShopPendingDelivered`. Nothing loops and nothing is lost. A part that
  stays refused is retried each join until a data or code fix lands: owner support should watch `ShopPending` without a matching delivered.
- A Starter Pack receipt with no pick takes `Shop.StarterChoices[1]` (Rocklobber) and saves it, instead of NotProcessedYet forever. The
  prompt still asks for the pick first.
- Paid aliens bypass the storage cap, slots clamp, gear counts owned as done, power-ups and spins have no cap: in current data no
  granter refuses permanently, so this is a safety net, proven by spec only for the policy math.

## Entitlement migration

- A pass bought offline or on another server: `checkPasses` runs on every join (retried), and an owned pass with one-time grants and no
  saved count is granted then (source `owned`, now with part marks so a refused part is owed, not lost). Flag-only passes need no record.
- Pending entries and ownership counts live in `profile.purchases` (a string-to-number map). ProfileSchema (src/server) never rewrites
  or filters `purchases`, and v4 creates `shop.receipts`, so they survive migrations. No schema change needed. Any future migration must
  keep keys starting `pending:` and `claim:` (receipts) intact.

## Owner decisions and risks

1. Approve or change the StarterPack make-good (Rare again + 5 Speed Burst + 3 Steady Hands).
2. RadarMk1Unlock should not be created as a repeatable product; make it a pass or once product.
3. If every pass lookup fails (a Roblox outage), flag-only passes (Companion, Storage, AutoOptimize) read as not owned for that session.
   A saved ownership cache would fix it; it needs Economy and Companions to read it (other lanes).
4. A receipt for a product id not in data (created on the dashboard, no row, or a row with no Grants) still answers NotProcessedYet:
   the server cannot know what to give. Prompts never open for these; only a direct dashboard purchase could. Keep ids at 0 until Grants exist.
5. Unproven: real Roblox receipts, two-server race, DataStore failure. Prove in a private server with two clients and a test product.

## Round 7 local test harness

Owner (round 7): implement and test the reconciliation locally; no live product changes, no live compensation. Evidence: spec (headless)
plus a Studio command that has NOT been run in Studio by this lane (analyzed only). Nothing here calls MarketplaceService prompts or any
live product API; the simulator maps fake negative product ids that exist only in `Monetization` and refuses outside `RunService:IsStudio()`.

Run in Studio (Play, chat): `/receipt <itemId> [first|dup|retry|partial|leave]`, item must be a `product` in `data/Shop` (the item need not
have a live id). Each step prints the decision and the `purchases.*` / `receipts.*` keys it changed ("keys touched").
- `/receipt StarterPack` : first purchase. Expect PurchaseGranted, `purchases.StarterPack: - -> 1`, the Rare alien, Boots, 5 Speed Burst, skin.
- `/receipt StarterPack dup` : a second receipt (a first one runs first if not owned). Expect PurchaseGranted, count 2, the DuplicateGrants
  (Rare alien again, 5 Speed Burst, 3 Steady Hands), no second Boots or skin. A proposal; owner has not approved the content.
- `/receipt SpeedBurstx5 retry` : the same PurchaseId twice. Second call: PurchaseGranted, "keys touched: none", nothing new granted.
- `/receipt StarterPack partial` : the last part (cosmetic) refuses "Full". Expect PurchaseGranted, a `purchases.pending:StarterPack:4:p` key;
  the command then runs the load-time delivery (`DevDeliverPending`) and the key goes away.
- `/receipt StarterPack leave` : the last part answers NoProfile (buyer gone mid-grant). Expect NotProcessedYet with the earlier parts marked
  (`receipts.<id>#1..3`), then the same receipt again gives PurchaseGranted without repeating them.
- `/receipt RadarMk1Unlock` then `... dup` : first buy records the item with nothing to hand over (no Grants row); the second is a make-good
  with no row: loud DATA BUG warning, finishes, grants nothing twice. Count rises to 2 only as a record.

RadarMk1Unlock was a repeatable product in data (a permanent unlock; a second buy would give nothing). It is now `once = true`. It still has
no live id, no Grants row and no DuplicateGrants row, so no real receipt can reach it; the spec "every once product has a make-good row"
now applies to sellable once products (live id). Before the product is created it needs a Grants row (Radar1 via `gear`) and a make-good row.

## Round 8 (lane C): RadarMk1Unlock grant and duplicate make-good

Owner (R-ASK-017, development only, pending final price and compensation review): RadarMk1Unlock stays a once-only permanent entitlement; a genuinely
separate duplicate payment returns 1,500 Scrap once; a replay of the same PurchaseId never pays; no Robux-to-Scrap exchange; product kept off sale.

- `data/Shop.luau`: item is `once = true, offSale = true, productId = 0` (not live, not sellable). `Grants.RadarMk1Unlock = { gear Radar1 }` (Shop.GrantGear raises
  gear.radar to 1 and NEVER lowers it: an owner of Mk2 or Mk3 keeps the higher tier, the part counts as done). `DuplicateGrants.RadarMk1Unlock = { scrap 1500 }`,
  equal to `data/Radar[1].scrap` (spec).
- New grant kind `scrap`, allowed only in a DuplicateGrants row (spec fails a Grants row that uses it).
- `Monetization.payScrapPart` and `ProductPolicy.PayScrapPart`: the Scrap and the receipt's part mark are written in ONE `PlayerData.Update`, so a save
  cannot land the Scrap without the mark or the mark without the Scrap. The existing machinery does the rest: `ClaimMode` stores `<id>#mode = 2` so a retry
  stays a make-good; `PartsDone` skips a marked part; `Finish` records the id so `Decide` answers AlreadyGranted on a redelivery; a transient `NoProfile`
  (buyer left) fails the call and the same receipt resumes on return; a permanent refusal is saved as `pending:RadarMk1Unlock:1:d` and `deliverPending`
  pays it on the next load through `ProductPolicy.PayPendingScrap` (Scrap and cleared count in one Update).
- Evidence: spec only (`tests/ProductPolicy.spec.luau`, "RadarMk1Unlock receipts": first, duplicate, replay of the same id, leave mid-grant, Mk2 and Mk3
  owners). The Studio run of `/receipt` is the coordinator's.

### Studio scenarios for `/receipt RadarMk1Unlock`

Works today: `first` (Radar1, no Scrap), `dup` (first then a second id: 1,500 Scrap), `retry` (same id twice: nothing on the second), `partial` and `leave`
(these fault the primary gear part). Setup for the no-downgrade case: `/radar 2`, then `/receipt RadarMk1Unlock first` and `dup` (tier stays 2); Mk3: `/gear Radar3`
first (Dev's `/radar 3` refuses, Mk3 has no buy rule).
NEW scenarios need Dev.luau (not lane C's file). `ProductPolicy.ParseReceiptCommand` and `FaultFor` already accept `dupretry`, `dupleave`, `duppartial` and fault the
`scrap` kind on `DuplicateGrants`. Exact change for Dev.receiptSim (add before the final `else`; and extend the usage string):

```lua
	elseif scenario == "dupretry" or scenario == "dupleave" or scenario == "duppartial" then
		local profile = PlayerData.Get(player)
		if profile and (profile.purchases[itemId] or 0) == 0 then
			receiptStep(player, itemId, newId(), "first purchase")
		end
		local goods = ShopData.DuplicateGrants[itemId] or {}
		local id = newId()
		if scenario == "dupretry" then
			receiptStep(player, itemId, id, "make-good, first call")
			receiptStep(player, itemId, id, "same PurchaseId again (must touch nothing)")
		else
			local faultKind, faultReason = ProductPolicy.FaultFor(goods, scenario)
			if not faultKind or not faultReason then
				print(("[%s] dev: /receipt %s: no make-good part to refuse"):format(Config.WorkingTitle, itemId))
				return
			end
			Monetization.DevSetFault(player, faultKind, faultReason)
			receiptStep(player, itemId, id, if scenario == "duppartial" then "make-good part refused" else "buyer gone mid make-good")
			Monetization.DevSetFault(player, nil, nil)
			if scenario == "duppartial" then
				print(("[%s] dev: next load delivered %d owed part(s)"):format(Config.WorkingTitle, Monetization.DevDeliverPending(player)))
			else
				receiptStep(player, itemId, id, "buyer back, same receipt")
			end
		end
```
Expected: `dupretry` second call "keys touched: none", Scrap +1,500 once; `dupleave` NotProcessedYet then PurchaseGranted, +1,500 once; `duppartial`
PurchaseGranted with `purchases.pending:RadarMk1Unlock:1:d`, then the delivery adds 1,500 once and the key goes. Check the Scrap in the HUD or `profile.scrap`.

### Radar Mk1 versus the archived design (item 2a)

Checked data/Radar.luau and Client/UI/RadarColumn.luau: 120 studs (`Radar[1].range`), 5 slots, nearest first (`RadarMath.Offer`), shadow until caught
and the real thumbnail after (`RadarMath.Shadowed`), no names, distances, directions or rarity on the column (only a "?" glyph when a model is missing),
Secret never listed (`RadarMath.TierListed`), earned by Field Notes step 2 (`Quests` W1S2 pays `Radar1`) or bought for 1,500 Scrap at any time (`Shop`
`RADAR_BUYABLE[1] = always`). No behavioural gap. One comment fixed: data/Radar said "1,500 Scrap after Field Notes 2", which read as a gate; the `unlock`
field is only a note. New spec rows pin range 120, slots 5, scrap 1500, and that the Mk1 row carries no extra field.

### Criticism: is a Scrap make-good consistent with "Scrap is never sold for Robux"? (item 2d)

Not strictly. CLAUDE.md says "One currency, Scrap. It is never sold for Robux." A payer who pays twice and receives 1,500 Scrap has been given Scrap in return
for Robux, and a deliberate double payment would then be a (poor, 149 Robux for 1,500 Scrap, which Mk1 itself costs free in play) Robux-to-Scrap route. It is
also not a refund. Risks: it sets a precedent that Scrap can be an apology currency; a support or Roblox policy reviewer may read it as selling currency; and
a player could find that two buys is "Mk1 plus 1,500 Scrap".
Safest options, in order: (1) the owner's make-good is kept as implemented, development only, documented as a one-off compensation and never advertised, not
purchasable by design (the prompt refuses an owned once product, `onPromptPurchase`, so a duplicate can only arise from a race or a stale client); (2) change the
row to a non-Scrap make-good (3 Steady Hands and 5 Speed Burst, like StarterPack, about 150 Robux of value) with no rule change; (3) give the genuine refund
route: Roblox support refunds a developer product on request, and the game offers no compensation. Wording if (1) stays: amend the CLAUDE.md rule to "Scrap is
never sold for Robux. The only Scrap a Robux receipt can pay is a one-off make-good for a duplicate payment of a once-only item, equal to that item's Scrap
price (data/Shop DuplicateGrants)." Recommendation: ship (2) unless the owner insists; the implementation keeps (1) and changing it is one data row.

## Round 9: radar compensation is gear, never Scrap (owner decision, ROUND_9_DIRECTIVE section 2)

The 1,500 Scrap make-good for `RadarMk1Unlock` is gone. A second, genuinely separate payment for the Mk1 radar now hands over deterministic gear:
`DuplicateGrants.RadarMk1Unlock = 3 SteadyHands + 5 SpeedBurst` (powerUp rows, in that order). Value: 3 Steady Hands is 79 Robux (SteadyHandsx3) and 5 Speed Bursts is
49 Robux (SpeedBurstx5), so 128 Robux of the 149 paid. PROPOSED amounts; the owner still reviews the value before the product goes live (it stays `offSale`, `productId 0`).

- Storage: the powerUp granter (Buffs) adds to `inventory.powerUps[id]`, a plain count that never expires. Only using one starts a timed buff, so the gear waits until the player chooses.
- The earned Radar Mk1 unlock (Field Notes W1S2) and `Shop.GrantGear` (never lowers a tier) are untouched; a Mk2 or Mk3 owner keeps the tier.
- The `scrap` grant kind is removed entirely (ShopGrant type, `Monetization.payScrapPart` and its pending branch, `ProductPolicy.PayScrapPart` and `PayPendingScrap`). `tools/lint_data.py`
  fails any DuplicateGrants row of kind `scrap` or any make-good power-up not `sellable`; the spec checks Grants and DuplicateGrants carry no `scrap`.
- Failure cases, all in `tests/ProductPolicy.spec.luau` ("RadarMk1Unlock receipts"): same PurchaseId twice (AlreadyGranted, nothing added); disconnect after either part then
  redelivery (each part once, part marks); a refused part owed as `pending:RadarMk1Unlock:2:d`, delivered once on next load, a rejoin delivers nothing; two simultaneous sessions
  (the second receipt is the make-good via ClaimMode, each PurchaseId pays once); Mk2/Mk3 owner keeps the tier. A part's grant and its mark run in one tick (PlayerData.Update does not yield).
- Dev `/receipt RadarMk1Unlock dup|dupretry|dupleave|duppartial` now prints `make-good gear: 3 SteadyHands + 5 SpeedBurst` and the `powerUps.SteadyHands` / `powerUps.SpeedBurst`
  key changes in the diff; `profile.scrap` does not move. The earlier Scrap criticism above (item 2d) is resolved by option (2).
