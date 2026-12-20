--!strict
-- StarterPlayerScripts.Client.World.TraversalFx: applies the server's VentLaunch (a vent or the Jet Boost) to this player's own
-- character. Physics of a character belong to its client, so the impulse is applied here, but the server chose and sent the velocity
-- after judging the pad or the gear; this module decides nothing. Start() is called once from init.client.
-- It also asks for the Jet Boost: a jump press while airborne (a double jump) calls UseJetBoost; the server judges the gear, the
-- cooldown and the move, and answers with a VentLaunch. A cooldown refusal says so in a toast (no silent press).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Theme = require(Shared:WaitForChild("Theme"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("Traversal"))
local State = require(script.Parent.Parent:WaitForChild("State"))
local Toast = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Toast"))

local TraversalFx = {}

local MAX_SPEED = 160 -- a velocity above this is ignored: the server never sends one

-- The double-jump trigger. One ask per time in the air (holding jump repeats JumpRequest), none while one is waiting.
local function startJetTrigger()
	local airborneSince: number? = nil
	local askedThisAir = false
	local waiting = false
	local lastToast = -math.huge

	local function watch(character: Model)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if not humanoid or not humanoid:IsA("Humanoid") then
			return
		end
		airborneSince, askedThisAir = nil, false
		humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
			if humanoid.FloorMaterial == Enum.Material.Air then
				airborneSince = os.clock()
			else
				airborneSince, askedThisAir = nil, false
			end
		end)
	end
	local player = Players.LocalPlayer
	if player.Character then
		task.spawn(watch, player.Character)
	end
	player.CharacterAdded:Connect(watch)

	UserInputService.JumpRequest:Connect(function()
		if waiting or askedThisAir or not State.Has() then
			return
		end
		local gear = State.Get().gear
		if not gear or gear.jetBoost ~= true then
			return
		end
		local since = airborneSince
		if since == nil or os.clock() - since < Data.JetBoost.AirborneSeconds then
			return
		end
		askedThisAir, waiting = true, true
		task.spawn(function()
			local ok, used, reason = pcall(function()
				return Net.func("UseJetBoost"):InvokeServer()
			end)
			waiting = false
			if ok and not used and reason == "Cooldown" and os.clock() - lastToast >= Data.JetBoost.ToastSeconds then
				lastToast = os.clock()
				Toast.Show(Strings.TOAST_JET_RECHARGING, Theme.Colors.Select)
			end
		end)
	end)
end

function TraversalFx.Start()
	startJetTrigger()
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
