--!strict
-- The two questions the save layer asks of the value already in the data store before it writes (PlayerData's load and save
-- transforms): does another server hold this profile, and did a newer game version write it. Pure, so the headless specs can
-- check every case (tests/SaveGate.spec.luau); PlayerData passes its own job id, clock, lock length (Config.SessionLockSeconds)
-- and the schema's newer-version test. ServerScriptService next to ProfileSchema: only the server reads saves.
local SaveGate = {}

export type Verdict = "Write" | "Locked" | "Newer"

-- True when `data` carries a lock that another server set less than lockSeconds ago. A missing or malformed lock, this
-- server's own lock, and a lock whose time is missing or not a number (read as 0, so long expired) do not hold.
function SaveGate.LockHeldElsewhere(data: any, jobId: string, now: number, lockSeconds: number): boolean
	local lock = if type(data) == "table" then data.lock else nil
	if type(lock) ~= "table" then
		return false
	end
	if lock.jobId == jobId then
		return false
	end
	return (now - (tonumber(lock.time) or 0)) < lockSeconds
end

-- What a transform may do with the stored value `old` (nil for a key never written): "Locked" and "Newer" mean cancel the
-- write and leave the store as it is; "Write" means this server may write. The lock is asked first, as it always was.
function SaveGate.Judge(old: any, jobId: string, now: number, lockSeconds: number, isFromTheFuture: (any) -> boolean): Verdict
	if old == nil then
		return "Write"
	end
	if SaveGate.LockHeldElsewhere(old, jobId, now, lockSeconds) then
		return "Locked"
	end
	if isFromTheFuture(old) then
		return "Newer"
	end
	return "Write"
end

return SaveGate
