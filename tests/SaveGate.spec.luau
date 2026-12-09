--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.data.Config)
local F = require(script.Parent.Fixtures)
local SaveGate = require(script.Parent.Parent.src.server.SaveGate)

local LOCK = Config.SessionLockSeconds
local NOW = F.boundary -- any fixed instant
local MINE, THEIRS = "job-mine", "job-theirs"
local function never(_: any): boolean
	return false
end
local function always(_: any): boolean
	return true
end

describe("SaveGate", function()
	it("treats a missing or malformed lock as free", function()
		expect(SaveGate.LockHeldElsewhere(nil, MINE, NOW, LOCK)).toEqual(false)
		expect(SaveGate.LockHeldElsewhere({}, MINE, NOW, LOCK)).toEqual(false)
		expect(SaveGate.LockHeldElsewhere({ lock = "x" }, MINE, NOW, LOCK)).toEqual(false)
		expect(SaveGate.LockHeldElsewhere("not a table", MINE, NOW, LOCK)).toEqual(false)
	end)
	it("never counts this server's own lock, however fresh", function()
		expect(SaveGate.LockHeldElsewhere({ lock = { jobId = MINE, time = NOW } }, MINE, NOW, LOCK)).toEqual(false)
	end)
	it("holds another server's lock until it is lockSeconds old, then lets it go", function()
		local function held(age: number): boolean
			return SaveGate.LockHeldElsewhere({ lock = { jobId = THEIRS, time = NOW - age } }, MINE, NOW, LOCK)
		end
		expect(held(F.zero)).toEqual(true)
		expect(held(LOCK - F.one)).toEqual(true)
		expect(held(LOCK)).toEqual(false)
		expect(held(LOCK + F.one)).toEqual(false)
	end)
	it("reads a lock with no usable time as long expired, and a numeric string as its number", function()
		expect(SaveGate.LockHeldElsewhere({ lock = { jobId = THEIRS } }, MINE, NOW, LOCK)).toEqual(false)
		expect(SaveGate.LockHeldElsewhere({ lock = { jobId = THEIRS, time = "soon" } }, MINE, NOW, LOCK)).toEqual(false)
		expect(SaveGate.LockHeldElsewhere({ lock = { jobId = THEIRS, time = tostring(NOW) } }, MINE, NOW, LOCK)).toEqual(true)
	end)
	it("holds a lock stamped in the future by another server's clock", function()
		expect(SaveGate.LockHeldElsewhere({ lock = { jobId = THEIRS, time = NOW + LOCK } }, MINE, NOW, LOCK)).toEqual(true)
	end)
	it("lets a key that was never written be written", function()
		expect(SaveGate.Judge(nil, MINE, NOW, LOCK, always)).toEqual("Write")
	end)
	it("answers Locked before Newer, Newer for a free save from a newer version, Write otherwise", function()
		local theirs = { lock = { jobId = THEIRS, time = NOW } }
		local stale = { lock = { jobId = THEIRS, time = NOW - LOCK } }
		local mine = { lock = { jobId = MINE, time = NOW } }
		expect(SaveGate.Judge(theirs, MINE, NOW, LOCK, always)).toEqual("Locked")
		expect(SaveGate.Judge(theirs, MINE, NOW, LOCK, never)).toEqual("Locked")
		expect(SaveGate.Judge(stale, MINE, NOW, LOCK, always)).toEqual("Newer")
		expect(SaveGate.Judge(mine, MINE, NOW, LOCK, always)).toEqual("Newer")
		expect(SaveGate.Judge(stale, MINE, NOW, LOCK, never)).toEqual("Write")
		expect(SaveGate.Judge(mine, MINE, NOW, LOCK, never)).toEqual("Write")
		expect(SaveGate.Judge({}, MINE, NOW, LOCK, never)).toEqual("Write")
	end)
end)
return true
