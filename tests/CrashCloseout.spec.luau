--!strict
-- Round 19C closeout: the Moop shot is chosen once and locked, the arrival never restarts after it ended, the objective line depends on watch vs skip.
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.CinematicMath)

describe("CrashCloseout", function()
	it("locks the chosen pose and never calls choose again", function()
		local locks: { [string]: Math.Vec } = {}
		local calls = 0
		local designed: Math.Pose = { eye = { x = 1, y = 2, z = 3 }, focus = { x = 0, y = 0, z = 0 } }
		local first = Math.LockedPose(locks, "moop", designed, function(p: Math.Pose): Math.Pose
			calls += 1
			return { eye = { x = p.eye.x + 4, y = p.eye.y, z = p.eye.z - 1 }, focus = p.focus }
		end)
		expect(first.eye.x).toBeClose(5, 1e-6)
		local moved: Math.Pose = { eye = { x = 10, y = 2, z = 3 }, focus = { x = 0, y = 0, z = 0 } }
		local second = Math.LockedPose(locks, "moop", moved, function(p: Math.Pose): Math.Pose
			calls += 1
			return p
		end)
		expect(calls).toEqual(1)
		expect(second.eye.x).toBeClose(14, 1e-6)
		expect(second.eye.z).toBeClose(2, 1e-6)
	end)
	it("does not restart after the arrival ended or for another client", function()
		expect(Math.ArrivalMayStart(true, false, false, true)).toEqual(true)
		expect(Math.ArrivalMayStart(true, false, true, true)).toEqual(false)
		expect(Math.ArrivalMayStart(true, true, false, true)).toEqual(false)
		expect(Math.ArrivalMayStart(false, false, false, true)).toEqual(false)
		expect(Math.ArrivalMayStart(true, false, false, false)).toEqual(false)
	end)
	it("picks the action for a viewer and the premise for a skipper", function()
		expect(Math.ObjectiveLineKey(true, "PREMISE", "ACTION")).toEqual("ACTION")
		expect(Math.ObjectiveLineKey(false, "PREMISE", "ACTION")).toEqual("PREMISE")
	end)
	it("the hand-back arc stays clear of the avatar and above the ground path", function()
		local a: Math.Pose = { eye = { x = 0, y = 2, z = 0 }, focus = { x = 0, y = 2, z = 5 } }
		local b: Math.Pose = { eye = { x = 0, y = 6, z = 20 }, focus = { x = 0, y = 2, z = 30 } }
		local avoid = { x = 0, y = 2, z = 10 }
		for i = 0, 20 do
			local p = Math.ArcBlend(a, b, i / 20, 3, avoid, 5)
			local dx, dy, dz = p.eye.x - avoid.x, p.eye.y - avoid.y, p.eye.z - avoid.z
			expect(math.sqrt(dx * dx + dy * dy + dz * dz) >= 5 - 1e-6).toEqual(true)
		end
		local start = Math.ArcBlend(a, b, 0, 3, avoid, 5)
		local finish = Math.ArcBlend(a, b, 1, 3, avoid, 5)
		expect(start.eye.z).toBeClose(0, 1e-6)
		expect(finish.eye.z).toBeClose(20, 1e-6)
	end)
	it("puts Moop off the follow axis and keeps the wreck near it", function()
		local avatar: Math.Vec = { x = 0, y = 0, z = 0 }
		local moop: Math.Vec = { x = 0, y = 0, z = 10 } -- straight ahead: would hide behind the avatar
		local wreck: Math.Vec = { x = 15, y = 0, z = 15 }
		local axis = Math.FollowAxis(avatar, moop, wreck, 35)
		expect(Math.OffAxisDegrees(avatar, axis, moop)).toBeClose(35, 1e-3)
		expect(Math.OffAxisDegrees(avatar, axis, wreck) < 45).toEqual(true)
	end)
	it("keeps Moop visibly apart from the avatar in the follow camera, on every approach", function()
		local avatar: Math.Vec = { x = 0, y = 0, z = 0 }
		local wreck: Math.Vec = { x = 15, y = 0, z = 15 }
		for _, moop in ipairs({ { x = 0, y = 0, z = 10 }, { x = 0, y = 0, z = 25 }, { x = -13.5, y = 0, z = 5 }, { x = 4, y = 0, z = -12 } }) do
			local axis, sep = Math.SeparatedAxis(avatar, moop, wreck, 35, 10, 80, 13, 5.5, 20)
			local eye = Math.FollowEye(avatar, axis, 13, 5.5)
			expect(Math.EyeSeparationDegrees(eye, avatar, moop)).toBeClose(sep, 1e-6)
			expect(sep >= 20).toEqual(true)
		end
		-- straight behind the avatar from the eye: no separation
		expect(Math.EyeSeparationDegrees({ x = 0, y = 5, z = -13 }, avatar, { x = 0, y = 0, z = 10 }) < 1).toEqual(true)
	end)
	it("shows the premise first after a skip, then the first action; a watched arrival shows the action", function()
		expect(Math.ObjectiveKeyAt(false, 0, 6, "PREMISE", "ACTION")).toEqual("PREMISE")
		expect(Math.ObjectiveKeyAt(false, 5.9, 6, "PREMISE", "ACTION")).toEqual("PREMISE")
		expect(Math.ObjectiveKeyAt(false, 6, 6, "PREMISE", "ACTION")).toEqual("ACTION")
		expect(Math.ObjectiveKeyAt(true, 0, 6, "PREMISE", "ACTION")).toEqual("ACTION")
	end)
	it("holds the plate to two rows on a compact touch screen and leaves other screens alone", function()
		expect(Math.PlateShowsReason(true, 1, 1, 1, 2)).toEqual(false)
		expect(Math.PlateShowsReason(true, 1, 2, 1, 2)).toEqual(false)
		expect(Math.PlateShowsReason(false, 1, 1, 1, 2)).toEqual(true)
		expect(Math.PlateShowsReason(true, 1, 1, 0, 2)).toEqual(false)
	end)
	it("gives the skipped arrival a shorter premise for phone plates and keeps the waits inside the watchdog", function()
		local Data = require(Shared.data.CrashArrival)
		local Strings = require(Shared.strings.en) :: any
		local objective = Data.Round19C.Objective
		local short, full = Strings[objective.PremiseShortKey], Strings[objective.Skipped]
		expect(type(short)).toEqual("string")
		expect(#short < #full).toEqual(true)
		expect(select(2, string.gsub(short, "%%s", ""))).toEqual(1) -- the world's name, as in the full line
		-- the longest quiet start (character, site, loading screen) plus a full run still ends before the watchdog would cut it
		expect(Data.WaitForCharacterSeconds + Data.WaitForSiteSeconds + Data.WaitForLoadingSeconds + Data.RewaitForCharacterSeconds + 25 < Data.Round19C.Watchdog.MaxSeconds).toEqual(true)
	end)
	it("gives the opening caption a one-row line for short screens", function()
		local Data = require(Shared.data.CrashArrival)
		local Strings = require(Shared.strings.en) :: any
		local short, full = Strings[Data.Round19B.Captions.holdShort], Strings[Data.Round19B.Captions.hold]
		expect(type(short)).toEqual("string")
		expect(#short <= 42 and #short < #full).toEqual(true)
	end)
	it("gives the first payout a shorter reason for phone plates", function()
		local Strings = require(Shared.strings.en) :: any
		expect(type(Strings.ONB_PAID_WHY_SHORT)).toEqual("string")
		expect(#Strings.ONB_PAID_WHY_SHORT <= 26).toEqual(true) -- one row at 568 px wide beside the picture
		expect(#Strings.ONB_PAID_WHY_SHORT < #Strings.ONB_PAID_WHY).toEqual(true)
		-- both phone sizes checked (568x320 and 667x375) take the one-row caption; a tablet keeps the full one
		local objective = require(Shared.data.CrashArrival).Round19C.Objective
		expect(objective.CompactTouchMaxHeightPx < 375 and objective.PhoneMaxHeightPx >= 375 and objective.PhoneMaxHeightPx < 768).toEqual(true)
	end)
end)

return true
