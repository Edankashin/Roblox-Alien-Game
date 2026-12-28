-- tools/studio/stall_recorder.luau: finds out WHEN and WHY a frame stalls (R-ASK-037, the 1.7 s "glade" stall). A ModuleScript body: in Edit,
-- put it in ReplicatedStorage as "StallRecorder" for the session (never in the project files). Soon after Play starts, on the Client:
--   return require(game.ReplicatedStorage.StallRecorder)(require("@rbx/LibMP"), "std")
-- It returns at once and works on in the background, so no tool call is open while it measures. Read the result afterwards with
--   return game.ReplicatedStorage.StallReport.Value
-- Modes: "clock" = the player's own camera for 100 s from t=40 (the Server sets Workspace.DevForceNight true/false meanwhile); "std" = perf_ab's five cameras; "swap" = the same with glade and overlook exchanged; "still" = the player's own camera, untouched.
-- With LibMP it also takes a MicroProfiler snapshot right after each frame over CAPTURE_AT seconds and lists where the time went; nil = no profiler (the timings alone need none).
return function(LibMP: any, MODE: string): string
	local START_AT, SAMPLE, SETTLE = 75, 30, 3
	local SLOW, CAPTURE_AT = 0.05, 0.25

	local Stats = game:GetService("Stats")
	local RS = game:GetService("RunService")
	local Lighting = game:GetService("Lighting")
	local RepS = game:GetService("ReplicatedStorage")
	local views = {
		camp = { Vector3.new(30, 14, 40), Vector3.new(0, 4, -17) },
		falls = { Vector3.new(176, 14, -150), Vector3.new(176, 6, -190) },
		glade = { Vector3.new(-160, 10, 30), Vector3.new(-185, 5, 24) },
		lake = { Vector3.new(100, 16, 110), Vector3.new(113, 3, 135) },
		overlook = { Vector3.new(-7, 40, -60), Vector3.new(0, 4, 0) },
	}
	local order = if MODE == "swap" then { "camp", "falls", "overlook", "lake", "glade" } else { "camp", "falls", "glade", "lake", "overlook" }

	local out = Instance.new("StringValue")
	out.Name = "StallReport"
	out.Value = "running"
	out.Parent = RepS

	local function analyse(buf: buffer): string
		local s = LibMP.Session.OpenFromBuffer(buf)
		if not s then
			return "  (no session)"
		end
		local ms = s:FetchGlobalDesc().TickToMsCpu
		local worst, worstMs = 0, 0
		for f = s:GetFrameIdMin(), s:GetFrameIdMax() do
			local d = s:FetchFrameDesc(f)
			local t = if d then (d.TickEndCpu - d.TickStartCpu) * ms else 0
			if t > worstMs then
				worst, worstMs = f, t
			end
		end
		local rows = {}
		local it = s:CreateLogIterator()
		it:Configure({ SkipGpuThreads = true, SkipEvents = true, EmitThreadFrameEnd = true })
		it:RewindTo(worst, worst)
		local st = it:GetState()
		local frameStart = s:FetchFrameDesc(worst).TickStartCpu
		local function add(threadId, timerId, a, b, depth)
			local t = (b - a) * ms
			if t >= 20 then
				table.insert(rows, { th = threadId, id = timerId, t = t, at = (a - frameStart) * ms, d = depth })
			end
		end
		while it:Step() do
			if st:IsThreadFrameEnd() then
				for d = st:ThreadStackDepth() - 1, 0, -1 do
					local el = it:GetCurrentThreadStackElement(d)
					if el then
						add(st:ThreadId(), el:EnterTimerId(), el:EnterTimestampFrameLocal(), st:Timestamp(), d)
					end
				end
			elseif st:IsExit() and not st:ThreadStackWasOverflowed() then
				local a = frameStart
				local d = st:ThreadStackDepth()
				if not st:ThreadStackIsUnderflowed() then
					a = it:GetCurrentThreadStackElement(d):EnterTimestampFrameLocal()
				end
				add(st:ThreadId(), st:TimerId(), a, st:Timestamp(), d)
			end
		end
		it:Dispose()
		table.sort(rows, function(x, y)
			if x.th ~= y.th then
				return x.th < y.th
			end
			return if x.at ~= y.at then x.at < y.at else x.d < y.d
		end)
		local text = { ("  profiler: worst frame %d (abs %d) %.0f ms"):format(worst, s:FetchFrameDesc(worst).FrameAbsoluteId, worstMs) }
		for i = 1, math.min(#rows, 70) do
			local r = rows[i]
			local td = s:FetchTimerDesc(r.id)
			table.insert(text, ("  [%s] %s%s %.0f ms at %.0f (depth %d)"):format(s:FetchThreadDesc(r.th).ThreadName, string.rep(".", r.d), td.TimerName, r.t, r.at, r.d))
		end
		s:Dispose()
		return table.concat(text, "\n")
	end

	task.spawn(function()
		local lines, slow, buffers = {}, {}, {}
		local adds, removes = 0, 0
		local label = "wait"
		workspace.DescendantAdded:Connect(function()
			adds += 1
		end)
		workspace.DescendantRemoving:Connect(function()
			removes += 1
		end)
		local tags = Enum.DeveloperMemoryTag:GetEnumItems()
		local before = {}
		local function mem()
			local t = {}
			for _, tag in tags do
				t[tag.Name] = Stats:GetMemoryUsageMbForTag(tag)
			end
			return t
		end
		before = mem()
		if LibMP then
			LibMP.Control:EnableProfiler(true)
			LibMP.Control:EnableCapture(true)
			LibMP.Control:SetFrameLimit(32)
		end
		local count: { [string]: number } = {}
		local wantCapture = -1
		local lastMem = os.clock()
		local gc0 = gcinfo()
		local conn = RS.RenderStepped:Connect(function(dt)
			count[label] = (count[label] or 0) + 1
			if dt > SLOW then
				local now = mem()
				local diff = {}
				for k, v in now do
					if math.abs(v - before[k]) > 1.5 then
						table.insert(diff, ("%s %+.0f"):format(k, v - before[k]))
					end
				end
				before = now
				table.insert(slow, ("t=%.2f server=%.2f %s %.0f ms clock %.2f adds %d removes %d luau %+.0f MB inst %d | %s"):format(time(), workspace:GetServerTimeNow() % 10000, label, dt * 1000, Lighting.ClockTime, adds, removes, (gcinfo() - gc0) / 1024, Stats.InstanceCount, table.concat(diff, ", ")))
				if LibMP and dt > CAPTURE_AT and #buffers < 6 and time() > (if MODE == "clock" then 40 else START_AT) then
					wantCapture = 2
				end
			elseif os.clock() - lastMem > 1 and dt < 0.03 then
				lastMem = os.clock()
				before = mem()
			end
			gc0 = gcinfo()
			adds, removes = 0, 0
			if wantCapture >= 0 then
				wantCapture -= 1
				if wantCapture == 0 then
					table.insert(buffers, { at = time(), b = LibMP.Control:CaptureToBufferSync() })
					wantCapture = -1
				end
			end
		end)
		while time() < (if MODE == "clock" then 40 else START_AT) do
			task.wait(0.25)
		end
		if MODE == "clock" then
			order = { "still" }
			SAMPLE = 100
		end
		local cam = workspace.CurrentCamera
		for _, name in order do
			label = name
			local begin = os.clock()
			while os.clock() - begin < SETTLE + SAMPLE do
				if views[name] and MODE ~= "still" then
					cam.CameraType = Enum.CameraType.Scriptable
					cam.CFrame = CFrame.lookAt(views[name][1], views[name][2])
				end
				RS.RenderStepped:Wait()
			end
		end
		conn:Disconnect()
		cam.CameraType = Enum.CameraType.Custom
		for _, name in { "wait", table.unpack(order) } do
			table.insert(lines, ("%s: %d frames"):format(name, count[name] or 0))
		end
		table.insert(lines, ("%d slow frames over %.0f ms:"):format(#slow, SLOW * 1000))
		for _, s in slow do
			table.insert(lines, s)
		end
		for _, b in buffers do
			table.insert(lines, ("snapshot taken at t=%.2f"):format(b.at))
			local ok, r = pcall(analyse, b.b)
			table.insert(lines, if ok then r else "  analyse failed: " .. tostring(r))
		end
		table.insert(lines, ("ended t=%.0f memory %.0f MB"):format(time(), Stats:GetTotalMemoryUsageMb()))
		out.Value = "MODE " .. MODE .. "\n" .. table.concat(lines, "\n")
	end)
	return ("recorder on at t=%.1f"):format(time())
end
