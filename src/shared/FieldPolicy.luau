--!strict
-- ReplicatedStorage.Shared.FieldPolicy: pure presentation decisions shared by the HUD, the world labels, the notice inbox and the
-- Ship rows (Round 14, from the owner's Field UI prototype, adapted and typed). Nothing here touches an instance, a remote or a
-- save; the callers pass in what the server and the screens already know. Lives in Shared so the headless specs can run it.
-- Used only while data/Flags.FieldHud is on (development, default off).

local FieldPolicy = {}

export type State = {
	travel: boolean?,
	cinematic: boolean?,
	reveal: boolean?,
	catching: boolean?,
	panel: boolean?,
}
export type Rect = { x: number, y: number, w: number, h: number }
export type Mode = "cinematic" | "reveal" | "catch" | "panel" | "explore"
export type ModuleRow = {
	done: boolean?,
	building: boolean?,
	queued: boolean?,
	paid: boolean?,
	canCancel: boolean?,
	materialsFull: boolean?,
	locked: boolean?,
}
-- What a Ship row says: one of these keys (the screen maps each to a string in shared/strings).
export type ModuleLabel = "Installed" | "Assembling" | "Queued" | "Ready" | "Locked" | "Collect"

local GAP = 6 -- pixels kept clear around a reserved rectangle

-- The one thing the screen is doing. Travel and launch win over a reveal, a reveal over the catch bar, the bar over a panel.
function FieldPolicy.Mode(s: State): Mode
	if s.travel or s.cinematic then
		return "cinematic"
	end
	if s.reveal then
		return "reveal"
	end
	if s.catching then
		return "catch"
	end
	if s.panel then
		return "panel"
	end
	return "explore"
end

-- May a world label draw at `rect` (screen pixels, the same space as `reserved`)? Only while exploring, or for the catch
-- target during a catch, and never over or within GAP pixels of a reserved rectangle (a HUD block, the jump button, the stick).
function FieldPolicy.LabelAllowed(s: State, rect: Rect?, reserved: { Rect }, isTarget: boolean?): boolean
	local mode = FieldPolicy.Mode(s)
	if mode ~= "explore" and not (mode == "catch" and isTarget == true) then
		return false
	end
	if not rect then
		return false
	end
	for _, r in ipairs(reserved) do
		if rect.x < r.x + r.w + GAP and rect.x + rect.w + GAP > r.x and rect.y < r.y + r.h + GAP and rect.y + rect.h + GAP > r.y then
			return false
		end
	end
	return true
end

-- A Ship row from server-backed state: its label, whether the pay-for-materials actions show, and whether Cancel shows.
-- A part that is installed, assembling, queued or already paid never offers a material purchase.
function FieldPolicy.ModuleState(row: ModuleRow): (ModuleLabel, boolean, boolean)
	if row.done then
		return "Installed", false, false
	end
	if row.building then
		return "Assembling", false, false
	end
	if row.queued then
		return "Queued", false, row.canCancel == true
	end
	if row.paid and row.materialsFull then
		return "Ready", false, false
	end
	if row.locked then
		return "Locked", false, false
	end
	return "Collect", not row.materialsFull and not row.paid, false
end

export type Inbox = {
	Push: (key: string, message: string, expires: number, now: number, sticky: boolean?) -> (), -- sticky (a milestone): never dropped unseen, by age or by the cap
	Read: (state: State, now: number) -> string?,
	Clear: () -> (),
	Count: () -> number,
}
type Entry = { key: string, message: string, expires: number, untilTime: number?, sticky: boolean? }

local MAX_QUEUED = 6
local SHOW_SECONDS = 3

-- One notice at a time. The same key refreshes and never duplicates; an expired notice is dropped unseen; nothing is shown,
-- and no show time is used up, while the screen is not exploring. The clock is passed in.
function FieldPolicy.Inbox(): Inbox
	local queue: { Entry } = {}
	local function push(key: string, message: string, expires: number, now: number, sticky: boolean?)
		if key == "" or message == "" or (expires <= now and sticky ~= true) then
			return
		end
		for i = #queue, 1, -1 do
			if queue[i].key == key or (queue[i].expires <= now and queue[i].sticky ~= true) then
				table.remove(queue, i)
			end
		end
		if #queue >= MAX_QUEUED then
			for i, e in ipairs(queue) do
				if e.sticky ~= true then
					table.remove(queue, i)
					break
				end
			end
		end
		table.insert(queue, { key = key, message = message, expires = expires, sticky = sticky == true })
	end
	local function read(state: State, now: number): string?
		for i = #queue, 1, -1 do
			local e = queue[i]
			local shownOut = e.untilTime ~= nil and now >= e.untilTime
			if (e.expires <= now and e.sticky ~= true) or shownOut then
				table.remove(queue, i)
			end
		end
		local first = queue[1]
		if FieldPolicy.Mode(state) ~= "explore" then
			if first then
				first.untilTime = nil -- held: its show time starts again when play returns
			end
			return nil
		end
		if not first then
			return nil
		end
		first.untilTime = first.untilTime or (if first.sticky == true then now + SHOW_SECONDS else math.min(now + SHOW_SECONDS, first.expires))
		return first.message
	end
	return {
		Push = push,
		Read = read,
		Clear = function()
			table.clear(queue)
		end,
		Count = function(): number
			return #queue
		end,
	}
end

-- Neon Nexus ship progress as the player reads it: the first four modules share 60%, City Grid brings it to 75%, the
-- engine to 100%. `done` is how many of `total` modules are installed, in order; other ships are a plain share.
function FieldPolicy.ShipFraction(done: number, total: number, weights: { number }?): number
	if total <= 0 then
		return 0
	end
	local n = math.clamp(math.floor(done), 0, total)
	if weights and #weights == total then
		return if n == 0 then 0 else math.clamp(weights[n], 0, 1)
	end
	return n / total
end

return FieldPolicy
