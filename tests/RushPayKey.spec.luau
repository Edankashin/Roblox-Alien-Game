--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local RushPayKey = require(Shared.RushPayKey)

describe("RushPayKey", function()
	it("claims a key once and refuses the repeat", function()
		local r: { [string]: number } = {}
		local key = RushPayKey.Key(1000, "job")
		expect(RushPayKey.Claim(r, key, 1000, 5)).toEqual(true)
		expect(RushPayKey.Claim(r, key, 1001, 5)).toEqual(false)
	end)
	it("keeps only the newest rush keys and never touches other ids", function()
		local r: { [string]: number } = { ["99999"] = 1 }
		for i = 1, 8 do
			RushPayKey.Claim(r, RushPayKey.Key(i, "j"), i, 3)
		end
		local n = 0
		for k in pairs(r) do
			if string.sub(k, 1, 5) == "rush:" then
				n += 1
			end
		end
		expect(n).toEqual(3)
		expect(r["99999"]).toEqual(1)
		expect(r[RushPayKey.Key(8, "j")]).toEqual(8)
		expect(r[RushPayKey.Key(1, "j")]).toEqual(nil)
	end)
end)
return true
