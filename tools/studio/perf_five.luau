-- tools/studio/perf_five.luau: the five-camera performance reading used since Round 19B (run in the Client data model of a Studio
-- play session, through the Studio tool). 40 settle frames, then 120 timed frames a camera. Frame times are only comparable between
-- builds measured on the same Mac with nothing else running; draw calls and shadow triangles do not depend on load.
local Stats = game:GetService("Stats")
local RS = game:GetService("RunService")
local cam = workspace.CurrentCamera
local views = {
	{ "camp", Vector3.new(30, 14, 40), Vector3.new(0, 4, -17) },
	{ "falls", Vector3.new(176, 14, -150), Vector3.new(176, 6, -190) },
	{ "glade", Vector3.new(-160, 10, 30), Vector3.new(-185, 5, 24) },
	{ "lake", Vector3.new(100, 16, 110), Vector3.new(113, 3, 135) },
	{ "overlook", Vector3.new(-7, 40, -60), Vector3.new(0, 4, 0) },
}
local out = {}
cam.CameraType = Enum.CameraType.Scriptable
for _, v in views do
	cam.CFrame = CFrame.lookAt(v[2], v[3])
	for _ = 1, 40 do
		RS.RenderStepped:Wait()
	end
	local t = {}
	for i = 1, 120 do
		t[i] = RS.RenderStepped:Wait()
	end
	table.sort(t)
	local dc, tris, sh = "?", "?", "?"
	pcall(function()
		dc = Stats.SceneDrawcallCount
		tris = Stats.SceneTriangleCount
		sh = Stats.ShadowsTriangleCount
	end)
	table.insert(out, ("%s p95 %.1f ms median %.1f ms draw %s tris %s shadowTris %s"):format(v[1], t[114] * 1000, t[60] * 1000, tostring(dc), tostring(tris), tostring(sh)))
end
cam.CameraType = Enum.CameraType.Custom
table.insert(out, ("memory %.0f MB"):format(Stats:GetTotalMemoryUsageMb()))
local n, casters = 0, 0
for _, d in workspace:GetDescendants() do
	if d:IsA("BasePart") then
		n += 1
		if d.CastShadow and d.Transparency < 1 then
			casters += 1
		end
	end
end
table.insert(out, "workspace parts " .. n .. " shadow casters " .. casters)
return table.concat(out, "\n")
