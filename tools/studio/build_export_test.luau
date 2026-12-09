-- Builds a hullpaint export in the open place from a payload on localhost, as EditableMeshes (no upload). Test only.
-- Arguments: NAME, URL of the payload export.py wrote (third argument), and optionally a table of sockets { name = {x, y, z} } in studs.
-- One MeshPart per part (Body and each moving part), all with the same texture, in Workspace.TMP_ModelTest.<NAME>; a moving part's
-- pivot (PivotOffset) sits on the rig pivot export.py computed. An older payload without parts builds as one mesh.
-- Returns the model and a report: triangles and size per part, the model's bounding size in studs.
local Http = game:GetService("HttpService")
local AssetService = game:GetService("AssetService")
local NAME, URL, SOCKETS = ...
local data = Http:JSONDecode(Http:GetAsync(URL))
local m = data.meta
local q = {}
for n in string.gmatch(data.quads, "-?%d+") do q[#q + 1] = tonumber(n) end
local W, H = m.width, m.used
local F = m.fine or 1 -- board pixels per cube face (recipe FINE)
local K = math.max(1, math.floor(1024 / math.max(W, H))) -- image pixels per texel, kept within the 1024 EditableImage limit
K = math.min(K, 4)
local STRIDE = m.stride or 9
local names = m.parts or { "", "Body" } -- part index (0-based in the payload) -> name; index 0 is empty space
local s = m.height / m.tall
local function P(x, y, z) return Vector3.new(-(x - m.cx) * s, (z - m.z0) * s, (y - m.cy) * s) end
local meshes, normals, counts = {}, {}, {}
local total = 0
for i = 1, #q, STRIDE do
	local axis, sign, layer, a, a2, b, b2, px, py = q[i], q[i+1], q[i+2], q[i+3], q[i+4], q[i+5], q[i+6], q[i+7], q[i+8]
	local part = if STRIDE >= 10 then q[i+9] else 1
	local em = meshes[part]
	if not em then
		em = AssetService:CreateEditableMesh()
		meshes[part], normals[part], counts[part] = em, {}, 0
	end
	local corners = { {a, b}, {a2 + 1, b}, {a2 + 1, b2 + 1}, {a, b2 + 1} }
	if (sign > 0) == (axis == 1) then corners = { corners[4], corners[3], corners[2], corners[1] } end
	local vs, uvs = {}, {}
	local o1, o2 = (axis == 0) and 2 or 1, (axis == 2) and 2 or 3
	for k, c in corners do
		local p = { 0, 0, 0 }
		p[axis + 1] = layer + ((sign > 0) and 1 or 0); p[o1] = c[1]; p[o2] = c[2]
		vs[k] = em:AddVertex(P(p[1], p[2], p[3]))
		local u = px + (c[1] - a) * F + ((c[1] == a) and 0.02 or -0.02)
		local v = py + (c[2] - b) * F + ((c[2] == b) and 0.02 or -0.02)
		uvs[k] = em:AddUV(Vector2.new(u / W, v / H))
	end
	local nv = { 0, 0, 0 }; nv[axis + 1] = sign
	local key = axis * 2 + ((sign > 0) and 1 or 0)
	if not normals[part][key] then normals[part][key] = em:AddNormal(Vector3.new(-nv[1], nv[3], nv[2])) end
	local n = normals[part][key]
	local f1 = em:AddTriangle(vs[1], vs[2], vs[3]); local f2 = em:AddTriangle(vs[1], vs[3], vs[4])
	em:SetFaceUVs(f1, { uvs[1], uvs[2], uvs[3] }); em:SetFaceUVs(f2, { uvs[1], uvs[3], uvs[4] })
	em:SetFaceNormals(f1, { n, n, n }); em:SetFaceNormals(f2, { n, n, n })
	counts[part] += 2
	total += 2
	if total % 800 == 0 then task.wait() end
end
local ei = AssetService:CreateEditableImage({ Size = Vector2.new(W * K, H * K) })
local buf = buffer.create(W * K * H * K * 4)
local hex = data.hex
for y = 0, H - 1 do
	for x = 0, W - 1 do
		local i = (y * W + x) * 6
		local r, g, b = tonumber(string.sub(hex, i + 1, i + 2), 16), tonumber(string.sub(hex, i + 3, i + 4), 16), tonumber(string.sub(hex, i + 5, i + 6), 16)
		for dy = 0, K - 1 do
			for dx = 0, K - 1 do
				local off = ((y * K + dy) * W * K + x * K + dx) * 4
				buffer.writeu8(buf, off, r); buffer.writeu8(buf, off + 1, g); buffer.writeu8(buf, off + 2, b); buffer.writeu8(buf, off + 3, 255)
			end
		end
	end
	if y % 20 == 0 then task.wait() end
end
ei:WritePixelsBuffer(Vector2.zero, Vector2.new(W * K, H * K), buf)
local folder = workspace:FindFirstChild("TMP_ModelTest")
if not folder then folder = Instance.new("Folder"); folder.Name = "TMP_ModelTest"; folder.Parent = workspace end
local old = folder:FindFirstChild(NAME); if old then old:Destroy() end
local model = Instance.new("Model")
model.Name = NAME
local report = { triangles = total, parts = {} }
for part, em in meshes do
	local name = names[part + 1] or ("Part" .. part)
	local mp = AssetService:CreateMeshPartAsync(Content.fromObject(em))
	mp.TextureContent = Content.fromObject(ei)
	mp.Name = name; mp.Anchored = true; mp.CanCollide = false
	-- The MeshPart stands at the origin and its geometry stays where the vertices were written (model space, feet at Y = 0;
	-- ExtentsCFrame shows the real place, checked 2026-12-09), so the rig pivot in model space is the pivot offset as it is.
	local pv = m.pivots and m.pivots[name]
	if pv then
		mp.PivotOffset = mp.CFrame:ToObjectSpace(CFrame.new(pv[1], pv[2], pv[3]))
	end
	mp.Parent = model
	if name == "Body" then model.PrimaryPart = mp end
	report.parts[name] = { triangles = counts[part], size = mp.Size, position = mp.Position, pivot = pv }
end
local body = model.PrimaryPart
if body and SOCKETS then
	for socket, at in SOCKETS do
		local att = Instance.new("Attachment")
		att.Name = socket
		att.WorldPosition = Vector3.new(at[1], at[2], at[3])
		att.Parent = body
		att.WorldPosition = Vector3.new(at[1], at[2], at[3])
	end
end
model.Parent = folder
local _, size = model:GetBoundingBox()
report.size = size
return model, report
