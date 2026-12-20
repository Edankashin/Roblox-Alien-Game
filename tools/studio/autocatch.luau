--!strict
-- tools/studio/autocatch.luau: Studio test helper (round 8). Plays the real catch for one wild spawn through the real remotes
-- (CaptureStart, then CaptureHit taps aimed at the drifting zone centre), so a scripted run proves a genuine server-scored catch.
-- Run on the CLIENT in Play mode, standing within catch range: require(ReplicatedStorage.DevTools.autocatch)(spawnId) returns a
-- one-line result. In the dev projects tools/studio is ReplicatedStorage.DevTools; it is never in a shipping build.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Capture = require(Shared:WaitForChild("Capture"))
local Variants = require(Shared:WaitForChild("data"):WaitForChild("CatchVariants"))
local Remotes = Shared:WaitForChild("Remotes")

local STEP = 0.002 -- seconds between candidate tap times
local LEAD = 0.25 -- the earliest a tap is planned ahead of now (network and wait slack)
local SEARCH = 3 -- seconds ahead to search for the best tap

local function variantRow(id: string): any
	local rows = (Variants :: any).Rows or Variants
	return (rows :: any)[id] or {}
end

-- The best moment within the next SEARCH seconds: the ticker closest to the drifted zone centre.
local function bestTap(startClock: number, speed: number, center: number, phase: number, row: any): number
	local nowT = workspace:GetServerTimeNow()
	local best, bestGap = nowT + LEAD, math.huge
	local t = math.max(nowT + LEAD, startClock)
	while t < nowT + SEARCH do
		local elapsed = t - startClock
		local zone = Capture.driftCenter(elapsed, center, row.driftAmplitude or 0, row.driftPeriodSeconds or 0, phase, row.driftClampMin or 0, row.driftClampMax or 1)
		local gap = math.abs(Capture.position(elapsed, speed) - zone)
		if gap < bestGap then
			best, bestGap = t, gap
		end
		t += STEP
	end
	return best
end

return function(spawnId: string): string
	local start: any, why = (Remotes:WaitForChild("CaptureStart") :: RemoteFunction):InvokeServer(spawnId)
	if not start then
		return "start refused: " .. tostring(why)
	end
	local row = variantRow(start.variant)
	local startClock, speed, center, phase = start.startClock, start.tickerSpeed, start.zoneCenter, start.driftPhase or 0
	local log = { ("%s %s variant %s rounds %d"):format(start.species, start.tier, start.variant, start.roundsTotal) }
	for _ = 1, 30 do
		local tapAt = bestTap(startClock, speed, center, phase, row)
		task.wait(math.max(0, tapAt - workspace:GetServerTimeNow()))
		local hit: any = (Remotes:WaitForChild("CaptureHit") :: RemoteFunction):InvokeServer(start.token, tapAt)
		if not hit then
			table.insert(log, "hit refused")
			break
		end
		table.insert(log, ("%s/%s pos %.2f zone %.2f"):format(tostring(hit.outcome), tostring(hit.hit), hit.pos or -1, hit.zoneAt or -1))
		if hit.outcome == "Caught" or hit.outcome == "Fled" then
			break
		end
		startClock = hit.nextStartClock or startClock
		center = hit.zoneCenter or center
		phase = hit.driftPhase or phase
	end
	return table.concat(log, " | ")
end
