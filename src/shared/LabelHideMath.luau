--!strict
-- ReplicatedStorage.Shared.LabelHideMath: the pure bookkeeping behind hiding world-space labels (BillboardGuis) while a
-- cinematic runs (client World/LabelGate), headless-tested. Presentation only.
-- A label has a wanted state, the one its owner last asked for (Enabled true or false). What shows is wanted AND no
-- cinematic holds the labels down. Holds are named reasons ("shots", "launch"): a reason held twice is held once, and the
-- labels come back when the last reason is released, once. A label first seen during a hold is recorded at the state it
-- had (so one that was already off stays off), a label forgotten (destroyed) leaves no trace, and a label's owner can
-- keep asking for what it wants during the hold: the answer is still "hidden" and the ask is remembered for the end.

local LabelHideMath = {}

export type State = {
	reasons: { [string]: boolean },
	held: number, -- how many reasons are held now
	wanted: { [any]: boolean }, -- label -> what its owner wants (weak keys)
}

function LabelHideMath.new(): State
	return { reasons = {}, held = 0, wanted = setmetatable({}, { __mode = "k" }) :: any }
end

function LabelHideMath.IsHiding(state: State): boolean
	return state.held > 0
end

-- Holds the labels down for `reason`. True only when this started the hiding (no reason was held before).
function LabelHideMath.Hide(state: State, reason: string): boolean
	if state.reasons[reason] then
		return false
	end
	state.reasons[reason] = true
	state.held += 1
	return state.held == 1
end

-- Releases `reason`. True only when this was the last one held (the caller restores every label then, once).
function LabelHideMath.Show(state: State, reason: string): boolean
	if not state.reasons[reason] then
		return false
	end
	state.reasons[reason] = nil
	state.held -= 1
	return state.held == 0
end

-- Releases every reason at once (an interruption). True when something was held.
function LabelHideMath.Reset(state: State): boolean
	local was = state.held > 0
	state.reasons = {}
	state.held = 0
	return was
end

-- The owner asks for `enabled`. Returns what the label should show now.
function LabelHideMath.Want(state: State, label: any, enabled: boolean): boolean
	state.wanted[label] = enabled
	return enabled and state.held == 0
end

-- A label first met with its current Enabled. Keeps an earlier ask; otherwise records `current`. Returns what to show now.
function LabelHideMath.Track(state: State, label: any, current: boolean): boolean
	if state.wanted[label] == nil then
		state.wanted[label] = current
	end
	return state.wanted[label] and state.held == 0
end

function LabelHideMath.Wanted(state: State, label: any): boolean?
	return state.wanted[label]
end

-- The label is gone (destroyed): nothing about it is kept.
function LabelHideMath.Forget(state: State, label: any)
	state.wanted[label] = nil
end

return LabelHideMath
