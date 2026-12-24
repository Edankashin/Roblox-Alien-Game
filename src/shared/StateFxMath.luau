--!strict
-- ReplicatedStorage.Shared.StateFxMath: the pure parts of the state effects (data/StateFx; headless-tested): where a socket sits on a
-- model's bounds, the particle count under the comfort scale and the recipe's cap, and the per-frame / per-second budget gate.
-- Model space: +Y up, -Z is the front (a Roblox LookVector).

local StateFxMath = {}

-- The offset of `socket` from the centre of a box of size (sx, sy, sz): FX_Work front-centre (a little below the middle, where hands
-- and mouths are), FX_Capture the centre, FX_Root bottom-centre (the feet), FX_Head just over the top. An unknown name is the centre.
function StateFxMath.Offset(socket: string, sx: number, sy: number, sz: number): (number, number, number)
	if socket == "FX_Work" then
		return 0, -0.1 * sy, -0.5 * sz
	elseif socket == "FX_Root" then
		return 0, -0.5 * sy, 0
	elseif socket == "FX_Head" then
		return 0, 0.6 * sy, 0 -- a little over the top (the notice puff)
	end
	return 0, 0, 0
end

-- A recipe's hex colour (cached).
local hexCache: { [string]: Color3 } = {}
function StateFxMath.Colour(hex: string): Color3
	local c = hexCache[hex]
	if not c then
		c = Color3.fromHex(hex)
		hexCache[hex] = c
	end
	return c
end

-- Lookup order for a socket: a node named like it in the model, then the SpeciesFx anchor, then the model's bounding box.
function StateFxMath.Order(): { string }
	return { "named", "anchor", "bounds" }
end

-- Particles to emit: the recipe count scaled by the comfort multiplier (rounded, at least 1 when the scale is above 0), never above cap.
function StateFxMath.Count(count: number, scale: number, cap: number): number
	local n = math.floor(count * math.max(scale, 0) + 0.5)
	if scale > 0 and n < 1 then
		n = 1
	end
	return math.max(0, math.min(n, cap))
end

export type Gate = {
	Try: (now: number, frame: number) -> boolean,
}

-- A budget gate: at most `perFrame` yes answers in one frame number and `perSecond` in any one-second window.
function StateFxMath.NewGate(perFrame: number, perSecond: number): Gate
	local frameId = -1
	local inFrame = 0
	local windowStart = -math.huge
	local inWindow = 0
	local gate = {} :: Gate
	gate.Try = function(now: number, frame: number): boolean
		if frame ~= frameId then
			frameId = frame
			inFrame = 0
		end
		if now - windowStart >= 1 then
			windowStart = now
			inWindow = 0
		end
		if inFrame >= perFrame or inWindow >= perSecond then
			return false
		end
		inFrame += 1
		inWindow += 1
		return true
	end
	return gate
end

return StateFxMath
