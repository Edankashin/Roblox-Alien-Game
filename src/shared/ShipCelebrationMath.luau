--!strict
-- ReplicatedStorage.Shared.ShipCelebrationMath: the pure decisions behind the ship-completion celebration (headless-tested).
-- ShipId names a ship (one per world); Ledger is the server's session memory (once per player and ship); Phase says
-- which beat of the presentation is on at time t; Queue is the client's coalescer (one presentation at a time, a
-- duplicate never stacks, one waiting slot behind a capture or reveal). No Roblox types.

local ShipCelebrationMath = {}

export type Timeline = { SettleEnd: number, CheerEnd: number, HeadlineEnd: number, TotalSeconds: number }
export type Phase = "settle" | "cheer" | "headline" | "next" | "done"

function ShipCelebrationMath.ShipId(worldId: number): string
	return "ship:" .. tostring(worldId)
end

-- The receipt (Decision B76, profile.shipCelebrated): which claimed ship the server accepts a "celebrated" acknowledgement for. Only this
-- place's own ship, and only once it really is complete; anything else (a non-string, another world's id, an unfinished ship) is refused.
function ShipCelebrationMath.AcceptReceipt(placeWorldId: number, claimed: any, shipComplete: boolean): boolean
	return type(claimed) == "string" and claimed == ShipCelebrationMath.ShipId(placeWorldId) and shipComplete
end

-- The ship id to show the one join-time notice for: this place's ship is complete and has no receipt yet. nil when there is nothing to say.
function ShipCelebrationMath.NoticeShip(placeWorldId: number, shipComplete: boolean, celebrated: { [string]: boolean }): string?
	local shipId = ShipCelebrationMath.ShipId(placeWorldId)
	if shipComplete and celebrated[shipId] ~= true then
		return shipId
	end
	return nil
end

export type Ledger = {
	Offer: (userId: number, shipId: string) -> boolean,
	Forget: (userId: number) -> (),
	Reset: (userId: number, shipId: string) -> (),
}

-- Offer answers true the first time a player/ship pair is seen, false for every repeat. Session memory only.
function ShipCelebrationMath.Ledger(): Ledger
	local seen: { [number]: { [string]: boolean } } = {}
	local ledger: Ledger = {
		Offer = function(userId, shipId)
			local mine = seen[userId]
			if not mine then
				mine = {}
				seen[userId] = mine
			end
			local own = mine :: { [string]: boolean }
			if own[shipId] then
				return false
			end
			own[shipId] = true
			return true
		end,
		Forget = function(userId)
			seen[userId] = nil
		end,
		Reset = function(userId, shipId)
			local mine = seen[userId]
			if mine then
				mine[shipId] = nil
			end
		end,
	}
	return ledger
end

-- The beat on at `t` seconds. Reduced effects have one beat, "headline", until reducedSeconds.
function ShipCelebrationMath.Phase(t: number, timeline: Timeline, reduced: boolean, reducedSeconds: number): Phase
	if reduced then
		return if t < reducedSeconds then "headline" else "done"
	end
	if t < timeline.SettleEnd then
		return "settle"
	elseif t < timeline.CheerEnd then
		return "cheer"
	elseif t < timeline.HeadlineEnd then
		return "headline"
	elseif t < timeline.TotalSeconds then
		return "next"
	end
	return "done"
end

-- One step of the wait behind a capture, a reveal or a panel (Round 16). Returns the time waited and whether to give up for the plain
-- toast. While a panel is open the wait does not run and never ends (the panel is the player's own choice: the celebration plays when it
-- closes, at any length); a capture or reveal gives up after `limit` seconds as before.
function ShipCelebrationMath.WaitStep(waited: number, step: number, limit: number, panelOpen: boolean): (number, boolean)
	if panelOpen then
		return 0, false
	end
	local now = waited + step
	return now, now >= limit
end

-- The playing time after a frame of `dt` seconds: it does not advance while a panel is open (the headline is hidden then), so a panel
-- opened mid-celebration pauses it and the rest plays when the panel closes.
function ShipCelebrationMath.Advance(t: number, dt: number, paused: boolean): number
	if paused then
		return t
	end
	return t + dt
end

export type Queue = {
	Offer: (shipId: string, replay: boolean?) -> boolean, -- true when accepted (waiting or about to play); false for a duplicate. A replay (asked for on purpose) passes the seen-before test, never the one-at-a-time test
	Take: (blocked: boolean) -> string?, -- the ship to start now, if idle, not blocked and one waits
	Finish: () -> (),
	Drop: () -> string?, -- gives up the waiting ship (the toast fallback)
	Playing: () -> string?,
}

function ShipCelebrationMath.Queue(): Queue
	local seen: { [string]: boolean } = {}
	local playing: string? = nil
	local pending: string? = nil
	local queue: Queue = {
		Offer = function(shipId, replay)
			if seen[shipId] and not (replay and playing ~= shipId) then
				return false
			end
			if pending ~= nil then
				return false -- one waiting slot: a different ship in the same instant coalesces into it
			end
			seen[shipId] = true
			pending = shipId
			return true
		end,
		Take = function(blocked)
			if playing ~= nil or blocked or pending == nil then
				return nil
			end
			playing = pending
			pending = nil
			return playing
		end,
		Finish = function()
			playing = nil
		end,
		Drop = function()
			local dropped = pending
			pending = nil
			return dropped
		end,
		Playing = function()
			return playing
		end,
	}
	return queue
end

return ShipCelebrationMath
