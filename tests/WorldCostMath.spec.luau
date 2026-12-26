--!strict
-- Shared.WorldCostMath: the Round 19A render-cost rules are exact (a box is pruned only inside another, a solid face is buried only
-- where the ground around it reaches its top) and the data/WorldCost numbers are whole.
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.WorldCostMath)
local WorldCost = require(Shared.data.WorldCost)

local cost: Math.Cost = WorldCost

local function box(sx: number, sy: number, sz: number, x: number, y: number, z: number, extra: { [string]: any }?): any
	local b: any = { size = { sx, sy, sz }, at = { x, y, z }, color = "FFFFFF", material = "SmoothPlastic" }
	for k, v in pairs(extra or {}) do
		b[k] = v
	end
	return b
end

describe("WorldCostMath", function()
	it("prunes a box wholly inside another and keeps the base", function()
		local kept = Math.Prune({ box(1, 1, 1, 0, 0.5, 0), box(4, 4, 4, 0, 3, 0), box(1, 1, 1, 0, 3, 0) }, cost)
		expect(#kept).toEqual(2)
		expect(kept[1].index).toEqual(1)
		expect(kept[2].index).toEqual(2)
	end)
	it("keeps a rotated, neon, colliding or merely touching box", function()
		local outer = box(4, 4, 4, 0, 3, 0)
		expect(#Math.Prune({ box(1, 1, 1, 0, 0.5, 0), outer, box(1, 1, 1, 0, 3, 0, { yaw = 30 }) }, cost)).toEqual(3)
		expect(#Math.Prune({ box(1, 1, 1, 0, 0.5, 0), outer, box(1, 1, 1, 0, 3, 0, { neon = true }) }, cost)).toEqual(3)
		expect(#Math.Prune({ box(1, 1, 1, 0, 0.5, 0), outer, box(1, 1, 1, 0, 3, 0, { collide = true }) }, cost)).toEqual(3)
		expect(#Math.Prune({ box(1, 1, 1, 0, 0.5, 0), outer, box(1, 1, 4, 0, 3, 0) }, cost)).toEqual(3)
	end)
	it("drops shadows of petals, specks and flush tufts but not trunks or canopy blocks", function()
		expect(Math.CastsShadow(box(2.7, 0.12, 0.2, 0, 5, 0), 1, cost)).toEqual(false)
		expect(Math.CastsShadow(box(0.5, 0.5, 0.5, 0, 3, 0), 1, cost)).toEqual(false)
		expect(Math.CastsShadow(box(0.8, 0.8, 0.8, 0, 0.4, 0), 1, cost)).toEqual(false)
		expect(Math.CastsShadow(box(0.5, 3, 0.5, 0, 1.5, 0, { collide = true }), 1, cost)).toEqual(true)
		expect(Math.CastsShadow(box(2.2, 1, 2.2, 0, 9.8, 0), 1, cost)).toEqual(true)
		expect(Math.CastsShadow(box(2, 0.35, 2, 0, 10, 0, { roll = 30 }), 1, cost)).toEqual(true)
	end)
	it("finds a flush bottom", function()
		expect(Math.BottomFlush(box(1, 1, 1, 0, 0.5, 0), 1, cost)).toEqual(true)
		expect(Math.BottomFlush(box(1, 1, 1, 0, 2, 0), 1, cost)).toEqual(false)
	end)
	it("buries only the solid faces the ground reaches", function()
		local function ground(x: number, z: number): number?
			if x < 0 then
				return 5
			end
			return 0
		end
		local b = Math.SolidBuried(0, 0, 0, 4, 3, 4, 2, cost, ground)
		expect(b.bottom).toEqual(true) -- ground 0 under it
		expect(b.left).toEqual(true) -- the ground west of it is 5, over its 3 top
		expect(b.right).toEqual(false)
		expect(b.back).toEqual(false)
		local off = Math.SolidBuried(0, 1, 0, 4, 3, 4, 2, cost, ground)
		expect(off.bottom).toEqual(false) -- ground 0 is under its bottom at 1
		local edge = Math.SolidBuried(0, 0, 0, 4, 3, 4, 2, cost, function(x: number, z: number): number?
			return if x > 4 then nil else 9
		end)
		expect(edge.right).toEqual(false) -- past the map nothing covers it
	end)
	it("has whole Cost numbers", function()
		for key, value in pairs(cost :: any) do
			expect(type(value)).toEqual("number")
			expect(value >= 0).toEqual(true)
			expect(key ~= "").toEqual(true)
		end
	end)
end)

return true
