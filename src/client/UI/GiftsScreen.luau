--!strict
-- StarterPlayerScripts.Client.UI.GiftsScreen: the Gifts & Spin panel. Left half: Welcome Week, a
-- 7-tile gift calendar (one tile per data/Gifts row: the day, the reward and its state: a Claim button
-- when the day is reached, a Claimed chip once taken, a locked line otherwise). Right half: the spin
-- wheel, a ring of segment labels (a short name and the odds, so the odds are always visible) around a hub with
-- the Spin button, a pointer at the top, the spin balance (two lines) and a button under it that opens every prize's full name and odds in a table. Every value shown
-- is read from the gift state mirrored in State (GiftsChanged) and the shared data tables; every tap
-- asks the server (ClaimGift, Spin) and a refusal becomes a toast. Nothing here decides an outcome:
-- the server rolls the segment and the client only turns the wheel to the index it is told, and an
-- egg comes back as a GrantResult the bootstrap turns into a Reveal. A "Tomorrow" line names the next
-- gift. A third column holds the social asks: join the team's group (the native prompt, then the
-- server checks membership and pays) and invite friends (the native invite sheet); the server owns
-- who is a member and what a referral pays, this only prompts, asks and shows the answer.
-- The look is block cells (UI Playbook "Screens after the HUD", Decisions B44): the panel a cream plate at the panel cell with
-- the gold header and the close; a calendar tile a fitted edged block whose face and ink follow its state, the day chip and
-- Claimed flat blocks, Claim a flat block button; the wheel a dark pixel octagon that turns, its hub a cream octagon, the
-- pointer a flat block on its corner; the odds table an edged block; the other buttons block buttons.
-- The clean pass (docs/vault/05-ui-design/Clean-UI-Pass.md, package C): two columns, the calendar and the wheel. The social asks are
-- one block button under the wheel, "Group and friends", that opens the group gift and the invite as a small card over the wheel's
-- column (as the odds button opens the table). A calendar tile is green only while its gift can be taken (gold ink, a Claim button);
-- a taken one is pale, a day still ahead grey with no button (Shared/PanelQuiet.GiftState).

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local GroupService = game:GetService("GroupService")
local SocialService = game:GetService("SocialService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Net = require(Shared:WaitForChild("Net"))
local Types = require(Shared:WaitForChild("types"):WaitForChild("Types"))
local Config = require(Shared:WaitForChild("data"):WaitForChild("Config"))
local Gifts = require(Shared:WaitForChild("data"):WaitForChild("Gifts"))
local Spins = require(Shared:WaitForChild("data"):WaitForChild("Spins"))
local Social = require(Shared:WaitForChild("data"):WaitForChild("Social"))
local PanelQuiet = require(Shared:WaitForChild("PanelQuiet"))
local WheelMath = require(Shared:WaitForChild("WheelMath"))
local Skin = require(Shared:WaitForChild("data"):WaitForChild("ConsoleSkin"))
local PanelHeaderMath = require(Shared:WaitForChild("PanelHeaderMath"))
local Panels = require(Shared:WaitForChild("data"):WaitForChild("Panels"))
local RewardIcon = require(Shared:WaitForChild("RewardIcon"))
local Sounds = require(Shared:WaitForChild("data"):WaitForChild("Sounds"))
local Strings = require(Shared:WaitForChild("strings"):WaitForChild("en"))
local Builder = require(script.Parent.Builder)
local Art = require(script.Parent.Art)
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))
local Toast = require(script.Parent.Toast)
local State = require(script.Parent.Parent.State)

local GiftsScreen = {}

type Reward = { kind: string, id: string?, amount: number?, tier: string? }
type GiftRow = { day: number, label: string, reward: Reward, also: { Reward }? }
type Segment = { id: string, label: string, odds: number, reward: Reward }

-- The server's answer to GetSocial and the body of the SocialChanged push.
export type SocialSnapshot = {
	groupId: number,
	inGroup: boolean,
	groupClaimed: boolean,
	referralsRewarded: number,
	referredBy: number,
}

-- The rows carry rewards of different shapes, so the data tables are read through a loose type.
local giftRows: { GiftRow } = (Gifts :: any)
local segments: { Segment } = (Spins.Segments :: any)

-- One gift tile. Children are built once and refreshed in place.
type Tile = {
	card: Frame,
	dayChip: Frame,
	dayLabel: TextLabel,
	reward: TextLabel,
	claim: Frame,
	claimed: Frame,
	lock: GuiObject?, -- the padlock mark beside the icon while the day is not reached (replaces the word "Locked")
	icon: GuiObject?, -- the reward's icon (the pixel icon first), rebuilt by refreshTile (absent while the key has none)
}

-- One wheel segment: a block of name and odds labels that orbits the hub and is kept upright.
type Wedge = { block: Frame, name: TextLabel, odds: TextLabel, angle: number?, place: ((boolean) -> ())?, chips: { Frame }?, flipped: boolean? }

-- Panel layout, as fractions of the panel. Two columns sit side by side: Welcome Week and the wheel (the social asks are a button
-- under the wheel). The header band (Builder.panelHeader) fills the top 0.149, so both start under it. The calendar's three square
-- tiles a row keep the size they had (about 60 px at iPhone SE), which fixes the panel's width: the shell makes the panel taller,
-- so its aspect is the old 1.4 at the old height 0.78 held at the shell's (PanelHeaderMath.ShellAspect).
local PANEL_H = Panels.Shell.Height
local PANEL_ASPECT = PanelHeaderMath.ShellAspect(1.4, 0.78, PANEL_H)
local BODY_Y = 0.16
local HEADING_H = 0.065
local COL_GAP = Theme.Margin
local LEFT_X = Theme.Margin
local LEFT_W = 0.44
local MID_X = LEFT_X + LEFT_W + COL_GAP
local MID_W = 1 - Theme.Margin - MID_X
local DAYS_Y = 0.225
local DAYS_H = 0.045
local NEXT_Y = 0.272 -- the Tomorrow line, under Days played
local NEXT_H = 0.068
local GRID_Y = 0.345
local GRID_COLS = 3 -- 3 + 3 + 1: Day 7 ends the last row alone and the hint fills the two free cells beside it
local GRID_ROWS = 3
local GRID_H = LEFT_W * PANEL_ASPECT * GRID_ROWS / GRID_COLS -- square cells at any panel size
local TILE_INSET = 0.96 -- the card inside its grid slot; the rest is the gap (was 0.92: phone pass 2026-12-19, the tiles are 62 px at an iPhone SE)
-- A tile is a small square (about 55 px at iPhone SE), so it stacks three rows of fractions of the card with no overlap: the day chip
-- (0.30 tall, so its 14 px text box fits), the reward's icon centred under it, and one bottom line (0.28 tall: the reward word while
-- locked, the Claim button when it can be taken, the Claimed chip once taken). A padlock sits beside the icon while locked.
local TILE_CHIP_Y = 0.04
local TILE_CHIP_W = 0.92
local TILE_CHIP_H = 0.26
local TILE_ICON_W = 0.30
local TILE_ICON_Y = 0.33
local TILE_LOCK_W = 0.22
local TILE_LOCK_X = 0.06
local TILE_LOCK_Y = 0.42
local TILE_BOTTOM_Y = 0.97 -- the bottom line's lower edge (anchored there)
local TILE_BOTTOM_H = 0.36 -- was 0.28: the Claim face was 51 by 12 px at an iPhone SE (the 44 px hit area is unchanged); now about 57 by 17
local TILE_REWARD_Y = 0.92 -- the reward line's lower edge, a little above the buttons' so a descender (the g of "Egg", cut to "Ega" on an iPad) stays inside the card's ink
local TILE_REWARD_H = 0.28
local TILE_BOTTOM_W = 0.94
local TILE_LABEL_FILL = 0.92 -- a label's box inside its chip or button face
local WHEEL_Y = 0.235
local WHEEL_H = 0.5
local WHEEL_Y_19C = BODY_Y + 0.02 -- Round 19C: no "Spin Wheel" heading (the band says Gifts & Spin), so the disc takes its room and grows
-- The two spin counts sit side by side under the wheel, one 14 px line (17 px at iPhone SE height); the column is 205 px wide
-- there, so the two counts each have room. Round 16: at 568x320 the column is 163 px, where "Free spins: 0" and "Banked spins: 0"
-- (187 px together) wrapped their numbers out of sight; the lines now read "Free: 0" and "Banked: 0" under the Spin Wheel heading. Then the odds button and the social button, each
-- 23 px tall, a gap between, the last one ending at the panel's margin.
local C19 = Builder.console19C()
local LINES_H = if C19 then 0.055 else 0.06
local FREE_Y = if C19 then 0.735 else 0.745
local WHEEL_H_19C = FREE_Y - 0.01 - WHEEL_Y_19C
local FREE_X = 0.01 -- of the column; the counts stay off the panel's right border
local FREE_W = 0.41
local BANKED_X = 0.45 -- a gap after the free count: at 0.42 the two ran together on a Galaxy A16
local BANKED_W = 0.52
local ODDS_Y = if C19 then 0.795 else 0.81
local ODDS_H = if C19 then 0.075 else 0.08
local GROUP_Y = ODDS_Y + ODDS_H + 0.01
local GROUP_H = if C19 then 0.075 else 1 - Theme.Margin - GROUP_Y -- 19C: the button's lip ends inside the panel (it was cut by the bottom edge)
-- The odds table: laid over the wheel and the lines under it, one row per prize so each stays readable at
-- phone sizes (a single line of nine prizes did not fit under 800 px wide).
local ODDS_TABLE_GAP = 0.015 -- between the table's bottom and the odds button (the social card ends there too)
local ODDS_TABLE_PAD = 0.04 -- inside the table, of its size
local ODDS_NAME_W = 0.62
local ODDS_VALUE_W = 0.3
-- The social card (the "Group and friends" button opens it over the wheel's column): the group block (button over the line saying what
-- it pays), then the invite block, as fractions of the card. With no group (Social.GroupId == 0) the invite block takes the top slot.
local SOCIAL_PAD = 0.05
local SOCIAL_BUTTON_H = 0.15
local SOCIAL_LINE_GAP = 0.015
local GROUP_LINE_H = 0.25
local INVITE_LINE_H = 0.32
local SOCIAL_BLOCK_GAP = 0.03
local SOCIAL_NO_GROUP_SHARE = 0.62 -- with no group gift the card is only this share of its full height (the invite block's content, not two thirds empty cream)

-- Wheel geometry, as fractions of the wheel square (the ring reads at any size).
-- At iPhone SE height the ring is 146 px across: a block is 44 px wide and 29 px high, so the name (a short
-- SEGMENT_SHORT_ word) and the odds each get one 14 px line. The labels sit 34 px apart centre to centre where two
-- neighbours meet at the bottom, so two neighbouring words sum to under 67 px at 14 px: that is why the words are short.
local LABEL_RADIUS = 0.34 -- where each segment block sits
local LABEL_W = 0.30
local LABEL_H = 0.20
local NAME_SHARE = 0.5 -- of the block height; the odds take the rest
local DIVIDER_W = 0.012
local HUB_SIZE = 0.38
local POINTER_SIZE = 0.09
local SPIN_MIN_TURNS = 3 -- full turns before the wheel settles on the server's segment
local SPIN_MAX_TURNS = 4
local SPIN_SECONDS = 3.2

local gui: ScreenGui? = nil
local panel: Frame? = nil
local header: Builder.PanelHeader? = nil -- the band (Builder.panelHeader): refresh feeds its pills
local daysLabel: TextLabel? = nil
local tiles: { Tile } = {}
local wheel: Frame? = nil
local wheelHolder: Frame? = nil -- the wheel with its pointer and hub; it and the two spin counts hide while the social card is open (a shorter card would show half of them under it)
local wedges: { Wedge } = {}
local spinButton: Frame? = nil
local freeLabel: TextLabel? = nil
local bankedLabel: TextLabel? = nil
local nextLabel: TextLabel? = nil -- the Tomorrow line
local groupButton: Frame? = nil -- absent while Social.GroupId is 0
local social: SocialSnapshot? = nil -- the server's last word on the group gift (GetSocial, SocialChanged)
local socialSeq = 0 -- bumped by every fetch and push so a slow answer never overwrites a newer one
local groupPending = false -- one group request in flight at a time: the prompt, the claim and the re-fetch
local invitePending = false
local open = false
local oddsTable: Frame? = nil -- the odds table and the button that opens it (built once)
local oddsButton: Frame? = nil
local socialCard: Frame? = nil -- the group and invite card and the button that opens it (built once)
local socialButton: Frame? = nil
local pending = false -- one server request in flight at a time
local spinning = false -- the wheel is turning; the Spin button stays grey until it settles
local claimedLocal: { [string]: boolean } = {} -- days the server confirmed, until the next GiftsChanged
local onGrant: ((Types.GrantResult) -> ())? = nil
local rng = Random.new()

-- Helpers ----------------------------------------------------------------

-- Recolours a block button in place (its face and lip), keeping its text.
local function recolorButton(container: Frame, color: Color3)
	Builder.recolorBlockButton(container, color)
end

-- Recolours a flat block chip in place.
local function recolorChip(chip: Frame, color: Color3)
	Builder.setBlockColor(chip, color)
end

-- Sets the label of a Builder.button (its "Face" child).
local function setButtonText(container: Frame, text: string)
	local face = container:FindFirstChild("Face")
	if face and face:IsA("TextButton") then
		face.Text = text
	end
end

-- A lure's or power-up's name from its id key (LURE_Lure1, POWERUP_SpeedBurst); nil for other kinds.
local function itemName(kind: string, id: string?): string?
	if kind == "lure" and id then
		return Builder.text("LURE_" .. id)
	elseif kind == "powerUp" and id then
		return Builder.text("POWERUP_" .. id)
	end
	return nil
end

-- The reward's name: a lone lure or power-up by its id key, everything else (a row with `also` included, since no one
-- item names it) by the row's label with the spaces removed (GIFT_LABEL_WelcomePack), falling back to the raw label
-- if no key exists.
local function rewardLabel(row: GiftRow): string
	local reward = row.reward
	local name = if row.also then nil else itemName(reward.kind, reward.id)
	if name then
		return name
	end
	local key = "GIFT_LABEL_" .. row.label:gsub("%s+", "")
	local text = Builder.text(key)
	return if text == key then row.label else text
end

-- One social reward through the existing REWARD_ templates ("500 Scrap", "3 x Twig Lure", "2 free spin");
-- a power-up reads like a lure, count then name.
local function socialRewardText(reward: Social.Reward): string
	if reward.kind == "scrap" then
		return Strings.REWARD_scrap:format(Builder.formatNumber(reward.amount))
	elseif reward.kind == "spin" then
		return if reward.amount == 1 then Strings.REWARD_spin_ONE else Strings.REWARD_spin:format(reward.amount)
	end
	return Strings.REWARD_lure:format(reward.amount, itemName(reward.kind, reward.id) or (reward.id or ""))
end

-- A whole reward list, joined with the translated separator.
local function rewardListText(rewards: { Social.Reward }): string
	local parts: { string } = {}
	for _, reward in ipairs(rewards) do
		table.insert(parts, socialRewardText(reward))
	end
	return table.concat(parts, Strings.SOCIAL_REWARD_SEPARATOR)
end

-- The tile's accent: an egg takes its tier colour (Day 7's Epic egg reads Epic), the rest gold.
local function giftAccent(row: GiftRow): Color3
	if row.reward.kind == "egg" then
		return Builder.tierColor(row.reward.tier or "Common")
	end
	return Theme.Colors.Featured
end

local function segmentName(id: string): string
	return Builder.text("SEGMENT_" .. id)
end

-- The word on the ring: the full name does not fit a 44 px block at phone size ("Scann"), so the ring shows
-- SEGMENT_SHORT_<id> and the odds table and the win toast keep the full name. Falls back to the full name.
local function segmentShortName(id: string): string
	local key = "SEGMENT_SHORT_" .. id
	local text = Builder.text(key)
	return if text == key then segmentName(id) else text
end

-- The word on a Welcome Week tile: the tile's name line is 49 px wide and one 14 px line high at iPhone SE
-- size, so each day has a GIFT_TILE_<label> word ("Pack" for the Welcome Pack). Falls back to the full name.
local function tileLabel(row: GiftRow): string
	local key = "GIFT_TILE_" .. row.label:gsub("%s+", "")
	local text = Builder.text(key)
	return if text == key then rewardLabel(row) else text
end

-- Segment `index` sits at this angle, clockwise from the pointer at the top, in the wheel's own frame.
local function segmentAngle(index: number): number
	return (index - 1) * (360 / math.max(1, #segments))
end

-- A point on the wheel square at `radius` (fraction of the square) along `angle` clockwise from the top.
local function ringPosition(angle: number, radius: number): UDim2
	local rad = math.rad(angle)
	return UDim2.fromScale(0.5 + radius * math.sin(rad), 0.5 - radius * math.cos(rad))
end

-- The labels orbit with the wheel but counter-rotate so they stay upright and readable.
local function setLabelsUpright(wheelRotation: number)
	for _, wedge in ipairs(wedges) do
		local place, angle = wedge.place, wedge.angle
		if place and angle then
			-- Round 19C: the prize blocks turn with the disc; one that would read upside down is turned over (name still outermost)
			local turned = (angle + wheelRotation) % 360
			local flip = turned > Skin.Wheel.FlipFrom and turned < Skin.Wheel.FlipTo
			if wedge.flipped ~= flip then
				wedge.flipped = flip
				place(flip)
			end
			wedge.block.Rotation = angle + (if flip then 180 else 0)
		else
			wedge.block.Rotation = -wheelRotation
		end
	end
end

-- Refresh ----------------------------------------------------------------------

local function setTileStyle(tile: Tile, cardColor: Color3, accent: Color3)
	Builder.setBlockColor(tile.card, cardColor)
	Builder.setBlockInk(tile.card, accent)
	recolorChip(tile.dayChip, accent)
end

local function refreshTile(tile: Tile, row: GiftRow, gifts: Types.GiftState)
	local key = tostring(row.day)
	local isClaimed = gifts.claimed[key] == true or claimedLocal[key] == true
	local unlocked = row.day <= gifts.daysPlayed
	local accent = giftAccent(row)
	local state = PanelQuiet.GiftState(unlocked, isClaimed)
	tile.dayLabel.Text = Strings.GIFTS_DAY:format(row.day)
	tile.reward.Text = tileLabel(row)
	tile.claim.Visible = state == "claimable"
	tile.claimed.Visible = state == "claimed"
	tile.reward.Visible = state == "future"
	local lock = tile.lock
	if lock then
		lock.Visible = state == "future"
	end
	-- The corner icon is rebuilt on every refresh, so a re-render never stacks a second one.
	local previousIcon = tile.icon
	if previousIcon then
		previousIcon:Destroy()
		tile.icon = nil
	end
	local iconKey = RewardIcon.Key(row.reward)
	local artKey: string? = nil
	if iconKey and Builder.console19C() then
		artKey = (Skin.RewardArt :: { [string]: string })[if string.sub(iconKey, 1, 3) == "Egg" then "Egg" else iconKey]
	end
	if artKey and Art.Has(artKey) then
		-- Round 19C: the illustrated picture in place of the pixel icon
		local picture = Art.label(tile.card, artKey, UDim2.fromScale(TILE_ICON_W, TILE_ICON_W), UDim2.fromScale(0.5, TILE_ICON_Y), Vector2.new(0.5, 0))
		picture.Name = "RewardIcon"
		picture.ZIndex = Builder.blockTop(tile.card) + 2
		tile.icon = picture
	elseif iconKey then
		tile.icon = Builder.blockIcon({ -- the pixel icon first on a block (PixelIcons.PreferOverPack)
			parent = tile.card,
			name = "RewardIcon",
			key = iconKey,
			position = UDim2.fromScale(0.5, TILE_ICON_Y),
			size = UDim2.fromScale(TILE_ICON_W, TILE_ICON_W),
			anchor = Vector2.new(0.5, 0),
			zIndex = Builder.blockTop(tile.card) + 2,
		})
	end
	local dimmed = Builder.lighter(Theme.Rarity.Common, 0.6)
	if state == "claimed" then
		setTileStyle(tile, dimmed, Theme.Rarity.Common)
	elseif state == "claimable" then
		setTileStyle(tile, Theme.Colors.White, accent)
	else
		-- Locked: grey, except an egg keeps its tier colour so the week's prize stays in view.
		setTileStyle(tile, dimmed, if row.reward.kind == "egg" then accent else Theme.Rarity.Common)
	end
end

-- The spin balance and the button colour: green only with a spin to spend and nothing in flight.
local function refreshSpin()
	local gifts = State.GetGifts()
	if freeLabel then
		freeLabel.Text = Strings.SPIN_FREE:format(gifts.freeSpins)
	end
	if bankedLabel then
		bankedLabel.Text = Strings.SPIN_BANKED:format(gifts.bankedSpins)
	end
	local button = spinButton
	if button then
		local canSpin = gifts.freeSpins + gifts.bankedSpins > 0 and not spinning and not pending
		recolorButton(button, if canSpin then Theme.Colors.Confirm else Theme.Rarity.Common)
	end
end

-- The Tomorrow line: the first gift whose day is still ahead, or the all-claimed line. Hidden when every
-- day is reached but some gifts still wait (there is no tomorrow to name and the week is not done).
local function refreshNext(gifts: Types.GiftState)
	local label = nextLabel
	if not label then
		return
	end
	local upcoming: GiftRow? = nil
	local allClaimed = true
	for _, row in ipairs(giftRows) do
		local key = tostring(row.day)
		if gifts.claimed[key] ~= true and claimedLocal[key] ~= true then
			allClaimed = false
		end
		if upcoming == nil and row.day > gifts.daysPlayed then
			upcoming = row
		end
	end
	if upcoming then
		label.Text = Strings.GIFTS_NEXT:format(rewardLabel(upcoming))
		label.Visible = true
	elseif allClaimed then
		label.Text = Strings.GIFTS_NEXT_DONE
		label.Visible = true
	else
		label.Visible = false
	end
end

-- The group button's state from the server's snapshot: Join, then Claim once a member, then a dimmed
-- Claimed. It greys while a request is in flight.
local function refreshSocial()
	local button = groupButton
	if not button then
		return
	end
	local snap = social
	local text: string
	local color: Color3
	if snap and snap.groupClaimed then
		text, color = Strings.SOCIAL_GROUP_CLAIMED, Theme.Rarity.Common
	elseif snap and snap.inGroup then
		text, color = Strings.SOCIAL_GROUP_CLAIM, Theme.Colors.Confirm
	else
		text, color = Strings.SOCIAL_GROUP_JOIN, Theme.Colors.Select
	end
	if groupPending then
		color = Theme.Rarity.Common
	end
	setButtonText(button, text)
	recolorButton(button, color)
end

local function refresh()
	if not open then
		return
	end
	local gifts = State.GetGifts()
	if daysLabel then
		daysLabel.Text = Strings.GIFTS_DAYS_PLAYED:format(gifts.daysPlayed)
	end
	if header then
		header.setPills({ { gifts.daysPlayed }, { gifts.freeSpins + gifts.bankedSpins } })
	end
	for index, tile in ipairs(tiles) do
		local row = giftRows[index]
		if row then
			refreshTile(tile, row, gifts)
		end
	end
	refreshNext(gifts)
	refreshSpin()
	refreshSocial()
end

-- Server calls -------------------------------------------------------------

local function handleClaimRefusal(reason: any)
	if reason == "Locked" then
		Toast.Show(Strings.GIFTS_LOCKED, Theme.Rarity.Common)
	elseif reason == "AlreadyClaimed" then
		-- The server's GiftsChanged carries the truth; the redraw below picks it up.
		return
	else
		print(("[%s] ClaimGift refused: %s"):format(Config.WorkingTitle, tostring(reason)))
	end
end

-- Asks the server for the gift of `row`. Runs in its own thread: callers are taps. The server pushes
-- GiftsChanged (and Scrap or inventory) itself; this toasts the answer and hands an egg's GrantResult on.
local function claim(row: GiftRow)
	if pending then
		return
	end
	pending = true
	refreshSpin()
	task.spawn(function()
		if row.reward.kind == "egg" then
			-- The server's announcement and the quest toasts land before AlienGranted; the quiet moment starts at the tap.
			-- A refused claim needs nothing more: the moment just expires.
			Toast.QuietFor(Config.GrantRevealQuietSeconds)
		end
		local ok, reason, raw = Net.func("ClaimGift"):InvokeServer(row.day)
		pending = false
		if ok == true then
			claimedLocal[tostring(row.day)] = true
			Builder.playSound(Sounds.GiftClaim)
			Toast.Show(Strings.TOAST_GIFT_CLAIMED:format(row.day, rewardLabel(row)), giftAccent(row))
			refresh()
			local grant = raw :: Types.GrantResult?
			local callback = onGrant
			if grant and callback then
				callback(grant)
			end
		else
			handleClaimRefusal(reason)
			refresh()
		end
	end)
end

-- Turns the wheel SPIN_MIN_TURNS..SPIN_MAX_TURNS full turns plus whatever brings segment `index`
-- under the pointer, Quart Out, keeping the labels upright on the way, then calls onDone.
local function spinTo(index: number, onDone: () -> ())
	local disc = wheel
	if not disc then
		onDone()
		return
	end
	if Builder.console19C() then
		-- Round 19C: the same server-decided index; Reduced Motion sets the disc at once and lets the winning plaque fade in.
		local count = #segments
		if Prefs.ReducedMotion() then
			disc.Rotation = WheelMath.FinalRotation(0, index, count, 0) % 360
			setLabelsUpright(disc.Rotation)
			local won = wedges[index]
			local fading = if won then (if won.chips then won.chips[1] else won.block) else nil
			if won and fading then
				fading.BackgroundTransparency = 0.8
				local fade = TweenService:Create(fading, TweenInfo.new(Skin.Wheel.ReducedFadeSeconds), { BackgroundTransparency = 0 })
				fade.Completed:Once(function()
					Builder.playSound(Sounds.WheelStop)
					onDone()
				end)
				fade:Play()
			else
				onDone()
			end
			return
		end
		local from = disc.Rotation % 360
		local final = WheelMath.FinalRotation(from, index, count, rng:NextInteger(SPIN_MIN_TURNS, SPIN_MAX_TURNS))
		local step = WheelMath.Step(count)
		local lastSlot = math.floor((from + step / 2) / step)
		local live = RunService.RenderStepped:Connect(function()
			setLabelsUpright(disc.Rotation)
			local slot = math.floor((disc.Rotation + step / 2) / step)
			if slot ~= lastSlot then
				lastSlot = slot
				Builder.playSound(Sounds.WheelTick)
			end
		end)
		local turn = TweenService:Create(disc, TweenInfo.new(SPIN_SECONDS, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Rotation = final })
		turn.Completed:Once(function()
			live:Disconnect()
			disc.Rotation = final % 360
			setLabelsUpright(disc.Rotation)
			Builder.playSound(Sounds.WheelStop)
			onDone()
		end)
		turn:Play()
		return
	end
	local start = disc.Rotation % 360
	local target = -segmentAngle(index) -- rotating the wheel by -angle puts that segment at the top
	local delta = (target - start) % 360
	local turns = rng:NextInteger(SPIN_MIN_TURNS, SPIN_MAX_TURNS)
	local final = start + delta + turns * 360
	disc.Rotation = start
	setLabelsUpright(start)
	-- The dividers sit half a wedge either side of each segment's centre, so the pointer crosses one
	-- whenever floor((rotation + step / 2) / step) changes; each crossing is a tick.
	local step = 360 / math.max(1, #segments)
	local lastWedge = math.floor((start + step / 2) / step)
	local upright = RunService.RenderStepped:Connect(function()
		local rotation = disc.Rotation
		setLabelsUpright(rotation)
		local wedge = math.floor((rotation + step / 2) / step)
		if wedge ~= lastWedge then
			lastWedge = wedge
			Builder.playSound(Sounds.WheelTick)
		end
	end)
	local info = TweenInfo.new(SPIN_SECONDS, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local tween = TweenService:Create(disc, info, { Rotation = final })
	tween.Completed:Once(function()
		upright:Disconnect()
		disc.Rotation = final % 360
		setLabelsUpright(disc.Rotation)
		Builder.playSound(Sounds.WheelStop)
		onDone()
	end)
	tween:Play()
end

local function handleSpinRefusal(reason: any)
	if reason == "NoSpins" then
		Toast.Show(Strings.SPIN_NONE, Theme.Rarity.Common)
	else
		print(("[%s] Spin refused: %s"):format(Config.WorkingTitle, tostring(reason)))
	end
end

-- Asks the server for a spin. The server rolls, spends the spin and grants the reward; the client only
-- lands the wheel on the index it is told, then says what was won.
local function spin()
	if pending or spinning then
		return
	end
	pending = true
	refreshSpin()
	task.spawn(function()
		local ok, reason, raw = Net.func("Spin"):InvokeServer()
		pending = false
		local result = raw :: Types.SpinResult?
		if ok == true and result then
			spinning = true
			refreshSpin()
			spinTo(result.index, function()
				spinning = false
				local wedge = wedges[result.index]
				if wedge then
					Builder.pop(wedge.block, 1.3)
				end
				Toast.Show(Strings.SPIN_WON:format(segmentName(result.segmentId)), Theme.Colors.Featured)
				refreshSpin()
			end)
		else
			if ok ~= true then
				handleSpinRefusal(reason)
			end
			refreshSpin()
		end
	end)
end

-- Social ------------------------------------------------------------------

-- Asks the server where the player stands with the group gift and redraws. Yields: callers run it in a task.
local function fetchSocial()
	socialSeq += 1
	local seq = socialSeq
	local ok, raw = pcall(function()
		return Net.func("GetSocial"):InvokeServer()
	end)
	if not ok or seq ~= socialSeq or type(raw) ~= "table" then
		return
	end
	social = raw :: SocialSnapshot
	refreshSocial()
end

-- The native join prompt for the team's group: client-only, yields until the player answers. Whatever the
-- answer, the server is asked again afterwards because it alone says who is a member.
local function promptJoin()
	local ok, err = pcall(function()
		return GroupService:PromptJoinAsync(Social.GroupId)
	end)
	if not ok then
		print(("[%s] PromptJoinAsync failed: %s"):format(Config.WorkingTitle, tostring(err)))
	end
end

-- Asks the server to pay the group gift and toasts the answer; the server pushes Scrap, inventory and spins.
local function claimGroup()
	local called, ok, reason = pcall(function()
		return Net.func("ClaimGroupReward"):InvokeServer()
	end)
	if called and ok == true then
		Builder.playSound(Sounds.GiftClaim)
		Toast.Show(Strings.TOAST_GROUP_CLAIMED:format(rewardListText(Social.GroupReward)), Theme.Colors.Featured)
	elseif called and reason == "NotMember" then
		Toast.Show(Strings.TOAST_GROUP_NOT_MEMBER, Theme.Colors.Select)
	elseif called and reason == "AlreadyClaimed" then
		Toast.Show(Strings.TOAST_GROUP_ALREADY, Theme.Rarity.Common)
	else
		print(("[%s] ClaimGroupReward refused: %s"):format(Config.WorkingTitle, tostring(if called then reason else ok)))
	end
end

-- The group button: Join prompts, Claim asks the server, Claimed only says so. One request at a time.
local function onGroupTap()
	if groupPending then
		return
	end
	local snap = social
	if snap and snap.groupClaimed then
		Toast.Show(Strings.TOAST_GROUP_ALREADY, Theme.Rarity.Common)
		return
	end
	groupPending = true
	refreshSocial()
	task.spawn(function()
		if snap and snap.inGroup then
			claimGroup()
		else
			promptJoin()
		end
		fetchSocial()
		groupPending = false
		refreshSocial()
	end)
end

-- The invite button: the native invite sheet when the platform allows it, otherwise a toast.
local function onInviteTap()
	if invitePending then
		return
	end
	invitePending = true
	task.spawn(function()
		local player = Players.LocalPlayer
		local askedOk, canInvite = pcall(function()
			return SocialService:CanSendGameInviteAsync(player)
		end)
		local prompted = false
		if askedOk and canInvite == true then
			prompted = pcall(function()
				SocialService:PromptGameInvite(player)
			end)
		end
		if not prompted then
			Toast.Show(Strings.TOAST_INVITE_UNAVAILABLE, Theme.Rarity.Common)
		end
		invitePending = false
	end)
end

-- Tiles ---------------------------------------------------------------------

-- A white card in its grid slot: a day chip on top, the reward name, and along the bottom the Claim
-- button, the Claimed chip or the locked line (one visible at a time).
local function buildTile(parent: Frame, index: number, row: GiftRow): Tile
	local slot = Builder.frame({
		parent = parent,
		name = "Day" .. row.day,
		zIndex = 3,
	})
	slot.LayoutOrder = index
	local card = Builder.blockPlate({
		parent = slot,
		name = "Card",
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(TILE_INSET, TILE_INSET),
		anchor = Vector2.new(0.5, 0.5),
		color = Theme.Colors.White,
		ink = Theme.Rarity.Common,
		cells = false,
		edges = true,
		zIndex = 3,
	})

	local dayChip = Builder.blockPlate({
		parent = card,
		name = "DayChip",
		position = UDim2.fromScale(0.5, TILE_CHIP_Y),
		size = UDim2.fromScale(TILE_CHIP_W, TILE_CHIP_H),
		anchor = Vector2.new(0.5, 0),
		color = Theme.Colors.Featured,
		rows = Theme.Block.MinRows,
		cells = false,
		zIndex = Builder.blockTop(card),
	})
	local dayLabel = Builder.label({
		parent = dayChip,
		name = "Text",
		text = Strings.GIFTS_DAY:format(row.day),
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(TILE_LABEL_FILL, TILE_LABEL_FILL),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(dayChip),
	})
	local reward = Builder.label({
		parent = card,
		name = "Reward",
		text = "",
		textSize = Theme.TextSize.Label,
		position = UDim2.fromScale(0.5, TILE_REWARD_Y),
		size = UDim2.fromScale(TILE_BOTTOM_W, TILE_REWARD_H),
		anchor = Vector2.new(0.5, 1),
		zIndex = Builder.blockTop(card),
	})

	local claim = Builder.blockButton({
		parent = card,
		name = "Claim",
		text = Strings.GIFTS_CLAIM,
		color = Theme.Colors.Confirm,
		position = UDim2.fromScale(0.5, TILE_BOTTOM_Y),
		size = UDim2.fromScale(TILE_BOTTOM_W, TILE_BOTTOM_H),
		anchor = Vector2.new(0.5, 1),
		textSize = Theme.TextSize.Body,
		rows = Theme.Block.MinRows,
		cells = false, -- one on every tile: a flat face
		hit = true, -- the face is under the 44 px floor: an invisible 44 px area over it (Theme.TapMin)
		zIndex = Builder.blockTop(card),
	}, function()
		claim(row)
	end)

	local claimed = Builder.blockPlate({
		parent = card,
		name = "Claimed",
		position = UDim2.fromScale(0.5, TILE_BOTTOM_Y),
		size = UDim2.fromScale(TILE_BOTTOM_W, TILE_BOTTOM_H),
		anchor = Vector2.new(0.5, 1),
		color = Theme.Rarity.Common, -- pale: a taken gift is done, not a call to act
		rows = Theme.Block.MinRows,
		cells = false,
		zIndex = Builder.blockTop(card),
	})
	Builder.label({
		parent = claimed,
		name = "Text",
		text = Strings.GIFTS_CLAIMED,
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(1, TILE_LABEL_FILL),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = Builder.blockTop(claimed),
	})
	claimed.Visible = false

	-- A padlock beside the icon marks a day not reached yet (it replaces the word "Locked", which did not fit a 55 px card).
	local lock: GuiObject? = if Builder.console19C()
		then Builder.consolePadlock(card, UDim2.fromScale(TILE_LOCK_X, TILE_LOCK_Y + TILE_LOCK_W / 2), UDim2.fromScale(TILE_LOCK_W, TILE_LOCK_W), Builder.blockTop(card) + 2) -- 19C: the plum padlock of the Ship panel
		else Builder.blockIcon({
			parent = card,
			name = "LockMark",
			key = "Lock",
			position = UDim2.fromScale(TILE_LOCK_X, TILE_LOCK_Y),
			size = UDim2.fromScale(TILE_LOCK_W, TILE_LOCK_W),
			zIndex = Builder.blockTop(card) + 2,
		})
	if lock then
		lock.Visible = false
	end

	return {
		card = card,
		dayChip = dayChip,
		dayLabel = dayLabel,
		reward = reward,
		claim = claim,
		claimed = claimed,
		lock = lock,
		icon = nil,
	}
end

-- Wheel ---------------------------------------------------------------------

-- One segment's labels: the name over its odds, in a block placed on the ring at the segment's angle.
local function buildWedge(parent: Frame, index: number, segment: Segment): Wedge
	local angle = segmentAngle(index)
	if Builder.console19C() then
		-- Round 19C: a rounded cream or mint plaque with plum type and no outline (the odds stay beside every prize).
		local wheelSkin = Skin.Wheel
		local at = WheelMath.RingPoint(angle, wheelSkin.LabelRadius)
		local tier = "Cosmic"
		for _, step in ipairs(wheelSkin.RarityByOdds) do
			if segment.odds >= (step[1] :: number) then
				tier = step[2] :: string
				break
			end
		end
		local plaque, name, odds, place, chips = Builder.wheelPlaque({
			parent = parent,
			name = "Segment_" .. segment.id,
			color = Theme.Console.CreamLight, -- one cream face for every chip: equal, and never "selected"
			band = Builder.tierColor(tier), -- the prize's rarity (the name chip's edge), from the standard rarity colours
			name_text = segmentShortName(segment.id),
			odds_text = Strings.UI_PERCENT:format(segment.odds),
			position = UDim2.fromScale(at.x, at.y),
			rotation = angle,
			zIndex = 5,
		})
		return { block = plaque, name = name, odds = odds, angle = angle, place = place, chips = chips, flipped = false }
	end
	local block = Builder.frame({
		parent = parent,
		name = "Segment_" .. segment.id,
		position = ringPosition(angle, LABEL_RADIUS),
		size = UDim2.fromScale(LABEL_W, LABEL_H),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 5, -- over the disc octagon's bars (3 and 4), with its dividers
	})
	local name = Builder.label({
		parent = block,
		name = "Name",
		text = segmentShortName(segment.id),
		textSize = Theme.TextSize.Body,
		size = UDim2.fromScale(1, NAME_SHARE),
		zIndex = 4,
	})
	local odds = Builder.label({
		parent = block,
		name = "Odds",
		text = Strings.UI_PERCENT:format(segment.odds),
		textSize = Theme.TextSize.Min,
		color = Theme.Colors.Featured,
		position = UDim2.fromScale(0, NAME_SHARE),
		size = UDim2.fromScale(1, 1 - NAME_SHARE),
		zIndex = 4,
	})
	return { block = block, name = name, odds = odds }
end

-- Round 19C: the circular wheel. A cream round disc with a plum rim turns; plum spokes mark the segment borders, a rounded prize
-- plaque sits on each segment (word and odds, kept upright), a round cream hub holds the mint Spin button and an amber pointer
-- stands fixed over the rim at the top. The server still picks the segment; the disc only turns to the index it is told.
local function buildWheel19C(parent: Frame): Frame
	local wheelSkin = Skin.Wheel
	local holder = Builder.frame({
		parent = parent,
		name = "Wheel",
		position = UDim2.fromScale(MID_X + MID_W / 2, WHEEL_Y_19C),
		size = UDim2.fromScale(MID_W, WHEEL_H_19C),
		anchor = Vector2.new(0.5, 0),
		aspect = 1,
		zIndex = 3,
	})
	local disc = Builder.wheelDisc({ parent = holder, name = "Disc", size = UDim2.fromScale(1, 1), zIndex = 3 })
	wheel = disc
	wedges = {}
	for index, segment in ipairs(segments) do
		local spoke = WheelMath.Spoke(index, #segments, wheelSkin.SpokeInner, wheelSkin.SpokeOuter)
		Builder.wheelSpoke(disc, "Spoke" .. index, spoke.x, spoke.y, spoke.length, spoke.rotation, 4)
		table.insert(wedges, buildWedge(disc, index, segment))
	end
	setLabelsUpright(disc.Rotation)
	local hub = Builder.wheelDisc({
		parent = holder,
		name = "Hub",
		color = Theme.Console.CreamLight,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(wheelSkin.HubSize, wheelSkin.HubSize),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 8,
	})
	spinButton = Builder.blockButton({
		parent = hub,
		name = "Spin",
		text = Strings.SPIN_BUTTON,
		color = Theme.Colors.Confirm, -- the same mint role as the Claim button beside it
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(wheelSkin.SpinW, wheelSkin.SpinH),
		anchor = Vector2.new(0.5, 0.5),
		textSize = Theme.TextSize.Label,
		rows = Theme.Block.MinRows,
		hit = true,
		zIndex = 9,
	}, spin)
	Builder.wheelPointer(holder, 10)
	return holder
end

-- The wheel in its square holder: the turning disc (dividers and the segment ring), and over it the
-- fixed hub with the Spin button and the pointer at the top.
local function buildWheel(parent: Frame): Frame
	if Builder.console19C() then
		return buildWheel19C(parent)
	end
	local holder = Builder.frame({
		parent = parent,
		name = "Wheel",
		position = UDim2.fromScale(MID_X + MID_W / 2, WHEEL_Y),
		size = UDim2.fromScale(MID_W, WHEEL_H),
		anchor = Vector2.new(0.5, 0),
		aspect = 1,
		zIndex = 3,
	})

	-- The disc: a dark pixel octagon in navy ink that turns (its bars, dividers and labels turn with it).
	local discOctagon = Builder.pixelOctagon({
		parent = holder,
		name = "Disc",
		color = Theme.Block.Trough,
		size = UDim2.fromScale(1, 1),
		zIndex = 3,
	})
	local disc = discOctagon.holder
	wheel = disc
	local onDisc = Builder.octagonTop(discOctagon)

	local step = 360 / math.max(1, #segments)
	wedges = {}
	for index, segment in ipairs(segments) do
		-- A faint divider at the boundary before this segment, from the hub out to the rim.
		local boundary = segmentAngle(index) - step / 2
		local divider = Builder.frame({
			parent = disc,
			name = "Divider" .. index,
			position = ringPosition(boundary, 0.25),
			size = UDim2.fromScale(DIVIDER_W, 0.5),
			anchor = Vector2.new(0.5, 0.5),
			color = Theme.Colors.White,
			transparency = 0.7,
			zIndex = onDisc,
		})
		divider.Rotation = boundary
		table.insert(wedges, buildWedge(disc, index, segment))
	end

	-- The hub: a cream pixel octagon over the disc's middle, holding the Spin button.
	local hubOctagon = Builder.pixelOctagon({
		parent = holder,
		name = "Hub",
		color = Theme.Colors.Panel,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(HUB_SIZE, HUB_SIZE),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 5,
	})
	spinButton = Builder.blockButton({
		parent = hubOctagon.holder,
		name = "Spin",
		text = Strings.SPIN_BUTTON,
		color = Theme.Rarity.Common,
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.86, 0.5),
		anchor = Vector2.new(0.5, 0.5),
		textSize = Theme.TextSize.Label,
		rows = Theme.Block.MinRows,
		hit = true, -- the face is under the 44 px floor: an invisible 44 px area over it (Theme.TapMin)
		zIndex = Builder.octagonTop(hubOctagon),
	}, spin)

	-- Pointer: a gold flat block turned 45 degrees so a stepped corner points down into the rim.
	local pointer = Builder.blockPlate({
		parent = holder,
		name = "Pointer",
		color = Theme.Colors.Featured,
		aspect = 1,
		rows = Theme.Block.MinRows,
		cells = false,
		position = UDim2.fromScale(0.5, 0),
		size = UDim2.fromScale(POINTER_SIZE, POINTER_SIZE),
		anchor = Vector2.new(0.5, 0.5),
		zIndex = 7,
	})
	pointer.Rotation = 45

	return holder
end

-- The odds table: a header row, one row per prize (name left, odds right) and a total row that reads 100%,
-- over the wheel and the lines under it. Hidden until the odds button opens it. The ring's labels show the
-- same odds on the wheel itself; this is the full list, readable at any size.
local function buildOddsTable(body: Frame): Frame
	local tableFrame = Builder.blockPlate({
		parent = body,
		name = "OddsTable",
		position = UDim2.fromScale(MID_X, BODY_Y),
		size = UDim2.fromScale(MID_W, ODDS_Y - ODDS_TABLE_GAP - BODY_Y),
		color = Theme.Colors.Panel,
		ink = Theme.Colors.Outline,
		cells = false,
		edges = true,
		zIndex = Builder.blockTop(body) + 5,
	})
	tableFrame.Visible = false
	tableFrame.Active = true -- a tap on the table never reaches the wheel under it
	local rowCount = #segments + 2
	local rowH = (1 - ODDS_TABLE_PAD * 2) / rowCount
	local function row(index: number, left: string, right: string, color: Color3)
		local y = ODDS_TABLE_PAD + (index - 1) * rowH
		Builder.label({
			parent = tableFrame,
			name = "Prize" .. index,
			text = left,
			textSize = Theme.TextSize.Body,
			color = color,
			stroke = 0,
			xAlign = Enum.TextXAlignment.Left,
			position = UDim2.fromScale(ODDS_TABLE_PAD, y),
			size = UDim2.fromScale(ODDS_NAME_W, rowH),
			zIndex = Builder.blockTop(tableFrame),
		})
		Builder.label({
			parent = tableFrame,
			name = "Chance" .. index,
			text = right,
			textSize = Theme.TextSize.Body,
			color = color,
			stroke = 0,
			xAlign = Enum.TextXAlignment.Right,
			position = UDim2.fromScale(1 - ODDS_TABLE_PAD - ODDS_VALUE_W, y),
			size = UDim2.fromScale(ODDS_VALUE_W, rowH),
			zIndex = Builder.blockTop(tableFrame),
		})
	end
	-- Most likely first (ties keep the wheel's order); the header and total in navy like the rows, readable on cream.
	local ordered = table.clone(segments)
	table.sort(ordered, function(a: Segment, b: Segment): boolean
		if a.odds ~= b.odds then
			return a.odds > b.odds
		end
		local ia: number = table.find(segments, a) or 0
		local ib: number = table.find(segments, b) or 0
		return ia < ib
	end)
	row(1, Strings.SPIN_ODDS_PRIZE, Strings.SPIN_ODDS_CHANCE, Theme.Colors.Outline)
	local total = 0
	for index, segment in ipairs(ordered) do
		row(index + 1, segmentName(segment.id), Strings.UI_PERCENT:format(segment.odds), Theme.Colors.Outline)
		total += segment.odds
	end
	row(rowCount, Strings.SPIN_ODDS_TOTAL, Strings.UI_PERCENT:format(total), Theme.Colors.Outline)
	return tableFrame
end

-- The social card: the group gift (button, then what it pays) when the team has a group, then the invite button and what a referral
-- pays, on an edged cream block over the wheel's column; hidden until the "Group and friends" button opens it. The labels start at the
-- top so a long line grows downwards.
local function buildSocial(body: Frame): Frame
	-- With no group gift the card shrinks to the invite block; every vertical fraction below is of the card, so each is divided by the
	-- share to keep the buttons and lines the same size on screen.
	local share = if Social.GroupId ~= 0 then 1 else SOCIAL_NO_GROUP_SHARE
	local buttonH = SOCIAL_BUTTON_H / share
	local lineGap = SOCIAL_LINE_GAP / share
	local pad = SOCIAL_PAD / share
	local card = Builder.blockPlate({
		parent = body,
		name = "SocialCard",
		position = UDim2.fromScale(MID_X, BODY_Y),
		size = UDim2.fromScale(MID_W, (GROUP_Y - ODDS_TABLE_GAP - BODY_Y) * share),
		color = Theme.Colors.Panel,
		ink = Theme.Colors.Outline,
		cells = false,
		edges = true,
		zIndex = Builder.blockTop(body) + 5,
	})
	card.Visible = false
	card.Active = true -- a tap on the card never reaches the wheel under it
	local top = Builder.blockTop(card)
	local cardH = (GROUP_Y - ODDS_TABLE_GAP - BODY_Y) * share * PANEL_H -- the card's height, of the screen: its buttons' rows come from it
	local inner = 1 - 2 * SOCIAL_PAD
	local y = pad
	if Social.GroupId ~= 0 then
		groupButton = Builder.blockButton({
			parent = card,
			name = "GroupGift",
			text = Strings.SOCIAL_GROUP_JOIN,
			color = Theme.Colors.Select,
			position = UDim2.fromScale(SOCIAL_PAD, y),
			size = UDim2.fromScale(inner, buttonH),
			textSize = Theme.TextSize.Body,
			rows = Builder.blockButtonRows(buttonH * cardH),
			hit = true,
			zIndex = top,
		}, onGroupTap)
		y += buttonH + lineGap
		local groupLine = Builder.label({
			parent = card,
			name = "GroupLine",
			text = Strings.SOCIAL_GROUP_LINE:format(rewardListText(Social.GroupReward)),
			textSize = Theme.TextSize.Body,
			color = Theme.Colors.Outline,
			stroke = 0,
			position = UDim2.fromScale(SOCIAL_PAD, y),
			size = UDim2.fromScale(inner, GROUP_LINE_H),
			zIndex = top,
		})
		groupLine.TextYAlignment = Enum.TextYAlignment.Top
		y += GROUP_LINE_H + SOCIAL_BLOCK_GAP
	end
	Builder.blockButton({
		parent = card,
		name = "InviteFriends",
		text = Strings.SOCIAL_INVITE,
		color = Theme.Colors.Featured,
		position = UDim2.fromScale(SOCIAL_PAD, y),
		size = UDim2.fromScale(inner, buttonH),
		textSize = Theme.TextSize.Body,
		rows = Builder.blockButtonRows(buttonH * cardH),
		hit = true,
		zIndex = top,
	}, onInviteTap)
	y += buttonH + lineGap
	local inviteLine = Builder.label({
		parent = card,
		name = "InviteLine",
		text = Strings.SOCIAL_INVITE_LINE:format(rewardListText(Social.ReferralInviter), rewardListText(Social.ReferralInvitee)),
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Outline,
		stroke = 0,
		position = UDim2.fromScale(SOCIAL_PAD, y),
		size = UDim2.fromScale(inner, INVITE_LINE_H / share),
		zIndex = top,
	})
	inviteLine.TextYAlignment = Enum.TextYAlignment.Top
	return card
end

-- Shows or hides the social card; while it is open the wheel and the spin counts hide with the rest of the column, so a card shorter than
-- the column (no group gift) never floats over half a wheel.
local function setSocialShown(card: Frame, show: boolean)
	card.Visible = show
	local holder, free, banked = wheelHolder, freeLabel, bankedLabel
	if holder then
		holder.Visible = not show
	end
	if free then
		free.Visible = not show
	end
	if banked then
		banked.Visible = not show
	end
end

-- Build ----------------------------------------------------------------------

local function build()
	if gui then
		return
	end
	local root = Builder.screen("GiftsScreen", 20)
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
			return -- the tail of a mash on a button that just moved or vanished, not a tap on the dim
		end
		Builder.playSound(Sounds.Click)
		GiftsScreen.Close()
	end)

	local body = Builder.blockPlate({
		parent = root,
		name = "Panel",
		color = Theme.Colors.Panel,
		aspect = PANEL_ASPECT,
		rows = Builder.blockPanelRows(PANEL_H), -- a cream block plate at the panel cell (UI Playbook "Screens after the HUD")
		quiet = true, -- one cream surface behind the text (Clean UI pass)
		position = UDim2.fromScale(0.5, Panels.Shell.Top), -- below the Scrap pill, which ends at Top; the band is inside the panel
		size = UDim2.fromScale(0.8, PANEL_H),
		anchor = Vector2.new(0.5, 0),
		zIndex = 2,
	})
	panel = body

	-- The header band: gold, the Gifts icon, "Day n" and "Spins n" pills (refresh), the red X.
	header = Builder.panelHeader(body, { panelId = "Gifts", panelAspect = PANEL_ASPECT, panelHeight = PANEL_H }, function()
		GiftsScreen.Close()
	end)

	-- Left half: Welcome Week ------------------------------------------------
	Builder.label({
		parent = body,
		name = "WeekHeading",
		text = Strings.GIFTS_WEEK,
		textSize = Theme.TextSize.Label,
		color = Builder.consoleInk(Theme.Colors.Heading),
		stroke = if Builder.consoleOn() then 0 else nil,
		strokeColor = Theme.Colors.Black,
		position = UDim2.fromScale(LEFT_X, BODY_Y),
		size = UDim2.fromScale(LEFT_W, HEADING_H),
		zIndex = Builder.blockTop(body),
	})
	daysLabel = Builder.label({
		parent = body,
		name = "DaysPlayed",
		text = Strings.GIFTS_DAYS_PLAYED:format(0),
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(LEFT_X, DAYS_Y),
		size = UDim2.fromScale(LEFT_W, DAYS_H),
		zIndex = Builder.blockTop(body),
	})
	nextLabel = Builder.label({
		parent = body,
		name = "Tomorrow",
		text = "",
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Outline,
		stroke = 0,
		position = UDim2.fromScale(LEFT_X, NEXT_Y),
		size = UDim2.fromScale(LEFT_W, NEXT_H),
		zIndex = Builder.blockTop(body),
	})
	-- The hint fills the two free cells beside Day 7, the last row's only tile.
	Builder.label({
		parent = body,
		name = "Hint",
		text = Strings.GIFTS_HINT,
		textSize = Theme.TextSize.Body,
		color = Theme.Colors.Outline,
		stroke = 0,
		position = UDim2.fromScale(LEFT_X + LEFT_W / GRID_COLS, GRID_Y + GRID_H * (GRID_ROWS - 1) / GRID_ROWS),
		size = UDim2.fromScale(LEFT_W * (GRID_COLS - 1) / GRID_COLS, GRID_H / GRID_ROWS),
		zIndex = Builder.blockTop(body),
	})

	-- The calendar: square slots in a grid (the aspect constraint on the layout keeps the cells square
	-- as the panel scales), each holding a tile card inset by the gap.
	local grid = Builder.frame({
		parent = body,
		name = "Calendar",
		position = UDim2.fromScale(LEFT_X, GRID_Y),
		size = UDim2.fromScale(LEFT_W, GRID_H),
		zIndex = Builder.blockTop(body),
	})
	local layout = Instance.new("UIGridLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	layout.CellPadding = UDim2.fromScale(0, 0) -- the gap is the inset of each card inside its slot
	layout.CellSize = UDim2.fromScale(1 / GRID_COLS, 1 / GRID_ROWS)
	layout.Parent = grid
	local squareCells = Instance.new("UIAspectRatioConstraint")
	squareCells.AspectRatio = 1
	squareCells.AspectType = Enum.AspectType.ScaleWithParentSize
	squareCells.DominantAxis = Enum.DominantAxis.Width
	squareCells.Parent = layout
	tiles = {}
	for index, row in ipairs(giftRows) do
		table.insert(tiles, buildTile(grid, index, row))
	end

	-- Middle column: the spin wheel -----------------------------------------
	local spinHeading = Builder.label({
		parent = body,
		name = "SpinHeading",
		text = Strings.SPIN_TITLE,
		textSize = Theme.TextSize.Label,
		color = Builder.consoleInk(Theme.Colors.Heading),
		stroke = if Builder.consoleOn() then 0 else nil,
		strokeColor = Theme.Colors.Black,
		position = UDim2.fromScale(MID_X, BODY_Y),
		size = UDim2.fromScale(MID_W, HEADING_H),
		zIndex = Builder.blockTop(body),
	})
	spinHeading.Visible = not Builder.console19C()
	wheelHolder = buildWheel(body)
	if Builder.console19C() then
		-- Round 19C: the two spin counts each sit on a small cream pill instead of floating on the panel
		local function pill(name: string, x: number, w: number)
			Builder.consoleCard({
				parent = body,
				name = name,
				color = Theme.Console.CreamLight,
				radius = Theme.Corner.Pill,
				position = UDim2.fromScale(MID_X + MID_W * x, FREE_Y),
				size = UDim2.fromScale(MID_W * w, LINES_H),
				zIndex = Builder.blockTop(body),
			})
		end
		pill("FreePill", FREE_X, FREE_W)
		pill("BankedPill", BANKED_X, BANKED_W)
	end
	freeLabel = Builder.label({
		parent = body,
		name = "FreeSpins",
		text = Strings.SPIN_FREE:format(0),
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(MID_X + MID_W * FREE_X, FREE_Y),
		size = UDim2.fromScale(MID_W * FREE_W, LINES_H),
		zIndex = Builder.blockTop(body) + 1,
	})
	bankedLabel = Builder.label({
		parent = body,
		name = "BankedSpins",
		text = Strings.SPIN_BANKED:format(0),
		textSize = Theme.TextSize.Body,
		position = UDim2.fromScale(MID_X + MID_W * BANKED_X, FREE_Y),
		size = UDim2.fromScale(MID_W * BANKED_W, LINES_H),
		zIndex = Builder.blockTop(body) + 1,
	})
	-- Every prize's odds, one per row, in a table this button opens over the wheel (paid spins link here).
	local listFrame = buildOddsTable(body)
	oddsTable = listFrame
	local button: Frame
	button = Builder.blockButton({
		parent = body,
		name = "OddsButton",
		text = Strings.SPIN_ODDS_SHOW,
		color = Theme.Colors.Select,
		position = UDim2.fromScale(MID_X, ODDS_Y),
		size = UDim2.fromScale(MID_W, ODDS_H),
		textSize = Theme.TextSize.Body,
		rows = Builder.blockButtonRows(ODDS_H * PANEL_H),
		hit = true,
		zIndex = Builder.blockTop(body),
	}, function()
		listFrame.Visible = not listFrame.Visible
		setButtonText(button, if listFrame.Visible then Strings.SPIN_ODDS_HIDE else Strings.SPIN_ODDS_SHOW)
		local card = socialCard
		if card and listFrame.Visible then
			setSocialShown(card, false) -- one card over the wheel at a time
			local opener = socialButton
			if opener then
				setButtonText(opener, Strings.GIFTS_GROUP_FRIENDS)
			end
		end
	end)
	oddsButton = button

	-- The social asks: one button under the odds button; it opens the group and invite card over the wheel's column.
	local card = buildSocial(body)
	socialCard = card
	local opener: Frame
	opener = Builder.blockButton({
		parent = body,
		name = "SocialButton",
		text = Strings.GIFTS_GROUP_FRIENDS,
		color = if Builder.console19C() then Theme.Colors.Select else Theme.Colors.Featured, -- 19C: a secondary action is the cream pill, not an amber bar
		position = UDim2.fromScale(MID_X, GROUP_Y),
		size = UDim2.fromScale(MID_W, GROUP_H),
		textSize = Theme.TextSize.Body,
		rows = Builder.blockButtonRows(GROUP_H * PANEL_H),
		hit = true,
		zIndex = Builder.blockTop(body),
	}, function()
		setSocialShown(card, not card.Visible)
		setButtonText(opener, if card.Visible then Strings.GIFTS_SOCIAL_BACK else Strings.GIFTS_GROUP_FRIENDS)
		if card.Visible then
			listFrame.Visible = false -- one card over the wheel at a time
			setButtonText(button, Strings.SPIN_ODDS_SHOW)
		end
	end)
	socialButton = opener

	-- Server pushes: redraw whenever the mirror changes (cheap while closed: refresh returns early).
	State.OnChanged("gifts", function()
		claimedLocal = {} -- the push is the truth again
		refresh()
		if panel then
			Builder.stripDarkStrokes(panel)
		end
	end)
	Builder.stripDarkStrokes(body)
end

-- Public API -------------------------------------------------------------

function GiftsScreen.IsOpen(): boolean
	return open
end

function GiftsScreen.Open()
	build()
	local root, body = gui, panel
	if open or not root or not body then
		return
	end
	open = true
	task.defer(Builder.stripDarkStrokes, body) -- the first refresh recolours the Day chips and Claim words
	-- The odds table opens shut: the wheel first, the full list one tap away.
	local odds, oddsBtn = oddsTable, oddsButton
	if odds and oddsBtn then
		odds.Visible = false
		setButtonText(oddsBtn, Strings.SPIN_ODDS_SHOW)
	end
	local card, opener = socialCard, socialButton
	if card and opener then
		setSocialShown(card, false)
		setButtonText(opener, Strings.GIFTS_GROUP_FRIENDS)
	end
	refresh()
	root.Enabled = true
	Builder.open(body)
	task.spawn(fetchSocial)
end

function GiftsScreen.Close()
	if not open then
		return
	end
	open = false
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

function GiftsScreen.Toggle()
	if open then
		GiftsScreen.Close()
	else
		GiftsScreen.Open()
	end
end

-- A reward list as one line ("500 Scrap, 3 x Twig Lure, 2 free spin"), for the group line, the invite line
-- and the bootstrap's referral toasts.
function GiftsScreen.RewardText(rewards: { Social.Reward }): string
	return rewardListText(rewards)
end

-- The bootstrap's hook for SocialChanged: the server's new group state, drawn at once if the screen is up.
function GiftsScreen.SetSocial(snapshot: SocialSnapshot)
	socialSeq += 1
	social = snapshot
	refreshSocial()
end

-- The bootstrap's hook for an egg: the server's GrantResult for a hatched alien, to show as a Reveal.
function GiftsScreen.OnGrant(callback: (Types.GrantResult) -> ())
	onGrant = callback
end

return GiftsScreen
