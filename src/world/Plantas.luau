-- Vegetacao: grama em tufos (laminas afuniladas e curvas), folha larga, trevo, cogumelo, flor, muda.
-- Orcamento por categoria; decorativos finos nao colidem (fisica barata no mobile).
local Kit = require(script.Parent:WaitForChild("Kit"))

local M = {}
local Mat = Enum.Material
local rgb = Color3.fromRGB
local CYL = Enum.PartType.Cylinder

local ORC_GRAMA = 1500 -- QG-008: 2000 -> 1500 (campo aberto longe; a densidade foi para as trilhas em Imersao.luau)
local ORC_FLORESTA = 1700 -- QG-008: 1800 -> 1700 (capim gigante com copa, sem colisao, com sombra)
local X_MAX = Kit.LIMITE_X - 26 -- QG-006: faixa de espalhamento (era 300)
local Z_MAX = Kit.LIMITE_Z_SUL - 40 -- (era 300)

local NAO_COLIDE = { collide = false }

-- ===== grama =====
local VERDES = {
	{ rgb(52, 96, 36), rgb(78, 132, 48), rgb(118, 164, 66) },
	{ rgb(60, 108, 40), rgb(92, 148, 56), rgb(140, 178, 78) },
	{ rgb(46, 86, 40), rgb(66, 118, 50), rgb(98, 150, 64) },
	{ rgb(70, 110, 44), rgb(110, 150, 60), rgb(164, 180, 90) },
}
local SECA = { rgb(132, 118, 70), rgb(170, 150, 90), rgb(204, 184, 120) }

local function lamina(f: Instance, base: Vector3, fora: Vector3, h: number, w: number, inclina: number, dobra: number, cores: { Color3 }, sombra: boolean)
	local dir = (Vector3.yAxis * math.cos(inclina) + fora * math.sin(inclina)).Unit
	local frame = CFrame.lookAt(base, base + dir, fora)
	local thick = math.clamp(w * 0.16, 0.3, 0.6)
	local o = { collide = false, shadow = sombra }
	if h > 38 then
		-- QG-009: lamina afunila de verdade (larga na base, fina na ponta) e arqueia suave
		Kit.faixa(f, frame, { { h * 0.42, w }, { h * 0.34, w * 0.5 } }, h * 0.36, dobra * 0.8, thick, cores, Mat.SmoothPlastic, o)
	else
		Kit.faixa(f, frame, { { h * 0.5, w * 0.9 }, { h * 0.2, w * 0.45 } }, h * 0.45, dobra * 1.1, thick, { cores[1], cores[2], cores[3] }, Mat.SmoothPlastic, o)
	end
end

local function tufo(f: Instance, rng: Random, x: number, z: number, escala: number)
	local y = Kit.chao(x, z) - 1.2
	local n = rng:NextInteger(3, 7)
	local paleta = VERDES[rng:NextInteger(1, #VERDES)]
	local alto = rng:NextNumber(30, 72) * escala
	local giro = rng:NextNumber(0, math.pi * 2)
	for i = 1, n do
		local a = giro + (i / n) * math.pi * 2 + rng:NextNumber(-0.5, 0.5)
		local fora = Vector3.new(math.cos(a), 0, math.sin(a))
		local base = Vector3.new(x, y, z) + fora * rng:NextNumber(0.4, 2.6)
		-- uma lamina dominante, demais menores e mais abertas
		local h = (i == 1) and alto or alto * rng:NextNumber(0.4, 0.85)
		local w = math.clamp(h * rng:NextNumber(0.045, 0.07), 1.3, 4.2)
		local inclina = math.rad(rng:NextNumber(4, 22) + (i == 1 and 0 or 10))
		local dobra = math.rad(rng:NextNumber(7, 20))
		local cores = rng:NextNumber() < 0.12 and SECA or paleta
		lamina(f, base, fora, h, w, inclina, dobra, cores, h > 50 and rng:NextNumber() < 0.5)
	end
end

local function grama(root: Instance, rng: Random)
	local f = Kit.pasta(root, "GramaGigante")
	Kit.categoria("grama")
	local function cheio()
		return Kit.usado("grama") >= ORC_GRAMA - 30
	end
	-- 1) borda: parede de capim no sul e ao pe das cercas (esconde o fim do mapa)
	local borda = 0
	while borda < 70 and not cheio() do
		local lado = rng:NextInteger(1, 3)
		local x, z
		-- QG-006: faixas derivadas dos limites do mapa ampliado
		local LX, LZ = Kit.LIMITE_X, Kit.LIMITE_Z_SUL
		if lado == 1 then
			x, z = rng:NextNumber(-LX + 6, LX - 6), rng:NextNumber(LZ - 50, LZ - 5)
		elseif lado == 2 then
			x, z = rng:NextNumber(-LX + 4, -LX + 31), rng:NextNumber(-210, LZ - 40)
		else
			x, z = rng:NextNumber(LX - 31, LX - 4), rng:NextNumber(-210, LZ - 40)
		end
		if Kit.livre(x, z, 2) then
			borda += 1
			tufo(f, rng, x, z, 1.2)
		end
	end
	-- 2) moitas agrupadas (3-5 tufos) espalhadas
	local tent = 0
	while not cheio() and tent < 2400 do
		tent += 1
		local cx, cz = rng:NextNumber(-X_MAX, X_MAX), rng:NextNumber(-215, Z_MAX)
		if Kit.livre(cx, cz, 10) then
			for _ = 1, rng:NextInteger(2, 5) do
				local x, z = cx + rng:NextNumber(-14, 14), cz + rng:NextNumber(-14, 14)
				if Kit.livre(x, z, 3) and not cheio() then
					tufo(f, rng, x, z, rng:NextNumber(0.7, 1.05))
				end
			end
		end
	end
end

-- ===== floresta de capim (QG-007): laminas de 130-260 studs que arqueiam no alto e fazem copa/sombra =====
local VERDES_ALTO = {
	{ rgb(44, 88, 34), rgb(70, 124, 44), rgb(112, 160, 62) },
	{ rgb(52, 98, 38), rgb(84, 138, 52), rgb(132, 172, 72) },
	{ rgb(40, 80, 36), rgb(60, 110, 46), rgb(96, 146, 60) },
}

local function capimGigante(f: Instance, rng: Random, x: number, z: number, escala: number)
	local y = Kit.chao(x, z) - 3
	local n = rng:NextInteger(2, 3)
	local paleta = rng:NextNumber() < 0.1 and SECA or VERDES_ALTO[rng:NextInteger(1, #VERDES_ALTO)]
	local giro = rng:NextNumber(0, math.pi * 2)
	local o = { collide = false, shadow = true }
	for i = 1, n do
		local a = giro + (i / n) * math.pi * 2 + rng:NextNumber(-0.5, 0.5)
		local fora = Vector3.new(math.cos(a), 0, math.sin(a))
		local base = Vector3.new(x, y, z) + fora * rng:NextNumber(0.5, 5)
		local h = rng:NextNumber(150, 260) * escala * (i == 1 and 1 or rng:NextNumber(0.55, 0.85))
		local w = math.clamp(h * rng:NextNumber(0.04, 0.055), 6, 13)
		local inclina = math.rad(rng:NextNumber(2, 9))
		local dir = (Vector3.yAxis * math.cos(inclina) + fora * math.sin(inclina)).Unit
		local frame = CFrame.lookAt(base, base + dir, fora)
		-- haste reta e grossa, depois a ponta dobra forte para fora: vista de baixo vira copa
		Kit.faixa(f, frame, { { h * 0.5, w }, { h * 0.3, w * 0.55 } }, h * 0.3, math.rad(rng:NextNumber(16, 30)), 0.9, paleta, Mat.SmoothPlastic, o)
	end
end

local function folhasCaindo(f: Instance, centro: Vector3)
	local p = Kit.new(f, Vector3.new(220, 10, 220), CFrame.new(centro + Vector3.new(0, 170, 0)), Color3.new(), nil, { name = "VolumeFolhas", collide = false, transparency = 1 })
	local e = Instance.new("ParticleEmitter")
	e.Name = "FolhaCaindo"
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.EmissionDirection = Enum.NormalId.Bottom
	e.Rate = 1.5 -- QG-023b: 2 -> 1.5 (5 emissores, ~130 vivas)
	e.Lifetime = NumberRange.new(12, 17)
	e.Speed = NumberRange.new(5, 9)
	e.SpreadAngle = Vector2.new(30, 30)
	e.Acceleration = Vector3.new(1.5, 0, 0.8)
	e.RotSpeed = NumberRange.new(-60, 60)
	e.Size = NumberSequence.new(1.4, 1.8)
	e.Color = ColorSequence.new(rgb(196, 200, 90), rgb(150, 170, 70))
	e.LightEmission = 0.15
	e.LightInfluence = 0.8
	e.Parent = p
end

local function floresta(root: Instance, rng: Random)
	local f = Kit.pasta(root, "FlorestaCapim")
	Kit.categoria("floresta")
	local function cheio()
		return Kit.usado("floresta") >= ORC_FLORESTA - 16
	end
	-- fora dos nucleos dos biomas (cada um tem sua cara), fora da varanda e da clareira do spawn
	local function cabe(x: number, z: number): boolean
		if x * x + z * z < 85 * 85 or z < -200 then
			return false
		end
		for _, b in Kit.BIOMAS do
			if b.id ~= "GramaAlta" and (x - b.x) ^ 2 + (z - b.z) ^ 2 < (b.r * 0.8) ^ 2 then
				return false
			end
		end
		return Kit.livre(x, z, 10)
	end
	-- 1) paredes de capim ao longo das trilhas: a trilha de terra corta a floresta
	local tent = 0
	while not cheio() and tent < 2600 do
		tent += 1
		local c = Kit.caminhos[rng:NextInteger(1, #Kit.caminhos)]
		local i = rng:NextInteger(1, #c - 1)
		local a, b = c[i], c[i + 1]
		local p = a:Lerp(b, rng:NextNumber())
		local perp = Vector2.new(-(b - a).Y, (b - a).X).Unit * (rng:NextNumber() < 0.5 and -1 or 1)
		local q = p + perp * rng:NextNumber(24, 75)
		if cabe(q.X, q.Y) then
			capimGigante(f, rng, q.X, q.Y, rng:NextNumber(0.85, 1.15))
		end
		if Kit.usado("floresta") > ORC_FLORESTA * 0.6 then
			break
		end
	end
	-- 2) bosques densos no campo entre biomas (ruido decide onde ha mata e onde ha clareira)
	tent = 0
	while not cheio() and tent < 4000 do
		tent += 1
		local x, z = rng:NextNumber(-Kit.LIMITE_X + 30, Kit.LIMITE_X - 30), rng:NextNumber(-200, Kit.LIMITE_Z_SUL - 30)
		if math.noise(x / 120, z / 120, 1.9) > -0.05 and cabe(x, z) then
			capimGigante(f, rng, x, z, rng:NextNumber(0.8, 1.2))
		end
	end
	-- folhas/sementes caindo das copas em alguns pontos da mata
	Kit.categoria("fx")
	for _, c in { Vector3.new(-200, 0, 200), Vector3.new(220, 0, 120), Vector3.new(-120, 0, -120), Vector3.new(160, 0, 420), Vector3.new(-260, 0, 400) } do
		folhasCaindo(f, c)
	end
end

-- ===== folha larga curva (tipo taioba) =====
function M.folhaLarga(f: Instance, base: Vector3, escala: number, rng: Random)
	local verde = rgb(58, 122, 46)
	local nFolhas = rng:NextInteger(4, 5)
	local giro = rng:NextNumber(0, math.pi * 2)
	for i = 1, nFolhas do
		local a = giro + (i / nFolhas) * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
		local fora = Vector3.new(math.cos(a), 0, math.sin(a))
		local H = rng:NextNumber(16, 30) * escala
		local topo = base + fora * (6 * escala) + Vector3.new(0, H, 0)
		Kit.cilindro(f, base, topo, 1.6 * escala, rgb(96, 140, 60), Mat.SmoothPlastic, NAO_COLIDE)
		local subida = math.rad(rng:NextNumber(18, 34))
		local dir = (fora * math.cos(subida) + Vector3.yAxis * math.sin(subida)).Unit
		local frame = CFrame.lookAt(topo, topo + dir, Vector3.yAxis)
		local L = rng:NextNumber(9, 12) * escala
		local W = L * rng:NextNumber(1.3, 1.6)
		local c1 = Kit.varia(verde, rng, 0.05)
		local c2 = c1:Lerp(rgb(120, 170, 70), 0.3)
		-- dobra negativa = folha arqueia e cai na ponta; colide (da pra subir)
		Kit.faixa(f, frame, { { L * 0.7, W * 0.55 }, { L, W }, { L, W * 0.92 }, { L * 0.8, W * 0.7 } }, L * 1.1, math.rad(-16), 0.7, { c1, c1, c2, c2 }, Mat.SmoothPlastic, { shadow = true })
	end
end

-- ===== trevo =====
local function trevo(f: Instance, rng: Random, p: Vector3)
	local h = rng:NextNumber(12, 26)
	local topo = p + Vector3.new(rng:NextNumber(-2, 2), h, rng:NextNumber(-2, 2))
	Kit.cilindro(f, p, topo, 1, rgb(110, 150, 70), Mat.SmoothPlastic, NAO_COLIDE)
	local verde = Kit.varia(rgb(62, 128, 52), rng, 0.05)
	local giro = rng:NextNumber(0, math.pi * 2)
	local d = rng:NextNumber(7, 10)
	for i = 1, 3 do
		local a = giro + i * math.pi * 2 / 3
		local r = Vector3.new(math.cos(a), 0, math.sin(a))
		local pos = topo + r * (d * 0.42) + Vector3.new(0, 0.4, 0)
		local cf = CFrame.lookAt(pos, pos + r) * CFrame.Angles(math.rad(14), 0, 0) * CFrame.Angles(0, 0, math.rad(90))
		Kit.new(f, Vector3.new(0.4, d, d), cf, verde, Mat.SmoothPlastic, { shape = CYL, collide = false })
	end
end

-- ===== cogumelo =====
local function cogumelo(f: Instance, rng: Random, p: Vector3, tam: number, vermelho: boolean)
	local h = tam * rng:NextNumber(1.0, 1.5)
	local D = tam * rng:NextNumber(1.3, 1.7)
	local caule = rgb(236, 226, 206)
	local chapeu = vermelho and rgb(196, 52, 40) or rgb(150, 104, 64)
	local topo = p + Vector3.new(rng:NextNumber(-1, 1), h, rng:NextNumber(-1, 1))
	local grande = tam > 10
	local o = { collide = grande, shadow = grande }
	Kit.cilindro(f, p + Vector3.new(0, -1, 0), topo, tam * 0.35, caule, Mat.SmoothPlastic, o)
	Kit.disco(f, topo, D, D * 0.12, rgb(222, 204, 170), Mat.SmoothPlastic, o)
	Kit.disco(f, topo + Vector3.new(0, D * 0.1, 0), D * 0.96, D * 0.14, chapeu, Mat.SmoothPlastic, o)
	Kit.disco(f, topo + Vector3.new(0, D * 0.22, 0), D * 0.72, D * 0.14, chapeu, Mat.SmoothPlastic, o)
	Kit.bola(f, topo + Vector3.new(0, D * 0.2, 0), D * 0.58, chapeu, Mat.SmoothPlastic, o)
	if vermelho then
		for _ = 1, 3 do
			local a = rng:NextNumber(0, math.pi * 2)
			local q = topo + Vector3.new(math.cos(a) * D * 0.3, D * 0.4, math.sin(a) * D * 0.3)
			Kit.bola(f, q, D * 0.1, rgb(248, 244, 232), Mat.SmoothPlastic, NAO_COLIDE)
		end
	end
end

-- ===== flor =====
local CORES_FLOR = { rgb(250, 214, 70), rgb(246, 246, 238), rgb(236, 128, 170), rgb(170, 120, 220), rgb(250, 150, 60) }
local function flor(f: Instance, rng: Random, p: Vector3)
	local h = rng:NextNumber(30, 52)
	local meio = p + Vector3.new(rng:NextNumber(-3, 3), h * 0.5, rng:NextNumber(-3, 3))
	local topo = meio + Vector3.new(rng:NextNumber(-5, 5), h * 0.5, rng:NextNumber(-5, 5))
	local haste = rgb(86, 136, 58)
	Kit.cilindro(f, p, meio, 1.4, haste, Mat.SmoothPlastic, NAO_COLIDE)
	Kit.cilindro(f, meio, topo, 1.2, haste, Mat.SmoothPlastic, NAO_COLIDE)
	-- folhinha na haste
	local fora = Vector3.new(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1))
	if fora.Magnitude < 0.1 then
		fora = Vector3.xAxis
	end
	fora = fora.Unit
	local fr = CFrame.lookAt(meio, meio + (fora + Vector3.new(0, 0.6, 0)).Unit, Vector3.yAxis)
	Kit.faixa(f, fr, { { 5, 3.2 } }, 5, math.rad(-20), 0.4, { rgb(74, 130, 52) }, Mat.SmoothPlastic, NAO_COLIDE)
	local cor = CORES_FLOR[rng:NextInteger(1, #CORES_FLOR)]
	local d = rng:NextNumber(6, 8)
	local giro = rng:NextNumber(0, math.pi * 2)
	for i = 1, 5 do
		local a = giro + i * math.pi * 2 / 5
		local r = Vector3.new(math.cos(a), 0, math.sin(a))
		local pos = topo + r * (d * 0.48)
		local cf = CFrame.lookAt(pos, pos + r) * CFrame.Angles(math.rad(22), 0, 0) * CFrame.Angles(0, 0, math.rad(90))
		Kit.new(f, Vector3.new(0.4, d, d), cf, Kit.varia(cor, rng, 0.04), Mat.SmoothPlastic, { shape = CYL, collide = false })
	end
	Kit.bola(f, topo + Vector3.new(0, 0.8, 0), d * 0.55, cor == CORES_FLOR[1] and rgb(170, 100, 40) or rgb(250, 200, 60), Mat.SmoothPlastic, NAO_COLIDE)
end

-- ===== muda =====
local function muda(f: Instance, rng: Random, p: Vector3)
	local h = rng:NextNumber(10, 20)
	local meio = p + Vector3.new(rng:NextNumber(-2, 2), h * 0.55, rng:NextNumber(-2, 2))
	local topo = meio + Vector3.new(rng:NextNumber(-2.5, 2.5), h * 0.45, rng:NextNumber(-2.5, 2.5))
	local haste = rgb(150, 170, 90)
	Kit.cilindro(f, p, meio, 1.3, haste, Mat.SmoothPlastic, NAO_COLIDE)
	Kit.cilindro(f, meio, topo, 1.1, haste, Mat.SmoothPlastic, NAO_COLIDE)
	local a = rng:NextNumber(0, math.pi * 2)
	for _, s in { 1, -1 } do
		local r = Vector3.new(math.cos(a) * s, 0, math.sin(a) * s)
		local fr = CFrame.lookAt(topo, topo + (r + Vector3.new(0, 0.5, 0)).Unit, Vector3.yAxis)
		Kit.faixa(f, fr, { { 3.5, 4.5 } }, 3.5, math.rad(-18), 0.4, { rgb(120, 180, 70) }, Mat.SmoothPlastic, NAO_COLIDE)
	end
end

local function achar(rng: Random, r: number, xmin: number, xmax: number, zmin: number, zmax: number): Vector3?
	for _ = 1, 60 do
		local x, z = rng:NextNumber(xmin, xmax), rng:NextNumber(zmin, zmax)
		if Kit.livre(x, z, r) then
			return Vector3.new(x, Kit.chao(x, z), z)
		end
	end
	return nil
end

local function diversas(root: Instance, rng: Random)
	Kit.categoria("plantas")
	local f = Kit.pasta(root, "Plantas")
	-- folhas largas: nos morros e junto a cerca/varanda
	for _ = 1, 13 do -- QG-007: 8 -> 13
		local p = achar(rng, 26, -X_MAX, X_MAX, -215, Z_MAX)
		if p then
			M.folhaLarga(f, p, rng:NextNumber(0.9, 1.25), rng)
		end
	end
	-- trevos em canteiros (inclui borda da clareira do spawn: baixos e sem colisao)
	for _ = 1, 9 do
		local c = achar(rng, 14, -X_MAX, X_MAX, -215, Z_MAX)
		if c then
			for _ = 1, rng:NextInteger(4, 7) do
				local x, z = c.X + rng:NextNumber(-16, 16), c.Z + rng:NextNumber(-16, 16)
				trevo(f, rng, Vector3.new(x, Kit.chao(x, z) - 0.5, z))
			end
		end
	end
	for i = 1, 6 do
		local a = i * math.pi * 2 / 6 + 0.4
		local x, z = math.cos(a) * 40, math.sin(a) * 40
		if Kit.distRachadura(x, z) > 14 then
			trevo(f, rng, Vector3.new(x, Kit.chao(x, z) - 0.5, z))
		end
	end
	-- cogumelos em grupos (perto da arvore e da sombra da varanda)
	local grupos = {
		Kit.ARVORE + Vector3.new(95, 0, -35),
		Kit.ARVORE + Vector3.new(60, 0, -90),
		Vector3.new(-150, 0, -205),
		Vector3.new(230, 0, -100), -- QG-006: sai do Areal (cogumelo na areia nao le) para a sombra do morro
	}
	for gi, g in grupos do
		local n = rng:NextInteger(2, 4)
		for k = 1, n do
			local x, z = g.X + rng:NextNumber(-14, 14), g.Z + rng:NextNumber(-14, 14)
			if Kit.livre(x, z, 4) then
				local tam = (k == 1) and rng:NextNumber(10, 15) or rng:NextNumber(4, 9)
				cogumelo(f, rng, Vector3.new(x, Kit.chao(x, z), z), tam, gi % 2 == 1)
			end
		end
	end
	-- flores
	for _ = 1, 24 do -- QG-007: 15 -> 24
		local p = achar(rng, 6, -X_MAX, X_MAX, -215, Z_MAX)
		if p then
			flor(f, rng, p - Vector3.new(0, 0.5, 0))
		end
	end
	-- mudas (brotando na terra batida, inclusive perto da trilha)
	for _ = 1, 18 do
		local p = achar(rng, 3, -X_MAX, X_MAX, -215, Z_MAX)
		if p then
			muda(f, rng, p - Vector3.new(0, 0.5, 0))
		end
	end
end

function M.build(root: Instance)
	local rng = Random.new(2026)
	diversas(root, rng)
	floresta(root, rng)
	grama(root, rng)
end

return M
