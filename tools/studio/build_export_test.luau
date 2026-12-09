-- Builds a hullpaint export in the open place from a payload on localhost, as an EditableMesh (no upload). Test only.
local Http = game:GetService("HttpService")
local AssetService = game:GetService("AssetService")
local NAME, URL = ...
local data = Http:JSONDecode(Http:GetAsync(URL))
local m = data.meta
local q = {}
for n in string.gmatch(data.quads, "-?%d+") do q[#q + 1] = tonumber(n) end
local W, H = m.width, m.used
local F = m.fine or 1 -- board pixels per cube face (recipe FINE)
local K = math.max(1, math.floor(1024 / math.max(W, H))) -- image pixels per texel, kept within the 1024 EditableImage limit
K = math.min(K, 4)
local s = m.height / m.tall
local em = AssetService:CreateEditableMesh()
local normals = {}
local function P(x, y, z) return Vector3.new(-(x - m.cx) * s, (z - m.z0) * s, (y - m.cy) * s) end
local count = 0
for i = 1, #q, 9 do
	local axis, sign, layer, a, a2, b, b2, px, py = q[i], q[i+1], q[i+2], q[i+3], q[i+4], q[i+5], q[i+6], q[i+7], q[i+8]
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
	if not normals[key] then normals[key] = em:AddNormal(Vector3.new(-nv[1], nv[3], nv[2])) end
	local n = normals[key]
	local f1 = em:AddTriangle(vs[1], vs[2], vs[3]); local f2 = em:AddTriangle(vs[1], vs[3], vs[4])
	em:SetFaceUVs(f1, { uvs[1], uvs[2], uvs[3] }); em:SetFaceUVs(f2, { uvs[1], uvs[3], uvs[4] })
	em:SetFaceNormals(f1, { n, n, n }); em:SetFaceNormals(f2, { n, n, n })
	count += 2
	if count % 800 == 0 then task.wait() end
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
local mp = AssetService:CreateMeshPartAsync(Content.fromObject(em))
mp.TextureContent = Content.fromObject(ei)
mp.Name = NAME; mp.Anchored = true; mp.CanCollide = false
local folder = workspace:FindFirstChild("TMP_ModelTest")
if not folder then folder = Instance.new("Folder"); folder.Name = "TMP_ModelTest"; folder.Parent = workspace end
local old = folder:FindFirstChild(NAME); if old then old:Destroy() end
mp.Parent = folder
return mp, count
