--!strict
-- StarterPlayerScripts.Client.UI.GalleryScreen: the collection gallery (data/Flags.CollectionGallery, off by default; with it off this module is
-- never required). A private, client-only showcase of the player's own favourites (profile.favorites, set with the Index's Favourite button
-- and saved by the server) as a page of still tiles, each the species' model and name on its tier's ink, with previous/next page buttons and
-- the close X. With Flags.AlienDetail on, a tap opens the animated detail view over the whole favourites list. It is opened from the Index's
-- Gallery button (UI/CodexScreen passes the entry lookup, so the facts shown are the Index's). Only owned favourites list (Shared/GalleryMath),
-- so an uncaught species or Secret never appears. Nothing is stored or granted here and nothing is placed in the world: the camp display of the
-- approved scope needs saved slots and world models, which this change does not build. Layout is data/Collection.Gallery.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Species = require(Shared:WaitForChild("data"):WaitForChild("Species"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Collection = require(Shared:WaitForChild("data"):WaitForChild("Collection"))
local Flags = require(Shared:WaitForChild("data"):WaitForChild("Flags"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local GalleryMath = require(Shared:WaitForChild("GalleryMath"))
local Builder = require(script.Parent.Builder)
local SpeciesThumb = require(script.Parent.SpeciesThumb)
local AlienDetail = require(script.Parent.AlienDetail)
local Screens = require(script.Parent.Screens)
local State = require(script.Parent.Parent.State)

local GalleryScreen = {}

local L = Collection.Gallery

type Tile = {
	card: Frame,
	thumb: SpeciesThumb.Thumb,
	name: TextLabel,
	speciesId: string,
}

local gui: ScreenGui? = nil
local panel: Frame? = nil
local open = false
local tiles: { Tile } = {}
local pageLabel: TextLabel? = nil
local emptyLabel: GuiObject? = nil
local pagerButtons: { Frame } = {} -- Prev and Next: hidden with the page count when there is one page or none (an empty gallery read "1/1", 2026-12-15)
local page = 1
local lookup: ((string) -> AlienDetail.Info?)? = nil
local connection: RBXScriptConnection? = nil

local order: { string } = {}
for _, def in ipairs(Species.List) do
	table.insert(order, def.id)
end

local function eligible(): { string }
	if not State.Has() then
		return {}
	end
	local profile = State.Get()
	local owned: { [string]: number } = {}
	for id, entry in pairs(profile.codex) do
		owned[id] = entry.count
	end
	return GalleryMath.Eligible(order, owned, profile.favorites)
end

local function refresh()
	if not open then
		return
	end
	local list = eligible()
	local slice, current, pages = GalleryMath.Page(list, page, L.PerPage)
	page = current
	for index, tile in ipairs(tiles) do
		local id = slice[index]
		local def = if id then Species.ById[id] else nil
		tile.speciesId = id or ""
		tile.card.Visible = def ~= nil
		if def then
			local t = tile.thumb
			SpeciesThumb.Reframe(t, math.max(0.5, t.view.AbsoluteSize.X / math.max(1, t.view.AbsoluteSize.Y)))
			SpeciesThumb.Show(t, def, false, false)
			tile.name.Text = def.name
			Builder.setBlockInk(tile.card, Builder.tierColor(def.tier))
			if Builder.console19C() then
				-- Round 19C: the tier's pips under the name (rarity without colour), rebuilt only when the tile's tier changes
				local pips = tile.card:FindFirstChild("RarityPips")
				if pips and pips:GetAttribute("Tier") ~= def.tier then
					pips:Destroy()
					pips = nil
				end
				if not pips then
					local row = Builder.rarityPips({
						parent = tile.card,
						name = "RarityPips",
						tier = def.tier,
						word = false,
						position = UDim2.fromScale(0.5, L.Tile19C.PipsY),
						size = UDim2.fromScale(0.7, L.Tile19C.PipsH),
						anchor = Vector2.new(0.5, 0.5),
						zIndex = Builder.blockTop(tile.card) + 1,
					})
					row:SetAttribute("Tier", def.tier)
				end
			end
		else
			if tile.thumb.model then
				tile.thumb.model:Destroy()
				tile.thumb.model, tile.thumb.species = nil, nil
				tile.thumb.view.Visible = false
			end
		end
	end
	local paged = pages > 1
	if pageLabel then
		pageLabel.Text = Strings.GALLERY_PAGE:format(current, pages)
		pageLabel.Visible = paged
	end
	for _, button in ipairs(pagerButtons) do
		button.Visible = paged
	end
	if emptyLabel then
		emptyLabel.Visible = #list == 0
	end
end

local function build()
	if gui then
		return
	end
	local root = Builder.screen("GalleryScreen", 25)
	root.Enabled = false
	gui = root

	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Dim"
	backdrop.AutoButtonColor = false
	backdrop.Text = ""
	backdrop.BorderSizePixel = 0
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Theme.Colors.Black
	backdrop.BackgroundTransparency = 1 - Theme.Backdrop
	backdrop.ZIndex = 1
	backdrop.Parent = root
	backdrop.Activated:Connect(function()
		if Builder.strayTap() then
			return
		end
		Builder.playSound(Sounds.Click)
		GalleryScreen.Close()
	end)

	local body = Builder.blockPlate({
		parent = root,
		name = "Panel",
		color = Theme.Colors.Panel,
		aspect = if Builder.console19C() then L.Aspect19C else nil, -- 19C: a fixed shape so the header band fits it
		rows = Builder.blockPanelRows(L.Panel.H),
		quiet = true,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(L.Panel.W, L.Panel.H),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 2,
	})
	panel = body
	local top = Builder.blockTop(body)

	if Builder.console19C() then
		-- Round 19C: the plum-icon header band with its own X, like every other panel
		Builder.panelHeader(body, { panelId = "Gallery", panelAspect = L.Aspect19C, panelHeight = L.Panel.H }, function()
			GalleryScreen.Close()
		end)
	else
		Builder.label({
			parent = body,
			name = "Title",
			text = Strings.GALLERY_TITLE,
			textSize = Theme.TextSize.Title,
			color = Theme.Colors.Outline,
			stroke = 0,
			position = UDim2.fromScale(L.Title.X, L.Title.Y),
			size = UDim2.fromScale(L.Title.W, L.Title.H),
			xAlign = Enum.TextXAlignment.Left,
			zIndex = top + 1,
		})
	end

	local grid = Builder.frame({
		parent = body,
		name = "Grid",
		position = UDim2.fromScale(L.Grid.X, L.Grid.Y),
		size = UDim2.fromScale(L.Grid.W, L.Grid.H),
		zIndex = top,
	})
	local columns = L.Columns
	local rowCount = math.ceil(L.PerPage / columns)
	local w = (1 - L.Gap * (columns - 1)) / columns
	local h = (1 - L.Gap * (rowCount - 1)) / rowCount
	for index = 1, L.PerPage do
		local col, row = (index - 1) % columns, (index - 1) // columns
		local card = Builder.blockPlate({
			parent = grid,
			name = "Slot" .. index,
			color = Theme.Colors.White,
			ink = Theme.Rarity.Common,
			cells = false,
			edges = true,
			position = UDim2.fromScale(col * (w + L.Gap), row * (h + L.Gap)),
			size = UDim2.fromScale(w, h),
			zIndex = top,
		})
		card.Visible = false
		local cardTop = Builder.blockTop(card)
		local picture = Builder.frame({
			parent = card,
			name = "Picture",
			position = UDim2.fromScale(0.06, 0.05),
			size = UDim2.fromScale(0.88, if Builder.console19C() then L.Tile19C.PictureH else 0.68),
			zIndex = cardTop,
		})
		local thumb = SpeciesThumb.New(picture, cardTop + 1, 1)
		local name = Builder.label({
			parent = card,
			name = "Name",
			text = "",
			textSize = Theme.TextSize.Label,
			color = Theme.Colors.Outline,
			stroke = 0,
			position = UDim2.fromScale(0.5, if Builder.console19C() then L.Tile19C.NameY else 0.86), -- 19C: pips take the foot of the tile
			size = UDim2.fromScale(0.92, if Builder.console19C() then L.Tile19C.NameH else 0.2),
			anchor = Vector2.new(0.5, 0.5),
			zIndex = cardTop + 1,
		})
		Builder.oneLine(name)
		local tile: Tile = { card = card, thumb = thumb, name = name, speciesId = "" }
		table.insert(tiles, tile)
		local tap = Instance.new("TextButton")
		tap.Name = "Tap"
		tap.AutoButtonColor = false
		tap.Text = ""
		tap.BorderSizePixel = 0
		tap.BackgroundTransparency = 1
		tap.Size = UDim2.fromScale(1, 1)
		tap.ZIndex = cardTop + 3
		tap.Parent = card
		tap.Activated:Connect(function()
			Builder.playSound(Sounds.Click)
			Builder.pop(card, 1.08)
			local find = lookup
			if tile.speciesId ~= "" and find and Flags.AlienDetail then
				AlienDetail.Open(eligible(), tile.speciesId, find)
			end
		end)
	end

	local empty: GuiObject
	if Builder.console19C() then
		-- Round 19C: a card with a picture, the line and what to do next
		empty = Builder.emptyState({
			parent = body,
			name = "Empty",
			art = "Alien",
			title = Strings.GALLERY_EMPTY_TITLE,
			hint = Strings.GALLERY_EMPTY_HINT,
			position = UDim2.fromScale(L.Grid.X, L.Grid.Y),
			size = UDim2.fromScale(L.Grid.W, L.Grid.H),
			zIndex = top + 1,
		})
	else
		local label = Builder.label({
			parent = body,
			name = "Empty",
			text = Strings.GALLERY_EMPTY,
			textSize = Theme.TextSize.Label,
			color = Theme.Colors.Outline,
			stroke = 0,
			position = UDim2.fromScale(L.Grid.X, L.Grid.Y),
			size = UDim2.fromScale(L.Grid.W, L.Grid.H),
			zIndex = top + 1,
		})
		label.TextWrapped = true
		empty = label
	end
	empty.Visible = false
	emptyLabel = empty

	local function pager(name: string, text: string, x: number, delta: number)
		local button = Builder.blockButton({
			parent = body,
			name = name,
			text = text,
			color = Theme.Colors.Select,
			position = UDim2.fromScale(x, L.Pager.Y),
			size = UDim2.fromScale(L.Pager.W, L.Pager.H),
			rows = Builder.blockButtonRows(L.Pager.H * L.Panel.H),
			textSize = Theme.TextSize.Label,
			hit = true,
			zIndex = top + 2,
		}, function()
			Builder.playSound(Sounds.Click)
			page += delta
			refresh()
		end)
		table.insert(pagerButtons, button)
	end
	-- The close X, top right (seen missing in Studio 2026-12-07: only a tap on the dim closed the page).
	if not Builder.console19C() then -- 19C: the header band carries the X
		Builder.blockButton({
			parent = body,
			name = "Close",
			text = Strings.UI_CLOSE,
			color = Theme.Colors.Close,
			position = UDim2.fromScale(L.Close.X, L.Close.Y),
			size = UDim2.fromScale(L.Close.W, L.Close.H),
			rows = Builder.blockButtonRows(L.Close.H * L.Panel.H),
			textSize = Theme.TextSize.Label,
			hit = true,
			zIndex = top + 2,
		}, function()
			Builder.playSound(Sounds.Click)
			GalleryScreen.Close()
		end)
	end
	pager("Prev", Strings.DETAIL_PREV, 0.5 - L.Pager.W * 1.6, -1)
	pager("Next", Strings.DETAIL_NEXT, 0.5 + L.Pager.W * 0.6, 1)
	pageLabel = Builder.label({
		parent = body,
		name = "Page",
		text = "",
		textSize = Theme.TextSize.Label,
		color = Theme.Colors.Outline,
		stroke = 0,
		position = UDim2.fromScale(0.5 - L.Pager.W * 0.5, L.Pager.Y),
		size = UDim2.fromScale(L.Pager.W, L.Pager.H),
		zIndex = top + 1,
	})
end

function GalleryScreen.IsOpen(): boolean
	return open
end

-- Opens the gallery. `find` answers an entry's detail Info (nil for one not caught); the Index passes its own.
function GalleryScreen.Open(find: (string) -> AlienDetail.Info?)
	build()
	local root, body = gui, panel
	if open or not root or not body then
		return
	end
	Screens.Report("Gallery")
	open = true
	lookup = find
	page = 1
	root.Enabled = true
	Builder.open(body)
	connection = State.OnChanged("codex", refresh) -- a favourite toggled or a catch while open
	refresh()
end

function GalleryScreen.Close()
	if not open then
		return
	end
	open = false
	lookup = nil
	local conn = connection
	connection = nil
	if conn then
		conn:Disconnect()
	end
	for _, tile in ipairs(tiles) do
		if tile.thumb.model then
			tile.thumb.model:Destroy() -- no clones stay alive while the gallery is shut
			tile.thumb.model, tile.thumb.species = nil, nil
			tile.thumb.view.Visible = false
		end
	end
	local root, body = gui, panel
	if root and body then
		Builder.close(body, function()
			if not open then
				root.Enabled = false
			end
		end)
	elseif root then
		root.Enabled = false
	end
end

return GalleryScreen
