--!strict
-- ServerScriptService.Server.Services.Monetization: the Robux launch shop (Shared/data/Shop).
-- The server owns every purchase: the client sends an item id and nothing else, and this service
-- prompts the Roblox purchase (so product and pass ids never leave the server), processes developer
-- product receipts idempotently (profile.shop.receipts remembers every granted PurchaseId, pruned to
-- Config.ReceiptMemory), detects game passes on join (UserOwnsGamePassAsync, retried
-- Config.PassCheckRetries times) and when a prompt finishes, and hands each item's grants
-- (Shop.Grants, in order) to the service that owns that kind of thing. Scrap is never sold; no Grants row
-- writes profile.scrap (only a DuplicateGrants make-good row may, payScrapPart). The two Server Luck products are the only paid random items and are hidden
-- and refused where PolicyService says ArePaidRandomItemsRestricted.
--
-- Requires run one way: this module requires PlayerData, Analytics, Net, Config, the data tables and
-- Species only. Every other service requires this one and registers a granter at Init
-- (SetGranter: Economy for alien and slots, Shop for gear, Gifts for spins, Buffs for powerUp); the
-- kinds serverLuck (shared luck, broadcast to everyone), cosmetic (an owned id in profile.purchases) and
-- passFlag (nothing to grant: the owning service reads OwnsPass live) are handled here. Buffs adds
-- ServerLuckBonus to every luck number and registers its LuckChanged broadcast through
-- OnServerLuckChanged, so this module never requires Buffs back.
-- Economy does the same for the StorageBoost pass: OnPassChanged tells it a pass was bought (or owned by Dev), so it re-pushes
-- the alien storage cap; the cap itself reads OwnsPass live.
--
-- Monetization.GiftServerLuck opens the same window for a name instead of a buyer: the developer panel's
-- gifted luck (Admin) is the same mechanic as a bought one, as the design says, so it shares the bonus and
-- clock rules, the broadcast and the listeners. Nothing is sold or recorded for it.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.types.Types)
local Config = require(Shared.data.Config)
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local ShopData = require(Shared.data.Shop)
local Species = require(Shared.data.Species)
local AnalyticsData = require(Shared.data.Analytics)
local Net = require(Shared.Net)
local ShelfMath = require(Shared.ShelfMath)
local ReceiptMath = require(Shared.ReceiptMath)
local ProductPolicy = require(Shared.ProductPolicy)
local PlayerData = require(script.Parent.PlayerData)
local Analytics = require(script.Parent.Analytics)

local Monetization = {}

export type Grant = ShopData.ShopGrant
export type GrantSource = "receipt" | "pass" | "dev" | "owned" -- owned: a pass found on join whose one-time grants were never applied (bought on the website, or before the grants existed); analytics must not count it as a purchase
export type Granter = (Player, Grant) -> (boolean, string?)

type ServerLuck = { bonus: number, endsAt: number, playerName: string }

local SNAPSHOT_RATE_PER_SECOND = 2 -- GetPurchases, PromptPurchase and GetPolicy calls per player per second
local CHOICE_RATE_PER_SECOND = 4 -- SetStarterChoice calls per player per second
local PASS_RETRY_SECONDS = 1 -- pause between UserOwnsGamePassAsync attempts

-- Catalog views ----------------------------------------------------------

local ITEMS_BY_ID: { [string]: ShopData.ShopItem } = {}
local ITEMS_BY_PRODUCT: { [number]: ShopData.ShopItem } = {} -- live developer product ids with a Grants row only (never 0)
local ITEMS_BY_PASS: { [number]: ShopData.ShopItem } = {} -- live game pass ids with a Grants row only (never 0)
local LAUNCH_IDS: { [string]: boolean } = {} -- what the launch shop sells (Shop.Launch sections)
local LAUNCH_PASSES: { ShopData.ShopItem } = {} -- the passes checked on every join
local STARTER_CHOICES: { [string]: boolean } = {}

for _, item in ipairs(ShopData.Items) do
	ITEMS_BY_ID[item.id] = item
	-- An item with an id but no Grants row (a product made on the dashboard before its feature exists) is never mapped: its
	-- receipt answers NotProcessedYet (no Robux kept) instead of being granted nothing.
	-- A receipt (or a pass found on join) is fulfilled for any item with a dashboard id and a Grants row, even one held off sale:
	-- a player who paid before the hold must still get it (owner rule). Off sale only closes the prompt (onPromptPurchase).
	local liveId = if item.kind == "pass" then item.passId or 0 else item.productId or 0
	local rows = ShopData.Grants[item.id]
	if liveId ~= 0 and rows ~= nil and #rows > 0 then
		if item.kind == "product" then
			ITEMS_BY_PRODUCT[item.productId or 0] = item
		else
			ITEMS_BY_PASS[item.passId or 0] = item
		end
	elseif liveId ~= 0 then
		warn(("[%s] Monetization: %s has a dashboard id but no Shop.Grants row; it is not sold"):format(Config.WorkingTitle, item.id))
	end
end
for _, section in ipairs(ShopData.Launch) do
	for _, id in ipairs(section.items) do
		LAUNCH_IDS[id] = true
		local item = ITEMS_BY_ID[id]
		if item and item.kind == "pass" then
			table.insert(LAUNCH_PASSES, item)
		end
	end
end
for _, id in ipairs(ShopData.StarterChoices) do
	STARTER_CHOICES[id] = true
end

-- State -------------------------------------------------------------------

local granters: { [string]: Granter } = {}
local passes: { [number]: { [string]: boolean } } = {} -- owned passes this session, by UserId -> item id
local policyCache: { [number]: boolean } = {} -- ArePaidRandomItemsRestricted once fetched, by UserId
local serverLuck: ServerLuck? = nil
local luckListeners: { (boolean) -> () } = {} -- Buffs.PushLuckAll, see the header
local passListeners: { (Player, string) -> () } = {} -- Economy's storage push: a pass was bought or dropped this session
local luckLoopRunning = false
local receiptsInFlight: { [string]: boolean } = {} -- PurchaseIds whose ProcessReceipt is still running (a grant or the save yields)
local receiptBusy: { [number]: boolean } = {} -- UserIds with a receipt being granted: one at a time per player (a `once` product checked twice would grant twice)
local devItems: { [number]: ShopData.ShopItem } = {} -- Studio receipt simulator only: fake negative product ids -> item (DevReceipt)
local devFault: { [number]: { kind: string, reason: string } } = {} -- Studio only: a grant kind that refuses, by UserId
local RECEIPT_WAIT_SECONDS = 15 -- how long a second receipt for the same player waits its turn before asking Roblox to retry

-- Helpers -----------------------------------------------------------------

local function grantsOf(itemId: string): { Grant }
	return ShopData.Grants[itemId] or {}
end

-- A pass with something to hand over once (slots, gear); a flag-only pass is read live and never recorded.
local function hasOneTimeGrants(itemId: string): boolean
	for _, grant in ipairs(grantsOf(itemId)) do
		if grant.kind ~= "passFlag" then
			return true
		end
	end
	return false
end

local function ownedPasses(userId: number): { [string]: boolean }
	local owned = passes[userId]
	if not owned then
		owned = {}
		passes[userId] = owned
	end
	return owned
end

local function purchasesState(player: Player, profile: Types.Profile): Types.PurchasesState
	return { purchases = profile.purchases, passes = ownedPasses(player.UserId), starterSpecies = profile.shop.starterSpecies }
end

local function pushPurchases(player: Player)
	local profile = PlayerData.Get(player)
	if profile then
		Net.event("PurchasesChanged"):FireClient(player, purchasesState(player, profile))
	end
end

-- Server luck ------------------------------------------------------------

local function luckSnapshot(): Types.ServerLuckState
	local running = serverLuck
	if not running then
		return nil
	end
	return { bonus = running.bonus, secondsLeft = math.max(0, running.endsAt - os.time()), playerName = running.playerName }
end

local function broadcastLuck()
	Net.event("ServerLuckChanged"):FireAllClients(luckSnapshot())
end

-- Each listener runs in its own thread so one failing service cannot stall a purchase.
local function firePassListeners(player: Player, itemId: string)
	for _, callback in ipairs(passListeners) do
		task.spawn(callback, player, itemId)
	end
end

local function fireLuckListeners(active: boolean)
	for _, callback in ipairs(luckListeners) do
		task.spawn(callback, active)
	end
end

-- Re-pushes the countdown every ServerLuckPushSeconds while the luck runs, then ends it: nil to every
-- client and the listeners hear the end. One loop at a time; an extension just moves endsAt.
local function runLuckLoop()
	if luckLoopRunning then
		return
	end
	luckLoopRunning = true
	task.spawn(function()
		while true do
			local running = serverLuck
			if not running then
				break
			end
			local left = running.endsAt - os.time()
			if left <= 0 then
				break
			end
			task.wait(math.min(Config.ServerLuckPushSeconds, left))
			if serverLuck then
				broadcastLuck()
			end
		end
		serverLuck = nil
		luckLoopRunning = false
		broadcastLuck()
		fireLuckListeners(false)
	end)
end

-- A bigger bonus takes over (its clock never shorter than what was left); the same bonus adds its time and names
-- its new buyer (they bought that very luck, so the banner and the chat line announce them: TikTok batch 9 lesson 7);
-- a smaller one while a bigger runs adds its time to the bigger and keeps the bigger's buyer (nobody is ever downgraded).
local function startServerLuck(playerName: string, bonus: number, seconds: number)
	local now = os.time()
	local current = serverLuck
	if current and current.endsAt > now then
		if bonus > current.bonus then
			serverLuck = { bonus = bonus, endsAt = math.max(current.endsAt, now + seconds), playerName = playerName }
			broadcastLuck()
			fireLuckListeners(true) -- the number everyone carries changed, so Buffs re-sends LuckChanged
		else
			current.endsAt += seconds
			if bonus == current.bonus then
				current.playerName = playerName
			end
			broadcastLuck()
		end
		return
	end
	serverLuck = { bonus = bonus, endsAt = now + seconds, playerName = playerName }
	broadcastLuck()
	fireLuckListeners(true)
	runLuckLoop()
end

-- Granting ----------------------------------------------------------------

-- Runs one grant through its owner. The resolved grant is a copy, so a chosen species can be filled in.
local function applyGrant(player: Player, grant: Grant): (boolean, string?)
	local kind = grant.kind
	local fault = devFault[player.UserId] -- never set outside Studio (DevSetFault refuses)
	if fault and fault.kind == kind then
		return false, fault.reason
	end
	if kind == "serverLuck" then
		startServerLuck(player.DisplayName, grant.bonus or 0, grant.seconds or 0)
		return true, nil
	elseif kind == "cosmetic" then
		local id = grant.id
		if not id then
			return false, "BadGrant"
		end
		local ok = PlayerData.Update(player, function(profile)
			profile.purchases[id] = 1
		end)
		return ok, if ok then nil else "NoProfile"
	elseif kind == "passFlag" then
		return true, nil -- the owning service reads OwnsPass live
	end
	local granter = granters[kind]
	if not granter then
		return false, "NoGranter"
	end
	return granter(player, grant)
end

-- A make-good's Scrap part (kind "scrap"): the Scrap and the receipt's part mark land in ONE PlayerData.Update (ProductPolicy.PayScrapPart),
-- so a save, a disconnect or a redelivery of the same PurchaseId can never pay it twice or lose the mark. Scrap is never sold: only
-- a DuplicateGrants row may carry this kind (the spec fails a Grants row that does), and it never runs without a receipt id.
local function payScrapPart(player: Player, grant: Grant, receiptId: string?, part: number): (boolean, string?)
	local fault = devFault[player.UserId]
	if fault and fault.kind == "scrap" then
		return false, fault.reason
	end
	local amount = grant.amount or 0
	if not receiptId or amount <= 0 then
		return false, "BadGrant"
	end
	local paid = 0
	local ok = PlayerData.Update(player, function(p)
		paid = ProductPolicy.PayScrapPart(p, receiptId, part, amount, os.time())
	end)
	if not ok then
		return false, "NoProfile"
	end
	if paid > 0 then
		local profile = PlayerData.Get(player)
		if profile then
			Net.event("ScrapChanged"):FireClient(player, profile.scrap)
			Analytics.Economy(player, "Source", paid, profile.scrap, "Shop", AnalyticsData.Economy.Sources.Gift)
		end
	end
	return true, nil
end

-- Hands over everything an item grants, in order, then records it. Reasons: Unknown (no such item),
-- NoProfile, AlreadyOwned (a pass already recorded, or a `once` item from a Studio command), NoChoice (a Starter Pack from a
-- Studio command before a pick; a RECEIPT with no pick takes Shop.StarterChoices[1], so a payer is never stuck),
-- NoGranter (no service registered that kind), BadGrant, or whatever the owning granter refused with.
-- `receiptId` (a Robux receipt's PurchaseId, or "pass:<item>" for a pass) makes it restartable AND never-stuck (ProductPolicy):
--   * each finished part is marked in profile.shop.receipts (ReceiptMath), so a retry skips the parts already handed over;
--   * a `once` product already owned (or claimed by another receipt) is a MAKE-GOOD: it hands over Shop.DuplicateGrants instead
--     (decided and claimed inside one PlayerData.Update with no yield, ProductPolicy.ClaimMode);
--   * a part its owner refuses for a reason a retry cannot fix (storage full, unknown id, no granter) is saved as a PENDING
--     entitlement in profile.purchases and delivered on the buyer's next load (deliverPending); the receipt still finishes.
--     Only NoProfile (the buyer left) fails the call, and then the retry resumes where it stopped;
--   * the purchase count, the receipt id and the removal of the marks land in ONE PlayerData.Update (no yield inside).
function Monetization.GrantItem(player: Player, itemId: string, source: GrantSource, receiptId: string?): (boolean, string?)
	local item = ITEMS_BY_ID[itemId]
	if not item then
		return false, "Unknown"
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return false, "NoProfile"
	end
	local recorded = profile.purchases[itemId]
	local owned = recorded ~= nil and recorded > 0
	if item.kind == "pass" and owned then
		return false, "AlreadyOwned"
	end
	if source ~= "receipt" and item.once and owned then
		return false, "AlreadyOwned" -- a Studio command; a real receipt for an owned once product is a make-good, never refused
	end

	local mode: ProductPolicy.Mode = "Primary"
	if receiptId and source == "receipt" then
		local decided: ProductPolicy.Mode = "Primary"
		local okMode = PlayerData.Update(player, function(p)
			decided = ProductPolicy.ClaimMode(p.shop.receipts, p.purchases, itemId, receiptId, item.once == true, os.time())
		end)
		if not okMode then
			return false, "NoProfile"
		end
		mode = decided
	end
	local dup = mode == "MakeGood"
	local rows: { Grant } = if dup then (ShopData.DuplicateGrants[itemId] or {}) else grantsOf(itemId)
	if dup and #rows == 0 then
		warn(("[%s] Monetization: DATA BUG: once product %s has no DuplicateGrants row; receipt %s finishes with nothing handed over"):format(Config.WorkingTitle, itemId, tostring(receiptId)))
	end

	-- Resolve everything that can be checked before anything is written.
	local resolved: { Grant } = {}
	local forced: string? = nil -- a Starter Pick the receipt had to choose
	for _, grant in ipairs(rows) do
		local copy = table.clone(grant)
		if copy.kind == "alien" and copy.choose then
			local species = profile.shop.starterSpecies
			if not species then
				if not receiptId then
					return false, "NoChoice"
				end
				species = ShopData.StarterChoices[1]
				forced = species
			end
			copy.id = species
		end
		table.insert(resolved, copy)
	end
	if forced then
		PlayerData.Update(player, function(p)
			p.shop.starterSpecies = p.shop.starterSpecies or forced
		end)
	end

	local alreadyDone = if receiptId then ReceiptMath.PartsDone(profile.shop.receipts, receiptId) else 0
	local deferred = 0
	for index, grant in ipairs(resolved) do
		if index > alreadyDone then
			local ok, reason
			if grant.kind == "scrap" then
				ok, reason = payScrapPart(player, grant, receiptId, index)
			else
				ok, reason = applyGrant(player, grant)
			end
			if not ok then
				warn(("[%s] Monetization: %s grant %s for %s refused: %s"):format(Config.WorkingTitle, itemId, grant.kind, player.Name, tostring(reason)))
				if not receiptId or ProductPolicy.IsTransient(reason) then
					return false, reason
				end
				-- A refusal a retry cannot fix: owe the part, mark it handed over, and carry on (never stuck, never lost).
				local owed = PlayerData.Update(player, function(p)
					ProductPolicy.AddPending(p.purchases, itemId, index, dup)
					ReceiptMath.MarkPart(p.shop.receipts, receiptId, index, os.time())
				end)
				if not owed then
					return false, "NoProfile"
				end
				deferred += 1
				Analytics.Event(player, AnalyticsData.Events.ShopPending, 1, { id = itemId, part = tostring(index), reason = tostring(reason) })
			elseif receiptId then
				local marked = PlayerData.Update(player, function(p)
					ReceiptMath.MarkPart(p.shop.receipts, receiptId, index, os.time())
				end)
				if not marked then
					return false, "NoProfile" -- the player left mid-grant; the marks (and the receipt) stay unsaved, so the retry starts clean
				end
			end
		end
	end

	local oneTime = hasOneTimeGrants(itemId)
	local recordedNow = PlayerData.Update(player, function(p)
		if item.kind == "product" then
			p.purchases[itemId] = (p.purchases[itemId] or 0) + 1
		elseif oneTime then
			p.purchases[itemId] = 1 -- the pass's one-time grants were applied; never again
		end
		if receiptId then
			ReceiptMath.Finish(p.shop.receipts, receiptId, #resolved, os.time(), Config.ReceiptMemory)
		end
	end)
	if receiptId and not recordedNow then
		return false, "NoProfile"
	end
	pushPurchases(player)
	Analytics.Event(player, AnalyticsData.Events.ShopBuy, 1, { kind = "robux", id = itemId, source = source :: string })
	if dup then
		Analytics.Event(player, AnalyticsData.Events.ShopDuplicate, 1, { id = itemId, deferred = tostring(deferred) })
	end
	return true, nil
end

-- Delivers what earlier grants owed (ProductPolicy pending entries), on every load. A part that is still refused stays owed for the
-- next load. Returns how many parts were delivered.
local function deliverPending(player: Player): number
	local profile = PlayerData.Get(player)
	if not profile then
		return 0
	end
	local delivered = 0
	for _, owedPart in ipairs(ProductPolicy.PendingList(profile.purchases)) do
		local rows = if owedPart.dup then ShopData.DuplicateGrants[owedPart.itemId] else ShopData.Grants[owedPart.itemId]
		local grant = if rows then rows[owedPart.part] else nil
		if not grant then
			warn(("[%s] Monetization: pending %s has no grant row any more; it stays owed"):format(Config.WorkingTitle, owedPart.key))
		else
			local copy = table.clone(grant)
			if copy.kind == "alien" and copy.choose then
				copy.id = profile.shop.starterSpecies or ShopData.StarterChoices[1]
			end
			for _ = 1, owedPart.count do
				if player.Parent ~= Players then
					return delivered
				end
				if copy.kind == "scrap" then
					-- the Scrap and the cleared pending count land in one Update: a disconnect cannot pay it twice or drop it
					local fault = devFault[player.UserId]
					if fault and fault.kind == "scrap" then
						break
					end
					local paid = 0
					local done = PlayerData.Update(player, function(p)
						paid = ProductPolicy.PayPendingScrap(p, owedPart.key, copy.amount or 0)
					end)
					if not done then
						return delivered
					end
					if paid == 0 then
						break
					end
					local now = PlayerData.Get(player)
					if now then
						Net.event("ScrapChanged"):FireClient(player, now.scrap)
						Analytics.Economy(player, "Source", paid, now.scrap, "Shop", AnalyticsData.Economy.Sources.Gift)
					end
				else
					local ok, reason = applyGrant(player, copy)
					if not ok then
						warn(("[%s] Monetization: pending %s for %s still refused: %s"):format(Config.WorkingTitle, owedPart.key, player.Name, tostring(reason)))
						break
					end
					local cleared = PlayerData.Update(player, function(p)
						ProductPolicy.ClearPending(p.purchases, owedPart.key)
					end)
					if not cleared then
						return delivered
					end
				end
				delivered += 1
				Analytics.Event(player, AnalyticsData.Events.ShopPendingDelivered, 1, { id = owedPart.itemId, part = tostring(owedPart.part) })
			end
		end
	end
	if delivered > 0 then
		pushPurchases(player)
	end
	return delivered
end

-- Passes ------------------------------------------------------------------

-- An owned pass whose one-time grants were never applied gets them now, once (GrantItem records it).
local function applyPassGrants(player: Player, itemId: string, source: GrantSource)
	if not hasOneTimeGrants(itemId) then
		return
	end
	local profile = PlayerData.Get(player)
	if not profile or profile.purchases[itemId] ~= nil then
		return
	end
	Monetization.GrantItem(player, itemId, source, if source == "dev" then nil else "pass:" .. itemId) -- marks make a refused part owed, not lost
end

-- Asks Roblox about every live launch pass, all at once, retrying each up to PassCheckRetries. Yields
-- until every answer is in (or given up), so the OnLoaded callbacks after this one (Economy's offline
-- cap) already see the passes. With no live pass ids nothing yields.
local function checkPasses(player: Player)
	if Flags.StudioNoPasses and RunService:IsStudio() then
		-- The creator's account owns every live pass; with the flag on a Studio session starts as a player who owns none.
		print(("[%s] Monetization: Flags.StudioNoPasses is on, %s starts with no pass"):format(Config.WorkingTitle, player.Name))
		return
	end
	local userId = player.UserId
	local owned = ownedPasses(userId)
	local pending = 0
	local retries = math.max(1, Config.PassCheckRetries)
	for _, item in ipairs(LAUNCH_PASSES) do
		local passId = item.passId or 0
		if passId ~= 0 then
			pending += 1
			task.spawn(function()
				for attempt = 1, retries do
					local ok, result = pcall(function()
						return MarketplaceService:UserOwnsGamePassAsync(userId, passId)
					end)
					if ok then
						if result == true then
							owned[item.id] = true
						end
						break
					end
					if attempt == retries then
						warn(("[%s] Monetization: pass %s check failed for %s: %s"):format(Config.WorkingTitle, item.id, player.Name, tostring(result)))
					else
						task.wait(PASS_RETRY_SECONDS)
					end
				end
				pending -= 1
			end)
		end
	end
	while pending > 0 do
		task.wait()
	end
end

local function onLoaded(player: Player, _profile: Types.Profile)
	checkPasses(player)
	if player.Parent ~= Players then
		return
	end
	for itemId in pairs(ownedPasses(player.UserId)) do
		applyPassGrants(player, itemId, "owned") -- reported with source owned, so a join never reads as a purchase
	end
	deliverPending(player) -- parts a granter refused earlier (a full cap) are owed; try them again now
	pushPurchases(player)
	if serverLuck then
		Net.event("ServerLuckChanged"):FireClient(player, luckSnapshot())
	end
end

-- Whether Roblox says this player owns the pass (an in-game purchase updates its cache at once). A failed call answers
-- false: the next join's checkPasses finds the pass and applies its grants then. In Studio a test purchase is simulated
-- and never owned, so the finished signal is taken as it is there (no exploiter can reach a Studio session).
local function confirmPass(player: Player, passId: number): boolean
	if RunService:IsStudio() then
		return true
	end
	local retries = math.max(1, Config.PassCheckRetries)
	for attempt = 1, retries do
		local ok, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
		end)
		if ok then
			return result == true
		end
		if attempt < retries then
			task.wait(PASS_RETRY_SECONDS)
		end
	end
	return false
end

local function onPassPromptFinished(player: Player, passId: number, wasPurchased: boolean)
	if not wasPurchased then
		return
	end
	local item = ITEMS_BY_PASS[passId]
	if not item then
		return
	end
	-- The finished signal's wasPurchased is not proof of a purchase (it comes from the client's prompt), so ownership is
	-- asked of Roblox before anything is granted.
	if not confirmPass(player, passId) or player.Parent ~= Players then
		warn(("[%s] Monetization: pass %s finished for %s but ownership is not confirmed; nothing granted now"):format(Config.WorkingTitle, item.id, player.Name))
		return
	end
	ownedPasses(player.UserId)[item.id] = true
	if hasOneTimeGrants(item.id) then
		applyPassGrants(player, item.id, "pass") -- records and reports the purchase
	else
		Analytics.Event(player, AnalyticsData.Events.ShopBuy, 1, { kind = "robux", id = item.id, source = "pass" })
	end
	pushPurchases(player)
	firePassListeners(player, item.id)
end

-- Receipts ----------------------------------------------------------------

-- PurchaseGranted: the receipt was already granted (idempotent), or the item was granted now and the
-- receipt id recorded, and the profile saved (PlayerData.SaveNow) in both cases. NotProcessedYet: unknown product, player not in game or not loaded, or a grant
-- refused (a Starter Pack with no choice, a granter failure); Roblox retries later. Never throws.
local function processReceipt(receipt: { [string]: any }): Enum.ProductPurchaseDecision
	local purchaseId = tostring(receipt.PurchaseId)
	-- Roblox may call again for the same receipt while this call still yields (a granter or SaveNow): the second answers
	-- NotProcessedYet and Roblox asks once more later, when the saved receipt id decides. Never two grants at once.
	if receiptsInFlight[purchaseId] then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	receiptsInFlight[purchaseId] = true
	local busyUser = 0
	local ok, decision = pcall(function(): Enum.ProductPurchaseDecision
		local productId = tonumber(receipt.ProductId) or 0
		local item = ITEMS_BY_PRODUCT[productId] or devItems[productId]
		local userId = tonumber(receipt.PlayerId) or 0
		-- Two different receipts for one player take turns: each grant checks and records the purchase count, and a granter
		-- can yield, so two at once could both pass a `once` check.
		local waited = 0
		while receiptBusy[userId] and waited < RECEIPT_WAIT_SECONDS do
			task.wait(0.1)
			waited += 0.1
		end
		if receiptBusy[userId] then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		receiptBusy[userId] = true
		busyUser = userId
		local player = Players:GetPlayerByUserId(userId)
		local profile = if player then PlayerData.Get(player) else nil
		local verdict, why = ReceiptMath.Decide({
			itemKnown = item ~= nil,
			playerHere = player ~= nil and player.Parent == Players,
			leaving = player ~= nil and PlayerData.IsReleasing(player),
			profileLoaded = profile ~= nil,
			recorded = profile ~= nil and ReceiptMath.IsRecorded(profile.shop.receipts, purchaseId),
			inFlight = false,
		})
		if verdict == "Retry" or not item or not player then
			-- Not the buyer's server (or not loaded yet, or leaving): Roblox keeps the receipt and asks again, here or on the
			-- server the buyer is in. Nothing is granted and nothing is written.
			if why == "UnknownProduct" then
				warn(("[%s] Monetization: receipt for unknown product %d"):format(Config.WorkingTitle, productId))
			end
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		-- Granted is answered only once the grant and its receipt id are saved (Exploit-Review D8): if the save
		-- fails or the server dies first, Roblox asks again, and the saved receipt id (or its absence) decides.
		if verdict == "Grant" then
			local granted, reason = Monetization.GrantItem(player, item.id, "receipt", purchaseId)
			if not granted then
				warn(("[%s] Monetization: receipt %s (%s) for %s not granted: %s"):format(Config.WorkingTitle, purchaseId, item.id, player.Name, tostring(reason)))
				return Enum.ProductPurchaseDecision.NotProcessedYet
			end
		end
		if not PlayerData.SaveNow(player) then
			warn(("[%s] Monetization: receipt %s for %s granted but not saved yet; Roblox will ask again"):format(Config.WorkingTitle, purchaseId, player.Name))
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end)
	receiptsInFlight[purchaseId] = nil
	if busyUser ~= 0 then
		receiptBusy[busyUser] = nil
	end
	if not ok then
		warn(("[%s] Monetization: ProcessReceipt failed: %s"):format(Config.WorkingTitle, tostring(decision)))
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	return decision
end

-- Policy ------------------------------------------------------------------

-- Whether paid random items are restricted for this player; a failed lookup counts as restricted (and
-- is not cached, so a later call can recover).
local function paidRandomRestricted(player: Player): boolean
	local cached = policyCache[player.UserId]
	if cached ~= nil then
		return cached
	end
	local ok, info = pcall(function()
		return PolicyService:GetPolicyInfoForPlayerAsync(player)
	end)
	if not ok or type(info) ~= "table" then
		return true
	end
	local restricted = info.ArePaidRandomItemsRestricted == true
	policyCache[player.UserId] = restricted
	if RunService:IsStudio() then
		print(("[%s] Policy for %s: paid random items restricted = %s"):format(Config.WorkingTitle, player.Name, tostring(restricted)))
	end
	return restricted
end

-- Remotes -----------------------------------------------------------------

-- GetPurchases() -> PurchasesState: products granted so far, the passes owned now and the Starter Pack
-- choice. nil when rate limited or before the profile loads.
local function onGetPurchases(player: Player): Types.PurchasesState?
	if not Net.allow(player, "GetPurchases", SNAPSHOT_RATE_PER_SECOND) then
		return nil
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return nil
	end
	return purchasesState(player, profile)
end

-- SetStarterChoice(speciesId) -> (ok, reason). The Rare a Starter Pack will hand over; it can change
-- until the pack is granted. Reasons: BadArgs (not one of Shop.StarterChoices), RateLimited,
-- NoProfile, AlreadyOwned.
local function onSetStarterChoice(player: Player, speciesId: any): (boolean, string?)
	if type(speciesId) ~= "string" or not STARTER_CHOICES[speciesId] or not Species.ById[speciesId] then
		return false, "BadArgs"
	end
	if not Net.allow(player, "SetStarterChoice", CHOICE_RATE_PER_SECOND) then
		return false, "RateLimited"
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return false, "NoProfile"
	end
	if (profile.purchases.StarterPack or 0) > 0 then
		return false, "AlreadyOwned"
	end
	PlayerData.Update(player, function(p)
		p.shop.starterSpecies = speciesId
	end)
	pushPurchases(player)
	return true, nil
end

-- PromptPurchase(itemId) -> (ok, reason). The server opens the Roblox prompt for a launch item; the
-- result arrives through ProcessReceipt or PromptGamePassPurchaseFinished, never through this call.
-- Reasons: BadArgs (not in the launch sections), RateLimited, NoProfile, Restricted (a paid random item
-- where policy forbids them), AlreadyOwned (a `once` product granted, or a pass owned), NoChoice (a
-- Starter Pack before the pick), NotLive (placeholder id 0), PromptFailed.
local function onPromptPurchase(player: Player, itemId: any): (boolean, string?)
	if type(itemId) ~= "string" or not LAUNCH_IDS[itemId] then
		return false, "BadArgs"
	end
	if not Net.allow(player, "PromptPurchase", SNAPSHOT_RATE_PER_SECOND) then
		return false, "RateLimited"
	end
	local item = ITEMS_BY_ID[itemId]
	local profile = PlayerData.Get(player)
	if not item or not profile then
		return false, "NoProfile"
	end
	if item.paidRandom and paidRandomRestricted(player) then
		return false, "Restricted"
	end
	-- Ownership comes from the SAVED profile (purchases), never from what the client shows (ProductPolicy.PromptRefusal).
	local refusal = ProductPolicy.PromptRefusal({
		kind = item.kind,
		once = item.once == true,
		savedCount = ProductPolicy.OwnedCount(profile.purchases, itemId),
		passOwnedLive = ownedPasses(player.UserId)[itemId] == true,
		receiptBusy = receiptBusy[player.UserId] == true,
		live = ShelfMath.IsSellable(item, ShopData.Grants[itemId]), -- off sale and placeholder ids close the prompt
	})
	if refusal then
		return false, refusal
	end
	if item.kind ~= "pass" then
		for _, grant in ipairs(grantsOf(itemId)) do
			if grant.kind == "alien" and grant.choose and not profile.shop.starterSpecies then
				return false, "NoChoice"
			end
		end
	end
	local liveId = if item.kind == "pass" then item.passId or 0 else item.productId or 0
	local ok, err = pcall(function(): any
		if item.kind == "pass" then
			MarketplaceService:PromptGamePassPurchase(player, liveId)
		else
			MarketplaceService:PromptProductPurchase(player, liveId)
		end
		return nil
	end)
	if not ok then
		warn(("[%s] Monetization: prompt for %s failed: %s"):format(Config.WorkingTitle, itemId, tostring(err)))
		return false, "PromptFailed"
	end
	return true, nil
end

-- GetPolicy() -> { paidRandomRestricted }: the client hides the paid random items when true.
local function onGetPolicy(player: Player): { paidRandomRestricted: boolean }?
	if not Net.allow(player, "GetPolicy", SNAPSHOT_RATE_PER_SECOND) then
		return nil
	end
	return { paidRandomRestricted = paidRandomRestricted(player) }
end

-- Public API --------------------------------------------------------------

-- A service hands over the function that grants one kind (alien, gear, spins, powerUp, slots). It returns
-- false with a reason to refuse the whole item.
function Monetization.SetGranter(kind: string, fn: Granter)
	granters[kind] = fn
end

-- Whether this player owns the pass right now (this session's checks and prompts; nothing is saved).
function Monetization.OwnsPass(player: Player, itemId: string): boolean
	local owned = passes[player.UserId]
	return owned ~= nil and owned[itemId] == true
end

-- The shared luck every player on the server carries while a bought Server Luck runs, else 0.
function Monetization.ServerLuckBonus(): number
	local running = serverLuck
	if running and running.endsAt > os.time() then
		return running.bonus
	end
	return 0
end

-- A server luck window opened for `name` (the developer panel's gift): exactly what a bought Server Luck
-- does for its buyer, a bigger bonus taking over and the same bonus adding its time. The caller owns the
-- clamping; nothing is sold or saved.
function Monetization.GiftServerLuck(bonus: number, seconds: number, name: string)
	startServerLuck(name, bonus, seconds)
end

-- Server-side hook: `callback` runs with true when a server luck starts and false when it ends.
function Monetization.OnServerLuckChanged(callback: (boolean) -> ())
	table.insert(luckListeners, callback)
end

-- Server-side hook: `callback` runs with the player and the pass's item id when a pass is bought in the game or owned or
-- dropped by Dev, after the purchase state is pushed, so a service that reads OwnsPass live (Economy: StorageBoost raises
-- the alien cap) can tell its client. A pass found owned on join does not call it: the join order already has the answer
-- (this module's check runs before every later OnLoaded callback).
function Monetization.OnPassChanged(callback: (Player, string) -> ())
	table.insert(passListeners, callback)
end

-- Developer overrides (Studio commands, guarded by Dev): grant an item as if bought, and own or drop a
-- pass for this session (owning applies its one-time grants once, like a real pass).
function Monetization.DevGrant(player: Player, itemId: string): (boolean, string?)
	return Monetization.GrantItem(player, itemId, "dev")
end

-- Receipt simulator (Studio only; Dev "/receipt"). Builds a fake receipt and runs it through the SAME processReceipt Roblox calls, so the
-- decision, the make-good, the part marks, the pending entries and the save are the real ones. It never calls MarketplaceService
-- (no prompt, no live product, no Robux): the product id is a fake negative number that only this module maps.
local function studioOnly(): boolean
	return RunService:IsStudio()
end

function Monetization.DevReceipt(player: Player, itemId: string, purchaseId: string): (string?, string?)
	if not studioOnly() then
		return nil, "StudioOnly"
	end
	local item = ITEMS_BY_ID[itemId]
	if not item or item.kind ~= "product" then
		return nil, "NotAProduct"
	end
	local fakeId = -1
	for index, entry in ipairs(ShopData.Items) do
		if entry.id == itemId then
			fakeId = -index
		end
	end
	devItems[fakeId] = item
	local decision = processReceipt({ PurchaseId = purchaseId, PlayerId = player.UserId, ProductId = fakeId, CurrencySpent = 0 })
	return decision.Name, nil
end

-- Makes every grant of `kind` refuse with `reason` for this player ("Full" = owed, "NoProfile" = the buyer left); nil kind clears.
function Monetization.DevSetFault(player: Player, kind: string?, reason: string?): boolean
	if not studioOnly() then
		return false
	end
	if kind and reason then
		devFault[player.UserId] = { kind = kind, reason = reason }
	else
		devFault[player.UserId] = nil
	end
	return true
end

-- What the next load does for this player: delivers every owed part. Returns how many were delivered.
function Monetization.DevDeliverPending(player: Player): number
	if not studioOnly() then
		return 0
	end
	return deliverPending(player)
end

function Monetization.DevSetPass(player: Player, itemId: string, owned: boolean): (boolean, string?)
	local item = ITEMS_BY_ID[itemId]
	if not item or item.kind ~= "pass" then
		return false, "Unknown"
	end
	local ownedNow = ownedPasses(player.UserId)
	if owned then
		ownedNow[itemId] = true
		applyPassGrants(player, itemId, "dev")
	else
		ownedNow[itemId] = nil
	end
	pushPurchases(player)
	firePassListeners(player, itemId)
	return true, nil
end

function Monetization.Init()
	Net.event("PurchasesChanged")
	Net.event("ServerLuckChanged")
	Net.func("GetPurchases").OnServerInvoke = onGetPurchases
	Net.func("SetStarterChoice").OnServerInvoke = onSetStarterChoice
	Net.func("PromptPurchase").OnServerInvoke = onPromptPurchase
	Net.func("GetPolicy").OnServerInvoke = onGetPolicy
	PlayerData.OnLoaded(onLoaded)
end

function Monetization.Start()
	MarketplaceService.ProcessReceipt = processReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(onPassPromptFinished)
	Players.PlayerRemoving:Connect(function(player: Player)
		passes[player.UserId] = nil
		policyCache[player.UserId] = nil
	end)

	local products, passCount, live = 0, 0, 0
	for id in pairs(LAUNCH_IDS) do
		local item = ITEMS_BY_ID[id]
		if item then
			if item.kind == "pass" then
				passCount += 1
				if (item.passId or 0) ~= 0 then
					live += 1
				end
			else
				products += 1
				if (item.productId or 0) ~= 0 then
					live += 1
				end
			end
		end
	end
	print(("[%s] Monetization: %d products, %d passes (live ids: %d)"):format(Config.WorkingTitle, products, passCount, live))
end

return Monetization
