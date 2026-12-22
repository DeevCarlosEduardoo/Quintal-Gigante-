-- Props dos biomas (QG-005, diretor assumiu apos limite do Claude): areal, churrasqueira,
-- calcada, horta, poca, copa da mangueira e lata com fundo entravel.
local Kit = require(script.Parent:WaitForChild("Kit"))
local Plantas = require(script.Parent:WaitForChild("Plantas"))
local M = {}
local rgb = Color3.fromRGB
local Mat = Enum.Material

local function caixa(f, x, z, sx, sy, sz, cor, mat, nome, rotY)
	local y = Kit.chao(x, z)
	return Kit.new(f, Vector3.new(sx, sy, sz), CFrame.new(x, y + sy / 2 - 1, z) * CFrame.Angles(0, math.rad(rotY or 0), 0), cor, mat, { name = nome, shadow = true })
end

-- QG-007: deslocamentos acumulados dos biomas externos (coordenadas QG-005 + Kit.D)
local DX_AREAL = Kit.D.Areal.X
local DX_CHURRAS, DZ_CHURRAS = Kit.D.Churrasqueira.X, Kit.D.Churrasqueira.Z
local DZ_CALCADA = Kit.D.Calcada.Z
local DX_POCA, DZ_POCA = Kit.D.Pantanal.X, Kit.D.Pantanal.Z

local function areal(root)
	local f = Kit.pasta(root, "ArealDoParque")
	local madeira, areia = rgb(170, 128, 82), rgb(238, 210, 145)
	local dx = DX_AREAL
	-- tabuas da caixa de areia (retangulos do Kit)
	caixa(f, 315 + dx, 58, 14, 16, 240, madeira, Mat.WoodPlanks, "TabuaAreia")
	caixa(f, 247 + dx, -48, 166, 16, 14, madeira, Mat.WoodPlanks, "TabuaAreia")
	caixa(f, 315 + dx, 190, 14, 16, 90, madeira, Mat.WoodPlanks, "TabuaAreia")
	-- castelinho de areia com torres
	for _, t in { { 236, 92, 34 }, { 218, 78, 22 }, { 254, 80, 24 }, { 236, 112, 20 } } do
		local tx = t[1] + dx
		local y = Kit.chao(tx, t[2])
		-- QG-023b: torre em pe (antes o cilindro ficava deitado/oval): balde virado, base mais larga
		Kit.disco(f, Vector3.new(tx, y + t[3] * 0.7, t[2]), t[3], t[3] * 1.5, areia, Mat.Sand, { name = "CasteloAreia", shadow = true })
		Kit.disco(f, Vector3.new(tx, y + t[3] * 0.18, t[2]), t[3] * 1.3, t[3] * 0.36, areia:Lerp(rgb(190, 160, 105), 0.35), Mat.Sand, { name = "BaseCastelo" })
		Kit.bola(f, Vector3.new(tx, y + t[3] * 1.45, t[2]), t[3] * 0.72, areia, Mat.Sand, { name = "TopoCastelo" })
	end
	-- formigueiro com buraco
	local y = Kit.chao(272 + dx, 130)
	Kit.bola(f, Vector3.new(272 + dx, y - 6, 130), 62, rgb(190, 150, 100), Mat.Sand, { name = "Formigueiro", shadow = true })
	Kit.bola(f, Vector3.new(258 + dx, y + 14, 118), 17, rgb(60, 42, 28), Mat.Ground, { name = "BuracoFormigueiro" })
	-- balde tombado e pazinha
	local yb = Kit.chao(255 + dx, 0)
	-- QG-023b: balde de verdade deitado (eixo horizontal, boca escura, aro e alca) e pazinha com concha e cabo
	local balde = CFrame.new(255 + dx, yb + 19, 0) * CFrame.Angles(0, math.rad(-35), 0)
	local vermelho = rgb(230, 80, 70)
	Kit.new(f, Vector3.new(34, 38, 38), balde, vermelho, Mat.SmoothPlastic, { name = "Balde", shape = Enum.PartType.Cylinder, shadow = true })
	Kit.new(f, Vector3.new(3, 42, 42), balde * CFrame.new(17, 0, 0), rgb(196, 62, 54), Mat.SmoothPlastic, { name = "AroBalde", shape = Enum.PartType.Cylinder })
	Kit.new(f, Vector3.new(0.5, 34, 34), balde * CFrame.new(18.7, 0, 0), rgb(40, 22, 20), Mat.SmoothPlastic, { name = "BocaBalde", shape = Enum.PartType.Cylinder, collide = false })
	Kit.cilindro(f, (balde * CFrame.new(-6, 20, -14)).Position, (balde * CFrame.new(-6, 34, 0)).Position, 2.4, rgb(110, 110, 120), Mat.Metal, { name = "AlcaBalde", collide = false })
	Kit.cilindro(f, (balde * CFrame.new(-6, 34, 0)).Position, (balde * CFrame.new(-6, 20, 14)).Position, 2.4, rgb(110, 110, 120), Mat.Metal, { name = "AlcaBalde", collide = false })
	local pz = Vector3.new(222 + dx, Kit.chao(222 + dx, 30), 30)
	local pf = CFrame.lookAt(pz + Vector3.new(0, 3, 0), pz + Vector3.new(-8, 4, 40), Vector3.yAxis)
	local azul = rgb(70, 170, 220)
	Kit.faixa(f, pf, { { 6, 9 }, { 8, 15 }, { 6, 13 } }, 7, math.rad(4), 1.2, { azul, azul, rgb(56, 146, 196) }, Mat.SmoothPlastic, { name = "ConchaPazinha", shadow = true })
	Kit.cilindro(f, pz + Vector3.new(0, 4, 0), pz + Vector3.new(8, 13, -26), 2.6, rgb(206, 60, 48), Mat.SmoothPlastic, { name = "CaboPazinha" })
end

local function churrasqueira(root)
	local f = Kit.pasta(root, "BrasaDaChurrasqueira")
	local tijolo, tijolo2 = rgb(168, 82, 60), rgb(145, 68, 50)
	-- centro da grelha (QG-005: 296,316) + deslocamento QG-006
	local cx, cz = 296 + DX_CHURRAS, 316 + DZ_CHURRAS
	-- corpo de tijolo em U + chamine
	caixa(f, cx, cz + 36, 110, 74, 18, tijolo, Mat.Brick, "ChurrasqueiraFundo")
	caixa(f, cx - 48, cz, 18, 74, 90, tijolo2, Mat.Brick, "ChurrasqueiraLado")
	caixa(f, cx + 48, cz, 18, 74, 90, tijolo2, Mat.Brick, "ChurrasqueiraLado")
	caixa(f, cx, cz + 40, 44, 66, 26, tijolo, Mat.Brick, "Chamine")
	-- grelha e espetos
	local y = Kit.chao(cx, cz)
	for i = -3, 3 do
		Kit.new(f, Vector3.new(88, 1.4, 1.4), CFrame.new(cx, y + 52, cz + i * 9), rgb(120, 122, 128), Mat.Metal, { name = "Grelha", shape = Enum.PartType.Cylinder })
	end
	for i = -1, 1 do
		Kit.cilindro(f, Vector3.new(cx - 44, y + 56, cz + i * 18), Vector3.new(cx + 44, y + 56, cz + i * 18), 1.6, rgb(170, 172, 178), Mat.Metal, { name = "Espeto" })
		for j = 0, 3 do
			Kit.bola(f, Vector3.new(cx - 24 + j * 16, y + 56, cz + i * 18), 10, j % 2 == 0 and rgb(150, 82, 48) or rgb(215, 150, 80), Mat.SmoothPlastic, { name = "CarneEspeto" })
		end
	end
	-- carvao com brasa e fumaca
	for i = 1, 14 do
		local x, z = cx + math.sin(i * 2.4) * 30, cz + math.cos(i * 1.7) * 24
		Kit.bola(f, Vector3.new(x, y + 40 + (i % 3) * 3, z), 13, i % 3 == 0 and rgb(255, 110, 40) or rgb(42, 38, 36), i % 3 == 0 and Mat.Neon or Mat.Slate, { name = "Carvao" })
	end
	local fumaca = Kit.bola(f, Vector3.new(cx, y + 78, cz), 8, rgb(200, 200, 200), Mat.SmoothPlastic, { name = "Fumaca", collide = false })
	fumaca.Transparency = 1
	local p = Instance.new("ParticleEmitter")
	p.Texture = "rbxasset://textures/particles/smoke_main.dds"
	p.Color = ColorSequence.new(rgb(190, 190, 190))
	p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 6), NumberSequenceKeypoint.new(1, 22) })
	p.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1) })
	p.Lifetime = NumberRange.new(2.5, 4)
	p.Rate = 5 -- QG-023b: 7 -> 5
	p.Speed = NumberRange.new(7, 11)
	p.SpreadAngle = Vector2.new(14, 14)
	p.Parent = fumaca
	local luz = Instance.new("PointLight")
	luz.Color = rgb(255, 120, 45)
	luz.Range = 42
	luz.Brightness = 1.6
	luz.Parent = fumaca
end

local function calcada(root)
	local f = Kit.pasta(root, "CalcadaQuente")
	-- QG-009: calcada de concreto cinza de verdade: leito escuro (junta), placas levemente
	-- desalinhadas e em cinzas variados, rachaduras, mato na junta, vidro e tampinha.
	local rng = Random.new(6161)
	local z0 = 228 + DZ_CALCADA
	local yb = Kit.chao(43, z0 + 93)
	Kit.new(f, Vector3.new(252, 2, 252), CFrame.new(43 + 0, yb - 0.4, z0 + 93), rgb(58, 56, 54), Mat.Slate, { name = "JuntaCalcada" })
	for ix = 0, 3 do
		for iz = 0, 3 do
			local x, z = -48 + ix * 62, z0 + iz * 62
			local y = Kit.chao(x, z)
			local base = rng:NextNumber(150, 176)
			local cor = rgb(base, base - 1, base + 3)
			-- QG-006: topo a +4 para o pulo padrao subir com folga; QG-009: leve inclinacao/afundamento
			local cf = CFrame.new(x + rng:NextNumber(-1, 1), y + 1.5 + rng:NextNumber(-0.6, 0.4), z + rng:NextNumber(-1, 1))
				* CFrame.Angles(math.rad(rng:NextNumber(-1.2, 1.2)), math.rad(rng:NextNumber(-1.5, 1.5)), math.rad(rng:NextNumber(-1.2, 1.2)))
			Kit.new(f, Vector3.new(57, 5, 57), cf, cor, Mat.Concrete, { name = "PlacaCalcada", shadow = true })
			-- 1-2 rachaduras escuras na face de cima
			for _ = 1, rng:NextInteger(1, 2) do
				local a = rng:NextNumber(0, math.pi)
				local o = Vector3.new(rng:NextNumber(-16, 16), 0, rng:NextNumber(-16, 16))
				local p = cf.Position + o + Vector3.new(0, 2.55, 0)
				for s = 1, 3 do
					local ang = a + rng:NextNumber(-0.5, 0.5)
					local len = rng:NextNumber(10, 18)
					local q = p + Vector3.new(math.cos(ang) * len, 0, math.sin(ang) * len)
					Kit.new(f, Vector3.new(0.7, 0.2, len), CFrame.lookAt((p + q) / 2, q), rgb(60, 58, 58), Mat.Slate, { name = "RachaduraPlaca", collide = false })
					p = q
				end
			end
			-- mato teimoso na junta
			if rng:NextNumber() < 0.55 then
				local jx, jz = x + 29, z + rng:NextNumber(-24, 24)
				for k = 1, 3 do
					local a = rng:NextNumber(0, math.pi * 2)
					local fora = Vector3.new(math.cos(a), 0, math.sin(a))
					Kit.faixa(f, CFrame.lookAt(Vector3.new(jx, y + 2.4, jz), Vector3.new(jx, y + 2.4, jz) + (Vector3.yAxis * 3 + fora).Unit, fora), { { 9, 2 }, { 7, 1.6 } }, 6, math.rad(22), 0.3, { rgb(70, 120, 46), rgb(110, 150, 60) }, Mat.SmoothPlastic, { name = "MatoJunta", collide = false })
				end
			end
		end
	end
	-- meio-fio de concreto arredondado (cilindro semi-enterrado, cinza com desgaste)
	local yc = Kit.chao(43, 198 + DZ_CALCADA)
	Kit.cilindro(f, Vector3.new(-84, yc - 0.5, 198 + DZ_CALCADA), Vector3.new(170, yc - 0.5, 198 + DZ_CALCADA), 11, rgb(150, 149, 150), Mat.Concrete, { name = "MeioFio", shadow = true })
	for i = 1, 5 do -- retalhos de tinta amarela desbotada
		local x = -70 + i * 38 + rng:NextNumber(-8, 8)
		Kit.new(f, Vector3.new(rng:NextNumber(10, 18), 0.3, 4), CFrame.new(x, yc + 4.2, 198 + DZ_CALCADA - 1.5), rgb(196, 182, 120), Mat.Concrete, { name = "TintaMeioFio", collide = false })
	end
	-- lixo de calcada: cacos de vidro, tampinha de garrafa, parafuso
	for i = 1, 4 do
		local x, z = -30 + rng:NextNumber(0, 150), z0 + rng:NextNumber(10, 230)
		local y = Kit.chao(x, z) + 3.6
		local a = rng:NextNumber(0, math.pi * 2)
		Kit.new(f, Vector3.new(0.8, 9, 12), CFrame.new(x, y + 2.5, z) * CFrame.Angles(math.rad(rng:NextNumber(-20, 20)), a, math.rad(rng:NextNumber(55, 70))), rgb(150, 205, 190), Mat.Glass, { name = "CacoVidro", class = "WedgePart", transparency = 0.45, reflectance = 0.2 })
	end
	do
		local x, z = 70, z0 + 120
		local y = Kit.chao(x, z) + 3.4
		Kit.disco(f, Vector3.new(x, y + 1.4, z), 18, 3, rgb(58, 120, 70), Mat.Metal, { name = "TampinhaGarrafa" })
		Kit.disco(f, Vector3.new(x, y + 3, z), 14, 0.6, rgb(210, 210, 200), Mat.Metal, { name = "TampinhaMiolo", collide = false })
		Kit.cilindro(f, Vector3.new(0, y + 1.2, z0 + 60), Vector3.new(26, y + 1.2, z0 + 74), 3, rgb(140, 140, 146), Mat.Metal, { name = "Parafuso" })
	end
end

local function horta(root)
	local f = Kit.pasta(root, "HortaFlorida")
	local madeira = rgb(150, 112, 72)
	for _, k in Kit.CANTEIROS do -- QG-007: mesma fonte do terreno (leiras)
		local c = { k[1], k[2], k[5], k[6] }
		caixa(f, c[1], c[2] - c[4] / 2, c[3], 13, 6, madeira, Mat.WoodPlanks, "Canteiro")
		caixa(f, c[1], c[2] + c[4] / 2, c[3], 13, 6, madeira, Mat.WoodPlanks, "Canteiro")
		caixa(f, c[1] - c[3] / 2, c[2], 6, 13, c[4], madeira, Mat.WoodPlanks, "Canteiro")
		caixa(f, c[1] + c[3] / 2, c[2], 6, 13, c[4], madeira, Mat.WoodPlanks, "Canteiro")
	end
	-- regador tombado (QG-007: -298 -> -470, acompanha a Horta)
	local rx, rz = -470, -205
	local y = Kit.chao(rx, rz)
	-- QG-023b: deitado de verdade (eixo horizontal; antes ficava em pe) com boca de lata e alca
	Kit.new(f, Vector3.new(30, 34, 34), CFrame.new(rx, y + 17, rz) * CFrame.Angles(0, math.rad(30), 0), rgb(80, 160, 90), Mat.Metal, { name = "Regador", shape = Enum.PartType.Cylinder, shadow = true })
	Kit.cilindro(f, Vector3.new(rx - 14, y + 14, rz + 13), Vector3.new(rx - 32, y + 26, rz + 27), 6, rgb(70, 140, 80), Mat.Metal, { name = "BicoRegador" })
	Kit.cilindro(f, Vector3.new(rx + 4, y + 32, rz - 3), Vector3.new(rx + 26, y + 40, rz - 14), 4, rgb(60, 124, 72), Mat.Metal, { name = "AlcaRegador", collide = false })
	Kit.bola(f, Vector3.new(rx - 34, y + 27, rz + 29), 13, rgb(90, 170, 100), Mat.Metal, { name = "ChuveiroRegador" })
end

local function poca(root)
	local f = Kit.pasta(root, "PantanalDaPoca")
	local rng = Random.new(777)
	-- vitorias-regias e junco
	local px, pz = -195 + DX_POCA, 140 + DZ_POCA -- = Kit.POCAS[1]
	for i = 1, 12 do
		local x, z = px + rng:NextNumber(-48, 48), pz + rng:NextNumber(-44, 44)
		Kit.disco(f, Vector3.new(x, Kit.AGUA_Y + 0.6, z), rng:NextNumber(13, 24), 1.1, rgb(70, 150, 80), Mat.Grass, { name = "VitoriaRegia", collide = false })
	end
	for i = 1, 42 do
		local a = rng:NextNumber(0, math.pi * 2)
		local x, z = px + math.cos(a) * rng:NextNumber(52, 72), pz + math.sin(a) * rng:NextNumber(48, 68)
		local y = Kit.chao(x, z)
		Kit.cilindro(f, Vector3.new(x, y, z), Vector3.new(x + rng:NextNumber(-3, 3), y + rng:NextNumber(22, 38), z + rng:NextNumber(-3, 3)), 1.5, rgb(96, 150, 74), Mat.Grass, { name = "Junco", collide = false })
		Kit.bola(f, Vector3.new(x, y + 34, z), 4.5, rgb(120, 82, 50), Mat.SmoothPlastic, { name = "PontaJunco", collide = false })
	end
end

local function copa(root)
	local f = Kit.pasta(root, "CopaMangueira")
	local T = Kit.ARVORE
	local rng = Random.new(4242)
	-- galhos altos + camadas de folhas (sombra sobre a raiz)
	for i = 1, 7 do
		local a = i / 7 * math.pi * 2
		Kit.cilindro(f, T + Vector3.new(0, 210, 0), T + Vector3.new(math.cos(a) * 150, 300 + (i % 3) * 36, math.sin(a) * 150), 26, rgb(92, 68, 48), Mat.Wood, { name = "Galho", shadow = true })
	end
	for i = 1, 26 do
		local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(30, 210)
		local pos = T + Vector3.new(math.cos(a) * d, rng:NextNumber(285, 430), math.sin(a) * d)
		local cor = ({ rgb(62, 128, 48), rgb(80, 150, 56), rgb(50, 112, 42), rgb(96, 168, 66) })[rng:NextInteger(1, 4)]
		Kit.bola(f, pos, rng:NextNumber(95, 175), cor, Mat.Grass, { name = "FolhasCopa", shadow = true, collide = false })
	end
	-- mangas penduradas
	for i = 1, 16 do
		local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(80, 200)
		Kit.bola(f, T + Vector3.new(math.cos(a) * d, rng:NextNumber(240, 300), math.sin(a) * d), 13, rgb(245, 170, 60), Mat.SmoothPlastic, { name = "Manga", collide = false })
	end
end

local function lataEntravel(root)
	-- fundo interno claro + luz de entrada: da pra entrar e ver que e lata, sem buraco preto
	local f = Kit.pasta(root, "LataInterior")
	local L = CFrame.new(Kit.LATA + Vector3.new(0, 16.5, 0)) * CFrame.Angles(0, math.rad(25), 0)
	Kit.new(f, Vector3.new(1.2, 33, 33), L * CFrame.new(-18.5, 0, 0), rgb(205, 210, 218), Mat.Metal, { name = "FundoLata" })
	Kit.new(f, Vector3.new(34, 1.2, 26), L * CFrame.new(0, -15.5, 0), rgb(170, 175, 185), Mat.Metal, { name = "PisoLata" })
	local luz = Kit.bola(f, (L * CFrame.new(6, 6, 0)).Position, 3, rgb(255, 235, 190), Mat.Neon, { name = "LuzLata", collide = false })
	local pl = Instance.new("PointLight")
	pl.Color = rgb(255, 230, 185)
	pl.Range = 46
	pl.Brightness = 1.5
	pl.Parent = luz
end

-- QG-007: mangueira de jardim gigante (marco domestico): torneira na varanda, serpenteia ate a poca.
-- Semi-enterrada (topo ~6 acima do chao) para dar para pular por cima.
local function mangueiraJardim(root)
	local f = Kit.pasta(root, "MangueiraJardim")
	local verde, verde2 = rgb(52, 150, 72), rgb(40, 124, 60)
	local D = 10
	local pts = Kit.MANGUEIRA
	-- torneira de metal na face da varanda
	local t0 = Vector3.new(pts[1].X, 30, Kit.FRENTE_VARANDA + 3)
	Kit.cilindro(f, t0 + Vector3.new(0, 0, -6), t0 + Vector3.new(0, 0, 4), 7, rgb(196, 170, 90), Mat.Metal, { name = "Torneira", shadow = true, reflectance = 0.2 })
	Kit.disco(f, t0 + Vector3.new(0, 7, -1), 12, 2.5, rgb(200, 60, 50), Mat.SmoothPlastic, { name = "RegistroTorneira" })
	local prev = t0 + Vector3.new(0, -3, 5)
	for i = 2, #pts do
		local p = pts[i]
		local y = Kit.chao(p.X, p.Y) + 1
		local cur = Vector3.new(p.X, y, p.Y)
		local cor = i % 2 == 0 and verde or verde2
		Kit.cilindro(f, prev, cur, D, cor, Mat.SmoothPlastic, { name = "Mangueira", shadow = true })
		Kit.bola(f, cur, D, cor, Mat.SmoothPlastic, { name = "DobraMangueira" })
		-- faixa amarela listrada (le como mangueira, nao como cano)
		Kit.cilindro(f, prev:Lerp(cur, 0.45), prev:Lerp(cur, 0.55), D + 0.4, rgb(236, 206, 70), Mat.SmoothPlastic, { name = "ListraMangueira", collide = false })
		prev = cur
	end
	-- esguicho na ponta, pingando na poca
	local last, before = pts[#pts], pts[#pts - 1]
	local dir = Vector3.new(last.X - before.X, 0, last.Y - before.Y).Unit
	local fim = prev + dir * 14
	Kit.cilindro(f, prev, fim, D + 2, rgb(240, 180, 40), Mat.SmoothPlastic, { name = "Esguicho", shadow = true })
	local gota = Kit.bola(f, fim + dir * 1.5, 4, rgb(180, 220, 235), Mat.Glass, { name = "BicoEsguicho", collide = false, transparency = 0.4 })
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Speed = NumberRange.new(3, 6)
	e.SpreadAngle = Vector2.new(20, 20)
	e.Acceleration = Vector3.new(0, -30, 0)
	e.Lifetime = NumberRange.new(0.5, 0.9)
	e.Rate = 10
	e.Size = NumberSequence.new(0.6, 0.2)
	e.Color = ColorSequence.new(rgb(210, 240, 255))
	e.LightEmission = 0.5
	e.Parent = gota
end

-- QG-007: vaso de terracota gigante no meio do quintal (marco visivel de longe) com planta enorme
local function vasoGigante(root)
	local f = Kit.pasta(root, "VasoGigante")
	local V = Kit.VASO
	local y = Kit.chao(V.X, V.Z)
	local terracota, terracota2 = rgb(178, 94, 58), rgb(160, 82, 50)
	Kit.disco(f, Vector3.new(V.X, y + 30, V.Z), 104, 64, terracota, Mat.Slate, { name = "Vaso", shadow = true })
	Kit.disco(f, Vector3.new(V.X, y + 78, V.Z), 116, 36, terracota, Mat.Slate, { name = "Vaso", shadow = true })
	Kit.disco(f, Vector3.new(V.X, y + 100, V.Z), 128, 12, terracota2, Mat.Slate, { name = "BordaVaso", shadow = true })
	Kit.disco(f, Vector3.new(V.X, y + 105.6, V.Z), 112, 1, rgb(84, 62, 44), Mat.Ground, { name = "TerraVaso" })
	-- prato embaixo com agua parada (le como quintal de verdade)
	Kit.disco(f, Vector3.new(V.X, y + 1.5, V.Z), 136, 4, terracota2, Mat.Slate, { name = "PratoVaso" })
	-- limo e lascas na base
	for i, m in { { 40, 32, 22 }, { 52, 22, 14 }, { 30, 42, 12 } } do -- QG-023b: manchas de musgo arredondadas (era uma placa fina em pe)
		Kit.elipse(f, Vector3.new(m[3], m[3] * 0.55, m[3] * 0.8), CFrame.new(V.X + m[1], y + m[3] * 0.18, V.Z + m[2]) * CFrame.Angles(0, i, 0), i == 2 and rgb(96, 124, 66) or rgb(84, 110, 60), Mat.Grass, { name = "Musgo" })
	end
	Plantas.folhaLarga(f, Vector3.new(V.X, y + 105, V.Z), 3.4, Random.new(3030))
end

function M.build(root: Instance)
	Kit.categoria("biomas")
	areal(root)
	churrasqueira(root)
	calcada(root)
	horta(root)
	poca(root)
	copa(root)
	lataEntravel(root)
	Kit.categoria("marcos")
	mangueiraJardim(root)
	vasoGigante(root)
end

return M
