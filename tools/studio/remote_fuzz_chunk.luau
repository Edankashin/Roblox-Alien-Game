local FROM, TO = __FROM__, __TO__
local R = game.ReplicatedStorage.Shared.Remotes
local H = game:GetService("HttpService")
local function profile() local p task.spawn(function() p = R.GetProfile:InvokeServer() end) local t = 0 while not p and t < 4 do task.wait(0.05) t += 0.05 end return p end
local function count(p) local n = 0 for _ in p.aliens do n += 1 end return n end
local p = profile()
local uids = {} for uid in p.aliens do table.insert(uids, uid) end table.sort(uids)
local vocab = { uids[1], uids[2], uids[3], "Gather", "Spark", "Build", "Mossbop", "Flapsicle", 1, 2, 0, -1, 1e9, 0.5, 0/0, math.huge, "", "S_catch12", "HauntedNebula", true, false, {}, { uids[1], uids[2] }, { uids[1], uids[1] }, "CompanionSlot", "ExplorerPack", "Common", "Rare", "world", 3, 7, 100000000000, "1", string.rep("x", 300), "LuckyCharm", "SpeedBurst" }
local rng = Random.new(1000 + FROM)
local funcs = {}
for _, r in R:GetChildren() do if r:IsA("RemoteFunction") and r.Name ~= "GetProfile" then table.insert(funcs, r) end end
table.sort(funcs, function(a, b) return a.Name < b.Name end)
local function show(v) if type(v) == "table" then return "{" .. #v .. "}" elseif type(v) == "string" then return '"' .. v:sub(1, 12) .. '"' else return tostring(v) end end
local lines = {}
for i = FROM, math.min(TO, #funcs) do
	local f = funcs[i]
	local s0, a0 = p.scrap, count(p)
	local wins, hung = {}, 0
	for _ = 1, 20 do
		local k = rng:NextInteger(1, 3)
		local args = {}
		for j = 1, k do args[j] = vocab[rng:NextInteger(1, #vocab)] end
		local done, a, b = false, nil, nil
		task.spawn(function() pcall(function() a, b = f:InvokeServer(table.unpack(args, 1, k)) end) done = true end)
		local t = 0
		while not done and t < 2 do task.wait(0.03) t += 0.03 end
		if not done then hung += 1 elseif a == true and #wins < 3 then
			local sa = {} for j = 1, k do sa[j] = show(args[j]) end
			table.insert(wins, "(" .. table.concat(sa, ",") .. ")")
		end
		task.wait(0.1)
	end
	p = profile() or p
	local ds, da = p.scrap - s0, count(p) - a0
	if #wins > 0 or hung > 0 or da ~= 0 or math.abs(ds) > 400 then
		table.insert(lines, string.format("%s: scrap %+d aliens %+d hung %d ok%s", f.Name, ds, da, hung, table.concat(wins, " ")))
	end
end
return #funcs .. " funcs; " .. FROM .. ".." .. TO .. "\n" .. table.concat(lines, "\n")
