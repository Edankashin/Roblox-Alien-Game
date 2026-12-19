--!strict
-- ServerScriptService.Server.Services.Peddler: the merchant ship on a server-wide clock.
-- One visit clock for the whole server: every Config.PeddlerIntervalSeconds a visit begins, rolls
-- Peddler.OffersPerVisit distinct offers from Peddler.Pool by weight, and stays for
-- Config.PeddlerVisitSeconds. Stock is shared (everyone sees the same three offers, so players tell
-- each other what landed) and each player may buy each offer once per visit. Everything is priced in
-- Scrap, so nothing here is a paid random item. The egg kind grants an alien through
-- Economy.GrantAlien, which writes the record, pays the codex and seats it exactly like a catch.
-- The client renders the landing and the Trade screen; it only sends an offer index, and the server buys only for a
-- character within Config.PeddlerInteractDistance (plus the slack) of the landed ship (Exploit-Review D7).
-- Per profile (profile.peddler, schema v21): the free gift (an offer priced 0) is one claim per UTC day, so hopping servers
-- cannot farm it, and a profile that has never bought from him is also shown one introductory offer (PeddlerData.IntroOffer)
-- after the shared ones. That extra card is per player: the server sends such a player their own copy of the visit with the
-- intro offer appended (index #offers + 1, which the buy handler resolves), everyone else the shared one.
-- The home planet (Place.IsHome, world 0) gets no visits: the clock never starts there.
-- Clients hear PeddlerChanged (FireAllClients) as (visit, nextAt) at every landing and take-off, and a late joiner
-- asks GetPeddler once and gets the same two values: nextAt is the os.time() the next visit lands, so the "What's
-- on" card can count to it between visits (0 where no visit ever comes). The client only renders.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.types.Types)
local Config = require(Shared.data.Config)
local Camp = require(Shared.data.Camp)
local PeddlerData = require(Shared.data.Peddler)
local Lures = require(Shared.data.Lures)
local PowerUps = require(Shared.data.PowerUps)
local AnalyticsData = require(Shared.data.Analytics)
local EggMath = require(Shared.EggMath)
local Place = require(Shared.Place)
local PeddlerMath = require(Shared.PeddlerMath)
local Net = require(Shared.Net)
local Proximity = require(Shared.Proximity)
local PlayerData = require(script.Parent.PlayerData)
local Meadow = require(script.Parent.Meadow)
local Seasons = require(script.Parent.Seasons)
local Spawner = require(script.Parent.Spawner)
local Economy = require(script.Parent.Economy)
local Analytics = require(script.Parent.Analytics)
local MoveGuard = require(script.Parent.Parent.MoveGuard)

local Peddler = {}

type PowerUpDef = { name: string, seconds: number, effect: string, value: number, sellable: boolean }

local REMOTE_RATE_PER_SECOND = 4 -- PeddlerBuy calls per player per second
local SNAPSHOT_RATE_PER_SECOND = 2 -- GetPeddler calls per player per second

-- PowerUps.luau is a fixed-shape table, so its rows are gathered here to be looked up by offer id.
local POWER_UPS: { [string]: PowerUpDef } = {}
for id, def in pairs(PowerUps :: { [string]: PowerUpDef }) do
	POWER_UPS[id] = def
end

local rng = Random.new()
local visit: Types.PeddlerVisit? = nil
local nextVisitAt = 0 -- os.time() the next visit lands; 0 until the clock starts (and for good on the home planet)
local bought: { [number]: { [number]: boolean } } = {} -- UserId -> offer index -> true, for the current visit
local introFor: { [number]: boolean } = {} -- UserId -> true: shown the intro offer this visit (decided at the landing or at a late join, kept all visit)
local introVisit: Types.PeddlerVisit? = nil -- the current visit with the intro offer appended; what introFor players are sent

-- This player's purchases in the current visit (by UserId, so a rejoin changes nothing).
local function purchasesOf(player: Player): { [number]: boolean }
	local mine = bought[player.UserId]
	if mine then
		return mine
	end
	local fresh: { [number]: boolean } = {}
	bought[player.UserId] = fresh
	return fresh
end

-- The visit as this player sees it: the shared one, or its intro copy when they are eligible. Decides eligibility once per visit.
local function viewFor(player: Player): Types.PeddlerVisit?
	local current = visit
	if not current then
		return nil
	end
	if not introFor[player.UserId] then
		local profile = PlayerData.Get(player)
		if profile and PeddlerMath.IntroEligible(profile.peddler.met) then
			introFor[player.UserId] = true
		end
	end
	if introFor[player.UserId] and introVisit then
		return introVisit
	end
	return current
end

-- Where the player's character stands (its root), or nil while it has none.
local function rootPosition(player: Player): Vector3?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root and root:IsA("BasePart") then
		return root.Position
	end
	return nil
end

-- The centre of the landed ship, worked out as the client's PeddlerRenderer places it: Camp.PeddlerOffset on the
-- floor, half the hull's height up.
local function shipCentre(): Vector3
	local offset = Camp.PeddlerOffset
	return Vector3.new(offset.X, Meadow.GetFloorTop() + offset.Y + Camp.PeddlerSize.Y / 2, offset.Z)
end

-- Pushes -----------------------------------------------------------------

local function pushScrap(player: Player, profile: Types.Profile)
	Net.event("ScrapChanged"):FireClient(player, profile.scrap)
end

local function pushInventory(player: Player, profile: Types.Profile)
	Net.event("InventoryChanged"):FireClient(player, profile.inventory)
end

-- Visits -----------------------------------------------------------------

-- OffersPerVisit distinct rows drawn from the pool by weight, without replacement. The rows are copied
-- into the net payload shape (no weight) so the client only sees what it needs.
local function rollOffers(): { Types.PeddlerOffer }
	local remaining = table.clone(PeddlerData.Pool)
	local out: { Types.PeddlerOffer } = {}
	for _ = 1, math.min(PeddlerData.OffersPerVisit, #remaining) do
		local total = 0
		for _, row in ipairs(remaining) do
			total += row.weight
		end
		local roll = rng:NextNumber(0, total)
		local pick = #remaining
		local acc = 0
		for index, row in ipairs(remaining) do
			acc += row.weight
			if roll < acc then
				pick = index
				break
			end
		end
		local row = remaining[pick]
		table.remove(remaining, pick)
		table.insert(out, { id = row.id, kind = row.kind, scrap = row.scrap, amount = row.amount, tier = row.tier })
	end
	return out
end

local function beginVisit()
	table.clear(bought)
	table.clear(introFor)
	local now = os.time()
	local fresh: Types.PeddlerVisit = { offers = rollOffers(), endsAt = now + Config.PeddlerVisitSeconds }
	visit = fresh
	local withIntro = table.clone(fresh.offers)
	local intro = PeddlerData.IntroOffer
	table.insert(withIntro, { id = intro.id, kind = intro.kind, scrap = intro.scrap, amount = intro.amount, tier = intro.tier })
	introVisit = { offers = withIntro, endsAt = fresh.endsAt }
	-- The interval runs from this visit's start; a stay longer than the interval leaves no gap (see Start's loop).
	nextVisitAt = now + math.max(Config.PeddlerIntervalSeconds, Config.PeddlerVisitSeconds)
	-- A player whose profile is not loaded yet hears about the intro offer from the OnLoaded hook in Init.
	for _, player in ipairs(Players:GetPlayers()) do
		Net.event("PeddlerChanged"):FireClient(player, viewFor(player), nextVisitAt)
	end
end

local function endVisit()
	visit = nil
	introVisit = nil
	table.clear(introFor)
	table.clear(bought)
	Net.event("PeddlerChanged"):FireAllClients(nil, nextVisitAt)
end

-- Eggs -------------------------------------------------------------------

-- The world an egg hatches from: this place's world, or at home (which has no wild species) the furthest
-- world the player has unlocked (Exploit-Review D5: a home egg used to resolve to nothing).
local function eggWorld(player: Player): number
	local here = Place.WorldId()
	if here ~= 0 then
		return here
	end
	local best = 1
	local profile = PlayerData.Get(player)
	if profile then
		for _, id in ipairs(profile.world.unlocked) do
			if id > best then
				best = id
			end
		end
	end
	return best
end

-- A random species of the offer's tier from the world this place runs that an egg can hatch (Shared/EggMath.Pool, the
-- rule the gift eggs use: not a quest or Shower species, and an event species only while its season runs), and the percent
-- chance it had among them (EggMath.Percent), which rides on the grant so the Reveal can print it.
local function pickEggSpecies(tier: string?, world: number): (string?, number?)
	local candidates = EggMath.Pool(tier, world, Seasons.Current())
	if #candidates == 0 then
		return nil, nil
	end
	return candidates[rng:NextInteger(1, #candidates)], EggMath.Percent(#candidates)
end

-- Remotes ----------------------------------------------------------------

-- GetPeddler() -> (PeddlerVisit?, nextAt). The current visit for a late joiner, nil between visits, and when the
-- next one lands (os.time(); 0 where none comes).
local function onGetPeddler(player: Player): (Types.PeddlerVisit?, number)
	if not Net.allow(player, "GetPeddler", SNAPSHOT_RATE_PER_SECOND) then
		return nil, 0
	end
	return viewFor(player), nextVisitAt
end

-- PeddlerBuy(index) -> (ok, reason, grant). index is 1..#offers of the current visit (one more for a player shown the intro offer); grant is the
-- GrantResult of an egg so the client can show the Reveal, nil for every other kind.
-- Reasons: BadArgs, RateLimited, NoProfile, NoVisit, NoCharacter, TooFar (farther than PeddlerInteractDistance plus
-- PeddlerDistanceSlack from the landed ship), AlreadyBought, FreeClaimed (today's free gift is taken: one a UTC day per
-- profile), NotEnoughScrap, Unknown (an offer
-- whose id or tier resolves to nothing in the data tables; nothing is charged).
local function onPeddlerBuy(player: Player, index: any): (boolean, string?, Types.GrantResult?)
	if type(index) ~= "number" or index ~= index or index % 1 ~= 0 then
		return false, "BadArgs"
	end
	if not Net.allow(player, "PeddlerBuy", REMOTE_RATE_PER_SECOND) then
		return false, "RateLimited"
	end
	-- The stand's distance check reads the client-replicated position: refuse while the character is dead or just made an
	-- impossible move (MoveGuard, R5), so a teleport next to the Peddler does not buy from across the map.
	local canAct, why = MoveGuard.CanAct(player)
	if not canAct then
		return false, why
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return false, "NoProfile"
	end
	local current = visit
	if not current then
		return false, "NoVisit"
	end
	local at = rootPosition(player)
	if not at then
		return false, "NoCharacter"
	end
	local ship = shipCentre()
	if not Proximity.Within(at.X, at.Y, at.Z, ship.X, ship.Y, ship.Z, Config.PeddlerInteractDistance + Config.PeddlerDistanceSlack) then
		return false, "TooFar" -- also what a position that is not a number answers
	end
	local offer = current.offers[index]
	if not offer and index == #current.offers + 1 and introFor[player.UserId] then
		offer = PeddlerData.IntroOffer -- same shape as a shared offer; the row's weight is never read here
	end
	if not offer then
		return false, "BadArgs"
	end
	local mine = purchasesOf(player)
	if mine[index] then
		return false, "AlreadyBought"
	end

	-- Resolve what the offer grants before any Scrap moves, so a bad data row refuses cleanly.
	local kind = offer.kind
	local eggSpecies: string? = nil
	local eggPercent: number? = nil
	if kind == "lure" then
		if not Lures.Lures[offer.id] then
			return false, "Unknown"
		end
	elseif kind == "powerUp" then
		if not POWER_UPS[offer.id] then
			return false, "Unknown"
		end
	elseif kind == "egg" then
		eggSpecies, eggPercent = pickEggSpecies(offer.tier, eggWorld(player))
		if not eggSpecies then
			return false, "Unknown"
		end
	elseif kind ~= "scrap" then
		return false, "Unknown"
	end

	local reason: string? = nil
	local today = PeddlerMath.DayKey(os.time(), Config.GiftDaySeconds)
	PlayerData.Update(player, function(p)
		local free = PeddlerMath.IsFree(offer.scrap)
		if free and not PeddlerMath.FreeAvailable(p.peddler.freeDay, os.time(), Config.GiftDaySeconds) then
			reason = "FreeClaimed"
			return
		end
		if p.scrap < offer.scrap then
			reason = "NotEnoughScrap"
			return
		end
		if free then
			p.peddler.freeDay = today -- stored in the profile, so another server or a rejoin sees it
		end
		p.peddler.met = true
		p.scrap -= offer.scrap
		if kind == "lure" then
			p.inventory.lures[offer.id] = (p.inventory.lures[offer.id] or 0) + 1
		elseif kind == "powerUp" then
			p.inventory.powerUps[offer.id] = (p.inventory.powerUps[offer.id] or 0) + 1
		elseif kind == "scrap" then
			p.scrap += offer.amount or 0
		end
	end)
	if reason then
		return false, reason
	end

	mine[index] = true -- once per offer per visit
	PlayerData.SaveSoon(player)
	Analytics.Event(player, AnalyticsData.Events.PeddlerBuy, 1, { kind = kind })
	Analytics.Economy(player, "Sink", offer.scrap, profile.scrap, "Shop", AnalyticsData.Economy.Sinks.Peddler)

	if eggSpecies then
		-- GrantAlien pushes ScrapChanged (the price is already off) and the camp, and returns the Reveal.
		local grant = Economy.GrantAlien(player, eggSpecies, Spawner.RollOverlay(), false)
		if grant then
			grant.oddsPercent = eggPercent
		end
		return true, nil, grant
	end
	if offer.scrap > 0 or kind == "scrap" then
		pushScrap(player, profile)
	end
	if kind == "lure" or kind == "powerUp" then
		pushInventory(player, profile)
	end
	return true, nil, nil
end

-- Public API -------------------------------------------------------------

function Peddler.GetVisit(): Types.PeddlerVisit?
	return visit
end

function Peddler.Init()
	for _, name in ipairs({ "PeddlerChanged", "ScrapChanged", "InventoryChanged" }) do
		Net.event(name)
	end
	Net.func("GetPeddler").OnServerInvoke = onGetPeddler
	Net.func("PeddlerBuy").OnServerInvoke = onPeddlerBuy
	-- A player whose profile loads while a visit is on (a late join) is given the intro offer they are due, in a push, since
	-- GetPeddler may have been answered before the profile was there.
	PlayerData.OnLoaded(function(player: Player, profile: Types.Profile)
		if visit and PeddlerMath.IntroEligible(profile.peddler.met) then
			task.spawn(function()
				Net.event("PeddlerChanged"):FireClient(player, viewFor(player), nextVisitAt)
			end)
		end
	end)
end

function Peddler.Start()
	if Place.IsHome() then
		print(("[%s] Peddler: this is the home planet; no visits"):format(Config.WorkingTitle))
		return
	end
	-- The interval is measured from one visit's start to the next, so the gap is interval minus stay.
	nextVisitAt = os.time() + Config.PeddlerFirstVisitSeconds
	task.spawn(function()
		task.wait(Config.PeddlerFirstVisitSeconds)
		while true do
			beginVisit()
			task.wait(Config.PeddlerVisitSeconds)
			endVisit()
			task.wait(math.max(0, Config.PeddlerIntervalSeconds - Config.PeddlerVisitSeconds))
		end
	end)
	print(("[%s] Peddler: %d of %d offers every %ss, staying %ss"):format(
		Config.WorkingTitle,
		PeddlerData.OffersPerVisit,
		#PeddlerData.Pool,
		tostring(Config.PeddlerIntervalSeconds),
		tostring(Config.PeddlerVisitSeconds)
	))
end

return Peddler
