--!strict
-- Round 19A: Shared/FieldGuide, adapted from the reference package's checks.lua (reference/round19A/Verdant19A/checks.lua) plus the mapping from
-- the real tutorial steps (data/MissionBriefing Stages, data/Tutorial) to the package's stages, and the real strings.
local Shared = game:GetService("ReplicatedStorage").Shared
local FieldGuide = require(Shared.FieldGuide)
local Data = require(Shared.data.MissionBriefing)
local Tutorial = require(Shared.data.Tutorial)
local Strings = require(Shared.strings.en) :: { [string]: any }

local function objective(s: FieldGuide.State): FieldGuide.Card?
	return FieldGuide.Objective(s, Strings)
end

describe("FieldGuide.Objective (the package's checks)", function()
	it("shows nothing during a catch, a modal or a cinematic", function()
		for _, flag in ipairs({ "inCatch", "modal", "cinematic" }) do
			local state: any = { stage = "plates", owned = 3, required = 3 }
			state[flag] = true
			expect(objective(state)).toEqual(nil)
		end
	end)
	it("names the target of each stage", function()
		expect((objective({ stage = "approach" }) :: FieldGuide.Card).target).toEqual("tutorialAlien")
		expect((objective({ stage = "assign" }) :: FieldGuide.Card).target).toEqual("station")
		expect((objective({ stage = "plates", owned = 4, required = 3 }) :: FieldGuide.Card).target).toEqual("ship")
		expect((objective({ stage = "plates", owned = 1, required = 3 }) :: FieldGuide.Card).target).toEqual("plate")
	end)
	it("counts the plates still to find, singular and plural", function()
		expect((objective({ stage = "plates", owned = 2, required = 3 }) :: FieldGuide.Card).line).toEqual("Find 1 more Wreck Plate")
		expect((objective({ stage = "plates", owned = 0, required = 3 }) :: FieldGuide.Card).line).toEqual("Find 3 more Wreck Plates")
		expect((objective({ stage = "plates", owned = 3, required = 3 }) :: FieldGuide.Card).line).toEqual("Fit the plates at your ship")
	end)
	it("shows nothing for a plates stage with unknown counts, and for any other stage", function()
		expect(objective({ stage = "plates" })).toEqual(nil)
		expect(objective({ stage = "plates", owned = 1 })).toEqual(nil)
		expect(objective({ stage = "plates", required = 0, owned = 0 })).toEqual(nil)
		expect(objective({ stage = "something else" })).toEqual(nil)
		expect(objective({})).toEqual(nil)
	end)
	it("gives the approach card the package's words", function()
		local card = objective({ stage = "approach" }) :: FieldGuide.Card
		expect(card.title).toEqual("Repair your ship")
		expect(card.line).toEqual("Recruit Moop to earn Scrap")
	end)
end)

describe("FieldGuide.Nearest", function()
	local function item(reach: boolean?, cost: number): FieldGuide.Candidate
		return { active = true, reachable = reach, validSurface = true, pathCost = cost }
	end
	it("takes the reachable candidate with the lowest path cost, rejecting unknown reachability", function()
		local a, b, c, d = item(false, 2), item(true, 18), item(true, 7), item(nil, 1)
		expect(FieldGuide.Nearest({ a, b, c, d })).toEqual(c)
		c.validSurface = false
		expect(FieldGuide.Nearest({ a, b, c, d })).toEqual(b)
		b.active = false
		expect(FieldGuide.Nearest({ a, b, c, d })).toEqual(nil)
	end)
end)

describe("FieldGuide.IconRect", function()
	it("is one square slot with at least 8 px above and below, text to its right", function()
		for w = 220, 400, 10 do
			for h = 48, 104 do
				local r = FieldGuide.IconRect(w, h) :: FieldGuide.IconRect
				expect(r.y >= 8 and r.y + r.size <= h - 8).toEqual(true)
				expect(r.textX > r.x + r.size and r.textWidth > 0).toEqual(true)
				expect(r.size <= 48).toEqual(true)
			end
		end
	end)
	it("has no slot in a panel that is too small", function()
		expect(FieldGuide.IconRect(219, 80)).toEqual(nil)
		expect(FieldGuide.IconRect(300, 47)).toEqual(nil)
	end)
end)

describe("the tutorial's real steps", function()
	it("maps only steps that exist, and the stages the guide knows", function()
		local ids: { [string]: boolean } = {}
		for _, step in ipairs(Tutorial.Steps) do
			ids[step.id] = true
		end
		for id, stage in pairs(Data.Stages :: { [string]: string }) do
			expect(ids[id]).toEqual(true)
			expect(stage == "approach" or stage == "assign" or stage == "plates").toEqual(true)
		end
	end)
	it("shows the approach card on the catch-Moop step, the plates cards on the plate steps and the work card while the crew builds", function()
		expect(Data.Stages.T2).toEqual("approach")
		expect(Tutorial.Steps[1].id).toEqual("T2") -- the first step is the catch
		expect(Data.Stages.T1).toEqual("plates")
		expect(Tutorial.Steps[2].trigger.kind).toEqual("collect")
		expect(Data.Stages.T3).toEqual("plates")
		expect(Data.Stages.T6).toEqual("assign")
		expect(Tutorial.Steps[6].trigger.kind).toEqual("moduleComplete")
	end)
end)
return true
