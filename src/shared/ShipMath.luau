--!strict
-- Shared.ShipMath: the Ship panel's layout arithmetic (numbers in data/Panels.Ship; tests/ShipMath.spec.luau checks it). The panel
-- is a fixed shape of the screen, so its pixel size is known from the viewport; a phone's panel is short, so the module list keeps a
-- pixel floor on its rows and scrolls, and the parts under it move to clear each other and the panel's edge.

local BlockMath = require(script.Parent.BlockMath)
local Panels = require(script.Parent.data.Panels)

export type Plan = {
	compact: boolean, -- a short (phone) panel: short strings, the list scrolls on its row floors
	short: boolean, -- a narrow panel: the intro line and the strip's unlock line use their short strings
	listY: number, -- the list's top and bottom, of the panel
	listBottom: number,
	stripY: number, -- the next-stop strip's top, of the panel
	footerBottom: number, -- the footer buttons' bottom edge, as a share of the panel above its bottom
	completeH: number, -- the label between the footer's buttons: its height, of the panel
	canvas: number, -- the list's canvas height over its frame's (1 = no scrolling)
	expanded: number, -- row heights as shares of the canvas
	compactRow: number,
	gap: number,
}

local ShipMath = {}

-- The panel's px box on a `screenW` by `screenH` screen: `width` and `height` as shares of the screen under a constraint of `aspect`.
function ShipMath.PanelPx(width: number, height: number, aspect: number, screenW: number, screenH: number): (number, number)
	return BlockMath.FitPx(width, height, aspect, screenW, screenH)
end

-- The plan for a panel `panelW` by `panelH` px. `listTop` is where the list starts (under the intro line while it shows),
-- `rowExpanded`, `rowCompact`, `rowGap` the row shares of the list's frame the screen draws at full size.
function ShipMath.Plan(panelW: number, panelH: number, listTop: number, rowExpanded: number, rowCompact: number, rowGap: number): Plan
	local data = Panels.Ship
	local compact = panelH < data.CompactBelowPx
	local part = if compact then data.Compact else data.Wide
	local frameH = math.max(1, (part.ListBottom - listTop) * panelH)
	local canvas = 1
	if panelH > 0 then
		canvas = math.max(1, data.RowExpandedMinPx / (rowExpanded * frameH), data.RowCompactMinPx / (rowCompact * frameH))
	end
	return {
		compact = compact,
		short = panelW < data.ShortTextBelowPx,
		listY = listTop,
		listBottom = part.ListBottom,
		stripY = part.StripY,
		footerBottom = part.FooterBottom,
		completeH = part.CompleteH,
		canvas = canvas,
		expanded = rowExpanded, -- rows scale against the canvas, so the shares stay as drawn and the canvas grows instead
		compactRow = rowCompact,
		gap = rowGap,
	}
end

-- The plan with `open` of the `rows` rows drawn expanded (the active module and any that can be ordered ahead, Shared/ModuleQueue)
-- instead of one. Two open rows need more than the canvas the plan was sized for, so the canvas grows to hold them and every row
-- share shrinks by as much: each row keeps its pixel size and the list scrolls. With one open row, or when they fit, the plan is
-- returned as it is.
function ShipMath.WithOpenRows(plan: Plan, rows: number, open: number): Plan
	local need = open * plan.expanded + math.max(0, rows - open) * plan.compactRow + math.max(0, rows - 1) * plan.gap
	if open <= 1 or need <= 1 then
		return plan
	end
	local out = table.clone(plan)
	out.canvas = plan.canvas * need
	out.expanded = plan.expanded / need
	out.compactRow = plan.compactRow / need
	out.gap = plan.gap / need
	return out
end

-- Where row `index` (1 = first) starts, as a share of the canvas, with every row above it compact.
function ShipMath.RowTop(plan: Plan, index: number): number
	return (index - 1) * (plan.compactRow + plan.gap)
end

-- The scroll offset (a share of the canvas) that shows row `index` fully: its top, held inside the canvas's scrollable range.
function ShipMath.ScrollTo(plan: Plan, index: number): number
	local range = math.max(0, plan.canvas - 1) / plan.canvas -- the canvas share that is out of view when scrolled to the end
	return math.clamp(ShipMath.RowTop(plan, index), 0, range)
end

return ShipMath
