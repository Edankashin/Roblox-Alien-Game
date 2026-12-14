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

function RigSource.Row(speciesId: string, modelIsCube: boolean?): Types.RigRow?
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
