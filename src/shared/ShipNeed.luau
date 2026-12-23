--!strict
-- ReplicatedStorage.Shared.ShipNeed: the pure "what does the ship need next" answer for the Field HUD objective card (Round 15, behind
-- data/Flags.FieldHud). Display and guidance only; the server still decides every payment. No instances; headless-tested
-- (tests/ShipNeed.spec.luau).
local ShipNeed = {}

export type Def = { scrap: number, keyCount: number }
export type State = { scrapPaid: number, keyPaid: number, started: boolean? }
export type Need = {
	kind: string, -- "complete" | "assembling" | "both" | "find" | "scrap" | "ready"
	missingParts: number,
	missingScrap: number,
}

-- `def` is the next unfinished module (nil: the ship is complete), `state` its progress record (nil: nothing paid), `owned` the key
-- material in the bag, `wallet` the Scrap in hand. Scrap and parts already paid into the module count off its cost.
function ShipNeed.Compute(def: Def?, state: State?, owned: number, wallet: number): Need
	if def == nil then
		return { kind = "complete", missingParts = 0, missingScrap = 0 }
	end
	local paidScrap = if state then state.scrapPaid else 0
	local paidParts = if state then state.keyPaid else 0
	local needScrap = math.max(0, def.scrap - paidScrap)
	local needParts = math.max(0, def.keyCount - paidParts)
	if state ~= nil and state.started == true then
		return { kind = "assembling", missingParts = 0, missingScrap = 0 }
	end
	local missingParts = math.max(0, needParts - math.max(owned, 0))
	local missingScrap = math.max(0, needScrap - math.max(wallet, 0))
	local kind = "ready"
	if missingParts > 0 and missingScrap > 0 then
		kind = "both"
	elseif missingParts > 0 then
		kind = "find"
	elseif missingScrap > 0 then
		kind = "scrap"
	end
	return { kind = kind, missingParts = missingParts, missingScrap = missingScrap }
end

return ShipNeed
