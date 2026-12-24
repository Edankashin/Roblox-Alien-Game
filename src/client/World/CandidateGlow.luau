--!strict
-- StarterPlayerScripts.Client.World.CandidateGlow: DEVELOPMENT ONLY (T-R14-ANIM-GLOW). The Round 13 candidate Otis lost its glow on import, so this
-- adds it back on the client: one thin Neon screen part in front of the chest screen and a warm PointLight on the lamp (data/CandidateModels Glow).
-- Models.Clone calls Attach on every clone; nothing happens unless CandidateModels.Enabled, Studio, and the model carries the "CandidateModel"
-- attribute (set by Services/Models) and its species has a Glow row. The rig animator moves parts by CFrame (they are anchored), so one shared
-- render step, bound last, places each accent from the Body part's CFrame and the offset that was measured at attach time. Accents never collide,
-- query, touch or cast shadows, hide while the model is a "Shadowed" silhouette, and only move within MaxUpdateDistance of the camera. Lights show
-- only on models in the Workspace (not in a ViewportFrame), within LightDistance, and only the nearest MaxLights. Rollback: Enabled = false.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Candidates = require(Shared:WaitForChild("data"):WaitForChild("CandidateModels"))
local GlowMath = require(Shared:WaitForChild("CandidateGlowMath"))

local CandidateGlow = {}

local Glow = Candidates.Glow
local STEP = "CandidateGlow"

type Entry = {
	model: Model,
	body: BasePart,
	screen: BasePart,
	light: PointLight?,
	lightHost: BasePart?, -- the part the light sits on
	lightFollows: boolean, -- true when the host is an invisible part of ours that must be placed (the two-part variant)
	screenFromBody: CFrame,
	lampFromBody: CFrame,
	transparency: number,
}

local entries: { Entry } = {}
local bound = false

local function accentPart(name: string, size: Vector3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Massless = true
	part.Size = size
	return part
end

local function vec(t: any): Vector3
	return Vector3.new(t[1], t[2], t[3])
end

local function step()
	local camera = Workspace.CurrentCamera
	local cameraPos = if camera then camera.CFrame.Position else nil
	local candidates: { Entry } = {}
	local distances: { number } = {}
	local index = 1
	while index <= #entries do
		local entry = entries[index]
		if entry.model.Parent == nil or entry.body.Parent == nil then
			entries[index] = entries[#entries]
			entries[#entries] = nil
			continue
		end
		index += 1
		local inWorld = entry.model:IsDescendantOf(Workspace)
		local shadowed = entry.model:GetAttribute("Shadowed") == true
		local dist = if inWorld and cameraPos then (entry.body.Position - cameraPos).Magnitude else 0
		local light = entry.light
		if shadowed then
			entry.screen.Transparency = 1
			if light then
				light.Enabled = false
			end
		elseif dist <= Glow.MaxUpdateDistance then
			local bodyCf = entry.body.CFrame
			entry.screen.Transparency = entry.transparency
			entry.screen.CFrame = bodyCf * entry.screenFromBody
			local host = entry.lightHost
			if host and entry.lightFollows then
				host.CFrame = bodyCf * entry.lampFromBody
			end
			if light and inWorld then
				table.insert(candidates, entry)
				table.insert(distances, dist)
			elseif light then
				light.Enabled = false
			end
		elseif light then
			light.Enabled = false
		end
	end
	if #candidates > 0 then
		local picked = GlowMath.PickLights(distances, Glow.MaxLights, Glow.LightDistance)
		for i, entry in ipairs(candidates) do
			(entry.light :: PointLight).Enabled = picked[i]
		end
	end
	if #entries == 0 and bound then
		RunService:UnbindFromRenderStep(STEP)
		bound = false
	end
end

-- Called by World/Models.Clone with a fresh clone (not yet placed). Safe to call on any model.
function CandidateGlow.Attach(model: Model)
	if not Candidates.Enabled or not RunService:IsStudio() then
		return
	end
	local variant = model:GetAttribute("CandidateModel")
	local row = Glow.Species[model.Name]
	if type(variant) ~= "string" or row == nil then
		return
	end
	local body = model:FindFirstChild("Body", true)
	if not body or not body:IsA("BasePart") then
		return
	end
	local factor = GlowMath.Factor(model:GetExtentsSize().Y, Glow.RefHeight)
	local pivotFromBody = body.CFrame:ToObjectSpace(model:GetPivot())
	local screen = accentPart("CandidateGlowScreen", vec(row.ScreenSize) * factor)
	screen.Material = Enum.Material.Neon
	screen.Color = Theme.Hex(row.ScreenColor)
	screen.Parent = model
	local entry: Entry = {
		model = model,
		body = body,
		screen = screen,
		light = nil,
		lightHost = nil,
		lightFollows = false,
		screenFromBody = pivotFromBody * CFrame.new(vec(row.ScreenOffset) * factor),
		lampFromBody = pivotFromBody * CFrame.new(vec(row.LampOffset) * factor),
		transparency = row.ScreenTransparency,
	}
	local host: BasePart? = nil
	local lampName: string = row.LampPart
	local lamp = if variant == "art" then model:FindFirstChild(lampName, true) else nil
	if lamp and lamp:IsA("BasePart") then
		host = lamp
		if row.LampNeon == true then
			lamp.Material = Enum.Material.Neon
			lamp.Color = Theme.Hex(row.LampColor)
		end
	else
		local anchor = accentPart("CandidateGlowLamp", Vector3.new(0.05, 0.05, 0.05))
		anchor.Transparency = 1
		anchor.Parent = model
		host = anchor
		entry.lightFollows = true
	end
	local light = Instance.new("PointLight")
	light.Name = "CandidateGlowLight"
	light.Color = Theme.Hex(row.LampColor)
	light.Brightness = row.LampBrightness
	light.Range = row.LampRange * factor
	light.Shadows = false
	light.Enabled = false
	light.Parent = host
	entry.light = light
	entry.lightHost = host
	table.insert(entries, entry)
	screen.CFrame = body.CFrame * entry.screenFromBody
	if not bound then
		bound = true
		RunService:BindToRenderStep(STEP, Enum.RenderPriority.Last.Value, step)
	end
end

return CandidateGlow
