--!strict
-- StarterPlayerScripts.Client.World.ExpeditionStations (Round 18, Flags.Round18): builds the World 1 stations' expedition looks of
-- data/ExpeditionStations from anchored Parts (a supply table, a repair bench, a generator) and animates their equipment the moment a crew
-- alien works there: a crate lid opens, a lamp lights, a belt moves, a coil glows. The state it shows is only ever "a crew alien is seated
-- here", which CampRenderer reads from the server's profile. CampRenderer owns the station block, the nameplate and the collision.
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Props = require(Shared:WaitForChild("Props"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("ExpeditionStations"))
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))

local ExpeditionStations = {}

local SWITCH_SECONDS = 0.45

type PieceEntry = {
	piece: Data.ExpeditionPiece,
	part: Part,
	rest: CFrame,
	restColor: Color3,
	restMaterial: Enum.Material,
	restTransparency: number,
	light: PointLight?,
	tweens: { Tween },
}

export type Rig = {
	job: string,
	pieces: { PieceEntry },
	active: boolean,
	feet: Vector3,
	top: Vector3, -- a world point above the equipment: where a scrap bit leaves from
	plateLift: number,
}

local MATERIALS: { [string]: Enum.Material } = {
	SmoothPlastic = Enum.Material.SmoothPlastic,
	Neon = Enum.Material.Neon,
	Metal = Enum.Material.Metal,
	WoodPlanks = Enum.Material.WoodPlanks,
}

-- The look of `job` in World `world`, or nil (the caller then keeps the usual station look).
function ExpeditionStations.Has(world: number, job: string): boolean
	local worldLooks = Data[world]
	return worldLooks ~= nil and worldLooks[job] ~= nil
end

function ExpeditionStations.PlateLift(world: number, job: string): number
	local worldLooks = Data[world]
	local look = if worldLooks then worldLooks[job] else nil
	return if look then look.PlateLift else 0
end

-- Builds the look with its ground centre at `feet`, parts parented to `parent` (the invisible station block).
function ExpeditionStations.Build(parent: Instance, world: number, job: string, feet: Vector3): Rig?
	local worldLooks = Data[world]
	local look = if worldLooks then worldLooks[job] else nil
	if look == nil then
		return nil
	end
	local rig: Rig = { job = job, pieces = {}, active = false, feet = feet, top = feet + Vector3.new(0, look.TopLift, 0), plateLift = look.PlateLift }
	for _, piece in ipairs(look.pieces) do
		local part = Instance.new("Part")
		part.Shape = if piece.shape == "Cylinder" then Enum.PartType.Cylinder elseif piece.shape == "Ball" then Enum.PartType.Ball else Enum.PartType.Block
		part.Name = "Exp" .. piece.name
		part.Size = Vector3.new(piece.size[1], piece.size[2], piece.size[3])
		local rot = piece.rot or { 0, 0, 0 }
		local frame = CFrame.new(feet + Vector3.new(piece.at[1], piece.at[2], piece.at[3])) * CFrame.fromOrientation(math.rad(rot[1]), math.rad(rot[2]), math.rad(rot[3]))
		if piece.shape == "Cylinder" and piece.axis == "Y" then
			frame = frame * CFrame.Angles(0, 0, math.rad(90))
		end
		part.CFrame = frame
		part.Color = Props.Colour(piece.color)
		part.Material = MATERIALS[piece.material] or Enum.Material.SmoothPlastic
		part.Transparency = piece.transparency or 0
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Parent = parent
		local light: PointLight? = nil
		if piece.light then
			local made = Instance.new("PointLight")
			made.Color = Props.Colour(piece.light.color)
			made.Range = piece.light.range
			made.Brightness = piece.light.brightness
			made.Shadows = false
			made.Enabled = false
			made.Parent = part
			light = made
		end
		table.insert(rig.pieces, { piece = piece, part = part, rest = frame, restColor = part.Color, restMaterial = part.Material, restTransparency = part.Transparency, light = light, tweens = {} })
	end
	return rig
end

local function stopTweens(entry: PieceEntry)
	for _, tween in ipairs(entry.tweens) do
		tween:Cancel()
	end
	entry.tweens = {}
end

local function play(entry: PieceEntry, tween: Tween)
	table.insert(entry.tweens, tween)
	tween:Play()
end

-- Equipment on (a crew alien works here) or off. `animate` eases it; the first draw of a camp that already has a worker is not animated.
function ExpeditionStations.SetActive(rig: Rig, on: boolean, animate: boolean)
	if rig.active == on then
		return
	end
	rig.active = on
	local smooth = animate and not Prefs.ReducedMotion()
	local info = TweenInfo.new(SWITCH_SECONDS, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	for _, entry in ipairs(rig.pieces) do
		local piece, part = entry.piece, entry.part
		stopTweens(entry)
		local goal = entry.rest
		local change = piece.on
		if on and change then
			if change.shift then
				goal = goal * CFrame.new(change.shift[1], change.shift[2], change.shift[3]) -- local axes of the part
			end
			if change.rot then
				local hinge = change.hinge or { 0, 0, 0 }
				local pivot = CFrame.new(hinge[1], hinge[2], hinge[3])
				goal = entry.rest * pivot * CFrame.fromOrientation(math.rad(change.rot[1]), math.rad(change.rot[2]), math.rad(change.rot[3])) * pivot:Inverse()
			end
		end
		local targetColor = if on and change and change.color then Props.Colour(change.color) else entry.restColor
		local targetTransparency = if on and change and change.transparency then change.transparency else entry.restTransparency
		local targetMaterial = if on and change and change.material then (MATERIALS[change.material] or entry.restMaterial) else entry.restMaterial
		part.Material = targetMaterial
		local sliding = on and piece.loop ~= nil and piece.loop.kind == "slide" and not Prefs.ReducedMotion()
		if smooth and not sliding then
			play(entry, TweenService:Create(part, info, { CFrame = goal, Color = targetColor, Transparency = targetTransparency }))
		else
			part.CFrame = goal
			part.Color = targetColor
			part.Transparency = targetTransparency
		end
		if entry.light then
			entry.light.Enabled = on
		end
		local loop = piece.loop
		if on and loop and not Prefs.ReducedMotion() then
			if loop.kind == "slide" and loop.delta then
				local delta = loop.delta
				part.CFrame = goal
				play(entry, TweenService:Create(part, TweenInfo.new(loop.seconds, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1, false), { CFrame = goal * CFrame.new(delta[1], delta[2], delta[3]) }))
			elseif loop.kind == "blink" and loop.transparency then
				task.delay(if smooth then SWITCH_SECONDS else 0, function()
					if rig.active and part.Parent then
						play(entry, TweenService:Create(part, TweenInfo.new(loop.seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = loop.transparency }))
					end
				end)
			end
		end
	end
end

function ExpeditionStations.Destroy(rig: Rig)
	for _, entry in ipairs(rig.pieces) do
		stopTweens(entry)
	end
	rig.pieces = {}
end

return ExpeditionStations
