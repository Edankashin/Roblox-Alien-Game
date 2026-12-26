--!strict
-- Shared.FieldGuide: pure presentation helpers for the Round 19A objective plate, adapted from the supplied reference package
-- (reference/round19A/Verdant19A/FieldGuide.luau). It maps CONFIRMED state to a card (title, line, target) and never grants a reward, writes a
-- profile or advances a quest: the tutorial's real steps (data/Tutorial) stay the one source of truth, data/MissionBriefing Stages names which
-- step shows which stage. Words come from strings/en (the caller passes the table), so nothing here is a literal.
-- Objective(state, strings): nil while a modal, a cinematic or a catch is up, and for any stage that has no card (the caller then shows the
-- existing tracker). Nearest(candidates): the reachable one with the lowest cached path cost. IconRect(w, h): the one square icon slot.
local FieldGuide = {}

export type State = {
	stage: string?,
	owned: number?,
	required: number?,
	modal: boolean?,
	cinematic: boolean?,
	inCatch: boolean?,
}
export type Card = { title: string, line: string, target: string }
export type Candidate = { active: boolean?, reachable: boolean?, validSurface: boolean?, pathCost: number? }
export type IconRect = { x: number, y: number, size: number, textX: number, textWidth: number }

function FieldGuide.Objective(s: State, text: { [string]: any }): Card?
	if s.modal == true or s.cinematic == true or s.inCatch == true then
		return nil
	end
	local stage = s.stage
	if stage == "approach" then
		return { title = text.FG_APPROACH_TITLE, line = text.FG_APPROACH_LINE, target = "tutorialAlien" }
	elseif stage == "assign" then
		return { title = text.FG_ASSIGN_TITLE, line = text.FG_ASSIGN_LINE, target = "station" }
	elseif stage == "plates" then
		local need, owned = s.required, s.owned
		if need == nil or need <= 0 or owned == nil then
			return nil
		end
		local left = math.max(0, need - owned)
		if left == 0 then
			return { title = text.FG_PLATES_TITLE, line = text.FG_PLATES_FIT, target = "ship" }
		end
		local line = if left == 1 then text.FG_PLATES_FIND_ONE else (text.FG_PLATES_FIND_MANY :: string):format(left)
		return { title = text.FG_PLATES_TITLE, line = line, target = "plate" }
	end
	return nil
end

-- Candidates are already filtered to the right species or material and an unlocked area. Unknown reachability is rejected; cost is the
-- cached traversal distance, not the straight-line range.
function FieldGuide.Nearest(candidates: { Candidate }): Candidate?
	local best: Candidate? = nil
	local cost = math.huge
	for _, c in ipairs(candidates) do
		local pathCost = c.pathCost
		if c.active == true and c.reachable == true and c.validSurface == true and pathCost ~= nil and pathCost >= 0 and pathCost < cost then
			best, cost = c, pathCost
		end
	end
	return best
end

-- The icon slot inside a panel `w` by `h` (design px from the panel's top-left): ONE square, centred vertically with at least 8 px above and
-- below, aspect kept (a square holds the picture's aspect through ScaleType Fit), at most `maxSize` (default 48) px. `minW` (default 220) and
-- `minH` (default 48) are the panel sizes under which there is no slot; the plate passes its own because its width follows its words.
function FieldGuide.IconRect(w: number, h: number, maxSize: number?, minW: number?, minH: number?): IconRect?
	if w < (minW or 220) or h < (minH or 48) then
		return nil
	end
	local size = math.min(h - 16, maxSize or 48)
	return { x = 10, y = math.floor((h - size) / 2), size = size, textX = 20 + size, textWidth = w - size - 32 }
end

return FieldGuide
