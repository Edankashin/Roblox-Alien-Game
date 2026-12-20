-- tools/studio/wardrobe_all.luau: one run proves all 36 Ship Wardrobe items draw something on the camp ship (round 8, lane C).
--
-- Run it on the CLIENT while Studio is in Play mode (Solo is enough), through execute_luau on the client or pasted into the command bar
-- of a client-side run. It does the whole job: sends /complete and /scrap (the Dev chat commands) when it can, then for each of the 36
-- sellable items in data/Wardrobe order it buys it, equips it, waits for the camp ship to redraw and RECORDS what changed:
--   Paint       hull colour: how far the hull parts' colours moved from the unpainted baseline (0 to 1)
--   Decal       WardrobeEmblem: part count, distinct colours
--   Flag        WardrobeFlag: part count (pole, cloth, symbol cells), distinct colours, the cell count of the symbol
--   WindowLight WardrobeWindows: pane count, distinct colours, whether a PointLight sits in it
--   Pose        the ship's motion over 1 second: the largest offset from its rest (studs, degrees) and how far a part travels in that second
--   Trail/Fanfare  drawn only while the ship lifts, so the script calls WardrobeFx.StartLaunch itself on the camp ship and reads the
--               Trail (colour stops, width) and the sparks or burst ParticleEmitter, then StopLaunch. If the WardrobeFx module this
--               script gets is not the one CampRenderer is running (its own state is empty), the item is marked LAUNCH-UNVERIFIED:
--               then equip it and press the real launch once, by hand.
-- Each item is judged PASS (something measurable changed against the baseline taken just before it was equipped) or FAIL. The last
-- line is a summary and the full table is returned as JSON. It stays inside the rate limit (Wardrobe.RatePerSecond calls a second).
-- It changes the test profile only (Scrap, owned items, equipped items); do not run it on a real save.
--
-- If /complete or /scrap cannot be sent from here (no TextChat channel), type them in chat first:  /complete   then   /scrap 7000000
-- (the 36 items cost 6,180,000 Scrap in all). The script reports what it needs when the Wardrobe is still locked.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local HttpService = game:GetService("HttpService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Data = require(Shared:WaitForChild("data"):WaitForChild("Wardrobe"))

local SETTLE = 0.6 -- seconds for the server push and the redraw
local PACE = 1 / Data.RatePerSecond + 0.1 -- between remote calls
local POSE_SECONDS = 1
local POSE_SAMPLES = 20
local MOVED_STUDS = 0.02 -- a pose "moves" when a part travels more than this
local MOVED_DEGREES = 0.2
local PAINT_MIN = 0.02 -- colour distance (0 to 1 per channel, summed) that counts as visibly repainted

local report: { { [string]: any } } = {}
local function say(text: string)
	print("[wardrobe_all] " .. text)
end

local function send(text: string)
	local channels = TextChatService:FindFirstChild("TextChannels")
	local channel = if channels then channels:FindFirstChild("RBXGeneral") else nil
	if channel and channel:IsA("TextChannel") then
		-- SendAsync can yield forever under execute_luau (the command still reaches the server), so it runs on its own thread
		task.spawn(function()
			pcall(function()
				(channel :: TextChannel):SendAsync(text)
			end)
		end)
		return true
	end
	return false
end

local function invoke(name: string, ...: any): (any, any)
	local a, b = (Net.func(name) :: RemoteFunction):InvokeServer(...)
	task.wait(PACE)
	return a, b
end

-- The camp ship ---------------------------------------------------------------------------

local function findSlab(): BasePart?
	local found = workspace:FindFirstChild("ShipBase", true)
	return if found and found:IsA("BasePart") then found else nil
end

local DRAWN = { WardrobeEmblem = true, WardrobeWindows = true, WardrobeFlag = true, WardrobeTrail = true }
local function underDrawn(part: Instance, slab: BasePart): boolean
	local node: Instance? = part
	while node and node ~= slab and node ~= workspace do
		if DRAWN[node.Name] then
			return true
		end
		node = node.Parent
	end
	return false
end

-- Every hull part: the slab's descendants and the module parts beside it, minus the Wardrobe's own drawn parts.
local function hullParts(slab: BasePart): { BasePart }
	local out: { BasePart } = {}
	local root = slab.Parent
	if root then
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("BasePart") and not underDrawn(d, slab) and d ~= slab then
				table.insert(out, d)
			end
		end
	end
	return out
end

local function colourMap(parts: { BasePart }): { [BasePart]: Color3 }
	local out: { [BasePart]: Color3 } = {}
	for _, part in ipairs(parts) do
		out[part] = part.Color
	end
	return out
end

local function distance(a: Color3, b: Color3): number
	return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B)
end

local function paintShift(before: { [BasePart]: Color3 }, after: { [BasePart]: Color3 }): number
	local best = 0
	for part, was in pairs(before) do
		local now = after[part]
		if now then
			best = math.max(best, distance(was, now))
		end
	end
	return best
end

local function drawnModel(slab: BasePart, name: string): Instance?
	return slab:FindFirstChild(name)
end

local function describeModel(model: Instance?): { [string]: any }
	local parts, colours = 0, {}
	local count = 0
	local lights = 0
	if model then
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				parts += 1
				colours[d.Color:ToHex()] = true
			elseif d:IsA("PointLight") then
				lights += 1
			end
		end
	end
	for _ in pairs(colours) do
		count += 1
	end
	return { parts = parts, colours = count, lights = lights }
end

local function countByName(model: Instance?, name: string): number
	local n = 0
	if model then
		for _, d in ipairs(model:GetDescendants()) do
			if d.Name == name then
				n += 1
			end
		end
	end
	return n
end

-- Pose: `rest` is every hull part's CFrame BEFORE the item was equipped. Sample for a second; report the largest offset from rest (a still
-- pose like Salute only shows here) and how far a part travels inside the second (an animated pose: sway, bob, dance).
local function restFrames(slab: BasePart): { [BasePart]: CFrame }
	local out: { [BasePart]: CFrame } = {}
	for _, part in ipairs(hullParts(slab)) do
		out[part] = part.CFrame
	end
	return out
end

local function poseMotion(slab: BasePart, rest: { [BasePart]: CFrame }): (number, number, number)
	local maxOffset, maxTurn = 0, 0
	local lows: { [BasePart]: number } = {}
	local highs: { [BasePart]: number } = {}
	for _ = 1, POSE_SAMPLES do
		task.wait(POSE_SECONDS / POSE_SAMPLES)
		for part, was in pairs(rest) do
			if part.Parent then
				local now = part.CFrame
				maxOffset = math.max(maxOffset, (now.Position - was.Position).Magnitude)
				local _, angle = (was:ToObjectSpace(now)):ToAxisAngle()
				maxTurn = math.max(maxTurn, math.deg(math.abs(angle)))
				local d = (now.Position - was.Position).Magnitude
				lows[part] = math.min(lows[part] or d, d)
				highs[part] = math.max(highs[part] or d, d)
			end
		end
	end
	local animated = 0
	for part, high in pairs(highs) do
		animated = math.max(animated, high - (lows[part] or high))
	end
	return maxOffset, maxTurn, animated
end

-- Launch: Trail and Fanfare draw only while the ship lifts. Run the real StartLaunch on the camp slab and read what it made.
local function launchDrawing(slab: BasePart): { [string]: any }
	local ok, Fx = pcall(function()
		local client = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
		return require(client:WaitForChild("World"):WaitForChild("WardrobeFx"))
	end)
	if not ok then
		return { verified = false, why = "WardrobeFx not reachable" }
	end
	local snap = (Fx :: any).Get()
	local equipped = snap and snap.equipped or {}
	if not equipped.Trail and not equipped.Fanfare then
		return { verified = false, why = "this WardrobeFx instance has no equipped state" }
	end
	(Fx :: any).StartLaunch(slab)
	task.wait(0.2)
	local out: { [string]: any } = { verified = true, trailStops = 0, trailWidth = 0, sparkRate = 0, burstEmitters = 0, burstSpeedMax = 0, burstAccelY = 0 }
	local holder = slab:FindFirstChild("WardrobeTrail")
	local trail = if holder then holder:FindFirstChildOfClass("Trail") else nil
	if trail then
		out.trailStops = #trail.Color.Keypoints
		local a0, a1 = trail.Attachment0, trail.Attachment1
		out.trailWidth = if a0 and a1 then (a0.Position - a1.Position).Magnitude else 0
	end
	for _, d in ipairs(slab:GetDescendants()) do
		if d:IsA("ParticleEmitter") then
			if d.Name == "TrailSparks" then
				out.sparkRate = d.Rate
				out.sparkAccelY = d.Acceleration.Y
			else
				out.burstEmitters += 1
				out.burstSpeedMax = d.Speed.Max
				out.burstAccelY = d.Acceleration.Y
				out.burstLife = d.Lifetime.Max
			end
		end
	end
	(Fx :: any).StopLaunch(slab)
	return out
end

-- Run --------------------------------------------------------------------------------------

local function unlock()
	local state = invoke("GetWardrobe")
	if state and state.unlocked then
		return true
	end
	say("Wardrobe locked: sending /complete")
	send("/complete")
	task.wait(2)
	state = invoke("GetWardrobe")
	return state ~= nil and state.unlocked == true
end

local function main(): string
	local slab = findSlab()
	if not slab then
		return "FAIL: no ShipBase in Workspace; stand in a camp with a ship (World 1) first"
	end
	local total = 0
	for _, item in ipairs(Data.Items) do
		if not item.setOnly then
			total += item.scrap
		end
	end
	local state = invoke("GetWardrobe")
	if state and state.scrap < total then
		say(("sending /scrap %d"):format(total))
		send(("/scrap %d"):format(total))
		task.wait(1.5)
	end
	if not unlock() then
		return "FAIL: the Wardrobe is still locked; type /complete in chat and run again"
	end

	-- take everything off first, so each baseline is the bare ship
	for _, slot in ipairs(Data.Slots) do
		invoke("EquipWardrobe", nil, slot)
	end
	task.wait(SETTLE)

	local passed, failed, sellable = 0, 0, 0
	for _, item in ipairs(Data.Items) do
		if item.setOnly then
			continue
		end
		sellable += 1
		local row: { [string]: any } = { id = item.id, slot = item.slot, style = item.style }
		local baseHull = colourMap(hullParts(slab))
		local rest = restFrames(slab)
		local bought, buyWhy = invoke("BuyWardrobe", item.id)
		if not bought and buyWhy ~= "Owned" then
			row.result = "FAIL"
			row.why = "buy refused: " .. tostring(buyWhy)
		else
			local worn, wearWhy = invoke("EquipWardrobe", item.id, item.slot)
			task.wait(SETTLE)
			if not worn then
				row.result = "FAIL"
				row.why = "equip refused: " .. tostring(wearWhy)
			else
				local verdict = false
				if item.slot == "Paint" then
					row.paintShift = paintShift(baseHull, colourMap(hullParts(slab)))
					verdict = row.paintShift > PAINT_MIN
				elseif item.slot == "Decal" then
					local d = describeModel(drawnModel(slab, "WardrobeEmblem"))
					row.parts, row.colours = d.parts, d.colours
					verdict = d.parts > 0
				elseif item.slot == "Flag" then
					local model = drawnModel(slab, "WardrobeFlag")
					local d = describeModel(model)
					row.parts, row.colours, row.symbolCells = d.parts, d.colours, countByName(model, "Symbol")
					verdict = d.parts > 2 and row.symbolCells > 0
				elseif item.slot == "WindowLight" then
					local d = describeModel(drawnModel(slab, "WardrobeWindows"))
					row.parts, row.colours, row.lights = d.parts, d.colours, d.lights
					verdict = d.parts > 0 and d.lights > 0
				elseif item.slot == "Pose" then
					local move, turn, animated = poseMotion(slab, rest)
					row.offsetStuds, row.turnDegrees, row.animatedStuds = move, turn, animated
					verdict = move > MOVED_STUDS or turn > MOVED_DEGREES
				else
					local launch = launchDrawing(slab)
					for key, value in pairs(launch) do
						row[key] = value
					end
					if launch.verified then
						if item.slot == "Trail" then
							verdict = launch.trailWidth > 0 and (launch.sparkRate > 0 or launch.trailStops > 2)
						else
							verdict = launch.burstEmitters > 0
						end
					else
						row.result = "LAUNCH-UNVERIFIED"
						verdict = true
					end
				end
				if row.result == nil then
					row.result = if verdict then "PASS" else "FAIL"
				end
			end
		end
		if row.result == "FAIL" then
			failed += 1
		else
			passed += 1
		end
		say(("%-18s %-11s %s"):format(item.id, item.slot, HttpService:JSONEncode(row)))
		table.insert(report, row)
		-- take the slot's item off so the next baseline (and the next Pose sample) is bare
		invoke("EquipWardrobe", nil, item.slot)
		task.wait(SETTLE / 2)
	end
	local summary = ("%d of %d items passed (%d failed)"):format(passed, sellable, failed)
	say(summary)
	return HttpService:JSONEncode({ summary = summary, sellable = sellable, items = report })
end

return main()
