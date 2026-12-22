-- QG-010 verticalidade: rotas escalaveis de verdade (rampas/degraus naturais de folha, graveto e raiz),
-- atalhos e recurso bom no topo. Tudo montado no servidor sobre os marcos de shared/data/Biomas.luau.
-- Rotas: chinelo, varanda (degrau + parede), vaso tombado, vaso gigante, copa da mangueira, varal.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(ReplicatedStorage.Shared.Systems.Util)
local Consumo = require(ReplicatedStorage.Shared.Systems.Consumo)
local Biomas = require(ReplicatedStorage.Shared.Data.Biomas)

local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local Mat = Enum.Material
local MARCOS = Biomas.marcos

local pasta = Instance.new("Folder")
pasta.Name = "Verticalidade"
pasta.Parent = workspace

-- paleta natural
local FOLHA_SECA = { rgb(150, 112, 60), rgb(128, 96, 52), rgb(168, 130, 70) }
local FOLHA_VERDE = { rgb(72, 140, 56), rgb(90, 156, 62) }
local CASCA = rgb(98, 72, 50)
local GRAVETO = rgb(122, 88, 54)
local MUSGO = rgb(86, 124, 56)

local NOMES = { seiva = "Gota de Seiva", fibra = "Talo de Fibra", folha = "Folha Larga", vidro = "Caco de Vidro", pedra = "Pedrinha", petala = "Petala", quitina = "Quitina", brasa = "Brasa Viva", graveto = "Graveto" }

-- ===== blocos de construcao =====
local ESP = 2 -- espessura da rampa

-- rampa de a ate b: a superficie de cima passa pela reta a->b. Folha seca/verde com nervura e bordas de graveto.
local function rampa(p: Instance, a: Vector3, b: Vector3, w: number, cor: Color3, material: Enum.Material?, nervura: boolean?)
	local len = (b - a).Magnitude * 1.08
	local cf = CFrame.lookAt((a + b) / 2, b) * CF(0, -ESP / 2, 0)
	Util.parte(p, V3(w, ESP, len), cf, cor, material or Mat.Grass, "Rampa")
	-- bordas: graveto fino junto da lateral (da pra ver o limite e segura o passo)
	for _, lado in { -1, 1 } do
		local off = cf.RightVector * (lado * (w / 2 - 0.5)) + V3(0, 0.9, 0)
		Util.cilindro(p, a + off, b + off, 1.6, GRAVETO, Mat.Wood, "BordaGraveto", true)
	end
	if nervura then
		Util.cilindro(p, a + V3(0, 0.1, 0), b + V3(0, 0.1, 0), 0.9, cor:Lerp(rgb(40, 60, 24), 0.4), Mat.Grass, "Nervura", false)
	end
end

-- espiral de rampas em volta de um eixo. Devolve a lista de pontos (superficie de cima).
-- slope = subida por distancia horizontal (0.58 ~ 30 graus). Cipo de apoio liga cada no ao eixo.
local function espiral(p: Instance, c: Vector3, r: number, a0: number, dir: number, y0: number, y1: number, w: number, slope: number, raioEixo: number?)
	local altura = y1 - y0
	local arco = altura / slope / r
	local n = math.max(2, math.ceil(arco / 0.3))
	local pts = {}
	for i = 0, n do
		local a = a0 + dir * arco * i / n
		pts[i] = V3(c.X + math.cos(a) * r, y0 + altura * i / n, c.Z + math.sin(a) * r)
	end
	for i = 1, n do
		local cor = FOLHA_SECA[(i % #FOLHA_SECA) + 1]
		if i % 4 == 0 then cor = FOLHA_VERDE[(i % #FOLHA_VERDE) + 1] end
		rampa(p, pts[i - 1], pts[i], w, cor, Mat.Grass, true)
		-- no de raiz/pedra preenchendo a dobra por baixo
		Util.bola(p, pts[i] - V3(0, w * 0.6, 0), w * 1.2, CASCA, Mat.Wood, "NoRaiz", true)
		if raioEixo and i % 2 == 0 then
			local alvo = V3(c.X, pts[i].Y - 4, c.Z) + (V3(pts[i].X - c.X, 0, pts[i].Z - c.Z)).Unit * raioEixo
			Util.cilindro(p, pts[i] - V3(0, 4, 0), alvo, 4.5, CASCA, Mat.Wood, "CipoApoio", false)
		end
	end
	return pts, n
end

-- degraus de bloco (pilha de folha seca + graveto na quina)
local function degrau(p: Instance, cf: CFrame, w: number, base: number, topo: number, prof: number, cor: Color3)
	local h = topo - base
	local b = Util.parte(p, V3(w, h, prof), cf * CF(0, -h / 2, 0), CASCA:Lerp(cor, 0.35), Mat.Wood, "DegrauBase")
	Util.parte(p, V3(w + 1, 1.2, prof + 1), cf * CF(0, -0.6, 0), cor, Mat.Grass, "DegrauFolha")
	Util.cilindro(p, (cf * CF(-w / 2, 0.4, prof / 2)).Position, (cf * CF(w / 2, 0.4, prof / 2)).Position, 1.6, GRAVETO, Mat.Wood, "DegrauGraveto", false)
	return b
end

-- ===== recompensa de topo =====
local function tesouro(pos: Vector3, nome: string, premio: { [string]: number }, cor: Color3)
	local lista = {}
	for item, n in premio do table.insert(lista, string.format("%d %s", n, NOMES[item] or item)) end
	table.sort(lista)
	Util.ponto({
		pai = pasta,
		pos = pos,
		nome = nome,
		acao = "Pegar o tesouro",
		objeto = nome .. " (" .. table.concat(lista, ", ") .. ")",
		dist = 16,
		hold = 0.6,
		respawn = 150,
		altPrompt = 3.5,
		visual = function(model, p)
			local gota = Util.bola(model, p + V3(0, 3.4, 0), 3.4, cor, Mat.Glass, "Gema", false)
			gota.Transparency = 0.15
			Util.disco(model, p + V3(0, 0.6, 0), 5, 1.2, rgb(110, 84, 54), Mat.Wood, "Pedestal", false)
			local luz = Instance.new("PointLight")
			luz.Color = cor
			luz.Range = 22
			luz.Brightness = 1.6
			luz.Shadows = false
			luz.Parent = gota
			Util.faisca(gota, rgb(255, 238, 190), 6, 1.2)
			-- coluna de brilho para ler de longe
			local col = Instance.new("ParticleEmitter")
			col.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			col.Rate = 3 -- QG-022: 4 -> 3
			col.Lifetime = NumberRange.new(3.5, 4.5)
			col.Speed = NumberRange.new(10, 14)
			col.EmissionDirection = Enum.NormalId.Top
			col.SpreadAngle = Vector2.new(4, 4)
			col.Size = NumberSequence.new(2.2)
			col.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.3), NumberSequenceKeypoint.new(1, 1) })
			col.Color = ColorSequence.new(cor)
			col.LightEmission = 1
			col.Parent = gota
		end,
		usar = function(player)
			for item, n in premio do
				Util.addInv(player, item, n)
				Util.avisar(player, NOMES[item] or item, n, Util.inv(player, item), item)
			end
			return true
		end,
	})
end

-- ===== rotas =====

-- 1) chinelo: folha seca encostada no calcanhar -> palmilha -> degraus de graveto entre as tiras ate o nozinho
local function chinelo()
	local C = CF(MARCOS.CHINELO.x, 0, MARCOS.CHINELO.z) * CFrame.Angles(0, math.rad(20), 0)
	local p = Instance.new("Folder"); p.Name = "RotaChinelo"; p.Parent = pasta
	local y0 = Util.chao(MARCOS.CHINELO.x, MARCOS.CHINELO.z)
	local function w(x, y, z) return (C * CF(x, y, z)).Position end
	-- rampa de folha: chao (atras do calcanhar) -> palmilha (topo ~7)
	rampa(p, w(0, y0 - 0.5, 66), w(0, y0 + 7, 44), 14, FOLHA_SECA[1], Mat.Grass, true)
	-- degraus entre as tiras (eixo central do chinelo, ponta = -Z)
	local altos = { 10.5, 14, 17.5 }
	local zs = { -14, -22, -30 }
	for i, topo in altos do
		degrau(p, C * CF(0, topo + y0, zs[i]), 9, y0 + 7, y0 + topo, 8, FOLHA_VERDE[(i % 2) + 1])
	end
	tesouro(w(0, y0 + 17.5, -30), "Gota Dourada do Chinelo", { seiva = 3, fibra = 2 }, rgb(255, 196, 70))
end

-- 2) varanda: rampa de folha ate o degrau + escadinha de folha/graveto encostada na parede ate o piso
local function varanda()
	local p = Instance.new("Folder"); p.Name = "RotaVaranda"; p.Parent = pasta
	local FRENTE, TOPO_DEGRAU, PISO = -260, 25.6, 51.4
	local x = -120
	-- rampa do chao ate a borda do degrau (z -220)
	local yc = Util.chao(x, -150)
	rampa(p, V3(x, yc - 0.5, -150), V3(x, TOPO_DEGRAU, -221), 16, FOLHA_SECA[2], Mat.Grass, true)
	-- escadinha encostada na parede (do degrau ao piso da varanda), degraus mais fundos embaixo
	local sx = -190
	local n = 6
	local passo = (PISO - TOPO_DEGRAU) / n
	for i = 1, n do
		local topo = TOPO_DEGRAU + passo * i
		local prof = 36 - (i - 1) * 5.6
		local cf = CF(sx, topo, FRENTE + 3 + prof / 2) * CFrame.Angles(0, math.rad((i % 2 == 0) and 3 or -3), 0)
		degrau(p, cf, 22, TOPO_DEGRAU, topo, prof, i % 2 == 0 and FOLHA_VERDE[1] or FOLHA_SECA[3])
	end
	-- recurso no piso: ao lado do topo da escada
	tesouro(V3(sx + 28, PISO, FRENTE - 20), "Caco Brilhante da Varanda", { vidro = 2, pedra = 3 }, rgb(150, 220, 255))
end

-- 3) vaso tombado (sobre a varanda): espiral de folha e raiz ate o topo; prancha ate o recurso
local function vasoTombado()
	local p = Instance.new("Folder"); p.Name = "RotaVasoTombado"; p.Parent = pasta
	local c = V3(-262, 76, -300)
	local PISO = 51.4
	-- sobe pelo lado leste e contorna para o norte (varanda), longe da boca do vaso
	local pts, n = espiral(p, c, 56, 0, -1, PISO, 100.5, 11, 0.55, nil)
	local fim = pts[n]
	-- prancha de graveto/folha sobre o dorso do vaso (topo y = 102)
	local a = V3(fim.X, 100.5, fim.Z)
	local b = V3(c.X, 102.5, c.Z)
	rampa(p, a, b, 10, FOLHA_VERDE[2], Mat.Grass, true)
	tesouro(V3(c.X, 102.5, c.Z), "Gota Dourada do Vaso Tombado", { seiva = 4, petala = 3 }, rgb(255, 150, 190))
end

-- 4) vaso gigante: espiral larga pelo lado do spawn, prancha por cima da borda ate a terra
local function vasoGigante()
	local p = Instance.new("Folder"); p.Name = "RotaVasoGigante"; p.Parent = pasta
	local V = MARCOS.VASO
	local c = V3(V.x, 0, V.z)
	local y0 = Util.chao(V.x, V.z)
	local a0 = math.atan2(-V.z, -V.x) -- lado voltado ao spawn
	local pts, n = espiral(p, c, 82, a0, 1, y0 - 1, y0 + 104.5, 12, 0.55, 60)
	local fim = pts[n]
	-- prancha por cima da borda (r 64) ate a terra (r 48)
	local dirIn = V3(c.X - fim.X, 0, c.Z - fim.Z).Unit
	rampa(p, V3(fim.X, y0 + 104.5, fim.Z), V3(fim.X, y0 + 107, fim.Z) + dirIn * 52, 12, FOLHA_VERDE[1], Mat.Grass, true)
	local pos = V3(c.X, y0 + 107, c.Z) - dirIn * 18
	tesouro(pos, "Gota Dourada do Vaso", { seiva = 3, folha = 4, fibra = 3 }, rgb(120, 230, 150))
end

-- 5) copa da mangueira: espiral de raiz/casca em volta do tronco, plataforma de galho na base da copa
local function copa()
	local p = Instance.new("Folder"); p.Name = "RotaMangueira"; p.Parent = pasta
	local T = MARCOS.ARVORE
	local c = V3(T.x, 0, T.z)
	local y0 = Util.chao(T.x, T.z)
	local a0 = math.atan2(-T.z, -T.x)
	local ALTO = y0 + 225
	local pts, n = espiral(p, c, 98, a0, 1, y0 - 1, ALTO, 14, 0.58, 66)
	-- plataforma de galho largo no fim da subida
	local fim = pts[n]
	local para = V3(c.X - fim.X, 0, c.Z - fim.Z).Unit
	local centro = V3(fim.X, ALTO, fim.Z) + para * 14
	Util.disco(p, centro - V3(0, 1.5, 0), 48, 3, MUSGO, Mat.Grass, "PlataformaGalho", true)
	Util.disco(p, centro - V3(0, 4.5, 0), 36, 3, CASCA, Mat.Wood, "PlataformaBase", true)
	Util.cilindro(p, centro - V3(0, 4, 0), V3(c.X, ALTO - 8, c.Z), 9, CASCA, Mat.Wood, "GalhoApoio", false)
	tesouro(centro + para * 4, "Gota Dourada da Copa", { seiva = 5, folha = 6, fibra = 4 }, rgb(255, 214, 80))
	-- manga madura (comida forte) ao lado do tesouro
	Consumo.manga(p, centro + V3(-para.Z, 0, para.X) * 11 + V3(0, 0, 0))
	pasta:SetAttribute("TopoCopa", centro) -- QG-026: saida da tirolesa
end

-- 6) varal: galho encostado ate o topo do poste, fio como ponte (atalho) ate o outro poste e o premio
local function varal()
	local p = Instance.new("Folder"); p.Name = "RotaVaral"; p.Parent = pasta
	local X1, X2, Z, ALTURA = 120, 300, -190, 135
	local y1, y2 = Util.chao(X1, Z), Util.chao(X2, Z)
	local topo1, topo2 = y1 + ALTURA, y2 + ALTURA
	local metal = rgb(150, 154, 160)
	for _, par in { { X1, y1, topo1 }, { X2, y2, topo2 } } do
		Util.cilindro(p, V3(par[1], par[2] - 2, Z), V3(par[1], par[3], Z), 9, metal, Mat.Metal, "PosteVaral", true)
		Util.disco(p, V3(par[1], par[3] + 1, Z), 26, 2, metal:Lerp(rgb(110, 114, 120), 0.5), Mat.Metal, "TopoPoste", true)
		Util.bola(p, V3(par[1], par[3] + 3, Z), 11, rgb(190, 60, 52), Mat.SmoothPlastic, "PonteiraPoste", false)
	end
	-- fio: parte visivel fina + passarela invisivel larga para andar em cima
	local fy1, fy2 = topo1 + 2, topo2 + 2
	Util.cilindro(p, V3(X1, fy1, Z), V3(X2, fy2, Z), 3, rgb(210, 210, 214), Mat.Metal, "FioVaral", false)
	local mid = V3((X1 + X2) / 2, (fy1 + fy2) / 2 - 0.4, Z)
	Util.parte(p, V3(7, 0.8, (X2 - X1) * 1.02), CFrame.lookAt(mid, V3(X2, fy2 - 0.4, Z)), metal, Mat.Metal, "PassarelaFio", { transparency = 1 })
	-- roupas penduradas (decoracao grande, sem colisao)
	local cores = { rgb(214, 64, 60), rgb(70, 130, 210), rgb(240, 200, 70), rgb(240, 240, 235) }
	for i = 1, 4 do
		local x = X1 + 28 + (i - 1) * 40
		Util.parte(p, V3(24, 44, 2.5), CF(x, fy1 - 22, Z), cores[i], Mat.Fabric, "Roupa", { collide = false })
		Util.parte(p, V3(4, 8, 5), CF(x - 8, fy1 - 2, Z), rgb(220, 170, 90), Mat.Wood, "Pregador", { collide = false })
	end
	-- galho encostado: do chao (leste) ate o topo do poste 2
	local ax = X2 + 240
	local ay = Util.chao(ax, Z)
	rampa(p, V3(ax, ay - 1, Z), V3(X2 + 14, topo2 + 2, Z), 12, rgb(118, 86, 54), Mat.Wood, false)
	-- degraus de apoio ao pe do galho (folhas) para nao exigir pulo
	tesouro(V3(X1, topo1 + 2, Z), "Gota Dourada do Varal", { seiva = 3, vidro = 2, fibra = 4 }, rgb(130, 190, 255))
	pasta:SetAttribute("TopoVaral", V3(X1, topo1 + 2, Z)) -- QG-026: saida da tirolesa
end

task.spawn(function()
	local quintal = workspace:WaitForChild("Quintal", 30)
	if quintal then quintal:WaitForChild("LataInterior", 60) end
	task.wait(1)
	local feitas = {}
	for nome, f in { chinelo = chinelo, varanda = varanda, vasoTombado = vasoTombado, vasoGigante = vasoGigante, copa = copa, varal = varal } do
		local ok, err = pcall(f)
		table.insert(feitas, nome .. (ok and "" or (" FALHOU: " .. tostring(err))))
	end
	print("[Quintal] verticalidade: " .. table.concat(feitas, ", ") .. " (" .. #pasta:GetDescendants() .. " instancias)")
end)
