-- MODE try: builds the groups in ServerStorage.ZZMesh and shows them in workspace.ZZPreview, without uploading.
-- MODE upload: also uploads every group as a mesh and keeps a template in ReplicatedStorage.Meshes. Attribute Mid = its place in the model.
local AS, ES = game:GetService("AssetService"), game:GetService("EncodingService")
local DEST, NAMES, UPLOAD = game:GetService("ReplicatedStorage"), "NAMELIST", "MODE" == "upload"
local function folder(p, n) local f = p:FindFirstChild(n) or Instance.new("Folder") f.Name = n f.Parent = p return f end
local store = UPLOAD and folder(DEST, "Meshes") or folder(workspace, "ZZPreview")
local out = {}
local todo = {}
for _, g in game.ServerStorage.ZZMesh:GetChildren() do if NAMES == "" or (" " .. NAMES .. " "):find(" " .. g.Name .. " ", 1, true) then table.insert(todo, g) end end
local busy = 0
local function one(g)
	local parts = {} for i = 1, #g:GetChildren() do parts[i] = g[tostring(i)].Value end
	local b = ES:Base64Decode(buffer.fromstring(table.concat(parts)))
	local nv, nt, mid, half = g:GetAttribute("V"), g:GetAttribute("T"), g:GetAttribute("Mid"), g:GetAttribute("Half")
	local em = AS:CreateEditableMesh()
	local v, n, c = table.create(nv), table.create(nv), table.create(nv)
	local pn, pc, pt = nv * 6, nv * 9, nv * 12
	local colors = {}
	for i = 0, nv - 1 do
		v[i] = em:AddVertex(Vector3.new(buffer.readi16(b, i * 6) / 32000 * half.X, buffer.readi16(b, i * 6 + 2) / 32000 * half.Y, buffer.readi16(b, i * 6 + 4) / 32000 * half.Z))
		n[i] = em:AddNormal(Vector3.new(buffer.readi8(b, pn + i * 3), buffer.readi8(b, pn + i * 3 + 1), buffer.readi8(b, pn + i * 3 + 2)).Unit)
		local r, gg, bb = buffer.readu8(b, pc + i * 3), buffer.readu8(b, pc + i * 3 + 1), buffer.readu8(b, pc + i * 3 + 2)
		local k = r * 65536 + gg * 256 + bb
		colors[k] = colors[k] or em:AddColor(Color3.fromRGB(r, gg, bb), 1)
		c[i] = colors[k]
	end
	local bad = 0
	for t = 0, nt - 1 do
		local x, y, z = buffer.readu16(b, pt + t * 6), buffer.readu16(b, pt + t * 6 + 2), buffer.readu16(b, pt + t * 6 + 4)
		local ok, f = pcall(em.AddTriangle, em, v[x], v[y], v[z])
		if ok and f then em:SetFaceNormals(f, { n[x], n[y], n[z] }) em:SetFaceColors(f, { c[x], c[y], c[z] }) else bad += 1 end
		if t % 3000 == 0 then task.wait() end
	end
	if not UPLOAD then
		local mp = AS:CreateMeshPartAsync(Content.fromObject(em), { CollisionFidelity = Enum.CollisionFidelity.Box })
		mp.Name = g.Name mp.Anchored = true mp.Color = Color3.new(1, 1, 1) mp.Material = Enum.Material[g:GetAttribute("Mat")] mp.Size = half * 2 mp.CFrame = CFrame.new(mid + Vector3.new(0, 50, 0))
		local old = store:FindFirstChild(g.Name) if old then old:Destroy() end
		mp.Parent = store
		table.insert(out, string.format("%s try v%d t%d bad %d size %s", g.Name, nv, nt, bad, tostring(mp.Size)))
		return
	end
	local ok, res, id
	for try = 1, 4 do
		ok, res, id = pcall(function() return AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = "GAMENAME " .. g.Name, Description = "Made for GAMENAME" }) end)
		if ok and type(id) == "number" then break end
		task.wait(try * 1.5)
	end
	if not ok or type(id) ~= "number" then table.insert(out, g.Name .. " FAILED " .. tostring(res) .. " " .. tostring(id)) em:Destroy() return end
	local mp
	for try = 1, 6 do
		local ok2, m = pcall(function() return AS:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. tostring(id)), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Automatic }) end)
		if ok2 then mp = m break end
		task.wait(1.5)
	end
	if not mp then table.insert(out, g.Name .. " uploaded " .. tostring(id) .. " but no part yet") em:Destroy() return end
	mp.Name = g.Name mp.Anchored = true mp.CanCollide = false mp.CanTouch = false mp.CanQuery = false mp.Color = Color3.new(1, 1, 1)
	mp.Material = Enum.Material[g:GetAttribute("Mat")] mp.Size = half * 2 mp.CFrame = CFrame.new(mid) mp:SetAttribute("Mid", mid)
	local old = store:FindFirstChild(g.Name) if old then old:Destroy() end
	mp.Parent = store
	table.insert(out, string.format("%s %s v%d t%d bad %d size %s want %s", g.Name, tostring(id), nv, nt, bad, tostring(mp.MeshSize), tostring(half * 2)))
	em:Destroy()
end
for w = 1, 4 do
	busy += 1
	task.spawn(function()
		while #todo > 0 do local g = table.remove(todo, 1) local ok, e = pcall(one, g) if not ok then table.insert(out, g.Name .. " ERROR " .. tostring(e)) end end
		busy -= 1
	end)
end
while busy > 0 do task.wait(0.1) end
return table.concat(out, "\n")
