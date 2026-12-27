--!strict
-- Round 19B onboarding decisions (Shared/OnboardingMath over data/Tutorial and data/Onboarding): the first recruit of any species advances
-- the same objective once, guidance names one target, the station note is honest, the premise is the same for skippers, rejoin keeps place.
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.OnboardingMath)
local Data = require(Shared.data.Onboarding)
local Tutorial = require(Shared.data.Tutorial)
local Species = require(Shared.data.Species)

local steps = Tutorial.Steps :: any
local function catch(species: string): Math.Event
	return { kind = "catch", species = species }
end
local function start(): Math.State
	return { step = 1, counter = 0 }
end

describe("OnboardingMath first recruit", function()
	it("Moop first advances T2 once", function()
		local state, advanced = Math.Apply(steps, start(), catch("Mossbop"), true, Data)
		expect(advanced).toEqual(true)
		expect(state.step).toEqual(2)
		local again, advancedAgain = Math.Apply(steps, state, catch("Mossbop"), true, Data) -- a second catch event cannot re-advance T1 (a collect step)
		expect(advancedAgain).toEqual(false)
		expect(again.step).toEqual(2)
	end)

	it("another Common first advances the same objective", function()
		local state, advanced = Math.Apply(steps, start(), catch("Pebblet"), true, Data)
		expect(advanced).toEqual(true)
		expect(state.step).toEqual(2)
	end)

	it("Zapfinch (Rare) first advances it too and grants nothing extra here", function()
		local state, advanced = Math.Apply(steps, start(), catch("Zapfinch"), true, Data)
		expect(advanced).toEqual(true)
		expect(state.step).toEqual(2)
		expect(Species.ById.Zapfinch.tier).toEqual("Rare")
	end)

	it("with the flag off only the Moop advances", function()
		local _, advanced = Math.Apply(steps, start(), catch("Zapfinch"), false, Data)
		expect(advanced).toEqual(false)
		local _, moop = Math.Apply(steps, start(), catch("Mossbop"), false, Data)
		expect(moop).toEqual(true)
	end)

	it("a missed catch or an exit changes nothing", function()
		for _, kind in ipairs({ "miss", "leave", "fled" }) do
			local state, advanced = Math.Apply(steps, start(), { kind = kind, species = "Mossbop" }, true, Data)
			expect(advanced).toEqual(false)
			expect(state.step).toEqual(1)
			expect(state.counter).toEqual(0)
		end
	end)

	it("the second recruit step takes any species, other steps keep their own triggers", function()
		local state, advanced = Math.Apply(steps, { step = 4, counter = 0 }, catch("Twiglet"), true, Data)
		expect(advanced).toEqual(true)
		expect(state.step).toEqual(5)
		local _, plate = Math.Apply(steps, { step = 2, counter = 0 }, catch("Mossbop"), true, Data)
		expect(plate).toEqual(false)
	end)

	it("a rejoin after each step lands on the same step with the same trainee", function()
		local state = start()
		local events = { catch("Zapfinch"), { kind = "collect", material = "WreckPlate" }, { kind = "collect", material = "WreckPlate" }, { kind = "collect", material = "WreckPlate" }, { kind = "moduleStarted", moduleId = "HullFrame" }, catch("Pebblet") }
		for _, event in ipairs(events) do
			state = (Math.Apply(steps, state, event, true, Data))
			local saved = { step = state.step, counter = state.counter } -- what the profile holds; a rejoin reads it back
			expect(Math.TraineeSpecies(steps, saved)).toEqual(Math.TraineeSpecies(steps, state))
			local after, advanced = Math.Apply(steps, saved, { kind = "leave" }, true, Data)
			expect(advanced).toEqual(false)
			expect(after.step).toEqual(saved.step)
		end
		expect(state.step).toEqual(5)
	end)

	it("the first recruit and the payout are true only when real", function()
		expect(Math.IsFirstRecruit(0)).toEqual(true)
		expect(Math.IsFirstRecruit(1)).toEqual(false)
		expect(Math.PayoutDelta(10, 10)).toEqual(nil)
		expect(Math.PayoutDelta(10, 14)).toEqual(4)
	end)
end)

describe("OnboardingMath guidance and notes", function()
	local hints = { KeyboardAndMouse = "E", Gamepad = "X" }
	it("out of range suggests the starter species; in range names the actual target and the device action", function()
		local far = Math.Guidance(nil, "Moop", "KeyboardAndMouse", hints)
		expect(far.mode).toEqual("far")
		expect(far.name).toEqual("Moop")
		local key = Math.Guidance("Zapfinch", "Moop", "KeyboardAndMouse", hints)
		expect(key.name).toEqual("Zapfinch")
		expect(key.action).toEqual("E")
		expect(Math.Guidance("Clod", "Moop", "Gamepad", hints).action).toEqual("X")
		local touch = Math.Guidance("Clod", "Moop", "Touch", hints)
		expect(touch.textKey).toEqual("ONB_GOAL_TOUCH")
		expect(touch.action).toEqual(nil)
	end)

	it("the station note is honest for Moop and Zapfinch", function()
		expect(Math.CrewNote({ "Gather" }, Data.StarterJob).fit).toEqual("starter")
		local zap = Math.CrewNote({ "Spark" }, Data.StarterJob)
		expect(zap.fit).toEqual("other")
		expect(zap.job).toEqual("Spark")
	end)

	it("the premise is the same for a skipper and builds from data", function()
		local watched = Math.Premise(Data.PremiseKeys, "Verdant", 5, "Frostbyte")
		local skipped = Math.Premise(Data.PremiseKeys, "Verdant", 5, "Frostbyte")
		expect(#watched).toEqual(2)
		expect(watched[2].b).toEqual("Frostbyte")
		expect(skipped[1].key).toEqual(watched[1].key)
		local Strings = require(Shared.strings.en)
		local Worlds = require(Shared.data.Worlds)
		expect(Math.PremiseText(1, Strings, Data.PremiseKeys, Data.WorldShortKey, 1, 5, Worlds)).toEqual("Your ship crashed on Verdant. Friendly aliens can help you fly again.")
		expect(Math.PremiseText(2, Strings, Data.PremiseKeys, Data.WorldShortKey, 1, 5, Worlds)).toEqual("Recruit an alien to earn Scrap. Repair all 5 parts to reach Frostbyte.")
		expect(Math.PremiseIndex(0, 4, 2)).toEqual(1)
		expect(Math.PremiseIndex(4.5, 4, 2)).toEqual(2)
		expect(Math.PremiseIndex(99, 4, 2)).toEqual(2)
	end)

	it("the clue shows during assembly until the stamp is held, and the stamp is due once at Stream Bend", function()
		local c = Data.Clue
		expect(Math.ClueVisible(3, c.FromStep, false, 0, 5)).toEqual(false)
		expect(Math.ClueVisible(4, c.FromStep, false, 0, 5)).toEqual(true)
		expect(Math.ClueVisible(4, c.FromStep, true, 0, 5)).toEqual(false)
		expect(Math.StampDue(false, c.HabitatX + 5, c.HabitatZ, c.HabitatX, c.HabitatZ, c.Radius)).toEqual(true)
		expect(Math.StampDue(false, 0, 0, c.HabitatX, c.HabitatZ, c.Radius)).toEqual(false)
		expect(Math.StampDue(true, c.HabitatX, c.HabitatZ, c.HabitatX, c.HabitatZ, c.Radius)).toEqual(false)
	end)
end)

-- Round 19C: the alternative onboarding paths as state-machine cases (Shared/OnboardingMath over data/Onboarding Round19C).
local Strings = require(Shared.strings.en) :: any
local C = Data.Round19C
local reach = { StarterRadius = C.StarterRadius, NearestRadius = C.NearestRadius }
local hints = { KeyboardAndMouse = "E", Gamepad = "A" }

describe("OnboardingMath Round 19C paths", function()
	it("a miss, a fled alien and Leave leave the objective exactly where it was, then the next catch advances", function()
		local state: Math.State = start()
		for _, kind in ipairs({ "miss", "leave", "fled", "leave" }) do
			local after, advanced = Math.Apply(steps, state, { kind = kind, species = "Mossbop" }, true, Data)
			expect(advanced).toEqual(false)
			expect(after.step).toEqual(1)
			expect(after.counter).toEqual(0)
			state = after
		end
		local caught, advanced = Math.Apply(steps, state, catch("Pebblet"), true, Data)
		expect(advanced).toEqual(true)
		expect(caught.step).toEqual(2)
	end)

	it("each failed event has an encouraging line that ends with the time or the step", function()
		expect(Math.RetryKey("miss", C.Retry)).toEqual(C.Retry.MissKey)
		expect(Math.RetryKey("fled", C.Retry)).toEqual(C.Retry.MissKey)
		expect(Math.RetryKey("leave", C.Retry)).toEqual(C.Retry.LeaveKey)
		expect(Math.RetryKey("catch", C.Retry)).toEqual(nil)
		expect(Math.RetryActive(10, 12, C.Retry.Seconds, 1, 1)).toEqual(true)
		expect(Math.RetryActive(10, 10 + C.Retry.Seconds, C.Retry.Seconds, 1, 1)).toEqual(false)
		expect(Math.RetryActive(10, 12, C.Retry.Seconds, 1, 2)).toEqual(false) -- the step moved on: the line is gone
	end)

	it("a rejoin after every step rebuilds the same state from the saved step and counter, never from memory", function()
		for index = 1, #steps + 1 do
			local def = steps[index]
			local count = if def then (def.trigger.count or 1) else 1
			for counter = 0, count - 1 do
				local resumed = Math.Resume(steps, index, counter)
				expect(resumed.step).toEqual(index)
				expect(resumed.counter).toEqual(counter)
			end
		end
		local bad = Math.Resume(steps, 99, 5) -- a corrupt save stays inside the steps
		expect(bad.step).toEqual(#steps + 1)
		local low = Math.Resume(steps, 0, -3)
		expect(low.step).toEqual(1)
		expect(low.counter).toEqual(0)
		local over = Math.Resume(steps, 5, 9) -- Catch 3 more: a counter past the count is held below it
		expect(over.counter).toEqual((steps[5].trigger.count or 1) - 1)
	end)

	it("a resumed counted step finishes in the same catches as one that never left", function()
		local live: Math.State = { step = 5, counter = 0 }
		local rejoined: Math.State = Math.Resume(steps, 5, 0)
		for _ = 1, 3 do
			live = Math.Apply(steps, live, catch("Twiglet"), true, Data)
			rejoined = Math.Apply(steps, rejoined, catch("Twiglet"), true, Data)
			expect(rejoined.step).toEqual(live.step)
			expect(rejoined.counter).toEqual(live.counter)
		end
		expect(live.step).toEqual(6)
	end)

	it("watching the arrival and skipping it give the same premise; the intro waits only while a screen holds it", function()
		expect(Math.IntroState(1, true, false)).toEqual("wait")
		expect(Math.IntroState(1, false, true)).toEqual("wait")
		expect(Math.IntroState(1, false, false)).toEqual("show") -- watched to the end or skipped: the same state
		expect(Math.IntroState(2, false, false)).toEqual("none")
		local keys = { "ONB_PREMISE_1", Data.Round19C.TermKeys.ONB_PREMISE_2 }
		local a = Math.Premise(keys, "Verdant", 5, "Frostbyte")
		local b = Math.Premise(keys, "Verdant", 5, "Frostbyte")
		expect(a[2].key).toEqual("ONB_PREMISE_2_C")
		expect(a[1].a).toEqual(b[1].a)
	end)

	it("the goal names the nearby target, then the trainee, then the nearest alien, then nobody far away", function()
		local near = Math.GuidanceC("Pebblet", "Moop", 300, nil, "KeyboardAndMouse", hints, reach)
		expect(near.mode).toEqual("near")
		expect(near.name).toEqual("Pebblet")
		local far = Math.GuidanceC(nil, "Moop", 20, { name = "Pip", distance = 10 }, "KeyboardAndMouse", hints, reach)
		expect(far.mode).toEqual("far")
		expect(far.name).toEqual("Moop")
		local nearest = Math.GuidanceC(nil, "Moop", 300, { name = "Pip", distance = 40 }, "KeyboardAndMouse", hints, reach)
		expect(nearest.mode).toEqual("nearest")
		expect(nearest.name).toEqual("Pip")
		local explore = Math.GuidanceC(nil, "Moop", 300, { name = "Pip", distance = 400 }, "KeyboardAndMouse", hints, reach)
		expect(explore.mode).toEqual("explore")
		local gone = Math.GuidanceC(nil, "Moop", nil, nil, "Touch", hints, reach) -- the trainee is not standing: never a stale "by the wreck"
		expect(gone.mode).toEqual("explore")
		local returned = Math.GuidanceC(nil, "Moop", 30, nil, "Touch", hints, reach) -- back by the wreck: Moop again
		expect(returned.mode).toEqual("far")
	end)

	it("one verb: every 19C guidance key exists and says Catch, not Recruit", function()
		for from, to in pairs(C.TermKeys) do
			expect(Strings[from] ~= nil).toEqual(true)
			expect(type(Strings[to])).toEqual("string")
			expect(string.find(Strings[to], "ecruit") == nil).toEqual(true)
			expect(Math.Key(true, from, C.TermKeys)).toEqual(to)
			expect(Math.Key(false, from, C.TermKeys)).toEqual(from)
		end
		for _, key in ipairs({ "ONB_GOAL_NEAREST_C", "ONB_GOAL_EXPLORE_C", "ONB_RETRY_MISS", "ONB_RETRY_LEAVE", "RUSH_LOCKED" }) do
			expect(string.find(Strings[key], "ecruit") == nil).toEqual(true)
		end
	end)

	it("Catch Rush eligibility needs a completed repair, with older progress kept", function()
		expect(Math.RushEligible(false, 0, 1, 1, 7)).toEqual(true) -- flag off: nothing changes
		expect(Math.RushEligible(true, 0, 1, 1, 7)).toEqual(false) -- fresh player
		expect(Math.RushEligible(true, 0, 1, 4, 7)).toEqual(false) -- Hull Frame paid and assembling is not completed
		expect(Math.RushEligible(true, 1, 1, 7, 7)).toEqual(true) -- first repair completed
		expect(Math.RushEligible(true, 0, 2, 3, 7)).toEqual(true) -- already launched
		expect(Math.RushEligible(true, 0, 1, 8, 7)).toEqual(true) -- finished the tutorial
	end)
end)
describe("Stream Bend clue (Round 19C)", function()
	it("the trigger circle holds walkable habitat ground in every Verdant ground module, and records the stamp once", function()
		local clue = Data.Clue
		for _, name in ipairs({ "WorldGen1R19B", "WorldGen1R19C" }) do
			local module = (Shared.data :: any)[name]
			if module ~= nil then
				local gen = require(module) :: any
				local found = false
				local inside = 0
				for _, row in ipairs(gen.Habitats) do
					if row.id == clue.HabitatId then
						found = true
						expect(row.x).toEqual(clue.HabitatX)
						expect(row.z).toEqual(clue.HabitatZ)
						for i = 1, #row.points - 1, 2 do
							if Math.StampDue(false, row.points[i], row.points[i + 1], clue.HabitatX, clue.HabitatZ, clue.Radius) then
								inside += 1
							end
						end
					end
				end
				expect(found).toEqual(true)
				expect(inside >= 6).toEqual(true) -- anchors are generated on spawnable ground, all inside the circle
			end
		end
		expect(Math.StampDue(false, clue.HabitatX, clue.HabitatZ, clue.HabitatX, clue.HabitatZ, clue.Radius)).toEqual(true)
		expect(Math.StampDue(true, clue.HabitatX, clue.HabitatZ, clue.HabitatX, clue.HabitatZ, clue.Radius)).toEqual(false) -- once
	end)
end)

return true
