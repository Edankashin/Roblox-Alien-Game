--!strict
-- ServerScriptService.Server.ProfileSchema: serialized save defaults and migrations.
-- Dependencies are data tables supplied by PlayerData; no services, yields or persistence.
local ProfileSchema = {}
local SCHEMA_VERSION = 25

function ProfileSchema.new(
	Config: { StationStartSlots: number },
	SettingsData: { Order: { { key: string, kind: "level" | "toggle", levels: { number }?, levelKeys: { string }?, default: number } } },
	Jobs: { Order: { string } },
	CinematicsData: { ArrivalPrefix: string, SeenKeys: { [string]: boolean } },
	MountsData: { Slot: { [string]: any } }, -- rows read for grantOnModule (data/Mounts)
	MasteryRules: { elderSeconds: number, fusionLevel: number, starBands: { string } } -- what proves Stars 2 and 3 on an old save (data/Growth Elder, data/Mastery FusionLevel, the labelled data/Sizes bands)
)
	-- Every preference at its data default (data/Settings.luau).
	local function defaultSettings(): { [string]: number }
		local out: { [string]: number } = {}
		for _, def in ipairs(SettingsData.Order) do
			out[def.key] = def.default
		end
		return out
	end

	-- The social block (data/Social.luau): session count, the one-time group gift, referral state, the last
	-- notifications ask.
	-- One period's dealt quests (data/DailyQuests): empty until the service deals the first set.
	local function emptyPeriodQuests()
		return { period = "", ids = {}, progress = {}, claimed = {}, rerolls = 0 }
	end

	local function defaultSocial()
		return { sessions = 0, groupClaimed = false, referredBy = 0, referralClaimed = false, referralsRewarded = 0, notifyAskedAt = 0 }
	end

	-- Today's active play and the playtime gifts claimed (data/Playtime): day 0 is never a real day, so the service
	-- starts the profile's first day fresh.
	local function defaultPlaytime()
		return { day = 0, seconds = 0, claimed = {} }
	end

	-- The Storage Bay (data/Storage): no level bought yet.
	local function defaultStorage()
		return { bayLevel = 0 }
	end

	-- The first-time moments watched (data/Cinematics SeenKeys): none yet.
	local function defaultSeen(): { [string]: boolean }
		return {}
	end

	-- A saved flag map (favorites, shipCelebrated): only string keys with the value true survive.
	local function wholeCount(value: any): number
		if type(value) ~= "number" or value ~= value or value < 0 then
			return 0
		end
		return math.floor(math.min(value, 2 ^ 31))
	end

	local function trueFlags(saved: any): { [string]: boolean }
		local out: { [string]: boolean } = {}
		if type(saved) == "table" then
			for key, value in pairs(saved) do
				if type(key) == "string" and value == true then
					out[key] = true
				end
			end
		end
		return out
	end

	-- The Peddler block (data/Peddler): not met, no free gift taken yet (day 0 is never a real day).
	local function defaultPeddler()
		return { met = false, freeDay = 0 }
	end

	-- The Ship Wardrobe (data/Wardrobe): nothing owned, nothing worn.
	local function defaultWardrobe()
		return { owned = {}, equipped = {} }
	end

	-- Species mastery (data/Mastery): no band, no Elder, no Set paid yet.
	local function defaultMastery()
		return { bands = {}, elder = {}, setsClaimed = {} }
	end

	local function template(): any
		local stations: { [string]: { slots: number, assigned: { string } } } = {}
		for _, job in ipairs(Jobs.Order) do
			stations[job] = { slots = Config.StationStartSlots, assigned = {} }
		end
		return {
			version = SCHEMA_VERSION,
			scrap = 0,
			aliens = {},
			stations = stations,
			modules = {},
			world = { current = 1, unlocked = { 1 }, outposts = {} },
			codex = {},
			gear = { boots = false, hoverboard = false, glider = false, jetBoost = false, radar = 0 },
			companions = {},
			companionSlots = 0,
			home = { unlocked = false, visits = 0, items = {}, habitatSettled = 0, mail = {}, visitors = {}, waves = { day = 0, sent = 0, got = 0 } },
			quests = { daily = emptyPeriodQuests(), weekly = emptyPeriodQuests(), fieldNotes = {}, progress = {} },
			gifts = { daysPlayed = 0, claimed = {}, lastPlayDay = 0 },
			playtime = defaultPlaytime(),
			storage = defaultStorage(),
			mounts = { owned = {}, active = nil },
			seen = defaultSeen(),
			favorites = {},
			shipCelebrated = {},
			peddler = defaultPeddler(),
			wardrobe = defaultWardrobe(),
			mastery = defaultMastery(),
			spins = { free = 1, banked = 0, lastFree = 0 },
			luck = { pity = 0 },
			purchases = {},
			shop = { starterSpecies = nil, receipts = {} },
			buffs = {},
			inventory = { keyMaterials = {}, lures = {}, powerUps = {}, items = {} },
			stats = { catches = 0, perfects = 0, playSeconds = 0 },
			worldStats = {},
			settings = defaultSettings(),
			tutorialStep = 1,
			social = defaultSocial(),
			codes = {},
			seasons = {},
			tutorialCounter = 0,
			lastSeen = 0,
			firstSeen = 0,
			lock = nil,
		}
	end

	-- Migrations run in order from the saved version up to SCHEMA_VERSION. Add one entry per bump.
	local migrations: { [number]: (any) -> any } = {
		-- v2: quest objective progress and a general item bag (the Warden's Horn)
		[2] = function(data)
			data.quests = data.quests or {}
			data.quests.progress = data.quests.progress or {}
			data.inventory = data.inventory or {}
			data.inventory.items = data.inventory.items or {}
			return data
		end,
		-- v3: player preferences (the Settings screen); unknown keys are dropped, missing ones take the default
		[3] = function(data)
			local saved = if type(data.settings) == "table" then data.settings else {}
			local settings = defaultSettings()
			for key, value in pairs(saved) do
				if settings[key] ~= nil and type(value) == "number" then
					settings[key] = value
				end
			end
			data.settings = settings
			return data
		end,
		-- v4: the Robux shop's receipt memory and the Starter Pack choice
		[4] = function(data)
			local shop = if type(data.shop) == "table" then data.shop else {}
			shop.receipts = if type(shop.receipts) == "table" then shop.receipts else {}
			data.shop = shop
			return data
		end,
		-- v5: the social block (group gift, referrals, the notifications ask)
		[5] = function(data)
			local saved = if type(data.social) == "table" then data.social else {}
			local social = defaultSocial()
			for key, value in pairs(saved) do
				if social[key] ~= nil and type(value) == type(social[key]) then
					social[key] = value
				end
			end
			data.social = social
			return data
		end,
		-- v6: dealt daily and weekly quests replace the old count maps; redeemed promo codes
		[6] = function(data)
			local quests = if type(data.quests) == "table" then data.quests else {}
			quests.daily = emptyPeriodQuests()
			quests.weekly = emptyPeriodQuests()
			quests.fieldNotes = if type(quests.fieldNotes) == "table" then quests.fieldNotes else {}
			quests.progress = if type(quests.progress) == "table" then quests.progress else {}
			data.quests = quests
			data.codes = if type(data.codes) == "table" then data.codes else {}
			return data
		end,
		-- v7: every alien record carries a size band (data/Sizes); older records are Normal
		[7] = function(data)
			local aliens = if type(data.aliens) == "table" then data.aliens else {}
			for _, record in pairs(aliens) do
				if type(record) == "table" and type(record.size) ~= "string" then
					record.size = "Normal"
				end
			end
			data.aliens = aliens
			return data
		end,
		-- v8: every alien record carries its time worked at a station (data/Growth stages); older records start at 0
		[8] = function(data)
			local aliens = if type(data.aliens) == "table" then data.aliens else {}
			for _, record in pairs(aliens) do
				if type(record) == "table" and type(record.workedSeconds) ~= "number" then
					record.workedSeconds = 0
				end
			end
			data.aliens = aliens
			return data
		end,
		-- v9: companions follow the player; the token-bought slot count starts at 0 and the list is kept when it exists
		[9] = function(data)
			if type(data.companions) ~= "table" then
				data.companions = {}
			end
			if type(data.companionSlots) ~= "number" then
				data.companionSlots = 0
			end
			return data
		end,
		-- v10: the home planet; a profile that has launched already (two unlocked worlds) owns its home at once
		[10] = function(data)
			if type(data.home) ~= "table" then
				local unlocked = if type(data.world) == "table" and type(data.world.unlocked) == "table" then data.world.unlocked else {}
				data.home = { unlocked = #unlocked >= 2, visits = 0 }
			end
			return data
		end,
		-- v11: the house grid; a home without an items table gets an empty one
		[11] = function(data)
			if type(data.home) ~= "table" then
				data.home = { unlocked = false, visits = 0 }
			end
			if type(data.home.items) ~= "table" then
				data.home.items = {}
			end
			return data
		end,
		-- v12: habitats; the payout clock starts at the migration (nothing owed for the time before)
		[12] = function(data)
			if type(data.home) ~= "table" then
				data.home = { unlocked = false, visits = 0, items = {} }
			end
			if type(data.home.habitatSettled) ~= "number" then
				data.home.habitatSettled = os.time()
			end
			return data
		end,
		-- v13: the mailbox and the Visitor Book start empty
		[13] = function(data)
			if type(data.home) ~= "table" then
				data.home = { unlocked = false, visits = 0, items = {}, habitatSettled = os.time() }
			end
			if type(data.home.mail) ~= "table" then
				data.home.mail = {}
			end
			if type(data.home.visitors) ~= "table" then
				data.home.visitors = {}
			end
			return data
		end,
		-- v14: visiting; today's wave tally starts empty
		[14] = function(data)
			if type(data.home) ~= "table" then
				data.home = { unlocked = false, visits = 0, items = {}, habitatSettled = os.time(), mail = {}, visitors = {} }
			end
			if type(data.home.waves) ~= "table" then
				data.home.waves = { day = 0, sent = 0, got = 0 }
			end
			return data
		end,
		-- v15: seasonal events; the tracks start empty
		[15] = function(data)
			if type(data.seasons) ~= "table" then
				data.seasons = {}
			end
			return data
		end,
		-- v16: playtime gifts; a save without the block starts today's count at nothing, a saved one keeps its fields
		[16] = function(data)
			local saved = if type(data.playtime) == "table" then data.playtime else {}
			local playtime = defaultPlaytime()
			if type(saved.day) == "number" then
				playtime.day = saved.day
			end
			if type(saved.seconds) == "number" then
				playtime.seconds = saved.seconds
			end
			if type(saved.claimed) == "table" then
				playtime.claimed = saved.claimed
			end
			data.playtime = playtime
			return data
		end,
		-- v17: alien storage that grows; a save without the block has bought no Storage Bay level, a saved level is kept
		[17] = function(data)
			local saved = if type(data.storage) == "table" then data.storage else {}
			local storage = defaultStorage()
			if type(saved.bayLevel) == "number" then
				storage.bayLevel = saved.bayLevel
			end
			data.storage = storage
			return data
		end,
		-- v18: first-time moments (data/Cinematics). A saved table keeps the known keys that are true; a world the profile has
		-- already unlocked counts as arrived at, since its first arrival is long past and the cinematic is for new arrivals
		[18] = function(data)
			local saved = if type(data.seen) == "table" then data.seen else {}
			local seen = defaultSeen()
			for key in pairs(CinematicsData.SeenKeys) do
				if saved[key] == true then
					seen[key] = true
				end
			end
			local world = data.world
			local unlocked = if type(world) == "table" and type(world.unlocked) == "table" then world.unlocked else {}
			for _, id in pairs(unlocked) do
				if type(id) == "number" then
					local key = CinematicsData.ArrivalPrefix .. tostring(id)
					if CinematicsData.SeenKeys[key] then
						seen[key] = true
					end
				end
			end
			data.seen = seen
			return data
		end,
		-- v19: the dedicated mount slot (data/Mounts Slot). A saved block keeps the true flags of known mounts; a profile that
		-- already finished a module a mount is granted on is given that mount, since its moment is long past
		[19] = function(data)
			local saved = if type(data.mounts) == "table" then data.mounts else {}
			local savedOwned = if type(saved.owned) == "table" then saved.owned else {}
			local owned: { [string]: boolean } = {}
			for id in pairs(MountsData.Slot) do
				if savedOwned[id] == true then
					owned[id] = true
				end
			end
			local worlds = if type(data.modules) == "table" then data.modules else {}
			for id, row in pairs(MountsData.Slot) do
				local moduleId = row.grantOnModule
				if moduleId ~= nil then
					for _, modules in pairs(worlds) do
						local progress = if type(modules) == "table" then modules[moduleId] else nil
						if type(progress) == "table" and progress.completedAt ~= nil then
							owned[id] = true
						end
					end
				end
			end
			local active = if type(saved.active) == "string" and owned[saved.active] then saved.active else nil
			data.mounts = { owned = owned, active = active }
			return data
		end,
		-- v20 (Decision B76): favourite species (speciesId -> true) and ships whose completion was celebrated (shipId -> true).
		-- Both start empty; a saved map keeps only its string keys that are true. A ship already complete before this version
		-- therefore gets the one non-blocking notice on its next join (Services/ShipCelebration), then its receipt.
		[20] = function(data)
			data.favorites = trueFlags(data.favorites)
			data.shipCelebrated = trueFlags(data.shipCelebrated)
			return data
		end,
		-- v21: the Peddler block. The free gift is limited to one claim a UTC day and the introductory offer shows until the
		-- first purchase; a save without the block has met nobody and taken no gift, a saved block keeps its valid fields.
		[21] = function(data)
			local saved = if type(data.peddler) == "table" then data.peddler else {}
			local peddler = defaultPeddler()
			if saved.met == true then
				peddler.met = true
			end
			if type(saved.freeDay) == "number" and saved.freeDay >= 0 and saved.freeDay == saved.freeDay then
				peddler.freeDay = saved.freeDay
			end
			data.peddler = peddler
			-- Same version, the tutorial reorder (round 5): the first catch now comes before the wreck plates (old steps 1
			-- plates, 2 catch; now 1 catch, 2 plates; later steps keep their index). A save part way through either of the
			-- first two old steps has not made its first catch yet, so it restarts at the catch with a fresh counter.
			if data.tutorialStep == 1 or data.tutorialStep == 2 then
				data.tutorialStep = 1
				data.tutorialCounter = 0
			end
			return data
		end,
		-- v22: the Jet Boost (World 3 Field Notes step 2, Services/Traversal) is owned gear like the Glider; a saved gear table
		-- gains jetBoost = false unless it already says true. A save with no gear table gets the template's at the fill below.
		[22] = function(data)
			if type(data.gear) == "table" then
				data.gear.jetBoost = data.gear.jetBoost == true
			end
			return data
		end,
		-- v23: the Ship Wardrobe. owned keeps only string keys that are true; equipped keeps only string slot -> string id pairs. Whether an
		-- id is still in the catalog is Services/Wardrobe's check when it reads, so a retired id never breaks a save.
		[23] = function(data)
			local saved = if type(data.wardrobe) == "table" then data.wardrobe else {}
			local equipped: { [string]: string } = {}
			if type(saved.equipped) == "table" then
				for slot, id in pairs(saved.equipped) do
					if type(slot) == "string" and type(id) == "string" then
						equipped[slot] = id
					end
				end
			end
			data.wardrobe = { owned = trueFlags(saved.owned), equipped = equipped }
			return data
		end,
		-- v24: species mastery (data/Mastery). A saved block keeps only its string keys that are true. Star 1 is the codex entry, which the
		-- profile already holds, so nothing is stored for it. Star 3 is back-filled from the records: a species with an alien that has
		-- worked as long as the Elder stage, or is at the fusion level, is marked. A labelled size band is marked for each alien still held in
		-- it; a band whose alien was released or fused away cannot be proven, so it counts again from the next catch.
		[24] = function(data)
			local saved = if type(data.mastery) == "table" then data.mastery else {}
			local bands: { [string]: { [string]: boolean } } = {}
			if type(saved.bands) == "table" then
				for species, set in pairs(saved.bands) do
					if type(species) == "string" and type(set) == "table" then
						bands[species] = trueFlags(set)
					end
				end
			end
			local elder = trueFlags(saved.elder)
			if type(data.aliens) == "table" then
				for _, record in pairs(data.aliens) do
					if type(record) == "table" and type(record.species) == "string" then
						if type(record.size) == "string" and table.find(MasteryRules.starBands, record.size) then
							local seen = bands[record.species] or {}
							seen[record.size] = true
							bands[record.species] = seen
						end
						local worked = tonumber(record.workedSeconds) or 0
						local level = tonumber(record.level) or 1
						if worked >= MasteryRules.elderSeconds or level >= MasteryRules.fusionLevel then
							elder[record.species] = true
						end
					end
				end
			end
			data.mastery = { bands = bands, elder = elder, setsClaimed = trueFlags(saved.setsClaimed) }
			return data
		end,
		-- v25: per-world statistics (Shared/WorldStats). No history is invented: each world the save has unlocked gets an empty record
		-- marked partial, which counts from now on and is shown as "since the update"; a world unlocked later starts complete.
		[25] = function(data)
			local world = if type(data.world) == "table" then data.world else {}
			local out: { [string]: any } = {}
			if type(data.worldStats) == "table" then
				for key, record in pairs(data.worldStats) do
					local id = tonumber(key)
					if id ~= nil and type(record) == "table" then
						local clean: { [string]: any } = { catches = wholeCount(record.catches), perfects = wholeCount(record.perfects), playSeconds = wholeCount(record.playSeconds) }
						if record.partial == true then
							clean.partial = true
						end
						out[tostring(math.floor(id))] = clean
					end
				end
			end
			if type(world.unlocked) == "table" then
				for _, id in ipairs(world.unlocked) do
					if type(id) == "number" and id == id and out[tostring(math.floor(id))] == nil then
						out[tostring(math.floor(id))] = { catches = 0, perfects = 0, playSeconds = 0, partial = true }
					end
				end
			end
			data.worldStats = out
			return data
		end,
	}

	-- A save written by a newer version of the game (a server still running old code during an update) is returned
	-- untouched: this code does not know its fields, so it neither migrates nor fills it. tryLoad refuses to own such a
	-- save, so it is never written back by old code.
	local function isFromTheFuture(data: any): boolean
		return (tonumber(data.version) or 1) > SCHEMA_VERSION
	end

	local function migrate(data: any): any
		if isFromTheFuture(data) then
			return data :: any
		end
		local version = tonumber(data.version) or 1
		while version < SCHEMA_VERSION do
			local step = migrations[version + 1]
			if step then
				data = step(data)
			end
			version += 1
			data.version = version
		end
		-- fill any missing top-level fields from the template without touching existing values
		local fresh = template()
		for k, v in pairs(fresh) do
			if data[k] == nil then
				data[k] = v
			end
		end
		return data :: any
	end

	return {
		SCHEMA_VERSION = SCHEMA_VERSION,
		template = template,
		migrations = migrations,
		migrate = migrate,
		isFromTheFuture = isFromTheFuture,
	}
end

return ProfileSchema
