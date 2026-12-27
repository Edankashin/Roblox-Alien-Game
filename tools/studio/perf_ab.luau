-- tools/studio/perf_ab.luau: the controlled A/B reading for Round 19C's closeout (paste the body into the Studio tool's Client data model).
-- Same five cameras as perf_five.luau, but 30 seconds a camera after a 3 second settle, started at a fixed time since Play so the crash
-- effects are the same age in every run. Reports per camera: frames, median, p95, worst frame, frames over 50 ms, draw calls, shadow
-- triangles; then memory. Run B-C-C-B then C-B-B-C; a gap only counts when it repeats in every pair.
local Stats = game:GetService("Stats")
local RS = game:GetService("RunService")
local START_AT = 75 -- seconds since the client started: wait until then before the first camera
local SAMPLE = 30
local cam = workspace.CurrentCamera
local views = {
	{ "camp", Vector3.new(30, 14, 40), Vector3.new(0, 4, -17) },
	{ "falls", Vector3.new(176, 14, -150), Vector3.new(176, 6, -190) },
	{ "glade", Vector3.new(-160, 10, 30), Vector3.new(-185, 5, 24) },
	{ "lake", Vector3.new(100, 16, 110), Vector3.new(113, 3, 135) },
	{ "overlook", Vector3.new(-7, 40, -60), Vector3.new(0, 4, 0) },
}
while time() < START_AT do
	task.wait(0.5)
end
local out = { ("started at t=%.0f s, clock %.1f"):format(time(), game:GetService("Lighting").ClockTime) }
cam.CameraType = Enum.CameraType.Scriptable
for _, v in views do
	cam.CFrame = CFrame.lookAt(v[2], v[3])
	local settle = os.clock()
	while os.clock() - settle < 3 do
		RS.RenderStepped:Wait()
	end
	local t = {}
	local begin = os.clock()
	while os.clock() - begin < SAMPLE do
		table.insert(t, RS.RenderStepped:Wait())
	end
	table.sort(t)
	local n = #t
	local over = 0
	for _, dt in t do
		if dt > 0.05 then
			over += 1
		end
	end
	local dc, sh = "?", "?"
	pcall(function()
		dc = Stats.SceneDrawcallCount
		sh = Stats.ShadowsTriangleCount
	end)
	table.insert(out, ("%s frames %d median %.1f p95 %.1f worst %.1f over50ms %d draws %s shadowTris %s"):format(v[1], n, t[math.ceil(n * 0.5)] * 1000, t[math.ceil(n * 0.95)] * 1000, t[n] * 1000, over, tostring(dc), tostring(sh)))
end
cam.CameraType = Enum.CameraType.Custom
table.insert(out, ("memory %.0f MB, ended at t=%.0f s, clock %.1f"):format(Stats:GetTotalMemoryUsageMb(), time(), game:GetService("Lighting").ClockTime))
return table.concat(out, "\n")
