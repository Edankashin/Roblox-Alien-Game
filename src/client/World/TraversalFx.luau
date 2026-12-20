--!strict
-- StarterPlayerScripts.Client.World.TraversalFx: applies the server's VentLaunch (a vent or the Jet Boost) to this player's own
-- character. Physics of a character belong to its client, so the impulse is applied here, but the server chose and sent the velocity
-- after judging the pad or the gear; this module decides nothing. Start() is called once from init.client.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))

local TraversalFx = {}

local MAX_SPEED = 160 -- a velocity above this is ignored: the server never sends one

function TraversalFx.Start()
	Net.event("VentLaunch").OnClientEvent:Connect(function(vx: number, vy: number, vz: number)
		if type(vx) ~= "number" or type(vy) ~= "number" or type(vz) ~= "number" then
			return
		end
		local velocity = Vector3.new(vx, vy, vz)
		if velocity.Magnitude > MAX_SPEED then
			return
		end
		local character = Players.LocalPlayer.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		if root and root:IsA("BasePart") then
			if humanoid then
				humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
			end
			root.AssemblyLinearVelocity = velocity
			-- The character controller's air control pulls the sideways speed to the stick's direction (zero with no input), so a
			-- launch only went straight up (Studio, 2026-12-19). Hold the sent sideways speed for the arc's flight time; gravity
			-- keeps the vertical. It stops early on landing; a player's own input is overridden only for that short arc.
			local flight = math.max(0.2, 2 * math.max(vy, 0) / workspace.Gravity)
			local started = os.clock()
			local connection: RBXScriptConnection? = nil
			connection = RunService.Heartbeat:Connect(function()
				local elapsed = os.clock() - started
				local landed = humanoid ~= nil and elapsed > 0.15 and humanoid.FloorMaterial ~= Enum.Material.Air
				if elapsed > flight or landed or root.Parent == nil then
					if connection then
						connection:Disconnect()
					end
					return
				end
				local current = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = Vector3.new(vx, current.Y, vz)
			end)
		end
	end)
end

return TraversalFx
