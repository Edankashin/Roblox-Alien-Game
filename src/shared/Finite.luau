--!strict
-- Non-finite numbers (NaN, inf, -inf) cannot be written to a DataStore: one in a profile fails every save of that player.
-- Finite.Scrub walks a table and replaces each with 0, so a save that failed for that reason can succeed on its retry.
-- Pure, so it runs under tools/test.sh. Used by the server's PlayerData when a save errors.
local Finite = {}

function Finite.IsFinite(value: number): boolean
	return value == value and value ~= math.huge and value ~= -math.huge
end

-- Replaces every non-finite number in the table and the tables inside it with 0. Answers the dotted paths it changed
-- (for the log), at most `maxReport` of them. A table reached twice is walked once.
function Finite.Scrub(root: { [any]: any }, maxReport: number?): { string }
	local changed: { string } = {}
	local limit = maxReport or 20
	local seen: { [any]: boolean } = {}
	local function walk(node: { [any]: any }, path: string)
		if seen[node] then
			return
		end
		seen[node] = true
		for key, value in pairs(node) do
			local here = if path == "" then tostring(key) else path .. "." .. tostring(key)
			if type(value) == "number" then
				if not Finite.IsFinite(value) then
					node[key] = 0
					if #changed < limit then
						table.insert(changed, here)
					end
				end
			elseif type(value) == "table" then
				walk(value, here)
			end
		end
	end
	walk(root, "")
	return changed
end

return Finite
