--!strict
-- Shared.WorldCostMath: the pure rules Services/Meadow uses under Flags.Round19A to build the world with fewer shadow casters, Texture
-- objects and parts without changing what a player sees. Every number is data/WorldCost. Pure (no Instance), so a spec runs them.
--   Prune        a recipe box wholly inside another opaque, unrotated box of the same prop can never be seen: it is not built.
--   CastsShadow  a recipe box too thin, too small or lying flush on the ground casts no shadow anyone can read.
--   BottomFlush  a recipe box standing on the ground has a bottom face nothing sees.
--   SolidBuried  which faces of a roof or deck are inside the ground around it (nothing can see a Texture there).
local Types = require(script.Parent.types.Types)

local WorldCostMath = {}

export type Cost = {
	shadowMinThickness: number, -- studs: a box thinner than this on any axis casts no shadow
	shadowMinVolume: number, -- cubic studs: a box smaller than this casts none
	shadowFlushTop: number, -- studs: a box whose top is at or under this and whose bottom is flush casts none
	flushTolerance: number, -- studs: how far above y 0 a bottom may be and still count as flush
	containEpsilon: number, -- studs of margin a box must have inside another to be pruned
	buriedEpsilon: number, -- studs: probe distance outside a solid's face, and the slack on the height compare
	pruneContained: number, -- 1 on: build no box wholly inside another
	cullMapEdgeFaces: number, -- 1 on: no Texture on a face that looks out past the map edge
	cullBuriedFaces: number, -- 1 on: no Texture on a roof or deck face inside the ground
	cullFlushBottoms: number, -- 1 on: no Texture on the bottom of a recipe box flush on the ground
	chunkAtomic: number, -- 1 on: ground chunk Models stream whole
	decorTagBelow: number, -- studs: a prop shorter than this is tagged Decor for a distance rule
}

export type Kept = { index: number, box: Types.RecipeBox }

local function unrotated(box: Types.RecipeBox): boolean
	return (box.roll or 0) == 0 and (box.yaw or 0) == 0
end

-- True when `inner` lies wholly inside `outer`, both unrotated, with `eps` to spare on every side.
function WorldCostMath.Contains(outer: Types.RecipeBox, inner: Types.RecipeBox, eps: number): boolean
	if not (unrotated(outer) and unrotated(inner)) then
		return false
	end
	for axis = 1, 3 do
		if math.abs(inner.at[axis] - outer.at[axis]) + inner.size[axis] / 2 > outer.size[axis] / 2 - eps then
			return false
		end
	end
	return true
end

-- The boxes to build, with their original positions (the first box is the prop's base and anchor and always stays; a neon, tiled or
-- colliding box stays; only a box inside a box that is itself kept, so a pile of equal boxes keeps one).
function WorldCostMath.Prune(boxes: { Types.RecipeBox }, cost: Cost): { Kept }
	local kept: { Kept } = {}
	for index, box in ipairs(boxes) do
		local hidden = false
		if cost.pruneContained == 1 and index > 1 and not box.neon and not box.collide and box.tile == nil then
			for other, outer in ipairs(boxes) do
				if other ~= index and (other < index or not WorldCostMath.Contains(box, outer, cost.containEpsilon)) and WorldCostMath.Contains(outer, box, cost.containEpsilon) then
					hidden = true
					break
				end
			end
		end
		if not hidden then
			table.insert(kept, { index = index, box = box })
		end
	end
	return kept
end

-- Whether a recipe box (at `scale`) is worth a shadow. A colliding box (trunk, rock, fence) always is.
function WorldCostMath.CastsShadow(box: Types.RecipeBox, scale: number, cost: Cost): boolean
	if box.collide then
		return true
	end
	local sx, sy, sz = box.size[1] * scale, box.size[2] * scale, box.size[3] * scale
	if math.min(sx, sy, sz) < cost.shadowMinThickness or sx * sy * sz < cost.shadowMinVolume then
		return false
	end
	local bottom, top = (box.at[2] - box.size[2] / 2) * scale, (box.at[2] + box.size[2] / 2) * scale
	if unrotated(box) and bottom <= cost.flushTolerance and top <= cost.shadowFlushTop then
		return false
	end
	return true
end

-- Whether the bottom face of a recipe box sits on the ground (unrotated, bottom at or under the tolerance).
function WorldCostMath.BottomFlush(box: Types.RecipeBox, scale: number, cost: Cost): boolean
	return unrotated(box) and (box.at[2] - box.size[2] / 2) * scale <= cost.flushTolerance
end

export type Buried = { bottom: boolean, right: boolean, left: boolean, back: boolean, front: boolean }

-- Which faces of the box x0..x1, y0..y1, z0..z1 are inside the ground. `heightAt(x, z)` is the ground top at a point, or nil past the
-- map. The bottom is buried when the ground under every sampled point reaches y0; a side when the ground just outside it, along the
-- whole face, reaches y1. Right is +X, Left -X, Back +Z, Front -Z. Samples are at most `step` apart.
function WorldCostMath.SolidBuried(x0: number, y0: number, z0: number, x1: number, y1: number, z1: number, step: number, cost: Cost, heightAt: (number, number) -> number?): Buried
	local eps = cost.buriedEpsilon
	local function samples(a: number, b: number): { number }
		local n = math.max(1, math.ceil((b - a) / step))
		local out = {}
		for k = 0, n do
			table.insert(out, math.clamp(a + (b - a) * k / n, a + 0.001, b - 0.001))
		end
		return out
	end
	local xs, zs = samples(x0, x1), samples(z0, z1)
	local function reaches(level: number, points: { { number } }): boolean
		for _, p in ipairs(points) do
			local h = heightAt(p[1], p[2])
			if h == nil or h < level - eps then
				return false
			end
		end
		return true
	end
	local under, right, left, back, front = {}, {}, {}, {}, {}
	for _, x in ipairs(xs) do
		for _, z in ipairs(zs) do
			table.insert(under, { x, z })
		end
	end
	for _, z in ipairs(zs) do
		table.insert(right, { x1 + eps, z })
		table.insert(left, { x0 - eps, z })
	end
	for _, x in ipairs(xs) do
		table.insert(back, { x, z1 + eps })
		table.insert(front, { x, z0 - eps })
	end
	return {
		bottom = reaches(y0, under),
		right = reaches(y1, right),
		left = reaches(y1, left),
		back = reaches(y1, back),
		front = reaches(y1, front),
	}
end

return WorldCostMath
