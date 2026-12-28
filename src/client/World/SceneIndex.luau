--!strict
-- StarterPlayerScripts.Client.World.SceneIndex: a one-time client index of the scenery's bounding boxes around a centre, for the scripted cameras
-- (World/CrashArrival). The world builders mark trees, rocks, scatter and grass CanQuery = false (shared/Props, server/Meadow), and raycasts and
-- spatial queries never see such parts, so line-of-sight tests for a camera cannot use them. This reads every BasePart near the centre once (in
-- chunks, yielding between them), stores the world-space axis-aligned box of each in a grid, and answers segment-vs-box questions from that.
-- Presentation only: nothing here touches a part except what the caller does with the parts it is given.

local Workspace = game:GetService("Workspace")

local SceneIndex = {}

type Entry = { part: BasePart, min: Vector3, max: Vector3 }

local CELL = 24
local entries: { Entry } = {}
local grid: { [number]: { Entry } } = {}
local ready = false

local function cellKey(cx: number, cz: number): number
	return cx * 100003 + cz
end

local function skipped(part: BasePart): boolean
	if part:IsA("Terrain") or part.Transparency >= 0.5 or part.Size.Magnitude < 0.4 then
		return true
	end
	-- Rendered aliens (wild, companions) are never scenery: a shot of one must not hide it (seen 2026-12-27: Moop drawn see-through in its own shot).
	for _, name in ipairs({ "ClientWild", "ClientCompanions" }) do
		local folder = Workspace:FindFirstChild(name)
		if folder and part:IsDescendantOf(folder) then
			return true
		end
	end
	-- nor are the aliens' plain server bodies (World.Wild), which the renderer keeps invisible: World/CrashArrival addWildBodies says why.
	local world = Workspace:FindFirstChild("World")
	local wild = if world then world:FindFirstChild("Wild") else nil
	if wild and part:IsDescendantOf(wild) then
		return true
	end
	local model = part:FindFirstAncestorOfClass("Model")
	while model do
		if model.Name == "WreckShip" or model.Name == "FlightShip" or model:FindFirstChildOfClass("Humanoid") ~= nil then
			return true
		end
		local parent = model.Parent
		model = if parent then parent:FindFirstAncestorOfClass("Model") else nil
	end
	if part.Name:sub(1, 12) == "CrashArrival" then
		return true
	end
	return false
end

local function boxOf(part: BasePart): (Vector3, Vector3)
	local cf, size = part.CFrame, part.Size
	local half = size / 2
	local x = math.abs(cf.RightVector.X) * half.X + math.abs(cf.UpVector.X) * half.Y + math.abs(cf.LookVector.X) * half.Z
	local y = math.abs(cf.RightVector.Y) * half.X + math.abs(cf.UpVector.Y) * half.Y + math.abs(cf.LookVector.Y) * half.Z
	local z = math.abs(cf.RightVector.Z) * half.X + math.abs(cf.UpVector.Z) * half.Y + math.abs(cf.LookVector.Z) * half.Z
	local half3 = Vector3.new(x, y, z)
	return cf.Position - half3, cf.Position + half3
end

local function insert(into: { Entry }, bucketsOf: { [number]: { Entry } }, part: BasePart)
	local lo, hi = boxOf(part)
	if hi.X - lo.X >= 600 or hi.Z - lo.Z >= 600 then
		return
	end
	local entry: Entry = { part = part, min = lo, max = hi }
	table.insert(into, entry)
	for cx = math.floor(lo.X / CELL), math.floor(hi.X / CELL) do
		for cz = math.floor(lo.Z / CELL), math.floor(hi.Z / CELL) do
			local key = cellKey(cx, cz)
			local bucket = bucketsOf[key]
			if bucket == nil then
				bucket = {}
				bucketsOf[key] = bucket
			end
			table.insert(bucket, entry)
		end
	end
end

local centreAt = Vector3.zero
local radiusAt = 0
local watcher: RBXScriptConnection? = nil

local function inRange(part: BasePart): boolean
	local dx, dz = part.Position.X - centreAt.X, part.Position.Z - centreAt.Z
	return dx * dx + dz * dz <= radiusAt * radiusAt and not skipped(part)
end

-- Index every part within `radius` studs (flat) of `centre`, yielding every `chunk` instances. Call from a task. A rebuild swaps in when done, so the
-- old index keeps answering meanwhile; parts that appear later (scenery the renderers build after the loader) are added as they arrive.
function SceneIndex.Build(centre: Vector3, radius: number, chunk: number)
	centreAt, radiusAt = centre, radius
	local newEntries: { Entry } = {}
	local newGrid: { [number]: { Entry } } = {}
	local count = 0
	for _, instance in ipairs(Workspace:GetDescendants()) do
		count += 1
		if count % chunk == 0 then
			task.wait()
		end
		if instance:IsA("BasePart") and instance.Parent ~= nil and inRange(instance) then
			insert(newEntries, newGrid, instance)
		end
	end
	entries, grid = newEntries, newGrid
	ready = true
	if watcher == nil then
		watcher = Workspace.DescendantAdded:Connect(function(instance: Instance)
			if instance:IsA("BasePart") then
				task.defer(function()
					if ready and instance.Parent and inRange(instance) then
						insert(entries, grid, instance)
					end
				end)
			end
		end)
	end
end

function SceneIndex.Ready(): boolean
	return ready
end

function SceneIndex.Count(): number
	return #entries
end

function SceneIndex.Clear()
	ready = false
	if watcher then
		watcher:Disconnect()
		watcher = nil
	end
	table.clear(entries)
	table.clear(grid)
end

-- Slab test: does the segment a-b pass through the box grown by `pad`?
local function crosses(entry: Entry, a: Vector3, b: Vector3, pad: number): boolean
	local tMin, tMax = 0, 1
	local d = b - a
	for axis = 1, 3 do
		local o = if axis == 1 then a.X elseif axis == 2 then a.Y else a.Z
		local v = if axis == 1 then d.X elseif axis == 2 then d.Y else d.Z
		local l = (if axis == 1 then entry.min.X elseif axis == 2 then entry.min.Y else entry.min.Z) - pad
		local h = (if axis == 1 then entry.max.X elseif axis == 2 then entry.max.Y else entry.max.Z) + pad
		if math.abs(v) < 1e-6 then
			if o < l or o > h then
				return false
			end
		else
			local t1, t2 = (l - o) / v, (h - o) / v
			if t1 > t2 then
				t1, t2 = t2, t1
			end
			tMin = math.max(tMin, t1)
			tMax = math.min(tMax, t2)
			if tMin > tMax then
				return false
			end
		end
	end
	return true
end

-- Every indexed part the segment a-b passes through (boxes grown by `pad`), minus the parts `ignore` says to skip.
function SceneIndex.Along(a: Vector3, b: Vector3, pad: number, ignore: ((BasePart) -> boolean)?): { BasePart }
	local found: { BasePart } = {}
	if not ready then
		return found
	end
	local seen: { [Entry]: boolean } = {}
	for cx = math.floor((math.min(a.X, b.X) - pad) / CELL), math.floor((math.max(a.X, b.X) + pad) / CELL) do
		for cz = math.floor((math.min(a.Z, b.Z) - pad) / CELL), math.floor((math.max(a.Z, b.Z) + pad) / CELL) do
			local bucket = grid[cellKey(cx, cz)]
			if bucket then
				for _, entry in ipairs(bucket) do
					if not seen[entry] then
						seen[entry] = true
						if entry.part.Parent and crosses(entry, a, b, pad) and not (ignore and ignore(entry.part)) then
							table.insert(found, entry.part)
						end
					end
				end
			end
		end
	end
	return found
end

-- Is `point` within `pad` of a part's box (a camera must never sit in or against scenery)? A box whose top is more than `belowSlack` under the
-- point is the ground the camera stands over, and does not count.
function SceneIndex.Near(point: Vector3, pad: number, belowSlack: number, ignore: ((BasePart) -> boolean)?): boolean
	if not ready then
		return false
	end
	local bucket = grid[cellKey(math.floor(point.X / CELL), math.floor(point.Z / CELL))]
	if bucket == nil then
		return false
	end
	for _, entry in ipairs(bucket) do
		local lo, hi = entry.min, entry.max
		if point.X >= lo.X - pad and point.X <= hi.X + pad and point.Z >= lo.Z - pad and point.Z <= hi.Z + pad and point.Y >= lo.Y - pad and point.Y <= hi.Y + pad then
			if hi.Y >= point.Y - belowSlack and entry.part.Parent and not (ignore and ignore(entry.part)) then
				return true
			end
		end
	end
	return false
end

return SceneIndex
