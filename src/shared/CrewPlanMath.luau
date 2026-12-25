--!strict
-- ReplicatedStorage.Shared.CrewPlanMath: the one seating pass the server's Optimize runs (reseatAll) and the Aliens screen previews
-- before the player confirms. Pure: it reads a profile (or the client mirror of it) and never changes it. Aliens that are off the
-- crew (following or on display) take no seat. The rule: fastest first (Economy.workSpeed, then uid), each at the first of its
-- jobs (Economy.jobsFor: best level first) whose station stands and has a free slot.
-- NOT a proven maximum: the greedy never moves an earlier alien to another job to make room for a later one that has only that job,
-- so a fast two-job alien can take the one slot a slower single-job alien needs while its second job stays empty. The screen therefore
-- says "Auto-assign", never "Best crew". Scrap itself does not depend on the job (Economy.stationRate sums speeds), only on who sits.
local Types = require(script.Parent.types.Types)
local Config = require(script.Parent.data.Config)
local Species = require(script.Parent.data.Species)
local Economy = require(script.Parent.Economy)

local CrewPlanMath = {}

export type Seat = { uid: string, job: Types.Job }
export type Change = { uid: string, from: string?, to: string? }
export type Preview = { changes: { Change }, ratePerMinuteBefore: number, ratePerMinuteAfter: number, deltaPerMinute: number }

-- The assignments, in the order the slots fill (slot index = order within a job). `offCrew(record)` is true for a follower or a
-- displayed alien (the server's isOffCrew).
function CrewPlanMath.Plan(profile: Types.Profile, isOffCrew: (Types.AlienRecord) -> boolean): { Seat }
	local ordered: { Types.AlienRecord } = {}
	for _, record in pairs(profile.aliens) do
		if not isOffCrew(record) then
			table.insert(ordered, record)
		end
	end
	table.sort(ordered, function(a, b)
		local speedA, speedB = Economy.workSpeed(a), Economy.workSpeed(b)
		if speedA ~= speedB then
			return speedA > speedB
		end
		return a.uid < b.uid -- deterministic on ties
	end)
	local used: { [string]: number } = {}
	local world = Economy.unlockWorld(profile)
	local out: { Seat } = {}
	for _, record in ipairs(ordered) do
		local def = Species.ById[record.species]
		local jobs: { Types.Job } = if def then Economy.jobsFor(def, world) else {}
		for index = 1, #jobs do
			local job: Types.Job = jobs[index]
			local station = profile.stations[job]
			if station and (used[job] or 0) < station.slots then
				used[job] = (used[job] or 0) + 1
				table.insert(out, { uid = record.uid, job = job })
				break
			end
		end
	end
	return out
end

-- What the pass would change for this profile, and the Scrap per minute before and after (Config.BaseScrapPerSecond x the speeds
-- of the seated aliens x the camp passive, which seating never changes).
function CrewPlanMath.Preview(profile: Types.Profile, isOffCrew: (Types.AlienRecord) -> boolean): Preview
	local plan = CrewPlanMath.Plan(profile, isOffCrew)
	local target: { [string]: string } = {}
	local speedAfter = 0
	for _, seat in ipairs(plan) do
		target[seat.uid] = seat.job
		local record = profile.aliens[seat.uid]
		if record then
			speedAfter += Economy.workSpeed(record)
		end
	end
	local changes: { Change } = {}
	local speedBefore = 0
	for uid, record in pairs(profile.aliens) do
		if record.station ~= nil then
			speedBefore += Economy.workSpeed(record)
		end
		local to: string? = target[uid]
		local from: string? = record.station
		if from ~= to then
			table.insert(changes, { uid = uid, from = from, to = to })
		end
	end
	table.sort(changes, function(a, b)
		return a.uid < b.uid
	end)
	local scale = Config.BaseScrapPerSecond * (1 + Economy.campPassive(profile)) * 60
	local before, after = speedBefore * scale, speedAfter * scale
	return { changes = changes, ratePerMinuteBefore = before, ratePerMinuteAfter = after, deltaPerMinute = after - before }
end

return CrewPlanMath
