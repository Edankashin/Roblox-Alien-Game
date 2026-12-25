-- Paste into Studio's command bar (client datamodel, during Play). Samples every model in Workspace.ClientWild for 6 seconds and
-- returns one line per individual: species, size (studs tall), min gap, max gap, share of samples with the gap over 0.15 studs.
-- The gap is the lowest VISIBLE part of the model above the highest ground under its middle and edges. Round 19A target: ground species
-- at rest within 0.08, a hoverer a steady gap with a ContactShadow or HoverShadow disc under it. Hoverers read as intended, not as faults.
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local folder = Workspace:FindFirstChild("ClientWild")
if not folder then
	return "no Workspace.ClientWild (run this on the client during Play)"
end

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
		if d:IsA("BasePart") and d.Transparency < 0.9 then
			local cf, h = d.CFrame, d.Size / 2
			local ey = math.abs(cf.RightVector.Y) * h.X + math.abs(cf.UpVector.Y) * h.Y + math.abs(cf.LookVector.Y) * h.Z
			lowest = math.min(lowest, cf.Position.Y - ey)
		end
	end
	return if lowest == math.huge then nil else lowest
end

local function groundUnder(model: Model, lowY: number): number?
	local cf, size = model:GetBoundingBox()
	local reach = math.max(size.X, size.Z) * 0.3
	local best: number? = nil
	for _, o in ipairs({ { 0, 0 }, { reach, 0 }, { -reach, 0 }, { 0, reach }, { 0, -reach } }) do
		local hit = Workspace:Raycast(Vector3.new(cf.Position.X + o[1], lowY + 6, cf.Position.Z + o[2]), Vector3.new(0, -24, 0), params)
		if hit then
			best = math.max(best or -math.huge, hit.Position.Y)
		end
	end
	return best
end

local stats: { [Model]: { min: number, max: number, over: number, n: number, height: number } } = {}
local deadline = os.clock() + 6
local conn = RunService.Heartbeat:Connect(function()
	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("Model") then
			local low = lowestVisible(child)
			local ground = if low then groundUnder(child, low) else nil
			if low and ground then
				local gap = low - ground
				local s = stats[child]
				if not s then
					s = { min = gap, max = gap, over = 0, n = 0, height = child:GetExtentsSize().Y }
					stats[child] = s
				end
				s.min = math.min(s.min, gap)
				s.max = math.max(s.max, gap)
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

local lines = { "species\tsize\tmin\tmax\tover0.15" }
local models: { Model } = {}
for model in pairs(stats) do
	table.insert(models, model)
end
table.sort(models, function(a, b)
	return a.Name < b.Name
end)
for _, model in ipairs(models) do
	local s = stats[model]
	table.insert(lines, ("%s\t%.1f\t%.2f\t%.2f\t%.0f%%"):format(model.Name, s.height, s.min, s.max, 100 * s.over / math.max(1, s.n)))
end
return table.concat(lines, "\n")
