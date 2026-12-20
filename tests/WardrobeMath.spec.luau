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


describe("every Wardrobe item draws something", function()
	it("sells exactly 36 items, and every item of the catalog has a drawing signature", function()
		local sellable = F.zero
		for _, item in ipairs(Data.Items) do
			if not item.setOnly then
				sellable += F.one
			end
			expect(Math.DrawSignature(item, Data :: any) ~= nil).toEqual(true)
		end
		expect(sellable).toEqual(36)
	end)
	it("no two items look the same: the signature (slot, style data, colours) is unique", function()
		local seen: { [string]: string } = {}
		for _, item in ipairs(Data.Items) do
			local signature = Math.DrawSignature(item, Data :: any) :: string
			expect(seen[signature]).toEqual(nil)
			seen[signature] = item.id
		end
	end)
	it("a style differs from the others of its slot in more than colour (trail, fanfare, flag, decal, pose)", function()
		local bare: { [string]: string } = {}
		for _, item in ipairs(Data.Items) do
			if item.slot == "Trail" or item.slot == "Fanfare" or item.slot == "Flag" or item.slot == "Decal" or item.slot == "Pose" then
				local plain = { slot = item.slot, style = item.style, color = "000000", color2 = nil }
				local signature = Math.DrawSignature(plain, Data :: any) :: string
				local key = item.slot .. ":" .. (item.style :: string)
				bare[key] = signature
			end
		end
		local seen: { [string]: string } = {}
		for key, signature in pairs(bare) do
			expect(seen[signature]).toEqual(nil)
			seen[signature] = key
		end
	end)
	it("the drawing needs only what the data gives: paint and window colours, flag and emblem cells, pose motion", function()
		for _, item in ipairs(Data.Items) do
			if item.slot == "Paint" or item.slot == "WindowLight" then
				expect(item.color ~= nil).toEqual(true)
			elseif item.slot == "Flag" then
				local rows = Data.FlagPatterns[item.style :: string]
				expect(#rows > F.zero).toEqual(true)
				local symbols = F.zero
				for _, row in ipairs(rows) do
					expect(#row).toEqual(Data.FlagCols)
					expect(row:gsub("[wok%.]", "")).toEqual("")
					symbols += #row - #row:gsub("[wok]", "")
				end
				expect(symbols > F.zero).toEqual(true) -- a symbol is drawn, not just a coloured rectangle
				if table.concat(rows):find("o", 1, true) then
					expect(item.color2 ~= nil).toEqual(true)
				end
			elseif item.slot == "Trail" then
				local style = Data.TrailStyles[item.style :: string]
				expect(style.widthScale > F.zero).toEqual(true)
				expect(style.rate > F.zero or style.stops ~= nil).toEqual(true) -- sparks or a multi-colour ribbon
			elseif item.slot == "Fanfare" then
				local style = Data.FanfareStyles[item.style :: string]
				expect(style.count > F.zero and style.size > F.zero and style.life > F.zero).toEqual(true)
				expect(style.speedMax >= style.speedMin).toEqual(true)
			end
		end
	end)
	it("an item that draws nothing is never sold", function()
		local ghost = { id = "Ghost", slot = "Trail", style = "nope", color = "FFFFFF" }
		expect(Math.DrawSignature(ghost, Data :: any)).toEqual(nil)
		local still = { slot = "Pose", style = "still" }
		local tables: any = { EmblemPatterns = {}, FlagPatterns = {}, TrailStyles = {}, FanfareStyles = {}, PoseMotion = { still = { hover = 0, tiltX = 0, tiltZ = 0, sway = 0, swayHz = 0, bob = 0, bobHz = 0 } } }
		expect(Math.DrawSignature(still, tables)).toEqual(nil)
	end)
end)

return true
