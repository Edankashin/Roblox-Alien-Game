--!strict
-- ReplicatedStorage.Shared.WardrobeMath: the pure rules of the Ship Wardrobe (data/Wardrobe). No Roblox types, so the specs run
-- headless. Services/Wardrobe applies them on the live profile; the client uses the same functions only to grey out buttons,
-- never to decide (the server answers every buy and equip).

local WardrobeMath = {}

export type Item = { id: string, slot: string, scrap: number, setOnly: boolean? }
export type State = { owned: { [string]: boolean }, equipped: { [string]: string } }

-- The Wardrobe opens after the first ship: that ship is whole, or the profile has already launched to a later world.
function WardrobeMath.Unlocked(firstShipComplete: boolean, worldsUnlocked: number, firstWorldCount: number): boolean
	return firstShipComplete or worldsUnlocked > firstWorldCount
end

-- Whether `id` can be bought now, with the reason when it cannot. Reasons: Locked, Unknown, SetOnly (a Set reward, data/Mastery: never sold), Owned, NotEnoughScrap.
function WardrobeMath.CanBuy(byId: { [string]: Item }, owned: { [string]: boolean }, scrap: number, id: any, unlocked: boolean): (boolean, string?)
	if not unlocked then
		return false, "Locked"
	end
	if type(id) ~= "string" then
		return false, "Unknown"
	end
	local item = byId[id]
	if not item then
		return false, "Unknown"
	end
	if item.setOnly == true then
		return false, "SetOnly"
	end
	if owned[id] == true then
		return false, "Owned"
	end
	if scrap < item.scrap then
		return false, "NotEnoughScrap"
	end
	return true, nil
end

export type Tables = {
	EmblemPatterns: { [string]: { string } },
	FlagPatterns: { [string]: { string } },
	TrailStyles: { [string]: { [string]: any } },
	FanfareStyles: { [string]: { [string]: any } },
	PoseMotion: { [string]: { [string]: any } },
}

local function describe(value: any): string
	if type(value) ~= "table" then
		return tostring(value)
	end
	local keys: { string } = {}
	for key in pairs(value) do
		table.insert(keys, tostring(key))
	end
	table.sort(keys)
	local parts: { string } = {}
	for _, key in ipairs(keys) do
		local inner = value[key] ~= nil and value[key] or value[tonumber(key) :: number]
		table.insert(parts, key .. "=" .. describe(inner))
	end
	return "{" .. table.concat(parts, ",") .. "}"
end

-- What an item actually draws, as one string: its slot, the data its style looks up, and its colours. nil when it draws nothing (an
-- unknown style, no colour where one is drawn, a pose that does not move). Two items of a slot with the same signature look the same,
-- so the spec forbids it, and the server refuses to sell an item with no signature (Services/Wardrobe, reason NoEffect).
function WardrobeMath.DrawSignature(item: any, tables: Tables): string?
	local style = item.style
	local looked: any = nil
	if item.slot == "Paint" or item.slot == "WindowLight" then
		if item.color == nil then
			return nil
		end
	elseif item.slot == "Decal" then
		looked = if style then tables.EmblemPatterns[style] else nil
		if looked == nil or item.color == nil then
			return nil
		end
	elseif item.slot == "Flag" then
		looked = if style then tables.FlagPatterns[style] else nil
		if looked == nil or item.color == nil then
			return nil
		end
	elseif item.slot == "Trail" then
		looked = if style then tables.TrailStyles[style] else nil
		if looked == nil or item.color == nil then
			return nil
		end
	elseif item.slot == "Fanfare" then
		looked = if style then tables.FanfareStyles[style] else nil
		if looked == nil or item.color == nil then
			return nil
		end
	elseif item.slot == "Pose" then
		looked = if style then tables.PoseMotion[style] else nil
		if looked == nil then
			return nil
		end
		local moves = false
		for _, key in ipairs({ "hover", "tiltX", "tiltZ", "sway", "bob" }) do
			moves = moves or (looked[key] :: number) ~= 0
		end
		if not moves then
			return nil
		end
	else
		return nil
	end
	return table.concat({ item.slot, describe(looked), item.color or "-", item.color2 or "-" }, "|")
end

-- Equip `id` (or, with id nil and a slot, take that slot's item off). Returns ok, reason, slot. Only owned items can be worn; one item per slot.
-- Reasons: Locked, Unknown, NotOwned, BadSlot.
function WardrobeMath.Equip(byId: { [string]: Item }, state: State, id: any, slot: any, unlocked: boolean): (boolean, string?, string?)
	if not unlocked then
		return false, "Locked", nil
	end
	if id == nil then
		if type(slot) ~= "string" then
			return false, "BadSlot", nil
		end
		state.equipped[slot] = nil
		return true, nil, slot
	end
	if type(id) ~= "string" then
		return false, "Unknown", nil
	end
	local item = byId[id]
	if not item then
		return false, "Unknown", nil
	end
	if state.owned[id] ~= true then
		return false, "NotOwned", nil
	end
	state.equipped[item.slot] = id
	return true, nil, item.slot
end

-- The sum of every price: what completing the catalog costs.
function WardrobeMath.Total(items: { Item }): number
	local total = 0
	for _, item in ipairs(items) do
		total += item.scrap
	end
	return total
end

-- A saved wardrobe made valid: owned keeps only known ids set true; equipped keeps only a slot's own owned item. Unknown ids drop.
function WardrobeMath.Clean(byId: { [string]: Item }, saved: any): State
	local owned: { [string]: boolean } = {}
	local equipped: { [string]: string } = {}
	if type(saved) == "table" then
		if type(saved.owned) == "table" then
			for id, value in pairs(saved.owned) do
				if type(id) == "string" and value == true and byId[id] then
					owned[id] = true
				end
			end
		end
		if type(saved.equipped) == "table" then
			for slot, id in pairs(saved.equipped) do
				local item = if type(id) == "string" then byId[id] else nil
				if type(slot) == "string" and item and item.slot == slot and owned[id] == true then
					equipped[slot] = id
				end
			end
		end
	end
	return { owned = owned, equipped = equipped }
end

return WardrobeMath
