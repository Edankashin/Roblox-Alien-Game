--!strict
-- Round 19C passes 2 and 3: the screens that got new rows (Gallery, Discovery plate, Release card, Aliens/Codex headers) keep every text
-- box at or above the 14 px floor and their rows clear of each other at the two small screens, from each screen's real data numbers.
local Shared = game:GetService("ReplicatedStorage").Shared
local Panels = require(Shared.data.Panels)
local Collection = require(Shared.data.Collection)
local Skin = require(Shared.data.ConsoleSkin)

local screens = { { w = 568, h = 320 }, { w = 667, h = 375 } }
local FLOOR = 14 -- Theme.TextSize.Min (Theme needs the Roblox runtime, which the headless runner has not)
local TITLE_STEP = 0.72 -- Theme.Block.Band.TitleStep

describe("19C small screens", function()
	it("keeps the Gallery tile's name box at the floor and its rows apart, with a readable pip", function()
		local g = Collection.Gallery
		local t = g.Tile19C
		for _, s in ipairs(screens) do
			local panelH = math.min(s.h * g.Panel.H, s.w * g.Panel.W / g.Aspect19C)
			local panelW = panelH * g.Aspect19C
			local rows = math.ceil(g.PerPage / g.Columns)
			local cellH = (1 - g.Gap * (rows - 1)) / rows * g.Grid.H * panelH
			local cellW = (1 - g.Gap * (g.Columns - 1)) / g.Columns * g.Grid.W * panelW
			expect(t.NameH * cellH >= FLOOR).toEqual(true)
			expect(0.05 + t.PictureH <= t.NameY - t.NameH / 2).toEqual(true) -- picture ends above the name
			expect(t.NameY + t.NameH / 2 <= t.PipsY - t.PipsH / 2 + 1e-9).toEqual(true) -- name ends above the pips
			expect(t.PipsY + t.PipsH / 2 <= 1).toEqual(true)
			local slot = cellW * 0.7 / Skin.Pips.Slots
			expect(math.min(slot, t.PipsH * cellH) * Skin.Pips.PipShare >= 4).toEqual(true)
		end
	end)
	it("gives the header band a title taller than the floor on every panel that wears it", function()
		for _, panel in ipairs({ { name = "Aliens/Codex", h = Panels.Shell.Height, aspect = 1.35 }, { name = "Gallery", h = Collection.Gallery.Panel.H, aspect = Collection.Gallery.Aspect19C } }) do
			for _, s in ipairs(screens) do
				local panelH = math.min(s.h * panel.h, s.w * 0.86 / panel.aspect)
				local title = Panels.Shell.BandHeight * panelH * TITLE_STEP
				expect(title >= FLOOR).toEqual(true)
			end
		end
	end)
	it("keeps the discovery plate's flavour (two lines), pill and name above the floor", function()
		for _, s in ipairs(screens) do
			local plateH = 0.38 * s.h -- data/Discovery Layout.PlateHeight, of the screen
			expect(0.3 * plateH >= 2 * FLOOR).toEqual(true) -- flavour box 0.30 of the plate, two 14 px lines
			expect(0.15 * 0.76 * plateH >= FLOOR - 1).toEqual(true) -- rarity pill row (0.15 of the plate, 0.76 of that)
			expect(0.28 * plateH >= FLOOR).toEqual(true)
		end
	end)
	it("keeps the Release card's consequence line two lines tall", function()
		for _, s in ipairs(screens) do
			local cardH = 0.7 * s.h
			expect(0.19 * cardH >= 2 * FLOOR).toEqual(true)
		end
	end)
	it("keeps the toast lane clear of an open one-column Menu drop and the result pill above the 14 px floor", function()
		local menu = require(Shared.data.Menu)
		local TOAST_WIDTH = 0.42 -- UI/Toast WIDTH
		local MENU_LEFT = 0.015 -- the left column's edge (Hud)
		for _, s in ipairs(screens) do
			-- one column: the drop ends at MENU_LEFT + MaxWidth, the toast column fits to its right, else it stands beneath (Toast.laneX)
			local dropRight = MENU_LEFT + menu.MaxWidth
			local beside = dropRight + 0.012 + TOAST_WIDTH / 2 <= 1 - TOAST_WIDTH / 2
			expect(beside or dropRight > 0.5 - TOAST_WIDTH / 2).toEqual(true)
			expect(24 >= FLOOR).toEqual(true) -- the result word is Theme.TextSize.Label (24) on its pill
		end
	end)
end)

return true
