--!strict
-- Round 19A onboarding: the briefing's data (four beats, word limits, the once-only rule) and the compact briefing card's layout at 1920x1080,
-- 1081x547, 667x375 and 568x320 (inside the screen, clear of the Scrap counter, the left button column and the objective plate, no stray lamps).
-- The objective plate's own checks are in tests/ObjectivePlate.spec. Shared/BriefingMath, Shared/ObjectivePlateMath, data/MissionBriefing.
local Shared = game:GetService("ReplicatedStorage").Shared
local Data = require(Shared.data.MissionBriefing)
local Hud = require(Shared.data.ConsoleHud)
local CinematicMath = require(Shared.CinematicMath)
local BriefingMath = require(Shared.BriefingMath)
local PlateMath = require(Shared.ObjectivePlateMath)
local Strings = require(Shared.strings.en) :: { [string]: any }

local SIZES = { { w = 1920, h = 1080 }, { w = 1081, h = 547 }, { w = 667, h = 375 }, { w = 568, h = 320 } }

local function texts(): { string }
	local list: { string } = {}
	for _, beat in ipairs(Data.Beats) do
		list[#list + 1] = Strings[beat.text]
	end
	return list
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
		it(("is a compact card inside the panel and the screen, text at 14 px or more (%dx%d)"):format(size.w, size.h), function()
			local layout = BriefingMath.Compute(size.w, size.h, Data.Briefing, texts())
			local panel = { x = 0, y = 0, w = layout.panel.w, h = layout.panel.h }
			expect(layout.panel.x >= 0 and layout.panel.y >= 0).toEqual(true)
			expect(layout.panel.x + layout.panel.w <= size.w + 0.5).toEqual(true)
			expect(layout.panel.y + layout.panel.h <= size.h + 0.5).toEqual(true)
			expect(layout.panel.h <= size.h * Data.Briefing.Panel.MaxHeight + 0.5).toEqual(true)
			expect(layout.bodyPx >= 14).toEqual(true)
			expect(PlateMath.Inside(layout.title, panel)).toEqual(true)
			expect(PlateMath.Inside(layout.button, panel)).toEqual(true)
			expect(layout.button.h >= 44).toEqual(true)
			expect(PlateMath.Overlap(layout.title, layout.button)).toEqual(false)
			for index, cell in ipairs(layout.cells) do
				expect(PlateMath.Inside(cell.art, panel)).toEqual(true)
				expect(PlateMath.Inside(cell.text, panel)).toEqual(true)
				expect(cell.art.h > 0 and math.abs(cell.art.w - cell.art.h) < 0.01).toEqual(true)
				expect(cell.text.x >= cell.art.x + cell.art.w - 0.5).toEqual(true) -- words beside the picture
				expect(cell.art.y >= layout.button.y + layout.button.h - 0.5).toEqual(true) -- under the title row
				for other = index + 1, #layout.cells do
					local o = layout.cells[other]
					expect(PlateMath.Overlap(cell.art, o.art) or PlateMath.Overlap(cell.text, o.text) or PlateMath.Overlap(cell.art, o.text) or PlateMath.Overlap(cell.text, o.art)).toEqual(false)
				end
			end
			local count = 0
			for index, arrow in pairs(layout.arrows) do
				count += 1
				expect(PlateMath.Inside(arrow, panel)).toEqual(true)
				expect(index == 1 or index == 3).toEqual(true)
			end
			expect(count).toEqual(2)
		end)
		it(("keeps clear of the Scrap counter, the left button column and the plate (%dx%d)"):format(size.w, size.h), function()
			local layout = BriefingMath.Compute(size.w, size.h, Data.Briefing, texts())
			local panel = layout.panel
			-- the Scrap counter and its rate line: top left to 0.16 of the height (data/Hud Left); the Shop/Aliens/Menu column: left 0.14 of the width
			local counter = { x = 0, y = 0, w = size.w * Hud.Plate.Right * 0.4, h = size.h * 0.17 }
			local column = { x = 0, y = 0, w = size.w * 0.1, h = size.h }
			expect(PlateMath.Overlap(panel, counter)).toEqual(false)
			expect(PlateMath.Overlap(panel, column)).toEqual(false)
			-- the objective plate: its tallest shipped form (the premise, three rows) at this size, from the plate's top
			local plate = { x = size.w * (Hud.Plate.Right - Hud.Plate.MaxWidth), y = 0, w = size.w * Hud.Plate.MaxWidth, h = size.h * Hud.Plate.Top + size.h * Data.Plate.MaxHeightShare }
			expect(PlateMath.Overlap(panel, plate)).toEqual(false)
			expect(layout.panel.w <= size.w * Data.Briefing.Panel.MaxWidth + 0.5).toEqual(true)
		end)
	end
	it("keeps every text and picture rectangle above the panel's lip (the lip share mirrors ConsoleKit's)", function()
		expect(Data.Briefing.Panel.LipShare >= Hud.Panel.LipShare).toEqual(true)
		for _, size in ipairs(SIZES) do
			local layout = BriefingMath.Compute(size.w, size.h, Data.Briefing, texts())
			expect(math.abs(layout.lipTop - layout.panel.h * (1 - Hud.Panel.LipShare)) < layout.panel.h * 0.03 or layout.lipTop <= layout.panel.h * (1 - Hud.Panel.LipShare) + 0.5).toEqual(true)
			local function above(rect: any): boolean
				return rect.y + rect.h <= layout.lipTop + 0.5
			end
			expect(above(layout.button)).toEqual(true)
			expect(above(layout.title)).toEqual(true)
			for _, cell in ipairs(layout.cells) do
				expect(above(cell.art)).toEqual(true)
				expect(above(cell.text)).toEqual(true)
			end
			for _, arrow in pairs(layout.arrows) do
				expect(above(arrow)).toEqual(true)
			end
		end
	end)
	it("is about 62 percent of the screen width and at most 58 percent of its height at 1081x547", function()
		local layout = BriefingMath.Compute(1081, 547, Data.Briefing, texts())
		expect(math.abs(layout.panel.w / 1081 - 0.62) < 0.02).toEqual(true)
		expect(layout.panel.h <= 547 * 0.58 + 0.5).toEqual(true)
	end)
	it("has no lamp dots (the panel is built without them)", function()
		local source = Data.Briefing :: any
		expect(source.Lamps).toEqual(nil)
	end)
end)
return true
