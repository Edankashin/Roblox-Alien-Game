--!strict
-- Shared.HudStages: the arithmetic of the quiet HUD (docs/vault/05-ui-design/Clean-UI-Pass.md, package A). Which HUD elements a new
-- player has earned (the staged reveal: data/Tutorial HudStages), which of the three event sources owns the one event chip, the
-- chip's one line, how tall a plate is on a short screen, the top-right stack, and how big the objective line must be to hold a
-- hint whole at the 14 px floor. Pure numbers and strings, no Roblox types: tests/HudStages.spec.luau runs it headless, including
-- iPhone SE (667 by 375) and an iPad. UI/Hud, UI/TutorialHint and UI/Compass place the results with Scale only.

local HudData = require(script.Parent.data.Hud)
local CompassData = require(script.Parent.data.Compass)
local Notify = require(script.Parent.data.Notify)
local Tutorial = require(script.Parent.data.Tutorial)
local RewardIcon = require(script.Parent.RewardIcon)

local HudStages = {}

-- ---------------------------------------------------------------------------
-- The staged reveal
-- ---------------------------------------------------------------------------

-- Whether `element` shows for a player at tutorial step `stepIndex` (the server's tutorialStep: 1 for a fresh profile, past the last
-- step once the tutorial is over; `done` says so). `stages` maps an element to the id of the step it waits for ("T0": no wait), and
-- `ids` lists the steps' ids in order: an element shows once its step is complete, i.e. when the player is past it. An element with no
-- stage, or one whose step id is unknown, always shows: a typo in the data never hides the HUD.
function HudStages.ShownWith(stages: { [string]: string }, ids: { string }, element: string, stepIndex: number, done: boolean): boolean
	if done then
		return true
	end
	local waitsFor = stages[element]
	if waitsFor == nil or waitsFor == "T0" then
		return true
	end
	for index, id in ipairs(ids) do
		if id == waitsFor then
			return stepIndex > index
		end
	end
	return true
end

local stepIds: { string } = {}
for _, step in ipairs(Tutorial.Steps) do
	table.insert(stepIds, step.id)
end

-- Whether tutorial step `stepIndex` is one of the loud ones (data/Tutorial Script.LoudUntilStep: the steps up to and including it;
-- a finished tutorial, an unknown id or an empty id is never loud). UI/TutorialHint and World/Waypoint ask this.
function HudStages.LoudWith(ids: { string }, loudUntil: string, stepIndex: number, done: boolean): boolean
	if done or loudUntil == "" then
		return false
	end
	for index, id in ipairs(ids) do
		if id == loudUntil then
			return stepIndex >= 1 and stepIndex <= index
		end
	end
	return false
end

function HudStages.Loud(stepIndex: number, done: boolean): boolean
	return HudStages.LoudWith(stepIds, Tutorial.Script.LoudUntilStep, stepIndex, done)
end

-- ShownWith on the game's data (data/Tutorial HudStages and Steps).
function HudStages.Shown(element: string, stepIndex: number, done: boolean): boolean
	-- ---------------------------------------------------------------------------
-- The goal card (UI richness pass, package A): the objective plate is its own bar, with the reward beside the counter
-- ---------------------------------------------------------------------------

-- The share of a bar that is full: `have` of `need`, 0 to 1. nil when there is nothing to count (an uncounted step: a trough with no
-- fill, no fake progress).
function HudStages.Fraction(have: number, need: number): number?
	if need <= 0 then
		return nil
	end
	return math.clamp(have / need, 0, 1)
end

export type Counted = { id: string, count: number }

-- A Field Notes step's progress as the sums the bar and the counter chip show: each objective counts at most its own `count` (a
-- surplus on one never makes up for another), `progress` is the profile's count by objective id. Answers (have, need).
function HudStages.NotesProgress(objectives: { Counted }, progress: { [string]: number }): (number, number)
	local have, need = 0, 0
	for _, objective in ipairs(objectives) do
		have += math.min(progress[objective.id] or 0, objective.count)
		need += objective.count
	end
	return have, need
end

export type RewardChip = { key: string, amount: number }

-- The reward the chip shows for a step: the first with a pixel icon (Shared/RewardIcon: scrap, a lure or power-up, an egg, a spin) and
-- an amount, as "+amount" beside it. A step that pays only gear, an item or an alien shows no chip (nothing is invented; the Quests
-- card names the reward). nil when there is none.
function HudStages.GoalReward(rewards: { RewardIcon.Reward }): RewardChip?
	for _, reward in ipairs(rewards) do
		local key = RewardIcon.Key(reward)
		local amount = reward.amount or 0
		if key and amount > 0 then
			return { key = key, amount = amount }
		end
	end
	return nil
end

export type GoalShares = {
	text: number, -- the hint's share of the plate's width
	counter: number, -- the "1/3" chip's (0 when there is none)
	reward: number, -- the reward chip's (0 when there is none)
}

-- How the objective plate's width is shared: the text, then the counter and reward chips from the right edge. With a reward the text
-- narrows to TextShareReward and the counter to CounterShare; without one a counted step keeps TextShareCounter and the wider counter.
function HudStages.GoalShares(counted: boolean, rewarded: boolean): GoalShares
	local goal = HudData.Goal
	if rewarded then
		return { text = goal.TextShareReward, counter = if counted then goal.CounterShare else 0, reward = goal.RewardShare }
	elseif counted then
		return { text = goal.TextShareCounter, counter = goal.CounterWide, reward = 0 }
	end
	return { text = goal.TextShare, counter = 0, reward = 0 }
end

return HudStages.ShownWith(Tutorial.HudStages, stepIds, element, stepIndex, done)
end

-- Whether a tutorial step index is past the last step.
function HudStages.IsDone(stepIndex: number): boolean
	return stepIndex > #Tutorial.Steps
end

-- ---------------------------------------------------------------------------
-- The event chip
-- ---------------------------------------------------------------------------

export type EventSlot = "banner" | "countdown" | "luck"

-- Which of the sources the one chip shows, highest first: a Rush or a Shower that is running now (the "banner" the bootstrap feeds
-- Hud.SetEventBanner with `bannerLive` true), a countdown to a Rush or a shower (the player can join in seconds), then the banner of a
-- standing state (server luck, the seasonal or the weekly event: it lasts minutes to days, so an imminent Rush outranks it, the Mac's
-- job 65 finding), then luck that is not x1.0. Nothing when none holds: the chip is gone, not dimmed. The countdown is only ever fed
-- inside its warning window, so it never hides a state for long.
function HudStages.EventSlot(hasBanner: boolean, bannerLive: boolean, hasCountdown: boolean, luckShown: boolean): EventSlot?
	if hasBanner and bannerLive then
		return "banner"
	elseif hasCountdown then
		return "countdown"
	elseif hasBanner then
		return "banner"
	elseif luckShown then
		return "luck"
	end
	return nil
end

local MIDDLE_DOT = "\u{B7}"

-- The chip's one line from the banner's two: the name (without a closing "!") and the time left, e.g. "Meteor Shower" and
-- "4m 12s left" make "4m 12s". `leftSuffix` is the translated " left" the subtitle ends with, `format` the line's "%s %s". A subtitle
-- with a middle dot ("Zapfinch · 3d 4h left") keeps what is after the last dot. No subtitle: the name alone.
function HudStages.EventLine(name: string, subtitle: string?, leftSuffix: string, format: string): string
	local title = name
	if string.sub(title, -1) == "!" then
		title = string.sub(title, 1, -2)
	end
	if subtitle == nil or subtitle == "" then
		return title
	end
	local time = subtitle
	local from = 1
	while true do
		local found, last = string.find(time, MIDDLE_DOT, from, true)
		if not found or not last then
			break
		end
		from = last + 1
	end
	time = string.sub(time, from)
	if leftSuffix ~= "" and string.sub(time, -#leftSuffix) == leftSuffix then
		time = string.sub(time, 1, -#leftSuffix - 1)
	end
	time = (string.gsub(time, "^%s+", ""))
	time = (string.gsub(time, "%s+$", ""))
	if time == "" then
		return title
	end
	return string.format(format, title, time)
end

-- ---------------------------------------------------------------------------
-- Layout
-- ---------------------------------------------------------------------------

-- A fraction of the screen's size, but never fewer than `minPx` pixels on a screen `screenPx` tall (or wide).
function HudStages.AtLeast(frac: number, minPx: number, screenPx: number): number
	if screenPx <= 0 then
		return frac
	end
	return math.max(frac, minPx / screenPx)
end

-- The tops of a stack of plates: the first at `top`, each next `gap` under the one before, a plate not shown taking no room. `heights`
-- and `shown` are in the stack's order; the answer has one top per plate (a hidden plate's is where it would stand).
function HudStages.Stack(top: number, gap: number, heights: { number }, shown: { boolean }): { number }
	local tops: { number } = {}
	local at = top
	for index, height in ipairs(heights) do
		tops[index] = at
		if shown[index] then
			at += height + gap
		end
	end
	return tops
end

export type GoalSlots = {
	top: number, -- the ship bar's top: data/Hud Goal.Top, or lower where the compass line above needs its px floor
	shipWidth: number, -- of the screen's width
	shipHeight: number, -- of the screen's height
	lineTop: number, -- the objective line's top, under the bar
}

-- The goal plate's slots on a `screenW` by `screenH` screen: the ship bar's width and height (taller on a short screen, so its
-- 14 px line holds; never narrower than `minAspect` times its height, so "Ship 100%" fits) and where the objective line starts.
function HudStages.GoalSlots(screenW: number, screenH: number, minAspect: number): GoalSlots
	local goal = HudData.Goal
	local height = HudStages.AtLeast(goal.ShipHeight, goal.MinHeightPx, screenH)
	local width = goal.Width
	if screenW > 0 and screenH > 0 then
		width = math.max(width, height * screenH * minAspect / screenW)
	end
	-- The bar starts at the data's top unless the compass line above it needs more room for its px floor (a short screen).
	local compassLine = HudStages.AtLeast(CompassData.LineHeight, CompassData.LineMinPx, screenH)
	local top = math.max(goal.Top, CompassData.StripTop + CompassData.StripHeight + compassLine + goal.CompassGap)
	return { top = top, shipWidth = width, shipHeight = height, lineTop = top + height + goal.LineGap }
end

-- The banner's top slot under the goal plate: data/Notify BannerTop, never above BannerTopMinPx, and lower by as much as the
-- goal plate itself starts lower on a short screen (GoalSlots' top against data/Hud Goal.Top), so the two keep their distance.
function HudStages.BannerTop(screenH: number): number
	local top = HudStages.AtLeast(Notify.BannerTop, Notify.BannerTopMinPx, screenH)
	if screenH <= 0 then
		return top
	end
	return top + (HudStages.GoalSlots(0, screenH, 0).top - HudData.Goal.Top)
end

export type Objective = {
	width: number, -- of the screen's width
	height: number, -- of the screen's height
	lines: number,
}

-- How big the objective line is for a hint of `chars` letters (with `counter`, the "1/3" chip that takes room from the text) so the
-- text holds whole at `floorPx` (the 14 px floor): the smallest number of lines that fits the bar's width, else the fewest that fit by
-- widening the plate up to its maximum, else the most lines allowed at the maximum width. The height is the lines' own, never under the
-- bar's. An estimate (a letter is CharEm ems wide, WrapSlack for the words that wrap early); the Studio check judges the rest.
-- `reward` (a Field Notes step with its reward chip) narrows the text to TextShareReward.
-- The top-left stack (data/Hud Left): where the Scrap pill, its rate line and the left button column start, in screen Scale. The
-- pill keeps the data's Top unless Roblox's top inset (`insetPx`, GuiService:GetGuiInset's Y; the HUD's ScreenGui ignores it)
-- reaches lower: then it starts InsetGap under the inset, so it never sits inside Roblox's own menu and chat buttons (playtest 1,
-- 2026-11-05). The rate line and the column follow it down. A zero or unknown screen keeps the data's numbers.
export type LeftColumn = { pillTop: number, rateTop: number, columnTop: number }

function HudStages.LeftColumn(insetPx: number, screenH: number): LeftColumn
	local left = HudData.Left
	local pillTop = left.Top
	if screenH > 0 and insetPx > 0 then
		pillTop = math.max(pillTop, insetPx / screenH + left.InsetGap)
	end
	local rateTop = pillTop + left.PillHeight + left.RateGap
	return { pillTop = pillTop, rateTop = rateTop, columnTop = rateTop + left.RateHeight + left.ColumnGap }
end

-- `loud` (HudStages.Loud): the card takes data/Hud Goal.Loud's width, line height and text floor instead (the caller passes the
-- loud floor as floorPx too, so the lines are counted at the size the words are drawn).
function HudStages.Objective(chars: number, counter: boolean, screenW: number, screenH: number, floorPx: number, reward: boolean?, loud: boolean?): Objective
	local goal = HudData.Goal
	local box = if loud then goal.Loud else goal
	local lineH = HudStages.AtLeast(box.LineHeight, box.MinHeightPx, screenH)
	if screenW <= 0 or screenH <= 0 then
		return { width = box.Width, height = lineH, lines = 1 }
	end
	local share = if reward then goal.TextShareReward elseif counter then goal.TextShareCounter else goal.TextShare
	local baseW = box.Width * screenW
	local maxW = box.MaxWidth * screenW
	local textPx = math.max(0, chars) * floorPx * goal.CharEm * goal.WrapSlack
	local function need(lines: number): number
		return textPx / lines / share
	end
	local lines = goal.MaxLines
	local widthPx = maxW
	local fitted = false
	for count = 1, goal.MaxLines do
		if need(count) <= baseW then
			lines, widthPx, fitted = count, baseW, true
			break
		end
	end
	if not fitted then
		for count = 1, goal.MaxLines do
			if need(count) <= maxW then
				lines, widthPx, fitted = count, need(count), true
				break
			end
		end
	end
	local heightPx = lines * floorPx * goal.LineEm + goal.PadPx
	return {
		width = widthPx / screenW,
		height = math.max(lineH, heightPx / screenH),
		lines = lines,
	}
end

return HudStages
