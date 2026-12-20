--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Data = require(Shared.data.Wardrobe)
local Strings = require(Shared.strings.en)
local Config = require(Shared.data.Config)
local Math = require(Shared.WardrobeMath)
local F = require(script.Parent.Fixtures)

local byId = (Data.ById :: any) :: { [string]: Math.Item }
local PAINT = "PaintSky"
local price = Data.ById[PAINT].scrap

local function row_uses_second(rows: { string }): boolean
	for _, row in ipairs(rows) do
		if row:find("o", F.one, true) then
			return true
		end
	end
	return false
end

describe("WardrobeMath", function()
	it("opens after the first ship is whole or the profile has launched", function()
		expect(Math.Unlocked(false, F.one, Config.FirstWorldId)).toEqual(false)
		expect(Math.Unlocked(true, F.one, Config.FirstWorldId)).toEqual(true)
		expect(Math.Unlocked(false, F.two, Config.FirstWorldId)).toEqual(true)
	end)
	it("buys only what is known, unowned, affordable and unlocked", function()
		local owned = {}
		local ok, why = Math.CanBuy(byId, owned, price, PAINT, false)
		expect(ok).toEqual(false)
		expect(why).toEqual("Locked")
		ok, why = Math.CanBuy(byId, owned, price, "Nope", true)
		expect(why).toEqual("Unknown")
		ok, why = Math.CanBuy(byId, owned, price, F.one, true)
		expect(why).toEqual("Unknown")
		ok, why = Math.CanBuy(byId, owned, price - F.one, PAINT, true)
		expect(why).toEqual("NotEnoughScrap")
		ok, why = Math.CanBuy(byId, owned, price, PAINT, true)
		expect(ok).toEqual(true)
		owned[PAINT] = true
		ok, why = Math.CanBuy(byId, owned, price, PAINT, true)
		expect(why).toEqual("Owned")
	end)
	it("wears only owned items, one per slot, and takes a slot off", function()
		local state = { owned = {}, equipped = {} }
		local ok, why = Math.Equip(byId, state, PAINT, nil, true)
		expect(why).toEqual("NotOwned")
		state.owned[PAINT] = true
		ok, why = Math.Equip(byId, state, PAINT, nil, true)
		expect(ok).toEqual(true)
		expect(state.equipped.Paint).toEqual(PAINT)
		ok, why = Math.Equip(byId, state, PAINT, nil, false)
		expect(why).toEqual("Locked")
		ok, why = Math.Equip(byId, state, "Nope", nil, true)
		expect(why).toEqual("Unknown")
		ok, why = Math.Equip(byId, state, nil, F.one, true)
		expect(why).toEqual("BadSlot")
		ok = Math.Equip(byId, state, nil, "Paint", true)
		expect(ok).toEqual(true)
		expect(state.equipped.Paint).toEqual(nil)
	end)
	it("Clean drops unknown ids and an item worn in the wrong slot or not owned", function()
		local clean = Math.Clean(byId, { owned = { [PAINT] = true, Gone = true }, equipped = { Paint = PAINT, Flag = PAINT, Trail = "TrailSparkle" } })
		expect(clean.owned[PAINT]).toEqual(true)
		expect(clean.owned.Gone).toEqual(nil)
		expect(clean.equipped.Paint).toEqual(PAINT)
		expect(clean.equipped.Flag).toEqual(nil)
		expect(clean.equipped.Trail).toEqual(nil)
		expect(next(Math.Clean(byId, F.one).owned)).toEqual(nil)
	end)
	it("the catalog is well formed: unique ids, known slots, a name and a price each (a Set reward has none), Scrap only", function()
		local slots = {}
		for _, slot in ipairs(Data.Slots) do slots[slot] = true end
		local seen = {}
		for _, item in ipairs(Data.Items) do
			expect(seen[item.id]).toEqual(nil)
			seen[item.id] = true
			expect(slots[item.slot]).toEqual(true)
			expect(if item.setOnly == true then item.scrap == F.zero else item.scrap > F.zero).toEqual(true) -- a Set reward (data/Mastery) has no price
			expect(type(Strings[item.nameKey])).toEqual("string")
		end
		for _, slot in ipairs(Data.Slots) do
			expect(type(Strings[Data.SlotNameKeys[slot]])).toEqual("string")
		end
		expect(Math.Total(Data.Items :: any) >= Data.Items[F.one].scrap).toEqual(true)
	end)
	it("every drawn slot has what the Fx needs: a pattern for each Decal, a motion for each Pose, a colour for each WindowLight", function()
		for _, item in ipairs(Data.Items) do
			if item.slot == "Decal" then
				local rows = Data.EmblemPatterns[item.style :: string]
				expect(rows ~= nil).toEqual(true)
				for _, row in ipairs(rows) do
					expect(#row).toEqual(#rows[F.one])
					expect(row:gsub("[#o%.]", "")).toEqual("")
				end
				expect(#rows).toEqual(#rows[F.one]) -- square pixel art
				if row_uses_second(rows) then
					expect(item.color2 ~= nil).toEqual(true)
				end
			elseif item.slot == "Pose" then
				local motion = Data.PoseMotion[item.style :: string]
				expect(motion ~= nil).toEqual(true)
				expect(motion.swayHz >= F.zero and motion.bobHz >= F.zero).toEqual(true)
				expect(if motion.sway ~= F.zero then motion.swayHz > F.zero else true).toEqual(true)
				expect(if motion.bob ~= F.zero then motion.bobHz > F.zero else true).toEqual(true)
			elseif item.slot == "WindowLight" then
				expect(item.color ~= nil).toEqual(true)
			end
		end
	end)
end)

return true
