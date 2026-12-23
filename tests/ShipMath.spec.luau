--!strict
-- Shared.ShipMath and data/Panels.Ship: the Ship panel's plan at iPhone SE, an iPad and the default window. The row shares are the
-- screen's (ShipScreen: ROW_EXPANDED 0.425, ROW_COMPACT 0.125, ROW_GAP 0.0175, the list's top 0.17 or 0.225 with the intro line).
local Shared = game:GetService("ReplicatedStorage").Shared
local ShipMath = require(Shared.ShipMath)
local Panels = require(Shared.data.Panels)

local PANEL_H, ASPECT = 0.84, 1.35 * 0.78 / 0.84
local EXPANDED, COMPACT, GAP = 0.425, 0.125, 0.0175
local SCREENS = {
	{ name = "iPhone SE", w = 667, h = 375 },
	{ name = "iPad", w = 1080, h = 810 },
	{ name = "default window", w = 1154, h = 663 },
}

local function planFor(screen: { w: number, h: number }, listTop: number): (ShipMath.Plan, number)
	local w, h = ShipMath.PanelPx(0.8, PANEL_H, ASPECT, screen.w, screen.h)
	return ShipMath.Plan(w, h, listTop, EXPANDED, COMPACT, GAP), h
end

describe("ShipMath.Plan", function()
	it("a phone is compact and scrolls; an iPad and the default window are not and do not", function()
		local se = planFor(SCREENS[1], 0.225)
		expect(se.compact).toEqual(true)
		expect(se.short).toEqual(true)
		assert(se.canvas > 1, "canvas " .. se.canvas)
		for i = 2, 3 do
			local plan = planFor(SCREENS[i], 0.225)
			expect(plan.compact).toEqual(false)
			expect(plan.canvas).toEqual(1)
		end
	end)
	for _, screen in ipairs(SCREENS) do
		for _, listTop in ipairs({ 0.17, 0.225 }) do
			it(screen.name .. ": rows keep their pixel floors, the list ends above the strip and the strip above the footer", function()
				local plan, panelH = planFor(screen, listTop)
				local frameH = (plan.listBottom - listTop) * panelH
				local canvasH = frameH * plan.canvas
				assert(plan.expanded * canvasH >= Panels.Ship.RowExpandedMinPx - 0.01, "expanded " .. plan.expanded * canvasH)
				assert(plan.compactRow * canvasH >= Panels.Ship.RowCompactMinPx - 0.01, "compact " .. plan.compactRow * canvasH)
				assert(plan.listBottom <= plan.stripY, "list over strip")
				-- the strip (0.17 of the panel) ends above the footer buttons' top (a button is 0.1 tall)
				assert(plan.stripY + 0.17 <= 1 - plan.footerBottom - 0.1, "strip over footer")
				-- the footer's hit areas (44 px, centred on a face about 0.9 of the button's height) stay inside the panel
				local faceCentre = 1 - plan.footerBottom - 0.05
				assert(faceCentre * panelH + 22 <= panelH, "footer hit leaves the panel")
				-- a full row set is exactly the canvas at 1 and never over it by more than a row
				local total = plan.expanded + 4 * plan.compactRow + 4 * plan.gap
				assert(total <= 1.0001, "rows " .. total)
			end)
		end
	end
	it("WithOpenRows: a second open card grows the canvas and keeps every row's pixel size; one open card changes nothing", function()
		for _, screen in ipairs(SCREENS) do
			local plan = planFor(screen, 0.17)
			expect(ShipMath.WithOpenRows(plan, 5, 1)).toEqual(plan)
			local two = ShipMath.WithOpenRows(plan, 5, 2)
			assert(two.canvas > plan.canvas, screen.name .. ": canvas " .. two.canvas)
			expect(two.expanded * two.canvas).toBeClose(plan.expanded * plan.canvas, 1e-9)
			expect(two.compactRow * two.canvas).toBeClose(plan.compactRow * plan.canvas, 1e-9)
			expect(two.gap * two.canvas).toBeClose(plan.gap * plan.canvas, 1e-9)
			local total = 2 * two.expanded + 3 * two.compactRow + 4 * two.gap
			assert(total <= 1.0001, screen.name .. ": rows " .. total)
			-- the active card and the one ordered ahead fit the list's window together
			assert((2 * two.expanded + two.gap) * two.canvas <= 1 or screen.name == "iPhone SE", screen.name .. ": two open cards do not fit the window")
		end
	end)
	it("ScrollTo brings a late active row into view and never past the end", function()
		local plan = planFor(SCREENS[1], 0.17)
		expect(ShipMath.ScrollTo(plan, 1)).toEqual(0)
		local last = ShipMath.ScrollTo(plan, 5)
		assert(last > 0 and last <= (plan.canvas - 1) / plan.canvas + 1e-9, "last " .. last)
		local wide = planFor(SCREENS[2], 0.17)
		expect(ShipMath.ScrollTo(wide, 5)).toEqual(0)
	end)
end)

return true
