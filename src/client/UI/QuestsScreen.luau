--!strict
-- StarterPlayerScripts.Client.UI.QuestsScreen: the Field Notes panel, a quest board for the current
-- world's chain (Quests.FieldNotes[world]). The chain is one list in order: finished steps as compact
-- rows marked Claimed, the current step as a big card (title, legend, the objectives with their counts,
-- the rewards and a Claim button that turns green when every objective is met), and the later steps as
-- compact dimmed rows. Past the last step the whole chain is compact under a done line. Everything
-- shown is read from the profile mirror in State and the shared data tables; the Claim tap asks the
-- server (QuestClaim), which advances the step and pushes QuestsChanged. Nothing here decides an
-- outcome: a grey Claim button only clicks.
--
-- Two header tabs switch the body: Field Notes (the board above) and Daily & Weekly, a scrolling list
-- of the three daily and three weekly quests dealt to the player. Each row shows its objective, a
-- progress bar, the reward and a Claim button (dailies also a Reroll button). The sets come from the
-- profile mirror (State, filled by GetDailyQuests when the tab opens and by DailyQuestsChanged pushes);
-- the reset countdowns tick once a minute while the tab is showing. Claim and Reroll ask the server
-- (ClaimDailyQuest, RerollDailyQuest, one request in flight) and the toast says what it answered.
--
-- A third tab, Event, exists only while a seasonal event runs (State.GetSeason, data/Seasons): a title, a hint
-- that every row is free, then one card per quest of the season's track in the Daily & Weekly card's look. The
-- counts and claims come from the mirror State keeps (SeasonProgressChanged, GetSeasonProgress); a Claim asks the
-- server (ClaimSeasonQuest, one request in flight) and a row that paid an alien opens the Reveal through the
-- bootstrap's hook (QuestsScreen.OnGrant), as a gift egg does. The tab goes, and the view falls back to Field Notes,
-- when the season ends.
--
-- Above every tab sits the "What's on" card: a navy band of four lines in two columns, one per timed thing, each with
-- its countdown: the Meteor Shower, the Catch Rush, the Peddler (here now or landing next) and, in the fourth place,
-- the running season's end or else the weekly drop's reset. Every instant is the server's (the ShowerChanged,
-- CatchRushChanged and PeddlerChanged states State mirrors, the season and the week from the shared clock maths);
-- the card only subtracts and formats them (Shared/Countdown). A thing happening now (a shower or a round
-- running, the Peddler's ship down) is Featured gold with the time left as m:ss; a thing to come reads white with
-- the short form. The card redraws once a second while the screen is open and not at all while it is closed.
-- The clean pass (docs/vault/05-ui-design/Clean-UI-Pass.md, package C): the card is one line, "2 events on, tap for more", until a
-- tap opens its four lines (QuestsScreen.OpenWhatsOn opens the screen with it already open: the HUD's event chip calls it); the
-- panel opens on the tab with something to claim (Shared/PanelQuiet.QuestTab), Field Notes when none has.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Net = require(Shared:WaitForChild("Net"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local Quests = require(Shared:WaitForChild("data"):WaitForChild("Quests"))
local DailyQuests = require(Shared:WaitForChild("data"):WaitForChild("DailyQuests"))
local Worlds = require(Shared:WaitForChild("data"):WaitForChild("Worlds"))
local Species = require(Shared:WaitForChild("data"):WaitForChild("Species"))
local Seasons = require(Shared:WaitForChild("data"):WaitForChild("Seasons"))
local SeasonMath = require(Shared:WaitForChild("SeasonMath"))
local WeeklyMath = require(Shared:WaitForChild("WeeklyMath"))
local Countdown = require(Shared:WaitForChild("Countdown"))
local PanelQuiet = require(Shared:WaitForChild("PanelQuiet"))
local PanelHeaderMath = require(Shared:WaitForChild("PanelHeaderMath"))
local QuestListMath = require(Shared:WaitForChild("QuestListMath"))
local Panels = require(Shared:WaitForChild("data"):WaitForChild("Panels"))
local Place = require(Shared:WaitForChild("Place"))
local Types = require(Shared:WaitForChild("types"):WaitForChild("Types"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Builder = require(script.Parent.Builder)
local Art = require(script.Parent.Art)
local QuestLead = require(script.Parent.QuestLead)
local Skin = require(Shared:WaitForChild("data"):WaitForChild("ConsoleSkin"))
local Toast = require(script.Parent.Toast)
local State = require(script.Parent.Parent.State)

local QuestsScreen = {}

-- One objective line inside the expanded card: the task on the left, its count on the right.
type ObjectiveLine = { frame: Frame, text: TextLabel, progress: TextLabel }

-- The look is block cells (UI Playbook "Block cells" and "Screens after the HUD", Decisions B44): the panel a cream block plate at
-- the panel cell with the block close button, the tabs fitted block buttons, the What's on band a dark plate in cells; every
-- card (a step, a daily or weekly, an event row) a fitted edged block whose ink carries the state the old stroke did, its badge
-- and buttons flat blocks, its progress bar a flat dark block filled cell-true (Builder.blockBar). Layout, bindings and string
-- keys are as before.
local PANEL_H = Panels.Shell.Height -- the panel's height, of the screen (its rows and the tabs' come from it)
local PANEL_ASPECT = PanelHeaderMath.ShellAspect(1.35, 0.78, PANEL_H) -- the old 1.35 at the old height 0.78, its width held (UI richness pass)
local FLAT_ROWS = 3 -- a flat block (a badge, a card's button, a progress trough): the fewest rows a stepped corner takes

-- One step row. Children are built once and re-laid-out for the compact or expanded shape.
type Row = {
	card: Frame,
	badge: Frame,
	badgeLabel: TextLabel,
	title: TextLabel,
	status: TextLabel,
	legend: TextLabel,
	todo: TextLabel,
	objectives: Frame,
	lines: { ObjectiveLine },
	rewardHeading: TextLabel,
	rewards: TextLabel,
	claim: Frame,
	claimReady: boolean,
}

-- One daily or weekly row. Children are built once; refreshDaily fills them from the profile mirror.
type DailyRow = {
	period: "daily" | "weekly",
	slot: number, -- index into the period's dealt ids
	card: Frame,
	objective: TextLabel,
	reward: TextLabel,
	fill: Frame, -- the progress trough (a block plate); setFill moves its bar and tintFill colours it
	setFill: (number) -> (),
	count: TextLabel,
	claim: Frame,
	reroll: Frame?, -- dailies only
	questId: string, -- the quest this row shows now; "" while hidden
	objectiveText: string, -- for the claimed toast
	claimed: boolean,
	claimReady: boolean,
}

-- One Event row: the shared card plus what its Claim tap needs. Built once per track position, refilled by refreshEvent.
type EventRow = {
	card: Frame,
	objective: TextLabel,
	reward: TextLabel,
	fill: Frame, -- the progress trough, as on a daily row
	setFill: (number) -> (),
	count: TextLabel,
	claim: Frame,
	questId: string, -- the track quest this row shows now; "" while hidden
	rewardsText: string, -- for the claimed toast, read before the call
	claimed: boolean,
	claimReady: boolean,
}

type ViewName = "notes" | "daily" | "event"
-- A header tab: where it sits (x, with the anchor it pairs with) and whether it shows at all (the Event tab only
-- while a season runs); layoutTabs sets the three, applyView raises the active one.
type Tab = { frame: Frame, color: Color3, x: number, visible: boolean }

-- The body from the top (UI richness pass): the header band (Builder.panelHeader, to 0.149), the row of tabs under it, the header
-- line (the What's on card's title), the What's on card, then the list of the current tab. The card is two 15.5 px lines at
-- iPhone SE size (panel 395 x 315): it costs the lists about 34 px, a little over one compact Field Notes row. "Step n of N" went:
-- the band's "Field Notes n / m" pill says it once.
local TAB_TOP = 0.162
local TAB_H = 0.085
local HEADER_TOP = TAB_TOP + TAB_H + 0.012 -- was 0.004: the "What's on" heading touched the tab strip at an iPhone SE (phone pass 2026-12-19)
local HEADER_HEIGHT = 0.048
local ON_TOP = HEADER_TOP + HEADER_HEIGHT + 0.002
local ON_HEIGHT = 0.1
local ON_GAP = 0.006
local LIST_TOP = ON_TOP + ON_HEIGHT + ON_GAP -- below the card
local ROW_COMPACT = 0.09 -- of the list height; the list lost 34 px to the What's on card (rows were 0.1 and gaps 0.012), and the current step's card keeps most of its height
local ROW_GAP = 0.01
local MIN_EXPANDED = 0.45 -- the current step's card never shrinks below this, whatever the chain length
local DONE_HEIGHT = 0.3 -- the done line under a finished chain
local OBJECTIVE_TEXT_WIDTH = 0.78 -- the rest of an objective line is its count
-- The lists scroll on a phone: every row is its fraction of the list window or a pixel floor (Panels.QuestLists), whichever is larger
-- (Shared/QuestListMath). The window is measured from the viewport (the panel is PANEL_H of it), not from AbsoluteSize, which the open
-- tween's UIScale changes.
local FLOORS = Panels.QuestLists
local STEPS_CFG: QuestListMath.StepsCfg = {
	RowCompact = ROW_COMPACT,
	RowGap = ROW_GAP,
	MinExpanded = MIN_EXPANDED,
	MinCompactPx = FLOORS.MinCompactPx,
	MinGapPx = FLOORS.MinGapPx,
	MinExpandedPx = FLOORS.MinExpandedPx,
}

-- The tabs, as fractions of the panel: a row directly under the band, in the screen's colours, the active one raised. Two tabs (the
-- usual look) share the span between the margins; while a season runs the Event tab joins and the three take thirds of it. A third
-- is 0.3133 of the panel: 124 px at iPhone SE size, where the longest label, "Daily & Weekly", is 100.6 px at the minimum text size
-- (Fredoka metrics), so it still fits on one line. Each tab has the 44 px hit area.
local TAB_SPAN_LEFT = 0.02
local TAB_SPAN_RIGHT = 0.98
local TAB_GAP = 0.01
local TAB_COUNT_WITH_EVENT = 3
local TAB_W = (TAB_SPAN_RIGHT - TAB_SPAN_LEFT - TAB_GAP) / 2 -- two tabs
local TAB_W3 = (TAB_SPAN_RIGHT - TAB_SPAN_LEFT - (TAB_COUNT_WITH_EVENT - 1) * TAB_GAP) / TAB_COUNT_WITH_EVENT
local TAB_RAISED = 0 -- the active tab sits at TAB_TOP
local TAB_LOWERED = 0.01 -- the others a little lower
local NOTES_COLOR = Theme.Colors.Featured
local DAILY_COLOR = Theme.Colors.Select
local EVENT_COLOR = Theme.Colors.Codex
local TAB_ORDER: { ViewName } = { "notes", "daily", "event" }

-- Event list. Heights are in windows (1 = the scroller's visible height) and become fractions of the canvas by
-- dividing by the page count; the canvas itself is `pages * EV_LIST_SHARE` of the body, because CanvasSize scales
-- against the ScrollingFrame's parent, not against the frame (docs/vault/04-roblox-engine/UI-Rules.md). At iPhone SE
-- size a window is about 207 px: the title, the hint and the first two rows show, the other three are a scroll away.
local EV_LIST_SHARE = 1 - LIST_TOP - Theme.Margin -- the list's height as a share of its parent (the body)
local EV_HEAD_H = 0.12
local EV_HINT_H = 0.1
local EV_ROW_H = 0.32
local EV_GAP = 0.025

-- Daily & Weekly list. Heights are fractions of the window that QuestListMath floors in pixels (DQ_CFG below); layoutDaily turns
-- them into canvas fractions. One section (heading plus its rows) fills exactly one window on a big screen, so the daily set shows
-- first and the weekly set is a scroll away.
local DQ_ROWS = math.max(DailyQuests.DailyCount, DailyQuests.WeeklyCount)
local DQ_HEAD_H = 0.11
local DQ_ROW_H = 0.27
local DQ_GAP = 0.02
local SCROLLBAR_PX = 6
local DQ_CFG: QuestListMath.CardsCfg = {
	HeadH = DQ_HEAD_H,
	HintH = 0,
	RowH = DQ_ROW_H,
	Gap = DQ_GAP,
	MinHeadPx = FLOORS.MinHeadPx,
	MinHintPx = FLOORS.MinHintPx,
	MinCardPx = FLOORS.MinCardPx,
	MinGapPx = FLOORS.MinGapPx,
}
local EV_CFG: QuestListMath.CardsCfg = {
	HeadH = EV_HEAD_H,
	HintH = EV_HINT_H,
	RowH = EV_ROW_H,
	Gap = EV_GAP,
	MinHeadPx = FLOORS.MinHeadPx,
	MinHintPx = FLOORS.MinHintPx,
	MinCardPx = FLOORS.MinCardPx,
	MinGapPx = FLOORS.MinGapPx,
}

-- The card's four places, as fractions of the card: the shower and the Peddler in the left column, the round and the
-- season (or the week) in the right one, which is the wider because its lines run longest ("Alien of the Week in 2d
-- 23h" is 185 px at the 14 px floor, Fredoka metrics; the right column is 194 px at SE size and the left 174).
local ON_PAD = 0.012
local ON_LEFT_W = 0.458
local ON_RIGHT_X = 0.48
local ON_RIGHT_W = 0.512
local ON_PLACES = {
	{ x = ON_PAD, y = 0, w = ON_LEFT_W },
	{ x = ON_RIGHT_X, y = 0, w = ON_RIGHT_W },
	{ x = ON_PAD, y = 0.5, w = ON_LEFT_W },
	{ x = ON_RIGHT_X, y = 0.5, w = ON_RIGHT_W },
}
local MINUTE = 60
local HOUR = 3600
local DAY = 86400

local gui: ScreenGui? = nil
local panel: Frame? = nil
local header: Builder.PanelHeader? = nil -- the band (Builder.panelHeader): refresh feeds its pills
local onLines: { TextLabel } = {} -- the What's on card's four lines, in ON_PLACES order
local onSummary: TextLabel? = nil -- the card's one line while it is closed
local onExpanded = false -- the card shows its four lines (a tap on it flips this; the screen opens with it closed)
local onToken = 0 -- bumped to stop the card's once-a-second loop (close)
local list: ScrollingFrame? = nil -- the Field Notes steps
local doneLabel: TextLabel? = nil
-- Round 19B: the live "next job" row on top of the Field Notes list and the empty-board line (UI/QuestLead).
type LeadUi = { card: Frame, title: TextLabel, detail: TextLabel, reward: TextLabel, track: Frame, current: QuestLead.Lead?, empty: TextLabel }
local leadUi: LeadUi? = nil
local rows: { Row } = {}
local open = false
local function setFaceText(container: Frame, text: string)
	local face = container:FindFirstChild("Face")
	if face and face:IsA("TextButton") then
		face.Text = text
	end
end

local pending = false -- one QuestClaim in flight at a time
local claimReady = false -- every objective of the current step is met (the server still decides)
local claimRewards = "" -- the current step's rewards line, for the claimed toast

local view: ViewName = "notes"
local tabs: { [string]: Tab } = {}
local scroller: ScrollingFrame? = nil -- the Daily & Weekly list
local dailyRows: { DailyRow } = {}
local dailyCountdown: TextLabel? = nil
local weeklyCountdown: TextLabel? = nil
local dailyHeads: { TextLabel } = {} -- the two headings and the two countdowns of the Daily & Weekly list, laid out by layoutDaily
local eventScroller: ScrollingFrame? = nil -- the Event tab's list
local eventTitle: TextLabel? = nil
local eventHint: TextLabel? = nil
local eventRows: { EventRow } = {}
local eventPending = false -- one ClaimSeasonQuest in flight at a time
local onGrant: ((Types.GrantResult) -> ())? = nil -- the bootstrap's hook: a row that paid an alien opens the Reveal
local dailyPending = false -- one ClaimDailyQuest / RerollDailyQuest in flight at a time
local fetching = false -- one GetDailyQuests in flight at a time
local tickToken = 0 -- bumped to stop the countdown loop (tab switch, close)
local staleFetchedFor = 0 -- the reset instants already re-fetched after they passed
local dailyById: { [string]: DailyQuests.Quest } = {}
local weeklyById: { [string]: DailyQuests.Quest } = {}
for _, quest in ipairs(DailyQuests.Daily) do
	dailyById[quest.id] = quest
end
for _, quest in ipairs(DailyQuests.Weekly) do
	weeklyById[quest.id] = quest
end

-- The panel's height in px (unscaled by the open tween) and the lists' window under the What's on card.
local function bodyPx(): number
	local camera = workspace.CurrentCamera
	local height = if camera then camera.ViewportSize.Y else 0
	if height <= 0 then
		height = FLOORS.ReferenceViewportPx
	end
	return height * PANEL_H
end

local function windowPx(): number
	return bodyPx() * (1 - LIST_TOP - Theme.Margin)
end

-- Text --------------------------------------------------------------------

-- The OBJ_<kind> template filled by kind: counts, tier names and condition phrases from the strings table.
local function objectiveText(objective: Quests.Objective): string
	local template = Builder.text("OBJ_" .. objective.kind)
	local kind = objective.kind
	local tier = Builder.text("TIER_" .. (objective.tier or "Common"))
	local phrase = Builder.text("COND_PHRASE_" .. (objective.condition or "Any"))
	if kind == "catchCount" then
		return template:format(objective.count)
	elseif kind == "catchCondition" and objective.count > 1 then
		return Builder.text("OBJ_catchCondition_many"):format(objective.count, phrase)
	elseif kind == "catchCondition" or kind == "soundHorn" then
		return template:format(phrase)
	elseif kind == "catchTier" and objective.count > 1 then
		return Builder.text("OBJ_catchTier_many"):format(objective.count, tier)
	elseif kind == "catchTier" then
		return template:format(tier)
	elseif kind == "catchTierCondition" then
		return template:format(tier, phrase)
	elseif kind == "collect" then
		return template:format(Builder.text("MATERIAL_" .. (objective.material or "")))
	elseif kind == "craft" then
		return template:format(Builder.text("LURE_" .. (objective.lure or "")))
	end
	return template
end

-- The REWARD_<kind> template filled by kind; an encounter and an alien name the species, one free spin reads
-- singular. Takes the three fields, not a row, so every reward table (Field Notes, daily, event) can call it.
local function rewardText(kind: string, rewardId: string?, rewardAmount: number?): string
	local template = Builder.text("REWARD_" .. kind)
	local id = rewardId or ""
	local amount = rewardAmount or 0
	if kind == "gear" then
		return template:format(Builder.text("GEAR_" .. id))
	elseif kind == "lure" then
		return template:format(amount, Builder.text("LURE_" .. id))
	elseif kind == "scrap" then
		return template:format(Builder.formatNumber(amount))
	elseif kind == "spin" then
		return if amount == 1 then Strings.REWARD_spin_ONE else template:format(amount)
	elseif kind == "item" then
		return template:format(Builder.text("ITEM_" .. id))
	elseif kind == "powerUp" then
		return template:format(amount, Builder.text("POWERUP_" .. id))
	elseif kind == "encounter" or kind == "alien" then
		local def = Species.ById[id]
		return template:format(if def then def.name else id)
	end
	return template
end

local function rewardsLine(step: Quests.Step): string
	local parts: { string } = {}
	for _, reward in ipairs(step.rewards) do
		table.insert(parts, rewardText(reward.kind, reward.id, reward.amount))
	end
	return table.concat(parts, ", ")
end

-- The same line for the reward lists of the daily quests and the promo codes (a subset of the kinds above).
local function rewardsList(rewards: { DailyQuests.Reward }): string
	local parts: { string } = {}
	for _, reward in ipairs(rewards) do
		table.insert(parts, rewardText(reward.kind, reward.id, reward.amount))
	end
	return table.concat(parts, ", ")
end

-- The same line for an event track row, whose rewards may also be an alien.
local function seasonRewardsLine(rewards: { Seasons.Reward }): string
	local parts: { string } = {}
	for _, reward in ipairs(rewards) do
		table.insert(parts, rewardText(reward.kind, reward.id, reward.amount))
	end
	return table.concat(parts, ", ")
end

-- The OBJ_<kind> line of an event track row: catchEvent and showerCount take the count, catchOverlay the count and
-- the season's overlay by name, catchCount the count as the Field Notes line does.
local function seasonObjectiveText(objective: Seasons.Objective, season: Seasons.Season): string
	local template = Builder.text("OBJ_" .. objective.kind)
	if objective.kind == "catchOverlay" then
		local overlayName = Builder.text("OVERLAY_" .. (season.overlay or "None"))
		if objective.count == 1 then
			return Strings.OBJ_catchOverlay_ONE:format(overlayName) -- "Catch an alien with ...", not "1 aliens"
		end
		return template:format(objective.count, overlayName)
	end
	return template:format(objective.count)
end

-- The current world's special weather by name ("Rain", "Blizzard"), for the catchSpecial quests.
local function specialWeatherName(): string
	local def = Worlds[State.Get().world.current] or Worlds[1]
	return Builder.text("WEATHER_" .. def.weather.special.id)
end

-- The OBJ_<kind> template filled for a daily or weekly quest. The Field Notes phrases (tier names, condition
-- phrases, lure names) are reused; the count is the progress line's job except where the template takes it.
local function dailyObjectiveText(objective: DailyQuests.Objective): string
	local kind = objective.kind
	local template = Builder.text("OBJ_" .. kind)
	if kind == "catchCondition" then
		local phrase = Builder.text("COND_PHRASE_" .. (objective.condition or "Any"))
		if objective.count > 1 then
			return Builder.text("OBJ_catchCondition_many"):format(objective.count, phrase)
		end
		return template:format(phrase)
	elseif kind == "catchTier" then
		local tier = Builder.text("TIER_" .. (objective.tier or "Common"))
		if objective.count > 1 then
			return Builder.text("OBJ_catchTier_many"):format(objective.count, tier)
		end
		return template:format(tier)
	elseif kind == "craft" then
		return template:format(Builder.text("LURE_" .. (objective.lure or "")))
	elseif kind == "catchSpecial" then
		return template:format(objective.count, specialWeatherName())
	end
	-- catchCount, catchWithFriend, perfectCount, collectAny, dailyClaims: the count is the one blank
	return template:format(objective.count)
end

-- "Nd Nh" from a day up (weekly only), "Nh Nm" from an hour up, "Nm" under it (minutes round up so the
-- last minute reads 1m).
local function timeLeftText(seconds: number, allowDays: boolean): string
	if seconds ~= seconds or seconds == math.huge then
		seconds = 0
	end
	local total = math.max(0, math.floor(seconds))
	if allowDays and total >= DAY then
		return Strings.TIME_DH:format(total // DAY, (total % DAY) // HOUR)
	elseif total >= HOUR then
		return Strings.TIME_HM:format(total // HOUR, (total % HOUR) // MINUTE)
	end
	return Strings.TIME_M:format(math.ceil(total / MINUTE))
end

-- Helpers ----------------------------------------------------------------

-- Recolours a block button in place (its face and lip), keeping its text.
local function recolorButton(container: Frame, color: Color3)
	Builder.recolorBlockButton(container, color)
end

-- A step card's face and its ink (the accent, which the old stroke carried), and its badge in the accent.
local function setCardStyle(row: Row, cardColor: Color3, accent: Color3)
	Builder.setBlockColor(row.card, cardColor)
	Builder.setBlockInk(row.card, accent)
	Builder.setBlockColor(row.badge, accent)
end

-- Server call --------------------------------------------------------------

-- Asks the server to claim the current step. Runs in its own thread: the caller is a tap. A grey
-- button (objectives unmet) only clicks; the server would refuse it anyway.
local function claim()
	if pending or not claimReady then
		return
	end
	local summary = claimRewards
	pending = true
	task.spawn(function()
		local ok, reason = Net.func("QuestClaim"):InvokeServer()
		pending = false
		if ok == true then
			Toast.Show(Strings.TOAST_QUEST_CLAIMED:format(summary), Theme.Colors.Confirm)
			return
		end
		if reason == "NotComplete" then
			-- also the case while the Warden is summoned but not yet caught: the step reads complete, the claim waits
			Toast.Show(Strings.TOAST_QUEST_NOT_COMPLETE, Theme.Colors.Select)
			return
		end
		print(("[%s] QuestClaim refused: %s"):format(Config.WorkingTitle, tostring(reason)))
	end)
end

-- Rows ---------------------------------------------------------------------

local function buildObjectiveLine(parent: Frame, index: number): ObjectiveLine
	local line = Builder.frame({
		parent = parent,
		name = "Objective" .. index,
		size = UDim2.fromScale(1, 1),
		zIndex = 4,
	})
	line.LayoutOrder = index
	local text = Builder.label({
		parent = line,
		name = "Text",
		text = "",
		textSize = Theme.TextSize.Body,
		size = UDim2.fromScale(OBJECTIVE_TEXT_WIDTH, 1),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = 4,
	})
	local progress = Builder.label({
		parent = line,
		name = "Progress",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(OBJECTIVE_TEXT_WIDTH + 0.02, 0),
		size = UDim2.fromScale(1 - OBJECTIVE_TEXT_WIDTH - 0.02, 1),
		xAlign = Enum.TextXAlignment.Right,
		zIndex = 4,
	})
	return { frame = line, text = text, progress = progress }
end

local function ensureLines(row: Row, count: number)
	while #row.lines < count do
		table.insert(row.lines, buildObjectiveLine(row.objectives, #row.lines + 1))
	end
end

-- Round 19B: the plum ink a label takes on the cream card (never white outlined type on cream). `color` is the screen's own colour,
-- kept when the console skin is off.
local function ink(color: Color3, accent: Color3?): Color3
	if not Builder.consoleOn() then
		return color
	end
	return accent or Theme.Console.Plum
end

local function plain(label: TextLabel)
	if Builder.consoleOn() then
		label.TextColor3 = Theme.Console.Plum
		for _, child in ipairs(label:GetChildren()) do
			if child:IsA("UIStroke") then
				child.Enabled = false
			end
		end
	end
end

local function buildRow(parent: GuiObject, index: number): Row
	-- A fitted edged block: compact or expanded (layoutRow), it re-picks its rows when its shape changes.
	local card = Builder.blockPlate({
		parent = parent,
		name = "Step" .. index,
		color = Theme.Colors.White,
		ink = Theme.Rarity.Common,
		cells = false,
		edges = true,
		size = UDim2.fromScale(1, ROW_COMPACT),
		zIndex = 3,
	})
	card.LayoutOrder = index

	local badge = Builder.blockPlate({
		parent = card,
		name = "Badge",
		color = Theme.Rarity.Common,
		aspect = 1,
		rows = FLAT_ROWS,
		cells = false,
		zIndex = Builder.blockTop(card),
	})
	local badgeLabel = Builder.label({
		parent = badge,
		name = "Index",
		text = tostring(index),
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.9, 0.85),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(badge),
	})
	local title = Builder.label({
		parent = card,
		name = "Title",
		text = "",
		textSize = Theme.TextSize.Label,
		xAlign = Enum.TextXAlignment.Left,
		zIndex = Builder.blockTop(card),
	})
	local status = Builder.label({
		parent = card,
		name = "Status",
		text = "",
		textSize = Theme.TextSize.Body,
		xAlign = Enum.TextXAlignment.Right,
		zIndex = Builder.blockTop(card),
	})

	-- Expanded-only children: the legend (navy, no stroke: long text on a light card),
	-- the objectives under a yellow heading, the rewards line and the Claim button.
	local legend = Builder.label({
		parent = card,
		name = "Legend",
		text = "",
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Outline,
		stroke = 0,
		position = UDim2.fromScale(0.09, 0.15),
		size = UDim2.fromScale(0.88, 0.27),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = Builder.blockTop(card),
	})
	legend.TextYAlignment = Enum.TextYAlignment.Top
	legend.TextWrapped = true -- the story wraps to its lines (a one-line scaled label was cut at the edge) and ends in an ellipsis if it still overflows
	legend.TextTruncate = Enum.TextTruncate.AtEnd
	local todo = Builder.label({
		parent = card,
		name = "ToDo",
		text = Strings.QUESTS_OBJECTIVES,
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Heading,
		strokeColor = Theme.Colors.Black,
		position = UDim2.fromScale(0.09, 0.43),
		size = UDim2.fromScale(0.5, 0.085),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = Builder.blockTop(card),
	})
	local objectives = Builder.frame({
		parent = card,
		name = "Objectives",
		position = UDim2.fromScale(0.09, 0.515),
		size = UDim2.fromScale(0.55, 0.24),
		zIndex = Builder.blockTop(card),
	})
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = objectives
	local rewardHeading = Builder.label({
		parent = card,
		name = "RewardHeading",
		text = Strings.QUESTS_REWARDS,
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Heading,
		strokeColor = Theme.Colors.Black,
		position = UDim2.fromScale(0.09, 0.765),
		size = UDim2.fromScale(0.16, 0.18),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = Builder.blockTop(card),
	})
	local rewards = Builder.label({
		parent = card,
		name = "Rewards",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.26, 0.765),
		size = UDim2.fromScale(0.38, 0.18),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = Builder.blockTop(card),
	})
	rewards.TextWrapped = true -- a long reward list takes a second line rather than shrink under 14 px
	rewards.TextTruncate = Enum.TextTruncate.AtEnd
	local claimButton = Builder.blockButton({
		parent = card,
		name = "Claim",
		text = Strings.QUESTS_CLAIM,
		color = Theme.Rarity.Common,
		position = UDim2.fromScale(0.97, 0.96),
		size = UDim2.fromScale(0.3, 0.3),
		anchor = Vector2.new(1, 1),
		textSize = Theme.TextSize.Label,
		hit = true,
		rows = FLAT_ROWS,
		cells = false, -- one on every step card: a flat face
		zIndex = Builder.blockTop(card),
	}, claim)
	for _, label in ipairs({ title, status, legend, todo, rewardHeading, rewards, badgeLabel }) do
		plain(label)
	end

	return {
		card = card,
		badge = badge,
		badgeLabel = badgeLabel,
		title = title,
		status = status,
		legend = legend,
		todo = todo,
		objectives = objectives,
		lines = {},
		rewardHeading = rewardHeading,
		rewards = rewards,
		claim = claimButton,
		claimReady = false,
	}
end

local function ensureRows(count: number)
	local parent = list
	if not parent then
		return
	end
	while #rows < count do
		table.insert(rows, buildRow(parent, #rows + 1))
	end
end

-- Positions the shared children for the expanded (current) or compact (claimed, locked) shape. The card's own place and size are
-- the caller's (refreshNotes, in canvas fractions).
local function layoutRow(row: Row, expanded: boolean)
	row.status.Visible = not expanded
	row.legend.Visible = expanded
	row.todo.Visible = expanded
	row.objectives.Visible = expanded
	row.rewardHeading.Visible = expanded
	row.rewards.Visible = expanded
	row.claim.Visible = expanded
	row.badge.AnchorPoint = Vector2.new(0, 0.5)
	if expanded then
		row.badge.Position = UDim2.fromScale(0.012, 0.08)
		row.badge.Size = UDim2.fromScale(0.07, 0.12)
		row.title.Position = UDim2.fromScale(0.09, 0.02)
		row.title.Size = UDim2.fromScale(0.6, 0.12)
	else
		row.badge.Position = UDim2.fromScale(0.012, 0.5)
		row.badge.Size = UDim2.fromScale(0.06, 0.78)
		row.title.Position = UDim2.fromScale(0.08, 0.1)
		row.title.Size = UDim2.fromScale(0.34, 0.8)
		row.status.Position = UDim2.fromScale(0.44, 0.1)
		row.status.Size = UDim2.fromScale(0.54, 0.8)
	end
end

-- Fills the current step's card: legend, each objective with its count (green once met), the rewards
-- line and the Claim button's colour. Returns whether every objective is met.
local function fillCurrent(row: Row, step: Quests.Step, progress: { [string]: number }): boolean
	row.legend.Text = Builder.text("FN_" .. step.id .. "_LEGEND")
	local count = #step.objectives
	ensureLines(row, count)
	local allDone = count > 0
	for index, line in ipairs(row.lines) do
		local objective = step.objectives[index]
		if not objective then
			line.frame.Visible = false
			continue
		end
		line.frame.Visible = true
		line.frame.Size = UDim2.fromScale(1, 1 / count)
		local have = progress[objective.id] or 0
		local done = have >= objective.count
		if not done then
			allDone = false
		end
		local color = if done then ink(Theme.Colors.Confirm) else ink(Theme.Colors.White)
		line.text.Text = objectiveText(objective)
		line.text.TextColor3 = color
		line.progress.Text = if Builder.consoleOn() and done then Strings.CON_QUESTS_STATE_DONE else Strings.OBJ_PROGRESS:format(math.min(have, objective.count), objective.count)
		line.progress.TextColor3 = color
	end
	row.rewards.Text = rewardsLine(step)
	recolorButton(row.claim, if allDone then Theme.Colors.Confirm else Theme.Rarity.Common)
	if Builder.consoleOn() then -- an unfinished step says so on the button, so it never reads as a live Claim
		setFaceText(row.claim, if allDone then Strings.QUESTS_CLAIM else Strings.QUESTS_NOT_YET)
	end
	if allDone and not row.claimReady then
		Builder.pop(row.claim, 1.12) -- the button turning green is the moment the board asks for a tap
	end
	row.claimReady = allDone
	return allDone
end


-- Round 19B: the lead row. Fills the card from the live ship need and returns the pixels it takes (0 when it is off or has nothing).
function QuestsScreen.RefreshLead(window: number): number
	local ui = leadUi
	if not ui or not Builder.consoleOn() then
		return 0
	end
	local lead = QuestLead.Compute()
	ui.current = lead
	if not lead then
		ui.card.Visible = false
		return 0
	end
	local cfg = Skin.Lead
	local px = math.max(cfg.MinPx, cfg.HeightShare * window)
	ui.card.Visible = true
	ui.card.Position = UDim2.fromScale(0, 0)
	ui.card.Size = UDim2.fromScale(1, px / bodyPx())
	ui.title.Text = lead.title
	ui.detail.Text = if lead.progress ~= "" then lead.progress .. " \u{2022} " .. lead.nextStep else lead.nextStep
	ui.reward.Text = lead.reward
	local image = ui.card:FindFirstChild("Icon")
	if image and image:IsA("ImageLabel") then
		image:Destroy()
	end
	if Art.Has(lead.icon) then
		local picture = Art.label(ui.card, lead.icon, UDim2.fromScale(cfg.IconWidth, 0.8), UDim2.fromScale(0.02, 0.1))
		picture.Name = "Icon"
		picture.ZIndex = Builder.blockTop(ui.card)
	end
	local canTrack = QuestLead.CanTrack(lead)
	ui.track.Visible = canTrack
	setFaceText(ui.track, if QuestLead.IsTracking(lead) then Strings.CON_TRACK_STOP else Strings.CON_TRACK)
	return px + cfg.GapPx
end

local function buildLead(parent: ScrollingFrame)
	local cfg = Skin.Lead
	local card = Builder.blockPlate({
		parent = parent,
		name = "Lead",
		color = Theme.Colors.White,
		ink = Theme.Console.MintShade, -- the one primary row on the board
		cells = false,
		edges = true,
		size = UDim2.fromScale(1, 0.2),
		zIndex = 3,
	})
	card.Visible = false
	local top = Builder.blockTop(card)
	local textX = cfg.IconWidth + 0.04
	local function line(name: string, y: number, h: number, size: number, bold: boolean): TextLabel
		local label = Builder.label({
			parent = card,
			name = name,
			text = "",
			textSize = size,
			color = Theme.Console.Plum,
			stroke = 0,
			position = UDim2.fromScale(textX, y),
			size = UDim2.fromScale(1 - textX - cfg.TrackWidth - 0.04, h),
			xAlign = Enum.TextXAlignment.Left,
			zIndex = top,
		})
		label.TextWrapped = true
		label.TextTruncate = Enum.TextTruncate.AtEnd
		if not bold then
			label.TextColor3 = Theme.Console.Ink
		end
		return label
	end
	local title = line("Title", cfg.TitleY, cfg.TitleH, Theme.TextSize.Label, true)
	local detail = line("Detail", cfg.DetailY, cfg.DetailH, Theme.TextSize.Body, false)
	Builder.oneLine(title, false, true) -- one line shrunk to fit, wrapping only at the 14 px floor
	Builder.oneLine(detail, false, true)
	local reward = line("Reward", cfg.RewardY, cfg.RewardH, Theme.TextSize.Body, false) -- two lines tall: the reward sentence wraps whole
	local track = Builder.blockButton({
		parent = card,
		name = "Track",
		text = Strings.CON_TRACK,
		color = Theme.Colors.Confirm, -- becomes the mint primary
		position = UDim2.fromScale(0.98, 0.5),
		size = UDim2.fromScale(cfg.TrackWidth, 0.52),
		anchor = Vector2.new(1, 0.5),
		textSize = Theme.TextSize.Label,
		hit = true,
		rows = FLAT_ROWS,
		cells = false,
		zIndex = top,
	}, function()
		local ui = leadUi
		local current = if ui then ui.current else nil
		if ui and current then
			QuestLead.Toggle(current)
			setFaceText(ui.track, if QuestLead.IsTracking(current) then Strings.CON_TRACK_STOP else Strings.CON_TRACK)
		end
	end)
	local empty = Builder.label({
		parent = parent,
		name = "Empty",
		text = Strings.CON_QUESTS_EMPTY,
		textSize = Theme.TextSize.Label,
		color = Theme.Console.Plum,
		stroke = 0,
		position = UDim2.fromScale(0.05, 0.1),
		size = UDim2.fromScale(0.9, 0.5),
		zIndex = 3,
	})
	empty.TextWrapped = true
	empty.Visible = false
	leadUi = { card = card, title = title, detail = detail, reward = reward, track = track, current = nil, empty = empty }
end

local function refreshNotes()
	if not open or not State.Has() then
		return
	end
	local profile = State.Get()
	local world = profile.world.current
	local steps: { Quests.Step }? = Quests.FieldNotes[world]
	local quests = State.GetQuests()
	local total = if steps then #steps else 0
	claimReady = false
	claimRewards = ""

	if not steps or total == 0 then
		-- No chain for this world yet: an empty board.
		for _, row in ipairs(rows) do
			row.card.Visible = false
		end
		if doneLabel then
			doneLabel.Visible = false
		end
		if leadUi then
			leadUi.card.Visible = false
			leadUi.empty.Visible = Builder.consoleOn()
		end
		return
	end
	if leadUi then
		leadUi.empty.Visible = false
	end

	local index = quests.fieldNotes[tostring(world)] or 1
	local finished = index > total
	ensureRows(total)
	local compactCount = if finished then total else total - 1
	-- The column in px (a phone scrolls it), then as fractions of the canvas: the rows from the top, the done line under a finished chain.
	local window = windowPx()
	local metrics = QuestListMath.Steps(window, compactCount, not finished, STEPS_CFG)
	local donePx = if finished then DONE_HEIGHT * window else 0
	local leadPx = QuestsScreen.RefreshLead(window)
	local canvasPx = metrics.totalPx + (if finished then metrics.gapPx + donePx else 0) + leadPx
	if leadUi and leadPx > 0 then
		-- the lead card sits in the scrolling canvas, so its height is a share of the canvas (a share of the body made it taller than
		-- the room kept for it and laid it over the next card)
		leadUi.card.Size = UDim2.fromScale(1, (leadPx - Skin.Lead.GapPx) / canvasPx)
	end
	local scroll = list
	if scroll then
		scroll.CanvasSize = UDim2.fromScale(0, canvasPx / bodyPx())
	end
	local y = leadPx
	for i, row in ipairs(rows) do
		local step: Quests.Step? = steps[i]
		if not step then
			row.card.Visible = false
			continue
		end
		local rowPx = if i == index then metrics.expandedPx else metrics.compactPx
		row.card.Position = UDim2.fromScale(0, y / canvasPx)
		row.card.Size = UDim2.fromScale(1, rowPx / canvasPx)
		y += rowPx + metrics.gapPx
		row.card.Visible = true
		row.title.Text = Builder.text("FN_" .. step.id .. "_TITLE")
		if i < index then
			-- Claimed: compact, green.
			layoutRow(row, false)
			setCardStyle(row, Theme.Colors.White, Theme.Colors.Confirm)
			row.status.Text = Strings.QUESTS_CLAIMED
			row.status.TextColor3 = ink(Theme.Colors.Confirm)
			row.claimReady = false
		elseif i == index then
			-- Current: the big card.
			layoutRow(row, true)
			setCardStyle(row, Theme.Colors.White, Theme.Colors.Featured)
			claimReady = fillCurrent(row, step, quests.progress)
			claimRewards = row.rewards.Text
		else
			-- Locked: compact, dimmed, waiting on the step above.
			layoutRow(row, false)
			setCardStyle(row, Builder.lighter(Theme.Rarity.Common, 0.6), Theme.Rarity.Common)
			row.status.Text = if Builder.consoleOn() then Strings.CON_QUESTS_STATE_LOCKED else Strings.QUESTS_LOCKED_HINT
			row.status.TextColor3 = ink(Theme.Colors.White)
			row.claimReady = false
		end
	end
	local done = doneLabel
	if done then
		done.Visible = finished
		done.Position = UDim2.fromScale(0.05, y / canvasPx)
		done.Size = UDim2.fromScale(0.9, donePx / canvasPx)
	end
end

-- Daily & Weekly ------------------------------------------------------------

-- Colours a progress trough's block bar (the "Bar" frames Builder.blockBar put in it).
local function tintFill(fill: Frame, color: Color3)
	for _, child in ipairs(fill:GetChildren()) do
		if child:IsA("Frame") and child.Name == "Bar" then
			child.BackgroundColor3 = color
		end
	end
end

-- Asks the server for both sets and their reset instants; State mirrors the answer and fires "quests".
-- A nil answer (rate limited, profile not loaded) leaves the mirror as it was.
local function fetchDaily()
	if fetching then
		return
	end
	fetching = true
	task.spawn(function()
		local result: any = Net.func("GetDailyQuests"):InvokeServer()
		fetching = false
		if
			type(result) == "table"
			and type(result.daily) == "table"
			and type(result.weekly) == "table"
			and type(result.dailyResetsAt) == "number"
			and type(result.weeklyResetsAt) == "number"
		then
			State.SetDailyQuests(result)
		end
	end)
end

-- Claim tap on a daily or weekly row. A row that is not finished still asks: the server answers NotDone and
-- the toast says so. A refusal that means the mirror is stale (NotDealt, AlreadyClaimed) pulls a fresh copy.
local function claimDaily(row: DailyRow)
	if dailyPending or row.questId == "" or row.claimed then
		return
	end
	local period: string = row.period
	local id = row.questId
	local summary = row.objectiveText
	dailyPending = true
	task.spawn(function()
		local ok, reason = Net.func("ClaimDailyQuest"):InvokeServer(period, id)
		dailyPending = false
		if ok == true then
			Toast.Show(Strings.TOAST_DQ_CLAIMED:format(summary), Theme.Colors.Confirm)
		elseif reason == "NotDone" then
			Toast.Show(Strings.TOAST_DQ_NOT_DONE, Theme.Colors.Select)
		else
			print(("[%s] ClaimDailyQuest refused: %s"):format(Config.WorkingTitle, tostring(reason)))
			if reason == "NotDealt" or reason == "AlreadyClaimed" then
				fetchDaily()
			end
		end
	end)
end

-- Reroll tap on a daily row (the server swaps the quest and pushes the new set).
local function rerollDaily(row: DailyRow)
	if dailyPending or row.questId == "" or row.claimed then
		return
	end
	local id = row.questId
	dailyPending = true
	task.spawn(function()
		local ok, reason = Net.func("RerollDailyQuest"):InvokeServer(id)
		dailyPending = false
		if ok == true then
			Toast.Show(Strings.TOAST_DQ_REROLLED, Theme.Colors.Confirm)
		elseif reason == "NoRerolls" then
			Toast.Show(Strings.TOAST_DQ_NO_REROLL, Theme.Colors.Select)
		elseif reason == "Done" then
			Toast.Show(Strings.TOAST_DQ_CLAIM_FIRST, Theme.Colors.Select)
		else
			print(("[%s] RerollDailyQuest refused: %s"):format(Config.WorkingTitle, tostring(reason)))
			if reason == "NotDealt" or reason == "AlreadyClaimed" then
				fetchDaily()
			end
		end
	end)
end

-- Places the Daily & Weekly list: its canvas, the two headings with their countdowns and the six cards, from the pixel heights
-- QuestListMath gives the window (one section is a window on a big screen; on a phone each card keeps room for a Claim over a Reroll
-- at 44 px and the list scrolls). Children are fractions of the canvas.
local function layoutDaily()
	local frame = scroller
	if not frame or #dailyHeads < 4 then
		return
	end
	local metrics = QuestListMath.Cards(windowPx(), 2, DQ_ROWS, false, DQ_CFG)
	local total = metrics.totalPx
	frame.CanvasSize = UDim2.fromScale(0, total / bodyPx())
	for section = 0, 1 do
		local top = section * metrics.sectionPx / total
		local title, resets = dailyHeads[section * 2 + 1], dailyHeads[section * 2 + 2]
		title.Position = UDim2.fromScale(0.01, top)
		title.Size = UDim2.fromScale(0.4, metrics.headPx / total)
		resets.Position = UDim2.fromScale(0.42, top)
		resets.Size = UDim2.fromScale(0.57, metrics.headPx / total)
	end
	for _, row in ipairs(dailyRows) do
		local section = if row.period == "daily" then 0 else 1
		local y = section * metrics.sectionPx + metrics.headPx + metrics.gapPx + (row.slot - 1) * (metrics.cardPx + metrics.gapPx)
		row.card.Position = UDim2.fromScale(0, y / total)
		row.card.Size = UDim2.fromScale(1, metrics.cardPx / total)
	end
end

-- One quest card, the look of the Daily & Weekly list and of the Event tab: objective on top, the reward under it,
-- the progress bar at the bottom; the Claim button on the right (over a Reroll on a daily; a single taller one,
-- centred, when `tall`). `onClaim` is the tap.
type CardParts = {
	card: Frame,
	objective: TextLabel,
	reward: TextLabel,
	fill: Frame,
	setFill: (number) -> (),
	count: TextLabel,
	claim: Frame,
}

local function buildQuestCard(parent: Instance, name: string, position: UDim2, size: UDim2, tall: boolean, claimText: string, onClaim: () -> ()): CardParts
	-- A fitted edged block; its ink goes green while its quest is ready (the old stroke).
	local card = Builder.blockPlate({
		parent = parent,
		name = name,
		color = Theme.Colors.White,
		ink = Theme.Rarity.Common,
		cells = false,
		edges = true,
		position = position,
		size = size,
		zIndex = 3,
	})
	local top = Builder.blockTop(card)
	local objective = Builder.label({
		parent = card,
		name = "Objective",
		text = "",
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Outline,
		stroke = 0,
		position = UDim2.fromScale(0.025, 0.04),
		size = UDim2.fromScale(0.58, 0.34),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = top,
	})
	local reward = Builder.label({
		parent = card,
		name = "Reward",
		text = "",
		textSize = Theme.TextSize.Body,
		stroke = 2,
		position = UDim2.fromScale(0.025, 0.4),
		size = UDim2.fromScale(0.58, 0.22),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = top,
	})
	-- The progress trough: a fitted flat dark block, filled from the left inside its stepped corners (Builder.blockBar).
	local trough = Builder.blockPlate({
		parent = card,
		name = "Trough",
		color = Theme.Block.Trough,
		rows = FLAT_ROWS,
		cells = false,
		position = UDim2.fromScale(0.025, 0.68),
		size = UDim2.fromScale(0.58, 0.26),
		zIndex = top,
	})
	local setFill = Builder.blockBar(trough, Theme.Colors.Select)
	local count = Builder.label({
		parent = trough,
		name = "Count",
		text = "",
		textSize = Theme.TextSize.Body,
		stroke = 2,
		zIndex = Builder.blockTop(trough),
	})
	local claim = Builder.blockButton({
		parent = card,
		name = "Claim",
		text = claimText,
		color = Theme.Rarity.Common,
		position = UDim2.fromScale(0.98, if tall then 0.5 else 0.04),
		size = UDim2.fromScale(0.34, if tall then 0.6 else 0.45),
		anchor = Vector2.new(1, if tall then 0.5 else 0),
		textSize = Theme.TextSize.Body,
		hit = true,
		rows = FLAT_ROWS,
		cells = false, -- one on every card: a flat face
		zIndex = top,
	}, onClaim)
	return { card = card, objective = objective, reward = reward, fill = trough, setFill = setFill, count = count, claim = claim }
end

-- One daily or weekly card: the shared card, plus a Reroll button under the Claim of a daily.
local function buildDailyRow(parent: ScrollingFrame, period: "daily" | "weekly", slot: number): DailyRow
	local daily = period == "daily"
	local ref: DailyRow? = nil
	local parts = buildQuestCard(
		parent,
		(if daily then "Daily" else "Weekly") .. slot,
		UDim2.fromScale(0, 0), -- layoutDaily places it
		UDim2.fromScale(1, 0.1),
		not daily,
		Strings.DQ_CLAIM,
		function()
			local row = ref
			if row then
				claimDaily(row)
			end
		end
	)
	local reroll: Frame? = nil
	if daily then
		reroll = Builder.blockButton({
			parent = parts.card,
			name = "Reroll",
			text = Strings.DQ_REROLL,
			color = Theme.Colors.Select,
			position = UDim2.fromScale(0.98, 0.96),
			size = UDim2.fromScale(0.34, 0.45),
			anchor = Vector2.new(1, 1),
			textSize = Theme.TextSize.Body,
			hit = true,
			rows = FLAT_ROWS,
			cells = false,
			zIndex = Builder.blockTop(parts.card),
		}, function()
			local row = ref
			if row then
				rerollDaily(row)
			end
		end)
	end

	local row: DailyRow = {
		period = period,
		slot = slot,
		card = parts.card,
		objective = parts.objective,
		reward = parts.reward,
		fill = parts.fill,
		setFill = parts.setFill,
		count = parts.count,
		claim = parts.claim,
		reroll = reroll,
		questId = "",
		objectiveText = "",
		claimed = false,
		claimReady = false,
	}
	ref = row
	return row
end

-- The two "Resets in ..." lines, from the last snapshot's instants and the server clock.
local function updateCountdowns()
	local dailyAt, weeklyAt = State.GetQuestResets()
	local now = State.Now()
	local dailyLabel, weeklyLabel = dailyCountdown, weeklyCountdown
	if dailyLabel then
		dailyLabel.Text = if dailyAt > 0 then Strings.DQ_RESETS:format(timeLeftText(dailyAt - now, false)) else ""
	end
	if weeklyLabel then
		weeklyLabel.Text = if weeklyAt > 0 then Strings.DQ_RESETS:format(timeLeftText(weeklyAt - now, true)) else ""
	end
end

-- Fills every row from the profile mirror: the dealt ids, their progress and claimed flags, the reroll count.
local function refreshDaily()
	layoutDaily()
	local quests = State.Get().quests
	for _, row in ipairs(dailyRows) do
		local isDaily = row.period == "daily"
		local state = if isDaily then quests.daily else quests.weekly
		local byId = if isDaily then dailyById else weeklyById
		local id: string? = state.ids[row.slot]
		local quest: DailyQuests.Quest? = if id then byId[id] else nil
		if not id or not quest then
			row.card.Visible = false
			row.questId = ""
			row.claimed = false
			row.claimReady = false
			continue
		end
		local need = quest.objective.count
		local have = math.min(state.progress[id] or 0, need)
		local claimed = state.claimed[id] == true
		local ready = not claimed and have >= need
		row.card.Visible = true
		row.questId = id
		row.objectiveText = dailyObjectiveText(quest.objective)
		row.objective.Text = row.objectiveText
		row.reward.Text = rewardsList(quest.rewards)
		row.count.Text = Strings.OBJ_PROGRESS:format(have, need)
		row.setFill(if need > 0 then have / need else 1)
		tintFill(row.fill, if have >= need then Theme.Colors.Confirm else Theme.Colors.Select)

		local dim = Builder.lighter(Theme.Rarity.Common, 0.45)
		local card = row.card
		Builder.setBlockColor(card, if claimed then Builder.lighter(Theme.Rarity.Common, 0.6) else Theme.Colors.White)
		Builder.setBlockInk(card, if ready then Theme.Colors.Confirm else Theme.Rarity.Common)
		recolorButton(row.claim, if ready then Theme.Colors.Confirm elseif claimed then dim else Theme.Rarity.Common)
		setFaceText(row.claim, if claimed then Strings.DQ_CLAIMED else Strings.DQ_CLAIM)
		if ready and not row.claimReady then
			Builder.pop(row.claim, 1.12) -- the button turning green is the moment the list asks for a tap
		end
		row.claimed = claimed
		row.claimReady = ready

		local reroll = row.reroll
		if reroll then
			local spent = claimed or state.rerolls >= DailyQuests.RerollsPerDay
			recolorButton(reroll, if spent then dim else Theme.Colors.Select)
			setFaceText(reroll, if spent then Strings.DQ_REROLL_USED else Strings.DQ_REROLL)
		end
	end
	updateCountdowns()
end

-- Event ---------------------------------------------------------------------

-- Claim tap on an event row. A row that is not finished still asks (the dim button stays tappable): the server
-- answers NotDone and the mirror is not touched. A row the mirror already shows as claimed sends nothing. The
-- rewards line is read before the call, since the server's push can redraw the row before the answer lands. A
-- row that paid an alien comes back with its GrantResult, which the bootstrap turns into the Reveal.
local function claimEvent(row: EventRow)
	if eventPending or row.questId == "" or row.claimed then
		return
	end
	local id = row.questId
	local summary = row.rewardsText
	eventPending = true
	task.spawn(function()
		local ok, reason, raw = Net.func("ClaimSeasonQuest"):InvokeServer(id)
		eventPending = false
		if ok == true then
			Builder.playSound(Sounds.GiftClaim)
			local grant = raw :: Types.GrantResult?
			if not grant then
				Toast.Show(Strings.TOAST_SEASON_CLAIMED:format(summary), Theme.Colors.Confirm) -- an alien's Reveal says it instead
			end
			local callback = onGrant
			if grant and callback then
				callback(grant)
			end
		else
			-- Claimed (the mirror was behind) and NotDone need no words: the row redraws from the server's push.
			print(("[%s] ClaimSeasonQuest refused: %s"):format(Config.WorkingTitle, tostring(reason)))
		end
	end)
end

local function buildEventRow(parent: ScrollingFrame, index: number): EventRow
	local ref: EventRow? = nil
	local parts = buildQuestCard(
		parent,
		"Event" .. index,
		UDim2.fromScale(0, 0), -- layoutEvent places it
		UDim2.fromScale(1, 0.1),
		true,
		Strings.EVENT_CLAIM,
		function()
			local row = ref
			if row then
				claimEvent(row)
			end
		end
	)
	local row: EventRow = {
		card = parts.card,
		objective = parts.objective,
		reward = parts.reward,
		fill = parts.fill,
		setFill = parts.setFill,
		count = parts.count,
		claim = parts.claim,
		questId = "",
		rewardsText = "",
		claimed = false,
		claimReady = false,
	}
	ref = row
	return row
end

-- Sizes the canvas for `count` rows and places the title, the hint and every row (children are fractions of the
-- canvas, no layout objects, so nothing feeds back into the canvas).
local function layoutEvent(count: number)
	local frame, title, hint = eventScroller, eventTitle, eventHint
	if not frame or not title or not hint then
		return
	end
	local metrics = QuestListMath.Cards(windowPx(), 1, count, true, EV_CFG)
	local total = metrics.totalPx
	frame.CanvasSize = UDim2.fromScale(0, total / bodyPx())
	title.Position = UDim2.fromScale(0.01, 0)
	title.Size = UDim2.fromScale(0.98, metrics.headPx / total)
	hint.Position = UDim2.fromScale(0.01, metrics.headPx / total)
	hint.Size = UDim2.fromScale(0.98, metrics.hintPx / total)
	for index, row in ipairs(eventRows) do
		row.card.Position = UDim2.fromScale(0, (metrics.headPx + metrics.hintPx + (index - 1) * (metrics.cardPx + metrics.gapPx)) / total)
		row.card.Size = UDim2.fromScale(1, metrics.cardPx / total)
	end
end

-- Fills the Event tab from the running season and the track mirror: one card per track quest in order, its
-- objective, the rewards, n/N, and the Claim button (green when done and unclaimed, Common grey reading Done once
-- claimed, dim otherwise but still tappable).
local function refreshEvent()
	local current = State.GetSeason()
	local frame, title = eventScroller, eventTitle
	if not current or not frame or not title then
		return
	end
	local season = current.season
	local track = season.track
	title.Text = Strings.EVENT_TRACK_TITLE:format(Builder.text("SEASON_" .. season.id))
	-- The saved counts count only for the season they belong to: after a change the old track stays in the mirror
	-- until the answer for the new one lands.
	local savedId, saved = State.GetSeasonProgress()
	local progress: { [string]: number } = if savedId == season.id and saved then saved.progress else {}
	local claimedIds: { [string]: boolean } = if savedId == season.id and saved then saved.claimed else {}
	while #eventRows < #track do
		table.insert(eventRows, buildEventRow(frame, #eventRows + 1))
	end
	layoutEvent(#track)
	local dim = Builder.lighter(Theme.Rarity.Common, 0.45)
	for index, row in ipairs(eventRows) do
		local quest: Seasons.Quest? = track[index]
		if not quest then
			row.card.Visible = false
			row.questId = ""
			row.claimed = false
			row.claimReady = false
			continue
		end
		local need = quest.objective.count
		local have = math.min(progress[quest.id] or 0, need)
		local claimed = claimedIds[quest.id] == true
		local ready = not claimed and SeasonMath.TrackDone(quest, progress)
		row.card.Visible = true
		row.questId = quest.id
		row.rewardsText = seasonRewardsLine(quest.rewards)
		row.objective.Text = seasonObjectiveText(quest.objective, season)
		row.reward.Text = row.rewardsText
		row.count.Text = Strings.OBJ_PROGRESS:format(have, need)
		row.setFill(if need > 0 then have / need else 1)
		tintFill(row.fill, if have >= need then Theme.Colors.Confirm else Theme.Colors.Select)
		Builder.setBlockColor(row.card, if claimed then Builder.lighter(Theme.Rarity.Common, 0.6) else Theme.Colors.White)
		Builder.setBlockInk(row.card, if ready then Theme.Colors.Confirm else Theme.Rarity.Common)
		recolorButton(row.claim, if ready then Theme.Colors.Confirm elseif claimed then Theme.Rarity.Common else dim)
		setFaceText(row.claim, if claimed then Strings.EVENT_CLAIMED else Strings.EVENT_CLAIM)
		if ready and not row.claimReady then
			Builder.pop(row.claim, 1.12) -- the button turning green is the moment the list asks for a tap
		end
		row.claimed = claimed
		row.claimReady = ready
	end
end

local refreshPills: () -> () -- the band's pills (defined with claimableCounts, below)

local function refresh()
	if not open or not State.Has() then
		return
	end
	refreshPills()
	if view == "daily" then
		refreshDaily()
	elseif view == "event" then
		refreshEvent()
	else
		refreshNotes()
	end
end

-- Seconds until the next whole-minute change in either countdown (at most a minute, at least a second).
local function secondsToNextMinute(): number
	local now = State.Now()
	local dailyAt, weeklyAt = State.GetQuestResets()
	local wait = MINUTE
	for _, target in ipairs({ dailyAt, weeklyAt }) do
		local left = target - now
		if left > 0 then
			wait = math.min(wait, left % MINUTE)
		end
	end
	return math.max(1, wait) + 0.2
end

local function stopTicker()
	tickToken += 1
end

-- Redraws the countdowns once a minute while the Daily & Weekly tab is showing; ends when the tab is left
-- or the screen closes (the token changes, or open/view no longer hold). A reset instant that has passed
-- means the server has dealt new sets, so the loop asks for them once per instant.
local function startTicker()
	tickToken += 1
	local token = tickToken
	task.spawn(function()
		while open and view == "daily" and token == tickToken do
			updateCountdowns()
			local dailyAt, weeklyAt = State.GetQuestResets()
			local now = State.Now()
			local key = (if dailyAt > 0 and now >= dailyAt then dailyAt else 0) + (if weeklyAt > 0 and now >= weeklyAt then weeklyAt else 0)
			if key > 0 and key ~= staleFetchedFor then
				staleFetchedFor = key
				fetchDaily()
			end
			task.wait(secondsToNextMinute())
		end
	end)
end

-- Places the tabs that show. Without a season there are two, left and right of the centre line (the Event tab is
-- hidden); with one there are three, in thirds of the span left of the Close button. Run whenever the season may
-- have started or ended.
local function layoutTabs()
	local withEvent = State.GetSeason() ~= nil
	local shown: { Tab } = {}
	for _, key in ipairs(TAB_ORDER) do
		local tab = tabs[key]
		if not tab then
			continue
		end
		tab.visible = key ~= "event" or withEvent
		if tab.visible then
			table.insert(shown, tab)
		end
	end
	for index, tab in ipairs(shown) do
		local width = if #shown < TAB_COUNT_WITH_EVENT then TAB_W else TAB_W3
		tab.x = TAB_SPAN_LEFT + (index - 1) * (width + TAB_GAP)
		tab.frame.AnchorPoint = Vector2.zero
		tab.frame.Size = UDim2.fromScale(width, TAB_H)
	end
end

-- Shows the body of the current view and styles the tabs: the active one raised and in its colour, the
-- other lower and grey; the Event tab only while a season runs.
local function applyView()
	layoutTabs()
	local notes = view == "notes"
	if list then
		list.Visible = notes
	end
	if scroller then
		scroller.Visible = view == "daily"
	end
	if eventScroller then
		eventScroller.Visible = view == "event"
	end
	for key, tab in pairs(tabs) do
		local active = key == view
		tab.frame.Visible = tab.visible
		recolorButton(tab.frame, if active then tab.color else Theme.Rarity.Common)
		tab.frame.Position = UDim2.fromScale(tab.x, TAB_TOP + (if active then TAB_RAISED else TAB_LOWERED))
	end
end

local function setView(next: ViewName)
	if view == next then
		return
	end
	if next == "event" and State.GetSeason() == nil then
		return -- the tab is hidden without a season
	end
	view = next
	applyView()
	if next == "daily" then
		fetchDaily()
		startTicker()
	else
		stopTicker()
	end
	if next == "event" and eventScroller then
		eventScroller.CanvasPosition = Vector2.zero -- opens at the title
	end
	refresh()
end

local function buildTab(parent: Frame, key: ViewName, text: string, color: Color3)
	-- A fitted block button in cells: layoutTabs gives it two widths, and its plates refit.
	local frame = Builder.blockButton({
		parent = parent,
		name = if key == "notes" then "NotesTab" elseif key == "daily" then "DailyTab" else "EventTab",
		text = text,
		color = color,
		position = UDim2.fromScale(0.5, TAB_TOP), -- layoutTabs places it
		size = UDim2.fromScale(TAB_W, TAB_H),
		anchor = Vector2.zero,
		textSize = Theme.TextSize.Label,
		hit = true,
		rows = Builder.blockButtonRows(TAB_H * PANEL_H),
		zIndex = Builder.blockTop(parent),
	}, function()
		setView(key)
	end)
	tabs[key] = { frame = frame, color = color, x = 0.5, visible = true }
end

-- The season started, moved or ended (or the track's counts changed): the Event tab comes or goes, and if it was
-- the view when the season ended the screen falls back to Field Notes.
local function onSeasonChanged()
	if view == "event" and State.GetSeason() == nil then
		view = "notes"
		stopTicker()
	end
	if gui then
		applyView()
	end
	refresh()
end

-- One section heading inside the scroller: the name on the left, the countdown on the right.
local function buildHeading(parent: ScrollingFrame, section: number, text: string): TextLabel
	local top = 0 -- layoutDaily places both
	local height = 0.1
	local title = Builder.label({
		parent = parent,
		name = if section == 0 then "DailyHeading" else "WeeklyHeading",
		text = text,
		textSize = Theme.TextSize.Label,
		color = Theme.Colors.Heading,
		strokeColor = Theme.Colors.Black,
		position = UDim2.fromScale(0.01, top),
		size = UDim2.fromScale(0.4, height),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = 3,
	})
	local resets = Builder.label({
		parent = parent,
		name = if section == 0 then "DailyResets" else "WeeklyResets",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.42, top),
		size = UDim2.fromScale(0.57, height),
		xAlign = Enum.TextXAlignment.Right,
		zIndex = 3,
	})
	table.insert(dailyHeads, title)
	table.insert(dailyHeads, resets)
	return resets
end

-- The Daily & Weekly list: a ScrollingFrame with a thin dark bar, both headings and all rows built once.
local function buildDailyList(body: Frame)
	local frame = Instance.new("ScrollingFrame")
	frame.Name = "DailyList"
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Position = UDim2.fromScale(Theme.Margin, LIST_TOP)
	frame.Size = UDim2.fromScale(1 - Theme.Margin * 2, 1 - LIST_TOP - Theme.Margin)
	frame.ZIndex = Builder.blockTop(body)
	frame.ScrollingDirection = Enum.ScrollingDirection.Y
	frame.AutomaticCanvasSize = Enum.AutomaticSize.None
	frame.CanvasSize = UDim2.fromScale(0, 1) -- layoutDaily sizes it
	frame.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	frame.ScrollBarThickness = SCROLLBAR_PX
	frame.ScrollBarImageColor3 = Theme.Colors.Trough
	frame.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	frame.Visible = false
	frame.Parent = body
	scroller = frame

	dailyHeads = {}
	dailyCountdown = buildHeading(frame, 0, Strings.DQ_DAILY)
	weeklyCountdown = buildHeading(frame, 1, Strings.DQ_WEEKLY)
	dailyRows = {}
	for slot = 1, DailyQuests.DailyCount do
		table.insert(dailyRows, buildDailyRow(frame, "daily", slot))
	end
	for slot = 1, DailyQuests.WeeklyCount do
		table.insert(dailyRows, buildDailyRow(frame, "weekly", slot))
	end
	layoutDaily()
end

-- The Event tab's list: a ScrollingFrame with the same thin dark bar, the title in the section-heading yellow and
-- the hint in helper text (navy, no outline) built once; the rows are added and placed by refreshEvent, since how
-- many there are is the running season's track.
local function buildEventList(body: Frame)
	local frame = Instance.new("ScrollingFrame")
	frame.Name = "EventList"
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Position = UDim2.fromScale(Theme.Margin, LIST_TOP)
	frame.Size = UDim2.fromScale(1 - Theme.Margin * 2, EV_LIST_SHARE)
	frame.ZIndex = Builder.blockTop(body)
	frame.ScrollingDirection = Enum.ScrollingDirection.Y
	frame.AutomaticCanvasSize = Enum.AutomaticSize.None
	frame.CanvasSize = UDim2.fromScale(0, EV_LIST_SHARE)
	frame.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	frame.ScrollBarThickness = SCROLLBAR_PX
	frame.ScrollBarImageColor3 = Theme.Colors.Trough
	frame.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	frame.Visible = false
	frame.Parent = body
	eventScroller = frame

	eventTitle = Builder.label({
		parent = frame,
		name = "EventTitle",
		text = "",
		textSize = Theme.TextSize.Label,
		color = Theme.Colors.Heading,
		strokeColor = Theme.Colors.Black,
		xAlign = Enum.TextXAlignment.Left,
		zIndex = 3,
	})
	eventHint = Builder.label({
		parent = frame,
		name = "EventHint",
		text = Strings.EVENT_TRACK_HINT,
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Outline,
		stroke = 0,
		xAlign = Enum.TextXAlignment.Left,
		zIndex = 3,
	})
	eventRows = {}
	layoutEvent(0)
end

-- What's on ------------------------------------------------------------------

-- One line of the card: its text, and whether the thing is happening now (Featured gold, time left as m:ss).
type OnLine = { text: string, now: boolean }
type Clock = { active: boolean, secondsLeft: number, nextInSeconds: number } -- the shape ShowerState and CatchRushState share

-- A shower or a round: the time left while it runs, else the time to its next start, both counted on from the
-- state's last push (`elapsed` seconds ago). nil while the server has not said (a start of 0 means unknown) or while
-- a start that has just passed waits for its push.
local function clockLine(clock: Clock, elapsed: number, nowText: string, soonText: string): OnLine?
	if clock.active then
		local left = clock.secondsLeft - elapsed
		if left > 0 then
			return { text = nowText:format(Countdown.Clock(left)), now = true }
		end
	elseif clock.nextInSeconds > 0 then
		local untilStart = clock.nextInSeconds - elapsed
		if untilStart > 0 then
			return { text = soonText:format(Countdown.Short(untilStart)), now = false }
		end
	end
	return nil
end

local function showerLine(): OnLine?
	local state, elapsed = State.GetShower()
	return clockLine(state, elapsed, Strings.ON_SHOWER_NOW, Strings.ON_SHOWER_SOON)
end

-- No rounds run on the home planet (the server never pushes one there), so it has no line.
local function rushLine(): OnLine?
	if Place.IsHome() then
		return nil
	end
	local state, elapsed = State.GetRush()
	return clockLine(state, elapsed, Strings.ON_RUSH_NOW, Strings.ON_RUSH_SOON)
end

-- The ship's stay while it is down, else the landing the server announced (PeddlerChanged); none at home.
local function peddlerLine(): OnLine?
	if Place.IsHome() then
		return nil
	end
	local now = State.Now()
	local visit = State.GetPeddler()
	if visit and visit.endsAt > now then
		return { text = Strings.ON_PEDDLER_NOW:format(Countdown.Clock(visit.endsAt - now)), now = true }
	end
	local nextAt = State.GetPeddlerNext()
	if nextAt > now then
		return { text = Strings.ON_PEDDLER_SOON:format(Countdown.Short(nextAt - now)), now = false }
	end
	return nil
end

-- The running season's end when one runs (the HUD banner gives the season the weekly's place too), else the weekly
-- drop's reset.
local function eventLine(): OnLine?
	local season = State.GetSeason()
	if season then
		local name = Builder.text("SEASON_" .. season.season.id)
		return { text = Strings.ON_SEASON:format(name, Countdown.Short(season.secondsLeft)), now = false }
	end
	local weekly = WeeklyMath.Current(State.Now(), State.GetWeeklyOffset())
	if weekly then
		return { text = Strings.ON_WEEKLY:format(Countdown.Short(weekly.secondsLeft)), now = false }
	end
	return nil
end

local ON_LINES: { () -> OnLine? } = { showerLine, rushLine, peddlerLine, eventLine } -- ON_PLACES order

-- The card's one closed line: how many things are on now, else that something is coming, else that nothing is.
local function summaryText(now: number, later: number): string
	local summary = PanelQuiet.OnSummary(now, later)
	if summary.kind == "many" then
		return Strings.WHATS_ON_MANY:format(summary.count)
	elseif summary.kind == "one" then
		return Strings.WHATS_ON_ONE
	elseif summary.kind == "later" then
		return Strings.WHATS_ON_LATER
	end
	return Strings.WHATS_ON_NONE
end

local function refreshOn()
	local now, later = 0, 0
	for index, label in ipairs(onLines) do
		local line = ON_LINES[index]()
		if line then
			label.Text = line.text
			label.TextColor3 = if line.now then Theme.Colors.Featured else Theme.Colors.White
			if line.now then
				now += 1
			else
				later += 1
			end
		else
			label.Text = ""
		end
		label.Visible = onExpanded
	end
	local summary = onSummary
	if summary then
		summary.Visible = not onExpanded
		summary.Text = summaryText(now, later)
		summary.TextColor3 = if now > 0 then Theme.Colors.Featured else Theme.Colors.White
	end
end

-- Opens or closes the card's four lines (a tap on the card).
local function setOnExpanded(expanded: boolean)
	onExpanded = expanded
	if open then
		refreshOn()
	end
end

local function stopOnTicker()
	onToken += 1
end

-- Redraws the card once a second while the screen is open; ends when it closes (the token changes, or open no longer
-- holds). The first pass runs at once, before the panel's first frame.
local function startOnTicker()
	onToken += 1
	local token = onToken
	task.spawn(function()
		while open and token == onToken do
			refreshOn()
			task.wait(Config.WhatsOnRefreshSeconds)
		end
	end)
end

-- The card: a navy band under the header line, four one-line labels that end in an ellipsis rather than wrap into
-- the line below (the strings are measured against the columns; the floor is 14 px), and the header's title.
local function buildWhatsOn(body: Frame)
	Builder.label({
		parent = body,
		name = "WhatsOnTitle",
		text = Strings.WHATS_ON_TITLE,
		textSize = Theme.TextSize.Label,
		color = Theme.Colors.Heading,
		strokeColor = Theme.Colors.Black,
		position = UDim2.fromScale(Theme.Margin, HEADER_TOP),
		size = UDim2.fromScale(0.4, HEADER_HEIGHT),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = Builder.blockTop(body),
	})
	-- A fitted dark plate in cells (one band, so it carries the grout and jitter).
	local band = Builder.blockPlate({
		parent = body,
		name = "WhatsOn",
		color = Theme.Block.Trough,
		rows = Builder.blockRows(ON_HEIGHT * PANEL_H),
		position = UDim2.fromScale(Theme.Margin, ON_TOP),
		size = UDim2.fromScale(1 - Theme.Margin * 2, ON_HEIGHT),
		zIndex = Builder.blockTop(body),
	})
	onLines = {}
	for index, place in ipairs(ON_PLACES) do
		local line = Builder.label({
			parent = band,
			name = "Line" .. index,
			text = "",
			textSize = Theme.TextSize.Body,
			position = UDim2.fromScale(place.x, place.y),
			size = UDim2.fromScale(place.w, 0.5),
			xAlign = Enum.TextXAlignment.Left,
			zIndex = Builder.blockTop(band),
		})
		Builder.oneLine(line, true)
		table.insert(onLines, line)
	end
	-- The closed card: one centred line, and over the whole band an invisible button that opens or closes the four lines.
	local summary = Builder.label({
		parent = band,
		name = "Summary",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.96, 0.6),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(band),
	})
	Builder.oneLine(summary, true)
	onSummary = summary
	local tap = Instance.new("TextButton")
	tap.Name = "Tap"
	tap.AutoButtonColor = false
	tap.Text = ""
	tap.BorderSizePixel = 0
	tap.BackgroundTransparency = 1
	tap.AnchorPoint = Vector2.new(0.5, 0.5)
	tap.Position = UDim2.fromScale(0.5, 0.5)
	tap.Size = UDim2.fromScale(1, 1)
	tap.ZIndex = Builder.blockTop(band) + 2
	local tapFloor = Instance.new("UISizeConstraint") -- the 44 px tap floor: the strip grows past the band, centred on it
	tapFloor.MinSize = Vector2.new(0, Theme.TapMin)
	tapFloor.Parent = tap
	tap.Parent = band
	tap.Activated:Connect(function()
		Builder.playSound(Sounds.Click)
		setOnExpanded(not onExpanded)
	end)
end

-- How many things each tab has to claim now, from the mirror: Field Notes 1 when the current step's objectives are all met, Daily &
-- Weekly the dealt quests that are done and not taken, Event the track quests that are.
local function claimableCounts(): { notes: number, daily: number, event: number }
	local counts = { notes = 0, daily = 0, event = 0 }
	if not State.Has() then
		return counts
	end
	local profile = State.Get()
	local world = profile.world.current
	local steps: { Quests.Step }? = Quests.FieldNotes[world]
	local notesState = State.GetQuests()
	if steps then
		local step: Quests.Step? = steps[notesState.fieldNotes[tostring(world)] or 1]
		if step and #step.objectives > 0 then
			local allDone = true
			for _, objective in ipairs(step.objectives) do
				if (notesState.progress[objective.id] or 0) < objective.count then
					allDone = false
					break
				end
			end
			if allDone then
				counts.notes = 1
			end
		end
	end
	local quests = profile.quests
	for _, period in ipairs({ "daily", "weekly" }) do
		local state = if period == "daily" then quests.daily else quests.weekly
		local byId = if period == "daily" then dailyById else weeklyById
		for _, id in ipairs(state.ids) do
			local quest = byId[id]
			if quest and state.claimed[id] ~= true and (state.progress[id] or 0) >= quest.objective.count then
				counts.daily += 1
			end
		end
	end
	local current = State.GetSeason()
	if current then
		local savedId, saved = State.GetSeasonProgress()
		if savedId == current.season.id and saved then
			for _, quest in ipairs(current.season.track) do
				if saved.claimed[quest.id] ~= true and SeasonMath.TrackDone(quest, saved.progress) then
					counts.event += 1
				end
			end
		end
	end
	return counts
end

-- Which tabs have something to claim now: the panel opens on the first of them.
local function claimableTabs(): { [string]: boolean }
	local counts = claimableCounts()
	return { notes = counts.notes > 0, daily = counts.daily > 0, event = counts.event > 0 }
end

-- The band's pills: "To claim n" (everything the three tabs hold; a tap opens the first tab that has something) and "Field Notes
-- n / m" (this world's chain: the current step over the steps, all of them once the chain is done).
refreshPills = function()
	local band = header
	if not band or not State.Has() then
		return
	end
	local counts = claimableCounts()
	local total = counts.notes + counts.daily + counts.event
	local profile = State.Get()
	local world = profile.world.current
	local steps: { Quests.Step }? = Quests.FieldNotes[world]
	local count = if steps then #steps else 0
	local step = math.min(State.GetQuests().fieldNotes[tostring(world)] or 1, count)
	local toClaim: any = { total }
	toClaim.onTap = function()
		setView(PanelQuiet.QuestTab(claimableTabs(), State.GetSeason() ~= nil) :: ViewName)
	end
	band.setPills({ toClaim, { step, count } })
end

-- Build ----------------------------------------------------------------------

local function build()
	if gui then
		return
	end
	local root = Builder.screen("QuestsScreen", 20)
	root.Enabled = false
	gui = root

	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Dim"
	backdrop.AutoButtonColor = false
	backdrop.Text = ""
	backdrop.BorderSizePixel = 0
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Theme.Colors.Black
	backdrop.BackgroundTransparency = 1 - Theme.Backdrop
	backdrop.ZIndex = 1
	backdrop.Parent = root
	backdrop.Activated:Connect(function()
		if Builder.strayTap() then
			return -- the tail of a mash on a button that just moved or vanished, not a tap on the dim
		end
		Builder.playSound(Sounds.Click)
		QuestsScreen.Close()
	end)

	-- The panel: a cream block plate at the panel cell.
	local body = Builder.blockPlate({
		parent = root,
		name = "Panel",
		color = Theme.Colors.Panel,
		aspect = PANEL_ASPECT,
		rows = Builder.blockPanelRows(PANEL_H),
		quiet = true, -- one cream surface behind the text (Clean UI pass)
		position = UDim2.fromScale(0.5, Panels.Shell.Top), -- below the Scrap pill, which ends at Top; the band is inside the panel
		size = UDim2.fromScale(0.8, PANEL_H),
		anchor = Vector2.new(0.5, 0),
		zIndex = 2,
	})
	panel = body
	local top = Builder.blockTop(body)

	-- The header band: blue, the Quests icon, "To claim n" (a tap opens the tab that has something) and "Field Notes n / m" pills
	-- (refreshPills), the red X.
	header = Builder.panelHeader(body, { panelId = "Quests", panelAspect = PANEL_ASPECT, panelHeight = PANEL_H }, function()
		QuestsScreen.Close()
	end)

	-- The tabs, a row directly under the band: Field Notes (gold), Daily & Weekly (blue) and, while a season runs, Event (Codex
	-- purple). The tapped one is raised and bright, the others lower and grey; layoutTabs spaces them (applyView).
	buildTab(body, "notes", Strings.DQ_TAB_NOTES, NOTES_COLOR)
	buildTab(body, "daily", Strings.DQ_TAB_DAILY, DAILY_COLOR)
	buildTab(body, "event", Strings.DQ_TAB_EVENT, EVENT_COLOR)

	buildWhatsOn(body)

	-- The Field Notes column: a scroller whose rows refreshNotes places in canvas fractions (no list layout), so a phone keeps every
	-- row at its pixel floor and scrolls to the rest.
	local stepsFrame = Instance.new("ScrollingFrame")
	stepsFrame.Name = "Steps"
	stepsFrame.BackgroundTransparency = 1
	stepsFrame.BorderSizePixel = 0
	stepsFrame.Position = UDim2.fromScale(Theme.Margin, LIST_TOP)
	stepsFrame.Size = UDim2.fromScale(1 - Theme.Margin * 2, 1 - LIST_TOP - Theme.Margin)
	stepsFrame.ZIndex = top
	stepsFrame.ScrollingDirection = Enum.ScrollingDirection.Y
	stepsFrame.AutomaticCanvasSize = Enum.AutomaticSize.None
	stepsFrame.CanvasSize = UDim2.fromScale(0, 1 - LIST_TOP - Theme.Margin)
	stepsFrame.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	stepsFrame.ScrollBarThickness = SCROLLBAR_PX
	stepsFrame.ScrollBarImageColor3 = Theme.Colors.Trough
	stepsFrame.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	stepsFrame.Parent = body
	list = stepsFrame

	-- The done line sorts after every step row and only shows once the chain is finished.
	local done = Builder.label({
		parent = stepsFrame,
		name = "Done",
		text = Strings.QUESTS_DONE,
		textSize = Theme.TextSize.Label,
		size = UDim2.fromScale(0.9, DONE_HEIGHT),
		color = Theme.Colors.Featured,
		zIndex = 3,
	})
	done.TextWrapped = true -- two lines at the 14 px floor rather than one line cut at the edge
	if Builder.consoleOn() then
		done.TextColor3 = Theme.Console.Plum
		buildLead(stepsFrame)
	end
	done.Visible = false
	doneLabel = done

	buildDailyList(body)
	buildEventList(body)
	applyView()

	-- Server pushes: redraw whenever the quest mirror changes (cheap while closed: refresh returns early).
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh) -- a rotation or resize: the lists' pixel floors move
	end
	State.OnChanged("quests", refresh)
	State.OnChanged("season", onSeasonChanged) -- the season starts or ends, or its track's counts change
end

-- Public API -------------------------------------------------------------

function QuestsScreen.IsOpen(): boolean
	return open
end

-- The bootstrap's hook for an alien an event row paid: the server's GrantResult, to show as a Reveal (as a gift egg).
function QuestsScreen.OnGrant(callback: (Types.GrantResult) -> ())
	onGrant = callback
end

-- The reward line ("500 Scrap, 2 x Twig Lure") for a daily quest's or a promo code's reward list.
function QuestsScreen.RewardsText(rewards: { DailyQuests.Reward }): string
	return rewardsList(rewards)
end

-- Opens the panel on the tab with something to claim (Field Notes when none has), the What's on card closed to its one line, or
-- already open with its four lines when `showOn`.
local function openScreen(showOn: boolean)
	build()
	local root, body = gui, panel
	if not root or not body then
		return
	end
	if open then
		if showOn then
			setOnExpanded(true)
		end
		return
	end
	open = true
	onExpanded = showOn
	view = PanelQuiet.QuestTab(claimableTabs(), State.GetSeason() ~= nil) :: ViewName
	applyView()
	refresh()
	root.Enabled = true
	Builder.open(body)
	startOnTicker()
	if view == "daily" then
		fetchDaily()
		startTicker()
	elseif view == "event" and eventScroller then
		eventScroller.CanvasPosition = Vector2.zero -- opens at the title
	end
end

function QuestsScreen.Open()
	openScreen(false)
end

-- Opens the panel with the What's on card already open (the HUD's event chip taps here); if the panel is up, opens the card.
function QuestsScreen.OpenWhatsOn()
	openScreen(true)
end

function QuestsScreen.Close()
	if not open then
		return
	end
	open = false
	stopTicker()
	stopOnTicker()
	local root, body = gui, panel
	if root and body then
		Builder.close(body, function()
			if not open then
				root.Enabled = false
			end
		end)
	elseif root then
		root.Enabled = false
	end
end

function QuestsScreen.Toggle()
	if open then
		QuestsScreen.Close()
	else
		QuestsScreen.Open()
	end
end

return QuestsScreen
