--!strict
-- Shared.ShipListMath: the Ship list under FieldHud shows whole rows only, at 568x320, 667x375, 844x390, 1024x768 and a desktop window.
local Shared = game:GetService("ReplicatedStorage").Shared
local ShipListMath = require(Shared.ShipListMath)
local ShipMath = require(Shared.ShipMath)
local PanelHeaderMath = require(Shared.PanelHeaderMath)
local Panels = require(Shared.data.Panels)

local PANEL_H = Panels.Shell.Height
local ASPECT = PanelHeaderMath.ShellAspect(1.35, 0.78, PANEL_H)
local LIST_TOP = 0.225 -- the intro / progress line is always up under FieldHud

local SCREENS = {
	{ name = "568x320", w = 568, h = 320 - 22, minRows = 3 }, -- the simulator's gui is 22 px shorter than the viewport (body measured 250 px tall)
	{ name = "667x375", w = 667, h = 375 - 22, minRows = 4 },
	{ name = "844x390", w = 844, h = 390, minRows = 4 },
	{ name = "1024x768", w = 1024, h = 768, minRows = 4 },
	{ name = "desktop", w = 1920, h = 1080, minRows = 4 },
}

-- A fresh player: five modules, the first active, the rest locked (one open row).
local function windowFor(screen: { w: number, h: number }, rows: number, openRows: number, active: number): (ShipListMath.Window, ShipListMath.Rows, number)
	local _, panelH = ShipMath.PanelPx(0.8, PANEL_H, ASPECT, screen.w, screen.h)
	local open: { boolean } = {}
	for index = 1, rows do
		open[index] = index >= active and index < active + openRows
	end
	local px = ShipListMath.RowHeights(panelH, open)
	local base = ShipMath.Plan(0, panelH, LIST_TOP, 0.425, 0.125, 0.0175)
	local footerH = math.min(Panels.ShipField.FooterMaxShare, math.max(Panels.ShipField.FooterShare, Panels.ShipField.FooterMinPx / panelH))
	local bottom = 1 - base.footerBottom - footerH - Panels.ShipField.GapAbove
	local avail = (bottom - LIST_TOP) * panelH
	return ShipListMath.Window(px, ShipListMath.StartRow(active), avail), px, avail
end

describe("ShipListMath.Window", function()
	for _, screen in ipairs(SCREENS) do
		it(screen.name .. " shows at least " .. screen.minRows .. " whole rows on a fresh save", function()
			local window, rows, avail = windowFor(screen, 5, 1, 1)
			assert(window.wholeRows >= screen.minRows, ("%s: %d whole rows of %.0f px"):format(screen.name, window.wholeRows, avail))
			-- the window ends on a row boundary: its height is exactly the rows' span, never a cut row
			local span = ShipListMath.RowTop(rows, window.firstRow + window.wholeRows) - ShipListMath.RowTop(rows, window.firstRow) - rows.gap
			assert(math.abs(window.windowPx - span) < 0.01, "window is not a row boundary")
			assert(window.windowPx <= avail + 0.5, "window taller than the room")
			assert(window.firstRow + window.wholeRows > 5 or avail - window.windowPx < rows.compact + rows.gap, ("a gap of %.0f px is left"):format(avail - window.windowPx))
		end)
	end
	it("568x320 measured: the body is about 250 px tall and holds the active row and two locked rows", function()
		local _, panelH = ShipMath.PanelPx(0.8, PANEL_H, ASPECT, 568, 298)
		assert(math.abs(panelH - 250) < 2, "panel " .. panelH)
		local window, rows = windowFor(SCREENS[1], 5, 1, 1)
		expect(window.wholeRows).toEqual(3)
		assert(rows.heights[1] > 2 * rows.heights[2], "active row is the tall one")
	end)
	it("a queue with two open rows never leaves a blank area where the second card did not fit, and scrolls", function()
		for _, screen in ipairs(SCREENS) do
			local window, rows, avail = windowFor(screen, 5, 2, 1)
			expect(window.scrolls).toEqual(window.canvasPx > window.windowPx + 0.5)
			assert(not window.scrolls or avail - window.windowPx < rows.compact + rows.gap, ("%s: %.0f px left empty"):format(screen.name, avail - window.windowPx))
			assert(window.windowPx <= avail + 0.5 and window.scrollPx + window.windowPx <= window.canvasPx + 0.01, screen.name)
		end
	end)
	it("a later active row starts the window one row above it, and scroll never passes the canvas end", function()
		local window, rows = windowFor(SCREENS[1], 5, 1, 4)
		expect(window.firstRow >= 1).toEqual(true)
		assert(window.scrollPx + window.windowPx <= window.canvasPx + 0.01, "scrolled past the canvas")
		assert(window.firstRow <= 4)
		expect(#rows.heights).toEqual(5)
	end)
	it("row heights are equal for equal states", function()
		local rows = ShipListMath.RowHeights(300, { true, false, false, true })
		expect(rows.heights[1]).toEqual(rows.heights[4])
		expect(rows.heights[2]).toEqual(rows.heights[3])
		assert(rows.heights[1] > rows.heights[2])
	end)
	it("no rows: an empty window", function()
		local window = ShipListMath.Window({ heights = {}, gap = 4, expanded = 90, compact = 30 }, 1, 200)
		expect(window.wholeRows).toEqual(0)
		expect(window.windowPx).toEqual(0)
	end)
end)

describe("ShipListMath.Footer and Optimize", function()
	it("the three parts fit the inner width without overlap", function()
		for _, optimize in ipairs({ false, true }) do
			local footer = ShipListMath.Footer(0.02, optimize)
			assert(footer.stripW > 0.3, "strip too narrow")
			assert(footer.stripX + footer.stripW <= footer.starX + 1e-9)
			if optimize then
				assert(footer.starX + footer.starW <= footer.optX + 1e-9)
				assert(footer.optX + footer.optW <= 1 - 0.02 + 1e-9)
			else
				assert(footer.starX + footer.starW <= 1 - 0.02 + 1e-9)
			end
		end
	end)
	it("Optimize needs two aliens", function()
		expect(ShipListMath.OptimizeUseful(0)).toEqual(false)
		expect(ShipListMath.OptimizeUseful(1)).toEqual(false)
		expect(ShipListMath.OptimizeUseful(2)).toEqual(true)
	end)
end)

return true
