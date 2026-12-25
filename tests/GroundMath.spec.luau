--!strict
-- Round 19A grounded creature maths: rest offset 0, the airborne share of a cycle, per-individual phases, hover rows.
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.GroundMath)
local Behavior = require(Shared.data.Behavior)
local Species = require(Shared.data.Species)

local function groundSpecies(): { string }
	local out: { string } = {}
	for id, kind in pairs(Behavior.locomotion) do
		if kind ~= "hover" then
			table.insert(out, id)
		end
	end
	return out
end

describe("ground species", function()
	it("every ground species has a style and every style is complete", function()
		for _, id in ipairs(groundSpecies()) do
			local style = Math.StyleOf(id, Behavior.locomotion[id])
			expect(style ~= nil).toEqual(true)
			expect(Math.Length(style :: Behavior.GroundStyle) > 0).toEqual(true)
		end
	end)
	it("rests on the ground: lift exactly 0 outside an action, never below 0 inside it", function()
		local pose = Math.NewPose()
		for _, id in ipairs(groundSpecies()) do
			local style = Math.StyleOf(id, Behavior.locomotion[id]) :: Behavior.GroundStyle
			for _, seed in ipairs({ 11, 4242, 90001 }) do
				local cursor = Math.NewCursor(style, seed, 0)
				for i = 0, 6000 do
					local t = i * 0.1
					Math.Advance(cursor, style, seed, t)
					Math.Pose(pose, style, cursor, seed, t)
					expect(pose.dy >= 0).toEqual(true)
					if t < cursor.start or t >= cursor.start + Math.Length(style) then
						expect(pose.dy).toEqual(0)
					end
					expect(math.abs(pose.fwd) <= Behavior.MaxDriftStuds).toEqual(true)
					expect(math.abs(pose.side) <= Behavior.MaxDriftStuds).toEqual(true)
				end
			end
		end
	end)
	it("spends at most 20% of the time off the ground", function()
		local pose = Math.NewPose()
		local g = Behavior.grounded
		for _, id in ipairs(groundSpecies()) do
			local style = Math.StyleOf(id, Behavior.locomotion[id]) :: Behavior.GroundStyle
			expect(Math.AirborneBound(style) <= g.maxAirborneShare).toEqual(true)
			for _, seed in ipairs({ 3, 777, 31337 }) do
				local cursor = Math.NewCursor(style, seed, 0)
				local air, total = 0, 0
				for i = 0, 36000 do
					local t = i * 0.05
					Math.Advance(cursor, style, seed, t)
					Math.Pose(pose, style, cursor, seed, t)
					total += 1
					if pose.dy > g.airborneThreshold then
						air += 1
					end
				end
				expect(air / total <= g.maxAirborneShare).toEqual(true)
			end
		end
	end)
	it("two individuals do not move in step", function()
		local a = Math.SeedOf("2f1c8b60-aaaa")
		local b = Math.SeedOf("9d3e7a12-bbbb")
		expect(a ~= b).toEqual(true)
		for _, id in ipairs(groundSpecies()) do
			local style = Math.StyleOf(id, Behavior.locomotion[id]) :: Behavior.GroundStyle
			expect(Math.Wait(style, a, 0) ~= Math.Wait(style, b, 0)).toEqual(true)
			expect(Math.Wait(style, a, 5) ~= Math.Wait(style, b, 5)).toEqual(true)
			local w = Math.Wait(style, a, 3)
			expect(w >= style.waitMin and w <= style.waitMax).toEqual(true)
		end
	end)
	it("a hop crouches before it leaves the ground and bows on landing", function()
		local style = Behavior.grounded.styles.hop
		local pose = Math.NewPose()
		local cursor: Math.Cursor = { index = 0, start = 10, lastEnd = 0 }
		Math.Pose(pose, style, cursor, 5, 10 + style.anticipate * 0.9)
		expect(pose.dy).toEqual(0)
		expect(pose.pitch < 0).toEqual(true)
		Math.Pose(pose, style, cursor, 5, 10 + style.anticipate + style.hopSeconds / 2)
		expect(math.abs(pose.dy - style.amp) < 1e-6).toEqual(true)
	end)
	it("a mover's action is continuous across the end of an action", function()
		local style = Behavior.grounded.styles.trot
		local seed = 12
		local pose = Math.NewPose()
		local cursor = Math.NewCursor(style, seed, 0)
		local last = 0
		local prev: number? = nil
		for i = 0, 4000 do
			local t = i * 0.02
			Math.Advance(cursor, style, seed, t)
			Math.Pose(pose, style, cursor, seed, t)
			if prev then
				expect(math.abs(pose.fwd - prev) < 0.2).toEqual(true)
			end
			prev = pose.fwd
			last = t
		end
		expect(last > 0).toEqual(true)
	end)
end)

describe("hoverers", function()
	it("every hover species has a row with a rest height in range, a bob under it and a shadow", function()
		local g = Behavior.grounded
		for id, kind in pairs(Behavior.locomotion) do
			if kind == "hover" then
				local row = g.hover[id]
				expect(row ~= nil).toEqual(true)
				expect(row.rest >= g.hoverRestMin and row.rest <= g.hoverRestMax).toEqual(true)
				expect(row.amp < row.rest).toEqual(true)
				expect(row.shadow > 0).toEqual(true)
				expect(#row.why > 0).toEqual(true)
				expect(Species.ById[id] ~= nil).toEqual(true)
			end
		end
		for id, row in pairs(g.hover) do
			expect(Behavior.locomotion[id]).toEqual("hover")
			expect(row.rest > 0).toEqual(true)
		end
	end)
	it("a hoverer stays above its rest minus its bob and sways differently per individual", function()
		local row = Behavior.grounded.hover.Glimmo
		local pose = Math.NewPose()
		local lowest = math.huge
		for i = 0, 1000 do
			Math.Hover(pose, row, 5, i * 0.05)
			lowest = math.min(lowest, pose.dy)
		end
		expect(lowest >= row.rest - row.amp - 1e-9).toEqual(true)
		local a, b = Math.NewPose(), Math.NewPose()
		Math.Hover(a, row, Math.SeedOf("aaa"), 3)
		Math.Hover(b, row, Math.SeedOf("bbb"), 3)
		expect(a.dy ~= b.dy).toEqual(true)
	end)
end)

return true
