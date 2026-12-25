--!strict
-- ReplicatedStorage.Shared.MaterialInfo: the two plain lines about a key material, read from data (Round 18, owner feedback O14/O21).
-- Purpose: which ship parts consume it and how many (data/Modules keyMaterial and keyCount, so a trial economy's counts show as they
-- are). Condition: when its nodes exist (data/KeyMaterials condition). Pure; returns string keys and numbers, the caller formats them.
local KeyMaterials = require(script.Parent.data.KeyMaterials)
local Modules = require(script.Parent.data.Modules)

local MaterialInfo = {}

export type Use = { moduleName: string, count: number, world: number }

-- Every ship part that needs this material, in world then part order.
function MaterialInfo.Uses(materialId: string): { Use }
	local out: { Use } = {}
	local worlds: { number } = {}
	for worldId in pairs(Modules.Worlds) do
		table.insert(worlds, worldId)
	end
	table.sort(worlds)
	for _, worldId in ipairs(worlds) do
		for _, def in ipairs(Modules.Worlds[worldId]) do
			if def.keyMaterial == materialId then
				table.insert(out, { moduleName = def.name, count = def.keyCount, world = worldId })
			end
		end
	end
	return out
end

-- "Any" (no limit), "Quest" (no node: a quest hands it over) or the weather/time condition name the strings table phrases.
function MaterialInfo.ConditionKey(materialId: string): string
	local def = KeyMaterials[materialId]
	return if def then def.condition else "Any"
end

return MaterialInfo
