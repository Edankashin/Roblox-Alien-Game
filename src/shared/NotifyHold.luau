--!strict
-- ReplicatedStorage.Shared.NotifyHold: the pure rule for toasts held while a panel or a full-screen moment is open (Round 15, behind
-- data/Flags.FieldHud). No instances; headless-tested (tests/NotifyHold.spec.luau). Presentation only.
local NotifyHold = {}

export type Held = { at: number, item: any? }

-- "show" now, or "hold" until the panel closes. A failure or a small pickup passes through at once.
function NotifyHold.Decide(blocked: boolean, passThrough: boolean): string
	if blocked and not passThrough then
		return "hold"
	end
	return "show"
end

-- Adds `entry` and keeps the newest `cap` entries (the oldest go first).
function NotifyHold.Push(queue: { Held }, entry: Held, cap: number)
	table.insert(queue, entry)
	while #queue > math.max(cap, 0) do
		table.remove(queue, 1)
	end
end

-- The entries to show now, in arrival order, with those older than `maxAge` seconds at `now` dropped.
function NotifyHold.Release(queue: { Held }, now: number, maxAge: number): { Held }
	local out: { Held } = {}
	for _, entry in ipairs(queue) do
		if now - entry.at <= maxAge then
			table.insert(out, entry)
		end
	end
	return out
end

return NotifyHold
