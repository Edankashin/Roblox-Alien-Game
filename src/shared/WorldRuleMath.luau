--!strict
-- Shared/WorldRuleMath: pure rules of the generic world rule (data/WorldRules) and the rooftop verb (data/Traversal): which special area
-- a point is in, the luck and spawn-density multipliers, a vent's launch velocity, a zip ride, the fall plane and the nearest respawn
-- pad. No Instances; headless specs run it.
local WorldRuleMath = {}

export type AreaRow = { id: string, x: number, z: number, r: number }
export type PadRow = { id: string, x: number, z: number, y: number }
export type VentRow = { x: number, z: number, y: number, tx: number, tz: number, ty: number, apex: number }
export type ZipRow = { ax: number, az: number, ay: number, bx: number, bz: number, by: number }
export type RuleRow = { condition: string, areaId: string?, areaLuck: number, areaDensity: number, nightDensity: number, nightLuck: number }

local function flat(ax: number, az: number, bx: number, bz: number): number
	local dx, dz = ax - bx, az - bz
	return math.sqrt(dx * dx + dz * dz)
end

function WorldRuleMath.AreaAt(areas: { AreaRow }, x: number, z: number, id: string?): AreaRow?
	for _, area in ipairs(areas) do
		if (id == nil or area.id == id) and flat(x, z, area.x, area.z) <= area.r then
			return area
		end
	end
	return nil
end

-- (luck, density) multipliers at a point. `on` = the rule's condition holds; `night` = it is night; `inArea` = the point is in the rule's area.
function WorldRuleMath.Multipliers(rule: RuleRow, on: boolean, night: boolean, inArea: boolean): (number, number)
	local luck, density = 1, 1
	if night then
		luck *= rule.nightLuck
		density *= rule.nightDensity
	end
	if on and (inArea or rule.areaId == nil) then
		luck *= rule.areaLuck
		density *= rule.areaDensity
	end
	return luck, density
end

-- A vent's launch: (vx, vy, vz, seconds). The arc rises `apex` over the higher end and lands on the target.
function WorldRuleMath.VentVelocity(v: VentRow, gravity: number): (number, number, number, number)
	local top = math.max(v.y, v.ty) + v.apex
	local vy = math.sqrt(2 * gravity * (top - v.y))
	local seconds = vy / gravity + math.sqrt(2 * (top - v.ty) / gravity)
	return (v.tx - v.x) / seconds, vy, (v.tz - v.z) / seconds, seconds
end

-- Whether a root at (x, y, z) stands on a vent pad whose surface is at padTop: within `radius` flat and at most `hip + height` above it.
function WorldRuleMath.OnPad(x: number, y: number, z: number, padX: number, padZ: number, padTop: number, radius: number, hip: number, height: number): boolean
	if flat(x, z, padX, padZ) > radius then
		return false
	end
	local above = y - padTop
	return above >= -1 and above <= hip + height
end

function WorldRuleMath.ZipLength(z: ZipRow): number
	local dx, dy, dz = z.bx - z.ax, z.by - z.ay, z.bz - z.az
	return math.sqrt(dx * dx + dy * dy + dz * dz)
end

function WorldRuleMath.ZipSeconds(z: ZipRow, speed: number): number
	return WorldRuleMath.ZipLength(z) / speed
end

-- The rider's position `u` (0..1) along the cable.
function WorldRuleMath.ZipPoint(z: ZipRow, u: number): (number, number, number)
	u = math.clamp(u, 0, 1)
	return z.ax + (z.bx - z.ax) * u, z.ay + (z.by - z.ay) * u, z.az + (z.bz - z.az) * u
end

-- Whether a zip request is accepted, and why not (the order the server answers in).
function WorldRuleMath.CanZip(known: boolean, alive: boolean, inFlight: boolean, riding: boolean, coolLeft: number, distance: number?, reach: number): (boolean, string?)
	if not known then
		return false, "NoZip"
	end
	if not alive then
		return false, "Dead"
	end
	if inFlight or riding then
		return false, "Busy"
	end
	if coolLeft > 0 then
		return false, "Cooldown"
	end
	if distance == nil then
		return false, "NoCharacter"
	end
	if distance > reach then
		return false, "TooFar"
	end
	return true, nil
end

function WorldRuleMath.ShouldRecover(y: number, floorTop: number, killBelow: number): boolean
	return y < floorTop + killBelow
end

-- The respawn pad nearest in the flat plane (ties go to the lower pad).
function WorldRuleMath.NearestPad(pads: { PadRow }, x: number, z: number): PadRow?
	local best: PadRow? = nil
	local bestD = math.huge
	for _, pad in ipairs(pads) do
		local d = flat(x, z, pad.x, pad.z)
		if d < bestD or (d == bestD and best ~= nil and pad.y < best.y) then
			best, bestD = pad, d
		end
	end
	return best
end

function WorldRuleMath.JetVelocity(rise: number, gravity: number): number
	return math.sqrt(2 * gravity * rise)
end

return WorldRuleMath
