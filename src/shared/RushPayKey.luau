--!strict
-- The idempotency key of a Catch Rush prize paid to a player who is not in the server (PlayerData.GrantOffline), pure
-- (tests/RushPayKey.spec.luau). The key sits in profile.shop.receipts, the saved id history that already exists, so the
-- credit and its key land in one write and no schema field is added. Only "rush:" keys are pruned here (oldest first), so a
-- Robux receipt id is never pushed out by prizes.
local RushPayKey = {}

local PREFIX = "rush:"

function RushPayKey.Key(settledAt: number, jobId: string): string
	return PREFIX .. tostring(settledAt) .. ":" .. jobId
end

-- Records `key` unless it is already there. True when it was new (the caller applies the prize), false when this prize was
-- already paid (the caller applies nothing and reports done).
function RushPayKey.Claim(receipts: { [string]: number }, key: string, now: number, memory: number): boolean
	if receipts[key] ~= nil then
		return false
	end
	receipts[key] = now
	local keys: { string } = {}
	for k in pairs(receipts) do
		if string.sub(k, 1, #PREFIX) == PREFIX and k ~= key then
			table.insert(keys, k)
		end
	end
	local excess = #keys + 1 - memory
	if excess > 0 then
		table.sort(keys, function(a, b)
			if receipts[a] ~= receipts[b] then
				return receipts[a] < receipts[b]
			end
			return a < b
		end)
		for i = 1, math.min(excess, #keys) do
			receipts[keys[i]] = nil
		end
	end
	return true
end

return RushPayKey
