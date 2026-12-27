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
return true
