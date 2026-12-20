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
