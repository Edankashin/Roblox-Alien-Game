--!strict
-- StarterPlayerScripts.Client.UI.TutorialHint: the first eight minutes, one line at a time, as the HUD's objective line. A dark
-- block plate with a gold ink joined under the ship bar in the goal plate (top centre, UI/Hud; the numbers are data/Hud Goal) holding
-- the current tutorial step's hint (data/Tutorial, a strings key) in white outlined text and, for a counted step, a small "2/3" chip
-- on the right. A new step pops the plate and turns its face gold for data/Hud Goal.StepPopSeconds, then back to the trough; a counter
-- tick pops the chip. The plate is as wide and as tall as the hint needs to hold whole at the 14 px floor (Shared/HudStages.Objective).
-- When the server says the tutorial is over (tutorialStep past the last step) the plate shows TUT_DONE for Theme.Tween.Toast seconds
-- and then hides for good. The hint also drives the world marker (World.Waypoint) from the step's waypoint kind: the nearest node of
-- the step's material, the trainee alien the server reserved for this player, the ship, or a biome's centre. Every target is
-- re-resolved on each read, so a collected node or a caught alien hands the marker to the next one.
-- Nothing here decides anything: the step and the counter are the server's (State.GetTutorial). It also tells the HUD and the compass
-- which step the player is on (Hud.SetStage, Compass.SetStage, RadarColumn.SetStage: the staged reveal, data/Tutorial HudStages).
-- The look is block cells (UI Playbook "Screens after the HUD", Decisions B44): the objective a dark block plate at about the HUD
-- cell, the step counter a flat dark block.
-- The goal card (UI richness pass, package A; docs/vault/05-ui-design/UI-Richness-Pass.md section 5): the objective plate is its own
-- bar, as the ship bar above it is, and a plain flat card (principle 8): the dark trough, a thin navy edge, a Select-blue fill from
-- the left (a counted tutorial step: its counter over its count; a Field Notes step: the sum of its objectives' progress over the sum
-- of their counts; an uncounted step: no fill, no fake progress), the "1/3" counter chip and, on a Field Notes step, the reward chip
-- (the pixel icon and "+300" in green). After the tutorial the plate shows the current Field Notes step (Clean principle 5, one goal
-- at a time, always visible): a finished step turns it gold with "Claim", a tap on it opens Quests, a finished chain hides it for
-- good. The fill tweens (none under Reduced Motion). Nothing here decides anything; the pure rules are Shared/HudStages.
-- The loud steps (playtest 1, 2026-11-05, "unclear what to do or where to go"; data/Tutorial Script.LoudUntilStep, HudStages.Loud):
-- through them the plate takes data/Hud Goal.Loud (wider, taller, the words fitted at the Body floor with the Label ceiling) and the
-- world marker is bigger (Waypoint.Show's loud flag), so the first instruction is the biggest thing on the screen; from the next step
-- the quiet card of the Clean pass.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local ShipNeed = require(Shared:WaitForChild("ShipNeed"))
local Economy = require(Shared:WaitForChild("Economy"))
local Tutorial = require(Shared:WaitForChild("data"):WaitForChild("Tutorial"))
local StepLine = require(Shared:WaitForChild("StepLine"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local KeyMaterials = require(Shared:WaitForChild("data"):WaitForChild("KeyMaterials"))
local Quests = require(Shared:WaitForChild("data"):WaitForChild("Quests"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local HudData = require(Shared:WaitForChild("data"):WaitForChild("Hud"))
local HudStages = require(Shared:WaitForChild("HudStages"))
local Species = require(Shared:WaitForChild("data"):WaitForChild("Species"))
local Place = require(Shared:WaitForChild("Place"))
local ConsoleData = require(Shared:WaitForChild("data"):WaitForChild("ConsoleHud"))
local BriefData = require(Shared:WaitForChild("data"):WaitForChild("MissionBriefing"))
local ObjectivePlateMath = require(Shared:WaitForChild("ObjectivePlateMath"))
local FieldGuide = require(Shared:WaitForChild("FieldGuide"))
local Net = require(Shared:WaitForChild("Net"))
local Types = require(Shared:WaitForChild("types"):WaitForChild("Types"))
local OnboardingData = require(Shared:WaitForChild("data"):WaitForChild("Onboarding")) -- Round 19B onboarding (Flags.Round19B)
local OnboardingMath = require(Shared:WaitForChild("OnboardingMath"))
local ArrivalData = require(Shared:WaitForChild("data"):WaitForChild("CrashArrival"))
local CinematicMath = require(Shared:WaitForChild("CinematicMath")) -- Round 19C closeout: ObjectiveLineKey
local FieldHudMath = require(Shared:WaitForChild("FieldHudMath"))
local FieldHudData = require(Shared:WaitForChild("data"):WaitForChild("FieldHud"))
local JobsData = require(Shared:WaitForChild("data"):WaitForChild("Jobs"))
local WorldsData = require(Shared:WaitForChild("data"):WaitForChild("Worlds"))
local UserInputService = game:GetService("UserInputService")
local Builder = require(script.Parent.Builder)
local Art = require(script.Parent.Art)
local ConsoleKit = require(script.Parent.ConsoleKit)
local FieldState = require(script.Parent.FieldState)
local Hud = require(script.Parent.Hud)
local Screens = require(script.Parent.Screens)
local Compass = require(script.Parent.Compass)
local RadarColumn = require(script.Parent.RadarColumn)
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))
local State = require(script.Parent.Parent.State)
local CampRenderer = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("CampRenderer"))
local Waypoint = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("Waypoint"))

local TutorialHint = {}

local DISPLAY_ORDER = 15 -- over the HUD (10), under the modal screens (20)

-- Screen layout: the plate's place and size come from Shared/HudStages (GoalSlots, Objective) and data/Hud Goal; what is here is
-- what is inside the plate.
local CENTRE = 0.5
local TEXT_X = 0.04
local TEXT_H = 0.86 -- of the plate: the label fills it and the text scales to the lines it holds
local CHIP_H = 0.64
local CHIP_ASPECT = 2.2
local REWARD_ICON_W = 0.3 -- the reward chip's icon, of the chip (a square within it), and its text after it
local REWARD_TEXT_X = 0.36
local NOTES = -2 -- shownStep while the plate shows a Field Notes step (the tutorial's steps are 1 up, the done line -1)
local BAR_COLOR = Theme.Colors.Select
local BAR_MIN_ASPECT = 4.2 -- the ship bar above is never narrower than a chip of its height (Hud's CHIP_ASPECT): the goal slots need it

local gui: ScreenGui? = nil
local pill: Frame? = nil
local hintLabel: TextLabel? = nil
local chip: Frame? = nil
local chipLabel: TextLabel? = nil
local rewardChip: Frame? = nil
local rewardLabel: TextLabel? = nil
local rewardKey: string? = nil -- the pixel icon the reward chip shows now
local tapButton: TextButton? = nil -- over the plate while it shows a Field Notes step: a tap opens Quests
local fillValue: NumberValue? = nil -- the bar's fill, 0 to 1; its Changed moves the blue fill (tweened)
local fillTween: Tween? = nil
local notesStepId: string? = nil -- the Field Notes step the plate shows
local notesReady = false -- every objective of that step is met: the plate is gold and says Claim
local wanted = true -- the bootstrap's SetVisible (captures and reveals hide the hint)
local shownStep: number? = nil -- the step the pill currently shows; nil while nothing shows
local shownCounter: number? = nil
local finished = false -- the done message has played (or the tutorial was already over on Start)
local doneGeneration = 0 -- a done message in flight; a later refresh retires it
local goldGeneration = 0 -- a gold face in flight; a newer step restarts it and an older one's return to the trough yields
local pushedStage: number? = nil -- the step last told to the HUD and the compass
local loud = false -- the step shown is one of the loud ones (HudStages.Loud): the plate and the marker take the loud sizes

-- Visibility ---------------------------------------------------------------

-- Round 18: the console objective plate (Flags.Round18 with Flags.FieldHud) -----------------------------------------------------
-- Top right: an icon tile, a thin plum divider, the place in bold and ONE objective under it, in the cream/plum console look
-- (UI/ConsoleKit; owner board E). It replaces the navy centre banner (this module's own Hint plate stays built but hidden) and the Field
-- HUD's goal card (Hud hides its ship bar under the flag). One objective at a time, in this order: the opening line, a first-payout line,
-- the tutorial step (TUT_<n>_CONSOLE where the standard line is longer than two rows at 568x320, else the same text), the ship need,
-- then the Field Notes line. ScreenGui "ConsoleObjective" > "Plate".
local consoleOn = Flags.Round18 and Flags.FieldHud
type PlateParts = {
	gui: ScreenGui,
	holder: Frame,
	tile: Frame,
	divider: Frame,
	title: TextLabel,
	body: TextLabel,
	reason: TextLabel, -- Round 19A: the cause-and-effect line under the instruction
	chip: Frame, -- Round 19A: the Shuttle picture and "X/N" ("Ship: X of N parts" when the title leaves room), at the title row's right edge; a tap opens How to Play
	chipLabel: TextLabel,
	chipArt: Frame,
}
local r19 = consoleOn and Flags.Round19A -- Round 19A: reason lines, picture tile, ship chip, milestone explainers
local r19b = r19 and Flags.Round19B == true -- Round 19B: premise prompts, one named target, honest crew notes, the Stream Bend clue
local r19c = r19b and Flags.Round19C == true -- Round 19C: one verb (Catch), the alternative onboarding paths (retry line, nearest alien, explore line)
local C19 = OnboardingData.Round19C
local retryLine: string? = nil -- Round 19C: the encouraging line after a missed or abandoned catch, with when and on which step it showed
local retryAt = 0
local retryStep = 0
local clueWasNear = false -- Round 19C: whether the trail clue showed at the last poll
local lastGuideSig = "" -- Round 19C: the guidance (mode and name) last shown; a change re-words the plate and re-points the marker
local introFrom = 0 -- os.clock() when the premise window (re)started: which premise line shows is the time since
local catchTargetName: string? = nil -- the alien the Catch prompt names now (told by the bootstrap each poll), nil when none is in reach
local catchTargetPos: Vector3? = nil
local lastCatchAward: number? = nil -- the Scrap the latest wild catch paid (the catch award, apart from the crew's production)
local plate: PlateParts? = nil
local shipNeedLine: string? = nil -- RefreshShipNeed's line (what Hud.SetShipNeed was given)
local introUntil = 0 -- os.clock() until which the opening line shows; 0 once it is over
local payoutLine: string? = nil
local payoutUntil = 0
local plateText = "" -- what the plate shows now ("" while hidden)
local plateSig = "" -- Round 19A: line, reason, chip and picture as shown (a change re-lays the plate out)
local hintReason: string? = nil -- the reason under the current hint (Round 19A)
local payoutReason: string? = nil
local lastIndex: number? = nil -- the step before the latest refresh (milestones fire on live transitions only)
local lastDone: number? = nil -- completed ship parts before the latest modules change
local function endQuiet()
	FieldState.SetQuiet(false)
end

local arrivalModule: any = nil -- the crash arrival (World/CrashArrival), read for IsPlaying (Round 19A: the plate waits out a cinematic)

-- Round 19A: the FieldGuide card for the tutorial step on show, or nil (the existing tracker text then shows). Only maps confirmed state:
-- which stage a step is comes from data/MissionBriefing Stages, the plate count from the tutorial's own counter.
local function platesRequired(): number?
	for _, step in ipairs(Tutorial.Steps) do
		if step.trigger.kind == "collect" and step.trigger.count then
			return step.trigger.count
		end
	end
	return nil
end

-- Round 19C: one verb. The key to read for `key` (its "Catch" twin under the flag, data/Onboarding Round19C TermKeys).
local function tk(key: string): string
	return OnboardingMath.Key(r19c, key, C19.TermKeys)
end

-- Round 19C: the distance (flat) from the local character to a point, nil without a character.
local function distanceFrom(position: Vector3?): number?
	local character = game:GetService("Players").LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if position == nil or root == nil or not root:IsA("BasePart") then
		return nil
	end
	return math.sqrt((position.X - root.Position.X) ^ 2 + (position.Z - root.Position.Z) ^ 2)
end

-- Round 19C: the nearest catchable wild alien (name and distance) for the "explore before Moop" guidance, nil when none stands.
local function nearestWild(): OnboardingMath.Nearby?
	local part = Waypoint.FindNearestWild()
	local distance = if part then distanceFrom(part.Position) else nil
	local def = if part then Species.ById[tostring(part:GetAttribute("SpeciesId"))] else nil
	if part == nil or distance == nil or def == nil then
		return nil
	end
	return { name = def.name, distance = distance }
end

-- Round 19B: the guidance for a first-recruit step (data/Onboarding FirstRecruitSteps). Out of reach of every eligible alien it suggests the
-- starter species by the wreck; in reach it names the ACTUAL target and the device action. The line, the pointer's label and the button all
-- use this one name. Returns the plate line and the name, or nil off the flag and on other steps.
local function recruitGuidance(step: Tutorial.Step?): (string?, string?)
	if not r19b or step == nil or OnboardingData.FirstRecruitSteps[step.id] ~= true then
		return nil, nil
	end
	local starter = Species.ById[if step.spawn then step.spawn.species else OnboardingData.StarterSpecies]
	local kind = FieldHudMath.InputKind(UserInputService:GetLastInputType().Name)
	local ok, preferred = pcall(function()
		return (UserInputService :: any).PreferredInput
	end)
	if ok and preferred ~= nil then
		kind = FieldHudMath.InputKind((preferred :: any).Name)
	end
	local g: OnboardingMath.Guidance
	if r19c then
		-- Round 19C: Moop is named only while the trainee stands near; beyond that the nearest alien, else the explore line (no far target)
		local trainee = Waypoint.FindReservedSpawn(if step.spawn then step.spawn.species else OnboardingData.StarterSpecies)
		g = OnboardingMath.GuidanceC(catchTargetName, if starter then starter.name else "", if trainee then distanceFrom(trainee.Position) else nil, nearestWild(), kind, FieldHudData.ActionHint, C19)
	else
		g = OnboardingMath.Guidance(catchTargetName, if starter then starter.name else "", kind, FieldHudData.ActionHint)
	end
	lastGuideSig = g.mode .. ":" .. g.name
	local template = (Strings :: any)[tk(g.textKey)] :: string
	if g.action ~= nil then
		return template:format(g.action, g.name), g.name
	end
	return template:format(g.name), g.name
end

local function stepCard(): FieldGuide.Card?
	local index = shownStep
	local step = if index ~= nil and index > 0 then Tutorial.Steps[index] else nil
	local guided = recruitGuidance(step)
	if guided ~= nil then
		return { title = Strings.FG_APPROACH_TITLE, line = guided, target = "tutorialAlien" }
	end
	local stage = if step then (BriefData.Stages :: { [string]: string })[step.id] else nil
	if step == nil or stage == nil then
		return nil
	end
	local required = step.trigger.count or platesRequired()
	local owned = if step.trigger.count then shownCounter else required -- a step with no count starts once the plates are in hand
	local text: { [string]: any } = Strings :: any
	if r19c then
		text = setmetatable({ FG_APPROACH_LINE = Strings.FG_APPROACH_LINE_C }, { __index = Strings }) :: any -- one verb
	end
	return FieldGuide.Objective({ stage = stage, owned = owned, required = required }, text)
end

-- Round 19A: no plate behind a modal screen, the briefing or the arrival cinematic (a catch and a reveal hide it through SetVisible).
local function suppressed(): boolean
	if not r19 then
		return false
	end
	local ok, briefing = pcall(function()
		return require(script.Parent.MissionBriefing).IsOpen()
	end)
	local arrival = arrivalModule
	local playing = arrival ~= nil and arrival.IsPlaying ~= nil and arrival.IsPlaying() == true
	return Screens.IsAnyOpen() or (ok and briefing == true) or playing
end

-- Completed and total ship parts of the current world (the ship bar's data), nil total when the world has no parts.
local function shipCounts(): (number, number)
	if not State.Has() then
		return 0, 0
	end
	local profile = State.Get()
	local worldId = profile.world.current
	local defs = Economy.moduleDefs(worldId)
	local done = 0
	for _, def in ipairs(defs) do
		if Economy.isComplete(Economy.moduleState(profile, worldId, def.id)) then
			done += 1
		end
	end
	return done, #defs
end

-- Round 19B: premise sentence `index` for the profile's world (the part count is the world's ship modules, the next world's name is data/Worlds).
-- Round 19C closeout: a touch screen no taller than Objective.CompactTouchMaxHeightPx (a phone held sideways), where the plate holds two rows of text.
local function compactTouch(maxHeightPx: number?): boolean
	local camera = workspace.CurrentCamera
	if not camera then
		return false
	end
	local kind = FieldHudMath.InputKind(UserInputService:GetLastInputType().Name)
	local ok, preferred = pcall(function()
		return (UserInputService :: any).PreferredInput
	end)
	if ok and preferred ~= nil then
		kind = FieldHudMath.InputKind((preferred :: any).Name)
	end
	return kind == "Touch" and camera.ViewportSize.Y <= (maxHeightPx or ArrivalData.Round19C.Objective.CompactTouchMaxHeightPx)
end

local function premiseText(index: number, short: boolean?): string
	local worldId = if State.Has() then State.Get().world.current else 1
	local keys = OnboardingData.PremiseKeys
	if r19c then
		keys = { tk(keys[1]), tk(keys[2]) }
	end
	if short and index == 1 then
		-- seen 2026-12-28 at 568x320: the full first line ran to a third row and lost its last word; the short one says the same in two rows
		keys = { ArrivalData.Round19C.Objective.PremiseShortKey, keys[2] }
	end
	return OnboardingMath.PremiseText(index, Strings :: any, keys, OnboardingData.WorldShortKey, worldId, #Economy.moduleDefs(worldId), WorldsData :: any)
end

-- Round 19B: the Wreck Plate and cost reason under the plates cards: the actual plates held and the next part's price against the Scrap held.
local function costsReason(): string?
	if not State.Has() then
		return nil
	end
	local profile = State.Get()
	local def = Economy.moduleDefs(profile.world.current)[1]
	if def == nil then
		return nil
	end
	local owned = profile.inventory.keyMaterials[def.keyMaterial] or 0
	return Strings.ONB_PLATE_COSTS:format(math.min(owned, def.keyCount), def.keyCount, Builder.text("MODULE_" .. def.id), Builder.formatNumber(def.scrap))
end

-- Round 19C: near the trail's first stone and without the stamp: the clue shows as the reason under the objective (never replacing it).
local function clueNearStart(): boolean
	if not r19c or not State.Has() then
		return false
	end
	local character = game:GetService("Players").LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root == nil or not root:IsA("BasePart") then
		return false
	end
	local clue = OnboardingData.Clue
	return OnboardingMath.ClueNearStart(State.HasSeen(clue.StampKey), root.Position.X, root.Position.Z, clue.TrailStart.x, clue.TrailStart.z, clue.TrailRadius)
end

local function clueShown(): boolean
	if not r19b or not State.Has() then
		return false
	end
	local done, total = shipCounts()
	return OnboardingMath.ClueVisible(State.GetTutorial(), OnboardingData.Clue.FromStep, State.HasSeen(OnboardingData.Clue.StampKey), done, total)
end

local function plateLine(): string?
	if introUntil > 0 then
		local watchedAttr = if r19c then game:GetService("Players").LocalPlayer:GetAttribute("ArrivalWatched") else nil
		if watchedAttr == true then
			-- Round 19C closeout: the player watched the arrival (its caption said the premise), so the card shows the first action instead of repeating it.
			return (Strings :: any)[CinematicMath.ObjectiveLineKey(true, OnboardingData.PremiseKeys[1], ArrivalData.Round19C.Objective.Watched)]
		elseif watchedAttr == false then
			-- A skipped arrival never told the premise: it shows first for PremiseHoldSeconds after the arrival ended (introFrom restarts then), and only
			-- after that the first action.
			local objective = ArrivalData.Round19C.Objective
			if CinematicMath.ObjectiveKeyAt(false, os.clock() - introFrom, objective.PremiseHoldSeconds, "PREMISE", "ACTION") == "PREMISE" then
				return premiseText(1, compactTouch())
			end
			return (Strings :: any)[objective.Watched]
		end
		if r19b then
			return premiseText(OnboardingMath.PremiseIndex(os.clock() - introFrom, OnboardingData.PremiseLineSeconds, #OnboardingData.PremiseKeys), compactTouch())
		end
		return if r19 then (Strings :: any)[tk(BriefData.Premise.Line)] else Strings.ARRIVAL_GOAL_1
	end
	if retryLine ~= nil and OnboardingMath.RetryActive(retryAt, os.clock(), C19.Retry.Seconds, retryStep, (State.GetTutorial())) then
		return retryLine -- Round 19C: a missed or abandoned catch: one encouraging line, the objective under it unchanged
	end
	if payoutLine and (payoutUntil == 0 or os.clock() < payoutUntil) then
		return payoutLine
	end
	if r19 then
		local card = stepCard()
		if card then
			return card.line
		end
	end
	if shownStep ~= nil and shownStep > 0 then
		return hintLabel and hintLabel.Text or nil
	end
	if shipNeedLine then
		return shipNeedLine
	end
	if shownStep ~= nil and hintLabel then
		return hintLabel.Text -- the closing line, or the Field Notes title
	end
	return nil
end

-- Round 19A: the reason under the line plateLine() chose (a card carries its reason in its own line, so it has none), and the picture.
local function plateReason(line: string): string
	if introUntil > 0 then
		return ""
	end
	if payoutLine and line == payoutLine then
		return payoutReason or ""
	end
	if retryLine ~= nil and line == retryLine then
		return ""
	end
	local card = stepCard()
	if card and card.line == line then
		if r19b then
			if recruitGuidance(if shownStep ~= nil and shownStep > 0 then Tutorial.Steps[shownStep] else nil) ~= nil then
				return (Strings :: any)[tk("ONB_GOAL_WHY")]
			end
			if card.target == "plate" or card.target == "ship" then
				return costsReason() or ""
			end
		end
		if clueNearStart() then
			return Strings.ONB_CLUE
		end
		return ""
	end
	if clueShown() then
		return Strings.ONB_CLUE -- a voluntary clue in the tracker, never a timer or a marker
	end
	if shipNeedLine and line == shipNeedLine then
		return Strings.SHIPNEED_WHY
	end
	return hintReason or ""
end

local function plateArtKey(_line: string): string
	return BriefData.PlateFallbackArt -- the supplied shuttle on every line
end

local function plateTitle(): string
	if State.Has() then
		local id = State.Get().world.current
		if id ~= 1 then
			return Builder.text("WORLD_" .. tostring(id))
		end
	end
	return Strings.ARRIVAL_PLACE
end

-- The plate's title (Round 19A review): ONE stable goal for the whole first sequence in World 1 (every tutorial step, card and milestone),
-- so the player always sees the same goal; the step's own words go in the line. Later worlds keep the place name.
local function plateHeading(_line: string): string
	if State.Has() and State.Get().world.current == 1 then
		return Strings.PLATE_GOAL_TITLE
	end
	return plateTitle()
end

-- Sizes the plate to its words (measured at the text sizes below) and lays its parts out: the objective takes one row when it fits the
-- plate's widest allowance and two rows when it does not. Everything is a Scale of the screen or of the plate.
local function computePlate19(parts: PlateParts, screen: Vector2, withReason: boolean): (ObjectivePlateMath.Layout, number, number, string, string)
	local data = ConsoleData.Plate
	local font = Theme.Font
	local huge = Vector2.new(10000, 10000)
	local titlePx, bodyPx, _ = ObjectivePlateMath.Sizes(data, screen.Y)
	local titleLine = titlePx * data.LineGap
	local hasReason = withReason and parts.reason.Text ~= ""
	local iconSide = titleLine * 0.78
	local chipPad = bodyPx * BriefData.Plate.ChipPadShare
	local chipGap = bodyPx * BriefData.Plate.ChipGapShare
	local done, total = shipCounts()
	local fullText = Strings.PLATE_SHIP_FULL:format(done, total)
	local shortText = Strings.PLATE_SHIP_SHORT:format(done, total)
	local function chipWidth(text: string): number
		return 2 * chipPad + iconSide + chipGap + TextService:GetTextSize(text, bodyPx, font, huge).X + 2
	end
	local hasChip = total > 0
	local layout = ObjectivePlateMath.Compute({
		plate = data,
		lipShare = ConsoleData.Panel.LipShare,
		screenW = screen.X,
		screenH = screen.Y,
		titleW = TextService:GetTextSize(parts.title.Text, titlePx, font, huge).X + 2,
		bodyW = TextService:GetTextSize(parts.body.Text, bodyPx, font, huge).X + 2,
		reasonW = if hasReason then TextService:GetTextSize(parts.reason.Text, bodyPx, font, huge).X + 2 else 0,
		chipFullW = if hasChip then chipWidth(fullText) else 0,
		chipShortW = if hasChip then chipWidth(shortText) else 0,
		chipTinyW = if hasChip then 2 * chipPad + TextService:GetTextSize(shortText, bodyPx, font, huge).X + 2 else nil,
		chipGap = chipGap,
		rowsH = function(width: number): (number, number)
			local bodyH = math.min(TextService:GetTextSize(parts.body.Text, bodyPx, font, Vector2.new(width, 10000)).Y, 2 * bodyPx * 1.2) -- Round 19C: at most two lines; the rest truncates
			local reasonH = if hasReason then TextService:GetTextSize(parts.reason.Text, bodyPx, font, Vector2.new(width, 10000)).Y else 0
			return bodyH, reasonH
		end,
	})
	return layout, iconSide, chipPad, fullText, shortText
end

local function layoutPlate19(parts: PlateParts)
	local screen = parts.gui.AbsoluteSize
	local data = ConsoleData.Plate
	local hasReason = parts.reason.Text ~= ""
	local layout, iconSide, chipPad, fullText, shortText = computePlate19(parts, screen, true)
	if hasReason and r19c then
		-- Round 19C closeout: on a phone-sized touch screen the plate is two rows at most (title and instruction); the reason line is dropped.
		local objective = ArrivalData.Round19C.Objective
		local kind = FieldHudMath.InputKind(UserInputService:GetLastInputType().Name)
		local ok, preferred = pcall(function()
			return (UserInputService :: any).PreferredInput
		end)
		if ok and preferred ~= nil then
			kind = FieldHudMath.InputKind((preferred :: any).Name)
		end
		local compact = kind == "Touch" and screen.Y <= objective.CompactTouchMaxHeightPx
		local lineH = math.max(layout.bodyPx, 1)
		local bodyRows = math.max(1, math.floor(layout.body.h / (lineH * 1.05) + 0.5))
		local reasonRows = math.max(1, math.floor(layout.reason.h / (lineH * 1.05) + 0.5))
		if not CinematicMath.PlateShowsReason(compact, 1, bodyRows, reasonRows, objective.MaxRows) then
			hasReason = false
			layout, iconSide, chipPad, fullText, shortText = computePlate19(parts, screen, false)
		end
	end
	if hasReason and layout.holder.h > screen.Y * BriefData.Plate.MaxHeightShare then
		-- the reason would make the plate too tall for a short screen: the instruction alone shows (every shipped line fits, tests/MissionBriefing.spec)
		hasReason = false
		layout, iconSide, chipPad, fullText, shortText = computePlate19(parts, screen, false)
	end
	local chipGap = layout.bodyPx * BriefData.Plate.ChipGapShare
	local w, h = layout.holder.w, layout.holder.h
	local function place(object: GuiObject, rect: ObjectivePlateMath.Rect)
		object.Position = UDim2.fromScale(rect.x / w, rect.y / h)
		object.Size = UDim2.fromScale(rect.w / w, rect.h / h)
	end
	parts.holder.AnchorPoint = Vector2.new(1, 0)
	parts.holder.Position = UDim2.fromScale(data.Right, data.Top)
	parts.holder.Size = UDim2.fromScale(w / screen.X, h / screen.Y)
	local objects: { GuiObject } = { parts.tile, parts.title, parts.body, parts.reason }
	for _, object in ipairs(objects) do
		object.AnchorPoint = Vector2.zero
	end
	parts.divider.Visible = false -- one square icon slot, no nested tile and no divider
	place(parts.tile, layout.icon)
	place(parts.title, layout.title)
	place(parts.body, layout.body)
	place(parts.reason, layout.reason)
	parts.reason.Visible = hasReason
	parts.title.TextSize = layout.titlePx
	parts.body.TextSize = layout.bodyPx
	parts.reason.TextSize = layout.bodyPx
	parts.chipLabel.TextSize = layout.bodyPx
	parts.chipLabel.Text = if layout.chipMode == "full" then fullText else shortText
	local chipRect = layout.chip
	parts.chip.Visible = chipRect ~= nil
	if chipRect then
		place(parts.chip, chipRect)
		local cw, ch = chipRect.w, chipRect.h
		local tiny = layout.chipMode == "tiny" -- no picture: "X/N" alone when the title takes the room
		parts.chipArt.Visible = not tiny
		parts.chipArt.Position = UDim2.fromScale(chipPad / cw, (ch - iconSide) / 2 / ch)
		parts.chipArt.Size = UDim2.fromScale(iconSide / cw, iconSide / ch)
		local textX = if tiny then chipPad else chipPad + iconSide + chipGap
		parts.chipLabel.Position = UDim2.fromScale(textX / cw, 0)
		parts.chipLabel.Size = UDim2.fromScale((cw - textX - chipPad) / cw, 1)
	end
end

local function layoutPlate()
	local parts = plate
	if not parts then
		return
	end
	local screen = parts.gui.AbsoluteSize
	if screen.X <= 0 or screen.Y <= 0 then
		return
	end
	if r19 then
		layoutPlate19(parts)
		return
	end
	local data = ConsoleData.Plate
	local titlePx = math.clamp(math.floor(screen.Y * data.TitlePx), data.TitleMinPx, data.TitleMaxPx)
	local bodyPx = math.clamp(math.floor(screen.Y * data.BodyPx), data.BodyMinPx, data.BodyMaxPx)
	local pad = math.max(data.PadMinPx, math.floor(screen.Y * data.PadPx))
	local huge = Vector2.new(10000, 10000)
	local font = Theme.Font
	local titleW = TextService:GetTextSize(parts.title.Text, titlePx, font, huge).X
	local bodyW = TextService:GetTextSize(parts.body.Text, bodyPx, font, huge).X
	local maxW = screen.X * data.MaxWidth
	local tileGuess = titlePx * data.LineGap + bodyPx * data.LineGap + 2 * pad
	local fixed = 4 * pad + data.DividerWidthPx
	local avail = math.max(titleW, maxW - tileGuess - fixed)
	local textW = math.max(titleW, math.min(bodyW, avail)) + 2
	local bodyH = math.min(TextService:GetTextSize(parts.body.Text, bodyPx, font, Vector2.new(textW, 10000)).Y, 2 * bodyPx * data.LineGap) -- Round 19C: at most two lines; the rest truncates
	local height = 2 * pad + titlePx * data.LineGap + bodyH
	local tile = height - 2 * pad
	local width = math.min(maxW, math.max(screen.X * data.MinWidth, fixed + tile + textW))
	textW = width - fixed - tile
	parts.holder.AnchorPoint = Vector2.new(1, 0)
	parts.holder.Position = UDim2.fromScale(data.Right, data.Top)
	parts.holder.Size = UDim2.fromScale(width / screen.X, height / screen.Y)
	local faceH = height * (1 - ConsoleData.Panel.LipShare)
	parts.tile.Position = UDim2.fromScale(pad / width, (faceH / 2) / height)
	parts.tile.Size = UDim2.fromScale(tile / width, tile / height)
	parts.divider.Position = UDim2.fromScale((2 * pad + tile) / width, (faceH / 2) / height)
	parts.divider.Size = UDim2.fromScale(data.DividerWidthPx / width, (faceH - 2 * pad) / height)
	local textX = (3 * pad + tile + data.DividerWidthPx) / width
	parts.title.AnchorPoint = Vector2.new(0, 0.5)
	parts.title.Position = UDim2.fromScale(textX, (pad + titlePx * data.LineGap / 2) / height)
	parts.title.Size = UDim2.fromScale(textW / width, titlePx * data.LineGap / height)
	parts.title.TextSize = titlePx
	parts.body.AnchorPoint = Vector2.new(0, 0)
	parts.body.Position = UDim2.fromScale(textX, (pad + titlePx * data.LineGap) / height)
	parts.body.Size = UDim2.fromScale(textW / width, bodyH / height)
	parts.body.TextSize = bodyPx
	parts.body.TextTruncate = Enum.TextTruncate.AtEnd
end

local function buildPlate()
	if plate then
		return
	end
	local root = Builder.screen("ConsoleObjective", ConsoleData.DisplayOrder)
	root.Enabled = false
	local holder = ConsoleKit.panel({ parent = root, name = "Plate", size = UDim2.fromScale(0.3, 0.15), zIndex = 2 })
	local face = holder:FindFirstChild("Face") :: Frame
	local tile = Builder.frame({
		parent = holder,
		name = "Tile",
		color = Theme.Console.CreamShade,
		corner = 10,
		stroke = 2,
		strokeColor = Theme.Console.Plum,
		zIndex = 5,
	})
	ConsoleKit.sproutIcon(tile)
	local divider = Builder.frame({ parent = holder, name = "Divider", anchor = Vector2.new(0, 0.5), color = Theme.Console.Plum, zIndex = 5 })
	local title = ConsoleKit.text({ parent = holder, name = "Place", text = Strings.ARRIVAL_PLACE, px = 18, xAlign = Enum.TextXAlignment.Left, zIndex = 5 })
	title.TextWrapped = false
	local body = ConsoleKit.text({ parent = holder, name = "Objective", text = "", px = 14, xAlign = Enum.TextXAlignment.Left, zIndex = 5 })
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.TextColor3 = Theme.Console.Ink
	local _ = face
	if r19 then
		-- Round 19A: the tile is the ONE square icon slot: no fill, no outline (the picture carries its own edge), no sprout under it
		tile.BackgroundTransparency = 1
		local tileStroke = tile:FindFirstChildOfClass("UIStroke")
		if tileStroke then
			tileStroke.Enabled = false
		end
	end
	-- Round 19A: the reason row, and the ship chip (a mint pill with the Shuttle picture and "X/N"; tapping it opens How to Play).
	local reason = ConsoleKit.text({ parent = holder, name = "Reason", text = "", px = 14, xAlign = Enum.TextXAlignment.Left, zIndex = 5 })
	reason.TextYAlignment = Enum.TextYAlignment.Top
	reason.TextColor3 = Theme.Console.PlumSoft
	reason.Visible = false
	local chip = Builder.frame({ parent = holder, name = "ShipChip", color = Theme.Console.MintLight, corner = 12, stroke = 2, strokeColor = Theme.Console.Plum, zIndex = 5 })
	chip.Visible = false
	local chipArt = Builder.frame({ parent = chip, name = "ChipArt", zIndex = 6 })
	local chipLabel = ConsoleKit.text({ parent = chip, name = "ChipText", text = "", px = 14, xAlign = Enum.TextXAlignment.Left, color = Theme.Console.Ink, zIndex = 6 })
	chipLabel.TextWrapped = false
	if r19 then
		local help = Instance.new("TextButton")
		help.Name = "Help"
		help.AutoButtonColor = false
		help.Text = ""
		help.BackgroundTransparency = 1
		help.BorderSizePixel = 0
		help.Size = UDim2.fromScale(1, 1)
		help.ZIndex = 9
		help.Parent = holder -- the whole plate is the tap target: the chip alone measured 32 by 17 px at 568x320, far under a 44 px touch target (Studio 2026-12-26)
		help.Activated:Connect(function()
			Builder.playSound(Sounds.Click)
			Screens.Open("HowTo") -- the chip opens How to Play at page 1 (UI/HowToPlayScreen)
		end)
		Art.label(chipArt, "Shuttle", UDim2.fromScale(1, 1))
	end
	plate = { gui = root, holder = holder, tile = tile, divider = divider, title = title, body = body, reason = reason, chip = chip, chipLabel = chipLabel, chipArt = chipArt }
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutPlate)
end

-- Round 19A: the icon slot shows the plate's picture (Art, the Shuttle), else the drawn sprout; the picture fills the square, aspect kept.
local function setTileArt(parts: PlateParts, key: string)
	local old = parts.tile:FindFirstChild("TileArt")
	if old then
		old:Destroy()
	end
	local sprout = parts.tile:FindFirstChild("Sprout")
	local has = Art.Has(key)
	if sprout and sprout:IsA("GuiObject") then
		sprout.Visible = not has
	end
	if has then
		local inset = if r19 then 0 else ConsoleData.Plate.TilePad
		local picture = Art.label(parts.tile, key, UDim2.fromScale(1 - 2 * inset, 1 - 2 * inset), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
		picture.Name = "TileArt"
		picture.ZIndex = 6
	end
end

local syncPlate: () -> ()

-- Brings the plate in step with the state: the line it shows now, visible or hidden. A new line pops the plate.
function syncPlate()
	local parts = plate
	if not parts then
		return
	end
	local line = if wanted and not suppressed() then plateLine() else nil
	if line == nil or line == "" then
		parts.gui.Enabled = false
		plateText = ""
		plateSig = ""
		return
	end
	local reason = if r19 then plateReason(line) else ""
	local artKey = if r19 then plateArtKey(line) else ""
	local done, total = 0, 0
	if r19 then
		done, total = shipCounts()
	end
	local heading = if r19 then plateHeading(line) else ""
	local sig = ("%s|%s|%s|%s|%d/%d"):format(heading, line, reason, artKey, done, total)
	if r19 and sig ~= plateSig then
		plateSig = sig
		parts.title.Text = heading
		parts.body.Text = line
		parts.reason.Text = reason
		setTileArt(parts, artKey)
		layoutPlate()
		if line ~= plateText and not Prefs.ReducedMotion() then
			Builder.pop(parts.holder, 1.06)
		end
		plateText = line
	elseif not r19 and line ~= plateText then
		plateText = line
		parts.title.Text = plateTitle()
		parts.body.Text = line
		layoutPlate()
		if not Prefs.ReducedMotion() then
			Builder.pop(parts.holder, 1.06)
		end
	end
	parts.gui.Enabled = true
	if r19 and payoutLine and payoutUntil == 0 then
		-- a milestone's clock starts when the plate is first up (it may have waited behind a catch or a card)
		local seconds = BriefData.Milestones.Seconds
		payoutUntil = os.clock() + seconds
		task.delay(seconds + 0.1, function()
			if payoutLine and os.clock() >= payoutUntil then
				payoutLine, payoutReason, payoutUntil = nil, nil, 0
				syncPlate()
			end
		end)
	end
end

-- The first server-confirmed crew payout (the camp worker's signal): "<Name> is earning Scrap for repairs." for a while, then the usual
-- objective. Public hook: TutorialHint.SetFirstPayout(name); bootstrap or the camp code calls it when the first payout arrives.
-- Round 19A milestone explainers (data/MissionBriefing Milestones): a plate line plus its reason, once per profile (profile.seen, saved by
-- the server's MarkSeen), for Milestones.Seconds from the moment the plate is up. Extends the payout line above rather than a new popup.
local function showMilestone(id: string, line: string, _art: string, why: string?) -- the picture is the plate's one Shuttle now; the parameter stays for the callers
	local def = (BriefData.Milestones :: any)[id]
	if not r19 or def == nil or State.HasSeen(def.seen) then
		return false
	end
	State.MarkSeen(def.seen)
	task.spawn(function()
		pcall(function()
			Net.func("MarkSeen"):InvokeServer(def.seen)
		end)
	end)
	payoutLine = line
	payoutReason = why or (Strings :: any)[def.why]
	payoutUntil = 0 -- starts when the plate shows it (syncPlate)
	syncPlate()
	return true
end

local function showPayout(name: string)
	endQuiet()
	if r19 then
		if not showMilestone("Scrap", Strings.MS_SCRAP:format(name), "Scrap") then
			payoutLine = nil
		end
		return
	end
	payoutLine = Strings.CONSOLE_PAYOUT:format(name)
	payoutUntil = os.clock() + ConsoleData.Intro.Seconds * 2
	syncPlate()
	task.delay(ConsoleData.Intro.Seconds * 2 + 0.1, syncPlate)
end

-- The opening line: "Your ship needs repairs." (Round 19A: the premise sentence) for Intro.Seconds after spawn on a fresh profile (and after the crash arrival ends, if one
-- plays), then the objective lines take over. UI/ConsoleKit users: nothing here is persisted.
local function startIntro()
	if State.Has() and State.GetTutorial() <= 3 and ConsoleData.QuietUntilCrew then
		-- the first sequence: unrelated notices wait until the first crew assignment completes (the payout hook, the Hull Frame step, or the cap)
		FieldState.SetQuiet(true)
		task.delay(ConsoleData.QuietCapSeconds, endQuiet)
	end
	if not State.Has() or State.GetTutorial() > 1 then
		return
	end
	-- Round 19A: the opening line is the premise ("Your ship crashed. Recruit aliens to repair it and fly to the next world."), held for
	-- Premise.Seconds from the moment control is handed over: it waits out the arrival, and the briefing (open or about to open) too.
	local seconds = if r19b then OnboardingData.PremiseLineSeconds * #OnboardingData.PremiseKeys elseif r19 then BriefData.Premise.Seconds else ConsoleData.Intro.Seconds
	introUntil = os.clock() + seconds
	introFrom = os.clock()
	local arrival: any = nil
	pcall(function()
		local world = script.Parent.Parent:FindFirstChild("World")
		local module = if world then world:FindFirstChild("CrashArrival") else nil
		if module and module:IsA("ModuleScript") then
			arrival = (require :: any)(module)
		end
	end)
	arrivalModule = arrival
	if arrival and arrival.Ended then
		arrival.Ended:Connect(function()
			if introUntil > 0 then
				introUntil = os.clock() + seconds
				introFrom = os.clock()
			end
		end)
	end
	local function briefingOpen(): boolean
		if not r19 then
			return false
		end
		local ok, open = pcall(function()
			return require(script.Parent.MissionBriefing).IsOpen()
		end)
		return ok and open == true
	end
	task.spawn(function()
		while introUntil > 0 do
			task.wait(ConsoleData.Intro.PollSeconds)
			local playing = arrival ~= nil and arrival.IsPlaying ~= nil and arrival.IsPlaying() == true
			if playing or briefingOpen() then
				introUntil = math.max(introUntil, os.clock() + seconds)
				introFrom = os.clock() -- the premise starts from its first line once control is handed over
			elseif os.clock() >= introUntil then
				introUntil = 0
				syncPlate()
			elseif r19b then
				syncPlate() -- the second premise line follows the first
			end
		end
	end)
end


local function applyVisible()
	local root = gui
	if consoleOn then
		if root then
			root.Enabled = false -- the standard centre plate stays built and hidden; the console plate says it
		end
		syncPlate()
		return
	end
	if root then
		root.Enabled = wanted and shownStep ~= nil
	end
end

-- Waypoint targets -----------------------------------------------------------

local function floorTop(): number
	return Waypoint.FloorTop() or Place.Layout().FloorThickness / 2
end

local function nodePosition(materialId: string): Vector3?
	local part = Waypoint.FindNearestNode(materialId)
	return if part then part.Position else nil
end

local function spawnPosition(species: string): Vector3?
	local part = Waypoint.FindReservedSpawn(species)
	return if part then part.Position else nil
end

-- Points the marker at the step's target, or clears it for a step without one (and while hidden).
local function applyWaypoint(step: Tutorial.Step?)
	if not wanted or finished or not step or step.waypoint == "none" then
		Waypoint.Clear()
		return
	end
	local kind = step.waypoint
	if kind == "node" then
		local materialId = step.waypointTarget or ""
		Waypoint.Show(function()
			return nodePosition(materialId)
		end, Strings.WAYPOINT_node:format(Builder.text("MATERIAL_" .. materialId)), loud)
	elseif kind == "spawn" and recruitGuidance(step) ~= nil then
		-- Round 19B: the pointer takes the guidance's name. In reach it marks that very alien; out of reach it marks the wreck's trainee, else
		-- the nearest wild alien, and the label stays the starter species.
		local _, name = recruitGuidance(step)
		local species = if step.spawn then step.spawn.species else (step.trigger.species or "")
		Waypoint.Show(function()
			local at = catchTargetPos
			if catchTargetName ~= nil and at ~= nil then
				return at
			end
			local trainee = spawnPosition(species)
			if r19c then
				-- Round 19C: the pointer follows the guidance: Moop while it stands near, else the nearest alien, else back toward Moop
				local away = if trainee then distanceFrom(trainee) else nil
				if trainee and away ~= nil and away <= C19.StarterRadius then
					return trainee
				end
				local wildPart = Waypoint.FindNearestWild()
				if wildPart then
					return wildPart.Position
				end
				return trainee
			end
			if trainee then
				return trainee
			end
			local part = Waypoint.FindNearestWild()
			return if part then part.Position else nil
		end, Strings.WAYPOINT_spawn:format(name or ""), loud)
	elseif kind == "spawn" then
		local species = if step.spawn then step.spawn.species else (step.trigger.species or "")
		local def = Species.ById[species]
		Waypoint.Show(function()
			return spawnPosition(species)
		end, Strings.WAYPOINT_spawn:format(if def then def.name else species), loud)
	elseif kind == "wild" then
		Waypoint.Show(function()
			local part = Waypoint.FindNearestWild()
			return if part then part.Position else nil
		end, Strings.WAYPOINT_wild, loud)
	elseif kind == "ship" then
		Waypoint.Show(function()
			return CampRenderer.ShipPosition()
		end, Strings.WAYPOINT_ship, loud)
	elseif kind == "biome" then
		local name = step.waypointTarget or ""
		local region = Place.Layout().Regions[name]
		if not region then
			Waypoint.Clear()
			return
		end
		Waypoint.Show(function()
			return Vector3.new(region.x, floorTop(), region.z)
		end, Strings.WAYPOINT_biome:format(Builder.text("BIOME_" .. name)), loud)
	else
		Waypoint.Clear()
	end
end

-- Objective line ---------------------------------------------------------------------

-- The screen's size in pixels: the gui's (it ignores the inset, so it is the whole viewport), else the camera's.
local function screenSize(): Vector2
	local root = gui
	if root and root.AbsoluteSize.X > 0 and root.AbsoluteSize.Y > 0 then
		return root.AbsoluteSize
	end
	local camera = workspace.CurrentCamera
	return if camera then camera.ViewportSize else Vector2.new(16, 9)
end

-- Sizes and places the plate for the hint it holds now: as many lines and as wide as the text needs to stay whole at the 14 px floor,
-- under the ship bar's slot (Shared/HudStages). Cheap, and called on every new line, every counter change and every resize.
local function layout()
	local frame, text, counterChip = pill, hintLabel, chip
	if not frame or not text or not counterChip then
		return
	end
	local screen = screenSize()
	local counted = counterChip.Visible
	local rewardPlate = rewardChip
	local rewarded = rewardPlate ~= nil and rewardPlate.Visible
	local slots = HudStages.GoalSlots(screen.X, screen.Y, BAR_MIN_ASPECT)
	local floorPx = if loud then HudData.Goal.Loud.TextPx else Theme.TextSize.Min
	local goal = HudStages.Objective(utf8.len(text.Text) or #text.Text, counted, screen.X, screen.Y, floorPx, rewarded, loud)
	-- The words' ceiling: Label through the loud steps, Body otherwise (Builder.label's constraint; the floor stays Min).
	local sizes = text:FindFirstChildOfClass("UITextSizeConstraint")
	if sizes then
		Builder.setTextCap(sizes, if loud then Theme.TextSize.Label else Theme.TextSize.Body)
	end
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.fromScale(CENTRE, slots.lineTop)
	frame.Size = UDim2.fromScale(goal.width, goal.height)
	local shares = HudStages.GoalShares(counted, rewarded)
	text.Position = UDim2.fromScale(TEXT_X, 0.5)
	text.Size = UDim2.fromScale(shares.text - TEXT_X, TEXT_H)
	local right = HudData.Goal.ChipRight
	if rewardPlate and rewarded then
		rewardPlate.Position = UDim2.fromScale(right, 0.5)
		rewardPlate.Size = UDim2.fromScale(shares.reward, CHIP_H)
		right -= shares.reward + HudData.Goal.ChipGap
	end
	counterChip.Position = UDim2.fromScale(right, 0.5)
	counterChip.Size = UDim2.fromScale(shares.counter, CHIP_H)
end

local function build()
	if gui then
		return
	end
	local root = Builder.screen("Tutorial", DISPLAY_ORDER)
	root.Enabled = false
	gui = root
	if consoleOn then
		buildPlate()
	end

	-- A plain flat dark block with a thin navy edge (principle 8: a card read, not pressed), fitted to whatever box layout() gives it;
	-- the blue fill is its own bar.
	local frame = Builder.blockPlate({
		parent = root,
		name = "Hint",
		color = Theme.Block.Trough,
		ink = Theme.Colors.Outline,
		cells = false,
		position = UDim2.fromScale(CENTRE, HudData.Goal.Top + HudData.Goal.ShipHeight + HudData.Goal.LineGap),
		size = UDim2.fromScale(HudData.Goal.Width, HudData.Goal.LineHeight),
		anchor = Vector2.new(0.5, 0),
	})
	frame.Visible = false
	pill = frame
	local top = Builder.blockTop(frame)
	local setFill = Builder.blockBar(frame, BAR_COLOR)
	local value = Instance.new("NumberValue")
	value.Name = "Fill"
	value.Parent = frame
	value.Changed:Connect(setFill)
	fillValue = value

	hintLabel = Builder.label({
		parent = frame,
		name = "Text",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(TEXT_X, 0.5),
		size = UDim2.fromScale(HudData.Goal.TextShare - TEXT_X, TEXT_H),
		anchor = Vector2.new(0, 0.5),
		zIndex = top,
	})

	local counter = Builder.blockPlate({
		parent = frame,
		name = "Progress",
		color = Builder.darker(Theme.Block.Trough),
		aspect = CHIP_ASPECT,
		rows = Theme.Block.MinRows,
		cells = false,
		position = UDim2.fromScale(HudData.Goal.ChipRight, 0.5),
		size = UDim2.fromScale(HudData.Goal.CounterWide, CHIP_H),
		anchor = Vector2.new(1, 0.5),
		zIndex = top,
	})
	counter.Visible = false
	chip = counter
	chipLabel = Builder.label({
		parent = counter,
		name = "Text",
		text = Strings.TUT_PROGRESS:format(0, 0),
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.86, 0.78),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(counter),
	})

	-- The reward chip, left of the counter's place at the right edge: the reward's pixel icon and "+300" in green outlined text.
	local reward = Builder.blockPlate({
		parent = frame,
		name = "Reward",
		color = Builder.darker(Theme.Block.Trough),
		aspect = HudData.Goal.RewardAspect,
		rows = Theme.Block.MinRows,
		cells = false,
		position = UDim2.fromScale(HudData.Goal.ChipRight, 0.5),
		size = UDim2.fromScale(HudData.Goal.RewardShare, CHIP_H),
		anchor = Vector2.new(1, 0.5),
		zIndex = top,
	})
	reward.Visible = false
	rewardChip = reward
	local rewardText = Builder.label({
		parent = reward,
		name = "Text",
		text = "",
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Confirm,
		position = UDim2.fromScale(REWARD_TEXT_X, 0.5),
		size = UDim2.fromScale(1 - REWARD_TEXT_X - 0.04, 0.78),
		anchor = Vector2.new(0, 0.5),
		xAlign = Enum.TextXAlignment.Left,
		zIndex = Builder.blockTop(reward),
	})
	-- Round 14: the amount must never clip ("+800" read "+80" on a phone, "+2,000" read "+2,"). The chip is short, so its text may
	-- shrink under the usual floor instead of losing digits.
	rewardLabel = rewardText
	local rewardSizes = rewardText:FindFirstChildOfClass("UITextSizeConstraint")
	if rewardSizes then
		rewardSizes.MinTextSize = 1
	end
	-- The count beside it, for the same reason (at 568x320 "0/10" read "0/1").
	local countText = chipLabel
	local countSizes = if countText then countText:FindFirstChildOfClass("UITextSizeConstraint") else nil
	if countSizes then
		countSizes.MinTextSize = 1
	end

	-- The tap area over the plate while it shows a Field Notes step: a tap opens Quests.
	local tap = Instance.new("TextButton")
	tap.Name = "Tap"
	tap.AutoButtonColor = false
	tap.Text = ""
	tap.BorderSizePixel = 0
	tap.BackgroundTransparency = 1
	tap.Size = UDim2.fromScale(1, 1)
	tap.ZIndex = top + 6
	tap.Visible = false
	tap.Parent = frame
	Builder.growTap(tap, 0)
	tap.Activated:Connect(function()
		if Flags.FieldHud and Screens.IsAnyOpen() then
			return -- Round 16: a tap on the plate behind an open panel closed that panel (the Ship panel "closing by itself")
		end
		Builder.playSound(Sounds.Click)
		Screens.Open("Quests")
	end)
	tapButton = tap
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	layout()
end

-- The bar -----------------------------------------------------------------------

-- Moves the blue fill to `p` (nil: an uncounted step, an empty trough). `animate` tweens it over Theme.Tween.Open; a new step, and
-- Reduced Motion, jump.
local function setFraction(p: number?, animate: boolean)
	local value = fillValue
	if not value then
		return
	end
	local target = p or 0
	local running = fillTween
	if running then
		running:Cancel()
		fillTween = nil
	end
	if animate and not Prefs.ReducedMotion() and value.Value ~= target then
		local tween = TweenService:Create(value, TweenInfo.new(Theme.Tween.Open, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = target })
		fillTween = tween
		tween:Play()
	else
		value.Value = target
	end
end

-- Shows the reward chip for a Field Notes step's first picture reward, or hides it (a tutorial step, or a step that pays gear, an
-- item or an alien). The icon is rebuilt only when its key changes.
local function setReward(step: Quests.Step?)
	local plate, label = rewardChip, rewardLabel
	if not plate or not label then
		return
	end
	local reward = if step then HudStages.GoalReward(step.rewards :: any) else nil
	if not reward then
		plate.Visible = false
		return
	end
	if rewardKey ~= reward.key then
		rewardKey = reward.key
		local old = plate:FindFirstChild("Icon")
		if old then
			old:Destroy()
		end
		Builder.blockIcon({
			parent = plate,
			name = "Icon",
			key = reward.key,
			position = UDim2.fromScale(0.04, 0.5),
			size = UDim2.fromScale(REWARD_ICON_W, 0.8),
			anchor = Vector2.new(0, 0.5),
			zIndex = Builder.blockTop(plate),
		})
	end
	label.Text = Strings.GOAL_REWARD:format(Builder.formatNumber(reward.amount))
	plate.Visible = true
end

-- Fills the chip for a counted step (counter/count) or hides it; the layout then gives the text the room. The bar's fill follows
-- the counter (an uncounted step: an empty trough); `animate` is for a counter that ticked, a new step jumps.
local function setProgress(step: Tutorial.Step?, counter: number, animate: boolean)
	local counterChip, text, label = chip, hintLabel, chipLabel
	if not counterChip or not text or not label then
		return
	end
	local count = if step then step.trigger.count else nil
	if count and count > 0 then
		label.Text = Strings.TUT_PROGRESS:format(math.clamp(counter, 0, count), count)
		counterChip.Visible = true
		setFraction(HudStages.Fraction(counter, count), animate)
	else
		counterChip.Visible = false
		setFraction(nil, animate)
	end
	setReward(nil)
	layout()
end

-- A new line: the plate scales in (Builder.open) and its face is gold for StepPopSeconds, then the dark trough again (the gold stays
-- while a Field Notes step is ready to claim); the text pops. Reduced Motion keeps the gold (it is the message, "something
-- changed") and drops the scale and the pop.
local function present()
	local frame, text = pill, hintLabel
	if not frame or not text then
		return
	end
	goldGeneration += 1
	local mine = goldGeneration
	Builder.setBlockColor(frame, Theme.Colors.Featured)
	if not Prefs.ReducedMotion() then
		Builder.open(frame)
		Builder.pop(text, 1.15)
	else
		frame.Visible = true
	end
	task.delay(HudData.Goal.StepPopSeconds, function()
		if goldGeneration == mine and not (shownStep == NOTES and notesReady) then
			Builder.setBlockColor(frame, Theme.Block.Trough, TweenInfo.new(Theme.Tween.Open))
		end
	end)
end

-- The console plate's line for a step. A step that counts catches says how many are LEFT ("Catch 3 more aliens" stayed up after a catch,
-- playthrough 2026-12-28); any other step has its one fixed line.
local function stepLine(step: Tutorial.Step, counter: number): string
	return StepLine.Text(step, counter, Strings :: any)
end

local function showStep(step: Tutorial.Step, index: number, counter: number)
	local text = hintLabel
	if not text then
		return
	end
	doneGeneration += 1 -- a done message that was playing yields to a live step
	notesStepId = nil
	notesReady = false
	if tapButton then
		tapButton.Visible = false
	end
	-- Round 15: with the Field UI on, a step may have a clearer line under "<key>_FIELD" (found by playing from a fresh save).
	local fieldHint = if Flags.FieldHud then (Strings :: any)[step.hint .. "_FIELD"] else nil
	text.Text = if typeof(fieldHint) == "string" then fieldHint else Builder.text(step.hint)
	if consoleOn then
		local consoleHint = (Strings :: any)[step.hint .. "_CONSOLE"]
		if typeof(consoleHint) == "string" then
			text.Text = consoleHint
		end
	end
	hintReason = nil
	if r19 and step.line19 then
		text.Text = stepLine(step, counter)
		hintReason = if step.why then (Strings :: any)[step.why] else nil
	end
	loud = HudStages.Loud(index, false)
	setProgress(step, counter, false)
	local stepChanged = shownStep ~= index
	shownStep = index
	shownCounter = counter
	applyVisible()
	if stepChanged then
		present()
		applyWaypoint(step)
	end
end

local function tickCounter(step: Tutorial.Step, counter: number)
	if shownCounter == counter then
		return
	end
	shownCounter = counter
	local text = hintLabel
	if r19 and step.line19 and text then
		text.Text = stepLine(step, counter)
	end
	setProgress(step, counter, true)
	local counterChip = chip
	if counterChip and counterChip.Visible then
		Builder.pop(counterChip)
	end
end

-- Field Notes after the tutorial -----------------------------------------------------------

-- The current world's Field Notes step with its progress (the sums the bar and the counter show), or nil when the world has no chain
-- or the chain is done.
local function currentNotes(): (Quests.Step?, number, number)
	if not State.Has() then
		return nil, 0, 0
	end
	local profile = State.Get()
	local world = profile.world.current
	local chain = Quests.FieldNotes[world]
	if not chain then
		return nil, 0, 0
	end
	local step = chain[profile.quests.fieldNotes[tostring(world)] or 1]
	if not step then
		return nil, 0, 0
	end
	local have, need = HudStages.NotesProgress(step.objectives :: any, profile.quests.progress)
	return step, have, need
end

-- Shows the current Field Notes step on the plate (or retires the plate when there is none): its title, the bar, the counter when
-- there is more than one thing to do, the reward chip. A step whose objectives are all met turns the plate gold with "Claim". A new
-- step, or a step turning ready, pops the plate. Called after the tutorial and on every quests change.
local function showNotes()
	local frame, text, label, counterChip = pill, hintLabel, chipLabel, chip
	if not frame or not text or not label or not counterChip then
		return
	end
	local step, have, need = currentNotes()
	hintReason = nil
	loud = false -- the Field Notes card is the quiet one
	if not step then
		notesStepId = nil
		notesReady = false
		if tapButton then
			tapButton.Visible = false
		end
		if shownStep == NOTES then
			shownStep = nil
			applyVisible()
		end
		return
	end
	local ready = need > 0 and have >= need
	local changed = shownStep ~= NOTES or notesStepId ~= step.id or notesReady ~= ready
	local newStep = shownStep ~= NOTES or notesStepId ~= step.id
	notesStepId = step.id
	notesReady = ready
	shownStep = NOTES
	shownCounter = nil
	doneGeneration += 1
	local claimText = if Flags.FieldHud then Strings.GOAL_CLAIM_NAMED:format(Builder.text("FN_" .. step.id .. "_TITLE")) else Strings.GOAL_CLAIM
	text.Text = if ready then claimText else Builder.text("FN_" .. step.id .. "_TITLE")
	if need > 1 and not ready then
		label.Text = Strings.TUT_PROGRESS:format(have, need)
		counterChip.Visible = true
	else
		counterChip.Visible = false
	end
	setReward(step)
	-- A ready step shows the gold face alone: a full bar would lay the blue fill over it (Mac job 75, 2026-11-01).
	setFraction(if ready then nil else HudStages.Fraction(have, need), not newStep)
	if tapButton then
		tapButton.Visible = true
	end
	layout()
	applyVisible()
	if changed then
		present()
	end
end

-- The server said the tutorial is over: one closing line, then the plate goes on to the current Field Notes step (or retires when
-- there is none).
local function showDone()
	local frame, text = pill, hintLabel
	if not frame or not text then
		finished = true
		applyVisible()
		return
	end
	Waypoint.Clear()
	doneGeneration += 1
	local mine = doneGeneration
	notesStepId = nil
	notesReady = false
	if tapButton then
		tapButton.Visible = false
	end
	text.Text = Strings.TUT_DONE
	hintReason = nil
	if r19 then
		text.Text = Strings.TUT_DONE_R19
		hintReason = Strings.TUT_DONE_WHY
	end
	loud = false
	setProgress(nil, 0, false)
	shownStep = -1 -- "something shows" for applyVisible while the line is up
	shownCounter = nil
	applyVisible()
	present()
	task.delay(Theme.Tween.Toast, function()
		if doneGeneration ~= mine then
			return
		end
		finished = true
		if currentNotes() then
			shownStep = nil
			showNotes()
			return
		end
		Builder.close(frame, function()
			if doneGeneration == mine then
				shownStep = nil
				applyVisible()
			end
		end)
	end)
end

-- Tells the HUD and the compass which step the player is on (the staged reveal); only when it changed.
local function pushStage(index: number)
	if pushedStage == index then
		return
	end
	pushedStage = index
	Hud.SetStage(index)
	Compass.SetStage(index)
	RadarColumn.SetStage(index)
end

local function refreshCore()
	local index, counter = State.GetTutorial()
	if consoleOn and index >= 4 then
		endQuiet()
	end
	pushStage(index)
	local step = Tutorial.Steps[index]
	if step then
		finished = false -- also a dev jump back (/tutorial 1) after the plate went on to the Field Notes
		if shownStep == index then
			tickCounter(step, counter)
		else
			showStep(step, index, counter)
		end
	elseif index > #Tutorial.Steps then
		if shownStep ~= nil and shownStep > 0 then
			showDone()
		elseif shownStep == nil then
			-- Already over when the profile arrived (a returning player): no closing line, straight to the Field Notes goal.
			finished = true
			Waypoint.Clear()
			showNotes()
		end
	else
		-- A step index the data has no entry for: show nothing rather than guess.
		shownStep = nil
		shownCounter = nil
		Waypoint.Clear()
		applyVisible()
	end
end

-- Round 19A: the live step transitions that turn the loop (first alien caught, first part paid) fire their explainer once.
local function refresh()
	local before = lastIndex
	local index = State.GetTutorial()
	lastIndex = index
	refreshCore()
	if not r19 or before == nil or index ~= before + 1 then
		return
	end
	local previous = Tutorial.Steps[before]
	if previous == nil then
		return
	end
	if r19b and (previous.trigger.kind :: string) == "catchSpecies" then
		-- Round 19B: "[Name] joined your crew!" names the alien actually caught (the newest record) and only for the real first recruit; the
		-- reason separates the catch award from the work it does and says honestly where this species works.
		local newest: Types.AlienRecord? = nil
		local count = 0
		for _, record in State.Get().aliens do
			count += 1
			if newest == nil or record.caughtAt > newest.caughtAt then
				newest = record
			end
		end
		local def = if newest then Species.ById[newest.species] else nil
		if def ~= nil and not OnboardingMath.IsFirstRecruit(count - 1) then
			return
		end
		if def ~= nil then
			local worldId = State.Get().world.current
			local crew = OnboardingMath.CrewNote(Economy.jobsFor(def, worldId) :: any, OnboardingData.StarterJob)
			local starter = Species.ById[OnboardingData.StarterSpecies]
			local stationOf = function(job: string): string
				local row = (JobsData.Jobs :: any)[job]
				return if row then row.station else job
			end
			-- a phone held sideways: the short note; the full one ran to four rows, a third of the screen (measured 2026-12-28 at 667x375)
			local note = if crew.fit == "starter" or compactTouch(ArrivalData.Round19C.Objective.PhoneMaxHeightPx)
				then Strings.ONB_WORKS:format(def.name, stationOf(crew.job))
				else Strings.ONB_OTHER_STATION:format(def.name, stationOf(crew.job), stationOf(OnboardingData.StarterJob), if starter then starter.name else "", stationOf(OnboardingData.StarterJob))
			local award = if lastCatchAward ~= nil and lastCatchAward > 0 then Strings.ONB_AWARD:format(lastCatchAward) .. " " else ""
			showMilestone("Crew", Strings.ONB_JOINED:format(def.name), "Alien", award .. note)
		end
	elseif previous.trigger.kind == "catchSpecies" then
		local def = Species.ById[previous.trigger.species or ""]
		showMilestone("Crew", Strings.MS_CREW:format(if def then def.name else Strings.CONSOLE_CATCH_UNKNOWN), "Alien")
	elseif previous.trigger.kind == "moduleStarted" then
		showMilestone("Paid", Strings.MS_PAID, "Ship")
	end
end

-- Round 19A: a finished ship part moves the chip, and the first one says what the count is for.
local function onModules()
	if not State.Has() then
		return
	end
	local done, total = shipCounts()
	local before = lastDone
	lastDone = done
	if before ~= nil and done > before and done < total then
		showMilestone("Done", Strings.MS_DONE:format(done, total), "Ship")
	end
	syncPlate()
end

-- Public API -------------------------------------------------------------

-- Builds the pill once, reads the current step, and follows the server's TutorialChanged pushes.
-- Round 15 (Flags.FieldHud): once the tutorial is over and the ship is not complete, the Field objective card says what the next module
-- still needs ("Thrusters: find 4 Glowroot"), and the pointer marks the nearest node of a missing material (Waypoint.FindNearestNode).
-- Display and guidance only. Called from the bootstrap's refreshShip.
local needMaterial: string? = nil -- the material the pointer currently marks for this line
local function setNeed(text: string?)
	Hud.SetShipNeed(text)
	if consoleOn and shipNeedLine ~= text then
		shipNeedLine = text
		syncPlate()
	end
end
local SHIP_POINTER = "@ship" -- the pointer marks the ship itself (a part is ready to build), not a material
function TutorialHint.RefreshShipNeed()
	if not Flags.FieldHud or not State.Has() then
		return
	end
	local function clearPointer()
		if needMaterial ~= nil then
			needMaterial = nil
			Waypoint.Clear()
		end
	end
	if State.GetTutorial() <= #Tutorial.Steps then
		setNeed(nil)
		clearPointer()
		return
	end
	local profile = State.Get()
	local worldId = profile.world.current
	local index = Economy.activeModuleIndex(profile, worldId)
	local def = if index then Economy.moduleDefs(worldId)[index] else nil
	if def == nil then
		setNeed(nil)
		clearPointer()
		return
	end
	local owned = profile.inventory.keyMaterials[def.keyMaterial] or 0
	local need = ShipNeed.Compute(def, Economy.moduleState(profile, worldId, def.id), owned, profile.scrap)
	if need.kind == "assembling" and Economy.stationSpeed(profile, def.job) <= 0 then
		-- Round 17 run 2: the Life Pod was paid with nobody at the Glow Flower, so it assembled at x1.0 (ten minutes in the
		-- trial, an hour at the live time) and nothing said why. The card names the job and where its common alien lives.
		local home: string? = nil
		for _, species in ipairs(Species.List) do
			if species.world == worldId and species.tier == "Common" and species.jobs[1] ~= nil and species.jobs[1].job == def.job then
				home = (Strings :: { [string]: string })["BIOME_" .. species.biome]
				break
			end
		end
		local jobName = Builder.text("JOB_" .. def.job)
		setNeed(if home then Strings.HUD_NEED_NO_CREW_AT:format(Builder.text("MODULE_" .. def.id), jobName, home) else Strings.HUD_NEED_NO_CREW:format(Builder.text("MODULE_" .. def.id), jobName))
		clearPointer()
		return
	end
	if need.kind == "assembling" and index ~= nil and Config.ModuleQueueSlots >= 1 then
		-- Round 17 playthrough: while a part assembled the card fell back to "Ship 15%" and said nothing for minutes, although the
		-- next part can already be paid ahead (Config.ModuleQueueSlots) and its night-only crystals were out. Look one part ahead.
		local nextDef = Economy.moduleDefs(worldId)[index + 1]
		if nextDef ~= nil then
			def = nextDef
			owned = profile.inventory.keyMaterials[def.keyMaterial] or 0
			need = ShipNeed.Compute(def, Economy.moduleState(profile, worldId, def.id), owned, profile.scrap)
		end
	end
	local moduleName = Builder.text("MODULE_" .. def.id)
	local material = Builder.text("MATERIAL_" .. def.keyMaterial)
	-- A night-only or rain-only part says so on the card ("find 6 Cave Crystal at night"): the wait is then a plan, not a puzzle.
	local materialDef = KeyMaterials[def.keyMaterial]
	local when = if materialDef then (Strings :: { [string]: string })["HUD_NEED_WHEN_" .. materialDef.condition] else nil
	local materialLine = if when then material .. when else material
	local text: string? = nil
	if need.kind == "find" then
		text = Strings.HUD_NEED_FIND:format(moduleName, need.missingParts, materialLine)
	elseif need.kind == "scrap" then
		text = Strings.HUD_NEED_SCRAP:format(moduleName, Builder.formatNumber(need.missingScrap))
	elseif need.kind == "both" then
		text = Strings.HUD_NEED_BOTH:format(moduleName, need.missingParts, materialLine, Builder.formatNumber(need.missingScrap))
	elseif need.kind == "ready" then
		text = Strings.HUD_NEED_READY:format(moduleName)
	end
	setNeed(text)
	if need.missingParts > 0 then
		-- Point at the nearest node, unless something else (a tutorial replay) already owns the marker.
		if needMaterial ~= def.keyMaterial and (needMaterial ~= nil or not Waypoint.IsShown()) then
			needMaterial = def.keyMaterial
			Waypoint.Show(function()
				return nodePosition(def.keyMaterial)
			end, Strings.WAYPOINT_node:format(material), false)
		end
	elseif Flags.FieldHud and need.kind == "ready" then
		-- Round 16 playthrough: "Thrusters ready! Go build" came up 150 studs from the ship with the arrow gone, so the line named a
		-- place and nothing pointed at it. The same marker now leads back to the ship until the part is started.
		if needMaterial ~= SHIP_POINTER and (needMaterial ~= nil or not Waypoint.IsShown()) then
			needMaterial = SHIP_POINTER
			Waypoint.Show(function()
				return CampRenderer.ShipPosition()
			end, Strings.WAYPOINT_ship, false)
		end
	else
		clearPointer()
	end
end

function TutorialHint.Start()
	if gui then
		return
	end
	build()
	if consoleOn then
		startIntro()
	end
	State.OnChanged("tutorial", refresh)
	if r19b then
		-- Round 19B: the Stream Bend Codex habitat stamp is recorded by the server; when it reaches this client, one plate line says so
		task.spawn(function()
			local held = State.Has() and State.HasSeen(OnboardingData.Clue.StampKey)
			while not held do
				task.wait(OnboardingData.StampPollSeconds)
				if State.Has() and State.HasSeen(OnboardingData.Clue.StampKey) then
					held = true
					local habitat = (Strings :: any)[OnboardingData.Clue.HabitatNameKey] :: string
					payoutLine = Strings.ONB_STAMP:format(habitat)
					payoutReason = nil
					payoutUntil = 0
					syncPlate()
				end
			end
		end)
	end
	if r19 then
		-- the plate hides behind a modal, the briefing and the arrival cinematic: re-sync when that changes
		task.spawn(function()
			local last = false
			while true do
				task.wait(0.3)
				local now = suppressed()
				if now ~= last then
					last = now
					syncPlate()
				end
				if r19c then
					local near = clueNearStart()
					if near ~= clueWasNear then
						clueWasNear = near
						syncPlate()
					end
				end
				if r19c and wanted and shownStep ~= nil and shownStep > 0 then
					-- Round 19C: the guidance is read from live distances, so a walk away from (or back to) Moop re-words the plate and re-points
					-- the marker within a poll: no stale "by the wreck" line
					local step = Tutorial.Steps[shownStep]
					local before = lastGuideSig
					if recruitGuidance(step) ~= nil and lastGuideSig ~= before then
						syncPlate()
						applyWaypoint(step)
					end
				end
			end
		end)
		if State.Has() then
			lastIndex = State.GetTutorial()
			lastDone = shipCounts()
		end
		State.OnChanged("modules", onModules)
		State.OnChanged("world", syncPlate)
	end
	-- Field Notes progress, a claimed step and a flight to another world move the goal once the tutorial is over.
	local function refreshNotes()
		if finished or (State.Has() and State.GetTutorial() > #Tutorial.Steps) then
			if shownStep == NOTES or shownStep == nil then
				finished = true
				showNotes()
			end
		end
	end
	State.OnChanged("quests", refreshNotes)
	State.OnChanged("world", refreshNotes)
	if State.Has() then
		refresh()
	end
end

-- Round 18 hook (Flags.Round18): the camp calls this with the crew member's display name when the first server-confirmed payout of the
-- first assignment arrives. No-op without the flag.
function TutorialHint.SetFirstPayout(name: string, delta: number?)
	if r19b and plate and delta ~= nil and delta > 0 then
		-- Round 19B: "[Name] earned [delta] Scrap for repairs." only for the server-confirmed first payout, apart from the catch award; then the
		-- plate leads to the Wreck Plates with the actual plates held and the Hull Frame's price (the plates card reason).
		endQuiet()
		showMilestone("Scrap", Strings.ONB_PAID:format(name, delta), "Scrap", if compactTouch() then Strings.ONB_PAID_WHY_SHORT else Strings.ONB_PAID_WHY) -- a phone plate holds two rows
		return
	end
	if consoleOn and plate then
		showPayout(name)
	end
end

-- Round 19B: the bootstrap tells the plate which alien the Catch prompt names (nil name: none in reach) each poll. A change re-words the goal
-- and re-points the marker, so the goal, the pointer's label and the button always name the same alien.
function TutorialHint.SetCatchTarget(name: string?, position: Vector3?)
	if not r19b then
		return
	end
	catchTargetPos = position
	if name == catchTargetName then
		return
	end
	catchTargetName = name
	syncPlate()
	local index = shownStep
	local step = if index ~= nil and index > 0 then Tutorial.Steps[index] else nil
	if step ~= nil and recruitGuidance(step) ~= nil then
		applyWaypoint(step)
	end
end

-- Round 19C: a catch ended without a catch (the bar failed: "miss"/"fled", or the player pressed Leave: "leave"). The plate says one
-- encouraging line for data/Onboarding Round19C Retry.Seconds and the objective stays what it was; a step change retires the line.
function TutorialHint.NoteCatchOutcome(kind: string)
	if not r19c or not State.Has() then
		return
	end
	local key = OnboardingMath.RetryKey(kind, C19.Retry)
	local step = Tutorial.Steps[State.GetTutorial()]
	if key == nil or step == nil or (step.trigger.kind ~= "catchSpecies" and step.trigger.kind ~= "catchCount") then
		return
	end
	retryLine = (Strings :: any)[key]
	retryAt = os.clock()
	retryStep = State.GetTutorial()
	syncPlate()
	task.delay(C19.Retry.Seconds + 0.1, syncPlate)
end

-- Round 19B: the Scrap the latest wild catch paid, told by the bootstrap so "[Name] joined your crew!" can state the catch award apart from the work.
function TutorialHint.NoteCatchAward(scrap: number)
	lastCatchAward = scrap
end

-- Round 19B: the Ship panel's two lines (the fitting under repair and the next destination), or nil off the flag. UI/ShipScreen shows them.
function TutorialHint.ShipPanelLines(): (string?, string?)
	if not r19b or not State.Has() then
		return nil, nil
	end
	local profile = State.Get()
	local worldId = profile.world.current
	local index = Economy.activeModuleIndex(profile, worldId)
	local def = if index then Economy.moduleDefs(worldId)[index] else nil
	local nextWorld = WorldsData[worldId + 1]
	return if def then Strings.ONB_SHIP_FITTING:format(Builder.text("MODULE_" .. def.id)) else nil, if nextWorld then Strings.ONB_SHIP_DESTINATION:format(nextWorld.name) else nil
end

-- The bootstrap hides the hint and its marker behind a catch or a reveal, and restores them after.
function TutorialHint.SetVisible(visible: boolean)
	if wanted == visible then
		return
	end
	wanted = visible
	applyVisible()
	if finished then
		return -- the marker is someone else's now (a radar blip); showDone cleared the tutorial's
	end
	local index = shownStep
	local step = if index then Tutorial.Steps[index] else nil
	applyWaypoint(step)
end

return TutorialHint
