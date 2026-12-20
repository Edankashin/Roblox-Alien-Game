--!strict
-- ServerScriptService.Server.Services.Tinker: World 3's Gadget Nook (the Tinker job's fourth station) and Dot's introduction (R8 lane A; every
-- number in Shared/data/Tinker, every rule in Shared/TinkerMath).
--
-- 1. The station. Economy already runs a station for every job in data/Jobs.Order (Scrap, assembly speed, growth, seating). A profile saved
--    before World 3 has no Tinker row in profile.stations, and this service adds it, once the ship has reached World 3 (Economy.unlockWorld),
--    copying the slots of the Gather station so a grown camp meets a Gadget Nook of the same size. No schema bump: the row is created in place and
--    Economy's seating, income and the AliensDelta diff all see it from then on. Caught Tinker-capable aliens seat themselves at it through
--    Economy's own seatNewcomer; nothing here seats anyone.
-- 2. The work cycle. In the World 3 place, every PollSeconds the server reads the Gadget Nook's summed work speed (Economy.stationSpeed: only
--    aliens really seated there, at their real speed) and banks it through TinkerMath.Advance. A finished cycle fires TinkerRepair to the owner
--    with the first worker's species and slot; the client plays the repair and lights the Signs row. The cycle pays nothing and changes nothing
--    on the profile: it is the proof the Tinker is really working, decided here, drawn on the client (World/TinkerRenderer).
-- 3. Dot's introduction. A player in the World 3 place who has not caught Dot and stands within Intro.TriggerRadius of the traffic light gets
--    TinkerIntroHop (the client draws Dot hopping down) and, Intro.HopSeconds later, a wild Dot reserved for them at Intro.CatchSpot (no
--    lifetime, wide trainee zones, only they can catch it). Caught, the codex holds it and the intro ends; gone uncaught, it may come again after
--    Intro.RetrySeconds when they are near. Nothing about it blocks anything else: the ship never needs the introduction, only a Tinker worker
--    would, and Dot also wanders the Rooftops as an ordinary Common.
-- Requires run one way: this module requires PlayerData, Spawner and AlienSync; Dev requires it; nothing else does.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.types.Types)
local Config = require(Shared.data.Config)
local Data = require(Shared.data.Tinker)
local Jobs = require(Shared.data.Jobs)
local Net = require(Shared.Net)
local Place = require(Shared.Place)
local SharedEconomy = require(Shared.Economy)
local TinkerMath = require(Shared.TinkerMath)
local PlayerData = require(script.Parent.PlayerData)
local Spawner = require(script.Parent.Spawner)
local AlienSync = require(script.Parent.AlienSync)

local Tinker = {}

type PlayerState = {
	progress: number, -- seconds of speed-1 work banked toward the next cycle
	spawnId: string?, -- this player's reserved Dot, out in the world
	hopping: boolean, -- the hop is in the air: the wild Dot has not appeared yet
	leftAt: number?, -- os.clock() when a reserved Dot left uncaught
	announced: boolean, -- the first repair of this session has fired (the client toasts that one)
}

local states: { [number]: PlayerState } = {}
local running = false

local function stateOf(userId: number): PlayerState
	local state = states[userId]
	if not state then
		state = { progress = 0, spawnId = nil, hopping = false, leftAt = nil, announced = false }
		states[userId] = state
	end
	return state
end

local function rootPosition(player: Player): Vector3?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root.Position else nil
end

-- The station -------------------------------------------------------------------

-- Gives a profile that has reached World 3 its Gadget Nook. Idempotent; true when it added the row.
local function ensureStation(player: Player, profile: Types.Profile): boolean
	local job = Data.Job
	local jobDef = Jobs.Jobs[job]
	if profile.stations[job] ~= nil or not jobDef or SharedEconomy.unlockWorld(profile) < jobDef.unlockWorld then
		return false
	end
	local added = false
	PlayerData.Update(player, function(p)
		if p.stations[job] ~= nil then
			return
		end
		local from = p.stations[Data.StationCopiesFrom]
		p.stations[job] = { slots = if from then from.slots else Config.StationStartSlots, assigned = {}, bonus = if from then from.bonus else nil }
		added = true
	end)
	if added then
		local fresh = PlayerData.Get(player)
		if fresh then
			AlienSync.Flush(player, fresh)
		end
	end
	return added
end

-- The cycle -----------------------------------------------------------------------

-- Fires one finished repair to the owner: the first seated worker's species and slot, and whether it is the session's first.
local function announceRepair(player: Player, profile: Types.Profile, state: PlayerState)
	local station = profile.stations[Data.Job]
	if not station then
		return
	end
	local worker: Types.AlienRecord? = nil
	local slot = 1
	for index, uid in ipairs(station.assigned) do
		local record = profile.aliens[uid]
		if record then
			worker, slot = record, index
			break
		end
	end
	if not worker then
		return
	end
	Net.event("TinkerRepair"):FireClient(player, worker.species, slot, not state.announced)
	state.announced = true
end

local function stepCycle(player: Player, profile: Types.Profile, state: PlayerState, dt: number)
	local speed = SharedEconomy.stationSpeed(profile, Data.Job)
	local progress, cycles = TinkerMath.Advance(state.progress, dt, speed, Data.Cycle.Seconds, Data.Cycle.StepMaxSeconds, Data.Cycle.MaxPerStep)
	state.progress = progress
	if cycles > 0 then
		announceRepair(player, profile, state)
	end
end

-- Dot's introduction ----------------------------------------------------------------

local function lightPosition(): Vector3
	return Vector3.new(Data.Intro.TrafficLight.x, 0, Data.Intro.TrafficLight.z)
end

local function spotPosition(): Vector3
	return Vector3.new(Data.Intro.CatchSpot.x, 0, Data.Intro.CatchSpot.z)
end

-- Starts the hop now: the client draws it, and the wild Dot appears where it lands.
local function startHop(player: Player, state: PlayerState)
	state.hopping = true
	Net.event("TinkerIntroHop"):FireClient(player)
	local userId = player.UserId
	task.delay(Data.Intro.HopSeconds, function()
		local current = states[userId]
		if current ~= state or not state.hopping then
			return -- the player left in the meantime
		end
		state.hopping = false
		if not Players:GetPlayerByUserId(userId) then
			return
		end
		local spawn = Spawner.SpawnAt(spotPosition(), Data.Intro.Species, "None", userId, nil)
		if spawn then
			state.spawnId = spawn.spawnId
		end
	end)
end

local function stepIntro(player: Player, profile: Types.Profile, state: PlayerState)
	local at = rootPosition(player)
	local distance: number? = nil
	if at then
		local light = lightPosition()
		local dx, dz = at.X - light.X, at.Z - light.Z
		distance = math.sqrt(dx * dx + dz * dz)
	end
	local sinceLeft: number? = if state.leftAt then os.clock() - state.leftAt else nil
	local go = TinkerMath.ShouldHop({
		codexHasSpecies = profile.codex[Data.Intro.Species] ~= nil,
		spawnActive = state.spawnId ~= nil or state.hopping,
		distance = distance,
		radius = Data.Intro.TriggerRadius,
		sinceLeft = sinceLeft,
		retrySeconds = Data.Intro.RetrySeconds,
	})
	if go then
		startHop(player, state)
	end
end

-- Every spawn removal passes through here; only this player's reserved Dot matters.
local function onSpawnRemoved(spawn: Spawner.WildSpawn, reason: Spawner.RemoveReason)
	local userId = spawn.reservedFor
	local state = if userId then states[userId] else nil
	if not state or state.spawnId ~= spawn.spawnId then
		return
	end
	state.spawnId = nil
	if reason ~= "caught" then
		state.leftAt = os.clock()
	end
end

local function forget(player: Player)
	local state = states[player.UserId]
	states[player.UserId] = nil
	if state and state.spawnId and Spawner.GetSpawn(state.spawnId) then
		Spawner.RemoveSpawn(state.spawnId, "despawn")
	end
end

-- The loop ----------------------------------------------------------------------------

local function stepPlayer(player: Player, dt: number)
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	ensureStation(player, profile)
	if Place.WorldId() ~= Data.WorldId then
		return
	end
	local state = stateOf(player.UserId)
	stepCycle(player, profile, state, dt)
	stepIntro(player, profile, state)
end

-- Dev (Services/Dev, Studio only) ----------------------------------------------------------

-- /tinker cycle: fire one repair now if somebody works at the Gadget Nook. False with nobody seated.
function Tinker.DevCycle(player: Player): boolean
	local profile = PlayerData.Get(player)
	if not profile then
		return false
	end
	local station = profile.stations[Data.Job]
	if not station or #station.assigned == 0 then
		return false
	end
	announceRepair(player, profile, stateOf(player.UserId))
	return true
end

-- /tinker hop: run Dot's hop now (no distance or codex test) unless one is already out. False when one is.
function Tinker.DevHop(player: Player): boolean
	local state = stateOf(player.UserId)
	if state.spawnId ~= nil or state.hopping then
		return false
	end
	startHop(player, state)
	return true
end

function Tinker.Init()
	Net.event("TinkerIntroHop")
	Net.event("TinkerRepair")
	Spawner.OnRemoved(onSpawnRemoved)
	Players.PlayerRemoving:Connect(forget)
end

function Tinker.Start()
	if running then
		return
	end
	running = true
	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(Data.Intro.PollSeconds)
			local now = os.clock()
			local dt = now - last
			last = now
			for _, player in ipairs(Players:GetPlayers()) do
				stepPlayer(player, dt)
			end
		end
	end)
end

return Tinker
