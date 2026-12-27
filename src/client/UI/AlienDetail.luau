--!strict
-- StarterPlayerScripts.Client.UI.AlienDetail: the animated detail view of a caught Index entry (data/Flags.AlienDetail, off by default; with it
-- off this module is never required). One panel over the Index: the species' model in a ViewportFrame on the left, playing its rig's idle
-- (World.RigAnimator.Attach, { always = true }, the Reveal's pattern) and turning slowly by itself (still under Reduced Motion; a drag
-- always turns it, by hand), and the name, tier, flavour and facts on the right, a Signature button that plays the rig's flourish
-- (RigAnimator.PlayFlourish; on a species with none it reads Cheer and the model hops), previous and next through the list the caller gave, and a close X. Only one
-- model is ever alive: a step or a close destroys the clone and releases its rig before anything else is built, and the render step runs
-- only while the panel is open. The caller describes each entry (Info) and answers nil for one the player has not caught, so an uncaught
-- species or a Secret never reaches this screen; nothing here reads the profile, grants anything or plays a gameplay sound. All numbers
-- are in data/Collection.Detail.

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Types = require(Shared:WaitForChild("types"):WaitForChild("Types"))
local RigSource = require(Shared:WaitForChild("RigSource"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Panels = require(Shared:WaitForChild("data"):WaitForChild("Panels"))
local Collection = require(Shared:WaitForChild("data"):WaitForChild("Collection"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local GalleryMath = require(Shared:WaitForChild("GalleryMath"))
local Builder = require(script.Parent.Builder)
local Screens = require(script.Parent.Screens)
local SpeciesThumb = require(script.Parent.SpeciesThumb)
local RigAnimator = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("RigAnimator"))
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))

local AlienDetail = {}

export type Info = {
	id: string,
	def: Types.SpeciesDef,
	name: string,
	tier: string,
	tierWord: string,
	flavour: string,
	facts: { string },
}

local L = Collection.Detail

local gui: ScreenGui? = nil
local panel: Frame? = nil
local open = false
local thumb: SpeciesThumb.Thumb? = nil
local releaseRig: (() -> ())? = nil
local renderConn: RBXScriptConnection? = nil
local moveConn: RBXScriptConnection? = nil
local tagPlate: Frame? = nil
local plinthPlate: Frame? = nil -- the block behind the model: tinted by the species' tier, as the Index's featured card does
local nameLabel: TextLabel? = nil
local flavourLabel: TextLabel? = nil
local factsLabel: TextLabel? = nil
local signatureFace: TextButton? = nil -- the Signature button's word: Cheer on a species with no signature move
local fallbackLabel: TextLabel? = nil

local ids: { string } = {}
local current = ""
local describe: ((string) -> Info?)? = nil
local autoAngle = 0
local dragAngle = 0
local dragging = false
local lastX = 0
local holdUntil = 0 -- the turntable stands still until then (a signature move is playing)
local cheerAt: number? = nil -- os.clock() when a cheer began
local cheerHeight = 0 -- studs of a cheer's hop, from the model's own height

local function stopRig()
	local release = releaseRig
	releaseRig = nil
	if release then
		release()
	end
end

-- How high the cheer holds the model now: L.Cheer.Hops half sine arcs, then 0.
local function cheerLift(): number
	local began = cheerAt
	if not began then
		return 0
	end
	local hop = (os.clock() - began) / L.Cheer.HopSeconds
	if hop >= L.Cheer.Hops then
		cheerAt = nil
		return 0
	end
	return math.sin((hop % 1) * math.pi) * cheerHeight
end

local function applyAngle()
	local t = thumb
	if t then
		SpeciesThumb.Turn(t, autoAngle + dragAngle, cheerLift())
	end
end

local function hasSignature(id: string): boolean
	local row = RigSource.Row(id)
	return row ~= nil and row.flourish ~= nil
end

-- Shows `id` (already known to describe) and rebuilds nothing else: the old clone and its rig go first.
local function show(info: Info)
	local t, view = thumb, panel
	if not t or not view then
		return
	end
	stopRig()
	current = info.id
	autoAngle, dragAngle, holdUntil, cheerAt = 0, 0, 0, nil
	local aspect = t.view.AbsoluteSize.X / math.max(1, t.view.AbsoluteSize.Y)
	if aspect > 0 then
		SpeciesThumb.Reframe(t, aspect)
	end
	local ok = SpeciesThumb.Show(t, info.def, false, true) -- unshadowed: only a caught species gets here
	local fb = fallbackLabel
	if fb then
		fb.Visible = not ok
		fb.Text = info.name
	end
	local model = t.model
	if ok and model then
		releaseRig = RigAnimator.Attach(model, info.id, { always = true })
	end
	applyAngle()
	if plinthPlate then
		-- The Index's plinth look (FeaturedCard.Fill): the tier colour's lighter tone with the tier colour as its ink.
		local tierColor = Builder.tierColor(info.tier)
		Builder.setBlockInk(plinthPlate, tierColor)
		Builder.setBlockColor(plinthPlate, Builder.lighter(tierColor, Panels.Featured.PlinthTint))
	end
	if tagPlate then
		Builder.setBlockColor(tagPlate, Builder.tierColor(info.tier))
		local label = tagPlate:FindFirstChild("Text")
		if label and label:IsA("TextLabel") then
			label.Text = info.tierWord
			Builder.plain19C(label)
		end
		if Builder.console19C() then
			-- Round 19C: a cream tag with the word in plum, and the tier's pips on the plinth: rarity reads without its colour
			Builder.setBlockColor(tagPlate, Theme.Console.CreamLight)
			Builder.setBlockInk(tagPlate, Theme.Console.Plum)
			local plinthHost = plinthPlate
			if plinthHost then
				local old = plinthHost:FindFirstChild("RarityPips")
				if old then
					old:Destroy()
				end
				Builder.rarityPips({
					parent = plinthHost,
					name = "RarityPips",
					tier = info.tier,
					word = false,
					position = UDim2.fromScale(0.5, 0.93),
					size = UDim2.fromScale(0.4, 0.07),
					anchor = Vector2.new(0.5, 0.5),
					zIndex = Builder.blockTop(plinthHost) + 3,
				})
			end
		end
	end
	if nameLabel then
		nameLabel.Text = info.name
	end
	if flavourLabel then
		flavourLabel.Text = info.flavour
	end
	if factsLabel then
		factsLabel.Text = table.concat(info.facts, "\n")
	end
	if signatureFace then
		signatureFace.Text = if hasSignature(info.id) then Strings.DETAIL_SIGNATURE else Strings.DETAIL_CHEER
	end
end

local function step(delta: number)
	local look = describe
	if not look then
		return
	end
	-- Walk past any entry the caller no longer describes (a stale id); at most one lap.
	local candidate = current
	for _ = 1, #ids do
		local nextId = GalleryMath.Step(ids, candidate, delta)
		if not nextId then
			return
		end
		candidate = nextId
		local info = look(candidate)
		if info then
			show(info)
			return
		end
	end
end

local function signature()
	local t = thumb
	local model = if t then t.model else nil
	if not model then
		return
	end
	if not (hasSignature(current) and RigAnimator.PlayFlourish(model)) and not Prefs.ReducedMotion() then
		cheerHeight = model:GetExtentsSize().Y * L.Cheer.HopShare
		cheerAt = os.clock()
	end
	autoAngle, dragAngle = 0, 0 -- it performs to the player, never with its back turned
	holdUntil = os.clock() + L.SignatureHoldSeconds
	applyAngle()
end

local function build()
	if gui then
		return
	end
	local root = Builder.screen("AlienDetail", 30)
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
		AlienDetail.Close()
	end)

	local body = Builder.blockPlate({
		parent = root,
		name = "Panel",
		color = Theme.Colors.Panel,
		rows = Builder.blockPanelRows(L.Panel.H),
		quiet = true,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(L.Panel.W, L.Panel.H),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 2,
	})
	panel = body
	local top = Builder.blockTop(body)

	-- The picture: a plinth-coloured block with the model's viewport inside it and an invisible drag surface over it.
	local plinth = Builder.blockPlate({
		parent = body,
		name = "Plinth",
		color = Builder.lighter(Theme.Rarity.Common, Panels.Featured.PlinthTint),
		cells = false,
		position = UDim2.fromScale(L.View.X, L.View.Y),
		size = UDim2.fromScale(L.View.W, L.View.H),
		zIndex = top,
	})
	plinthPlate = plinth
	local host = Builder.frame({
		parent = plinth,
		name = "Picture",
		position = UDim2.fromScale(0.04, 0.04),
		size = UDim2.fromScale(0.92, 0.92),
		zIndex = Builder.blockTop(plinth),
	})
	thumb = SpeciesThumb.New(host, 2, 1)
	local fallbackText = Builder.label({
		parent = host,
		name = "Fallback",
		text = "",
		textSize = Theme.TextSize.Title,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.8, 0.3),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 3,
	})
	fallbackText.Visible = false
	fallbackLabel = fallbackText
	local drag = Instance.new("TextButton")
	drag.Name = "Drag"
	drag.AutoButtonColor = false
	drag.Text = ""
	drag.BorderSizePixel = 0
	drag.BackgroundTransparency = 1
	drag.Size = UDim2.fromScale(1, 1)
	drag.ZIndex = 5
	drag.Parent = host
	drag.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			lastX = input.Position.X
		end
	end)
	drag.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	local function place(name: string, rect: { X: number, Y: number, W: number, H: number }, size: number, color: Color3?): TextLabel
		local label = Builder.label({
			parent = body,
			name = name,
			text = "",
			textSize = size,
			color = color,
			stroke = 0, -- dark ink on the cream panel, as the featured card's lines
			position = UDim2.fromScale(rect.X, rect.Y),
			size = UDim2.fromScale(rect.W, rect.H),
			zIndex = top + 1,
		})
		return label
	end
	local nameText = place("Name", L.Name, Theme.TextSize.Title, Theme.Colors.Outline)
	nameLabel = nameText
	local tag = Builder.blockPlate({
		parent = body,
		name = "Tag",
		color = Theme.Rarity.Common,
		rows = 3,
		cells = false,
		position = UDim2.fromScale(L.Tag.X, L.Tag.Y),
		size = UDim2.fromScale(L.Tag.W, L.Tag.H),
		zIndex = top,
	})
	tagPlate = tag
	local tagText = Builder.label({
		parent = tag,
		name = "Text",
		text = "",
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.9, 0.8),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(tag),
	})
	Builder.oneLine(tagText)
	local flavourText = place("Flavour", L.Flavour, Theme.TextSize.Label, Theme.Colors.Outline)
	flavourText.TextWrapped = true
	flavourText.TextXAlignment = Enum.TextXAlignment.Left
	flavourLabel = flavourText
	local factsText = place("Facts", L.Facts, Theme.TextSize.Label, Theme.Colors.Outline)
	factsText.TextWrapped = true
	factsText.TextXAlignment = Enum.TextXAlignment.Left
	factsLabel = factsText

	local function button(name: string, text: string, color: Color3, rect: { X: number, Y: number, W: number, H: number }, onTap: () -> ()): Frame
		return Builder.blockButton({
			parent = body,
			name = name,
			text = text,
			color = color,
			stroke = 0, -- dark ink on the cream panel, as the featured card's lines
			position = UDim2.fromScale(rect.X, rect.Y),
			size = UDim2.fromScale(rect.W, rect.H),
			rows = Builder.blockButtonRows(rect.H * L.Panel.H),
			textSize = Theme.TextSize.Label,
			hit = true,
			zIndex = top + 2,
		}, function()
			Builder.playSound(Sounds.Click)
			onTap()
		end)
	end
	local act = button("Signature", Strings.DETAIL_SIGNATURE, if Builder.console19C() then Theme.Console.Mint else Theme.Colors.Select, L.Signature, signature) -- 19C: the one primary is mint
	local actFace = act:FindFirstChild("Face")
	signatureFace = if actFace and actFace:IsA("TextButton") then actFace else nil
	button("Prev", Strings.DETAIL_PREV, Theme.Colors.Select, { X = L.Signature.X, Y = L.Step.Y, W = L.Step.W, H = L.Step.H }, function()
		step(-1)
	end)
	button("Next", Strings.DETAIL_NEXT, Theme.Colors.Select, { X = L.Signature.X + L.Step.W + L.Step.Gap, Y = L.Step.Y, W = L.Step.W, H = L.Step.H }, function()
		step(1)
	end)
	button("Close", Strings.UI_CLOSE, if Builder.console19C() then Theme.Colors.Select else Theme.Colors.Close, L.Close, function() -- 19C: closing is the cream secondary, red is for destroying
		AlienDetail.Close()
	end)
end

function AlienDetail.IsOpen(): boolean
	return open
end

-- Opens the view on `id` among `list` (the Index's current list, for previous and next). `lookup` returns an entry's Info, or nil when the
-- player has not caught it; an id that does not describe opens nothing.
function AlienDetail.Open(list: { string }, id: string, lookup: (string) -> Info?)
	local info = lookup(id)
	if not info then
		return
	end
	if not open then
		Screens.Report("AlienDetail")
	end
	build()
	local root, body = gui, panel
	if not root or not body then
		return
	end
	ids, describe = list, lookup
	root.Enabled = true
	if not open then
		open = true
		Builder.open(body)
		renderConn = RunService.RenderStepped:Connect(function(dt: number)
			if not dragging and os.clock() >= holdUntil and not Prefs.ReducedMotion() then -- held still in the hand: it turns only as far as the drag
				autoAngle = (autoAngle + dt * L.SpinSpeed) % (math.pi * 2)
			end
			applyAngle()
		end)
		moveConn = UserInputService.InputChanged:Connect(function(input: InputObject)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				dragAngle += (input.Position.X - lastX) * L.DragRadiansPerPx
				lastX = input.Position.X
			end
		end)
	end
	show(info)
end

function AlienDetail.Close()
	if not open then
		return
	end
	open = false
	dragging = false
	local conn, move = renderConn, moveConn
	renderConn, moveConn = nil, nil
	if conn then
		conn:Disconnect()
	end
	if move then
		move:Disconnect()
	end
	stopRig()
	local t = thumb
	if t and t.model then
		t.model:Destroy() -- no model stays alive while the view is shut
		t.model, t.species = nil, nil
		t.view.Visible = false
	end
	ids, describe, current = {}, nil, ""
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

return AlienDetail
