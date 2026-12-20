--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Data = require(Shared.data.Mastery)
local Wardrobe = require(Shared.data.Wardrobe)
local Luck = require(Shared.data.Luck)
local Math = require(Shared.MasteryMath)
local WardrobeMath = require(Shared.WardrobeMath)
local F = require(script.Parent.Fixtures)

local starBands = Math.StarBands()
local BAND = starBands[F.one]
local WORLD = F.one
local entries: { Math.RosterEntry } = {
	{ id = "A", world = WORLD, tier = "Common", limited = false },
	{ id = "B", world = WORLD, tier = "Rare", limited = false },
	{ id = "Hidden", world = WORLD, tier = "Secret", limited = false },
	{ id = "Event", world = WORLD, tier = "Rare", limited = true },
	{ id = "Other", world = F.two, tier = "Common", limited = false },
}

-- Gives `id` every star in `state` (the codex entry is the caller's `caught`).
local function giveAll(state: Math.State, id: string)
	for _, band in ipairs(starBands) do
		Math.RecordBand(state, id, band, starBands)
	end
	Math.RecordElder(state, id)
end

describe("MasteryMath", function()
	it("asks for exactly the labelled size bands, never Normal or Small", function()
		expect(#starBands > 0).toEqual(true)
		expect(table.find(starBands, "Normal")).toEqual(nil)
		expect(table.find(starBands, "Small")).toEqual(nil)
		expect(table.find(starBands, "Tiny") ~= nil).toEqual(true)
		expect(table.find(starBands, "Huge") ~= nil).toEqual(true)
	end)
	it("records only labelled bands and reports a change once", function()
		local state = Math.Empty()
		expect(Math.RecordBand(state, "A", "Normal", starBands)).toEqual(false)
		expect(Math.RecordBand(state, "A", BAND, starBands)).toEqual(true)
		expect(Math.RecordBand(state, "A", BAND, starBands)).toEqual(false)
		expect(Math.RecordElder(state, "A")).toEqual(true)
		expect(Math.RecordElder(state, "A")).toEqual(false)
	end)
	it("Star 1 is caught; Star 2 needs every labelled band; Star 3 needs Elder or the fusion level", function()
		local state = Math.Empty()
		local stars = Math.Stars(state, "A", false, starBands)
		expect(Math.Count(stars)).toEqual(F.zero)
		stars = Math.Stars(state, "A", true, starBands)
		expect(stars[1]).toEqual(true)
		expect(stars[2]).toEqual(false)
		expect(stars[3]).toEqual(false)
		for index, band in ipairs(starBands) do
			Math.RecordBand(state, "A", band, starBands)
			local partial = Math.Stars(state, "A", true, starBands)
			expect(partial[2]).toEqual(index == #starBands)
		end
		Math.RecordElder(state, "A")
		expect(Math.Count(Math.Stars(state, "A", true, starBands))).toEqual(Data.Stars)
		-- bands and Elder recorded without a codex entry (a data fix) give no star
		expect(Math.Count(Math.Stars(state, "A", false, starBands))).toEqual(F.zero)
	end)
	it("what proves Star 3 on a record: worked time at Elder or the fusion level", function()
		expect(Math.ProvesStar3(F.zero, F.one, F.tick)).toEqual(false)
		expect(Math.ProvesStar3(F.tick, F.one, F.tick)).toEqual(true)
		expect(Math.ProvesStar3(F.zero, Data.FusionLevel, F.tick)).toEqual(true)
		expect(Math.ProvesStar3(F.zero, Data.FusionLevel - F.one, F.tick)).toEqual(false)
	end)
	it("a page's Set leaves out Secret and limited species and other worlds", function()
		local roster = Math.Roster(entries, WORLD)
		expect(#roster).toEqual(F.two)
		expect(table.find(roster, "A") ~= nil).toEqual(true)
		expect(table.find(roster, "B") ~= nil).toEqual(true)
		expect(#Math.Roster(entries, F.two + F.one)).toEqual(F.zero)
	end)
	it("the real roster has no Secret and no event species in it", function()
		local all = Math.Entries()
		local roster = Math.Roster(all, WORLD)
		expect(#roster > 0).toEqual(true)
		for _, id in ipairs(roster) do
			for _, entry in ipairs(all) do
				if entry.id == id then
					expect(entry.tier ~= "Secret").toEqual(true)
					expect(entry.limited).toEqual(false)
				end
			end
		end
	end)
	it("counts a Set per star and is whole only when every species has the star", function()
		local state = Math.Empty()
		local roster = Math.Roster(entries, WORLD)
		local caught = { A = true, B = true }
		local set = Math.SetState(state, caught, roster, starBands)
		expect(set.total).toEqual(F.two)
		expect(set.at[1]).toEqual(F.two)
		expect(set.at[2]).toEqual(F.zero)
		expect(set.complete[1]).toEqual(true)
		expect(set.complete[2]).toEqual(false)
		giveAll(state, "A")
		set = Math.SetState(state, caught, roster, starBands)
		expect(set.at[2]).toEqual(F.one)
		expect(set.complete[2]).toEqual(false)
		giveAll(state, "B")
		set = Math.SetState(state, caught, roster, starBands)
		expect(set.complete[2]).toEqual(true)
		expect(set.complete[3]).toEqual(true)
		-- an empty page is never whole
		local empty = Math.SetState(state, caught, {}, starBands)
		expect(empty.complete[1]).toEqual(false)
	end)
	it("a Set star is earned once: claimed keys never come back", function()
		local state = Math.Empty()
		local roster = Math.Roster(entries, WORLD)
		local caught = { A = true, B = true }
		giveAll(state, "A")
		giveAll(state, "B")
		local set = Math.SetState(state, caught, roster, starBands)
		local earned = Math.Earned(set, state.setsClaimed, WORLD)
		expect(#earned).toEqual(Data.Stars)
		for _, star in ipairs(earned) do
			state.setsClaimed[Math.SetKey(WORLD, star)] = true
		end
		expect(#Math.Earned(set, state.setsClaimed, WORLD)).toEqual(F.zero)
		-- another world's claims do not count here
		expect(#Math.Earned(set, {}, F.two)).toEqual(Data.Stars)
	end)
	it("rewards: Star 1 pays no item (the existing luck page); Stars 2 and 3 name setOnly Wardrobe items", function()
		for world, rewards in pairs(Data.SetRewards) do
			expect(Math.RewardItem(world, F.one)).toEqual(nil)
			for star, id in pairs(rewards) do
				expect(Math.RewardItem(world, star)).toEqual(id)
				local item = Wardrobe.ById[id]
				expect(item ~= nil).toEqual(true)
				expect(item.setOnly).toEqual(true)
				expect(item.scrap).toEqual(F.zero)
			end
		end
		expect(Math.RewardItem(-F.one, Data.Stars)).toEqual(nil)
	end)
	it("a Set-only item can never be bought, even with the Scrap and the unlock", function()
		local byId = (Wardrobe.ById :: any) :: { [string]: WardrobeMath.Item }
		local id = Data.SetRewards[WORLD][Data.Stars]
		local ok, why = WardrobeMath.CanBuy(byId, {}, F.tick, id, true)
		expect(ok).toEqual(false)
		expect(why).toEqual("SetOnly")
	end)
	it("a page whole at Star 1 gives the permanent page luck, a page short of it gives none, and an empty page gives none", function()
		local state = Math.Empty()
		local roster = Math.Roster(entries, WORLD)
		local caught: { [string]: boolean } = {}
		expect(Math.PageLuck(Math.SetState(state, caught, roster, starBands))).toEqual(F.zero)
		caught.A = true
		expect(Math.PageLuck(Math.SetState(state, caught, roster, starBands))).toEqual(F.zero)
		caught.B = true
		expect(Math.PageLuck(Math.SetState(state, caught, roster, starBands))).toEqual(Luck.Sources.CodexPagePermanent)
		expect(Math.PageLuck(Math.SetState(state, caught, {}, starBands))).toEqual(F.zero)
		-- Star 2 and 3 being missing changes nothing: the luck is the Star 1 page's
		expect(Math.PageLuck(Math.SetState(state, { Other = true }, Math.Roster(entries, F.two), starBands))).toEqual(Luck.Sources.CodexPagePermanent)
	end)
	it("an egg or gift in a labelled band counts like a catch, and Normal or Small do not", function()
		expect(Math.CountsBand(BAND, starBands)).toEqual(true)
		expect(Math.CountsBand("Normal", starBands)).toEqual(false)
		expect(Math.CountsBand("Small", starBands)).toEqual(false)
		expect(Math.CountsBand("NoSuchBand", starBands)).toEqual(false)
		local state = Math.Empty()
		expect(Math.RecordBand(state, "A", BAND, starBands)).toEqual(Math.CountsBand(BAND, starBands))
	end)
	it("packs card lines by rank, in reading order, and never drops the overlay line for the Set", function()
		local lines: { Math.RankedLine } = {
			{ text = "event", rank = F.two + F.two },
			{ text = "jobs", rank = F.two + F.one },
			{ text = "caught", rank = F.one },
			{ text = "overlay", rank = F.two },
		}
		local room = F.two
		local kept = Math.PackLines(lines, room)
		expect(#kept).toEqual(room)
		expect(kept[F.one]).toEqual("caught") -- reading order: caught came before the overlay line in the list
		expect(kept[F.two]).toEqual("overlay")
		expect(#Math.PackLines(lines, F.two + F.one)).toEqual(F.two + F.one)
		expect(Math.PackLines(lines, F.zero)[F.one]).toEqual(nil)
		expect(#Math.PackLines(lines, F.two * F.two * F.two)).toEqual(#lines)
	end)
	it("cleans a saved block to string keys with true", function()
		local out = Math.Clean({ bands = { A = { Tiny = true, Big = F.one } }, elder = { A = true, B = false }, setsClaimed = { ["1:2"] = true } })
		expect(out.bands.A.Tiny).toEqual(true)
		expect(out.bands.A.Big).toEqual(nil)
		expect(out.elder.A).toEqual(true)
		expect(out.elder.B).toEqual(nil)
		expect(out.setsClaimed["1:2"]).toEqual(true)
		expect(next(Math.Clean(F.one).bands)).toEqual(nil)
	end)
end)


-- Round 8 (lane C): every Set requirement, independent and combined completion, no duplicate pay after a reconnect or a reconcile on join,
-- and hatched or gifted aliens counting by the same size rule. Rosters are the real World 1 and 2 pages; the "profile" is a plain State.
local GrowthData = require(Shared.data.Growth)
local ELDER = GrowthData.ById[Data.ElderStage].workedSeconds
local allEntries = Math.Entries()
local realWorlds = { F.one, F.two }
local realRosters: { [number]: { string } } = { [F.one] = Math.Roster(allEntries, F.one), [F.two] = Math.Roster(allEntries, F.two) }

local function caughtAll(world: number): { [string]: boolean }
	local out: { [string]: boolean } = {}
	for _, id in ipairs(realRosters[world]) do
		out[id] = true
	end
	return out
end

describe("MasteryMath every Set requirement", function()
	it("Star 1 needs only the codex entry, nothing else", function()
		local state = Math.Empty()
		local stars = Math.Stars(state, "A", true, starBands)
		expect(stars[Data.StarCaught]).toEqual(true)
		expect(stars[Data.StarSizes]).toEqual(false)
		expect(stars[Data.StarElder]).toEqual(false)
		expect(Math.Stars(state, "A", false, starBands)[Data.StarCaught]).toEqual(false)
	end)
	it("Star 2 needs every labelled band: leaving out any one band keeps it off", function()
		for _, left in ipairs(starBands) do
			local state = Math.Empty()
			for _, band in ipairs(starBands) do
				if band ~= left then
					Math.RecordBand(state, "A", band, starBands)
				end
			end
			expect(Math.Stars(state, "A", true, starBands)[Data.StarSizes]).toEqual(false)
			Math.RecordBand(state, "A", left, starBands)
			expect(Math.Stars(state, "A", true, starBands)[Data.StarSizes]).toEqual(true)
		end
		-- and never without the species being caught
		local state = Math.Empty()
		for _, band in ipairs(starBands) do
			Math.RecordBand(state, "A", band, starBands)
		end
		expect(Math.Stars(state, "A", false, starBands)[Data.StarSizes]).toEqual(false)
	end)
	it("Star 3 needs Elder worked time or the fusion level, and one less of either is not enough", function()
		expect(Math.ProvesStar3(ELDER, F.one, ELDER)).toEqual(true)
		expect(Math.ProvesStar3(ELDER - F.one, F.one, ELDER)).toEqual(false)
		expect(Math.ProvesStar3(F.zero, Data.FusionLevel, ELDER)).toEqual(true)
		expect(Math.ProvesStar3(F.zero, Data.FusionLevel - F.one, ELDER)).toEqual(false)
		local state = Math.Empty()
		expect(Math.Stars(state, "A", true, starBands)[Data.StarElder]).toEqual(false)
		Math.RecordElder(state, "A")
		expect(Math.Stars(state, "A", true, starBands)[Data.StarElder]).toEqual(true)
	end)
	it("a Set star needs EVERY species of the page: one species short at each star keeps the Set open", function()
		for _, world in ipairs(realWorlds) do
			local roster = realRosters[world]
			for star = F.one, Data.Stars do
				for _, missing in ipairs(roster) do
					local state = Math.Empty()
					local caught = caughtAll(world)
					for _, id in ipairs(roster) do
						if id ~= missing then
							if star >= Data.StarSizes then
								for _, band in ipairs(starBands) do
									Math.RecordBand(state, id, band, starBands)
								end
							end
							if star >= Data.StarElder then
								Math.RecordElder(state, id)
							end
						end
					end
					if star == F.one then
						caught[missing] = nil
					end
					local set = Math.SetState(state, caught, roster, starBands)
					expect(set.complete[star]).toEqual(false)
				end
			end
		end
	end)
end)

describe("MasteryMath Set completion and payment", function()
	local function fill(state: Math.State, world: number, stars: { number })
		for _, id in ipairs(realRosters[world]) do
			for _, star in ipairs(stars) do
				if star == Data.StarSizes then
					for _, band in ipairs(starBands) do
						Math.RecordBand(state, id, band, starBands)
					end
				elseif star == Data.StarElder then
					Math.RecordElder(state, id)
				end
			end
		end
	end
	it("stars complete independently: Star 3 alone pays Star 3 (and the caught star) but not Star 2", function()
		local state = Math.Empty()
		fill(state, F.one, { Data.StarElder })
		local paid = Math.PaySets(state, caughtAll(F.one), realWorlds, realRosters, starBands)
		local got: { [number]: string? } = {}
		for _, entry in ipairs(paid) do
			if entry.world == F.one then
				got[entry.star] = entry.item or "none"
			end
		end
		expect(got[Data.StarCaught]).toEqual("none") -- Star 1 pays no item (the page luck)
		expect(got[Data.StarSizes]).toEqual(nil)
		expect(got[Data.StarElder]).toEqual(Data.SetRewards[F.one][Data.StarElder])
	end)
	it("completing all three together pays each star once, Star 1 with no item", function()
		local state = Math.Empty()
		fill(state, F.one, { Data.StarSizes, Data.StarElder })
		local paid = Math.PaySets(state, caughtAll(F.one), realWorlds, realRosters, starBands)
		expect(#paid).toEqual(Data.Stars)
		expect(paid[F.one].item).toEqual(nil)
		expect(paid[F.two].item).toEqual(Data.SetRewards[F.one][Data.StarSizes])
		expect(paid[Data.Stars].item).toEqual(Data.SetRewards[F.one][Data.StarElder])
	end)
	it("a worlds' pages are separate: filling World 1 pays nothing for World 2", function()
		local state = Math.Empty()
		fill(state, F.one, { Data.StarSizes, Data.StarElder })
		for _, entry in ipairs(Math.PaySets(state, caughtAll(F.one), realWorlds, realRosters, starBands)) do
			expect(entry.world).toEqual(F.one)
		end
	end)
	it("nothing is paid twice: a second pass, a reconnect (saved state cleaned and read back) and a reconcile on join pay nothing", function()
		local state = Math.Empty()
		fill(state, F.one, { Data.StarSizes, Data.StarElder })
		local caught = caughtAll(F.one)
		expect(#Math.PaySets(state, caught, realWorlds, realRosters, starBands)).toEqual(Data.Stars)
		expect(#Math.PaySets(state, caught, realWorlds, realRosters, starBands)).toEqual(F.zero)
		local reloaded = Math.Clean(state) -- what the save keeps
		expect(#Math.PaySets(reloaded, caught, realWorlds, realRosters, starBands)).toEqual(F.zero)
		-- the load-time reconcile: every held alien is recorded again, then the Sets are paid again
		for _, id in ipairs(realRosters[F.one]) do
			Math.RecordHeld(reloaded, id, BAND, ELDER, F.one, starBands, ELDER)
		end
		expect(#Math.PaySets(reloaded, caught, realWorlds, realRosters, starBands)).toEqual(F.zero)
		-- a second server that loaded the same saved block pays nothing either
		expect(#Math.PaySets(Math.Clean(state), caught, realWorlds, realRosters, starBands)).toEqual(F.zero)
	end)
	it("a star whose reward row does not exist yet stays unclaimed, so the reward is not lost when the row is added", function()
		local world = F.two * F.two * F.two * F.two * F.two * F.two -- a world with no SetRewards row
		expect(Data.SetRewards[world]).toEqual(nil)
		local roster = { "A" }
		local state = Math.Empty()
		giveAll(state, "A")
		local paid = Math.PaySets(state, { A = true }, { world }, { [world] = roster }, starBands)
		expect(#paid).toEqual(F.one) -- only Star 1 (which pays no item) is claimed
		expect(paid[F.one].star).toEqual(Data.StarCaught)
		expect(state.setsClaimed[Math.SetKey(world, Data.StarSizes)]).toEqual(nil)
		expect(state.setsClaimed[Math.SetKey(world, Data.StarElder)]).toEqual(nil)
		expect(#Math.PaySets(state, { A = true }, { world }, { [world] = roster }, starBands)).toEqual(F.zero)
	end)
end)

describe("MasteryMath hatched and gifted aliens", function()
	it("a hatched or gifted alien proves a size star exactly as a caught one: a labelled band counts, Normal and Small do not", function()
		for _, band in ipairs(starBands) do
			local state = Math.Empty()
			expect(Math.RecordHeld(state, "A", band, F.zero, F.one, starBands, ELDER)).toEqual(true)
			expect(state.bands.A[band]).toEqual(true)
		end
		for _, plain in ipairs({ "Normal", "Small" }) do
			local state = Math.Empty()
			expect(Math.RecordHeld(state, "A", plain, F.zero, F.one, starBands, ELDER)).toEqual(false)
			expect(state.bands.A).toEqual(nil)
		end
	end)
	it("holding one alien of every labelled band, whatever road they came by, gives Star 2; one band short does not", function()
		local state = Math.Empty()
		for index, band in ipairs(starBands) do
			Math.RecordHeld(state, "A", band, F.zero, F.one, starBands, ELDER)
			expect(Math.Stars(state, "A", true, starBands)[Data.StarSizes]).toEqual(index == #starBands)
		end
	end)
	it("a held Elder or fusion-level copy gives Star 3 on load, a young level-1 one does not", function()
		local young = Math.Empty()
		expect(Math.RecordHeld(young, "A", "Normal", ELDER - F.one, F.one, starBands, ELDER)).toEqual(false)
		local elder = Math.Empty()
		expect(Math.RecordHeld(elder, "A", "Normal", ELDER, F.one, starBands, ELDER)).toEqual(true)
		local fused = Math.Empty()
		expect(Math.RecordHeld(fused, "A", "Normal", F.zero, Data.FusionLevel, starBands, ELDER)).toEqual(true)
	end)
	it("the page luck follows only the caught star, however the aliens came", function()
		local state = Math.Empty()
		local caught = caughtAll(F.one)
		expect(Math.PageLuck(Math.SetState(state, caught, realRosters[F.one], starBands))).toEqual(Luck.Sources.CodexPagePermanent)
		expect(Math.PageLuck(Math.SetState(state, {}, realRosters[F.one], starBands))).toEqual(F.zero)
	end)
end)

return true
