--!strict
-- ReplicatedStorage.Shared.FusionMath: pure selection from copies already ranked best first.
-- Economy owns ranking, profile validation and all mutations; returned records are unchanged references.
local Types = require(script.Parent.types.Types)
local Fusion = require(script.Parent.data.Fusion)
local Overlays = require(script.Parent.data.Overlays)
local Sizes = require(script.Parent.data.Sizes)
local FusionMath = {}

local function overlayRank(overlay: Types.Overlay): number
	return table.find(Overlays.Order, overlay) or 0
end

local function sizeScale(record: Types.AlienRecord): number
	local band = Sizes.ById[record.size] or Sizes.ById[Sizes.Default]
	return band.scale
end

-- Whether copy a is the better of two copies of one species: level first (a fused copy stands for the copies it consumed), then
-- overlay rank, size band scale, time worked, and the uid for a total order. Moved here from the server so the preview ranks alike.
function FusionMath.Better(a: Types.AlienRecord, b: Types.AlienRecord): boolean
	if a.level ~= b.level then
		return a.level > b.level
	end
	local rankA, rankB = overlayRank(a.overlay), overlayRank(b.overlay)
	if rankA ~= rankB then
		return rankA > rankB
	end
	local scaleA, scaleB = sizeScale(a), sizeScale(b)
	if scaleA ~= scaleB then
		return scaleA > scaleB
	end
	if a.workedSeconds ~= b.workedSeconds then
		return a.workedSeconds > b.workedSeconds
	end
	return a.uid < b.uid
end

-- Why a copy needs an explicit confirmation before it is consumed: "Working" (seated at a station), "Following" (a companion, so
-- also one the player rides), "Display" (in a home habitat); nil when it is resting in storage.
function FusionMath.Protection(record: Types.AlienRecord, companions: { string }): string?
	if table.find(companions, record.uid) ~= nil then
		return "Following"
	end
	if record.habitat ~= nil then
		return "Display"
	end
	if record.station ~= nil then
		return "Working"
	end
	return nil
end

export type Plan = { species: string, kept: Types.AlienRecord, consumed: { Types.AlienRecord }, working: number, following: number, display: number, newLevel: number }

-- What one fusion of `species` would do right now: the same Better + Select the server runs. nil with the refusal when it cannot
-- (NotEnough, MaxLevel). Also reports how many copies of the species exist and how many more are needed, for the empty state.
function FusionMath.PlanFor(profile: Types.Profile, species: string, cap: number): (Plan?, string?, number, number)
	local copies: { Types.AlienRecord } = {}
	for _, record in pairs(profile.aliens) do
		if record.species == species then
			table.insert(copies, record)
		end
	end
	table.sort(copies, FusionMath.Better)
	local owned = #copies
	local kept, consumed, refusal = FusionMath.Select(copies, profile.companions, cap)
	if not kept then
		return nil, refusal, owned, math.max(0, Fusion.DuplicatesPerLevel + 1 - owned)
	end
	local plan: Plan = { species = species, kept = kept, consumed = consumed, working = 0, following = 0, display = 0, newLevel = kept.level + 1 }
	for _, record in ipairs(consumed) do
		local why = FusionMath.Protection(record, profile.companions)
		if why == "Working" then
			plan.working += 1
		elseif why == "Following" then
			plan.following += 1
		elseif why == "Display" then
			plan.display += 1
		end
	end
	return plan, nil, owned, 0
end

function FusionMath.Select(copies: { Types.AlienRecord }, companions: { string }, cap: number): (Types.AlienRecord?, { Types.AlienRecord }, string?)
	if #copies < Fusion.DuplicatesPerLevel + 1 then
		return nil, {}, "NotEnough"
	end
	local kept: Types.AlienRecord? = nil
	for _, record in ipairs(copies) do
		if record.level < cap then
			kept = record
			break
		end
	end
	if not kept then
		return nil, {}, "MaxLevel"
	end
	local others: { Types.AlienRecord } = {}
	for _, record in ipairs(copies) do
		if record ~= kept and record.level <= kept.level then
			table.insert(others, record)
		end
	end
	if #others < Fusion.DuplicatesPerLevel then
		return nil, {}, "NotEnough"
	end
	local consumed: { Types.AlienRecord } = {}
	for pass = 1, 2 do
		for index = #others, 1, -1 do
			if #consumed >= Fusion.DuplicatesPerLevel then
				break
			end
			local record = others[index]
			local offCrew = record.habitat ~= nil or table.find(companions, record.uid) ~= nil
			local eligible = pass == 2 or (record.station == nil and not offCrew) or not Fusion.ConsumeRestingFirst
			if eligible and not table.find(consumed, record) then
				table.insert(consumed, record)
			end
		end
	end
	return kept, consumed, nil
end

return FusionMath
