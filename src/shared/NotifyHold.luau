--!strict
-- ReplicatedStorage.Shared.NotifyHold: the pure rule for toasts held while a panel or a full-screen moment is open (Round 15, behind
-- data/Flags.FieldHud). No instances; headless-tested (tests/NotifyHold.spec.luau). Presentation only.
-- Round 16: a toast has a kind. "milestone" (a ship part or ship done, a quest step, a new unlock: data/Notify Milestones) waits for
-- the player to be back in the field and is NEVER dropped by age or by the cap; "ambient" (data/Notify Ambient: mail, a friend, the
-- weekly alien) waits too but may be dropped when old or over the cap; "response" (the answer to a tap in the open panel: "Need more
-- Scrap", "Mount on", a pickup) shows at once.
local NotifyHold = {}

export type Held = { at: number, item: any?, milestone: boolean? }
export type Kind = string -- "milestone", "ambient" or "response"

-- "show" now, or "hold" until the panel closes. A failure or a small pickup passes through at once.
function NotifyHold.Decide(blocked: boolean, passThrough: boolean): string
	if blocked and not passThrough then
		return "hold"
	end
	return "show"
end

-- A Lua pattern for what a string-table template (a string.format template such as "%s complete!") produces, or nil when the
-- template has no fixed words to match on (a bare "%s" would match everything).
function NotifyHold.Pattern(template: string): string?
	local parts = string.split(template, "%%") -- a literal percent sign is "%%"
	local out: { string } = {}
	local literal = 0
	for i, part in ipairs(parts) do
		local rest = part
		local pieces: { string } = {}
		while #rest > 0 do
			local s, e = string.find(rest, "%%[%d%.%-]*[sdfi]")
			if s == nil then
				table.insert(pieces, (string.gsub(rest, "[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")))
				literal += #rest
				break
			end
			local before = string.sub(rest, 1, s - 1)
			table.insert(pieces, (string.gsub(before, "[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")))
			literal += #before
			table.insert(pieces, ".-")
			rest = string.sub(rest, (e :: number) + 1)
		end
		table.insert(out, table.concat(pieces))
		if i < #parts then
			table.insert(out, "%%")
			literal += 1
		end
	end
	local trimmed = string.gsub(template, "%%[%d%.%-]*[sdfi]", "")
	if #string.gsub(trimmed, "%s", "") == 0 or literal == 0 then
		return nil
	end
	return "^" .. table.concat(out) .. "$"
end

-- The patterns of a list of templates, those with fixed words only.
function NotifyHold.Compile(templates: { string }): { string }
	local list: { string } = {}
	for _, template in ipairs(templates) do
		local pattern = NotifyHold.Pattern(template)
		if pattern then
			table.insert(list, pattern)
		end
	end
	return list
end

local function matches(text: string, patterns: { string }): boolean
	for _, pattern in ipairs(patterns) do
		if string.find(text, pattern) ~= nil then
			return true
		end
	end
	return false
end

-- The kind of a toast's text. Milestones win over ambient; anything not listed is the answer to something the player just did.
function NotifyHold.Classify(text: string, milestones: { string }, ambient: { string }): Kind
	if matches(text, milestones) then
		return "milestone"
	end
	if matches(text, ambient) then
		return "ambient"
	end
	return "response"
end

-- Whether a toast skips the hold while a panel or moment blocks: a response, a pickup (merge key) or an action toast.
function NotifyHold.PassThrough(kind: Kind, hasMergeKey: boolean, hasAction: boolean): boolean
	return kind == "response" or hasMergeKey or hasAction
end

-- Adds `entry` and keeps at most `cap` entries: the oldest non-milestone goes first, and a milestone is never removed (so a queue of
-- milestones may stand over the cap). A milestone whose text is already waiting is not added twice (`text` of the item, when given).
function NotifyHold.Push(queue: { Held }, entry: Held, cap: number)
	table.insert(queue, entry)
	local limit = math.max(cap, 0)
	while #queue > limit do
		local victim: number? = nil
		for i, held in ipairs(queue) do
			if not held.milestone then
				victim = i
				break
			end
		end
		if victim == nil then
			return
		end
		table.remove(queue, victim)
	end
end

-- Whether `queue` already holds an entry whose item text is `text`.
function NotifyHold.HasText(queue: { Held }, text: string): boolean
	for _, held in ipairs(queue) do
		local item = held.item
		if type(item) == "table" and item.text == text then
			return true
		end
	end
	return false
end

-- The entries to show now, in arrival order: a milestone always, the others unless older than `maxAge` seconds at `now`.
function NotifyHold.Release(queue: { Held }, now: number, maxAge: number): { Held }
	local out: { Held } = {}
	for _, entry in ipairs(queue) do
		if entry.milestone == true or now - entry.at <= maxAge then
			table.insert(out, entry)
		end
	end
	return out
end

return NotifyHold
