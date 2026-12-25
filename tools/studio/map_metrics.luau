-- Round 19A map metrics. Paste into Studio's SERVER datamodel during Play (execute_luau). Reads Shared/WorldGrid for the place's
-- world, floods from the camp on foot (climb <= 1 stud a cell; water is waded at its bed, WADE = false keeps out of it) and with jumps (climb <= 5), and reports walkable area,
-- walking distance and time (at Gear.BaseWalkSpeed) to named places and to the farthest reachable cell, and whether each wild
-- alien in Workspace.World.Wild stands on a reachable cell. Read only.
local RS = game:GetService("ReplicatedStorage")
local Shared = RS:WaitForChild("Shared")
local WorldGrid = require(Shared.WorldGrid)
local Place = require(Shared.Place)
local Gear = require(Shared.data.Gear)
local grid = WorldGrid.For(Place.WorldId())
local n, cell, origin = grid.count, grid.cell, grid.origin
local WADE = true
local function surf(c)
	local top = grid.heights[c]
	local d = grid.deck[c]
	if d and d > top then top = d end
	return top
end
local function flood(climb, drop)
	local dist = table.create(n * n, math.huge)
	local start = WorldGrid.Index(grid, 0, 0)
	dist[start] = 0
	-- binary heap of {d, c}
	local heap, size = {}, 0
	local function push(d, c)
		size += 1
		local i = size
		heap[i] = { d, c }
		while i > 1 do
			local p = i // 2
			if heap[p][1] <= heap[i][1] then break end
			heap[p], heap[i] = heap[i], heap[p]
			i = p
		end
	end
	local function pop()
		local top = heap[1]
		heap[1] = heap[size]
		heap[size] = nil
		size -= 1
		local i = 1
		while true do
			local l, r, s = i * 2, i * 2 + 1, i
			if l <= size and heap[l][1] < heap[s][1] then s = l end
			if r <= size and heap[r][1] < heap[s][1] then s = r end
			if s == i then break end
			heap[s], heap[i] = heap[i], heap[s]
			i = s
		end
		return top
	end
	push(0, start)
	local steps = 0
	while size > 0 do
		local top = pop()
		local d, c = top[1], top[2]
		if d <= dist[c] then
			local i, j = (c - 1) % n, (c - 1) // n
			local h = surf(c)
			for dj = -1, 1 do
				for di = -1, 1 do
					if di ~= 0 or dj ~= 0 then
						local ni, nj = i + di, j + dj
						if ni >= 0 and nj >= 0 and ni < n and nj < n then
							local nc = nj * n + ni + 1
							if WADE or grid.water[nc] == nil then
								local dh = surf(nc) - h
								if dh <= climb and dh >= -drop then
									local nd = d + cell * ((di ~= 0 and dj ~= 0) and 1.4142 or 1)
									if nd < dist[nc] then
										dist[nc] = nd
										push(nd, nc)
									end
								end
							end
						end
					end
				end
			end
		end
		steps += 1
		if steps % 4000 == 0 then task.wait() end
	end
	return dist
end
local foot = flood(1, 8) -- walk up 1-stud steps, step down ledges up to 8
local jump = flood(5, 60)
local function area(dist)
	local a = 0
	for c = 1, n * n do if dist[c] < math.huge then a += 1 end end
	return a * cell * cell
end
local out = {}
local speed = Gear.BaseWalkSpeed
local total = n * n * cell * cell
local water = 0
for _ in grid.water do water += 1 end
table.insert(out, ("grid %d x %d cells of %d studs = %d x %d studs, %d studs2; water %d studs2"):format(n, n, cell, n * cell, n * cell, total, water * cell * cell))
table.insert(out, ("reachable on foot %d studs2 (%.1f%%), with jumps %d studs2 (%.1f%%)"):format(area(foot), 100 * area(foot) / total, area(jump), 100 * area(jump) / total))
local far, farC = 0, 1
for c = 1, n * n do if foot[c] < math.huge and foot[c] > far then far, farC = foot[c], c end end
table.insert(out, ("farthest foot-reachable cell (%d, %d): %.0f studs, %.0f s at %d studs/s"):format(origin + ((farC - 1) % n) * cell, origin + ((farC - 1) // n) * cell, far, far / speed, speed))
local places = { Shrine = { 0, 155 }, ForestCentre = { 130, 120 }, CaveCentre = { -130, -120 }, North = { 0, -150 }, East = { 150, 0 }, West = { -150, 0 }, South = { 0, 150 } }
for _, s in grid.gen.Sights or {} do
	if typeof(s) == "table" and s.x then places["Sight_" .. tostring(s.id or s.name)] = { s.x, s.z } end
end
local names = {}
for k in places do table.insert(names, k) end
table.sort(names)
for _, k in names do
	local p = places[k]
	if WorldGrid.Inside(grid, p[1], p[2]) then
		local d = foot[WorldGrid.Index(grid, p[1], p[2])]
		table.insert(out, ("  %s (%d, %d): %s"):format(k, p[1], p[2], d < math.huge and ("%.0f studs, %.0f s"):format(d, d / speed) or "NOT reachable on foot"))
	end
end
local gen = grid.gen :: any
if gen.Habitats then
	local bad, pts = 0, 0
	for _, h in gen.Habitats do
		for k = 1, #h.points, 2 do
			pts += 1
			if foot[WorldGrid.Index(grid, h.points[k], h.points[k + 1])] == math.huge then bad += 1 table.insert(out, ("  habitat point NOT reachable: %s (%d, %d)"):format(h.id, h.points[k], h.points[k + 1])) end
		end
	end
	table.insert(out, ("habitats %d, points %d, unreachable %d"):format(#gen.Habitats, pts, bad))
end
local wild = workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Wild")
if wild then
	local nFoot, nJump, nNone, list = 0, 0, 0, {}
	local sumD = 0
	for _, p in wild:GetChildren() do
		if p:IsA("BasePart") then
			local c = WorldGrid.Index(grid, p.Position.X, p.Position.Z)
			if foot[c] < math.huge then nFoot += 1 sumD += foot[c]
			elseif jump[c] < math.huge then nJump += 1 table.insert(list, ("  jump only: %s (%d, %d)"):format(p.Name, p.Position.X, p.Position.Z))
			else nNone += 1 table.insert(list, ("  UNREACHABLE: %s (%d, %d)"):format(p.Name, p.Position.X, p.Position.Z)) end
		end
	end
	table.insert(out, ("wild aliens: %d on foot-reachable cells (mean walk %.0f s from camp), %d need a jump, %d unreachable"):format(nFoot, nFoot > 0 and sumD / nFoot / speed or 0, nJump, nNone))
	for _, l in list do table.insert(out, l) end
end
return table.concat(out, "\n")
