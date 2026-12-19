--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.data.Config)
local PeddlerData = require(Shared.data.Peddler)
local PeddlerMath = require(Shared.PeddlerMath)

local DAY = Config.GiftDaySeconds
local NOON = DAY * 20000 + DAY // 2 -- a moment in the middle of day 20000

describe("PeddlerMath", function()
	it("DayKey is the UTC day number and turns over at midnight", function()
		expect(PeddlerMath.DayKey(NOON, DAY)).toEqual(20000)
		expect(PeddlerMath.DayKey(DAY * 20001 - 1, DAY)).toEqual(20000)
		expect(PeddlerMath.DayKey(DAY * 20001, DAY)).toEqual(20001)
	end)
	it("the free gift is open on a new profile and after midnight, closed for the rest of the day it was taken", function()
		expect(PeddlerMath.FreeAvailable(0, NOON, DAY)).toEqual(true)
		expect(PeddlerMath.FreeAvailable(20000, NOON, DAY)).toEqual(false) -- taken today, on any server
		expect(PeddlerMath.FreeAvailable(20000, DAY * 20001, DAY)).toEqual(true)
		expect(PeddlerMath.FreeAvailable(20005, NOON, DAY)).toEqual(false) -- a stored day ahead of the clock never opens it
	end)
	it("only a price of zero is a free claim", function()
		expect(PeddlerMath.IsFree(0)).toEqual(true)
		expect(PeddlerMath.IsFree(1)).toEqual(false)
	end)
	it("the intro offer is for profiles that have not met the Peddler", function()
		expect(PeddlerMath.IntroEligible(false)).toEqual(true)
		expect(PeddlerMath.IntroEligible(true)).toEqual(false)
	end)
	it("the intro offer is a known lure priced for a new player's first minutes, and the pool has one free gift", function()
		local intro = PeddlerData.IntroOffer
		expect(intro.kind).toEqual("lure")
		expect(intro.scrap >= 30 and intro.scrap <= 60).toEqual(true)
		local free = 0
		for _, row in ipairs(PeddlerData.Pool) do
			if PeddlerMath.IsFree(row.scrap) then
				free += 1
			end
		end
		expect(free).toEqual(1)
	end)
end)
return true
