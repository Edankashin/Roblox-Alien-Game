--!strict
-- Shared/MenuMath: the Menu drop-down's layout (Decision B53). Rows are never under the 44 px tap floor on any screen, the panel
-- never runs past Menu.Bottom (it scrolls), its rows tile the canvas without overlap, and the Menu button's badge is the sum of its
-- rows'. The zero-value rules (luck x1.0, Friend Boost +0%) are here because they are pure. iPhone SE (667 by 375) and an iPad
-- (1024 by 768) are the sizes the HUD is checked at.
local Shared = game:GetService("ReplicatedStorage").Shared
local MenuMath = require(Shared.MenuMath)
local Menu = require(Shared.data.Menu)

local HudStages = require(Shared.HudStages)

-- The drop-down hangs beside the Menu slot, level with its top: the column starts at 0.19 with no inset, the Menu slot is the third
-- (the Shop, Aliens, the Menu: Decide-Now 54a) and each slot is 0.13 apart (Theme.Menu: SlotW 0.12, SlotH 0.13, Aspect 0.8).
-- tools/tests/test_menu_hud.py keeps these equal to the HUD's.
local COLUMN_TOP, SLOT_H, SLOT_W, SLOT_ASPECT = 0.19, 0.13, 0.12, 0.8
local MENU_SLOT_INDEX = 2
local ROBLOX_BAR_PX = 36 -- Roblox's top bar on a phone: the whole left stack moves under it (playtest 1)
local ROBLOX_BAR_TODAY_PX = 58 -- what GuiService:GetGuiInset() answers in Studio's emulators on 2026-12-01 (job 82): three rows no longer fit level with the button on an iPhone SE

local function dropTop(screen: { w: number, h: number }, columnTop: number?): number
	return (columnTop or COLUMN_TOP) + SLOT_H * MENU_SLOT_INDEX
end
local ROWS = 7 -- Codex, Ship, Quests, Gifts, Mail, Settings, Leaderboard (plus Friends, Playtime and the offer when they show); Aliens is a button
local MOST_ROWS = 10

local SCREENS = {
	{ name = "iPhone SE", w = 667, h = 375 },
	{ name = "Studio default", w = 1154, h = 663 },
	{ name = "iPad", w = 1024, h = 768 },
	{ name = "phone portrait", w = 375, h = 667 },
}

local function layout(screen: { name: string, w: number, h: number }, rows: number, columnTop: number?): MenuMath.Layout
	local rowH = MenuMath.RowHeight(screen.h, Menu.RowHeight, Menu.MinRowPx)
	return MenuMath.Panel(rows, rowH, Menu.RowGap, Menu.Pad, Menu.Bottom - dropTop(screen, columnTop))
end

describe("MenuMath.SlotHeight", function()
	it("is the full slot on a wide screen", function()
		expect(MenuMath.SlotHeight(0.13, 0.12, 0.8, 1154, 663)).toEqual(0.13)
		expect(MenuMath.SlotHeight(0.13, 0.12, 0.8, 667, 375)).toEqual(0.13)
	end)
	it("is shorter on a tall narrow one, where the slot's aspect keeps it narrow", function()
		local tall = MenuMath.SlotHeight(0.13, 0.12, 0.8, 375, 667)
		assert(tall < 0.13, "a portrait slot is shorter")
		expect(tall * 667).toBeClose(0.12 * 375 / 0.8, 1e-6)
	end)
	it("falls back to the slot with no screen yet", function()
		expect(MenuMath.SlotHeight(0.13, 0.12, 0.8, 0, 0)).toEqual(0.13)
	end)
end)

describe("MenuMath.RowHeight", function()
	it("never goes under the tap floor in pixels", function()
		for _, screen in ipairs(SCREENS) do
			local rowH = MenuMath.RowHeight(screen.h, Menu.RowHeight, Menu.MinRowPx)
			assert(rowH * screen.h >= Menu.MinRowPx - 1e-9, screen.name .. ": " .. rowH * screen.h .. " px")
		end
	end)
	it("keeps the designed height where it already clears the floor", function()
		expect(MenuMath.RowHeight(663, Menu.RowHeight, Menu.MinRowPx)).toEqual(Menu.RowHeight)
	end)
	it("takes the floor on a short screen", function()
		expect(MenuMath.RowHeight(375, Menu.RowHeight, Menu.MinRowPx)).toBeClose(44 / 375, 1e-9)
	end)
	it("falls back to the design height with no screen yet", function()
		expect(MenuMath.RowHeight(0, Menu.RowHeight, Menu.MinRowPx)).toEqual(Menu.RowHeight)
	end)
end)

describe("MenuMath.Panel", function()
	it("stays above the bottom of the screen on every size", function()
		for _, screen in ipairs(SCREENS) do
			for rows = 1, 12 do
				local panel = layout(screen, rows)
				assert(dropTop(screen) + panel.height <= Menu.Bottom + 1e-9, screen.name .. " with " .. rows .. " rows runs off the screen")
			end
		end
	end)
	it("fits a few rows whole and scrolls the rest", function()
		local panel = layout(SCREENS[2], 3)
		expect(panel.scrolls).toEqual(false)
		expect(panel.canvas).toBeClose(1, 1e-9)
		local many = layout(SCREENS[1], MOST_ROWS)
		expect(many.scrolls).toEqual(true)
		assert(many.canvas > 1, "a scrolling canvas is taller than its window")
	end)
	it("shows at least three whole rows on every size even with a full menu", function()
		for _, screen in ipairs(SCREENS) do
			local shown = MenuMath.RowsShown(layout(screen, MOST_ROWS))
			assert(shown >= 3, screen.name .. " shows only " .. shown .. " rows")
		end
	end)
	it("still shows three whole rows on every size with the stack under Roblox's top bar", function()
		for _, screen in ipairs(SCREENS) do
			local columnTop = HudStages.LeftColumn(ROBLOX_BAR_PX, screen.h).columnTop
			local shown = MenuMath.RowsShown(layout(screen, MOST_ROWS, columnTop))
			assert(shown >= 3, screen.name .. " under the bar shows only " .. shown .. " rows")
		end
	end)
	it("under today's 58 px bar the panel's top rises just enough for three whole rows, and stays put where they already fit", function()
		for _, screen in ipairs(SCREENS) do
			local columnTop = HudStages.LeftColumn(ROBLOX_BAR_TODAY_PX, screen.h).columnTop
			local rowH = MenuMath.RowHeight(screen.h, Menu.RowHeight, Menu.MinRowPx)
			local level = dropTop(screen, columnTop)
			local top = MenuMath.DropTop(level, Menu.Bottom, MOST_ROWS, rowH, Menu.RowGap, Menu.Pad, Menu.MinWholeRows, 0)
			assert(top <= level + 1e-9 and top >= 0, screen.name .. " top " .. top)
			local window = MenuMath.Panel(MOST_ROWS, rowH, Menu.RowGap, Menu.Pad, Menu.Bottom - top)
			local shown = MenuMath.RowsShown(window)
			assert(shown >= Menu.MinWholeRows, screen.name .. " under the 58 px bar shows only " .. shown .. " rows")
			local fitsLevel = MenuMath.RowsShown(MenuMath.Panel(MOST_ROWS, rowH, Menu.RowGap, Menu.Pad, Menu.Bottom - level)) >= Menu.MinWholeRows
			if fitsLevel then
				expect(top).toBeClose(level, 1e-9)
			end
		end
	end)
	it("a short menu only has to fit its own rows, and an empty one does not move", function()
		expect(MenuMath.DropTop(0.9, 0.97, 0, 0.1, 0.008, 0.012, 3, 0)).toEqual(0.9)
		expect(MenuMath.DropTop(0.8, 0.97, 1, 0.1, 0.008, 0.012, 3, 0)).toEqual(0.8)
		expect(MenuMath.DropTop(0.9, 0.97, 1, 0.1, 0.008, 0.012, 3, 0)).toBeClose(0.97 - 0.124, 1e-9)
	end)
	it("stands the panel right of the column, never over a slot", function()
		for _, screen in ipairs(SCREENS) do
			local slotH = MenuMath.SlotHeight(SLOT_H, SLOT_W, SLOT_ASPECT, screen.w, screen.h)
			local slotW = MenuMath.SlotWidth(slotH, SLOT_ASPECT, screen.w, screen.h)
			assert(slotW > 0 and slotW <= SLOT_W + 1e-9, screen.name .. " slot width " .. slotW)
		end
	end)
	it("tiles its rows down the canvas without overlap", function()
		for _, screen in ipairs(SCREENS) do
			local panel = layout(screen, ROWS)
			assert(#panel.rowY == ROWS)
			for index = 2, ROWS do
				assert(panel.rowY[index] >= panel.rowY[index - 1] + panel.rowH - 1e-9, screen.name .. " row " .. index .. " overlaps")
			end
			assert(panel.rowY[ROWS] + panel.rowH <= 1 + 1e-9, screen.name .. " last row leaves the canvas")
			assert(panel.rowY[1] > 0, "the first row sits inside the padding")
		end
	end)
	it("keeps each row at least the tap floor tall in pixels, canvas and all", function()
		for _, screen in ipairs(SCREENS) do
			local panel = layout(screen, ROWS)
			local px = panel.rowH * panel.canvas * panel.height * screen.h
			assert(px >= Menu.MinRowPx - 1e-6, screen.name .. " row is " .. px .. " px")
		end
	end)
	it("is empty with no rows or no room", function()
		expect(MenuMath.Panel(0, 0.1, 0.01, 0.01, 0.5).height).toEqual(0)
		expect(MenuMath.Panel(3, 0.1, 0.01, 0.01, 0).height).toEqual(0)
	end)
end)

describe("MenuMath.WholeRowsWindow", function()
	it("ends under a whole row at the phone sizes, with the cue's lane kept", function()
		for _, screenH in ipairs({ 300, 320, 355, 375 }) do
			local rowH = MenuMath.RowHeight(screenH, Menu.RowHeight, Menu.MinRowPx)
			local lane = MenuMath.CueLane(Menu.CueHeight, rowH, Menu.CueGap)
			for available = 0.4, 0.9, 0.05 do
				local height = MenuMath.WholeRowsWindow(available, rowH, Menu.RowGap, Menu.Pad, lane)
				local rows = (height - lane - Menu.Pad + Menu.RowGap / 2) / (rowH + Menu.RowGap)
				expect(height <= available + 1e-9).toEqual(true)
				expect(math.abs(rows - math.floor(rows + 0.5)) < 1e-6).toEqual(true)
				expect(available - height < rowH + 1.5 * Menu.RowGap + 1e-9).toEqual(true)
			end
		end
	end)
end)

describe("MenuMath.PanelWidth", function()
	it("is the row's aspect in pixels, capped", function()
		local rowH = 44 / 375
		local width = MenuMath.PanelWidth(667, 375, rowH, Menu.WidthAspect, Menu.MaxWidth)
		expect(width * 667).toBeClose(44 * Menu.WidthAspect, 1e-6)
		expect(MenuMath.PanelWidth(375, 667, 44 / 667, Menu.WidthAspect, Menu.MaxWidth)).toEqual(Menu.MaxWidth)
	end)
	it("leaves the right half of every landscape screen to the world", function()
		for _, screen in ipairs(SCREENS) do
			if screen.w > screen.h then
				local rowH = MenuMath.RowHeight(screen.h, Menu.RowHeight, Menu.MinRowPx)
				local width = MenuMath.PanelWidth(screen.w, screen.h, rowH, Menu.WidthAspect, Menu.MaxWidth)
				assert(0.015 + width <= 0.5, screen.name .. " panel reaches " .. 0.015 + width)
			end
		end
	end)
end)

describe("MenuMath badges", function()
	it("adds the rows' counts for the Menu button", function()
		expect(MenuMath.BadgeTotal({ Gifts = 3, Quests = 1, Mail = 0 }, {})).toEqual(4)
	end)
	it("leaves a hidden row out", function()
		expect(MenuMath.BadgeTotal({ Gifts = 3, Playtime = 2 }, { Playtime = true })).toEqual(3)
	end)
	it("is zero with no badges", function()
		expect(MenuMath.BadgeTotal({}, {})).toEqual(0)
	end)
	it("writes the count, 99+ past two places, nothing at zero", function()
		expect(MenuMath.BadgeText(0)).toEqual("")
		expect(MenuMath.BadgeText(7)).toEqual("7")
		expect(MenuMath.BadgeText(99)).toEqual("99")
		expect(MenuMath.BadgeText(100)).toEqual("99+")
	end)
end)

describe("MenuMath zero-value lines", function()
	it("hides the luck line at x1.0, however the float lands", function()
		expect(MenuMath.LuckShown(1)).toEqual(false)
		expect(MenuMath.LuckShown(1.04)).toEqual(false)
		expect(MenuMath.LuckShown(0.96)).toEqual(false)
	end)
	it("shows the luck line once it reads x1.1 or more, or under x1.0", function()
		expect(MenuMath.LuckShown(1.05)).toEqual(true)
		expect(MenuMath.LuckShown(1.5)).toEqual(true)
		expect(MenuMath.LuckShown(0.5)).toEqual(true)
	end)
	it("hides the Friend Boost chip at +0%", function()
		expect(MenuMath.FriendBoostShown(0)).toEqual(false)
		expect(MenuMath.FriendBoostShown(0.004)).toEqual(false)
	end)
	it("shows the Friend Boost chip from +1%", function()
		expect(MenuMath.FriendBoostShown(0.05)).toEqual(true)
		expect(MenuMath.FriendBoostShown(0.005)).toEqual(true)
	end)
end)

describe("MenuMath.Columns and Lines (phone pass 2026-12-19)", function()
	it("tiles nine rows in two columns at an iPhone SE, where one column would scroll", function()
		local rowH = MenuMath.RowHeight(375, Menu.RowHeight, Menu.MinRowPx)
		expect(MenuMath.Columns(9, rowH, Menu.RowGap, Menu.Pad, Menu.Bottom - 0.1, Menu.TwoColumns)).toEqual(2)
		expect(MenuMath.Lines(9, 2)).toEqual(5)
		local window = MenuMath.Panel(5, rowH, Menu.RowGap, Menu.Pad, Menu.Bottom - 0.2)
		assert(not window.scrolls, "five lines of 44 px rows fit under the screen's top")
	end)
	it("keeps one column where every row fits (the default window, an iPad)", function()
		for _, h in ipairs({ 663, 768 }) do
			local rowH = MenuMath.RowHeight(h, Menu.RowHeight, Menu.MinRowPx)
			expect(MenuMath.Columns(9, rowH, Menu.RowGap, Menu.Pad, Menu.Bottom - 0.1, Menu.TwoColumns)).toEqual(1)
		end
	end)
	it("is one column for no rows or a single row", function()
		expect(MenuMath.Columns(1, 0.12, 0.01, 0.01, 0.01, 2)).toEqual(1)
		expect(MenuMath.Lines(0, 2)).toEqual(0)
		expect(MenuMath.Lines(3, 2)).toEqual(2)
	end)
end)

return true
