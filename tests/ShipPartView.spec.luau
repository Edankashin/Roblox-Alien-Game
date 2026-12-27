--!strict
-- Shared.ShipPartView: every Ship-panel part state has its own words and controls (Round 19C).
local Shared = game:GetService("ReplicatedStorage").Shared
local View = require(Shared.ShipPartView)
local Strings = require(Shared.strings.en)

local function fmt(n: number): string
	return tostring(n)
end
local function time(s: number): string
	return tostring(s) .. "s"
end
local function base(): View.Input
	return { locked = false, done = false, building = false, queued = false, scrapCost = 300, scrapPaid = 0, keyCount = 2, keyPaid = 0, keysHeld = 0 }
end

describe("ShipPartView", function()
	it("unpaid names the Scrap still owed and offers Pay and Add", function()
		local v = View.Of(base(), fmt, time)
		expect(v.state).toEqual("unpaid")
		expect(v.statusArg).toEqual("300")
		expect(v.showPay).toEqual(true)
		expect(v.showAdd).toEqual(true)
	end)
	it("paid with parts missing waits for parts and shows the Paid chip", function()
		local i = base()
		i.scrapPaid = 300
		i.keyPaid = 1
		local v = View.Of(i, fmt, time)
		expect(v.state).toEqual("waitingParts")
		expect(v.statusArg).toEqual("1")
		expect(v.showPaid).toEqual(true)
		expect(v.showPay).toEqual(false)
	end)
	it("both gates paid and not started is ready", function()
		local i = base()
		i.scrapPaid, i.keyPaid = 300, 2
		expect(View.Of(i, fmt, time).state).toEqual("ready")
	end)
	it("assembling shows the time left and no buttons", function()
		local i = base()
		i.scrapPaid, i.keyPaid, i.building, i.secondsLeft = 300, 2, true, 42
		local v = View.Of(i, fmt, time)
		expect(v.state).toEqual("assembling")
		expect(v.statusArg).toEqual("42s")
		expect(v.showPay or v.showAdd or v.showCancel).toEqual(false)
	end)
	it("queued can be cancelled", function()
		local i = base()
		i.scrapPaid, i.keyPaid, i.queued = 300, 2, true
		local v = View.Of(i, fmt, time)
		expect(v.state).toEqual("queued")
		expect(v.showCancel).toEqual(true)
	end)
	it("cancelled names what came back", function()
		local i = base()
		i.cancelledRefund = "300 Scrap"
		local v = View.Of(i, fmt, time)
		expect(v.state).toEqual("cancelled")
		expect(v.statusArg).toEqual("300 Scrap")
	end)
	it("locked and installed hide every control", function()
		local i = base()
		i.locked = true
		local locked = View.Of(i, fmt, time)
		expect(locked.state).toEqual("locked")
		expect(locked.showPay or locked.showAdd or locked.showBar).toEqual(false)
		local j = base()
		j.done = true
		local done = View.Of(j, fmt, time)
		expect(done.state).toEqual("installed")
		expect(done.showPay or done.showAdd or done.showPaid).toEqual(false)
	end)
	it("every status key exists in the strings", function()
		for _, key in ipairs({ "SHIP_V_UNPAID", "SHIP_V_PARTS", "SHIP_V_CANCELLED", "SHIP_STATE_LOCKED", "SHIP_STATE_INSTALLED", "SHIP_STATE_QUEUED", "SHIP_STATE_READY", "SHIP_ASSEMBLING" }) do
			expect((Strings :: any)[key] ~= nil).toEqual(true)
		end
	end)
end)

return true
