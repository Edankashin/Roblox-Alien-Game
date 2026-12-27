--!strict
-- StarterPlayerScripts.Client.UI.QuestLead: the live "next job" row that leads the Quests screen's Field Notes list under the
-- Round 19B console skin ("Repair: Hull Frame / 2/3 Wreck Plate / Find the last Wreck Plate", with the real reward and a Track
-- control). Everything comes from the profile mirror through the same pure maths as the objective plate (Shared/ShipNeed,
-- Shared/Economy); nothing here decides an outcome. Track sets the existing world marker (World/Waypoint) to a place that exists
-- right now: the nearest node of the missing material or the ship. A job that has no place to go (Scrap to earn) has no Track.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local ShipNeed = require(Shared:WaitForChild("ShipNeed"))
local Economy = require(Shared:WaitForChild("Economy"))
local Builder = require(script.Parent.Builder)
local State = require(script.Parent.Parent.State)
local CampRenderer = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("CampRenderer"))
local Waypoint = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("Waypoint"))

local QuestLead = {}

export type Lead = {
	title: string, -- "Repair: Hull Frame"
	progress: string, -- "2/3 Wreck Plate" (empty when the job has no count)
	nextStep: string, -- "Find the last Wreck Plate"
	reward: string, -- "Reward: Hull Frame fitted, ship 10% closer to flight"
	icon: string, -- UI/Art key
	track: "node" | "ship" | "none",
	material: string?, -- the material a "node" track looks for
	trackLabel: string, -- what the marker says
}

local tracked: string? = nil -- the track key the marker was last set to by this row

function QuestLead.Compute(): Lead?
	if not State.Has() then
		return nil
	end
	local profile = State.Get()
	local worldId = profile.world.current
	local defs = Economy.moduleDefs(worldId)
	if #defs == 0 then
		return nil
	end
	local index = Economy.activeModuleIndex(profile, worldId)
	if index == nil then
		return {
			title = Strings.CON_LEAD_DONE_TITLE,
			progress = "",
			nextStep = Strings.CON_LEAD_DONE_NEXT,
			reward = "",
			icon = "Ship",
			track = "ship",
			trackLabel = Strings.WAYPOINT_ship,
		}
	end
	local def = defs[index]
	local moduleName = Builder.text("MODULE_" .. def.id)
	local material = Builder.text("MATERIAL_" .. def.keyMaterial)
	local state = Economy.moduleState(profile, worldId, def.id)
	local owned = profile.inventory.keyMaterials[def.keyMaterial] or 0
	local need = ShipNeed.Compute(def, state, owned, profile.scrap)
	local paid = if state then state.keyPaid else 0
	local have = math.min(def.keyCount, paid + math.max(owned, 0))
	local lead: Lead = {
		title = Strings.CON_LEAD_TITLE:format(moduleName),
		progress = Strings.CON_LEAD_PARTS:format(have, def.keyCount, material),
		nextStep = "",
		reward = Strings.CON_LEAD_REWARD:format(moduleName, math.round(def.weight * 100)),
		icon = "Repair",
		track = "none",
		material = def.keyMaterial,
		trackLabel = material,
	}
	if need.kind == "find" or need.kind == "both" then
		lead.nextStep = if need.missingParts == 1 then Strings.CON_LEAD_FIND_ONE:format(material) else Strings.CON_LEAD_FIND_MANY:format(need.missingParts, material)
		lead.track = "node"
	elseif need.kind == "scrap" then
		lead.nextStep = Strings.CON_LEAD_SCRAP:format(Builder.formatNumber(need.missingScrap))
	elseif need.kind == "ready" then
		lead.nextStep = Strings.CON_LEAD_READY
		lead.track = "ship"
		lead.trackLabel = Strings.WAYPOINT_ship
	else -- assembling
		lead.progress = ""
		lead.nextStep = Strings.CON_LEAD_BUILDING
		lead.icon = "Ship"
		lead.track = "ship"
		lead.trackLabel = Strings.WAYPOINT_ship
	end
	return lead
end

local function keyOf(lead: Lead): string
	return lead.track .. ":" .. (lead.material or "")
end

-- Whether Track can really lead somewhere now. A node job with no node in the world right now (a night-only crystal by day) has
-- no Track: the row says what to find and the control stays away.
function QuestLead.CanTrack(lead: Lead): boolean
	if lead.track == "ship" then
		return true
	elseif lead.track == "node" and lead.material then
		return Waypoint.FindNearestNode(lead.material) ~= nil
	end
	return false
end

function QuestLead.IsTracking(lead: Lead): boolean
	return tracked == keyOf(lead) and Waypoint.IsShown()
end

-- Sets (or, a second tap, clears) the world marker. Returns whether it is now tracking.
function QuestLead.Toggle(lead: Lead): boolean
	if QuestLead.IsTracking(lead) then
		tracked = nil
		Waypoint.Clear()
		return false
	end
	if lead.track == "ship" then
		Waypoint.Show(function()
			return CampRenderer.ShipPosition()
		end, lead.trackLabel, false)
	elseif lead.track == "node" and lead.material then
		local material = lead.material
		if Waypoint.FindNearestNode(material) == nil then
			return false
		end
		Waypoint.Show(function()
			local part = Waypoint.FindNearestNode(material)
			return if part then part.Position else nil
		end, lead.trackLabel, false)
	else
		return false
	end
	tracked = keyOf(lead)
	return true
end

return QuestLead
