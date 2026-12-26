-- Paste into Studio's server command context (Play, Server view). RETURNS a string: the render cost of Workspace.World, per top-level
-- child (parts, shadow casters, collide, query, touch, MeshParts, Textures, lights), the five costliest ground chunks, and the
-- scatter parts by kind. Read-only; run it with Flags.Round19A on and off to compare, on the same seed.
local world = workspace:FindFirstChild("World")
if not world then
	return "no Workspace.World"
end

local function tally(root: Instance)
	local t = { parts = 0, shadow = 0, collide = 0, query = 0, touch = 0, mesh = 0, textures = 0, lights = 0, transparent = 0, neon = 0 }
	local function visit(inst: Instance)
		if inst:IsA("BasePart") then
			t.parts += 1
			if inst.CastShadow then t.shadow += 1 end
			if inst.CanCollide then t.collide += 1 end
			if inst.CanQuery then t.query += 1 end
			if inst.CanTouch then t.touch += 1 end
			if inst:IsA("MeshPart") then t.mesh += 1 end
			if inst.Transparency > 0 and inst.Transparency < 1 then t.transparent += 1 end
			if inst.Material == Enum.Material.Neon then t.neon += 1 end
		elseif inst:IsA("Texture") or inst:IsA("Decal") then
			t.textures += 1
		elseif inst:IsA("Light") then
			t.lights += 1
		end
	end
	visit(root)
	for _, d in ipairs(root:GetDescendants()) do
		visit(d)
	end
	return t
end

local function line(name: string, t): string
	return ("%-18s parts %6d  shadow %6d  collide %6d  query %6d  touch %6d  mesh %5d  tex %6d  lights %3d  translucent %4d  neon %4d"):format(
		name, t.parts, t.shadow, t.collide, t.query, t.touch, t.mesh, t.textures, t.lights, t.transparent, t.neon)
end

local out = {}
local total = { parts = 0, shadow = 0, collide = 0, query = 0, touch = 0, mesh = 0, textures = 0, lights = 0, transparent = 0, neon = 0 }
table.insert(out, ("World children, StreamingEnabled=%s"):format(tostring(workspace.StreamingEnabled)))
for _, child in ipairs(world:GetChildren()) do
	local t = tally(child)
	if t.parts + t.textures + t.lights > 0 then
		table.insert(out, line(child.Name, t))
		for k, v in pairs(t) do
			total[k] += v
		end
	end
end
table.insert(out, line("TOTAL", total))

-- the five costliest ground chunks (score: parts + textures + shadow casters)
local ground = world:FindFirstChild("Ground")
if ground then
	local chunks = {}
	for _, c in ipairs(ground:GetChildren()) do
		local t = tally(c)
		table.insert(chunks, { name = c.Name, t = t, score = t.parts + t.textures + t.shadow, mode = c:IsA("Model") and c.ModelStreamingMode.Name or "-" })
	end
	table.sort(chunks, function(a, b) return a.score > b.score end)
	table.insert(out, ("Ground chunks: %d; the 5 costliest"):format(#chunks))
	for i = 1, math.min(5, #chunks) do
		table.insert(out, line(chunks[i].name .. " " .. chunks[i].mode, chunks[i].t))
	end
	local byName = {}
	for _, d in ipairs(ground:GetDescendants()) do
		if d:IsA("BasePart") then
			byName[d.Name] = (byName[d.Name] or 0) + 1
		end
	end
	local names = {}
	for n, c in pairs(byName) do table.insert(names, { n = n, c = c }) end
	table.sort(names, function(a, b) return a.c > b.c end)
	local bits = {}
	for _, e in ipairs(names) do table.insert(bits, e.n .. "=" .. e.c) end
	table.insert(out, "Ground parts by name: " .. table.concat(bits, ", "))
end

-- scatter parts by prop kind (the Model's name), top 15, with how many carry the Decor attribute
local scatter = world:FindFirstChild("Scatter")
if scatter then
	local byKind = {}
	local models = 0
	for _, m in ipairs(scatter:GetChildren()) do
		local n = 0
		if m:IsA("BasePart") then
			n = 1
		else
			for _, d in ipairs(m:GetDescendants()) do
				if d:IsA("BasePart") then n += 1 end
			end
		end
		models += 1
		local e = byKind[m.Name]
		if not e then
			e = { n = m.Name, parts = 0, props = 0, shadow = 0 }
			byKind[m.Name] = e
		end
		e.parts += n
		e.props += 1
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") and d.CastShadow then e.shadow += 1 end
		end
	end
	local list = {}
	for _, e in pairs(byKind) do table.insert(list, e) end
	table.sort(list, function(a, b) return a.parts > b.parts end)
	table.insert(out, ("Scatter: %d props; top 15 kinds by parts (kind: parts, props, shadow casters)"):format(models))
	for i = 1, math.min(15, #list) do
		local e = list[i]
		table.insert(out, ("  %-22s parts %5d  props %4d  shadow %5d"):format(e.n, e.parts, e.props, e.shadow))
	end
end
return table.concat(out, "\n")
