-- Marcos de leitura: spawn (tampinha), chinelo-montanha, lata deitada, arvore com raizes grandes.
local Kit = require(script.Parent:WaitForChild("Kit"))

local M = {}
local Mat = Enum.Material
local rgb = Color3.fromRGB
local CYL = Enum.PartType.Cylinder

local function spawn(root: Instance)
	-- tampinha de garrafa como plataforma de spawn (baixa, 2.4 studs; area segura r=48)
	local s = Instance.new("SpawnLocation")
	s.Name = "SpawnGramaAlta"
	s.Anchored = true
	s.Shape = CYL
	s.Size = Vector3.new(2.4, 16, 16)
	s.CFrame = CFrame.new(Kit.SPAWN + Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, 0, math.rad(90))
	s.Color = rgb(206, 58, 48)
	s.Material = Mat.Metal
	s.Neutral = true
	s.Duration = 3
	s.CastShadow = true
	s.TopSurface = Enum.SurfaceType.Smooth
	s.Parent = root
	Kit.total += 1
	Kit.porCategoria.marcos = (Kit.porCategoria.marcos or 0) + 1
	Kit.disco(root, Kit.SPAWN + Vector3.new(0, 2.45, 0), 12.5, 0.2, rgb(236, 226, 205), Mat.SmoothPlastic, { name = "MioloTampa", collide = false })
end

local function chinelo(root: Instance)
	local m = Instance.new("Model")
	m.Name = "ChineloMontanha"
	local C = CFrame.new(Kit.CHINELO) * CFrame.Angles(0, math.rad(20), 0)
	local sola, palm, tira = rgb(232, 96, 62), rgb(246, 236, 214), rgb(70, 150, 220)
	local H = 6 -- da pra pular em cima (pulo ~7)
	local function disco(lz, d, y, h, cor)
		local cf = C * CFrame.new(0, y, lz) * CFrame.Angles(0, 0, math.rad(90))
		Kit.new(m, Vector3.new(h, d, d), cf, cor, Mat.SmoothPlastic, { name = "Sola", shape = CYL, shadow = true })
	end
	-- sola emborrachada (calcanhar, meio, ponta)
	disco(30, 52, H / 2, H, sola)
	disco(-30, 60, H / 2, H, sola)
	Kit.new(m, Vector3.new(50, H, 60), C * CFrame.new(0, H / 2, 0), sola, Mat.SmoothPlastic, { name = "Sola", shadow = true })
	-- palmilha
	disco(30, 47, H + 0.5, 1, palm)
	disco(-30, 55, H + 0.5, 1, palm)
	Kit.new(m, Vector3.new(45, 1, 60), C * CFrame.new(0, H + 0.5, 0), palm, Mat.SmoothPlastic, { name = "Palmilha" })
	-- tiras em Y: pino entre os dedos ate as laterais (da pra passar por baixo)
	local pino = (C * CFrame.new(0, H + 9, -38)).Position
	Kit.cilindro(m, (C * CFrame.new(0, H, -38)).Position, pino, 4, tira, Mat.SmoothPlastic, { name = "Pino" })
	Kit.bola(m, pino, 6, tira, Mat.SmoothPlastic, { name = "NoTira" })
	for _, lado in { -1, 1 } do
		local meio = (C * CFrame.new(lado * 15, H + 12, -12)).Position
		local fim = (C * CFrame.new(lado * 25, H + 0.5, 8)).Position
		Kit.viga(m, pino, meio, 7, 2.5, tira, Mat.SmoothPlastic, { name = "Tira", shadow = true })
		Kit.viga(m, meio, fim, 7, 2.5, tira, Mat.SmoothPlastic, { name = "Tira", shadow = true })
		Kit.bola(m, meio, 3.2, tira, Mat.SmoothPlastic, { name = "DobraTira" })
	end
	m.Parent = root
end

local function lata(root: Instance)
	local m = Instance.new("Model")
	m.Name = "LataGigante"
	local L = CFrame.new(Kit.LATA + Vector3.new(0, 16.5, 0)) * CFrame.Angles(0, math.rad(25), 0) -- um pouco afundada
	local metal = rgb(190, 195, 205)
	Kit.new(m, Vector3.new(40, 36, 36), L, metal, Mat.Metal, { name = "Corpo", shape = CYL, shadow = true, reflectance = 0.1 })
	Kit.new(m, Vector3.new(24, 36.4, 36.4), L, rgb(210, 60, 55), Mat.SmoothPlastic, { name = "Rotulo", shape = CYL })
	Kit.new(m, Vector3.new(4, 36.7, 36.7), L * CFrame.new(5, 0, 0), rgb(245, 225, 120), Mat.SmoothPlastic, { name = "FaixaRotulo", shape = CYL })
	for _, x in { -20, 20 } do
		Kit.new(m, Vector3.new(1.6, 37.4, 37.4), L * CFrame.new(x, 0, 0), rgb(168, 172, 180), Mat.Metal, { name = "Aro", shape = CYL })
	end
	-- boca aberta (escura) virada para o spawn e argola na tampa
	Kit.new(m, Vector3.new(0.4, 32, 32), L * CFrame.new(20.9, 0, 0), rgb(26, 26, 30), Mat.SmoothPlastic, { name = "BocaAberta", shape = CYL, collide = false })
	Kit.new(m, Vector3.new(1, 11, 11), L * CFrame.new(-21, 8, 0), rgb(150, 155, 165), Mat.Metal, { name = "Argola", shape = CYL })
	Kit.new(m, Vector3.new(1.2, 5, 5), L * CFrame.new(-21.2, 8, 0), rgb(60, 62, 66), Mat.Metal, { name = "FuroArgola", shape = CYL, collide = false })
	m.Parent = root
end

-- raiz: segue uma trilha que emerge do tronco, afunda, arqueia e some na terra
local function raiz(f: Instance, inicio: Vector3, dir: Vector3, n: number, passo: number, r0: number, r1: number, rng: Random, cor: Color3)
	local pts = {}
	local p = inicio
	local d = dir
	for i = 0, n do
		local t = i / n
		-- perfil de altura: sai alto do tronco, encosta no chao, arco, enterra
		local y = 22 * (1 - t) ^ 2 + 9 * math.sin(t * math.pi * 1.6) - 4 * t
		table.insert(pts, { Vector3.new(p.X, y, p.Z), r0 + (r1 - r0) * t })
		local ang = rng:NextNumber(-0.28, 0.28)
		d = (CFrame.Angles(0, ang, 0) * d).Unit
		p += d * passo
	end
	for i = 1, #pts - 1 do
		local a, b = pts[i], pts[i + 1]
		local diam = (a[2] + b[2])
		local c = Kit.varia(cor, rng, 0.04)
		Kit.cilindro(f, a[1], b[1], diam, c, Mat.Wood, { name = "Raiz", shadow = diam > 14 })
		if i > 1 then
			Kit.bola(f, a[1], a[2] * 2 + 0.4, c, Mat.Wood, { name = "NoRaiz" })
		end
	end
end

local function arvore(root: Instance)
	local f = Kit.pasta(root, "ArvoreRaizes")
	local rng = Random.new(1313)
	local T = Kit.ARVORE
	local casca, casca2 = rgb(96, 72, 52), rgb(78, 58, 42)
	Kit.cilindro(f, T + Vector3.new(0, -20, 0), T + Vector3.new(0, 900, 0), 130, casca, Mat.Wood, { name = "Tronco", shadow = true })
	Kit.cilindro(f, T + Vector3.new(26, -20, -18), T + Vector3.new(14, 900, -8), 96, casca2, Mat.Wood, { name = "Tronco", shadow = true })
	Kit.cilindro(f, T + Vector3.new(-22, -20, 28), T + Vector3.new(-10, 900, 14), 100, casca2, Mat.Wood, { name = "Tronco", shadow = true })
	Kit.bola(f, T + Vector3.new(0, -52, 0), 176, casca, Mat.Wood, { name = "BaseTronco", shadow = true })
	-- musgo na base
	Kit.bola(f, T + Vector3.new(40, -38, 30), 90, rgb(84, 110, 52), Mat.Grass, { name = "Musgo" })
	local centro = (Vector3.new(0, 0, 0) - T) * Vector3.new(1, 0, 1)
	local base = centro.Unit
	local spec = {
		-- angulo relativo, segmentos, passo, raio inicial, raio final
		{ 0, 8, 26, 20, 5 }, -- raiz mestra rumo ao centro do quintal
		{ -0.75, 6, 24, 15, 4 },
		{ 0.6, 7, 24, 16, 4 },
		{ 1.35, 5, 22, 13, 4 },
		{ -1.5, 5, 22, 13, 4 },
	}
	for _, s in spec do
		local d = (CFrame.Angles(0, s[1], 0) * base).Unit
		local inicio = T + d * 58
		raiz(f, inicio, d, s[2], s[3], s[4], s[5], rng, casca)
	end
end

function M.build(root: Instance)
	Kit.categoria("marcos")
	spawn(root)
	chinelo(root)
	lata(root)
	Kit.categoria("arvore")
	arvore(root)
end

return M
