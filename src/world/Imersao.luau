-- QG-008 imersao: capim denso que fecha copa sobre as trilhas, feixes de luz e manchas de sombra,
-- marcos domesticos exagerados (regador, pazinha, balde), folhas e gravetos-tronco enormes.
-- Orcamento proprio (categoria "imersao"); laminas leves de 2 partes, sem colisao.
local Lighting = game:GetService("Lighting")
local Kit = require(script.Parent:WaitForChild("Kit"))

local M = {}
local Mat = Enum.Material
local rgb = Color3.fromRGB

local ORC = { trilha = 920, sombra = 22, luz = 10, folhas = 110 } -- QG-023b: sombra 30->22, luz 14->10 -- partes (trilha) / contagem (demais)
local VERDES = {
	{ rgb(46, 90, 36), rgb(96, 150, 56) },
	{ rgb(56, 104, 40), rgb(128, 170, 70) },
	{ rgb(40, 82, 38), rgb(84, 136, 54) },
	{ rgb(72, 112, 44), rgb(168, 182, 92) },
}

-- ponto do caminho mais proximo de (x,z): devolve ponto e distancia
local function maisPerto(x: number, z: number): (Vector2, number)
	local p = Vector2.new(x, z)
	local best, bestD = p, math.huge
	for _, c in Kit.caminhos do
		for i = 1, #c - 1 do
			local a, b = c[i], c[i + 1]
			local ab = b - a
			local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
			local q = a + ab * t
			local d = (p - q).Magnitude
			if d < bestD then
				best, bestD = q, d
			end
		end
	end
	return best, bestD
end

local function pontoNaTrilha(rng: Random): Vector2
	local c = Kit.caminhos[rng:NextInteger(1, #Kit.caminhos)]
	local i = rng:NextInteger(1, #c - 1)
	return c[i]:Lerp(c[i + 1], rng:NextNumber())
end

-- lamina leve: haste (caixa) + ponta (1 cunha) dobrada; 2 partes
local function lamina(f: Instance, base: Vector3, fora: Vector3, h: number, w: number, inclina: number, dobra: number, cores: { Color3 }, sombra: boolean)
	local dir = (Vector3.yAxis * math.cos(inclina) + fora * math.sin(inclina)).Unit
	local frame = CFrame.lookAt(base, base + dir, fora)
	local o = { collide = false, shadow = sombra, name = "Lamina" }
	local L1 = h * 0.6
	-- QG-009: haste afunila (nao retangulo em pe): base larga, topo estreito, ponta em cunha dupla
	local wTopo = w * 0.5
	Kit.new(f, Vector3.new(w, 0.5, L1 * 1.04), frame * CFrame.new(0, 0, -L1 / 2), cores[1], Mat.SmoothPlastic, o)
	local tip = frame * CFrame.new(0, 0, -L1) * CFrame.Angles(dobra, 0, 0)
	Kit.meiaPonta(f, tip * CFrame.new(0, 0, -h * 0.2 + 0.05), wTopo, h * 0.4, 0.5, -1, cores[2], Mat.SmoothPlastic, o)
	Kit.meiaPonta(f, tip * CFrame.new(0, 0, -h * 0.2 + 0.05), wTopo, h * 0.4, 0.5, 1, cores[2], Mat.SmoothPlastic, o)
end

-- 1) capim de trilha: laminas altas inclinadas PARA o caminho = copa fechando por cima
local function capimTrilha(root: Instance, rng: Random)
	local f = Kit.pasta(root, "CapimTrilha")
	local feitos = 0
	local tent = 0
	while feitos < ORC.trilha and tent < 3000 do
		tent += 1
		local c = pontoNaTrilha(rng)
		local ang = rng:NextNumber(0, math.pi * 2)
		local dist = Kit.LARGURA_CAMINHO + rng:NextNumber(1, 20)
		local x, z = c.X + math.cos(ang) * dist, c.Y + math.sin(ang) * dist
		local alvo, d = maisPerto(x, z)
		if d > Kit.LARGURA_CAMINHO + 0.5 and Kit.livre(x, z, -Kit.LARGURA_CAMINHO + 1) and Kit.distRachadura(x, z) > 12 then
			local paleta = VERDES[rng:NextInteger(1, #VERDES)]
			local paraTrilha = (Vector3.new(alvo.X - x, 0, alvo.Y - z)).Unit
			local y = Kit.chao(x, z) - 1.2
			local alto = rng:NextNumber(70, 150)
			for i = 1, rng:NextInteger(3, 5) do
				if feitos >= ORC.trilha then
					break
				end
				local fora = (CFrame.Angles(0, rng:NextNumber(-0.7, 0.7), 0) * paraTrilha).Unit
				local base = Vector3.new(x + rng:NextNumber(-2.5, 2.5), y, z + rng:NextNumber(-2.5, 2.5))
				local h = alto * rng:NextNumber(0.55, 1)
				local w = math.clamp(h * rng:NextNumber(0.05, 0.075), 3, 8)
				lamina(f, base, fora, h, w, math.rad(rng:NextNumber(16, 38)), math.rad(rng:NextNumber(22, 46)), paleta, i == 1 and h > 90)
				feitos += 3
			end
		end
	end
end

-- 2) manchas de sombra no chao (copa) e feixes de luz entre as laminas
local function sombrasELuz(root: Instance, rng: Random)
	local f = Kit.pasta(root, "SombraLuz")
	for _ = 1, ORC.sombra do
		local c = pontoNaTrilha(rng)
		local x, z = c.X + rng:NextNumber(-40, 40), c.Y + rng:NextNumber(-40, 40)
		local d = rng:NextNumber(60, 130)
		local p = Kit.disco(f, Vector3.new(x, Kit.chao(x, z) + 0.35, z), d, 0.1, Color3.new(0, 0, 0), Mat.SmoothPlastic, { name = "Sombra", collide = false, transparency = 0.8 })
		p.Size = Vector3.new(0.1, d, d * rng:NextNumber(0.55, 0.85))
	end
	local sol = Lighting:GetSunDirection()
	local tent, feitos = 0, 0
	while feitos < ORC.luz and tent < 200 do
		tent += 1
		local c = (feitos < 4) and Vector2.new(rng:NextNumber(-50, 50), rng:NextNumber(-50, 50)) or pontoNaTrilha(rng)
		local x, z = c.X + rng:NextNumber(-25, 25), c.Y + rng:NextNumber(-25, 25)
		local y = Kit.chao(x, z)
		local base = Vector3.new(x, y, z)
		local fim = base + sol * rng:NextNumber(150, 230)
		feitos += 1
		Kit.cilindro(f, base, fim, rng:NextNumber(8, 18), rgb(255, 226, 160), Mat.Neon, { name = "FeixeLuz", collide = false, transparency = 0.93 })
	end
end

-- 3) marcos domesticos exagerados: regador, pazinha, balde em pe
local function achar(cx: number, cz: number, r: number): Vector3
	for k = 0, 40 do
		local a = k * 2.4
		local rr = k * 7
		local x, z = cx + math.cos(a) * rr, cz + math.sin(a) * rr
		if Kit.livre(x, z, r) then
			return Vector3.new(x, Kit.chao(x, z), z)
		end
	end
	return Vector3.new(cx, Kit.chao(cx, cz), cz)
end

local function regador(root: Instance)
	local f = Kit.pasta(root, "RegadorGigante")
	local p = achar(-150, 140, 70)
	local cor, cor2 = rgb(64, 150, 92), rgb(48, 120, 74)
	Kit.disco(f, p + Vector3.new(0, 45, 0), 92, 90, cor, Mat.Metal, { name = "CorpoRegador", shadow = true })
	Kit.disco(f, p + Vector3.new(0, 92, 0), 98, 6, cor2, Mat.Metal, { name = "BocaRegador", shadow = true })
	Kit.disco(f, p + Vector3.new(0, 93.5, 0), 80, 1, rgb(24, 40, 44), Mat.SmoothPlastic, { name = "AguaRegador", collide = false })
	local ba, bb = p + Vector3.new(40, 14, 0), p + Vector3.new(130, 118, 0)
	Kit.cilindro(f, ba, bb, 12, cor, Mat.Metal, { name = "BicoRegador", shadow = true })
	Kit.disco(f, bb + Vector3.new(6, 5, 0), 34, 8, cor2, Mat.Metal, { name = "RosetaRegador" }, CFrame.Angles(0, 0, math.rad(-38)))
	-- alca em arco
	local pts = { Vector3.new(-40, 86, 0), Vector3.new(-82, 118, 0), Vector3.new(-96, 70, 0), Vector3.new(-62, 22, 0) }
	for i = 1, #pts - 1 do
		Kit.cilindro(f, p + pts[i], p + pts[i + 1], 10, cor2, Mat.Metal, { name = "AlcaRegador", shadow = true })
	end
end

local function pazinha(root: Instance)
	local f = Kit.pasta(root, "PazinhaGigante")
	local p = achar(190, -120, 40)
	local cor = rgb(70, 170, 220)
	local topo = p + Vector3.new(-28, 150, 18)
	local meio = p + Vector3.new(-6, 66, 4)
	Kit.cilindro(f, p + Vector3.new(0, -6, 0), topo, 9, rgb(206, 60, 48), Mat.SmoothPlastic, { name = "CaboPazinha", shadow = true })
	Kit.bola(f, topo, 22, rgb(206, 60, 48), Mat.SmoothPlastic, { name = "PunhoPazinha" })
	-- QG-009: concha de pazinha (nao placa): bojo que afunila em ponta, com bordas levantadas e gola
	local frame = CFrame.lookAt(p + Vector3.new(0, 4, -4), p + Vector3.new(0, 10, 56), Vector3.yAxis)
	Kit.faixa(f, frame, { { 22, 34 }, { 28, 54 }, { 26, 50 }, { 20, 36 } }, 26, math.rad(5), 3, { cor, cor, cor, rgb(56, 146, 196) }, Mat.SmoothPlastic, { name = "LaminaPazinha", shadow = true })
	for _, lado in { -1, 1 } do
		Kit.viga(f, (frame * CFrame.new(lado * 24, 3, -22)).Position, (frame * CFrame.new(lado * 22, 5, -76)).Position, 3, 5, cor, Mat.SmoothPlastic, { name = "BordaPazinha" })
	end
	Kit.cilindro(f, (frame * CFrame.new(0, 1, -2)).Position, p + Vector3.new(-4, 62, -4), 12, rgb(56, 146, 196), Mat.SmoothPlastic, { name = "GolaPazinha", shadow = true })
end

local function balde(root: Instance)
	local f = Kit.pasta(root, "BaldeGigante")
	local p = achar(120, -230, 70)
	local cor, cor2 = rgb(236, 168, 40), rgb(206, 140, 30)
	-- tronco de cone em 3 discos (afunila para baixo)
	Kit.disco(f, p + Vector3.new(0, 20, 0), 96, 40, cor, Mat.SmoothPlastic, { name = "BaldeBase", shadow = true })
	Kit.disco(f, p + Vector3.new(0, 60, 0), 108, 40, cor, Mat.SmoothPlastic, { name = "BaldeMeio", shadow = true })
	Kit.disco(f, p + Vector3.new(0, 100, 0), 120, 40, cor, Mat.SmoothPlastic, { name = "BaldeTopo", shadow = true })
	Kit.disco(f, p + Vector3.new(0, 122, 0), 126, 6, cor2, Mat.SmoothPlastic, { name = "AroBalde", shadow = true })
	Kit.disco(f, p + Vector3.new(0, 123.5, 0), 100, 1, rgb(20, 24, 30), Mat.SmoothPlastic, { name = "InteriorBalde", collide = false })
	-- alca caida de lado
	local a, b, c = p + Vector3.new(-60, 120, 0), p + Vector3.new(-92, 168, 0), p + Vector3.new(-120, 126, 0)
	Kit.cilindro(f, a, b, 6, rgb(110, 110, 120), Mat.Metal, { name = "AlcaBalde", collide = false })
	Kit.cilindro(f, b, c, 6, rgb(110, 110, 120), Mat.Metal, { name = "AlcaBalde", collide = false })
end

-- 4) folhas caidas enormes e gravetos-tronco
-- QG-009: sem laranja saturado (lia como placa); marrons e ocres de folha seca / verde-oliva de folha viva
local CORES_SECAS = { rgb(152, 124, 72), rgb(128, 98, 62), rgb(110, 120, 58), rgb(170, 146, 92), rgb(104, 78, 52), rgb(84, 118, 52) }

local function folhaEnorme(f: Instance, rng: Random, p: Vector3)
	local ang = rng:NextNumber(0, math.pi * 2)
	local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
	local L = rng:NextNumber(60, 100)
	local W = L * rng:NextNumber(0.32, 0.45) -- folha estreita e alongada, nao placa
	local cor = CORES_SECAS[rng:NextInteger(1, #CORES_SECAS)]
	local c2 = cor:Lerp(rgb(90, 60, 40), 0.25)
	Kit.folhaReal(f, p - dir * L * 0.5, dir, L, W, cor, c2, "FolhaEnorme")
end

local function gravetoTronco(f: Instance, rng: Random, p: Vector3)
	local ang = rng:NextNumber(0, math.pi * 2)
	local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
	local len = rng:NextNumber(170, 280)
	local d = rng:NextNumber(14, 26)
	-- semienterrado: topo ~6 acima do chao (da para pular por cima)
	local cy = p.Y + 6 - d / 2
	local a, b = Vector3.new(p.X, cy, p.Z) - dir * len / 2, Vector3.new(p.X, cy + rng:NextNumber(0, 3), p.Z) + dir * len / 2
	local cor = Kit.varia(rgb(112, 84, 58), rng, 0.05)
	Kit.cilindro(f, a, b, d, cor, Mat.Wood, { name = "GravetoTronco", shadow = true })
end

local function chaoEnorme(root: Instance, rng: Random)
	local ff = Kit.pasta(root, "FolhasEnormes")
	local n, tent = 0, 0
	while n < ORC.folhas / 6 and tent < 400 do
		tent += 1
		local x, z = rng:NextNumber(-Kit.LIMITE_X + 40, Kit.LIMITE_X - 40), rng:NextNumber(-200, Kit.LIMITE_Z_SUL - 60)
		if x * x + z * z > 70 * 70 and Kit.livre(x, z, 40) then
			n += 1
			folhaEnorme(ff, rng, Vector3.new(x, Kit.chao(x, z), z))
		end
	end
	local fg = Kit.pasta(root, "GravetosTronco")
	n, tent = 0, 0
	while n < 12 and tent < 400 do
		tent += 1
		local x, z = rng:NextNumber(-Kit.LIMITE_X + 60, Kit.LIMITE_X - 60), rng:NextNumber(-200, Kit.LIMITE_Z_SUL - 80)
		if x * x + z * z > 90 * 90 and Kit.livre(x, z, 60) then
			n += 1
			gravetoTronco(fg, rng, Vector3.new(x, Kit.chao(x, z), z))
		end
	end
end

function M.build(root: Instance)
	local rng = Random.new(808)
	Kit.categoria("imersao")
	capimTrilha(root, rng)
	sombrasELuz(root, rng)
	regador(root)
	pazinha(root)
	balde(root)
	chaoEnorme(root, rng)
end

return M
