--!strict
-- StarterPlayerScripts.Client.World.CityBlackout: the Neon Nexus restoration blackout (R13; data/CityAlive Blackout and BlackoutLook, shared/CityAliveMath).
-- On arrival most of the city's own neon (Neon parts under Workspace.World Scatter and Landmarks, and their lights) is dim; each World 3 module
-- this player has finished restores a share, and "Light Up Neon Nexus" restores everything left in one wave outward from the camp. Which parts
-- come back is a stable function of their position (CityAliveMath.Rank), so it is the same every session. Each part's original Colour and
-- Material are stored and restored exactly; once the city is fully lit the ambient correction is destroyed and nothing is left running.
-- Client-only presentation: nothing is saved or sent, other worlds are not touched (Start returns unless this is World 3), and Blackout = false
-- in the data leaves the city as built. Lights are dimmed by dropping the LampDirector tag (so it stops managing them) and turning them off,
-- and restored by adding the tag back. No per-frame work except while a sweep is running.

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Place = require(Shared:WaitForChild("Place"))
local Theme = require(Shared:WaitForChild("Theme"))
local CityAliveMath = require(Shared:WaitForChild("CityAliveMath"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("CityAlive"))
local LightingData = require(Shared:WaitForChild("data"):WaitForChild("Lighting"))
local Modules = require(Shared:WaitForChild("data"):WaitForChild("Modules"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local State = require(script.Parent.Parent:WaitForChild("State"))
local Toast = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Toast"))

local CityBlackout = {}

local Look = Data.BlackoutLook
local WORLD_KEY = tostring(Data.WorldId)
local AMBIENT_NAME = "CityBlackoutLocal"

type Entry = {
	instance: Instance, -- a Part (colour and material) or a PointLight
	rank: number,
	delay: number, -- sweep delay in seconds
	emergency: boolean,
	lit: boolean, -- as currently drawn
	origColor: Color3?,
	origMaterial: Enum.Material?,
	origEnabled: boolean?,
	hadTag: boolean?,
}

local started = false
local entries: { Entry } = {}
local byInstance: { [Instance]: Entry } = {}
local share = 1 -- the restored share currently drawn (1 = the city as built)
local ready = false -- the first progress read has happened
local pending: { Entry } = {} -- entries waiting for their sweep time, ascending by delay
local pendingIndex = 1
local sweepStart = 0
local sweepConnection: RBXScriptConnection? = nil
local ambient: ColorCorrectionEffect? = nil
local lastDone: { [string]: boolean }? = nil -- the modules finished at the last progress read (nil until the first read: no cue for the initial state)
local moduleIds: { string } = {}
for _, module in ipairs(Modules.Worlds[Data.WorldId] or {}) do
	table.insert(moduleIds, module.id)
end
local dimTint = Theme.Hex(Look.DimTint)

local function positionOf(instance: Instance): Vector3?
	if instance:IsA("BasePart") then
		return instance.Position
	end
	local parent = instance.Parent
	if parent and parent:IsA("Attachment") then
		return parent.WorldPosition
	end
	if parent and parent:IsA("BasePart") then
		return parent.Position
	end
	return nil
end

-- Draws one entry lit or dim, remembering the original look the first time it dims.
local function draw(entry: Entry, lit: boolean)
	entry.lit = lit
	local instance = entry.instance
	if instance:IsA("BasePart") then
		if lit then
			if entry.origColor then
				instance.Color = entry.origColor
				instance.Material = entry.origMaterial :: Enum.Material
			end
		else
			instance.Color = (entry.origColor :: Color3):Lerp(dimTint, Look.DimBlend)
			instance.Material = Enum.Material.SmoothPlastic
		end
	elseif instance:IsA("PointLight") then
		local tag = LightingData.Lamps.Tag
		if lit then
			if entry.hadTag then
				CollectionService:AddTag(instance, tag) -- LampDirector takes it back and fades it in when it is near
			elseif entry.origEnabled ~= nil then
				instance.Enabled = entry.origEnabled
			end
		else
			if entry.hadTag then
				CollectionService:RemoveTag(instance, tag)
			end
			instance.Enabled = false
		end
	end
end

local function register(instance: Instance)
	if byInstance[instance] then
		return
	end
	local entry: Entry
	local position = positionOf(instance)
	if position == nil then
		return
	end
	if instance:IsA("BasePart") then
		if instance.Material ~= Enum.Material.Neon then
			return
		end
		entry = { instance = instance, rank = 0, delay = 0, emergency = false, lit = true, origColor = instance.Color, origMaterial = instance.Material }
	elseif instance:IsA("PointLight") then
		entry = { instance = instance, rank = 0, delay = 0, emergency = false, lit = true, origEnabled = instance.Enabled, hadTag = CollectionService:HasTag(instance, LightingData.Lamps.Tag) }
	else
		return
	end
	entry.rank = CityAliveMath.Rank(position.X, position.Y, position.Z, Look.DistanceWeight, Look.MaxDistance)
	entry.delay = CityAliveMath.Distance01(position.X, position.Z, Look.MaxDistance)
	entry.emergency = CityAliveMath.IsEmergency(position.X, position.Y, position.Z, Look.Emergency)
		or CityAliveMath.NearRoute(position.X, position.Z, Look.Route.Lines, Look.Route.Width) -- T-R14-NEON: the walking route stays bright
	byInstance[instance] = entry
	table.insert(entries, entry)
	if ready and share < 1 then
		local lit = entry.emergency or CityAliveMath.IsLit(entry.rank, share)
		if not lit then
			draw(entry, false)
		end
	end
end

local function wantLit(entry: Entry, forShare: number): boolean
	return entry.emergency or CityAliveMath.IsLit(entry.rank, forShare)
end

-- Ambient mood -------------------------------------------------------------------------------------

local function setAmbient(amount: number, seconds: number) -- amount 1 = full blackout mood, 0 = none
	local effect = ambient
	if amount > 0 and effect == nil then
		local made = Instance.new("ColorCorrectionEffect")
		made.Name = AMBIENT_NAME
		made.Parent = Lighting
		ambient = made
		effect = made
		made.Brightness = 0
		made.Saturation = 0
		made.TintColor = Theme.Colors.White
	end
	if effect == nil then
		return
	end
	local look = Look.Ambient
	local goal = { Brightness = look.Brightness * amount, Saturation = look.Saturation * amount, TintColor = Theme.Colors.White:Lerp(Theme.Hex(look.Tint), amount) }
	local tween = TweenService:Create(effect, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), goal)
	if amount <= 0 then
		tween.Completed:Connect(function()
			if ambient == effect and effect.Parent then
				effect:Destroy()
				ambient = nil
			end
		end)
	end
	tween:Play()
end

-- Sweep -----------------------------------------------------------------------------------------------

local function stopSweep()
	if sweepConnection then
		sweepConnection:Disconnect()
		sweepConnection = nil
	end
	-- anything still waiting is applied now, so an interrupted sweep never leaves a part wrong
	for index = pendingIndex, #pending do
		local entry = pending[index]
		if entry.instance.Parent then
			draw(entry, true)
		end
	end
	table.clear(pending)
	pendingIndex = 1
end

local function startSweep(list: { Entry }, seconds: number)
	stopSweep()
	table.sort(list, function(a, b)
		return a.delay < b.delay
	end)
	pending = list
	pendingIndex = 1
	sweepStart = os.clock()
	sweepConnection = RunService.Heartbeat:Connect(function()
		local elapsed = os.clock() - sweepStart
		local budget = Look.MaxPerFrame
		while pendingIndex <= #pending and budget > 0 do
			local entry = pending[pendingIndex]
			if entry.delay * seconds > elapsed then
				break
			end
			pendingIndex += 1
			budget -= 1
			if entry.instance.Parent then
				draw(entry, true)
			end
		end
		if pendingIndex > #pending then
			stopSweep()
		end
	end)
end

-- Apply a restored share: instantly the first time, with a wave when it rises afterwards.
local function applyShare(newShare: number, instant: boolean?)
	if ready and newShare == share then
		return
	end
	local old = share
	local first = not ready
	ready = true
	share = newShare
	if first then
		for _, entry in ipairs(entries) do
			if not wantLit(entry, newShare) then
				draw(entry, false)
			end
		end
		if newShare < 1 then
			setAmbient(1 - newShare, 0.1)
		end
		return
	end
	local rising: { Entry } = {}
	for _, entry in ipairs(entries) do
		local want = wantLit(entry, newShare)
		if want and not entry.lit then
			table.insert(rising, entry)
		elseif not want and entry.lit then
			draw(entry, false) -- progress never goes back in play; this keeps a dev reset honest
		end
	end
	local seconds = if newShare >= 1 then Look.GridSweepSeconds else Look.ModuleSweepSeconds
	if instant == true then -- the Studio step switch: matched frames, no wave
		stopSweep()
		for _, entry in ipairs(rising) do
			draw(entry, true)
		end
		setAmbient(1 - newShare, 0.1)
		return
	end
	if #rising > 0 then
		startSweep(rising, seconds)
	end
	setAmbient(1 - newShare, if newShare >= 1 then Look.AmbientSeconds else seconds)
	if old >= 1 and newShare < 1 then
		setAmbient(1 - newShare, 0.1)
	end
end

-- Progress --------------------------------------------------------------------------------------------

local function forcedStep(): number?
	if not RunService:IsStudio() then
		return nil
	end
	local value = Workspace:GetAttribute(Data.DevStepAttribute)
	if type(value) == "number" and value >= 0 and value == math.floor(value) then
		return math.min(value, #moduleIds)
	end
	return nil
end

-- The finished modules and the restored share they give.
local function readProgress(): ({ [string]: boolean }, number, boolean)
	local forced = forcedStep()
	if forced ~= nil then
		local done = CityAliveMath.DoneForStep(moduleIds, forced)
		return done, CityAliveMath.RestoredShare(done, Look.Shares, Data.Score.GridModule, false), true
	end
	local done: { [string]: boolean } = {}
	local profile = State.Has() and State.Get() or nil
	if profile then
		for _, id in ipairs(moduleIds) do
			local row = profile.modules[WORLD_KEY] and profile.modules[WORLD_KEY][id]
			if row and row.completedAt ~= nil then
				done[id] = true
			end
		end
	end
	local launched = false
	for _, id in ipairs(State.LaunchedWorlds()) do
		if id == Data.WorldId then
			launched = true
		end
	end
	return done, CityAliveMath.RestoredShare(done, Look.Shares, Data.Score.GridModule, launched), false
end

-- One toast per module that just finished (never for the first read, so a rejoin or arrival stays quiet).
local function cue(done: { [string]: boolean }, forced: boolean)
	local before = lastDone
	lastDone = if forced then nil else done
	if before == nil or forced then
		return
	end
	for _, id in ipairs(CityAliveMath.NewlyDone(moduleIds, before, done)) do
		local key = Look.Cues.Keys[id]
		local text = if key then Strings[key] else nil
		if text then
			Toast.Show(text, Theme.Hex(Look.Cues.Color), nil, Look.Cues.Seconds, "CityRestore" .. id)
		end
	end
end

local function refresh()
	local done, newShare, forced = readProgress()
	cue(done, forced)
	applyShare(newShare, forced and ready)
end

-- Start -----------------------------------------------------------------------------------------------

function CityBlackout.Start()
	if started or not Data.Blackout or Place.WorldId() ~= Data.WorldId then
		return
	end
	started = true
	task.spawn(function()
		local world = Workspace:WaitForChild("World", 60)
		if not world then
			return
		end
		local function scan(root: Instance)
			for _, descendant in ipairs(root:GetDescendants()) do
				register(descendant)
			end
		end
		for _, name in ipairs({ "Scatter", "Landmarks" }) do
			local folder = world:FindFirstChild(name)
			if folder then
				scan(folder)
			end
		end
		-- streamed-in props: only those under Scatter and Landmarks count (the ground and water are left as built)
		world.DescendantAdded:Connect(function(descendant: Instance)
			local top: Instance? = descendant
			while top and top.Parent ~= world do
				top = top.Parent
			end
			if top and (top.Name == "Scatter" or top.Name == "Landmarks") then
				register(descendant)
			end
		end)
		world.DescendantRemoving:Connect(function(descendant: Instance)
			local entry = byInstance[descendant]
			if entry then
				byInstance[descendant] = nil
				local index = table.find(entries, entry)
				if index then
					entries[index] = entries[#entries]
					entries[#entries] = nil
				end
			end
		end)
		while not State.Has() do
			task.wait(0.5)
		end
		State.OnChanged("modules", refresh)
		State.OnChanged("outposts", refresh)
		if RunService:IsStudio() then
			Workspace:GetAttributeChangedSignal(Data.DevStepAttribute):Connect(refresh)
		end
		refresh()
	end)
end

return CityBlackout
