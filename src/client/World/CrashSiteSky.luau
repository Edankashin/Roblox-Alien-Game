--!strict
-- StarterPlayerScripts.Client.World.CrashSiteSky: the huge pale ringed planet in Verdant's first view (Round 18, Flags.Round18, World 1).
-- A distant flattened ball with a tilted thin ring, built on the client (no streaming, no collision, no shadow), placed about 900
-- studs out toward -Z/+X at about 35 degrees elevation from the camp. Every number is data/CrashSite Sky.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Props = require(Shared:WaitForChild("Props"))
local Flags = require(Shared.data.Flags)
local Place = require(Shared.Place)
local Data = require(Shared.data.CrashSite)

local CrashSiteSky = {}

local started = false

local function sky(parent: Instance, name: string, shape: Enum.PartType, size: Vector3, cframe: CFrame, color: string): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	part.Size = size
	part.CFrame = cframe
	part.Color = Props.Colour(color)
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = parent
	return part
end

function CrashSiteSky.Start()
	if started or not Flags.Round18 or Place.WorldId() ~= Data.WorldId then
		return
	end
	started = true
	local s = Data.Sky
	local azimuth, elevation = math.rad(s.AzimuthDegrees), math.rad(s.ElevationDegrees)
	local dir = Vector3.new(math.sin(azimuth) * math.cos(elevation), math.sin(elevation), -math.cos(azimuth) * math.cos(elevation))
	local centre = dir * s.Distance
	local folder = Instance.new("Folder")
	folder.Name = "CrashSiteSky"
	folder.Parent = Workspace
	-- the ball (a squashed shade ball inside the body gives it a lit side)
	sky(folder, "Planet", Enum.PartType.Ball, Vector3.one * (s.Radius * 2), CFrame.new(centre), s.BodyColor)
	sky(folder, "PlanetShade", Enum.PartType.Ball, Vector3.one * (s.Radius * 1.96), CFrame.new(centre + Vector3.new(s.Radius * 0.08, -s.Radius * 0.08, s.Radius * 0.06)), s.ShadeColor).Transparency = 0.55
	-- the thin ring: a flat cylinder tilted and rolled
	local tilt = CFrame.Angles(math.rad(s.RingTiltDegrees), 0, math.rad(s.RingRollDegrees))
	sky(folder, "PlanetRing", Enum.PartType.Cylinder, Vector3.new(s.RingThickness, s.RingRadius * 2, s.RingRadius * 2), CFrame.new(centre) * tilt * CFrame.Angles(0, 0, math.pi / 2), s.RingColor).Transparency = 0.25
end

return CrashSiteSky
