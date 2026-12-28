--!strict
-- StarterPlayerScripts.Client.World.HullView: keeps the follow camera out of the crashed ship (Round 19C). Runs right after Roblox's camera each frame and
-- only moves it when the ship's hull box (the invisible "Collider" piece World/WreckShip builds) is between it and the player: to the near side, on the same line, looking
-- the same way. Never touches a scripted camera (the opening, a catch reveal, the launch). The maths is Shared/HullViewMath.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Data = require(Shared:WaitForChild("data"):WaitForChild("HullView"))
local HullViewMath = require(Shared:WaitForChild("HullViewMath"))

local HullView = {}
local STEP = "HullView"
local started = false
local hull: BasePart? = nil
local nextFind = 0

local function findHull(): BasePart?
	local current = hull
	if current ~= nil and current:IsDescendantOf(Workspace) then
		return current
	end
	hull = nil
	local now = os.clock()
	if now < nextFind then
		return nil
	end
	nextFind = now + Data.FindSeconds
	local camp = Workspace:FindFirstChild("ClientCamp")
	local base = if camp then camp:FindFirstChild("ShipBase") else nil
	local ship = if base then base:FindFirstChild("WreckShip") else nil
	local box = if ship then ship:FindFirstChild("Collider", true) else nil
	if box and box:IsA("BasePart") then
		hull = box
	end
	return hull
end

local function step()
	local camera = Workspace.CurrentCamera
	if camera == nil or camera.CameraType ~= Enum.CameraType.Custom then
		return
	end
	local box = findHull()
	local character = Players.LocalPlayer.Character
	local head = if character then character:FindFirstChild("Head") else nil
	if box == nil or head == nil or not head:IsA("BasePart") then
		return
	end
	local from = head.Position
	local at = camera.CFrame.Position
	local share = HullViewMath.Share(box.CFrame:PointToObjectSpace(from) :: any, box.CFrame:PointToObjectSpace(at) :: any, (box.Size / 2 + Vector3.one * Data.Pad) :: any)
	if share >= 1 then
		return
	end
	local span = (at - from).Magnitude
	share = math.min(1, math.max(share, Data.MinDistance / math.max(span, 0.001)))
	camera.CFrame = camera.CFrame.Rotation + from:Lerp(at, share)
end

function HullView.Start()
	if started then
		return
	end
	started = true
	RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 1, step)
end

return HullView
