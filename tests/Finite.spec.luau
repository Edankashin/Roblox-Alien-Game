--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Finite = require(Shared.Finite)
local F = require(script.Parent.Fixtures)

describe("Finite", function()
	it("tells finite numbers from NaN and the infinities", function()
		expect(Finite.IsFinite(F.one)).toEqual(true)
		expect(Finite.IsFinite(-F.one)).toEqual(true)
		expect(Finite.IsFinite(F.zero / F.zero)).toEqual(false)
		expect(Finite.IsFinite(math.huge)).toEqual(false)
		expect(Finite.IsFinite(-math.huge)).toEqual(false)
	end)
	it("replaces non-finite numbers at any depth with 0 and reports their paths", function()
		local profile: any = { scrap = F.zero / F.zero, name = "x", inner = { rate = math.huge, ok = F.one, list = { F.one, -math.huge } } }
		local changed = Finite.Scrub(profile)
		table.sort(changed)
		expect(#changed).toEqual(3)
		expect(changed[1]).toEqual("inner.list.2")
		expect(changed[2]).toEqual("inner.rate")
		expect(changed[3]).toEqual("scrap")
		expect(profile.scrap).toEqual(F.zero)
		expect(profile.inner.rate).toEqual(F.zero)
		expect(profile.inner.list[2]).toEqual(F.zero)
		expect(profile.inner.ok).toEqual(F.one)
		expect(profile.name).toEqual("x")
	end)
	it("leaves a clean table alone and survives a table that contains itself", function()
		local clean: any = { a = F.one, b = { c = "text", d = true } }
		clean.b.self = clean
		expect(#Finite.Scrub(clean)).toEqual(F.zero)
		expect(clean.a).toEqual(F.one)
	end)
	it("caps the report but still fixes every value", function()
		local many: any = {}
		for i = 1, 30 do
			many[i] = math.huge
		end
		expect(#Finite.Scrub(many, 5)).toEqual(5)
		for i = 1, 30 do
			expect(many[i]).toEqual(F.zero)
		end
	end)
end)
return true
