--!strict
-- Player saves: one DataStore key per player, UpdateAsync everywhere, a session lock so two servers never
-- write the same profile, a schema version with migrations, autosave, and a clean release on leave.
-- In Studio without API access it falls back to an in-memory profile and says so in the output.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.types.Types)
local Config = require(Shared.data.Config)
local Finite = require(Shared.Finite)
local SettingsData = require(Shared.data.Settings)
local Jobs = require(Shared.data.Jobs)
local CinematicsData = require(Shared.data.Cinematics)
local MountsData = require(Shared.data.Mounts)
local MasteryData = require(Shared.data.Mastery)
local GrowthData = require(Shared.data.Growth)
local MasteryMath = require(Shared.MasteryMath)
local Net = require(Shared.Net)
local AnalyticsData = require(Shared.data.Analytics)
local SaveRetry = require(Shared.SaveRetry)
local Analytics = require(script.Parent.Analytics)
local QaDiag = require(script.Parent.QaDiagnostics) -- Round 17: private QA diagnostics, a no-op outside Studio and QA builds
local AlienSync = require(script.Parent.AlienSync)
local ProfileSchema = require(script.Parent.Parent.ProfileSchema)
local SaveGate = require(script.Parent.Parent.SaveGate)
local schema = ProfileSchema.new(Config, SettingsData, Jobs, CinematicsData, MountsData, {
	elderSeconds = GrowthData.ById[MasteryData.ElderStage].workedSeconds,
	fusionLevel = MasteryData.FusionLevel,
	starBands = MasteryMath.StarBands(),
})
local template: () -> Types.Profile = schema.template
local migrate: (any) -> Types.Profile = schema.migrate
local isFromTheFuture = schema.isFromTheFuture

local PlayerData = {}

local STORE_NAME = "PlayerData"
local ALIENS_PULL_RATE_PER_SECOND = 2 -- GetAliens calls per player per second (a pull follows a missed delta, so it is rare)
local PROFILE_PULL_RATE_PER_SECOND = 2 -- GetProfile calls per player per second (the boot pull and a rare retry; each answer is the whole profile)

local profiles: { [number]: Types.Profile } = {}
-- UserIds whose leave (or shutdown) save is running: a second release waits for the first instead of writing again, and a
-- SaveNow that lands meanwhile writes no lock, so a receipt saved during a leave cannot re-lock the key for SessionLockSeconds.
local releasing: { [number]: boolean } = {}
-- Players whose OnLoaded callbacks are still running. A save in that window must not stamp lastSeen: Economy's callback
-- reads it to pay the time away, and an earlier callback (Monetization's pass checks) can yield before it runs.
local settling: { [number]: boolean } = {}
-- Saves in a row that found the key locked by another server. That only happens after this server's saves failed for longer
-- than SessionLockSeconds and the player's data was loaded elsewhere: nothing more from this session can be written.
local lostLock: { [number]: number } = {}
local LOST_LOCK_SAVES_BEFORE_KICK = 2
-- One write per player at a time. A save asked for while one runs does not start a second UpdateAsync on the key (two in flight
-- race each other and queue in the DataStore): it waits and shares ONE follow-up write, which starts after the request, so it
-- holds everything changed before the request. A follow-up asked to release the lock releases it.
local saving: { [number]: boolean } = {}
local saveWaiters: { [number]: { thread } } = {}
local saveWaiterRelease: { [number]: boolean } = {}
-- Writes in a row that failed (error or refused), per player: one warn each, one Analytics event when it reaches the streak.
local failStreak: { [number]: number } = {}
-- Plain callbacks, not a BindableEvent: they run synchronously, before the join payload is sent, on the
-- live profile (a BindableEvent would hand them a copy and run after the client already has stale data).
local loadedCallbacks: { (Player, Types.Profile) -> () } = {}
local store: DataStore? = nil
local memoryOnly = false
-- True from the start of BindToClose: no new load, no autosave or SaveSoon (they would compete with the leave saves for the
-- DataStore request budget inside the 30 s the server has left), and OnReleasing callbacks may tell a shutdown from a leave.
local shuttingDown = false
local loadsInFlight = 0 -- onPlayerAdded loads between their first read and their profile being kept: BindToClose waits for them

local function keyOf(userId: number): string
	return "User_" .. tostring(userId)
end

local function keyFor(player: Player): string
	return keyOf(player.UserId)
end

-- May this server write over the stored value? (Server.SaveGate: the lock and the newer-version test, pure and under test.)
local function judge(old: any): SaveGate.Verdict
	return SaveGate.Judge(old, game.JobId, os.time(), Config.SessionLockSeconds, isFromTheFuture)
end

local function tryLoad(player: Player): (Types.Profile?, string?)
	if memoryOnly or not store then
		return migrate(template()), nil
	end
	local ds = store :: DataStore
	local locked = false
	local newer = false
	local ok, result = pcall(function()
		return ds:UpdateAsync(keyFor(player), function(old)
			local verdict = judge(old)
			if verdict == "Locked" then
				locked = true
				return nil -- cancel: another server holds this profile
			end
			if verdict == "Newer" then
				newer = true
				return nil -- cancel: a newer game version wrote this save; this server must not own it
			end
			local data = if old ~= nil then migrate(old) else migrate(template())
			data.lock = { jobId = game.JobId, time = os.time() }
			return data
		end)
	end)
	if not ok then
		return nil, tostring(result)
	end
	if newer then
		return nil, "newer"
	end
	if locked or result == nil then
		return nil, "locked"
	end
	return result :: Types.Profile, nil
end

-- Counts a failed write and reports it once the streak reaches Config.SaveFailAlertStreak (a leave save reports at once: it is
-- the last chance, and release() has already retried it).
local function noteFailure(player: Player, where: string)
	local count = (failStreak[player.UserId] or 0) + 1
	failStreak[player.UserId] = count
	if where == "release" or count == Config.SaveFailAlertStreak then
		warn(("[%s] SAVE AT RISK for %s: %d failed save(s) in a row (%s)"):format(Config.WorkingTitle, player.Name, count, where))
		Analytics.Event(player, AnalyticsData.Events.SaveFailed, count, { where = where })
	end
end

-- Writes the player's profile. Answers true when the write landed (or there is no store to write to:
-- memory-only profiles), false when it failed or another server holds the lock.
local function write(player: Player, releaseLock: boolean): boolean
	local profile = profiles[player.UserId]
	if not profile then
		return false
	end
	if not settling[player.UserId] then
		profile.lastSeen = os.time()
	end
	if memoryOnly or not store then
		return true
	end
	local ds = store :: DataStore
	local snapshot = profile
	local written = false
	local saveStart = os.clock()
	local ok, err = pcall(function()
		ds:UpdateAsync(keyFor(player), function(old)
			-- "Locked": never overwrite a profile another server now owns. "Newer": a newer game version has written this
			-- key since the load, and an old server must not put its shape back.
			if judge(old) ~= "Write" then
				written = false
				return nil
			end
			local data = table.clone(snapshot)
			local unlock = releaseLock or releasing[player.UserId] == true
			data.lock = if unlock then nil else { jobId = game.JobId, time = os.time() }
			written = true
			return data
		end)
	end)
	QaDiag.OnSave(player, ok and written, os.clock() - saveStart)
	if not ok then
		warn(("[%s] save failed for %s: %s"):format(Config.WorkingTitle, player.Name, tostring(err)))
		noteFailure(player, if releaseLock or releasing[player.UserId] then "release" else "autosave")
		-- A NaN or an infinity anywhere in the profile fails every save of it. Replace them with 0 so the next save (the
		-- autosave, a receipt's retry, the leave save's retry) can land, and say which fields they were.
		local scrubbed = Finite.Scrub(profile :: any)
		if #scrubbed > 0 then
			warn(("[%s] non-finite numbers set to 0 in %s's profile: %s"):format(Config.WorkingTitle, player.Name, table.concat(scrubbed, ", ")))
		end
		return false
	end
	if written then
		lostLock[player.UserId] = nil
		failStreak[player.UserId] = nil
	else
		-- Refused by the gate: another server holds the lock, or a newer game version wrote the key. Nothing was written.
		warn(("[%s] save refused for %s: another server holds the profile (or a newer version wrote it)"):format(Config.WorkingTitle, player.Name))
		Analytics.Event(player, AnalyticsData.Events.SaveLockRefused, 1, { where = "save" })
	end
	if not written and not releaseLock and not releasing[player.UserId] then
		-- Another server owns the profile now. Playing on would lose everything from here, so end the session.
		local count = (lostLock[player.UserId] or 0) + 1
		lostLock[player.UserId] = count
		if count >= LOST_LOCK_SAVES_BEFORE_KICK and player.Parent == Players then
			warn(("[%s] %s's profile is locked by another server; ending this session"):format(Config.WorkingTitle, player.Name))
			player:Kick(require(Shared.strings.en).ERR_LOCKED)
		end
	end
	return written
end

-- The single entry for every save. See `saving` above: one write in flight per player; a request during it waits for the
-- shared follow-up and gets that write's answer. A write that errors in an unexpected way is caught so the flag cannot stick.
local function save(player: Player, releaseLock: boolean): boolean
	local userId = player.UserId
	if saving[userId] then
		saveWaiterRelease[userId] = saveWaiterRelease[userId] == true or releaseLock
		local waiters = saveWaiters[userId]
		if not waiters then
			waiters = {}
			saveWaiters[userId] = waiters
		end
		table.insert(waiters, coroutine.running())
		return coroutine.yield() :: any
	end
	saving[userId] = true
	local function guarded(release: boolean): boolean
		local ok, result = pcall(write, player, release)
		if not ok then
			warn(("[%s] save crashed for %s: %s"):format(Config.WorkingTitle, player.Name, tostring(result)))
			return false
		end
		return result :: boolean
	end
	local result = guarded(releaseLock)
	while saveWaiters[userId] do
		local batch = saveWaiters[userId] :: { thread }
		local release = saveWaiterRelease[userId] == true
		saveWaiters[userId] = nil
		saveWaiterRelease[userId] = nil
		local followUp = guarded(release)
		for _, thread in ipairs(batch) do
			task.spawn(thread, followUp)
		end
	end
	saving[userId] = nil
	return result
end

-- Autosave and SaveSoon only: they wait (answer false, nothing written) when the DataStore request budget is nearly spent, so a
-- burst of urgent saves (leaves, receipts) is not starved by background ones. The next tick tries again.
local function saveWhenBudgetAllows(player: Player): boolean
	if not memoryOnly then
		local ok, budget = pcall(function(): number
			return DataStoreService:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.UpdateAsync)
		end)
		if SaveRetry.ShouldDefer(if ok then budget else nil, Config.SaveBudgetFloor, false) then
			warn(("[%s] save for %s deferred: DataStore budget is %d"):format(Config.WorkingTitle, player.Name, budget :: number))
			return false
		end
	end
	return save(player, false)
end

local function sanitized(profile: Types.Profile): Types.Profile
	local copy = table.clone(profile)
	copy.lock = nil
	return copy
end

-- The profile as its owner's client receives it (the join push and the GetProfile pull): sanitized, plus the number the alien
-- list starts at, so the AliensDelta events that follow can be checked against it (AlienSync). Not saved: the live profile never
-- holds it.
local function forClient(player: Player, profile: Types.Profile): Types.Profile
	local copy = sanitized(profile)
	copy.aliensSeq = AlienSync.Baseline(player, profile)
	return copy
end

local releasingCallbacks: { (Player) -> () } = {}

-- The leave and shutdown save: writes the profile with the lock released, retrying a failed write
-- (Config.ReleaseSaveRetries, the pause doubling from ReleaseSaveRetrySeconds), then drops the profile. Runs once per
-- player at a time: PlayerRemoving and BindToClose both call it during a shutdown, and the second waits for the first.
local function release(player: Player)
	local userId = player.UserId
	if releasing[userId] then
		while releasing[userId] do
			task.wait(Config.ReleaseSaveRetrySeconds)
		end
		return
	end
	local leaving = profiles[userId]
	if not leaving then
		return
	end
	-- Last words first: a service that owes the leaving player something (Catching's lure refund) writes it here, before the
	-- leave save starts. Here and not in PlayerRemoving, so a shutdown (BindToClose calls release directly) runs them too.
	-- Once per session: the guard above and the profile check keep a second call out. Callbacks must not yield.
	for _, callback in ipairs(releasingCallbacks) do
		local ok, err = (pcall :: any)(callback, player)
		if not ok then
			warn(("[%s] a leave callback failed for %s: %s"):format(Config.WorkingTitle, player.Name, tostring(err)))
		end
	end
	releasing[userId] = true
	local pause = Config.ReleaseSaveRetrySeconds
	for attempt = 1, Config.ReleaseSaveRetries do
		if save(player, true) then
			break
		end
		if attempt < Config.ReleaseSaveRetries then
			task.wait(pause)
			pause = SaveRetry.Backoff(attempt + 1, Config.ReleaseSaveRetrySeconds, Config.ReleaseSaveRetryCapSeconds)
		else
			warn(("[%s] release save failed %d times for %s; the lock expires in %d s"):format(Config.WorkingTitle, attempt, player.Name, Config.SessionLockSeconds))
			Analytics.Event(player, AnalyticsData.Events.SaveFailed, attempt, { where = "release" })
		end
	end
	if profiles[userId] == leaving then -- a rejoin to this same server may already have loaded a fresh one
		profiles[userId] = nil
	end
	releasing[userId] = nil
end

local function onPlayerAdded(player: Player)
	-- A live server without a DataStore cannot keep anything: play would be lost and a purchase would be answered as granted
	-- from memory. Studio keeps its in-memory profiles.
	if memoryOnly and not RunService:IsStudio() then
		player:Kick(require(Shared.strings.en).ERR_LOAD)
		return
	end
	-- A rejoin to this same server (the resting screen's rejoin) can arrive while the leave save of the last session is still
	-- being written. Loading now would read the store before that save lands and start from stale data, so wait for it.
	while releasing[player.UserId] do
		task.wait(Config.ReleaseSaveRetrySeconds)
		if player.Parent ~= Players then
			return
		end
	end
	if shuttingDown then
		return -- the server is closing: a profile loaded now would hold the lock for SessionLockSeconds with nobody to release it
	end
	loadsInFlight += 1
	local profile: Types.Profile? = nil
	local lastErr: string? = nil
	-- A held lock (another server still saving) and a DataStore error both get another try; only a save from a newer
	-- game version gives up at once.
	for attempt = 1, Config.LoadRetries do
		local p, err = tryLoad(player)
		if p then
			profile = p
			break
		end
		lastErr = err
		if err == "newer" or attempt == Config.LoadRetries then
			break
		end
		if err ~= "locked" then
			warn(("[%s] load attempt %d failed for %s: %s"):format(Config.WorkingTitle, attempt, player.Name, tostring(err)))
		end
		task.wait(Config.LoadRetrySeconds)
		if player.Parent ~= Players then
			loadsInFlight -= 1
			return
		end
	end
	loadsInFlight -= 1
	if not profile then
		if lastErr == "locked" then
			warn(("[%s] load refused for %s: another server still holds the profile after %d tries"):format(Config.WorkingTitle, player.Name, Config.LoadRetries))
			Analytics.Event(player, AnalyticsData.Events.SaveLockRefused, 1, { where = "load" })
		end
		local strings = require(Shared.strings.en)
		player:Kick(if lastErr == "locked" then strings.ERR_LOCKED elseif lastErr == "newer" then strings.ERR_NEWER else strings.ERR_LOAD)
		return
	end
	local now = os.time()
	if profile.firstSeen == 0 then
		profile.firstSeen = now
	end
	profiles[player.UserId] = profile
	QaDiag.OnLoad(player, true, 1, 0) -- the arrival half of a cross-world trip; attempts and seconds are not tracked here
	-- The player left while the load was running: PlayerRemoving found no profile then, so this releases the lock the
	-- load just took (otherwise a quick rejoin would wait out SessionLockSeconds and be kicked as locked).
	if player.Parent ~= Players or shuttingDown then
		release(player) -- also a load that finished after BindToClose began: save and unlock it now, inside the shutdown wait
		return
	end
	Analytics.SessionStart(player, profile.firstSeen, profile.lastSeen) -- Round 16: before the callbacks, so lastSeen is still the previous visit
	-- Other services settle the profile first (module states, offline income), so the one payload the
	-- client boots from is already current. A failing callback must not keep the player from loading.
	settling[player.UserId] = true
	for _, callback in ipairs(loadedCallbacks) do
		local ok, err = pcall(function(): any
			callback(player, profile)
			return nil
		end)
		if not ok then
			warn(("[%s] OnLoaded callback failed for %s: %s"):format(Config.WorkingTitle, player.Name, tostring(err)))
		end
	end
	settling[player.UserId] = nil
	if player.Parent ~= Players then
		return
	end
	Net.event("ProfileLoaded"):FireClient(player, forClient(player, profile))
	print(("[%s] profile loaded for %s (scrap=%d, memoryOnly=%s)"):format(Config.WorkingTitle, player.Name, profile.scrap, tostring(memoryOnly)))
end

local function onPlayerRemoving(player: Player)
	release(player) -- runs the OnReleasing callbacks, then the leave save
	lostLock[player.UserId] = nil
	failStreak[player.UserId] = nil
	AlienSync.Forget(player)
	Net.forget(player)
end

-- Public API -------------------------------------------------------------

-- Writes the profile now and answers whether it landed (true for memory-only profiles). Yields. For a
-- moment that must be durable before the game answers anyone: a paid receipt (Monetization) is reported
-- granted only after this succeeds.
function PlayerData.SaveNow(player: Player): boolean
	return save(player, false)
end

-- Asks for a save Config.SaveSoonSeconds from now, once however many times it is called in that time. For a reward that
-- should not wait for the autosave (a spin, a Peddler buy, a code): a server crash then loses seconds, not minutes
-- (the leave tests, 2026-12-02). Does not yield.
-- Registers a callback run when a player leaves, before the leave save (see onPlayerRemoving). It must not yield.
function PlayerData.OnReleasing(callback: (Player) -> ())
	table.insert(releasingCallbacks, callback)
end

local saveSoonPending: { [number]: boolean } = {}
function PlayerData.SaveSoon(player: Player)
	local userId = player.UserId
	if memoryOnly or saveSoonPending[userId] or not profiles[userId] then
		return
	end
	saveSoonPending[userId] = true
	task.delay(Config.SaveSoonSeconds, function()
		saveSoonPending[userId] = nil
		if player.Parent == Players and not releasing[userId] and not shuttingDown then
			if not saveWhenBudgetAllows(player) and not saving[userId] and profiles[userId] and not memoryOnly then
				-- Deferred by the budget (or the write failed): ask again later, still one pending call. The autosave is the net.
				PlayerData.SaveSoon(player)
			end
		end
	end)
end

-- Credits a player who may not be in this server. `apply` runs on that player's profile (never yields) and answers true when the
-- profile now holds the credit (including: it was already there, so apply must be idempotent by a key it records itself, see
-- CatchRush), false to refuse. In this server: the normal Update path. Away: ONE UpdateAsync on their key through the same
-- store and the same SaveGate rules (migrate first; a key that was never written is not created; a live lock held by another
-- server, or a save from a newer version, writes nothing and answers false, so the caller keeps the credit for a rejoin or a
-- later try). DataStore errors retry Config.GrantOfflineRetries times with the leave save's backoff. Memory-only: false.
-- Yields. A player who joins this server while the write runs would load a profile without it, so the call waits for that
-- profile and applies `apply` to it as well (idempotent), so the credit is never lost under a later save.
function PlayerData.GrantOffline(userId: number, reason: string, apply: (Types.Profile) -> boolean): boolean
	local here = Players:GetPlayerByUserId(userId)
	if here then
		local profile = profiles[userId]
		if not profile or releasing[userId] then
			return false
		end
		local done = false
		PlayerData.Update(here, function(p)
			done = apply(p)
		end)
		if done then
			PlayerData.SaveSoon(here)
		end
		return done
	end
	if memoryOnly or not store then
		return false
	end
	-- Gone from Players but still leaving this server (review R5): the leave save will write the in-memory profile, which has
	-- not seen this grant, over the stored one, so a direct write here would be wiped. Keep it pending for the rejoin instead.
	if profiles[userId] or releasing[userId] then
		return false
	end
	local ds = store :: DataStore
	local pause = Config.ReleaseSaveRetrySeconds
	for attempt = 1, Config.GrantOfflineRetries do
		local refused = false
		local landed = false
		local ok, err = pcall(function()
			ds:UpdateAsync(keyOf(userId), function(old)
				refused, landed = false, false
				if old == nil or judge(old) ~= "Write" then
					refused = true
					return nil
				end
				local lock = (old :: any).lock
				local data = migrate(old)
				data.lock = lock -- the grant is not a session: whoever holds the lock keeps it
				if not apply(data) then
					refused = true
					return nil
				end
				landed = true
				return data
			end)
		end)
		if ok then
			if refused or not landed then
				warn(("[%s] GrantOffline %s for %d not written (locked, newer, unknown or refused)"):format(Config.WorkingTitle, reason, userId))
				return false
			end
			-- Joined this server while the write ran: make sure the loaded profile has it too.
			local joined = Players:GetPlayerByUserId(userId)
			if joined then
				local waited = 0
				while joined.Parent == Players and not profiles[userId] and waited < Config.GrantOfflineLoadWaitSeconds do
					task.wait(0.5)
					waited += 0.5
				end
				if joined.Parent == Players and profiles[userId] then
					PlayerData.Update(joined, function(p)
						apply(p)
					end)
					PlayerData.SaveSoon(joined)
				end
			end
			return true
		end
		warn(("[%s] GrantOffline %s for %d failed (attempt %d): %s"):format(Config.WorkingTitle, reason, userId, attempt, tostring(err)))
		if attempt < Config.GrantOfflineRetries then
			task.wait(pause)
			pause = SaveRetry.Backoff(attempt + 1, Config.ReleaseSaveRetrySeconds, Config.ReleaseSaveRetryCapSeconds)
		end
	end
	return false
end

-- True from the moment a player's leave or shutdown save starts: a purchase must not be granted into a profile about to be dropped.
function PlayerData.IsReleasing(player: Player): boolean
	return releasing[player.UserId] == true
end

function PlayerData.Get(player: Player): Types.Profile?
	return profiles[player.UserId]
end

-- Apply a change to a loaded profile. The function receives the profile and may mutate it.
function PlayerData.Update(player: Player, fn: (Types.Profile) -> ()): boolean
	local profile = profiles[player.UserId]
	if not profile then
		return false
	end
	fn(profile)
	return true
end

-- Register a callback that runs on the live profile when it loads, before the client receives it.
function PlayerData.OnLoaded(callback: (Player, Types.Profile) -> ())
	table.insert(loadedCallbacks, callback)
end

-- True from the start of BindToClose (leave saves running). A leave callback (OnReleasing) uses it to tell a shutdown from a leave.
function PlayerData.IsShuttingDown(): boolean
	return shuttingDown
end

function PlayerData.IsMemoryOnly(): boolean
	return memoryOnly
end

-- A look at another player's save without the session lock (Visiting shows an away owner's home from it): the
-- stored data migrated in memory, never written back, never kept here (the caller caches). nil with memory-only
-- profiles, when the store is unreachable (a warning) or when no save exists. The copy may be minutes old when
-- that player is online in another server, and nothing read from it may be written anywhere. Yields (GetAsync).
function PlayerData.Peek(userId: number): Types.Profile?
	if memoryOnly or not store then
		return nil
	end
	local ds = store :: DataStore
	local ok, result = pcall(function()
		return ds:GetAsync(keyOf(userId))
	end)
	if not ok then
		warn(("[%s] peek at %d failed: %s"):format(Config.WorkingTitle, userId, tostring(result)))
		return nil
	end
	if result == nil then
		return nil
	end
	return sanitized(migrate(result))
end

function PlayerData.Init()
	-- Created up front so a client that joins before its profile loads can already be listening.
	Net.event("ProfileLoaded")
	if RunService:IsStudio() and not Config.UseDataStoreInStudio then
		memoryOnly = true
		warn(("[%s] Studio: using in-memory profiles. Set Config.UseDataStoreInStudio = true after enabling Studio API access to test real saves."):format(Config.WorkingTitle))
	else
		local ok, result = pcall(function()
			return DataStoreService:GetDataStore(STORE_NAME)
		end)
		if ok then
			store = result
		else
			memoryOnly = true
			warn(("[%s] DataStore unavailable (%s); using in-memory profiles."):format(Config.WorkingTitle, tostring(result)))
		end
	end
end

-- GetAliens() -> the caller's alien list as a snapshot ({ seq, aliens, stations }), or nil without a profile or over the rate.
-- The client asks when an AliensDelta shows it missed one (Shared/AlienDelta.Classify); no argument is read, so there is no
-- owner to choose.
local function onGetAliens(player: Player): Types.AliensSnapshot?
	if not Net.allow(player, "GetAliens", ALIENS_PULL_RATE_PER_SECOND) then
		return nil
	end
	local profile = profiles[player.UserId]
	return if profile then AlienSync.Snapshot(player, profile) else nil
end

function PlayerData.Start()
	-- The client may start after ProfileLoaded already fired (Studio loads memory profiles instantly),
	-- so it can also pull the sanitized profile once its scripts are running.
	Net.func("GetProfile").OnServerInvoke = function(player: Player)
		if not Net.allow(player, "GetProfile", PROFILE_PULL_RATE_PER_SECOND) then
			return nil
		end
		local profile = profiles[player.UserId]
		return if profile then forClient(player, profile) else nil
	end
	Net.func("GetAliens").OnServerInvoke = onGetAliens

	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(onPlayerAdded, player)
	end

	task.spawn(function()
		while true do
			task.wait(Config.AutosaveSeconds)
			for _, player in ipairs(Players:GetPlayers()) do
				if profiles[player.UserId] and not releasing[player.UserId] and not shuttingDown then
					task.spawn(saveWhenBudgetAllows, player)
				end
			end
		end
	end)

	game:BindToClose(function()
		shuttingDown = true -- first, before any release: the OnReleasing callbacks read it
		if memoryOnly then
			return
		end
		local pending = 0
		for _, player in ipairs(Players:GetPlayers()) do
			pending += 1
			task.spawn(function()
				release(player)
				pending -= 1
			end)
		end
		-- A player who left just before the close is no longer in GetPlayers, but their release (the final save) may still be
		-- writing: wait for those too, inside the same deadline, or the process ends mid-write and the lock stays held.
		local deadline = os.clock() + 25
		while (pending > 0 or loadsInFlight > 0 or next(releasing) ~= nil) and os.clock() < deadline do
			task.wait(0.25)
		end
	end)
end

return PlayerData
