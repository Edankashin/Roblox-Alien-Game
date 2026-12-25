--!strict
-- Round 19A onboarding: the briefing's data (four beats, word limits, the once-only rule), the briefing layout and the objective plate layout at
-- 1920x1080, 667x375 and 568x320 (the tile lies fully inside the plate's face, centred with even padding), every tutorial step's reason line,
-- and the line lengths against the plate's width at 568x320. Shared/BriefingMath, Shared/ObjectivePlateMath, data/MissionBriefing, data/Tutorial.
local Shared = game:GetService("ReplicatedStorage").Shared
local Data = require(Shared.data.MissionBriefing)
local Tutorial = require(Shared.data.Tutorial)
local Hud = require(Shared.data.ConsoleHud)
local CinematicMath = require(Shared.CinematicMath)
local BriefingMath = require(Shared.BriefingMath)
local PlateMath = require(Shared.ObjectivePlateMath)
local Strings = require(Shared.strings.en) :: { [string]: any }

local SIZES = { { w = 1920, h = 1080 }, { w = 667, h = 375 }, { w = 568, h = 320 } }
local EM = Data.Plate.GlyphEm

local function width(text: string, px: number): number
	return #text * px * EM
end

local function texts(): { string }
	local list: { string } = {}
	for _, beat in ipairs(Data.Beats) do
		list[#list + 1] = Strings[beat.text]
	end
	return list
end

-- Lays the plate out for a title, an instruction and a reason with the headless text estimate.
local function plateLayout(size: { w: number, h: number }, body: string, reason: string, done: number, total: number)
	local titlePx, bodyPx = PlateMath.Sizes(Hud.Plate, size.h)
	local chipPad = bodyPx * Data.Plate.ChipPadShare
	local gap = bodyPx * Data.Plate.ChipGapShare
	local icon = titlePx * Hud.Plate.LineGap * 0.78
	local function chipW(text: string): number
		return 2 * chipPad + icon + gap + width(text, bodyPx)
	end
	local full = (Strings.PLATE_SHIP_FULL :: string):format(done, total)
	local short = (Strings.PLATE_SHIP_SHORT :: string):format(done, total)
	local layout = PlateMath.Compute({
		plate = Hud.Plate,
		lipShare = Hud.Panel.LipShare,
		screenW = size.w,
		screenH = size.h,
		titleW = width(Strings.ARRIVAL_PLACE, titlePx),
		bodyW = width(body, bodyPx),
		reasonW = width(reason, bodyPx),
		chipFullW = chipW(full),
		chipShortW = chipW(short),
		chipGap = gap,
		rowsH = function(w: number): (number, number)
			local rows = BriefingMath.Rows(body, w, bodyPx, EM)
			local reasonRows = if reason == "" then 0 else BriefingMath.Rows(reason, w, bodyPx, EM)
			return rows * bodyPx * Hud.Plate.LineGap, reasonRows * bodyPx * Hud.Plate.LineGap
		end,
	})
	return layout, bodyPx
end

describe("mission briefing data", function()
	it("has four beats with one picture key each, and each line is at most eight words", function()
		expect(#Data.Beats).toEqual(4)
		for _, beat in ipairs(Data.Beats) do
			expect(type(Strings[beat.text])).toEqual("string")
			expect(BriefingMath.Words(Strings[beat.text]) <= Data.Briefing.MaxWordsPerBeat).toEqual(true)
			expect(#beat.art > 0).toEqual(true)
		end
		expect(Data.Beats[1].art).toEqual("ShipBroken")
		expect(Data.Beats[4].art).toEqual("Launch")
	end)
	it("is a seen key the server's MarkSeen accepts, and so are the four milestones", function()
		expect(CinematicMath.IsSeenKey(Data.Briefing.SeenKey)).toEqual(true)
		for _, id in ipairs({ "Crew", "Scrap", "Paid", "Done" }) do
			expect(CinematicMath.IsSeenKey((Data.Milestones :: any)[id].seen)).toEqual(true)
		end
	end)
	it("auto-opens once: not when the flag is off, not without a profile, not once seen", function()
		local key = Data.Briefing.SeenKey
		expect(BriefingMath.ShouldAutoShow(true, true, {}, key)).toEqual(true)
		expect(BriefingMath.ShouldAutoShow(false, true, {}, key)).toEqual(false)
		expect(BriefingMath.ShouldAutoShow(true, false, {}, key)).toEqual(false)
		expect(BriefingMath.ShouldAutoShow(true, true, { [key] = true }, key)).toEqual(false)
	end)
	it("never holds the player for long", function()
		expect(Data.Briefing.AutoCloseSeconds <= 20).toEqual(true)
		expect(Data.Briefing.InputGuardSeconds <= 1).toEqual(true)
	end)
end)

describe("mission briefing layout", function()
	for _, size in ipairs(SIZES) do
		it(("keeps every part inside the panel, the panel on screen, text at 14 px or more (%dx%d)"):format(size.w, size.h), function()
			local layout = BriefingMath.Compute(size.w, size.h, Data.Briefing, texts())
			local panel = { x = 0, y = 0, w = layout.panel.w, h = layout.panel.h }
			expect(layout.panel.x >= 0 and layout.panel.y >= 0).toEqual(true)
			expect(layout.panel.x + layout.panel.w <= size.w + 0.5).toEqual(true)
			expect(layout.panel.y + layout.panel.h <= size.h + 0.5).toEqual(true)
			expect(layout.bodyPx >= 14).toEqual(true)
			expect(PlateMath.Inside(layout.title, panel)).toEqual(true)
			expect(PlateMath.Inside(layout.button, panel)).toEqual(true)
			expect(layout.button.h >= 44).toEqual(true)
			for index, cell in ipairs(layout.cells) do
				expect(PlateMath.Inside(cell.art, panel)).toEqual(true)
				expect(PlateMath.Inside(cell.text, panel)).toEqual(true)
				expect(cell.art.h > 0).toEqual(true)
				expect(cell.text.y >= cell.art.y + cell.art.h - 0.5).toEqual(true) -- words under the picture
				expect(layout.button.y >= cell.text.y + cell.text.h - 0.5).toEqual(true)
				local nextCell = layout.cells[index + 1]
				if nextCell then
					expect(nextCell.art.x >= cell.art.x + cell.art.w - 0.5).toEqual(true)
				end
			end
			expect(#layout.arrows).toEqual(3)
			for _, arrow in ipairs(layout.arrows) do
				expect(PlateMath.Inside(arrow, panel)).toEqual(true)
			end
		end)
	end
end)

describe("objective plate", function()
	it("gives every tutorial step an instruction and a reason line", function()
		for _, step in ipairs(Tutorial.Steps) do
			expect(type(step.line19)).toEqual("string")
			expect(type(step.why)).toEqual("string")
			expect(#(Strings[step.line19 :: string] :: string) > 0).toEqual(true)
			expect(#(Strings[step.why :: string] :: string) > 0).toEqual(true)
			expect(Data.PlateArt[step.id] ~= nil).toEqual(true)
		end
	end)
	it("fits every line on one row at 568x320", function()
		local size = SIZES[3]
		local titlePx, bodyPx, pad = PlateMath.Sizes(Hud.Plate, size.h)
		local lineH = titlePx * Hud.Plate.LineGap + 2 * bodyPx * Hud.Plate.LineGap
		local textW = size.w * Hud.Plate.MaxWidth - (4 * pad + Hud.Plate.DividerWidthPx) - lineH
		local lines: { string } = { Strings.ARRIVAL_GOAL_1, Strings.ARRIVAL_WHY, Strings.SHIPNEED_WHY, Strings.TUT_DONE_R19, Strings.TUT_DONE_WHY, Strings.MS_CREW_WHY, Strings.MS_SCRAP_WHY, Strings.MS_PAID, Strings.MS_PAID_WHY, Strings.MS_DONE_WHY }
		for _, step in ipairs(Tutorial.Steps) do
			table.insert(lines, Strings[step.line19 :: string])
			table.insert(lines, Strings[step.why :: string])
		end
		for _, line in ipairs(lines) do
			if width(line, bodyPx) > textW then
				print("too wide", line, width(line, bodyPx), textW)
			end
			expect(width(line, bodyPx) <= textW).toEqual(true)
		end
	end)
	for _, size in ipairs(SIZES) do
		it(("keeps the picture tile fully inside the plate, centred with even padding (%dx%d)"):format(size.w, size.h), function()
			for _, step in ipairs(Tutorial.Steps) do
				local layout = plateLayout(size, Strings[step.line19 :: string], Strings[step.why :: string], 0, 6)
				local face = layout.face
				local tile = layout.tile
				expect(PlateMath.Inside(tile, face)).toEqual(true)
				expect(math.abs(tile.w - tile.h) < 0.01).toEqual(true)
				expect(math.abs(tile.y - layout.pad) < 0.5).toEqual(true) -- same pad above...
				expect(math.abs((face.h - tile.y - tile.h) - layout.pad) < 0.5).toEqual(true) -- ...and below
				expect(math.abs(tile.x - layout.pad) < 0.01).toEqual(true) -- and on the left
				expect(PlateMath.Inside(layout.divider, face)).toEqual(true)
				expect(PlateMath.Inside(layout.title, face)).toEqual(true)
				expect(PlateMath.Inside(layout.body, face)).toEqual(true)
				expect(PlateMath.Inside(layout.reason, face)).toEqual(true)
				expect(layout.holder.w <= size.w * Hud.Plate.MaxWidth + 0.5).toEqual(true)
				expect(layout.title.x >= layout.divider.x + layout.divider.w).toEqual(true)
				local chip = layout.chip :: PlateMath.Rect
				expect(chip ~= nil).toEqual(true) -- the ship chip is always there
				expect(PlateMath.Inside(chip, face)).toEqual(true)
				expect(chip.x + chip.w <= layout.title.x + layout.title.w + 0.5).toEqual(true)
				expect(layout.body.y >= chip.y + chip.h - 0.5).toEqual(true) -- the chip stays on the title row
			end
		end)
	end
	it("keeps the tile inside the plate for a long milestone line that wraps", function()
		for _, size in ipairs(SIZES) do
			local layout = plateLayout(size, (Strings.MS_SCRAP :: string):format("Sprout Hopper"), Strings.MS_SCRAP_WHY, 1, 6)
			expect(PlateMath.Inside(layout.tile, layout.face)).toEqual(true)
			expect(PlateMath.Inside(layout.body, layout.face)).toEqual(true)
			expect(PlateMath.Inside(layout.reason, layout.face)).toEqual(true)
		end
	end)
	it("shows no reason row when there is none (the Field Notes line)", function()
		for _, size in ipairs(SIZES) do
			local layout = plateLayout(size, "Find Glowroot in Starhollow Forest.", "", 0, 6)
			expect(layout.reason.h).toEqual(0)
			expect(PlateMath.Inside(layout.tile, layout.face)).toEqual(true)
		end
	end)
end)
return true
