--!strict
-- ServerScriptService.Server.Services.WorldRules: the generic world rule (data/WorldRules, keyed by Worlds[id].rule), the pattern
-- Heaters set for World 2. World 3's PowerSurge: the world is busy at night and, while the Power Surge runs, the Server Farm core
-- room (data/Traversal3 SpecialAreas "ServerFarmCore") boosts luck and wild density. A world whose rule has no row (World 1, 2, home)
-- answers 1 and 1 everywhere, so the Spawner may always ask. The server owns it all: the client only reads the Active attribute of the
-- marker disc to light it. It touches no alien and holds no species id, so a world with no roster yet just sees multipliers nobody uses.
--
-- HOOKS the Spawner (not owned by this lane) must call:
--   createSpawn, after `luck *= spot.luck`:   luck *= WorldRules.LuckAt(flat)
--   the top-up loop, where it tests density:  Config.SpawnDensityTarget * WorldRules.DensityAt(entry.position)  (round down, min 1)
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.data.Config)
local Worlds = require(Shared.data.Worlds)
local RuleData = require(Shared.data.WorldRules)
local TraversalData = require(Shared.data.Traversal)
local Place = require(Shared.Place)
local WorldContainer = require(Shared.WorldContainer)
local WorldRuleMath = require(Shared.WorldRuleMath)
local Props = require(Shared.Props)
local WorldClock = require(script.Parent.WorldClock)
local Meadow = require(script.Parent.Meadow)

local WorldRules = {}

local POLL_SECONDS = 0.5
local MARKER_COLOR = "3FE6F5"
local MARKER_SURGE_COLOR = "FF2BD6"
local MARKER_HEIGHT = 0.3

local rule: RuleData.RuleDef? = RuleData.Rules[Worlds[Place.WorldId()].rule]
local layout = TraversalData.ForWorld(Place.WorldId())
local markers: { { part: Part, area: { id: string, x: number, z: number, r: number, y: number } } } = {}

local function areas(): { WorldRuleMath.AreaRow }
	return if layout then (layout.SpecialAreas :: any) else {}
end

-- True while the rule's condition holds (the Power Surge is running).
function WorldRules.Active(): boolean
	return rule ~= nil and WorldClock.HasCondition(rule.condition)
end

local function multipliers(position: Vector3): (number, number)
	local r = rule
	if not r then
		return 1, 1
	end
	local inArea = WorldRuleMath.AreaAt(areas(), position.X, position.Z, r.areaId) ~= nil
	return WorldRuleMath.Multipliers(r, WorldRules.Active(), WorldClock.IsNight(), inArea)
end

-- Luck multiplier at a flat point (1 outside the rule's reach).
function WorldRules.LuckAt(position: Vector3): number
	local luck = multipliers(position)
	return luck
end

-- Wild-density multiplier at a flat point (1 outside the rule's reach).
function WorldRules.DensityAt(position: Vector3): number
	local _, density = multipliers(position)
	return density
end

-- The special area a point is in (any area of the world), by id, for other services (Traversal's hidden-spot log, the HUD).
function WorldRules.AreaIdAt(position: Vector3): string?
	local area = WorldRuleMath.AreaAt(areas(), position.X, position.Z, nil)
	return if area then area.id else nil
end

local function buildMarkers()
	if not rule or not layout then
		return
	end
	local parent: Instance = Workspace:FindFirstChild("World") or Workspace
	local folder = WorldContainer.Get(parent, "SpecialAreas")
	for _, area in ipairs(layout.SpecialAreas) do
		local part = Instance.new("Part")
		part.Name = area.id
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(MARKER_HEIGHT, area.r * 2, area.r * 2)
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
		part.Color = Props.Colour(MARKER_COLOR)
		part.Transparency = 0.7
		local top = Meadow.GetFloorTop() + area.y
		part.CFrame = CFrame.new(area.x, top + MARKER_HEIGHT / 2 + 0.05, area.z) * CFrame.Angles(0, 0, math.rad(90))
		part:SetAttribute("AreaId", area.id)
		part:SetAttribute("Active", false)
		part.Parent = folder
		table.insert(markers, { part = part, area = area })
	end
end

function WorldRules.Init()
	buildMarkers()
end

function WorldRules.Start()
	if not rule then
		return
	end
	task.spawn(function()
		local last: boolean? = nil
		while true do
			local on = WorldRules.Active()
			if on ~= last then
				last = on
				for _, m in ipairs(markers) do
					m.part:SetAttribute("Active", on)
					m.part.Color = Props.Colour(if on then MARKER_SURGE_COLOR else MARKER_COLOR)
					m.part.Transparency = if on then 0.25 else 0.7
				end
			end
			task.wait(POLL_SECONDS)
		end
	end)
	print(("[%s] WorldRules: rule %s, %d special area(s)"):format(Config.WorkingTitle, rule.condition, #areas()))
end

return WorldRules
