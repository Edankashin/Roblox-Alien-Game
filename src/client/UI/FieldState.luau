--!strict
-- StarterPlayerScripts.Client.UI.FieldState: the one place the client keeps what the Field HUD trial (data/Flags.FieldHud,
-- Round 14) needs to agree on: what the screen is doing (shared/FieldPolicy.State), which screen rectangles are taken by
-- controls, and the one-notice inbox. The HUD, the world labels and the banners all read it; none of them reads another.
-- It owns no instance and connects nothing. With the flag off nobody requires it.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local FieldPolicy = require(Shared:WaitForChild("FieldPolicy"))

local FieldState = {}

local state: FieldPolicy.State = {}
local listeners: { (FieldPolicy.State) -> () } = {}
local providers: { [string]: (() -> { FieldPolicy.Rect })? } = {}
local cached: { FieldPolicy.Rect }? = nil
local inbox = FieldPolicy.Inbox()

-- Sets one field of the state (travel, cinematic, reveal, catching, panel) and tells the listeners when it changed.
function FieldState.Set(key: "travel" | "cinematic" | "reveal" | "catching" | "panel", on: boolean)
	local value: boolean? = if on then true else nil
	if (state :: any)[key] == value then
		return
	end
	(state :: any)[key] = value
	for _, listener in ipairs(listeners) do
		task.spawn(listener, state)
	end
end

function FieldState.Get(): FieldPolicy.State
	return state
end

function FieldState.Mode(): FieldPolicy.Mode
	return FieldPolicy.Mode(state)
end

-- Calls `listener(state)` after every change. Returns the disconnect.
function FieldState.OnChanged(listener: (FieldPolicy.State) -> ()): () -> ()
	table.insert(listeners, listener)
	return function()
		local at = table.find(listeners, listener)
		if at then
			table.remove(listeners, at)
		end
	end
end

-- A named source of reserved rectangles in screen pixels, inset included (the HUD blocks, the jump button, the stick, the
-- tutorial arrow). nil removes it. The list is rebuilt on the next Reserved() after Invalidate().
function FieldState.SetReserved(name: string, provider: (() -> { FieldPolicy.Rect })?)
	providers[name] = provider
	cached = nil
end

-- Call when a layout or a visibility changed. Cheap; the next Reserved() rebuilds the list once.
function FieldState.Invalidate()
	cached = nil
end

function FieldState.Reserved(): { FieldPolicy.Rect }
	local list = cached
	if list then
		return list
	end
	local built: { FieldPolicy.Rect } = {}
	for _, provider in pairs(providers) do
		local ok, rects = pcall(provider :: () -> { FieldPolicy.Rect })
		if ok and rects then
			for _, rect in ipairs(rects) do
				table.insert(built, rect)
			end
		end
	end
	cached = built
	return built
end

-- May a world label draw at `rect` now?
function FieldState.LabelAllowed(rect: FieldPolicy.Rect?, isTarget: boolean?): boolean
	return FieldPolicy.LabelAllowed(state, rect, FieldState.Reserved(), isTarget)
end

-- Round 18: during the first play sequence (spawn until the first crew assignment completes) notices wait here instead of the inbox, with their
-- offer clock stopped, and enter the inbox when the quiet ends (UI/TutorialHint ends it). Nothing is dropped.
local quiet = false
local waiting: { { id: string, text: string, remaining: number } } = {}

function FieldState.SetQuiet(on: boolean)
	if quiet == on then
		return
	end
	quiet = on
	if not on then
		local now = os.clock()
		for _, held in ipairs(waiting) do
			inbox.Push(held.id, held.text, now + held.remaining, now)
		end
		table.clear(waiting)
	end
end

-- A notice for the inbox: a stable id per event, the text already localised, and how long the offer still stands.
function FieldState.Notify(id: string, text: string, remainingSeconds: number)
	if quiet then
		for _, held in ipairs(waiting) do
			if held.id == id then
				held.text, held.remaining = text, remainingSeconds
				return
			end
		end
		table.insert(waiting, { id = id, text = text, remaining = remainingSeconds })
		return
	end
	local now = os.clock()
	inbox.Push(id, text, now + remainingSeconds, now)
end

-- The notice to show now, or nil (held while not exploring).
function FieldState.ReadNotice(): string?
	return inbox.Read(state, os.clock())
end

-- Drops every waiting notice (respawn, a skipped launch, a failed travel).
function FieldState.ClearNotices()
	table.clear(waiting)
	inbox.Clear()
end

return FieldState
