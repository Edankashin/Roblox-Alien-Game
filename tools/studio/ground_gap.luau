-- Paste into Studio's command bar (client datamodel, during Play). Samples every model in Workspace.ClientWild for 6 seconds and
-- returns one line per individual: species, size (studs tall), distance from the player, whether a contact/hover shadow disc exists,
-- then the gap of the lowest VISIBLE part above the ground under the model's MIDDLE (min / mean / max) and, separately, the minimum
-- of the gap against the highest of five rays (a step edge makes that one differ), and the share of samples with the middle gap over 0.15 studs.
-- Ignored as ground and as body: ContactShadow, HoverShadow, RarityShaft, RareClue. Round 19A target: ground species at rest within
-- 0.08 (a seated species such as Puffpuff reads slightly negative on purpose); a hoverer a steady gap with a shadow disc under it.
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local folder = Workspace:FindFirstChild("ClientWild")
if not folder then
	return "no Workspace.ClientWild (run this on the client during Play)"
end

local SKIP = { ContactShadow = true, HoverShadow = true, RarityShaft = true, RareClue = true }

local ignore = { folder }
local world = Workspace:FindFirstChild("World")
if world and world:FindFirstChild("Wild") then
	table.insert(ignore, world.Wild)
end
if Workspace:FindFirstChild("Effects") then
	table.insert(ignore, Workspace.Effects)
end
for _, p in ipairs(Players:GetPlayers()) do
	if p.Character then
		table.insert(ignore, p.Character)
	end
end
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = ignore
params.RespectCanCollide = true

local function lowestVisible(model: Model): number?
	local lowest = math.huge
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d.Transparency < 0.9 and not SKIP[d.Name] then
			local cf, h = d.CFrame, d.Size / 2
			local ey = math.abs(cf.RightVector.Y) * h.X + math.abs(cf.UpVector.Y) * h.Y + math.abs(cf.LookVector.Y) * h.Z
			lowest = math.min(lowest, cf.Position.Y - ey)
		end
	end
	return if lowest == math.huge then nil else lowest
end

-- The ground under the middle, and the highest of the middle and four edge rays.
local function groundUnder(model: Model, lowY: number): (number?, number?)
	local cf, size = model:GetBoundingBox()
	local reach = math.max(size.X, size.Z) * 0.3
	local middle: number? = nil
	local best: number? = nil
	for index, o in ipairs({ { 0, 0 }, { reach, 0 }, { -reach, 0 }, { 0, reach }, { 0, -reach } }) do
		local hit = Workspace:Raycast(Vector3.new(cf.Position.X + o[1], lowY + 6, cf.Position.Z + o[2]), Vector3.new(0, -24, 0), params)
		if hit then
			if index == 1 then
				middle = hit.Position.Y
			end
			best = math.max(best or -math.huge, hit.Position.Y)
		end
	end
	return middle, best
end

local function hasShadow(model: Model): boolean
	-- the disc is a sibling in ClientWild, named for the species' behaviour entry; match the nearest one under the model's middle
	local cf = model:GetBoundingBox()
	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("BasePart") and (child.Name == "ContactShadow" or child.Name == "HoverShadow") then
			local d = child.Position - cf.Position
			if math.sqrt(d.X * d.X + d.Z * d.Z) < 1.6 then
				return true
			end
		end
	end
	return false
end

local stats: { [Model]: { min: number, max: number, sum: number, edge: number, over: number, n: number, height: number } } = {}
local deadline = os.clock() + 6
local conn = RunService.Heartbeat:Connect(function()
	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("Model") then
			local low = lowestVisible(child)
			local middle, edge = nil, nil
			if low then
				middle, edge = groundUnder(child, low)
			end
			if low and middle and edge then
				local gap = low - middle
				local s = stats[child]
				if not s then
					s = { min = gap, max = gap, sum = 0, edge = math.huge, over = 0, n = 0, height = child:GetExtentsSize().Y }
					stats[child] = s
				end
				s.min = math.min(s.min, gap)
				s.max = math.max(s.max, gap)
				s.sum += gap
				s.edge = math.min(s.edge, low - edge) -- the gap against the HIGHEST of the five rays: its minimum is how far the body sinks into a step beside it
				s.n += 1
				if gap > 0.15 then
					s.over += 1
				end
			end
		end
	end
end)
while os.clock() < deadline do
	task.wait(0.1)
end
conn:Disconnect()

local at: Vector3? = nil
local character = Players.LocalPlayer and Players.LocalPlayer.Character
if character and character.PrimaryPart then
	at = character.PrimaryPart.Position
end

local lines = { "species\tsize\tdist\tshadow\tmin\tmean\tmax\tmin5(vs highest ray)\tover0.15" }
local models: { Model } = {}
for model in pairs(stats) do
	table.insert(models, model)
end
table.sort(models, function(a, b)
	return a.Name < b.Name
end)
for _, model in ipairs(models) do
	local s = stats[model]
	local dist = "?"
	if at then
		local p = model:GetPivot().Position
		dist = ("%.0f"):format(math.sqrt((p.X - at.X) ^ 2 + (p.Z - at.Z) ^ 2))
	end
	table.insert(
		lines,
		("%s\t%.1f\t%s\t%s\t%.2f\t%.2f\t%.2f\t%.2f\t%.0f%%"):format(
			model.Name, s.height, dist, if hasShadow(model) then "yes" else "NO", s.min, s.sum / math.max(1, s.n), s.max, s.edge, 100 * s.over / math.max(1, s.n)
		)
	)
end
return table.concat(lines, "\n")
