--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local ShipNeed = require(Shared.ShipNeed)

local thrusters = { scrap = 2000, keyCount = 4 }

describe("ShipNeed.Compute", function()
	it("asks for the material when only it is missing", function()
		local need = ShipNeed.Compute(thrusters, nil, 0, 2500)
		expect(need.kind).toEqual("find")
		expect(need.missingParts).toEqual(4)
	end)
	it("asks for Scrap when only Scrap is missing", function()
		local need = ShipNeed.Compute(thrusters, nil, 4, 1400)
		expect(need.kind).toEqual("scrap")
		expect(need.missingScrap).toEqual(600)
	end)
	it("asks for both", function()
		local need = ShipNeed.Compute(thrusters, nil, 1, 100)
		expect(need.kind).toEqual("both")
		expect(need.missingParts).toEqual(3)
		expect(need.missingScrap).toEqual(1900)
	end)
	it("is ready when everything is in hand", function()
		expect(ShipNeed.Compute(thrusters, nil, 4, 2000).kind).toEqual("ready")
	end)
	it("counts what is already paid into the module", function()
		local need = ShipNeed.Compute(thrusters, { scrapPaid = 2000, keyPaid = 3 }, 1, 0)
		expect(need.kind).toEqual("ready")
	end)
	it("says assembling once the module started", function()
		expect(ShipNeed.Compute(thrusters, { scrapPaid = 2000, keyPaid = 4, started = true }, 0, 0).kind).toEqual("assembling")
	end)
	it("says complete with no module left", function()
		expect(ShipNeed.Compute(nil, nil, 0, 0).kind).toEqual("complete")
	end)
end)

return true
