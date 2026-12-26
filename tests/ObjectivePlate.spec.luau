--!strict
-- Round 19A: the objective plate's geometry (Shared/ObjectivePlateMath) at 1920x1080, 1081x547, 667x375 and 568x320, for every line the plate can
-- show (the FieldGuide cards, the premise, every tutorial step with its reason, the milestones) and the longest titles. The package asks for ONE
-- square icon slot centred vertically with at least 8 px above and below and no nested tile; the ship progress must never collide with the title.
local Shared = game:GetService("ReplicatedStorage").Shared
local Data = require(Shared.data.MissionBriefing)
local Tutorial = require(Shared.data.Tutorial)
local Hud = require(Shared.data.ConsoleHud)
local BriefingMath = require(Shared.BriefingMath)
local PlateMath = require(Shared.ObjectivePlateMath)
local Strings = require(Shared.strings.en) :: { [string]: any }

local SIZES = { { w = 1920, h = 1080 }, { w = 1081, h = 547 }, { w = 667, h = 375 }, { w = 568, h = 320 } }
local EM = Data.Plate.GlyphEm

local function ok(condition: boolean, label: string)
	assert(condition, label)
end

local function width(text: string, px: number): number
	return #text * px * EM
end

local function plateLayout(size: { w: number, h: number }, title: string, body: string, reason: string, done: number, total: number)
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
		titleW = width(title, titlePx),
		bodyW = width(body, bodyPx),
		reasonW = width(reason, bodyPx),
		chipFullW = chipW(full),
		chipShortW = chipW(short),
		chipTinyW = 2 * chipPad + width(short, bodyPx),
		chipGap = gap,
		rowsH = function(w: number): (number, number)
			local rows = BriefingMath.Rows(body, w, bodyPx, EM)
			local reasonRows = if reason == "" then 0 else BriefingMath.Rows(reason, w, bodyPx, EM)
			return rows * bodyPx * Hud.Plate.LineGap, reasonRows * bodyPx * Hud.Plate.LineGap
		end,
	})
	return layout, titlePx
end

-- Every (title, line, reason) the plate shows.
local function cases(): { { title: string, body: string, reason: string, label: string } }
	local list = {}
	local function add(label: string, title: string, body: string, reason: string)
		table.insert(list, { label = label, title = title, body = body, reason = reason })
	end
	add("approach", Strings.PLATE_GOAL_TITLE, Strings.FG_APPROACH_LINE, "")
	add("assign", Strings.PLATE_GOAL_TITLE, Strings.FG_ASSIGN_LINE, "")
	add("plates3", Strings.PLATE_GOAL_TITLE, (Strings.FG_PLATES_FIND_MANY :: string):format(3), "")
	add("plates1", Strings.PLATE_GOAL_TITLE, Strings.FG_PLATES_FIND_ONE, "")
	add("fit", Strings.PLATE_GOAL_TITLE, Strings.FG_PLATES_FIT, "")
	add("premise", Strings.PLATE_GOAL_TITLE, Strings[Data.Premise.Line], "")
	add("shipneed", Strings.PLATE_GOAL_TITLE, "Thrusters: find 4 Glowroot, 600 Scrap", Strings.SHIPNEED_WHY)
	for _, step in ipairs(Tutorial.Steps) do
		add(step.id, Strings.PLATE_GOAL_TITLE, Strings[step.line19 :: string], Strings[step.why :: string])
	end
	add("milestone", Strings.PLATE_GOAL_TITLE, (Strings.MS_SCRAP :: string):format("Sprout Hopper"), Strings.MS_SCRAP_WHY)
	add("done", Strings.PLATE_GOAL_TITLE, Strings.TUT_DONE_R19, Strings.TUT_DONE_WHY)
	return list
end

describe("objective plate layout", function()
	for _, size in ipairs(SIZES) do
		it(("has one square icon slot, no tile or divider, and nothing collides (%dx%d)"):format(size.w, size.h), function()
			for _, c in ipairs(cases()) do
				for _, progress in ipairs({ { 0, 5 }, { 3, 5 }, { 10, 12 } }) do
					local layout = plateLayout(size, c.title, c.body, c.reason, progress[1], progress[2])
					local face = layout.face
					local icon = layout.icon
					ok(PlateMath.Inside(icon, face), "line 83")
					ok(math.abs(icon.w - icon.h) < 0.01, "line 84")
					ok(icon.y >= 8, "line 85")
					ok(face.h - icon.y - icon.h >= 8 - 0.51, "line 86")
					ok(math.abs(icon.y - (face.h - icon.y - icon.h)) <= 2, "centred vertically (floor of the package)")
					for _, key in ipairs({ "title", "body", "reason" }) do
						local rect = (layout :: any)[key] :: PlateMath.Rect
						ok(PlateMath.Inside(rect, face), "line 90")
						ok(rect.x >= icon.x + icon.w, "line 91")
					end
					ok(layout.holder.w <= size.w * Hud.Plate.MaxWidth + 0.5, "line 93")
					expect((layout :: any).tile).toEqual(nil)
					expect((layout :: any).divider).toEqual(nil)
					local chip = layout.chip :: PlateMath.Rect
					ok(chip ~= nil, "line 97")
					ok(PlateMath.Inside(chip, face), "line 98")
					expect(PlateMath.Overlap(chip, layout.title)).toEqual(false)
					expect(PlateMath.Overlap(chip, layout.body)).toEqual(false)
					ok(chip.x >= layout.title.x + layout.title.w - 0.5, "line 101")
					ok(layout.body.y >= layout.title.y + layout.title.h - 0.5, "line 102")
				end
			end
		end)
		it(("holds each title whole beside the progress chip, and the plate stays under its height cap (%dx%d)"):format(size.w, size.h), function()
			local titles: { string } = { Strings.FG_APPROACH_TITLE, Strings.FG_ASSIGN_TITLE, Strings.FG_PLATES_TITLE, Strings.ARRIVAL_PLACE }
			for key, value in pairs(Strings) do
				if type(key) == "string" and string.sub(key, 1, 6) == "WORLD_" and type(value) == "string" then
					table.insert(titles, value)
				end
			end
			for _, title in ipairs(titles) do
				local layout, titlePx = plateLayout(size, title, Strings.FG_APPROACH_LINE, "", 10, 12)
				ok(width(title, titlePx) <= layout.title.w + 0.5, "title does not fit: " .. title .. " " .. width(title, titlePx) .. " vs " .. layout.title.w)
			end
			for _, c in ipairs(cases()) do
				local layout = plateLayout(size, c.title, c.body, c.reason, 3, 6)
				ok(layout.holder.h <= size.h * Data.Plate.MaxHeightShare + 0.5, "line 119")
			end
		end)
	end
	it("keeps every shipped instruction to at most three rows at 568x320, and a card's to two", function()
		local size = SIZES[4]
		for _, c in ipairs(cases()) do
			local layout = plateLayout(size, c.title, c.body, c.reason, 0, 5)
			local rows = layout.body.h / (layout.bodyPx * Hud.Plate.LineGap)
			ok(rows <= 3.01, "line 128")
			if c.label ~= "premise" and c.reason == "" then
				ok(rows <= 2.01, "line 130")
			end
		end
	end)
	it("puts the progress in the title row, never below it", function()
		for _, size in ipairs(SIZES) do
			local layout = plateLayout(size, Strings.FG_APPROACH_TITLE, Strings.FG_APPROACH_LINE, "", 0, 5)
			local chip = layout.chip :: PlateMath.Rect
			ok(math.abs(chip.y - layout.title.y) < 0.01, "line 138")
		end
	end)
	it("uses the one shuttle picture on every plate line", function()
		expect(Data.PlateFallbackArt).toEqual("Shuttle")
		for _, step in ipairs(Tutorial.Steps) do
			expect(Data.PlateArt[step.id]).toEqual("Shuttle")
		end
	end)
	it("gives every tutorial step an instruction and a reason line", function()
		for _, step in ipairs(Tutorial.Steps) do
			ok(#(Strings[step.line19 :: string] :: string) > 0, "line 149")
			ok(#(Strings[step.why :: string] :: string) > 0, "line 150")
		end
	end)
end)
return true
