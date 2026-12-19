--!strict
-- ServerScriptService.Server.Services.HoverTrain: owns the hover train's schedule (decision B69). Active only in a world whose generated
-- data has a Ring (Neon Nexus); everywhere else Init does nothing. The train's position is a pure function of server time
-- (Shared/HoverTrainMath over data/HoverTrain and the generated ring), so the server publishes only WHEN the schedule started and the
-- loop length, as attributes on one Persistent anchor, Workspace.World.HoverTrain (StartTime from Workspace:GetServerTimeNow(),
-- LoopLength, Period). Every client computes the same position from them: no per-frame remote and no moving parts on the server.
--
-- HOW A RIDER IS CARRIED. Each client builds the cars locally (World/HoverTrainRenderer) and steps them on PreSimulation from that
-- function, with the deck an anchored, collidable part. A character standing on a moving anchored part is carried by the engine's
-- floor tracking, and because the deck is stepped on the client that simulates the character, the ride is smooth. The alternative, a
-- deck the server moves, reaches clients in network snapshots (about 20 a second), so a rider stands on a stuttering floor and slides;
-- an AssemblyLinearVelocity on an anchored deck is conveyor-belt pushing, which pushes whatever touches it rather than carrying it
-- and would double-move a stepped deck. Nothing here touches Scrap, catches, spawns or saves: the train is free and cosmetic. The
-- MoveGuard: a rider is carried at SpeedStudsPerSecond by a deck the client moves, so the server sees the rider's root travel at that
-- speed; MoveGuard adds data/HoverTrain.SpeedStudsPerSecond to the fastest walk, so riding is never read as a jump (a faster train
-- must keep that data row true). The
-- server keeps the route only to answer GetState (other services, a future quest step "ride to the Spire") from the same function.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.data.Config)
local HoverTrainData = require(Shared.data.HoverTrain)
local HoverTrainMath = require(Shared.HoverTrainMath)
local Place = require(Shared.Place)
local WorldContainer = require(Shared.WorldContainer)
local WorldGrid = require(Shared.WorldGrid)

local HoverTrain = {}

local ANCHOR_NAME = "HoverTrain" -- Workspace.World.HoverTrain, read by the client renderer

local route: HoverTrainMath.Route? = nil
local startTime = 0

-- Whether this world has a hover ring and the train is running.
function HoverTrain.Active(): boolean
	return route ~= nil
end

-- Where the train is now, or nil in a world without a ring.
function HoverTrain.GetState(): HoverTrainMath.State?
	local current = route
	if current == nil then
		return nil
	end
	return HoverTrainMath.At(current, Workspace:GetServerTimeNow() - startTime)
end

function HoverTrain.Init()
	local grid = WorldGrid.For(Place.WorldId())
	local ring = if grid then grid.gen.Ring else nil
	if ring == nil then
		return
	end
	local built = HoverTrainMath.Build(ring.Points, ring.Stops, HoverTrainData.SpeedStudsPerSecond, HoverTrainData.DwellSeconds, HoverTrainData.CornerBlendStuds)
	if #built.stopDistance == 0 or built.length <= 0 then
		warn(("[%s] HoverTrain: the ring has no length or no stops; no train runs"):format(Config.WorkingTitle))
		return
	end
	route = built
	startTime = Workspace:GetServerTimeNow()
	local world: Instance = Workspace:FindFirstChild("World") or Workspace
	local anchor = WorldContainer.Get(world, ANCHOR_NAME) -- a Persistent Model: the schedule reaches every client at once
	anchor:SetAttribute("StartTime", startTime)
	anchor:SetAttribute("LoopLength", built.length)
	anchor:SetAttribute("Period", built.period)
	print(("[%s] HoverTrain: %d stops, a %d stud loop, a lap every %.1f s"):format(Config.WorkingTitle, #built.stopDistance, built.length, built.period))
end

return HoverTrain
