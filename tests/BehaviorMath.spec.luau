--!strict
-- Round 18 wild behaviour maths: grounded locomotion, drift limit, freeze easing, the peek timeline, planned chase and shelter.
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.BehaviorMath)
local Behavior = require(Shared.data.Behavior)
local Species = require(Shared.data.Species)

describe("locomotion", function()
	it("never lifts below the ground except by design, and stays within the drift limit", function()
		local pose = Math.NewPose()
		for kind, _ in pairs(Behavior.styles) do
			for i = 0, 400 do
				Math.Locomote(pose, kind, i * 0.05, 1.3, nil)
				if kind == "hover" then
					expect(pose.dy > 0).toEqual(true)
				else
					expect(pose.dy >= -1e-9).toEqual(true)
				end
				expect(math.abs(pose.side) <= Behavior.MaxDriftStuds).toEqual(true)
			end
		end
	end)
	it("a hop rests on the ground while crouched and leaves it only in the arc", function()
		local pose = Math.NewPose()
		Math.Locomote(pose, "hop", 0.1, 0, nil)
		expect(pose.dy).toEqual(0)
		Math.Locomote(pose, "hop", Behavior.styles.hop.period * (Behavior.styles.hop.pause + (1 - Behavior.styles.hop.pause) / 2), 0, nil)
		expect(math.abs(pose.dy - Behavior.styles.hop.amp) < 1e-6).toEqual(true)
	end)
	it("a scuttle pauses between shuffles and is continuous across cycles", function()
		local pose = Math.NewPose()
		local style = Behavior.styles.scuttle
		Math.Locomote(pose, "scuttle", style.period * 0.999, 0, nil)
		local endSide = pose.side
		Math.Locomote(pose, "scuttle", style.period * 1.001, 0, nil)
		expect(math.abs(pose.side - endSide) < 0.05).toEqual(true)
	end)
end)

describe("the table", function()
	it("maps World 1 species to real locomotions", function()
		for id, kind in pairs(Behavior.locomotion) do
			expect(Species.ById[id] ~= nil).toEqual(true)
			expect(Behavior.styles[kind] ~= nil).toEqual(true)
		end
		expect(Behavior.locomotion.Mossbop).toEqual("hop")
		expect(Behavior.locomotion.Sparkfox).toEqual("trot")
		expect(Behavior.locomotion.Rocklobber).toEqual("scuttle")
	end)
	it("every species resolves to a known locomotion", function()
		for _, def in ipairs(Species.List) do
			local kind = Math.LocomotionOf(def.id, def.concept)
			expect(Behavior.styles[kind] ~= nil).toEqual(true)
		end
	end)
	it("keeps the planned rows off", function()
		expect(Behavior.chase.enabled).toEqual(false)
		expect(Behavior.shelter.enabled).toEqual(false)
	end)
end)

describe("freeze and weight", function()
	it("freezes inside catch range and on an encounter", function()
		expect(Math.Frozen(Behavior.FreezeStuds - 1, false)).toEqual(true)
		expect(Math.Frozen(40, true)).toEqual(true)
		expect(Math.Frozen(40, false)).toEqual(false)
	end)
	it("eases within 0..1 and the fast ease is quicker", function()
		local w = 1
		for _ = 1, 100 do
			w = Math.Weight(w, true, 0.016, false)
		end
		expect(w).toEqual(0)
		expect(Math.Weight(1, true, 0.05, true) < Math.Weight(1, true, 0.05, false)).toEqual(true)
		expect(Math.Weight(0.99, false, 1, false)).toEqual(1)
	end)
end)

describe("peek", function()
	it("fires only in the band between catch range and the trigger, once per cooldown", function()
		expect(Math.ShouldPeek(20, 100, false)).toEqual(true)
		expect(Math.ShouldPeek(Behavior.FreezeStuds - 1, 100, false)).toEqual(false)
		expect(Math.ShouldPeek(40, 100, false)).toEqual(false)
		expect(Math.ShouldPeek(20, 5, false)).toEqual(false)
		expect(Math.ShouldPeek(20, 100, true)).toEqual(false)
	end)
	it("ducks, leans out, holds, then recovers to zero", function()
		local _, lean0, bow0 = Math.Peek(0)
		expect(lean0).toEqual(0)
		expect(bow0).toEqual(0)
		local _, leanMid, _ = Math.Peek(Behavior.peek.duckSeconds + 1)
		expect(leanMid > 0.9).toEqual(true)
		local alive = Math.Peek(Math.PeekTotal() + 0.01)
		expect(alive).toEqual(false)
	end)
	it("tilts only after the player stands still", function()
		expect(Math.ShouldTilt(20, 0.5)).toEqual(false)
		expect(Math.ShouldTilt(20, 2)).toEqual(true)
	end)
	it("a joy hop is one arc that ends", function()
		expect(Math.Joy(0)).toEqual(0)
		expect(Math.Joy(Behavior.joy.seconds + 0.1)).toEqual(nil)
	end)
	it("leans toward the player", function()
		-- player on the body's right, body faces -Z (back = +Z): roll tips the top right (negative), no pitch
		local pitch, roll = Math.Lean(1, 0, 1, 0, 0, 1, 0.2)
		expect(math.abs(pitch) < 1e-9).toEqual(true)
		expect(roll < 0).toEqual(true)
		-- player in front (-Z): the top tips forward (negative pitch)
		local p2 = Math.Lean(0, -1, 1, 0, 0, 1, 0.2)
		expect(p2 < 0).toEqual(true)
	end)
end)

describe("planned behaviours (disabled)", function()
	it("do nothing while disabled", function()
		expect(Math.ChasePair(0, 0, 5, 0, 1000)).toEqual(false)
		local x = Math.ShelterOffset(0, 0, 10, 0, true)
		expect(x).toEqual(nil)
	end)
	it("keep their offsets inside the drift limit when enabled", function()
		Behavior.chase.enabled = true
		Behavior.shelter.enabled = true
		expect(Math.ChasePair(0, 0, 5, 0, 1000)).toEqual(true)
		expect(Math.ChasePair(0, 0, 50, 0, 1000)).toEqual(false)
		for i = 0, 40 do
			local x, z = Math.ChaseOffset(i * 0.1, 0)
			if x and z then
				expect(math.sqrt(x * x + z * z) <= Behavior.MaxDriftStuds + 1e-9).toEqual(true)
			end
		end
		local sx, sz = Math.ShelterOffset(0, 0, 10, 0, true)
		expect(sx ~= nil and sz ~= nil and math.sqrt((sx :: number) ^ 2 + (sz :: number) ^ 2) <= Behavior.MaxDriftStuds + 1e-9).toEqual(true)
		expect(Math.ShelterOffset(0, 0, 100, 0, true)).toEqual(nil)
		expect(Math.ShelterOffset(0, 0, 10, 0, false)).toEqual(nil)
		Behavior.chase.enabled = false
		Behavior.shelter.enabled = false
	end)
end)
return true
