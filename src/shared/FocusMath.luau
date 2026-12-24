--!strict
-- Shared.FocusMath: the controller focus rules for modal panels (Round 16, UI/Screens). Which control a panel selects first when it
-- opens with a gamepad, and the stack that remembers the selection a panel replaced so closing it gives that selection back. Pure
-- tables; tests/FocusMath.spec.luau runs it. Screens does the Roblox calls (GuiService.SelectedObject) and decides nothing here.

local Panels = require(script.Parent.data.Panels)

export type Candidate = { name: string, x: number, y: number } -- a visible, selectable button (Face buttons are named for their container)
export type Entry<T> = { screen: string, saved: T? }
export type Stack<T> = { Entry<T> }

local FocusMath = {}

-- The control to select first: the first (reading order: rows `RowPx` apart count as one line, then left to right) whose name is in
-- `prefer`, in the order of the prefer list's first match; else the one named `fallback`; else the first of all. Nil when empty.
function FocusMath.Pick(candidates: { Candidate }, prefer: { string }, fallback: string, rowPx: number?): number?
	local band = math.max(1, rowPx or Panels.Focus.RowPx)
	local order: { number } = {}
	for index = 1, #candidates do
		order[index] = index
	end
	table.sort(order, function(a: number, b: number): boolean
		local ca, cb = candidates[a], candidates[b]
		local ya, yb = math.floor(ca.y / band), math.floor(cb.y / band)
		if ya ~= yb then
			return ya < yb
		end
		if ca.x ~= cb.x then
			return ca.x < cb.x
		end
		return a < b
	end)
	local wanted: { [string]: boolean } = {}
	for _, name in ipairs(prefer) do
		wanted[name] = true
	end
	for _, index in ipairs(order) do
		if wanted[candidates[index].name] then
			return index
		end
	end
	for _, index in ipairs(order) do
		if candidates[index].name == fallback then
			return index
		end
	end
	return order[1]
end

-- Pushes what was selected before `screen` opened (nil: nothing was).
function FocusMath.Push<T>(stack: Stack<T>, screen: string, saved: T?)
	table.insert(stack, { screen = screen, saved = saved })
end

-- Takes `screen`'s entry off the stack and answers (found, what it saved). An unknown screen leaves the stack alone.
function FocusMath.Pop<T>(stack: Stack<T>, screen: string): (boolean, T?)
	for index = #stack, 1, -1 do
		if stack[index].screen == screen then
			local entry = table.remove(stack, index) :: Entry<T>
			return true, entry.saved
		end
	end
	return false, nil
end

-- What changed between two polls of which screens are open: the closed ones first, then the opened ones (so a panel that replaces
-- another gives the old selection back before it saves it). Names in `order` order for a stable answer.
export type Change = { name: string, opened: boolean }
function FocusMath.Changes(before: { [string]: boolean }, now: { [string]: boolean }, order: { string }): { Change }
	local out: { Change } = {}
	for _, name in ipairs(order) do
		if before[name] == true and now[name] ~= true then
			table.insert(out, { name = name, opened = false })
		end
	end
	for _, name in ipairs(order) do
		if now[name] == true and before[name] ~= true then
			table.insert(out, { name = name, opened = true })
		end
	end
	return out
end

return FocusMath
