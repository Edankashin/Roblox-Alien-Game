--!strict
-- StarterPlayerScripts.Client.UI.Art: illustrated HUD artwork drawn without an upload (Round 19A, behind data/Flags.Round19A).
-- The pictures are rendered offline (tools/art/draw_icons.py, PNGs in assets/art19a), packed into Luau by tools/art/png_to_luau.py
-- (UI/art/<Key>.luau: a palette and a run-length string) and drawn here into one EditableImage per key, shared by every label.
-- Everything is in pcall: if EditableImage is unavailable or a picture fails to decode, Has answers false and label returns an
-- empty label, so a caller keeps its old look.
-- The contract (another worker calls it; do not rename):
--   Art.Has(key) -> boolean                       is there a picture for this key (and the flag is on)
--   Art.label(parent, key, size, position?, anchor?) -> ImageLabel
--       an ImageLabel named key showing the picture, BackgroundTransparency 1, ScaleType Fit; empty when Has(key) is false
-- Keys: "Ship", "ShipBroken", "Shuttle" (the supplied icon, Round 19A review), "Alien", "Scrap", "Crew", "Repair", "Launch", "Verdant", "Menu", "Catch", "ArrowNext", "Fuse".
-- Adding a picture: docs/vault/05-ui-design/UI-Playbook.md, "Round 19A illustrated art".
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetService = game:GetService("AssetService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ArtCodec = require(Shared:WaitForChild("ArtCodec"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags")) :: { [string]: any }

local Art = {}

local images: { [string]: EditableImage } = {}
local failed: { [string]: boolean } = {}

local function build(key: string): EditableImage?
	local folder = script.Parent:FindFirstChild("art")
	local module = if folder then folder:FindFirstChild(key) else nil
	if not module or not module:IsA("ModuleScript") then
		return nil
	end
	local packed = require(module) :: ArtCodec.Packed
	local pixels = ArtCodec.Decode(packed)
	if pixels == nil then
		return nil
	end
	local size = Vector2.new(packed.width, packed.height)
	local image = AssetService:CreateEditableImage({ Size = size })
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	return image
end

local function get(key: string): EditableImage?
	if Flags.Round19A ~= true then
		return nil
	end
	local cached = images[key]
	if cached then
		return cached
	end
	if failed[key] then
		return nil
	end
	local ok, result = pcall(build, key)
	if ok and result then
		images[key] = result
		return result
	end
	failed[key] = true
	if not ok then
		warn("Art: " .. key .. " did not load: " .. tostring(result))
	end
	return nil
end

function Art.Has(key: string): boolean
	return get(key) ~= nil
end

function Art.label(parent: Instance, key: string, size: UDim2, position: UDim2?, anchor: Vector2?): ImageLabel
	local label = Instance.new("ImageLabel")
	label.Name = key
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.ScaleType = Enum.ScaleType.Fit
	label.Size = size
	label.Position = position or UDim2.fromScale(0, 0)
	label.AnchorPoint = anchor or Vector2.zero
	local image = get(key)
	if image then
		local ok = pcall(function()
			label.ImageContent = Content.fromObject(image)
		end)
		if not ok then
			label:SetAttribute("ArtFailed", true)
		end
	end
	label.Parent = parent
	return label
end

return Art
