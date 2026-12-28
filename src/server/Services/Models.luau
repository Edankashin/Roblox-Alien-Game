--!strict
-- ServerScriptService.Server.Services.Models: the runtime model loader. The 53 species and prop meshes
-- (ReplicatedStorage.<Config.ModelFolderName>.<Name>, and .<Config.PropsFolderName>.<Name> for the scenery) were
-- only ever installed into the Studio place files by hand (tools/studio/install_models.luau), and Rojo carries no
-- meshes, so a place built from the repo (tools/publish.py) showed placeholder shapes. This service loads them at
-- boot from their uploaded asset ids (data/ModelAssets, generated from assets/models/asset_ids.json) with
-- InsertService:LoadAsset, so a Rojo-built place has every model and publishing needs no Studio.
--
-- Each load ports the installer exactly: pick the Model out of the loaded container, name it, colour its MeshParts
-- from ModelAssets.Materials (by name first, then slot order: ModelInstall.Assign / SlotOf / Order / MaterialFor, the part renamed to the row's
-- name after colouring; a slot with a ModelAssets.Surfaces row then gets its Material, Reflectance and, once its texture
-- ids are uploaded, a SurfaceAppearance cloned from the Rojo-built template of its texture, all planned by
-- ModelInstall.SurfacePlan), normalise (every BasePart
-- Anchored; a creature also CanCollide and CanQuery off; a prop with no Materials rows gets Neon on its glow-named
-- MeshParts), then parent it to its folder. A name whose folder already
-- holds a Model of that name is "present" and skipped: that is the Studio case, where the hand-installed models stay
-- as they are and a connected Studio place loads nothing. A failure (LoadAsset errors, or the asset holds no Model
-- with parts) leaves the folder untouched, so the client keeps its placeholder; a just-uploaded asset can sit in
-- moderation for a few hours, and Retry tries the failed names again.
--
-- Boot position: before Meadow, which places the world's props through Shared/Props.Place at Init, so Models.Init
-- waits (at most Config.ModelLoadTimeoutSeconds) for the loads before the world is built. A load still running after
-- that keeps going and parents its model when it finishes: the client looks models up with FindFirstChild at render
-- time, so a late model is used by later spawns and by the next server's world. It requires only shared code.
--
-- LoadAsset only loads assets the experience's owner owns (or that are public models): a collaborator's Studio may
-- fail every load with a permission error and fall back to placeholders, which is harmless. Nothing here touches
-- Scrap, a catch or any outcome; it only decides which meshes exist.

local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.data.Config)
local ModelAssets = require(Shared.data.ModelAssets)
local CubeAssets = require(Shared.data.CubeAssets)
local Rigs19B = require(Shared.data.Rigs19B)
local Rigs19C = require(Shared.data.Rigs19C)
local AlienModelVersion = require(Shared.data.AlienModelVersion)
local CandidateModels = require(Shared.data.CandidateModels)
local Flags = require(Shared.data.Flags)
local ModelInstall = require(Shared.ModelInstall)
local Textures = require(Shared.data.Textures)
local Types = require(Shared.types.Types)

local Models = {}

export type Status = {
	loaded: number,
	present: number,
	failed: number,
	pending: number,
	failedNames: { string },
}

local POLL_SECONDS = 0.1 -- how often Init checks whether the loads have finished
local CUBE_MODEL = "CubeModel" -- the attribute an installed cube model carries (read by Shared/RigSource users)
local CANDIDATE_FALLBACK = "two" -- the variant that stands in when the preferred one does not load
local CANDIDATE_MODEL = "CandidateModel" -- the attribute a Round 13 candidate carries: its variant ("two" or "art")
local DEV_FOLDER = "DevModels" -- ReplicatedStorage.DevModels, present only in a dev.*.project.json build
local FAILED_NAMES_SHOWN = 10 -- the boot warning names this many failed models

-- The generated tables, typed as maps (their literal types list every key).
local assetIds = ModelAssets.AssetIds :: { [string]: number }
local propNames = ModelAssets.PropNames :: { [string]: boolean }
local materialRows = ModelAssets.Materials
local surfaceRows = ModelAssets.Surfaces :: { [string]: { [string]: Types.SurfaceSpec } }
local textureRows = Textures :: { [string]: Types.TextureRow }

-- Every Enum.Material by name: the base rule's three plus whatever a Surfaces row names (ModelInstall.SurfaceMaterials).
local materialByName: { [string]: Enum.Material } = {}
for _, item in ipairs(Enum.Material:GetEnumItems()) do
	materialByName[item.Name] = item :: any
end

-- State ------------------------------------------------------------------

local modelsFolder: Folder? = nil
local propsFolder: Folder? = nil
local loadedCount = 0
local presentCount = 0
local pendingCount = 0 -- queued or in flight
local failedReasons: { [string]: string } = {} -- failed name -> why (the first line of the error)
local queue: { string } = {}
local queueHead = 1 -- the next name in `queue` a worker takes
local workerCount = 0
local batchStartedAt = os.clock() -- when the loads now running (or last run) were queued
local bootReported = false -- Init has printed its line; later drains print their own

local function failedList(): { string }
	local names: { string } = {}
	for name in pairs(failedReasons) do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

-- Loading ----------------------------------------------------------------

-- Round 13, development only: the private candidate asset of a species (data/CandidateModels), in Studio and with the table's
-- switch on; nil everywhere else, so a published place never loads one.
local function candidateId(name: string): number?
	if not CandidateModels.Enabled or not RunService:IsStudio() then
		return nil
	end
	local ids = CandidateModels.AssetIds[name]
	local id = if ids then ids[CandidateModels.Variant] else nil
	return if id ~= nil and id > 0 then id else nil
end

-- LoadAsset returns a container Model. The imported Model is normally its only child; when the parts sit directly
-- in the container, the container is the model.
local function pickModel(container: Instance): Model?
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("Model") then
			return child
		end
	end
	if container:IsA("Model") and container:FindFirstChildWhichIsA("BasePart", true) then
		return container
	end
	return nil
end

-- The texture maps as a SurfaceAppearance child of the part, tinted by the part's own colour (the maps are near-white
-- detail shared by every species). A Script cannot create one: Instance.new("SurfaceAppearance") then setting a map fails
-- with "lacking capability Plugin" (docs/vault/04-roblox-engine/SurfaceAppearance-Capability.md). So this clones the
-- template Rojo shipped for the texture key (ReplicatedStorage.Shared.<Config.SurfaceTemplatesFolderName>.<key>, generated
-- from data/Textures by tools/surface_templates.py) and writes only Color, the one property a Script may set. There is no
-- Instance.new fallback: it fails the same way in a Studio Play session, and this loader never runs in Edit mode. A missing
-- folder or template leaves the part as it was and warns once for that problem.
local templatesFolder: Instance? = nil -- resolved once by Init
local templateWarned: { [string]: boolean } = {}

local function warnTemplateOnce(problem: string)
	if templateWarned[problem] then
		return
	end
	templateWarned[problem] = true
	warn(("[%s] Models: %s; textured parts keep their plain look (rojo build ships src/shared/SurfaceTemplates; python3 -I tools/surface_templates.py --write rebuilds it)"):format(Config.WorkingTitle, problem))
end

local function addAppearance(part: MeshPart, textureKey: string)
	local folder = templatesFolder
	if not folder then
		warnTemplateOnce(("ReplicatedStorage.Shared.%s is missing"):format(Config.SurfaceTemplatesFolderName))
		return
	end
	local template = folder:FindFirstChild(textureKey)
	if not template or not template:IsA("SurfaceAppearance") then
		warnTemplateOnce(("%s has no SurfaceAppearance named %s"):format(folder:GetFullName(), textureKey))
		return
	end
	local ok, reason = pcall(function()
		local appearance = template:Clone()
		appearance.Color = part.Color
		appearance.Parent = part
	end)
	if not ok then
		warnTemplateOnce(("cloning the %s template failed (%s)"):format(textureKey, tostring(reason)))
	end
end

-- Colours the model's MeshParts from its Materials rows and renames each to its row's name, then applies the slot's
-- Surfaces row when it has one. Returns how many parts were coloured. Warns once when the part count and the row
-- count differ.
local function applyMaterials(model: Model, name: string, rows: { { string | number } }): number
	local parts: { MeshPart } = {}
	local partNames: { string } = {}
	local entries: { ModelInstall.SlotEntry } = {}
	for order, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("MeshPart") then
			table.insert(parts, descendant)
			table.insert(partNames, descendant.Name)
			table.insert(entries, { slot = ModelInstall.SlotOf(descendant.Name, name), order = order })
		end
	end
	local rowNames: { string } = {}
	for _, row in ipairs(rows) do
		table.insert(rowNames, row[1] :: string)
	end
	if #parts ~= #rows then
		warn(("[%s] Models: %s has %d MeshParts but ModelAssets.Materials lists %d; colouring the parts that exist"):format(Config.WorkingTitle, name, #parts, #rows))
	end
	local surfaces = surfaceRows[name]
	local coloured = 0
	-- by name first (a block-cell model's moving parts and FacePlate must keep the names data/Rigs uses), then slot order
	local assigned = ModelInstall.Assign(partNames, entries, rowNames, name)
	for position, row in ipairs(rows) do
		local index = assigned[position]
		if not index then
			continue
		end
		local part = parts[index]
		local metallic = row[4] :: number
		local emission = row[5] :: number
		local slotName = row[1] :: string
		part.Color = Color3.fromHex(row[2] :: string)
		local base = ModelInstall.MaterialFor(metallic, emission, ModelAssets.NeonEmissionAbove, ModelAssets.MetalMetallicFrom)
		local spec = if surfaces then surfaces[slotName] else nil
		local plan = ModelInstall.SurfacePlan(base, spec, textureRows, Config.ModelGlossReflectance)
		part.Material = materialByName[plan.material] or materialByName[base]
		if part.Material == Enum.Material.Neon then
			-- the FBX import gives a glow part a SurfaceAppearance whose EmissiveMap names a texture the upload never
			-- carried (rbxassetid://3 and the like), which errors on every load; Neon draws without it
			for _, child in ipairs(part:GetChildren()) do
				if child:IsA("SurfaceAppearance") then
					child:Destroy()
				end
			end
		end
		if plan.reflectance > 0 then
			part.Reflectance = plan.reflectance
		end
		part.Name = slotName
		local textureKey = if spec then spec.texture else nil
		if plan.maps and textureKey then -- the plan has maps only when all three ids in data/Textures are uploaded
			addAppearance(part, textureKey)
		end
		coloured += 1
	end
	return coloured
end

-- A cube model (data/Flags.CubeModels): LoadAsset gives Model > <part>_Node Models > one MeshPart named as the rig part. The
-- MeshParts become direct children of the model (ModelInstall.FlattenPlan; their world position is kept) and the emptied wrapper
-- Models go. The parts keep the textures Roblox set from the GLB's atlas: no Materials colouring, no SurfaceAppearance.
local function flattenCube(model: Model, name: string)
	local parts: { MeshPart } = {}
	local entries: { ModelInstall.CubePart } = {}
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("MeshPart") then
			local depth = 0
			local node: Instance? = descendant
			while node and node ~= model do
				depth += 1
				node = node.Parent
			end
			table.insert(parts, descendant)
			table.insert(entries, { name = descendant.Name, depth = depth })
		end
	end
	local plan = ModelInstall.FlattenPlan(entries)
	for _, index in ipairs(plan.move) do
		parts[index].Parent = model
	end
	for _, child in ipairs(model:GetChildren()) do
		if not child:IsA("BasePart") then
			child:Destroy()
		end
	end
	if #plan.duplicates > 0 then
		warn(("[%s] Models: cube model %s repeats the part names %s"):format(Config.WorkingTitle, name, table.concat(plan.duplicates, ", ")))
	end
end

local function normalise(model: Model, isProp: boolean, hasMaterials: boolean)
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			if not isProp then
				descendant.CanCollide = false
				descendant.CanQuery = false
			end
			if isProp and not hasMaterials and descendant:IsA("MeshPart") and ModelInstall.IsGlowName(descendant.Name) then
				descendant.Material = Enum.Material.Neon
			end
		end
	end
end

-- One model, start to finish. Returns nil when it landed in its folder, else the reason it did not (nothing is
-- parented then). An error thrown outside the LoadAsset pcall reaches the worker's own pcall.
local function load(name: string): string?
	local models, props = modelsFolder, propsFolder
	if not models or not props then
		return "the model folders are missing"
	end
	local id, isCube = ModelInstall.ModelId(Flags.CubeModels, name, assetIds, CubeAssets.AssetIds :: { [string]: number })
	local candidate = candidateId(name)
	if candidate then
		id, isCube = candidate, true -- installed exactly as a cube model: flattened, scaled, marked
	end
	if not id then
		return "no asset id"
	end
	local ok, loaded = pcall(function(): Instance
		if candidate and Flags.FailArtModels and CandidateModels.Variant ~= CANDIDATE_FALLBACK then
			error("forced failure (Flags.FailArtModels)") -- Round 17: the controlled failure that proves the fallback below
		end
		return InsertService:LoadAsset(id)
	end)
	local candidateVariant: string = CandidateModels.Variant
	if not ok and candidate and candidateVariant ~= CANDIDATE_FALLBACK then
		-- Round 16: the articulated candidate is preferred; when it does not load, the two-part one stands in (Studio only, as above).
		local ids = CandidateModels.AssetIds[name]
		local fallback = if ids then ids[CANDIDATE_FALLBACK] else nil
		if fallback ~= nil and fallback > 0 then
			warn(("[%s] Models: %s candidate '%s' did not load (%s); using the '%s' one"):format(Config.WorkingTitle, name, candidateVariant, tostring(loaded), CANDIDATE_FALLBACK))
			candidateVariant = CANDIDATE_FALLBACK
			ok, loaded = pcall(function(): Instance
				return InsertService:LoadAsset(fallback)
			end)
		end
	end
	if not ok then
		return tostring(loaded)
	end
	local container = loaded :: Instance
	local model = pickModel(container)
	if not model or not model:FindFirstChildWhichIsA("BasePart", true) then
		container:Destroy()
		return "asset loaded but holds no Model with parts"
	end
	local isProp = propNames[name] == true
	local target = if isProp then props else models
	model.Parent = nil -- detach first: destroying the container below would take the model with it
	model.Name = name
	if container ~= model then
		container:Destroy()
	end
	local rows = if isCube then nil else materialRows[name]
	if isCube then
		flattenCube(model, name)
		local scale = (CubeAssets.Scale :: { [string]: number })[name]
		if candidate then
			scale = CandidateModels.Scale[name]
			model:SetAttribute(CANDIDATE_MODEL, candidateVariant)
			for _, descendant in ipairs(model:GetChildren()) do
				if not descendant:IsA("MeshPart") then
					continue
				end
				-- The import gives each palette part a SurfaceAppearance whose glow map names a texture the upload never carried
				-- (rbxassetid://3), and with it the colour map never draws. The colour map goes on the mesh itself, as the cube models have it.
				-- A game script cannot read the SurfaceAppearance's maps (plugin capability), so the image id comes from the data table.
				local appearance = descendant:FindFirstChildOfClass("SurfaceAppearance")
				local texture = CandidateModels.TextureIds[name]
				if appearance and texture then
					descendant.TextureID = "rbxassetid://" .. tostring(texture)
					descendant.Color = Color3.new(1, 1, 1)
					appearance:Destroy()
				end
				local glass = CandidateModels.Glass[descendant.Name]
				if glass then
					descendant.Color = Color3.fromHex(glass.color)
					descendant.Transparency = glass.transparency
					descendant.Material = Enum.Material.SmoothPlastic
				end
			end
		end
		if scale then
			model:ScaleTo(scale) -- built at one height, shown at the species' own (data/CubeAssets.Scale)
		end
		model:SetAttribute(CUBE_MODEL, true) -- World.RigAnimator reads the cube rig row only for a model carrying this
	elseif rows then
		applyMaterials(model, name, rows)
	end
	if ModelAssets.Normalise then
		normalise(model, isProp, rows ~= nil)
	end
	local old = target:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	model.Parent = target
	return nil
end

local function summary(): string
	return ("[%s] Models: %d loaded, %d present, %d failed, %d pending after %.1f s"):format(
		Config.WorkingTitle,
		loadedCount,
		presentCount,
		#failedList(),
		pendingCount,
		os.clock() - batchStartedAt
	)
end

-- The summary line, and a warning naming the first failures when there are any.
local function report()
	print(summary())
	local names = failedList()
	if #names == 0 then
		return
	end
	local shown: { string } = {}
	for index = 1, math.min(#names, FAILED_NAMES_SHOWN) do
		table.insert(shown, names[index])
	end
	warn(
		("[%s] Models: %d failed (%s%s); the client keeps its placeholders for them. First error, %s: %s. A just-uploaded asset can be in moderation for a few hours; Retry (Studio: /models retry) loads the failed ones again."):format(
			Config.WorkingTitle,
			#names,
			table.concat(shown, ", "),
			if #names > #shown then ", ..." else "",
			names[1],
			failedReasons[names[1]]
		)
	)
end

-- A pool worker: takes names from the shared queue until it is empty. The pool's size is
-- Config.ModelLoadConcurrency, so at most that many LoadAsset calls are in flight at once.
local function worker()
	while queueHead <= #queue do
		local name = queue[queueHead]
		queueHead += 1
		local ok, reason = pcall(load, name)
		if ok and reason == nil then
			loadedCount += 1
		else
			failedReasons[name] = string.match(tostring(reason), "^[^\n]*") or ""
		end
		pendingCount -= 1
	end
	workerCount -= 1
	-- The last worker out after Init has stopped waiting (late loads, or a Retry) reports the batch.
	if workerCount == 0 and pendingCount == 0 and bootReported then
		report()
	end
end

local function enqueue(names: { string })
	if pendingCount == 0 then
		batchStartedAt = os.clock()
	end
	for _, name in ipairs(names) do
		table.insert(queue, name)
	end
	pendingCount += #names
	local limit = math.max(1, Config.ModelLoadConcurrency)
	while workerCount < limit and workerCount < #queue - queueHead + 1 do
		workerCount += 1
		task.spawn(worker)
	end
end

-- Folders ----------------------------------------------------------------

-- The child Folder `name` of `parent`, created when missing. Nil (with a warning) when a same-named child exists
-- and is not a Folder.
local function ensureFolder(parent: Instance, name: string): Folder?
	local existing = parent:FindFirstChild(name)
	if existing then
		if existing:IsA("Folder") then
			return existing
		end
		warn(("[%s] Models: %s exists but is a %s, not a Folder; the loader is off"):format(Config.WorkingTitle, existing:GetFullName(), existing.ClassName))
		return nil
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

-- Dev models ---------------------------------------------------------------

-- Development only (docs/vault/06-art-pipelines/Dev-Model-Override.md). ReplicatedStorage.<DEV_FOLDER> holds Models
-- built out of plain Parts by tools/voxel/hand/devparts.py and synced only by the dev.*.project.json files, because importing a GLB in
-- Studio uploads its meshes and Rojo cannot sync mesh data. In Studio, when that folder exists (or Flags.DevModelOverride is true), each
-- Model in it is cloned into the models folder in place of the asset load for that species, scaled like an uploaded cube model. The
-- shipping project has no such folder, and outside Studio nothing here runs. Returns the species installed (sorted).
local function installDev(models: Folder): { string }
	local installed: { string } = {}
	if not RunService:IsStudio() then
		return installed
	end
	local folder = ReplicatedStorage:FindFirstChild(DEV_FOLDER)
	if not folder then
		if Flags.DevModelOverride then
			warn(("[%s] Models: Flags.DevModelOverride is on but ReplicatedStorage.%s is missing; build with a dev.*.project.json (tools/voxel/hand/devparts.py makes the models)"):format(Config.WorkingTitle, DEV_FOLDER))
		end
		return installed
	end
	local scales = CubeAssets.Scale :: { [string]: number }
	for _, child in ipairs(folder:GetChildren()) do
		if not child:IsA("Model") then
			continue
		end
		local model = child:Clone()
		-- devparts builds every model with its feet at y 0 and its centre on the y axis; a rbxmx WorldPivot is not read
		-- back by Studio (it stores WorldPivotData), so the pivot would default to the box centre and sink the alien.
		model.WorldPivot = CFrame.new()
		local scale = scales[child.Name]
		if scale then
			model:ScaleTo(scale)
		end
		model:SetAttribute(CUBE_MODEL, true)
		local old = models:FindFirstChild(child.Name)
		if old then
			old:Destroy()
		end
		model.Parent = models
		table.insert(installed, child.Name)
	end
	-- Round 19B alien modeling standard (Flags.Round19B): ReplicatedStorage.DevModels19B holds the species rebuilt by
	-- tools/alien3d (plain Parts, nothing uploaded), already at their final size, so no ScaleTo. They replace whatever model the
	-- species had, carry the attribute Model19B, and World.RigAnimator reads their rig rows from data/Rigs19B.
	local folder19 = if (Flags :: any).Round19B == true then ReplicatedStorage:FindFirstChild(Rigs19B.Folder) else nil
	if folder19 then
		for _, child in ipairs(folder19:GetChildren()) do
			-- data/AlienModelVersion "Original" (read only while Round19C is on): the species keeps the model it had before Round 19B
			local keepOriginal = (Flags :: any).Round19C == true and AlienModelVersion.Species[child.Name] == AlienModelVersion.Original
			if child:IsA("Model") and not keepOriginal then
				local model = child:Clone()
				model.WorldPivot = CFrame.new()
				model:SetAttribute(CUBE_MODEL, true)
				model:SetAttribute(Rigs19B.Attribute, true)
				local old = models:FindFirstChild(child.Name)
				if old then
					old:Destroy()
				end
				model.Parent = models
				if not table.find(installed, child.Name) then
					table.insert(installed, child.Name)
				end
			end
		end
	end
	-- Round 19C (Flags.Round19C): ReplicatedStorage.DevModels19C holds the revised Zapfinch, Moop and Otis (tools/alien3d, plain Parts, nothing
	-- uploaded). They replace the 19B ones and carry Model19B too (so every 19B rule still applies) plus Model19C, which RigAnimator reads
	-- the data/Rigs19C rows for. Flag off: the 19B models stay exactly as they were.
	local folder19c = if (Flags :: any).Round19C == true then ReplicatedStorage:FindFirstChild(Rigs19C.Folder) else nil
	if folder19c then
		for _, child in ipairs(folder19c:GetChildren()) do
			-- data/AlienModelVersion picks the geometry per species: only a species set to "19C" is replaced here
			if child:IsA("Model") and AlienModelVersion.Species[child.Name] == "19C" then
				local model = child:Clone()
				model.WorldPivot = CFrame.new()
				model:SetAttribute(CUBE_MODEL, true)
				model:SetAttribute(Rigs19B.Attribute, true)
				model:SetAttribute(Rigs19C.Attribute, true)
				local old = models:FindFirstChild(child.Name)
				if old then
					old:Destroy()
				end
				model.Parent = models
				if not table.find(installed, child.Name) then
					table.insert(installed, child.Name)
				end
			end
		end
	end
	table.sort(installed)
	return installed
end

-- Public API -------------------------------------------------------------

-- The counts so far and the failed names (sorted). Loads still pending are not in any other count.
function Models.Status(): Status
	local names = failedList()
	return {
		loaded = loadedCount,
		present = presentCount,
		failed = #names,
		pending = pendingCount,
		failedNames = names,
	}
end

-- Queues every failed name again on the same pool and returns how many were queued (the pool prints its line
-- when the last of them finishes). Studio's /models retry calls it.
function Models.Retry(): number
	local names = failedList()
	for _, name in ipairs(names) do
		failedReasons[name] = nil
	end
	if #names > 0 then
		enqueue(names)
	end
	return #names
end

function Models.Init()
	if not Config.LoadModelsAtBoot then
		print(("[%s] Models: runtime loading is off (Config.LoadModelsAtBoot); models installed in the place stay, the rest show placeholders"):format(Config.WorkingTitle))
		return
	end
	local models = ensureFolder(ReplicatedStorage, Config.ModelFolderName)
	if not models then
		return
	end
	local props = ensureFolder(models, Config.PropsFolderName)
	if not props then
		return
	end
	modelsFolder, propsFolder = models, props
	-- Rojo builds this folder into the place, so it is there at once; the wait only covers a place built without it.
	templatesFolder = Shared:WaitForChild(Config.SurfaceTemplatesFolderName, Config.SurfaceTemplatesWaitSeconds)

	local names: { string } = {}
	for name in pairs(assetIds) do
		table.insert(names, name)
	end
	for name in pairs(CandidateModels.AssetIds) do
		if candidateId(name) and assetIds[name] == nil then
			table.insert(names, name) -- a candidate of a species with no live model yet (Otis)
		end
	end
	table.sort(names)

	local devNames = installDev(models)
	if #devNames > 0 then
		print(("[%s] Models: DEV MODELS (Parts, not uploaded) for %d species: %s; remove ReplicatedStorage.%s (build with default.project.json) to use the uploaded models"):format(Config.WorkingTitle, #devNames, table.concat(devNames, ", "), DEV_FOLDER))
	end
	local isDev: { [string]: boolean } = {}
	for _, name in ipairs(devNames) do
		isDev[name] = true
	end

	batchStartedAt = os.clock()
	local toLoad: { string } = {}
	for _, name in ipairs(names) do
		local kept19 = models:FindFirstChild(name)
		if kept19 and kept19:GetAttribute(Rigs19B.Attribute) == true then -- a Round 19B model wins over every older candidate
			presentCount += 1
			continue
		end
		if isDev[name] and not candidateId(name) then -- a Round 13 candidate wins over the dev Part model
			presentCount += 1
			continue
		end
		local target = if propNames[name] == true then props else models
		local existing = target:FindFirstChild(name)
		local _, wantsCube = ModelInstall.ModelId(Flags.CubeModels, name, assetIds, CubeAssets.AssetIds :: { [string]: number })
		-- a model already in the folder stays, except an old one where the cube one is wanted (a hand-installed Studio model)
		if candidateId(name) and not (existing and existing:GetAttribute(CANDIDATE_MODEL) == CandidateModels.Variant) then
			table.insert(toLoad, name) -- the candidate replaces whatever is installed, in Studio only
		elseif existing and existing:IsA("Model") and (not wantsCube or existing:GetAttribute(CUBE_MODEL) == true) then
			presentCount += 1
		else
			table.insert(toLoad, name)
		end
	end
	if #toLoad > 0 then
		enqueue(toLoad)
	end

	while pendingCount > 0 and os.clock() - batchStartedAt < Config.ModelLoadTimeoutSeconds do
		task.wait(POLL_SECONDS)
	end
	bootReported = true
	report()
end

return Models
