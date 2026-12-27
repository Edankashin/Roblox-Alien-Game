--!strict
-- Shared.ShipPartView: Round 19C. One Ship-panel part record -> the view model of its card, as a pure function, so every state has its
-- own explicit words and controls and tests/ShipPartView.spec.luau can walk them all headless. UI/ShipScreen reads it under
-- Builder.console19C(); it never decides an outcome (the server pays, starts, queues and cancels).
-- States the server produces: locked (the part above is not done), unpaid, waitingParts (Scrap paid, parts missing), ready (both
-- gates paid, the clock about to start), assembling, queued (ordered ahead, both gates paid), installed. Cancelling is an ACTION,
-- not a stored state: the server refunds at once and the part is unpaid again, so "cancelled" is a short-lived note the client
-- holds (cancelledRefund) to say what came back. "Completed" for the whole ship is the strip's Launch line, not a part state.
local ShipPartView = {}

export type Input = {
	locked: boolean, -- waiting on the part above and not orderable ahead
	done: boolean,
	building: boolean, -- the assembly clock runs
	queued: boolean, -- ordered ahead with both gates paid
	scrapCost: number,
	scrapPaid: number,
	keyCount: number,
	keyPaid: number,
	keysHeld: number, -- parts of this kind the player carries
	secondsLeft: number?,
	cancelledRefund: string?, -- the refund text of an order cancelled a moment ago
}

export type View = {
	state: string, -- "locked" | "unpaid" | "waitingParts" | "ready" | "assembling" | "queued" | "installed" | "cancelled"
	statusKey: string, -- a strings/en key
	statusArg: string?, -- its one %s or %d argument, already formatted by the screen's number formatter, or the refund text
	showPay: boolean,
	showPaid: boolean, -- the Paid chip stands in the Pay slot
	showAdd: boolean,
	showCancel: boolean, -- a queued order can be taken back before it starts
	showBar: boolean,
	partsMissing: number,
}

-- `format` turns a whole number into the screen's text (Builder.formatNumber); passed in so this stays free of the UI.
function ShipPartView.Of(input: Input, format: (number) -> string, formatTime: (number) -> string): View
	local missing = math.max(0, input.keyCount - input.keyPaid)
	local scrapDone = input.scrapPaid >= input.scrapCost
	local view: View = {
		state = "unpaid",
		statusKey = "SHIP_V_UNPAID",
		statusArg = format(math.max(0, input.scrapCost - input.scrapPaid)),
		showPay = not scrapDone,
		showPaid = scrapDone,
		showAdd = missing > 0 and not input.building,
		showCancel = false,
		showBar = true,
		partsMissing = missing,
	}
	if input.done then
		view.state, view.statusKey, view.statusArg = "installed", "SHIP_STATE_INSTALLED", nil
		view.showPay, view.showPaid, view.showAdd = false, false, false
		return view
	end
	if input.cancelledRefund ~= nil and not input.building and not input.queued then
		view.state, view.statusKey, view.statusArg = "cancelled", "SHIP_V_CANCELLED", input.cancelledRefund
		return view
	end
	if input.locked then
		view.state, view.statusKey, view.statusArg = "locked", "SHIP_STATE_LOCKED", nil
		view.showPay, view.showPaid, view.showAdd, view.showBar = false, false, false, false
		return view
	end
	if input.building then
		view.state, view.statusKey = "assembling", "SHIP_ASSEMBLING"
		view.statusArg = formatTime(input.secondsLeft or 0)
		view.showPay, view.showPaid, view.showAdd = false, false, false
		return view
	end
	if input.queued then
		view.state, view.statusKey, view.statusArg = "queued", "SHIP_STATE_QUEUED", nil
		view.showCancel = true
		view.showAdd = false
		return view
	end
	if scrapDone and missing == 0 then
		view.state, view.statusKey, view.statusArg = "ready", "SHIP_STATE_READY", nil
		return view
	end
	if scrapDone then
		view.state, view.statusKey, view.statusArg = "waitingParts", "SHIP_V_PARTS", tostring(missing)
		return view
	end
	return view
end

return ShipPartView
