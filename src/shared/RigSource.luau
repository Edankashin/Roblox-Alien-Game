--!strict
-- ReplicatedStorage.Shared.RigSource: which rig table a species is read from. With data/Flags.CubeModels off it is always data/Rigs
-- (nothing changes). With it on, a species that has a cube asset (data/CubeAssets) reads its row from data/RigsCube, because its
-- model is the cube one; a species without a cube asset keeps its old row. The budget table stays data/Rigs's. Every reader of a
-- rig row goes through here (World.RigAnimator, UI.AlienDetail). Pure choices live in Pick so the headless specs can run them.

local Types = require(script.Parent.types.Types)
local Flags = require(script.Parent.data.Flags)
local Rigs = require(script.Parent.data.Rigs)
local RigsCube = require(script.Parent.data.RigsCube)
local CubeAssets = require(script.Parent.data.CubeAssets)
local CandidateModels = require(script.Parent.data.CandidateModels)

-- Studio only (the headless specs have no DataModel service to ask, so a failed ask is "not Studio").
local okStudio, inStudio = pcall(function(): boolean
	return game:GetService("RunService"):IsStudio()
end)
local IS_STUDIO = okStudio and inStudio == true

local RigSource = {}

-- The row for `speciesId`. `modelIsCube` is what the model on screen says it is (nil = not known): a species whose cube model
-- failed to load and shows the old one must not get the cube row, so false keeps the old row.
function RigSource.Pick(
	cubeOn: boolean,
	speciesId: string,
	cubeIds: { [string]: number },
	oldSpecies: { [string]: Types.RigRow },
	cubeSpecies: { [string]: Types.RigRow },
	modelIsCube: boolean?
): Types.RigRow?
	if cubeOn and modelIsCube ~= false then
		local id = cubeIds[speciesId]
		local row = cubeSpecies[speciesId]
		if id ~= nil and id > 0 and row ~= nil then
			return row
		end
	end
	return oldSpecies[speciesId]
end

-- The development candidate's row (data/CandidateModels, Round 13): only while candidates are on, in Studio, for a species that has
-- an asset for the current variant, and never for a model known not to be a cube one. nil = no candidate, read the usual row.
function RigSource.PickCandidate(
	enabled: boolean,
	studio: boolean,
	speciesId: string,
	variant: string,
	ids: { [string]: { [string]: number } },
	rigs: { [string]: { [string]: Types.RigRow } },
	modelIsCube: boolean?
): Types.RigRow?
	if not enabled or not studio or modelIsCube == false then
		return nil
	end
	local forSpecies = ids[speciesId]
	local id = if forSpecies then forSpecies[variant] else nil
	local rows = rigs[variant]
	if id == nil or id <= 0 or rows == nil then
		return nil
	end
	return rows[speciesId]
end

-- `modelVariant` is the variant the model on screen says it is (its CandidateModel attribute, set by Services/Models): Round 16, the
-- articulated candidate falls back to the two-part one when its asset fails to load, and that model must get the two-part row.
function RigSource.Row(speciesId: string, modelIsCube: boolean?, modelVariant: string?): Types.RigRow?
	local candidate = RigSource.PickCandidate(
		CandidateModels.Enabled,
		IS_STUDIO,
		speciesId,
		if modelVariant ~= nil and CandidateModels.Rigs[modelVariant] ~= nil then modelVariant else CandidateModels.Variant,
		CandidateModels.AssetIds,
		CandidateModels.Rigs,
		modelIsCube
	)
	if candidate then
		return candidate
	end
	return RigSource.Pick(
		Flags.CubeModels,
		speciesId,
		CubeAssets.AssetIds :: { [string]: number },
		Rigs.Species :: { [string]: Types.RigRow },
		RigsCube.Species :: { [string]: Types.RigRow },
		modelIsCube
	)
end

RigSource.Budget = Rigs.Budget

return RigSource
