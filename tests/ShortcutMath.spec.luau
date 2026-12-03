--!strict
-- Shared/ShortcutMath: the Power Node rules of decision B67 (switching a node on is free, per player for the session, every shortcut lit
-- in a Power Surge) and a lift's height over time. Also checks data/Shortcuts against World 3's generated shortcuts.
local Shared = game:GetService("ReplicatedStorage").Shared
local ShortcutMath = require(Shared.ShortcutMath)
local Data = require(Shared.data.Shortcuts)
local Strings = require(Shared.strings.en)
local WorldGen3 = require(Shared.data.WorldGen3)

local function input(over: { [string]: any }): ShortcutMath.OpenInput
	local base = { known = true, inFlight = false, distance = 2, reach = 9, alreadyOpen = false }
	for key, value in pairs(over) do
		base[key] = value
	end
	return base :: any
end

describe("ShortcutMath.CanOpen", function()
	it("accepts a request beside the node of a closed shortcut", function()
		local ok, reason = ShortcutMath.CanOpen(input({}))
		expect(ok).toEqual(true)
		expect(reason == nil).toEqual(true)
	end)
	it("refuses, in order: unknown, in flight, already open, no character, too far", function()
		local _, a = ShortcutMath.CanOpen(input({ known = false, inFlight = true }))
		expect(a).toEqual("NoShortcut")
		local _, b = ShortcutMath.CanOpen(input({ inFlight = true, alreadyOpen = true }))
		expect(b).toEqual("InFlight")
		local _, c = ShortcutMath.CanOpen(input({ alreadyOpen = true, distance = 99 }))
		expect(c).toEqual("AlreadyOpen")
		local noBody = input({})
		noBody.distance = nil
		local _, d = ShortcutMath.CanOpen(noBody)
		expect(d).toEqual("NoCharacter")
		local _, e = ShortcutMath.CanOpen(input({ distance = 9.01 }))
		expect(e).toEqual("TooFar")
		expect((ShortcutMath.CanOpen(input({ distance = 9 })))).toEqual(true)
	end)
end)

describe("ShortcutMath.IsOpen", function()
	it("is open for the player who switched it on, and for everyone in a Power Surge", function()
		expect(ShortcutMath.IsOpen({}, "SkyBridge", false, true)).toEqual(false)
		expect(ShortcutMath.IsOpen({ SkyBridge = true }, "SkyBridge", false, true)).toEqual(true)
		expect(ShortcutMath.IsOpen({ SkyBridge = true }, "FarmLift", false, true)).toEqual(false)
		expect(ShortcutMath.IsOpen({}, "FarmLift", true, true)).toEqual(true)
		expect(ShortcutMath.IsOpen({}, "FarmLift", true, false)).toEqual(false)
	end)
end)

describe("ShortcutMath.LiftOffset", function()
	it("waits at the foot, rises, waits at the top, comes down, and repeats", function()
		local toY, speed, dwell = 12, 6, 4
		expect(ShortcutMath.LiftOffset(0, toY, speed, dwell)).toEqual(0)
		expect(ShortcutMath.LiftOffset(3.9, toY, speed, dwell)).toEqual(0)
		expect(ShortcutMath.LiftOffset(5, toY, speed, dwell)).toEqual(6)
		expect(ShortcutMath.LiftOffset(6 + 2, toY, speed, dwell)).toEqual(12)
		expect(ShortcutMath.LiftOffset(10, toY, speed, dwell)).toEqual(12)
		expect(ShortcutMath.LiftOffset(11, toY, speed, dwell)).toEqual(6)
		local period = 2 * (dwell + toY / speed)
		expect(ShortcutMath.LiftOffset(5 + period, toY, speed, dwell)).toEqual(6)
		expect(ShortcutMath.LiftOffset(5, 0, speed, dwell)).toEqual(0)
	end)
end)

describe("data/Shortcuts", function()
	it("names every generated shortcut of world 3, each with a string and a node inside its reach rules", function()
		local shortcuts = assert(WorldGen3.Shortcuts, "world 3 lists no shortcuts")
		expect(#shortcuts).toEqual(#Data.Ids)
		for index, row in ipairs(shortcuts) do
			expect(Data.Ids[index]).toEqual(row.id)
			expect(type((Strings :: any)["SHORTCUT_" .. row.id])).toEqual("string")
			expect(row.kind == "bridge" or row.kind == "lift").toEqual(true)
		end
		expect(Data.NodeSlackStuds >= 0 and Data.NodeRadiusStuds > 0).toEqual(true)
		expect(Data.SurgeOpensAll).toEqual(true)
	end)
end)

return {}
