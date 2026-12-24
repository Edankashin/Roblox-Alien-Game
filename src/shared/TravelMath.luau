--!strict
-- Shared.TravelMath: which sentence explains a blocked flight (Round 16). The Star Chart asks the server to fly (FlyTo) and the server
-- answers a reason; this maps each reason, with what the client knows (the world asked for, the one the ship stands on, the world
-- whose ship opens it), to a strings key and the world ids to name in it. Pure; tests/TravelMath.spec.luau runs it. Every sentence
-- says why it is blocked and what to do next.

export type Message = { key: string, worlds: { number } } -- worlds: the ids to turn into names, in the order the string's %s need

local TravelMath = {}

-- `reason`: the server's FlyTo reason ("Locked", "Busy", "SameWorld", "NoWorld", "NoProfile", "Error", "RateLimited"). `worldId`: the world
-- asked for (0 = the home planet). `current`: the world the ship stands on. `unlockAfter`: the world whose finished ship opens `worldId`
-- (data/WorldCards unlockAfter; 0 where none). Nil for "RateLimited" (a mash: say nothing).
function TravelMath.Blocked(reason: string?, worldId: number, current: number, unlockAfter: number): Message?
	if reason == "RateLimited" then
		return nil
	elseif reason == "Locked" then
		if worldId == 0 then
			return { key = "TOAST_FLY_LOCKED_HOME", worlds = {} }
		elseif unlockAfter > 0 and unlockAfter == current then
			return { key = "TOAST_FLY_LOCKED_SHIP", worlds = { worldId } }
		elseif unlockAfter > 0 then
			return { key = "TOAST_FLY_LOCKED_CHAIN", worlds = { unlockAfter, worldId } }
		end
		return { key = "TOAST_FLY_NOT_OPEN", worlds = { worldId } }
	elseif reason == "Busy" then
		return { key = "TOAST_FLY_BUSY", worlds = {} }
	elseif reason == "SameWorld" then
		return { key = "TOAST_FLY_SAME", worlds = { worldId } }
	elseif reason == "NoWorld" then
		return { key = "TOAST_FLY_NOT_OPEN", worlds = { worldId } }
	end
	return { key = "TOAST_FLY_ERROR", worlds = {} } -- NoProfile, Error and anything the server adds later
end

-- The sentence for a tap on the Ship panel's next-world strip while that world is not open (`open` false): finish the ship to fly there.
function TravelMath.StripBlocked(open: boolean, worldId: number): Message?
	if open then
		return nil
	end
	return { key = "TOAST_FLY_LOCKED_SHIP", worlds = { worldId } }
end

return TravelMath
