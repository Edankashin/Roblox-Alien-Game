--!strict
-- ReplicatedStorage.Shared.ShortcutMath: the pure rules of the Power Node shortcuts (decision B67; data/Shortcuts). Whether a player may
-- switch a node on (the server asks it, the client asks it to decide whether to offer the button), which shortcuts are open for a player
-- (their own plus every one during a Power Surge), and a lift's height over time. No Instances, so the headless specs run it.

local ShortcutMath = {}

export type OpenInput = {
	known: boolean, -- the world lists a shortcut with this id
	inFlight: boolean, -- a launch or flight is under way
	distance: number?, -- flat studs from the player to the node; nil while there is no character
	reach: number, -- node radius plus the server's slack
	alreadyOpen: boolean, -- the player's own switch, or a Power Surge
}

-- Whether a request to switch a node on is accepted, and why not. The order is the order the server answers in.
function ShortcutMath.CanOpen(input: OpenInput): (boolean, string?)
	if not input.known then
		return false, "NoShortcut"
	end
	if input.inFlight then
		return false, "InFlight"
	end
	if input.alreadyOpen then
		return false, "AlreadyOpen"
	end
	if input.distance == nil then
		return false, "NoCharacter"
	end
	if input.distance > input.reach then
		return false, "TooFar"
	end
	return true, nil
end

-- Whether a shortcut is open for a player: switched on by them, or a Power Surge lights every one (when the data says it does).
function ShortcutMath.IsOpen(opened: { [string]: boolean }, id: string, surge: boolean, surgeOpensAll: boolean): boolean
	return opened[id] == true or (surge and surgeOpensAll)
end

-- A lift's height over its foot `seconds` into its running: it waits at the foot, rises at `speed`, waits at the top, comes down.
function ShortcutMath.LiftOffset(seconds: number, toY: number, speed: number, dwell: number): number
	if toY <= 0 or speed <= 0 then
		return 0
	end
	local travel = toY / speed
	local period = 2 * (dwell + travel)
	local u = seconds % period
	if u < dwell then
		return 0
	elseif u < dwell + travel then
		return (u - dwell) * speed
	elseif u < 2 * dwell + travel then
		return toY
	end
	return toY - (u - 2 * dwell - travel) * speed
end

-- Flat distance between two points.
function ShortcutMath.FlatDistance(ax: number, az: number, bx: number, bz: number): number
	local dx, dz = ax - bx, az - bz
	return math.sqrt(dx * dx + dz * dz)
end

return ShortcutMath
