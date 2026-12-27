--!strict
-- StarterPlayerScripts.Client.World.NodeRenderer: presentation for the key-material nodes the server
-- places under Workspace.World.Materials. Each node is a plain anchored part with attributes
-- (MaterialId, NodeId, Available, WaitingFor); the server hides it while it is collected and dims it
-- while its condition is not met (WaitingFor names the condition, e.g. "Night"). This module adds the
-- nameplate (the material's name, plus "Only at night" while waiting, visible within data/Hud Plates.NodeStuds, or from any distance
-- for the node a tutorial or quest marker points at)
-- and a gentle bob and slow spin, both local: the server never moves a node, so a local CFrame does
-- not fight replication. Both pause while a node is unavailable. Nothing here decides anything; the
-- Collect flow asks the server.
-- What is seen is a small build of blocks (data/NodeLooks) that follows the server's part, which is hidden on this client only and stays
-- the raycast target; a material with no look keeps the plain part.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local Place = require(Shared:WaitForChild("Place"))
local PlateMath = require(Shared:WaitForChild("PlateMath"))
local NodeLooks = require(Shared:WaitForChild("data"):WaitForChild("NodeLooks"))
local KeyMaterials = require(Shared:WaitForChild("data"):WaitForChild("KeyMaterials"))
local HudData = require(Shared:WaitForChild("data"):WaitForChild("Hud"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local MaterialInfo = require(Shared:WaitForChild("MaterialInfo"))
local Builder = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Builder"))
local Waypoint = require(script.Parent:WaitForChild("Waypoint"))
local LabelGate = require(script.Parent:WaitForChild("LabelGate"))

local NodeRenderer = {}

local FOLDER_NAME = "Materials"
local PLATE_LIFT = 1.2 -- studs between the top of the node (plus its bob) and its nameplate
local PLATE_W = 7 -- studs
local PLATE_H = 2
local NAME_H = 0.55 -- the name line's share of the plate's height; the hidden-hint line takes the rest
-- The material's icon, when the pack has it: a square the name line's height at the plate's left edge, with
-- the name shifted right by its width plus a gap (of the plate's width). The plate is wider than tall, so
-- the square's width as a fraction of the plate is its height share scaled by the plate's proportions.
local PLATE_ICON_W = NAME_H * PLATE_H / PLATE_W
local PLATE_ICON_GAP = 0.02

type Record = {
	part: Part,
	materialId: string,
	nodeId: string,
	base: CFrame,
	phase: number,
	available: boolean,
	blocks: { Part }, -- the look's blocks and where each stands from the node's centre; empty for a material with no look
	offsets: { CFrame },
	plate: BillboardGui,
	hintLabel: TextLabel,
	condLabel: TextLabel?, -- Round 18: the condition line (when this material's nodes exist)
	availableConn: RBXScriptConnection,
	waitingConn: RBXScriptConnection,
}

local records: { [Part]: Record } = {}
local rng = Random.new()
local renderConn: RBXScriptConnection? = nil
local folderConns: { RBXScriptConnection } = {}
local running = false
local targetAccumulator = 0 -- seconds since the nodes last judged the marker rule
local localPlayer = Players.LocalPlayer

local function rootPosition(): Vector3?
	local character = localPlayer.Character
	if not character then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position
	end
	return nil
end

-- Round 18: the plate carries two plain lines under the name, from data (shared/MaterialInfo): what the material is needed for and when its
-- nodes exist. Taller plate: name, purpose, condition (the hint line stays for the flag-off plate only).
local R18_PLATE_H = 3.2
local R18_NAME_H = 0.36
local R18_LINE_H = 0.3

local function purposeText(materialId: string): string
	local uses = MaterialInfo.Uses(materialId)
	local first = uses[1]
	if not first then
		return if MaterialInfo.ConditionKey(materialId) == "Quest" then Strings.NODE_COND_QUEST else Strings.NODE_PURPOSE_NONE
	end
	local text = Strings.NODE_PURPOSE:format(first.moduleName, first.count)
	for index = 2, #uses do
		text ..= ", " .. Strings.NODE_PURPOSE_MORE:format(uses[index].moduleName, uses[index].count)
	end
	return text
end

local function conditionText(materialId: string): string
	local key = MaterialInfo.ConditionKey(materialId)
	if key == "Any" then
		return Strings.NODE_COND_ANY
	elseif key == "Quest" then
		return Strings.NODE_COND_QUEST
	end
	return Strings.NODE_COND_ONLY:format(Builder.text("COND_PHRASE_" .. key))
end

local function buildPlateR18(part: Part, materialId: string): (BillboardGui, TextLabel, TextLabel)
	local plate = Instance.new("BillboardGui")
	plate.Name = "Nameplate"
	plate.Adornee = part
	plate.Size = UDim2.fromScale(PLATE_W, R18_PLATE_H)
	plate.StudsOffsetWorldSpace = Vector3.new(0, part.Size.Y / 2 + Config.WildBobStuds + PLATE_LIFT, 0)
	plate.MaxDistance = HudData.Plates.NodeStuds
	plate.AlwaysOnTop = false
	plate.LightInfluence = 0
	plate.ResetOnSpawn = false
	local iconW = R18_NAME_H * R18_PLATE_H / PLATE_W
	local icon = Builder.icon({ parent = plate, name = "Icon", key = materialId, size = UDim2.fromScale(iconW, R18_NAME_H) })
	local shift = if icon then iconW + PLATE_ICON_GAP else 0
	Builder.label({
		parent = plate,
		name = "Name",
		text = Builder.text("MATERIAL_" .. materialId),
		textSize = Theme.TextSize.Label,
		color = Theme.Colors.Featured,
		position = UDim2.fromScale(shift, 0),
		size = UDim2.fromScale(1 - shift, R18_NAME_H),
	})
	Builder.label({
		parent = plate,
		name = "Purpose",
		text = purposeText(materialId),
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Panel,
		position = UDim2.fromScale(0, R18_NAME_H + 0.02),
		size = UDim2.fromScale(1, R18_LINE_H),
	})
	local cond = Builder.label({
		parent = plate,
		name = "Condition",
		text = conditionText(materialId),
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Select,
		position = UDim2.fromScale(0, R18_NAME_H + R18_LINE_H + 0.04),
		size = UDim2.fromScale(1, R18_LINE_H),
	})
	local hint = Builder.label({
		parent = plate,
		name = "Hint",
		text = "",
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Select,
		position = UDim2.fromScale(0, 0.99),
		size = UDim2.fromScale(1, 0.01),
	})
	hint.Visible = false
	plate.Parent = part
	return plate, hint, cond
end

local function buildPlate(part: Part, materialId: string): (BillboardGui, TextLabel)
	local plate = Instance.new("BillboardGui")
	plate.Name = "Nameplate"
	plate.Adornee = part
	plate.Size = UDim2.fromScale(PLATE_W, PLATE_H) -- studs
	plate.StudsOffsetWorldSpace = Vector3.new(0, part.Size.Y / 2 + Config.WildBobStuds + PLATE_LIFT, 0)
	plate.MaxDistance = HudData.Plates.NodeStuds
	plate.AlwaysOnTop = false
	plate.LightInfluence = 0
	plate.ResetOnSpawn = false
	local icon = Builder.icon({
		parent = plate,
		name = "Icon",
		key = materialId, -- the material ids are the icon keys
		size = UDim2.fromScale(PLATE_ICON_W, NAME_H),
	})
	local shift = if icon then PLATE_ICON_W + PLATE_ICON_GAP else 0
	Builder.label({
		parent = plate,
		name = "Name",
		text = Builder.text("MATERIAL_" .. materialId),
		textSize = Theme.TextSize.Label,
		color = Theme.Colors.Featured,
		position = UDim2.fromScale(shift, 0),
		size = UDim2.fromScale(1 - shift, NAME_H),
	})
	local hint = Builder.label({
		parent = plate,
		name = "Hint",
		text = "",
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Select,
		position = UDim2.fromScale(0, NAME_H),
		size = UDim2.fromScale(1, 1 - NAME_H),
	})
	hint.Visible = false
	plate.Parent = part
	return plate, hint
end

local WHITE, BLACK = Theme.Hex("FFFFFF"), Theme.Hex("000000")

-- The blocks of a material's look (data/NodeLooks), hidden until refresh shows them, and the server's part hidden on this client.
local function buildLook(part: Part, materialId: string): ({ Part }, { CFrame })
	local look = NodeLooks.ByMaterial[materialId]
	if materialId == "WreckPlate" and Flags.Round19B and Flags.Round19C then
		-- Round 19C: the pickup adopts the striped plate the cinematic throws (data/WreckShip Round19C.PickupLook): a seamless hand-over
		local rows = (require(Shared:WaitForChild("data"):WaitForChild("WreckShip")) :: any).Round19C.PickupLook
		local adopted: any = {}
		for _, row in ipairs(rows) do
			table.insert(adopted, { size = Vector3.new(row.size[1], row.size[2], row.size[3]), at = Vector3.new(row.at[1], row.at[2], row.at[3]), color = row.color })
		end
		look = adopted
	end
	local def = KeyMaterials[materialId]
	if look == nil or def == nil then
		return {}, {}
	end
	local hue = Theme.Hex(def.color)
	local scale = part.Size.Y / 3 -- the looks are drawn for a 3-stud node
	local blocks: { Part }, offsets: { CFrame } = {}, {}
	for _, row in ipairs(look) do
		local shade = row.shade or 1
		local piece = Instance.new("Part")
		piece.Name = "NodeBlock"
		piece.Size = row.size * scale
		piece.Color = if row.color then Theme.Hex(row.color)
			elseif shade > 1 then hue:Lerp(WHITE, math.min(1, shade - 1))
			else hue:Lerp(BLACK, 1 - shade)
		piece.Material = if row.neon and def.glows then Enum.Material.Neon else Enum.Material.SmoothPlastic
		piece.Anchored = true
		piece.CanCollide = false
		piece.CanTouch = false
		piece.CanQuery = false
		piece.Transparency = 1
		piece.Parent = part
		table.insert(blocks, piece)
		table.insert(offsets, CFrame.new(row.at * scale) * CFrame.Angles(0, math.rad(row.yaw or 0), 0) * CFrame.Angles(0, 0, math.rad(row.roll or 0)))
	end
	part.LocalTransparencyModifier = 1
	return blocks, offsets
end

-- Stands a node at `at`: its part, and its look upright on the part's point (a cylinder node lies on its side, its look does not).
local function stand(record: Record, at: CFrame, angle: number)
	record.part.CFrame = at
	local upright = CFrame.new(at.Position) * CFrame.Angles(0, angle, 0)
	for index, piece in ipairs(record.blocks) do
		piece.CFrame = upright * record.offsets[index]
	end
end

local function readAvailable(part: Part): boolean
	local value = part:GetAttribute("Available")
	return if type(value) == "boolean" then value else true
end

local function readWaitingFor(part: Part): string
	local value = part:GetAttribute("WaitingFor")
	return if type(value) == "string" then value else ""
end

-- Available: plate on, bob and spin run. Waiting on a condition: plate on with the hint, parked still.
-- Taken: plate off, parked still.
local function refresh(record: Record)
	local available = readAvailable(record.part)
	local waitingFor = readWaitingFor(record.part)
	record.available = available
	LabelGate.Set(record.plate, available or waitingFor ~= "")
	record.hintLabel.Visible = not available and waitingFor ~= "" and record.condLabel == nil
	if waitingFor ~= "" then
		record.hintLabel.Text = Strings.NODE_HIDDEN_HINT:format(Builder.text("COND_PHRASE_" .. waitingFor))
	end
	local transparency = if available then 0 elseif waitingFor ~= "" then Place.Layout().NodeWaitingTransparency else 1
	for _, piece in ipairs(record.blocks) do
		piece.Transparency = transparency
	end
	if not available then
		stand(record, record.base, record.phase) -- park it so the respawn starts from rest
	end
end

local function track(instance: Instance)
	if not instance:IsA("Part") or records[instance] then
		return
	end
	local materialId = instance:GetAttribute("MaterialId")
	local nodeId = instance:GetAttribute("NodeId")
	if type(materialId) ~= "string" or type(nodeId) ~= "string" then
		return
	end
	local plate: BillboardGui, hint: TextLabel, cond: TextLabel? = nil, nil, nil
	if Flags.Round18 then
		plate, hint, cond = buildPlateR18(instance, materialId)
	else
		plate, hint = buildPlate(instance, materialId)
	end
	local blocks, offsets = buildLook(instance, materialId)
	local function onAttribute()
		local current = records[instance]
		if current then
			refresh(current)
		end
	end
	local record: Record = {
		part = instance,
		materialId = materialId,
		nodeId = nodeId,
		base = instance.CFrame,
		phase = rng:NextNumber(0, math.pi * 2),
		available = true,
		blocks = blocks,
		offsets = offsets,
		plate = plate,
		hintLabel = hint,
		condLabel = cond,
		availableConn = instance:GetAttributeChangedSignal("Available"):Connect(onAttribute),
		waitingConn = instance:GetAttributeChangedSignal("WaitingFor"):Connect(onAttribute),
	}
	records[instance] = record
	refresh(record)
end

local function untrack(instance: Instance)
	if not instance:IsA("Part") then
		return
	end
	local record = records[instance]
	if record then
		records[instance] = nil
		record.availableConn:Disconnect()
		record.waitingConn:Disconnect()
		if record.plate.Parent then
			record.plate:Destroy()
		end
		for _, piece in ipairs(record.blocks) do
			piece:Destroy()
		end
		instance.LocalTransparencyModifier = 0
	end
end

-- A node's plate is drawn within NodeStuds, and from any distance for the node a marker (the tutorial's, a quest's) points at: that
-- marker is where the player is being sent, so its name is worth reading from far. Judged a few times a second.
local function judgeTargets()
	local plates = HudData.Plates
	local target = Waypoint.Target()
	local sameSpot = plates.TargetSameSpotStuds * plates.TargetSameSpotStuds
	for _, record in pairs(records) do
		local isTarget = false
		if target then
			local dx, dz = record.base.Position.X - target.X, record.base.Position.Z - target.Z
			isTarget = dx * dx + dz * dz <= sameSpot
		end
		local range = PlateMath.NodeRange(isTarget, plates.NodeStuds, plates.NodeTargetStuds)
		if record.plate.MaxDistance ~= range then
			record.plate.MaxDistance = range
		end
	end
end

local function onRender(dt: number)
	targetAccumulator += dt
	if targetAccumulator >= HudData.Plates.PollSeconds then
		targetAccumulator = 0
		judgeTargets()
	end
	local now = os.clock()
	local omega = math.pi * 2 * Config.WildBobHz
	local spin = math.pi * 2 / Place.Layout().NodeSpinSeconds
	for part, record in pairs(records) do
		if not part.Parent or not record.available then
			continue
		end
		local dy = math.sin(now * omega + record.phase) * Config.WildBobStuds
		local angle = (now * spin + record.phase) % (math.pi * 2)
		stand(record, record.base * CFrame.Angles(0, angle, 0) + Vector3.new(0, dy, 0), angle)
	end
end

-- Public API -------------------------------------------------------------

-- Watches Workspace.World.Materials. Returns at once; if the folder never appears nothing is drawn.
function NodeRenderer.Start()
	if running then
		return
	end
	running = true
	if renderConn then
		renderConn:Disconnect()
	end
	renderConn = RunService.RenderStepped:Connect(onRender)
	task.spawn(function()
		local world = Workspace:WaitForChild("World")
		local materials = world:WaitForChild(FOLDER_NAME)
		if not running then
			return
		end
		for _, child in ipairs(materials:GetChildren()) do
			track(child)
		end
		table.insert(folderConns, materials.ChildAdded:Connect(track))
		table.insert(folderConns, materials.ChildRemoved:Connect(untrack))
	end)
end

-- The nearest available node within maxDistance of the player, with its distance.
function NodeRenderer.Nearest(maxDistance: number): (Part?, number)
	local at = rootPosition()
	if not at then
		return nil, math.huge
	end
	local best: Part? = nil
	local bestDistance = maxDistance
	for part, record in pairs(records) do
		if part.Parent and record.available then
			local distance = (record.base.Position - at).Magnitude
			if distance <= bestDistance then
				best = part
				bestDistance = distance
			end
		end
	end
	return best, bestDistance
end

-- The server's NodeId for a tracked node part (what CollectMaterial takes), or nil for anything else.
function NodeRenderer.NodeIdOf(part: Part): string?
	local record = records[part]
	if record then
		return record.nodeId
	end
	local nodeId = part:GetAttribute("NodeId")
	return if type(nodeId) == "string" then nodeId else nil
end

-- The material a tracked node yields, or nil for anything else.

function NodeRenderer.Stop()
	if not running then
		return
	end
	running = false
	if renderConn then
		renderConn:Disconnect()
		renderConn = nil
	end
	for _, connection in ipairs(folderConns) do
		connection:Disconnect()
	end
	folderConns = {}
	for part in pairs(records) do
		untrack(part)
	end
end

return NodeRenderer
