-- Terreno do quintal (QG-005): camada de cima pintada por bioma (WriteVoxels, borda ondulada e
-- misturada), morros, caminhos de terra batida, poca com lama, areal com dunas/castelinho/formigueiro,
-- canteiros da horta, cinzas da churrasqueira, rachadura com fio de agua e rampas. Zero partes.
local Workspace = game:GetService("Workspace")
local Kit = require(script.Parent:WaitForChild("Kit"))

local M = {}

local M_ = Enum.Material

-- morros: x, z, raio, altura do topo, material (posicionados fora de caminhos e props)
-- QG-007: reposicionados para o quintal ~2x (entre biomas, longe das trilhas do contrato)
local MORROS = {
	{ -200, -15, 60, 20, M_.Grass },
	{ 230, -140, 80, 28, M_.LeafyGrass },
	{ -170, 300, 55, 14, M_.Grass },
	{ -470, -30, 60, 18, M_.LeafyGrass },
	{ 360, -200, 55, 20, M_.Grass },
	{ 190, 110, 45, 12, M_.Ground },
	{ -130, 180, 40, 10, M_.LeafyGrass },
	{ 150, 380, 50, 14, M_.Grass },
	{ -220, 470, 55, 16, M_.LeafyGrass },
	{ 320, 130, 40, 10, M_.Grass },
	-- borda sul (sobe e some na nevoa), deixando a calcada aberta
	{ -330, 780, 110, 46, M_.LeafyGrass },
	{ -170, 800, 90, 34, M_.Grass },
	{ 300, 830, 110, 50, M_.Ground },
	{ 560, 790, 80, 36, M_.Grass },
	{ -650, 740, 90, 36, M_.Grass },
}

local function cfgCores(t: Terrain)
	t:SetMaterialColor(M_.Ground, Color3.fromRGB(150, 112, 76)) -- terra batida clara (caminhos)
	t:SetMaterialColor(M_.Mud, Color3.fromRGB(86, 64, 46)) -- lama / sombra umida
	t:SetMaterialColor(M_.Grass, Color3.fromRGB(110, 140, 64))
	t:SetMaterialColor(M_.LeafyGrass, Color3.fromRGB(88, 120, 50))
	t:SetMaterialColor(M_.Rock, Color3.fromRGB(150, 142, 130))
	t:SetMaterialColor(M_.Slate, Color3.fromRGB(140, 134, 128)) -- cinza de churrasco
	t:SetMaterialColor(M_.Basalt, Color3.fromRGB(56, 52, 50)) -- fuligem / carvao moido
	t:SetMaterialColor(M_.Sand, Color3.fromRGB(218, 192, 142)) -- areia do parque
	t:SetMaterialColor(M_.Sandstone, Color3.fromRGB(92, 64, 44)) -- terra adubada da horta
	t:SetMaterialColor(M_.Pavement, Color3.fromRGB(176, 170, 160))
	t.WaterColor = Color3.fromRGB(78, 112, 92) -- poca turva esverdeada
	t.WaterTransparency = 0.6
	t.WaterReflectance = 0.65
	t.WaterWaveSize = 0.06
	t.WaterWaveSpeed = 12
	pcall(function()
		t.Decoration = true -- capim decorativo do Terrain (musgo na nossa escala)
	end)
end

-- ===== pintura da camada de cima por bioma =====
local function ruido(x: number, z: number, s: number, seed: number): number
	return math.noise(x / s, z / s, seed)
end

local MAT_BIOMA: { [string]: (number, number, Random) -> Enum.Material } = {
	GramaAlta = function(x, z, rng)
		local n = ruido(x, z, 46, 3.3) + rng:NextNumber(-0.08, 0.08)
		if n > 0.3 then
			return M_.Ground
		elseif n > -0.05 then
			return M_.Grass
		end
		return M_.LeafyGrass
	end,
	Varanda = function(x, z, rng)
		local n = ruido(x, z, 30, 1.7) + rng:NextNumber(-0.1, 0.1)
		return n > 0.15 and M_.Grass or M_.Ground
	end,
	Horta = function(x, z, rng)
		local n = ruido(x, z, 34, 5.1) + rng:NextNumber(-0.1, 0.1)
		if n > 0.2 then
			return M_.LeafyGrass
		end
		return M_.Sandstone
	end,
	Pantanal = function(x, z, rng)
		if Kit.naPoca(x, z, 24 + rng:NextNumber(0, 8)) then
			return M_.Mud
		end
		local n = ruido(x, z, 28, 8.2) + rng:NextNumber(-0.1, 0.1)
		if n > 0.25 then
			return M_.Mud
		end
		return n > -0.1 and M_.LeafyGrass or M_.Grass
	end,
	Areal = function(x, z, rng)
		local n = ruido(x, z, 40, 2.4) + rng:NextNumber(-0.06, 0.06)
		return n > 0.42 and M_.Ground or M_.Sand
	end,
	Churrasqueira = function(x, z, rng)
		local g = Kit.GRELHA
		local d = math.sqrt((x - g.X) ^ 2 + (z - g.Z) ^ 2)
		local n = ruido(x, z, 26, 6.6) + rng:NextNumber(-0.1, 0.1) - d / 300
		if n > 0.05 then
			return M_.Basalt
		elseif n > -0.3 then
			return M_.Slate
		end
		return M_.Ground
	end,
	Raiz = function(x, z, rng)
		local n = ruido(x, z, 24, 4.4) + rng:NextNumber(-0.1, 0.1)
		if n > 0.22 then
			return M_.Mud
		end
		return M_.LeafyGrass
	end,
	Calcada = function(x, z, rng)
		-- QG-009: chao de calcada (cinza), com poeira de terra em manchas; antes Mud/Ground (laranja-marrom)
		local n = ruido(x, z, 30, 9.9) + rng:NextNumber(-0.08, 0.08)
		if n > 0.4 then
			return M_.Ground
		end
		return n > -0.2 and M_.Pavement or M_.Rock
	end,
}

local function pintura(t: Terrain, rng: Random)
	local x0, x1, z0, z1 = -664, 664, -236, 760 -- QG-007: era -464..464, -236..560
	local region = Region3.new(Vector3.new(x0, -4, z0), Vector3.new(x1, 0, z1))
	local nx, nz = (x1 - x0) / 4, (z1 - z0) / 4
	local mats, occ = {}, {}
	for ix = 1, nx do
		local cx = x0 + (ix - 0.5) * 4
		local colM, colO = {}, {}
		local zM, zO = {}, {}
		for iz = 1, nz do
			local cz = z0 + (iz - 0.5) * 4
			local id = Kit.biomaMisto(cx, cz, rng)
			zM[iz] = MAT_BIOMA[id](cx, cz, rng)
			zO[iz] = 1
		end
		colM[1], colO[1] = zM, zO
		mats[ix], occ[ix] = colM, colO
	end
	t:WriteVoxels(region, 4, mats, occ)
	-- clareira do spawn: terra batida com miolo areado
	t:FillCylinder(CFrame.new(0, -2, 0), 4, 44, M_.Ground)
end

local function morros(t: Terrain, rng: Random)
	for _, m in MORROS do
		local x, z, r, h, mat = m[1], m[2], m[3], m[4], m[5]
		local cy = h - r
		t:FillBall(Vector3.new(x, cy, z), r, M_.Ground)
		if mat ~= M_.Ground then
			local base = h - math.max(6, h * 0.45)
			local reg = Region3.new(Vector3.new(x - r, base, z - r), Vector3.new(x + r, h + 8, z + r)):ExpandToGrid(4)
			t:ReplaceMaterial(reg, 4, M_.Ground, mat)
		end
	end
	-- calombos pequenos (relevo irregular), com o material do bioma
	local feitos, tentativas = 0, 0
	while feitos < 80 and tentativas < 1400 do -- QG-007: 42 -> 80 (area ~2x)
		tentativas += 1
		local x, z = rng:NextNumber(-Kit.LIMITE_X + 20, Kit.LIMITE_X - 20), rng:NextNumber(-200, Kit.LIMITE_Z_SUL - 20)
		local r = rng:NextNumber(10, 22)
		if Kit.livre(x, z, r) then
			feitos += 1
			local h = r * rng:NextNumber(0.25, 0.45)
			local mat = MAT_BIOMA[Kit.bioma(x, z)](x, z, rng)
			t:FillBall(Vector3.new(x, h - r, z), r, mat)
		end
	end
end

-- caminhos: terra batida levemente afundada, com pedrinhas na beira
local function caminhos(t: Terrain, rng: Random)
	for _, c in Kit.caminhos do
		for i = 1, #c - 1 do
			local a, b = c[i], c[i + 1]
			local len = (b - a).Magnitude
			local passos = math.ceil(len / 5)
			for k = 0, passos do
				local p = a:Lerp(b, k / passos)
				local r = Kit.LARGURA_CAMINHO + math.noise(p.X / 20, p.Y / 20, 2.2) * 4
				-- QG-009: leve meandro lateral e borda de terra misturada com a vegetacao
				local lado = Vector2.new(-(b - a).Y, (b - a).X).Unit
				local pm = p + lado * math.noise(p.X / 38, p.Y / 38, 8.8) * 5
				t:FillCylinder(CFrame.new(pm.X, -1.5, pm.Y), 3, r, M_.Ground)
				if k % 2 == 0 then
					t:FillCylinder(CFrame.new(pm.X + math.noise(p.X / 9, p.Y / 9, 4) * 6, -1.5, pm.Y + math.noise(p.X / 9, p.Y / 9, 5) * 6), 3, r + 5 * (0.5 + 0.5 * math.noise(p.X / 13, p.Y / 13, 6)), M_.Ground)
				end
			end
			-- pedrinhas na beira
			for _ = 1, math.floor(len / 34) do
				local p = a:Lerp(b, rng:NextNumber())
				local perp = Vector2.new(-(b - a).Y, (b - a).X).Unit * (rng:NextNumber() < 0.5 and -1 or 1)
				local q = p + perp * (Kit.LARGURA_CAMINHO + rng:NextNumber(2, 6))
				if Kit.distRachadura(q.X, q.Y) > 14 and not Kit.naPoca(q.X, q.Y, 4) then
					t:FillBall(Vector3.new(q.X, -1, q.Y), rng:NextNumber(2.5, 4.5), rng:NextNumber() < 0.7 and M_.Rock or M_.Slate)
				end
			end
		end
	end
end

-- ===== biomas =====
local function poca(t: Terrain, rng: Random)
	for _, c in Kit.POCAS do
		-- margem de lama encharcada
		t:FillCylinder(CFrame.new(c[1], -2, c[2]), 4, c[3] + 14, M_.Mud)
	end
	for _, c in Kit.POCAS do
		local x, z, r = c[1], c[2], c[3]
		t:FillCylinder(CFrame.new(x, 6, z), 28, r, M_.Air) -- abre y -8..20
		t:FillCylinder(CFrame.new(x, -14, z), 12, r + 4, M_.Mud) -- leito
		t:FillCylinder(CFrame.new(x, -5, z), 6, r, M_.Water) -- lamina rasa (superficie ~ y -2)
		t:FillCylinder(CFrame.new(x, -12, z), 8, r * 0.6, M_.Water) -- fundo no meio
	end
	-- poças satelites rasas na lama
	for _ = 1, 5 do
		local a = rng:NextNumber(0, math.pi * 2)
		local c = Kit.POCAS[1]
		local d = c[3] + rng:NextNumber(22, 46)
		local x, z = c[1] + math.cos(a) * d, c[2] + math.sin(a) * d
		if Kit.distCaminho(x, z) > 18 and (x - Kit.ARVORE.X) ^ 2 + (z - Kit.ARVORE.Z) ^ 2 > 95 ^ 2 then
			local r = rng:NextNumber(6, 12)
			t:FillCylinder(CFrame.new(x, -2, z), 4, r + 4, M_.Mud)
			t:FillCylinder(CFrame.new(x, -2, z), 4, r, M_.Water)
		end
	end
	-- pedras molhadas de travessia no estreito
	local DP = Kit.D.Pantanal
	for i = 0, 3 do
		local p = Vector3.new(-176 + DP.X, -4, 160 + DP.Z):Lerp(Vector3.new(-150 + DP.X, -4, 196 + DP.Z), i / 3)
		t:FillBall(p, 6 + rng:NextNumber(0, 1.5), M_.Rock)
	end
end

local AREAL_DX = Kit.D.Areal.X -- QG-007: deslocamento acumulado do Areal

local function areal(t: Terrain, rng: Random)
	local dx = AREAL_DX
	-- dunas baixas
	for _, d in { { 215, 5, 30, 7 }, { 270, 50, 36, 9 }, { 180, 110, 22, 5 }, { 300, 20, 26, 6 }, { 230, 190, 28, 6 } } do
		t:FillBall(Vector3.new(d[1] + dx, d[4] - d[3], d[2]), d[3], M_.Sand)
	end
	-- castelinho de areia (forma de balde): torre inteira + torre desmoronada
	t:FillCylinder(CFrame.new(236 + dx, 12, 92), 24, 18, M_.Sand)
	t:FillCylinder(CFrame.new(236 + dx, 26, 92), 4, 14, M_.Sand)
	t:FillBlock(CFrame.new(236 + dx, 16, 92), Vector3.new(6, 16, 40), M_.Air) -- fenda no topo
	t:FillBall(Vector3.new(252 + dx, -6, 70), 18, M_.Sand) -- torre que desabou
	-- areia derramada na boca do balde
	t:FillBall(Vector3.new(226 + dx, -10, -4), 22, M_.Sand)
	-- formigueiro: cone de terra com olho no topo
	local F = Vector3.new(272 + dx, 0, 130)
	for i = 0, 5 do
		local r = 28 - i * 4.4
		t:FillCylinder(CFrame.new(F.X, i * 3 + 1.5, F.Z), 3, r, i < 3 and M_.Ground or M_.Sand)
	end
	t:FillCylinder(CFrame.new(F.X, 14, F.Z), 14, 4, M_.Air)
	-- graos de areia grudados (pedrinhas claras): escala da formiga
	for _ = 1, 22 do
		local a = rng:NextNumber(0, math.pi * 2)
		local d = rng:NextNumber(8, 34)
		t:FillBall(Vector3.new(F.X + math.cos(a) * d, rng:NextNumber(0, 6), F.Z + math.sin(a) * d), rng:NextNumber(1.5, 2.6), M_.Sand)
	end
end

local CANTEIROS = Kit.CANTEIROS -- QG-007: fonte unica (Kit), Horta afastada
M.CANTEIROS = CANTEIROS

local function horta(t: Terrain)
	for _, c in CANTEIROS do
		local rot = c[4] == "x" and CFrame.Angles(0, 0, math.rad(90)) or CFrame.Angles(math.rad(90), 0, 0)
		-- leira arredondada de terra adubada
		t:FillCylinder(CFrame.new(c[1], -8, c[2]) * rot, c[3], 15, M_.Sandstone)
	end
end

local function cinzas(t: Terrain, rng: Random)
	-- monte de cinza e fuligem ao pe da churrasqueira
	-- QG-007: segue a churrasqueira (Kit.GRELHA), mesmo arranjo relativo do QG-006
	local G = Kit.GRELHA
	t:FillBall(Vector3.new(G.X - 52, -10, G.Z - 54), 22, M_.Slate)
	t:FillBall(Vector3.new(G.X - 34, -12, G.Z - 32), 20, M_.Basalt)
	for _ = 1, 8 do
		local x, z = G.X - 86 + rng:NextNumber(-70, 60), G.Z - 46 + rng:NextNumber(-50, 50)
		if Kit.distCaminho(x, z) > 16 then
			t:FillBall(Vector3.new(x, -6, z), rng:NextNumber(6, 12), rng:NextNumber() < 0.5 and M_.Slate or M_.Basalt)
		end
	end
end

local function rachadura(t: Terrain, rng: Random)
	local pts = Kit.rachadura
	for i = 1, #pts - 1 do
		local a = Vector3.new(pts[i].X, -2, pts[i].Y)
		local b = Vector3.new(pts[i + 1].X, -2, pts[i + 1].Y)
		local cf = CFrame.lookAt((a + b) / 2, b)
		t:FillBlock(cf, Vector3.new(18, 4, (b - a).Magnitude + 6), M_.Mud)
	end
	for i = 1, #pts - 1 do
		local a = Vector3.new(pts[i].X, 0, pts[i].Y)
		local b = Vector3.new(pts[i + 1].X, 0, pts[i + 1].Y)
		local len = (b - a).Magnitude
		local w = rng:NextNumber(7, 10)
		local cf = CFrame.lookAt((a + b) / 2, b)
		t:FillBlock(cf, Vector3.new(w, 16, len + 2), M_.Air)
		t:FillBlock(cf * CFrame.new(0, -10, 0), Vector3.new(w + 2, 4, len + 2), M_.Mud)
		t:FillBlock(cf * CFrame.new(0, -6, 0), Vector3.new(w, 4, len + 2), M_.Water)
	end
	for i = 2, #pts - 1 do
		local p = Vector3.new(pts[i].X, 0, pts[i].Y)
		t:FillCylinder(CFrame.new(p), 16, 5, M_.Air)
		t:FillCylinder(CFrame.new(p + Vector3.new(0, -6, 0)), 4, 5, M_.Water)
	end
	for i = 2, #pts - 2, 2 do
		local p = Vector3.new(pts[i].X, 0, pts[i].Y)
		local ang = rng:NextNumber(0, math.pi * 2)
		local q = p
		for _ = 1, rng:NextInteger(2, 3) do
			ang += rng:NextNumber(-0.7, 0.7)
			local len = rng:NextNumber(18, 32)
			local nq = q + Vector3.new(math.cos(ang) * len, 0, math.sin(ang) * len)
			if math.sqrt(nq.X ^ 2 + nq.Z ^ 2) < 52 or Kit.distCaminho(nq.X, nq.Z) < 14 then
				break
			end
			t:FillBlock(CFrame.lookAt((q + nq) / 2, nq), Vector3.new(4, 6, len), M_.Air)
			q = nq
		end
	end
end

local function rampas(t: Terrain)
	local rot = CFrame.Angles(0, math.pi, 0)
	t:FillWedge(CFrame.new(-255, 12.5, -198) * rot, Vector3.new(52, 26, 44), M_.Ground)
	t:FillWedge(CFrame.new(-255, 37.5, -240) * rot, Vector3.new(44, 26, 38), M_.Ground)
	t:FillBall(Vector3.new(-255, -10, -175), 22, M_.Ground)
	t:FillBall(Vector3.new(-258, 48, -266), 12, M_.Ground)
end

local function pedrinhas(t: Terrain, rng: Random)
	local mats = { M_.Rock, M_.Slate, M_.Rock, M_.Rock }
	local feitas, tent = 0, 0
	while feitas < 110 and tent < 1800 do -- QG-007: 60 -> 110
		tent += 1
		local x, z = rng:NextNumber(-Kit.LIMITE_X + 10, Kit.LIMITE_X - 10), rng:NextNumber(-225, Kit.LIMITE_Z_SUL - 20)
		local r = rng:NextNumber(4, 11)
		local d = math.sqrt(x * x + z * z)
		if d > 34 and math.abs(x) < Kit.LIMITE_X - 4 and Kit.distRachadura(x, z) > 8 + r and Kit.distCaminho(x, z) > Kit.LARGURA_CAMINHO + r then
			local ok = true
			for _, zn in Kit.zonas do
				if (x - zn[1]) ^ 2 + (z - zn[2]) ^ 2 < (zn[3] * 0.8 + r) ^ 2 then
					ok = false
				end
			end
			for _, q in Kit.retangulos do
				if x > q[1] - r and x < q[2] + r and z > q[3] - r and z < q[4] + r then
					ok = false
				end
			end
			if ok then
				feitas += 1
				local y = Kit.chao(x, z)
				local mat = mats[rng:NextInteger(1, #mats)]
				t:FillBall(Vector3.new(x, y - r * 0.35, z), r, mat)
			end
		end
	end
end

function M.build()
	local t = Workspace.Terrain
	local rng = Random.new(5005)
	t:Clear()
	cfgCores(t)
	t:FillBlock(CFrame.new(0, -16, 205), Vector3.new(1520, 32, 1350), M_.Ground) -- QG-007: era 1120x1120
	pintura(t, rng)
	morros(t, rng)
	caminhos(t, rng)
	poca(t, rng)
	areal(t, rng)
	horta(t)
	cinzas(t, rng)
	rachadura(t, rng)
	rampas(t)
	pedrinhas(t, rng)
end

return M
