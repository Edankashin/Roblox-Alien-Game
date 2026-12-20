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

return true
