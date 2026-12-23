--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.data.Config)
local Settings = require(Shared.data.Settings)
local Jobs = require(Shared.data.Jobs)
local Sizes = require(Shared.data.Sizes)
local Cinematics = require(Shared.data.Cinematics)
local MountsData = require(Shared.data.Mounts)
local MasteryData = require(Shared.data.Mastery)
local GrowthData = require(Shared.data.Growth)
local MasteryMath = require(Shared.MasteryMath)
local ELDER_SECONDS = GrowthData.ById[MasteryData.ElderStage].workedSeconds
local F = require(script.Parent.Fixtures)
local Schema = require(script.Parent.Parent.src.server.ProfileSchema).new(Config, Settings, Jobs, Cinematics, MountsData, { elderSeconds = ELDER_SECONDS, fusionLevel = MasteryData.FusionLevel, starBands = MasteryMath.StarBands() })

local function clone(value)
	if type(value) ~= "table" then return value end
	local out = {}
	for key, child in pairs(value) do out[key] = clone(child) end
	return out
end

local function same(actual, expected)
	expect(type(actual)).toEqual(type(expected))
	if type(expected) ~= "table" then
		expect(actual).toEqual(expected)
		return
	end
	for key, child in pairs(expected) do same(actual[key], child) end
	for key in pairs(actual) do expect(expected[key] ~= nil).toEqual(true) end
end

-- v1 had the original inventory bags and quest count maps. v2 adds only items
-- and progress inside those blocks; missing top-level fields are template-filled.
local function v1()
	return {
		version = F.one,
		quests = { daily = {}, weekly = {}, fieldNotes = {} },
		inventory = { keyMaterials = {}, lures = {}, powerUps = {} },
		world = { current = F.one, unlocked = { F.one }, outposts = {} },
	}
end

-- Explicit Types.Profile shape, independent of template() so omitting a template
-- field fails. Optional lock/starterSpecies are checked separately below.
local shape = {
	version = "number", scrap = "number", aliens = "table", stations = "table", modules = "table",
	world = { current = "number", unlocked = "table", outposts = "table" },
	codex = "table", gear = { boots = "boolean", hoverboard = "boolean", glider = "boolean", radar = "number" },
	companions = "table", companionSlots = "number",
	home = { unlocked = "boolean", visits = "number", items = "table", habitatSettled = "number",
		mail = "table", visitors = "table", waves = { day = "number", sent = "number", got = "number" } },
	quests = { daily = { period = "string", ids = "table", progress = "table", claimed = "table", rerolls = "number" },
		weekly = { period = "string", ids = "table", progress = "table", claimed = "table", rerolls = "number" },
		fieldNotes = "table", progress = "table" },
	gifts = { daysPlayed = "number", claimed = "table", lastPlayDay = "number" },
	playtime = { day = "number", seconds = "number", claimed = "table" }, storage = { bayLevel = "number" },
	seen = "table", favorites = "table", shipCelebrated = "table", peddler = { met = "boolean", freeDay = "number" }, wardrobe = { owned = "table", equipped = "table" }, mounts = { owned = "table" },
	spins = { free = "number", banked = "number", lastFree = "number" }, luck = { pity = "number" },
	purchases = "table", shop = { receipts = "table" }, buffs = "table",
	inventory = { keyMaterials = "table", lures = "table", powerUps = "table", items = "table" },
	stats = { catches = "number", perfects = "number", playSeconds = "number" }, settings = "table",
	tutorialStep = "number", social = { sessions = "number", groupClaimed = "boolean", referredBy = "number",
		referralClaimed = "boolean", referralsRewarded = "number", notifyAskedAt = "number" },
	codes = "table", seasons = "table", tutorialCounter = "number", lastSeen = "number", firstSeen = "number",
}
local function assertShape(value, expected)
	for key, kind in pairs(expected) do
		if type(kind) == "table" then
			expect(type(value[key])).toEqual("table")
			assertShape(value[key], kind)
		else expect(type(value[key])).toEqual(kind) end
	end
end

-- These are schema step identities, not balance expectations.
local settingsVersion = F.two + F.one -- v3
local homeVersion = (F.two + F.one) * (F.two + F.one) + F.one -- v10
local habitatVersion = homeVersion + F.two -- v12
local mailVersion = habitatVersion + F.one -- v13
local waveVersion = mailVersion + F.one -- v14
local seasonVersion = waveVersion + F.one -- v15
local playtimeVersion = seasonVersion + F.one -- v16
local storageVersion = playtimeVersion + F.one -- v17
local seenVersion = storageVersion + F.one -- v18
local mountsVersion = seenVersion + F.one -- v19
local savedFieldsVersion = mountsVersion + F.one -- v20
local peddlerVersion = savedFieldsVersion + F.one -- v21
local jetBoostVersion = peddlerVersion + F.one -- v22
local wardrobeVersion = jetBoostVersion + F.one -- v23
local masteryVersion = wardrobeVersion + F.one -- v24
local worldStatsVersion = masteryVersion + F.one -- v25

-- The seen key of a world's first arrival, spelled the way data/Cinematics names it.
local function arrivalKey(worldId)
	return Cinematics.ArrivalPrefix .. tostring(worldId)
end

describe("ProfileSchema", function()
	it("minimal v1 fills every required Profile field with the right type", function()
		local profile = Schema.migrate(v1())
		expect(profile.version).toEqual(Schema.SCHEMA_VERSION)
		assertShape(profile, shape)
		expect(profile.lock).toEqual(nil)
		expect(profile.shop.starterSpecies).toEqual(nil)
		for _, job in ipairs(Jobs.Order) do
			expect(profile.stations[job].slots).toEqual(Config.StationStartSlots)
			same(profile.stations[job].assigned, {})
		end
		for _, setting in ipairs(Settings.Order) do expect(profile.settings[setting.key]).toEqual(setting.default) end
	end)
	it("migrate(template()) preserves all fields and table identity", function()
		local profile = Schema.template()
		local before = clone(profile)
		expect(Schema.migrate(profile)).toEqual(profile)
		same(profile, before)
	end)
	it("templates own independent nested tables", function()
		local a, b = Schema.template(), Schema.template()
		a.home.items.probe = { itemId = "test" }
		a.stations[Jobs.Order[F.one]].assigned[F.one] = "test"
		expect(next(b.home.items)).toEqual(nil)
		expect(next(b.stations[Jobs.Order[F.one]].assigned)).toEqual(nil)
	end)
	local versions = {}
	for version in pairs(Schema.migrations) do table.insert(versions, version) end
	table.sort(versions)
	for _, version in ipairs(versions) do
		it("step v" .. tostring(version) .. " is idempotent on its migrated result", function()
			local profile = v1()
			for _, previous in ipairs(versions) do
				if previous > version then break end
				profile = Schema.migrations[previous](profile)
			end
			local before = clone(profile)
			expect(Schema.migrations[version](profile)).toEqual(profile)
			same(profile, before)
		end)
	end
	it("v3 drops unknown settings, keeps numeric known values, defaults missing/invalid ones", function()
		local def = Settings.Order[F.one]
		local value = def.levels[#def.levels]
		local saved = { settings = { [def.key] = value, UnknownSetting = F.one } }
		Schema.migrations[settingsVersion](saved)
		expect(saved.settings.UnknownSetting).toEqual(nil)
		for _, row in ipairs(Settings.Order) do
			expect(saved.settings[row.key]).toEqual(if row.key == def.key then value else row.default)
		end
		local invalid = { settings = { [def.key] = "bad" } }
		Schema.migrations[settingsVersion](invalid)
		expect(invalid.settings[def.key]).toEqual(def.default)
	end)
	it("v10 unlocks a missing home only after a launch", function()
		for _, worlds in ipairs({ { F.one }, { F.one, F.two } }) do
			local saved = { world = { unlocked = worlds } }
			Schema.migrations[homeVersion](saved)
			expect(saved.home.unlocked).toEqual(#worlds >= F.two)
		end
		local existing = { home = { unlocked = false, visits = F.one }, world = { unlocked = { F.one, F.two } } }
		local before = clone(existing)
		Schema.migrations[homeVersion](existing)
		same(existing, before)
	end)
	it("v12 timestamps new habitats once and preserves an existing clock", function()
		local saved = { home = {} }
		local before = os.time()
		Schema.migrations[habitatVersion](saved)
		expect(saved.home.habitatSettled >= before and saved.home.habitatSettled <= os.time()).toEqual(true)
		saved.home.habitatSettled = F.tick
		Schema.migrations[habitatVersion](saved)
		expect(saved.home.habitatSettled).toEqual(F.tick)
	end)
	it("v13 mail and visitors start empty and existing entries survive", function()
		local saved = { home = {} }
		Schema.migrations[mailVersion](saved)
		same(saved.home.mail, {})
		same(saved.home.visitors, {})
		saved.home.mail.probe = "mail"
		saved.home.visitors.probe = "visitor"
		local before = clone(saved)
		Schema.migrations[mailVersion](saved)
		same(saved, before)
	end)
	it("v14 initializes the empty wave tally; v15 initializes seasons", function()
		local saved = { home = {} }
		Schema.migrations[waveVersion](saved)
		same(saved.home.waves, { day = F.zero, sent = F.zero, got = F.zero })
		Schema.migrations[seasonVersion](saved)
		same(saved.seasons, {})
		saved.seasons.probe = { progress = F.one }
		local before = clone(saved)
		Schema.migrations[seasonVersion](saved)
		same(saved, before)
	end)
	it("v16 starts today's playtime empty and keeps a saved count and its claims", function()
		local saved = {}
		Schema.migrations[playtimeVersion](saved)
		same(saved.playtime, { day = F.zero, seconds = F.zero, claimed = {} })
		saved.playtime.day = F.tick
		saved.playtime.seconds = F.tick + F.one
		saved.playtime.claimed[tostring(F.one)] = true
		local before = clone(saved)
		Schema.migrations[playtimeVersion](saved)
		same(saved, before)
		local damaged = { playtime = { day = "x", seconds = F.tick, claimed = "no" } }
		Schema.migrations[playtimeVersion](damaged)
		same(damaged.playtime, { day = F.zero, seconds = F.tick, claimed = {} })
	end)
	it("v17 starts with no Storage Bay level bought and keeps a saved level", function()
		local saved = {}
		Schema.migrations[storageVersion](saved)
		same(saved.storage, { bayLevel = F.zero })
		saved.storage.bayLevel = F.two
		local before = clone(saved)
		Schema.migrations[storageVersion](saved)
		same(saved, before)
		local damaged = { storage = { bayLevel = "x", extra = F.one } }
		Schema.migrations[storageVersion](damaged)
		same(damaged.storage, { bayLevel = F.zero })
		local notATable = { storage = "no" }
		Schema.migrations[storageVersion](notATable)
		same(notATable.storage, { bayLevel = F.zero })
	end)
	it("a v16 save migrates to the current version with a Storage Bay level of 0", function()
		local saved = Schema.template()
		saved.version = playtimeVersion
		saved.storage = nil
		local profile = Schema.migrate(saved)
		expect(profile.version).toEqual(Schema.SCHEMA_VERSION)
		same(profile.storage, { bayLevel = F.zero })
	end)
	it("v18 starts with nothing watched, marks the arrival of every unlocked world and keeps known saved keys", function()
		local fresh = {}
		Schema.migrations[seenVersion](fresh)
		same(fresh.seen, {})
		local veteran = { world = { unlocked = { F.one, F.two } } }
		Schema.migrations[seenVersion](veteran)
		same(veteran.seen, { [arrivalKey(F.one)] = true, [arrivalKey(F.two)] = true })
		local before = clone(veteran)
		Schema.migrations[seenVersion](veteran)
		same(veteran, before)
		-- a world with no arrival moment is ignored, and so is a saved key the data does not list
		local unlisted = F.zero
		while Cinematics.SeenKeys[arrivalKey(unlisted)] do
			unlisted += F.one
		end
		local odd = { world = { unlocked = { F.one, unlisted, "x" } }, seen = { [arrivalKey(F.two)] = true, Junk = true, [arrivalKey(unlisted)] = true } }
		Schema.migrations[seenVersion](odd)
		same(odd.seen, { [arrivalKey(F.one)] = true, [arrivalKey(F.two)] = true })
		local damaged = { seen = "no", world = "no" }
		Schema.migrations[seenVersion](damaged)
		same(damaged.seen, {})
		local falseFlag = { seen = { [arrivalKey(F.one)] = false } }
		Schema.migrations[seenVersion](falseFlag)
		same(falseFlag.seen, {})
	end)
	it("a v17 save migrates to the current version with its unlocked worlds' arrivals watched", function()
		local saved = Schema.template()
		saved.version = storageVersion
		saved.seen = nil
		saved.world.unlocked = { F.one }
		local profile = Schema.migrate(saved)
		expect(profile.version).toEqual(Schema.SCHEMA_VERSION)
		same(profile.seen, { [arrivalKey(F.one)] = true })
	end)
	it("v19 gives the Starter mount to a profile whose Hull Frame is done, and only to it", function()
		local done = Schema.template()
		done.version = seenVersion
		done.mounts = nil
		done.modules = { [tostring(F.one)] = { HullFrame = { completedAt = F.tick } } }
		local migrated = Schema.migrations[mountsVersion](done)
		same(migrated.mounts.owned, { Starter = true })
		expect(migrated.mounts.active).toEqual(nil)
		local fresh = Schema.template()
		fresh.mounts = nil
		fresh.modules = { [tostring(F.one)] = { HullFrame = { started = true } } }
		same(Schema.migrations[mountsVersion](fresh).mounts.owned, {})
		local damaged = { mounts = { owned = "x", active = "Nope" }, modules = "x" }
		local repaired = Schema.migrations[mountsVersion](damaged)
		same(repaired.mounts.owned, {})
		expect(repaired.mounts.active).toEqual(nil)
		same(Schema.template().mounts.owned, {})
	end)
	it("v20 adds empty favorites and shipCelebrated, keeps true string flags and drops garbage", function()
		local old = Schema.template()
		old.version = mountsVersion
		old.favorites = nil
		old.shipCelebrated = nil
		local profile = Schema.migrate(old)
		expect(profile.version).toEqual(Schema.SCHEMA_VERSION)
		same(profile.favorites, {})
		same(profile.shipCelebrated, {})
		local saved = { favorites = { Pengoo = true, Gone = false, Odd = "yes", [F.one] = true }, shipCelebrated = { ["ship:1"] = true, ["ship:2"] = F.one } }
		Schema.migrations[savedFieldsVersion](saved)
		same(saved.favorites, { Pengoo = true })
		same(saved.shipCelebrated, { ["ship:1"] = true })
		local before = clone(saved)
		Schema.migrations[savedFieldsVersion](saved)
		same(saved, before)
		local damaged = { favorites = "no", shipCelebrated = F.one }
		Schema.migrations[savedFieldsVersion](damaged)
		same(damaged.favorites, {})
		same(damaged.shipCelebrated, {})
	end)
	it("v21 adds the Peddler block: not met, no free day; a saved block keeps only its valid fields", function()
		local old = Schema.template()
		old.version = savedFieldsVersion
		old.peddler = nil
		local profile = Schema.migrate(old)
		expect(profile.version).toEqual(Schema.SCHEMA_VERSION)
		same(profile.peddler, { met = false, freeDay = F.zero })
		local saved = { peddler = { met = true, freeDay = F.tick, extra = F.one } }
		Schema.migrations[peddlerVersion](saved)
		same(saved.peddler, { met = true, freeDay = F.tick })
		local before = clone(saved)
		Schema.migrations[peddlerVersion](saved)
		same(saved, before)
		local damaged = { peddler = { met = "yes", freeDay = "x" } }
		Schema.migrations[peddlerVersion](damaged)
		same(damaged.peddler, { met = false, freeDay = F.zero })
		local notATable = { peddler = F.one }
		Schema.migrations[peddlerVersion](notATable)
		same(notATable.peddler, { met = false, freeDay = F.zero })
		same(Schema.template().peddler, { met = false, freeDay = F.zero })
	end)
	it("v21 restarts a save inside the first two old tutorial steps at the first catch; later steps keep their index", function()
		local two = F.one + F.one
		for _, step in ipairs({ F.one, two }) do
			local saved = { tutorialStep = step, tutorialCounter = two }
			Schema.migrations[peddlerVersion](saved)
			expect(saved.tutorialStep).toEqual(F.one)
			expect(saved.tutorialCounter).toEqual(F.zero)
		end
		local later = { tutorialStep = two + F.one, tutorialCounter = F.one }
		Schema.migrations[peddlerVersion](later)
		expect(later.tutorialStep).toEqual(two + F.one)
		expect(later.tutorialCounter).toEqual(F.one)
	end)
	it("v22 adds jetBoost to a saved gear table and keeps a saved true", function()
		local old = { gear = { boots = true, hoverboard = false, glider = false, radar = F.one } }
		Schema.migrations[jetBoostVersion](old)
		expect(old.gear.jetBoost).toEqual(false)
		expect(old.gear.boots).toEqual(true)
		local owned = { gear = { jetBoost = true } }
		Schema.migrations[jetBoostVersion](owned)
		expect(owned.gear.jetBoost).toEqual(true)
		local none = {}
		Schema.migrations[jetBoostVersion](none)
		expect(none.gear).toEqual(nil)
		expect(Schema.template().gear.jetBoost).toEqual(false)
	end)
	it("v23 adds the Ship Wardrobe: nothing owned or worn; a saved block keeps only valid pairs", function()
		local old = {}
		Schema.migrations[wardrobeVersion](old)
		same(old.wardrobe, { owned = {}, equipped = {} })
		same(Schema.template().wardrobe, { owned = {}, equipped = {} })
		local saved = { wardrobe = { owned = { PaintSky = true, Gone = false, [F.one] = true }, equipped = { Paint = "PaintSky", Trail = F.one } } }
		Schema.migrations[wardrobeVersion](saved)
		same(saved.wardrobe, { owned = { PaintSky = true }, equipped = { Paint = "PaintSky" } })
		local damaged = { wardrobe = F.one }
		Schema.migrations[wardrobeVersion](damaged)
		same(damaged.wardrobe, { owned = {}, equipped = {} })
		local profile = Schema.migrate({ version = jetBoostVersion })
		expect(profile.version).toEqual(Schema.SCHEMA_VERSION)
		same(profile.wardrobe, { owned = {}, equipped = {} })
	end)
	it("v24 adds species mastery: empty for a new save, Star 3 and held size bands back-filled from the records, a saved block cleaned", function()
		same(Schema.template().mastery, { bands = {}, elder = {}, setsClaimed = {} })
		local old = {
			aliens = {
				a = { species = "Mossbop", workedSeconds = ELDER_SECONDS, level = F.one, size = "Normal" },
				b = { species = "Pebblet", workedSeconds = F.zero, level = MasteryData.FusionLevel, size = "Huge" },
				c = { species = "Glimmo", workedSeconds = ELDER_SECONDS - F.one, level = F.one, size = "Tiny" },
				d = { species = "Twiglet" },
			},
		}
		Schema.migrations[masteryVersion](old)
		same(old.mastery, {
			bands = { Pebblet = { Huge = true }, Glimmo = { Tiny = true } },
			elder = { Mossbop = true, Pebblet = true },
			setsClaimed = {},
		})
		local saved = { mastery = { bands = { Mossbop = { Big = true, Gone = false } }, elder = { Pengoo = true, Bad = false }, setsClaimed = { ["1:2"] = true, [F.one] = true } } }
		Schema.migrations[masteryVersion](saved)
		same(saved.mastery, { bands = { Mossbop = { Big = true } }, elder = { Pengoo = true }, setsClaimed = { ["1:2"] = true } })
		local damaged = { mastery = F.one }
		Schema.migrations[masteryVersion](damaged)
		same(damaged.mastery, { bands = {}, elder = {}, setsClaimed = {} })
		local profile = Schema.migrate({ version = wardrobeVersion })
		expect(profile.version).toEqual(Schema.SCHEMA_VERSION)
		same(profile.mastery, { bands = {}, elder = {}, setsClaimed = {} })
	end)
	it("v25 adds per-world statistics: empty for a new save, a partial empty record for each world a legacy save has unlocked, nothing backfilled", function()
		same(Schema.template().worldStats, {})
		local old = { stats = { catches = 900, perfects = 100, playSeconds = 50000 }, world = { current = 2, unlocked = { 1, 2 } } }
		Schema.migrations[worldStatsVersion](old)
		same(old.worldStats, {
			["1"] = { catches = 0, perfects = 0, playSeconds = 0, partial = true },
			["2"] = { catches = 0, perfects = 0, playSeconds = 0, partial = true },
		})
		local saved = { world = { unlocked = { 1, 2 } }, worldStats = { ["1"] = { catches = 7.9, perfects = -1, playSeconds = "x" }, junk = { catches = 1 }, ["2"] = 5 } }
		Schema.migrations[worldStatsVersion](saved)
		same(saved.worldStats, {
			["1"] = { catches = 7, perfects = 0, playSeconds = 0 },
			["2"] = { catches = 0, perfects = 0, playSeconds = 0, partial = true },
		})
		local damaged = { world = F.one, worldStats = F.one }
		Schema.migrations[worldStatsVersion](damaged)
		same(damaged.worldStats, {})
		local profile = Schema.migrate({ version = masteryVersion, world = { unlocked = { 1 } } })
		expect(profile.version).toEqual(Schema.SCHEMA_VERSION)
		expect(profile.worldStats["1"].partial).toEqual(true)
	end)
	it("favorites and shipCelebrated survive a round trip through migrate", function()
		local saved = Schema.template()
		saved.favorites.Pengoo = true
		saved.shipCelebrated["ship:1"] = true
		local profile = Schema.migrate(clone(saved))
		same(profile.favorites, { Pengoo = true })
		same(profile.shipCelebrated, { ["ship:1"] = true })
	end)
	it("a new profile has watched nothing", function()
		same(Schema.template().seen, {})
	end)
	it("legacy alien size and worked time are added without losing saved values", function()
		local saved = v1()
		saved.aliens = { old = {}, kept = { size = Sizes.Default, workedSeconds = F.tick } }
		Schema.migrate(saved)
		expect(saved.aliens.old.size).toEqual(Sizes.Default)
		expect(saved.aliens.old.workedSeconds).toEqual(F.zero)
		expect(saved.aliens.kept.size).toEqual(Sizes.Default)
		expect(saved.aliens.kept.workedSeconds).toEqual(F.tick)
	end)
	it("future numeric and string versions return untouched, even with missing fields", function()
		for _, version in ipairs({ Schema.SCHEMA_VERSION + F.one, tostring(Schema.SCHEMA_VERSION + F.one) }) do
			local saved = { version = version, future = { marker = "keep", value = F.tick } }
			local nested = saved.future
			local before = clone(saved)
			expect(Schema.isFromTheFuture(saved)).toEqual(true)
			expect(Schema.migrate(saved)).toEqual(saved)
			expect(saved.future).toEqual(nested)
			same(saved, before)
		end
		expect(Schema.isFromTheFuture(Schema.template())).toEqual(false)
	end)
end)
return true
