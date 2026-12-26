--!strict
-- Shared.PlateMath: a wild nameplate's size clamp (Client.World.WildRenderer, data/Config NameplateMaxScreenShare). The plate is
-- 7 by 2 studs; Roblox's default camera field of view is 70 degrees.
local Shared = game:GetService("ReplicatedStorage").Shared
local PlateMath = require(Shared.PlateMath)
local Config = require(Shared.data.Config)

local STUDS_TALL = 2
local FOV = 70
local SHARE = Config.NameplateMaxScreenShare
local MIN = Config.NameplateMinScale

describe("PlateMath", function()
	it("leaves a plate at range exactly as it was (readable as before)", function()
		for _, distance in ipairs({ 15, 20, 40, Config.NameplateDistance }) do
			expect(PlateMath.Scale(distance, STUDS_TALL, FOV, SHARE, MIN)).toEqual(1)
		end
	end)
	it("holds a near plate at the share of the screen, whatever the distance inside the clamp", function()
		for _, distance in ipairs({ 0.5, 1, 3, 6, 10 }) do
			local scale = PlateMath.Scale(distance, STUDS_TALL, FOV, SHARE, MIN)
			assert(scale < 1, "no clamp at " .. distance)
			local share = PlateMath.Share(distance, STUDS_TALL * scale, FOV)
			assert(math.abs(share - SHARE) < 1e-9 or scale == MIN, "share " .. share .. " at " .. distance)
		end
	end)
	it("is continuous where the clamp starts and never grows as the camera comes closer", function()
		local edge = STUDS_TALL / (2 * math.tan(math.rad(FOV) / 2) * SHARE)
		expect(math.abs(PlateMath.Scale(edge * 0.999, STUDS_TALL, FOV, SHARE, MIN) - 1) < 0.01).toEqual(true)
		local last = math.huge
		for step = 600, 1, -1 do
			local distance = step / 10
			local scale = PlateMath.Scale(distance, STUDS_TALL, FOV, SHARE, MIN)
			local px = PlateMath.Share(distance, STUDS_TALL * scale, FOV)
			-- under about 0.7 studs (the camera nearly inside the plate) the floor scale holds instead
			assert(px <= SHARE + 1e-9 or scale == MIN, "taller than the share at " .. distance)
			assert(scale <= last + 1e-12, "the scale grew at " .. distance)
			last = scale
		end
	end)
	it("keeps both lines over the 14 px floor at the clamp on an iPhone SE (375 px tall)", function()
		-- WildRenderer: the name is 0.55 of the plate, the tier line 0.45.
		local plate = SHARE * 375
		assert(0.45 * plate >= 14, "the tier line is " .. 0.45 * plate .. " px")
	end)
	it("never answers under the floor scale, nor for a camera inside the plate", function()
		expect(PlateMath.Scale(0, STUDS_TALL, FOV, SHARE, MIN)).toEqual(MIN)
		expect(PlateMath.Scale(-1, STUDS_TALL, FOV, SHARE, MIN)).toEqual(MIN)
	end)
end)

describe("PlateMath.StackLifts", function()
	local RADIUS, STEP = Config.NameplateStackRadiusStuds, Config.NameplateStackStepStuds
	it("leaves a lone alien and a far pair where they were", function()
		expect(PlateMath.StackLifts({ 0 }, { 0 }, RADIUS, STEP)[1]).toEqual(0)
		local lifts = PlateMath.StackLifts({ 0, RADIUS + 1 }, { 0, 0 }, RADIUS, STEP)
		expect(lifts[1]).toEqual(0)
		expect(lifts[2]).toEqual(0)
	end)
	it("lifts the later of two side-by-side aliens one step, never the first", function()
		local lifts = PlateMath.StackLifts({ 0, 3 }, { 0, 0 }, RADIUS, STEP)
		expect(lifts[1]).toEqual(0)
		expect(lifts[2]).toEqual(STEP)
	end)
	it("stacks three in a clump one step apart, and the step clears a plate's height", function()
		local lifts = PlateMath.StackLifts({ 0, 2, 1 }, { 0, 1, 3 }, RADIUS, STEP)
		expect(lifts[1]).toEqual(0)
		expect(lifts[2]).toEqual(STEP)
		expect(lifts[3]).toEqual(2 * STEP)
		assert(STEP > Config.NameplateStudsH, "a step is shorter than a plate")
	end)
end)
describe("PlateMath.Stack (a crowd's plates never climb into the compass strip)", function()
	local RADIUS, STEP = Config.NameplateStackRadiusStuds, Config.NameplateStackStepStuds
	local DEPTH = require(Shared.data.Hud).Plates.StackMaxDepth
	it("lifts like StackLifts below the depth limit", function()
		local lifts, keeps = PlateMath.Stack({ 0, 3, 1 }, { 0, 0, 3 }, RADIUS, STEP, DEPTH)
		expect(lifts[1]).toEqual(0)
		expect(lifts[2]).toEqual(STEP)
		expect(lifts[3]).toEqual(2 * STEP)
		expect(keeps[1] and keeps[2] and keeps[3]).toEqual(true)
	end)
	it("drops the plate of an alien that would stand past the depth limit, and the highest kept lift stays under it", function()
		local xs, zs = { 0, 1, 2, 3, 4 }, { 0, 0, 0, 0, 0 } -- five in a clump
		local lifts, keeps = PlateMath.Stack(xs, zs, RADIUS, STEP, DEPTH)
		local highest = 0
		for index = 1, #xs do
			if keeps[index] then
				highest = math.max(highest, lifts[index])
			else
				expect(lifts[index]).toEqual(0)
			end
		end
		expect(highest <= (DEPTH - 1) * STEP).toEqual(true)
		expect(keeps[DEPTH]).toEqual(true)
		expect(keeps[DEPTH + 1]).toEqual(false)
		expect(keeps[DEPTH + 2]).toEqual(false)
	end)
	it("does not count a dropped plate as a neighbour below a later one in another clump", function()
		-- 1..4 clump at x 0 to 3 (the fourth is dropped at depth 3); the fifth stands 10 studs off the dropped one but beside the first three
		local lifts, keeps = PlateMath.Stack({ 0, 1, 2, 3, 6 }, { 0, 0, 0, 0, 0 }, RADIUS, STEP, DEPTH)
		expect(keeps[4]).toEqual(false)
		expect(keeps[5]).toEqual(false) -- three kept plates within the radius: depth reached
		expect(lifts[5]).toEqual(0)
	end)
end)
describe("PlateMath.Shown (the clean HUD's nameplate budget)", function()
	local HudData = require(Shared.data.Hud)
	local P = HudData.Plates
	local function shown(distances: { number }): { boolean }
		return PlateMath.Shown(distances, P.MaxShown, Config.NameplateDistance)
	end
	local function count(flags: { boolean }): number
		local n = 0
		for _, flag in ipairs(flags) do
			if flag then
				n += 1
			end
		end
		return n
	end
	it("shows a lone alien in range and none out of range", function()
		expect(shown({ 40 })[1]).toEqual(true)
		expect(shown({ Config.NameplateDistance + 1 })[1]).toEqual(false)
		expect(shown({ math.huge })[1]).toEqual(false)
	end)
	it("shows the nearest five and no more when they stand beyond 15 studs", function()
		local flags = shown({ 50, 20, 40, 25, 55, 22, 35, 30 })
		expect(count(flags)).toEqual(P.MaxShown)
		-- the five nearest are 20, 22, 25, 30 and 35
		expect(flags[2]).toEqual(true)
		expect(flags[6]).toEqual(true)
		expect(flags[4]).toEqual(true)
		expect(flags[8]).toEqual(true)
		expect(flags[7]).toEqual(true)
		expect(flags[1]).toEqual(false)
		expect(flags[3]).toEqual(false)
		expect(flags[5]).toEqual(false)
	end)
	it("keeps the cap of five even when more aliens stand close (six at 8 to 9 studs draw five, job 65)", function()
		local flags = shown({ 8, 8.5, 9, 8.2, 8.8, 9 })
		expect(count(flags)).toEqual(P.MaxShown)
		expect(flags[6]).toEqual(false) -- the sixth in order at the farthest distance loses
		local near = shown({ 3, 4, 5, 6, 7, 8, 9, 40, 41 })
		expect(count(near)).toEqual(P.MaxShown)
		for index = 1, P.MaxShown do
			expect(near[index]).toEqual(true) -- the nearest five win
		end
		expect(near[6]).toEqual(false)
	end)
	it("lets a far alien in when fewer than five stand near", function()
		local flags = shown({ 5, 6, 50 })
		expect(count(flags)).toEqual(3)
	end)
	it("keeps the order of two aliens at the same distance, so the choice never flickers", function()
		local flags = PlateMath.Shown({ 30, 30, 30 }, 2, 60)
		expect(flags[1]).toEqual(true)
		expect(flags[2]).toEqual(true)
		expect(flags[3]).toEqual(false)
	end)
	it("a hidden alien takes no place", function()
		local flags = PlateMath.Shown({ math.huge, 30, 31, 32, 33, 34 }, 5, 60)
		expect(flags[1]).toEqual(false)
		expect(count(flags)).toEqual(5)
	end)
	it("shows the tier line only within its distance, and a node's plate by the marker rule", function()
		expect(PlateMath.TierShown(P.TierStuds, P.TierStuds)).toEqual(true)
		expect(PlateMath.TierShown(P.TierStuds + 0.1, P.TierStuds)).toEqual(false)
		expect(PlateMath.NodeRange(false, P.NodeStuds, P.NodeTargetStuds)).toEqual(P.NodeStuds)
		expect(PlateMath.NodeRange(true, P.NodeStuds, P.NodeTargetStuds)).toEqual(P.NodeTargetStuds)
		assert(P.NodeTargetStuds > Config.NameplateDistance, "a marker's node is not farther than a wild plate")
	end)
	it("keeps the budget inside the plate's own range", function()
		assert(P.TierStuds <= Config.NameplateDistance, "the tier line is drawn farther than the plate")
		assert(P.NodeStuds <= Config.NameplateDistance, "a node's plate is drawn farther than a wild one")
	end)
end)

describe("PlateMath.Collapse and OnlyGuided (Round 19A)", function()
	local RADIUS = 10
	it("four Pips in a group show one plate, the nearest to the player", function()
		local keeps = PlateMath.Collapse({ "Pip", "Pip", "Pip", "Pip" }, { 0, 2, 4, 3 }, { 0, 1, 0, 2 }, { 9, 5, 7, 6 }, RADIUS)
		expect(keeps[1]).toEqual(false)
		expect(keeps[2]).toEqual(true)
		expect(keeps[3]).toEqual(false)
		expect(keeps[4]).toEqual(false)
	end)
	it("different species and far-apart groups keep their own plates", function()
		local keeps = PlateMath.Collapse({ "Pip", "Moop", "Pip" }, { 0, 1, 40 }, { 0, 0, 0 }, { 5, 6, 7 }, RADIUS)
		expect(keeps[1]).toEqual(true)
		expect(keeps[2]).toEqual(true)
		expect(keeps[3]).toEqual(true)
	end)
	it("a hidden alien neither keeps a plate nor swallows its neighbours", function()
		local keeps = PlateMath.Collapse({ "Pip", "Pip" }, { 0, 1 }, { 0, 0 }, { math.huge, 8 }, RADIUS)
		expect(keeps[1]).toEqual(false)
		expect(keeps[2]).toEqual(true)
	end)
	it("equal distances keep the earlier alien (no flicker)", function()
		local keeps = PlateMath.Collapse({ "Pip", "Pip" }, { 0, 1 }, { 0, 0 }, { 5, 5 }, RADIUS)
		expect(keeps[1]).toEqual(true)
		expect(keeps[2]).toEqual(false)
	end)
	it("OnlyGuided shows the guided alien alone, or none", function()
		local shown = PlateMath.OnlyGuided(4, 3)
		expect(shown[1]).toEqual(false)
		expect(shown[3]).toEqual(true)
		expect(shown[4]).toEqual(false)
		local none = PlateMath.OnlyGuided(2, 0)
		expect(none[1] or none[2]).toEqual(false)
	end)
end)

return true
