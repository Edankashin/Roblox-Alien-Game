--!strict
-- ReplicatedStorage.Shared.HullViewMath: where the follow camera should stand when the crashed ship is in its way. Roblox's camera backs out of the ONE solid
-- part it is inside; the hull is dozens of overlapping parts, so it stopped inside the next one and the screen was a wall of hull, or it looked over the hull
-- with the player hidden behind it (playthroughs 2026-12-28, at the place where every player pays for a repair). The ship's one hull box answers it
-- instead. Pure; tests/HullViewMath.spec.luau.
local HullViewMath = {}
export type Point = { X: number, Y: number, Z: number } -- a Vector3, or a plain table in the headless tests

-- How far along head -> camera (0..1) the camera may stand: 1 when the line never enters the box, else where it enters. `head` and `camera` are in the
-- box's own space, `half` its half size plus the pad. A head that is itself inside the box answers 1: there is no near side to go to.
function HullViewMath.Share(head: Point, camera: Point, half: Point): number
	local enter, leave = -math.huge, math.huge
	local function axis(from: number, to: number, limit: number)
		local run = to - from
		if math.abs(run) < 1e-6 then
			if math.abs(from) >= limit then
				leave = -math.huge -- beside the box all the way
			end
			return
		end
		local a, b = (-limit - from) / run, (limit - from) / run
		enter = math.max(enter, math.min(a, b))
		leave = math.min(leave, math.max(a, b))
	end
	axis(head.X, camera.X, half.X)
	axis(head.Y, camera.Y, half.Y)
	axis(head.Z, camera.Z, half.Z)
	if enter >= leave or enter < 0 or enter >= 1 then
		return 1
	end
	return enter
end

return HullViewMath
