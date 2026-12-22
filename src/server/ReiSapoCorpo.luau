-- QG-018 corpo proprio do Rei Sapo Cururu (chefe da Poca): sapo gordo e verde de barriga clara, olhos saltados dourados,
-- coroa de ouro com gema, verrugas escuras, gola (papo) que infla e lingua rosa que dispara. Cabeca em -Z.
-- Modulo do servidor: tudo soldado por Weld a uma Root ancorada; anima por C0 (mesmo estilo de LouvaCorpo).
-- API: ReiSapoCorpo.monta(pos) -> b { model, root, tronco, ... }; .pose(b, nome); .anima(b, de, para, t, vivo);
--      .brilho(b, on); .idle(b, t, movendo, furia); .lingua(b, comprimento|nil); .ALT
local V3, CF, rgb, rad = Vector3.new, CFrame.new, Color3.fromRGB, math.rad
local Mat = Enum.Material
local B, BLK, CIL = Enum.PartType.Ball, Enum.PartType.Block, Enum.PartType.Cylinder

local M = {}
M.ALT = 8.2 -- altura da Root acima do chao (pes encostam no chao)

local VERDE, ESCURO, CLARO = rgb(76, 140, 62), rgb(48, 98, 46), rgb(196, 206, 124)
local OURO, OLHO, PUPILA, GEMA = rgb(238, 188, 58), rgb(236, 190, 60), rgb(14, 14, 12), rgb(216, 50, 70)
local GOLA, LINGUA, INTERIOR = rgb(226, 170, 120), rgb(232, 112, 138), rgb(120, 30, 44)

-- poses: y/pitch do tronco, giro das patas (graus), tamanho da gola (escala) e abertura da boca (0..1)
local POSES = {
	repouso = { y = 0, pitch = 0, tras = 0, frente = 0, gola = 1, boca = 0 },
	agacha = { y = -3.2, pitch = 8, tras = -35, frente = 12, gola = 1, boca = 0 }, -- telegrafo do salto
	salto = { y = 1.5, pitch = -20, tras = 42, frente = -32, gola = 1, boca = 0 },
	lingua = { y = -1, pitch = 4, tras = -10, frente = 0, gola = 1.15, boca = 1 },
	inflado = { y = 1, pitch = -6, tras = 0, frente = 0, gola = 1.9, boca = 0 },
	coaxo = { y = 1.8, pitch = -10, tras = 0, frente = -6, gola = 2.1, boca = 0.45 },
}
M.POSES = POSES

local function peca(b: any, padre: BasePart, off: CFrame, size: Vector3, cor: Color3, forma: Enum.PartType?, nome: string?, mat: Enum.Material?): (Part, Weld)
	local p = Instance.new("Part")
	p.Size, p.Color, p.Material = size, cor, mat or Mat.SmoothPlastic
	p.Shape = forma or B
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CastShadow = false, false, false, false, true, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Name = nome or "Corpo"
	p:SetAttribute("Cor0", cor)
	p.CFrame = padre.CFrame * off
	p.Parent = b.model
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0 = padre, p, off
	w.Parent = p
	return p, w
end

-- peca invisivel animavel
local function ancora(b: any, padre: BasePart, off: CFrame, nome: string): (Part, Weld)
	local p, w = peca(b, padre, off, V3(0.6, 0.6, 0.6), VERDE, B, nome)
	p.Transparency = 1
	p:SetAttribute("Cor0", nil)
	return p, w
end

function M.monta(pos: Vector3): any
	local m = Instance.new("Model")
	m.Name = "Rei Sapo Cururu"
	m:SetAttribute("Especie", "rei_sapo") -- escaneamento (T) e carta no Caderno
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = V3(2, 2, 2)
	root.Shape = B
	root.Transparency = 1
	root.Anchored, root.CanCollide, root.CanQuery, root.CanTouch = true, false, false, false
	root.CFrame = CF(pos)
	root.Parent = m
	local b: any = { model = m, root = root, frente = {}, tras = {} }

	local tronco, wTronco = ancora(b, root, CF(0, 0, 0), "Tronco")
	b.tronco, b.wTronco = tronco, wTronco

	-- corpo gordo: dorso verde, barriga clara, verrugas escuras
	peca(b, tronco, CF(0, 0, 0), V3(24, 16, 24), VERDE)
	peca(b, tronco, CF(0, -3.4, -1), V3(19, 9.5, 19), CLARO)
	local rng = Random.new(18)
	for i = 1, 16 do
		local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(0, 8.5)
		local x, z = math.cos(a) * d, math.sin(a) * d * 1.05 + 1
		local q = 1 - (x / 11.4) ^ 2 - (z / 11.4) ^ 2
		if q > 0.1 then
			local s = rng:NextNumber(1.4, 2.6)
			peca(b, tronco, CF(x, 8 * math.sqrt(q) - 0.3, z), V3(s, s * 0.6, s), ESCURO, B, "Verruga")
		end
	end

	-- cabeca larga, boca, gola (papo), interior da boca e lingua
	peca(b, tronco, CF(0, 2.6, -10.4), V3(20, 10, 13), VERDE)
	peca(b, tronco, CF(0, -0.8, -16.3), V3(17, 0.7, 1), rgb(12, 16, 10), BLK, "LinhaBoca")
	local interior = peca(b, tronco, CF(0, -0.7, -15.6), V3(12, 2.6, 2), INTERIOR, BLK, "InteriorBoca")
	interior.Transparency = 1
	b.interior = interior
	local gola, wGola = peca(b, tronco, CF(0, -3.4, -13.2), V3(10, 7, 8), GOLA, B, "Gola")
	b.gola, b.wGola = gola, wGola
	local bocaAn = ancora(b, tronco, CF(0, -0.9, -15.4), "BocaAncora")
	local lingua, wLingua = peca(b, bocaAn, CF(0, 0, 0), V3(2.6, 1.4, 1), LINGUA, BLK, "Lingua")
	lingua.Transparency = 1
	lingua:SetAttribute("Cor0", nil)
	local ponta = peca(b, lingua, CF(0, 0, 0), V3(4.2, 3.2, 4.2), rgb(214, 80, 110), B, "PontaLingua")
	ponta.Transparency = 1
	ponta:SetAttribute("Cor0", nil)
	b.lingua, b.wLingua, b.pontaLingua, b.bocaAn = lingua, wLingua, ponta, bocaAn

	-- olhos saltados dourados
	for s = -1, 1, 2 do
		peca(b, tronco, CF(s * 6.6, 8.2, -9.4), V3(7.4, 7.4, 7.4), VERDE, B, "GloboOlho")
		peca(b, tronco, CF(s * 6.7, 8.8, -12.2), V3(5.4, 5.4, 3.2), OLHO, B, "Iris")
		peca(b, tronco, CF(s * 6.7, 8.9, -13.6), V3(2.2, 4.2, 1.2), PUPILA, B, "Pupila")
		peca(b, tronco, CF(s * 6.6, 10.4, -10), V3(7.6, 2.2, 6.4), ESCURO, B, "Palpebra")
		peca(b, tronco, CF(s * 3.0, 3.8, -16), V3(1.0, 0.8, 0.9), ESCURO, B, "Narina")
	end

	-- coroa de ouro: aro, seis pontas e gema vermelha na frente
	peca(b, tronco, CF(0, 8.6, -7.4) * CFrame.Angles(0, 0, rad(90)), V3(2.2, 11, 11), OURO, CIL, "Coroa", Mat.Metal)
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		local alto = (i % 2 == 0) and 4.6 or 3.2
		peca(b, tronco, CF(math.cos(a) * 4.8, 9.8 + alto / 2, -7.4 + math.sin(a) * 4.8), V3(1.5, alto, 1.5), OURO, BLK, "PontaCoroa", Mat.Metal)
		peca(b, tronco, CF(math.cos(a) * 4.8, 9.8 + alto + 0.3, -7.4 + math.sin(a) * 4.8), V3(1.3, 1.3, 1.3), GEMA, B, "PerolaCoroa")
	end
	peca(b, tronco, CF(0, 9, -12.6), V3(2.6, 2.6, 1.6), GEMA, B, "GemaCoroa", Mat.Neon)

	-- patas dianteiras: ombro animavel, braco gordo e mao espalmada com dedos
	for s = -1, 1, 2 do
		local an, w = ancora(b, tronco, CF(s * 9.2, -2.8, -6.6), "PataFrente")
		peca(b, an, CF(s * 0.6, -3, -1) * CFrame.Angles(rad(-12), 0, 0), V3(5, 9.5, 5), VERDE)
		peca(b, an, CF(s * 0.9, -7.5, -3), V3(7, 1.2, 8), ESCURO, BLK, "Mao")
		for d = -1, 1 do
			peca(b, an, CF(s * 0.9 + d * 2.2, -7.5, -7.4), V3(1.8, 1.0, 2.6), CLARO, B, "Dedo")
		end
		table.insert(b.frente, { weld = w, base = CF(s * 9.2, -2.8, -6.6), s = s })
	end

	-- patas traseiras: coxa enorme dobrada, canela e pe longo
	for s = -1, 1, 2 do
		local an, w = ancora(b, tronco, CF(s * 10.2, -1.6, 7), "PataTras")
		peca(b, an, CF(s * 2.2, -0.5, 1) * CFrame.Angles(0, rad(s * -8), 0), V3(9.5, 10.5, 17), VERDE)
		peca(b, an, CF(s * 3.8, -4.6, -8.2) * CFrame.Angles(rad(8), rad(s * 8), 0), V3(3.8, 3.8, 13), ESCURO)
		peca(b, an, CF(s * 4.4, -5.6, -14.2), V3(6, 1.2, 12), ESCURO, BLK, "Pe")
		for d = -1, 1 do
			peca(b, an, CF(s * 4.4 + d * 2, -5.6, -20.2), V3(1.8, 1.0, 2.8), CLARO, B, "Dedo")
		end
		table.insert(b.tras, { weld = w, base = CF(s * 10.2, -1.6, 7), s = s })
	end

	M.pose(b, "repouso")
	return b
end

local function aplica(b: any, y: number, pitch: number, tras: number, frente: number, gola: number, boca: number)
	b.wTronco.C0 = CF(0, y, 0) * CFrame.Angles(rad(pitch), 0, 0)
	for _, p in b.tras do p.weld.C0 = p.base * CFrame.Angles(rad(tras), 0, 0) end
	for _, p in b.frente do p.weld.C0 = p.base * CFrame.Angles(rad(frente), 0, 0) end
	b.gola.Size = V3(10 * gola, 7 * gola, 8 * gola)
	b.wGola.C0 = CF(0, -3.4 - (gola - 1) * 1.2 - boca * 1.4, -13.2 - (gola - 1) * 1.6)
	b.interior.Transparency = boca > 0.3 and 0.05 or 1
end

function M.pose(b: any, nome: string)
	local p = POSES[nome] or POSES.repouso
	b.poseAtual = { p.y, p.pitch, p.tras, p.frente, p.gola, p.boca }
	aplica(b, p.y, p.pitch, p.tras, p.frente, p.gola, p.boca)
end

-- interpola entre duas poses em 't' segundos (bloqueia; chamar na thread do ataque). 'vivo' devolve false para abortar.
function M.anima(b: any, de: string, para: string, t: number, vivo: (() -> boolean)?)
	local a, c = POSES[de] or POSES.repouso, POSES[para] or POSES.repouso
	local passos = math.max(1, math.floor(t / 0.04))
	for i = 1, passos do
		if vivo and not vivo() then return end
		local k = i / passos
		k = k * k * (3 - 2 * k)
		aplica(b, a.y + (c.y - a.y) * k, a.pitch + (c.pitch - a.pitch) * k, a.tras + (c.tras - a.tras) * k, a.frente + (c.frente - a.frente) * k,
			a.gola + (c.gola - a.gola) * k, a.boca + (c.boca - a.boca) * k)
		task.wait(0.04)
	end
	b.poseAtual = { c.y, c.pitch, c.tras, c.frente, c.gola, c.boca }
end

-- lingua: comprimento em studs (nil = recolhida)
function M.lingua(b: any, comprimento: number?)
	if not b.lingua.Parent then return end
	if not comprimento or comprimento < 0.5 then
		b.lingua.Transparency, b.pontaLingua.Transparency = 1, 1
		return
	end
	b.lingua.Transparency, b.pontaLingua.Transparency = 0, 0
	b.lingua.Size = V3(2.6, 1.4, comprimento)
	b.wLingua.C0 = CF(0, 0, -comprimento / 2)
	-- ponta acompanha: peca filha com C0 proprio
	local w = b.pontaLingua:FindFirstChildOfClass("Weld")
	if w then w.C0 = CF(0, 0, -comprimento / 2) end
end

-- telegrafo: corpo brilha em ambar
function M.brilho(b: any, ligado: boolean)
	for _, q in b.model:GetDescendants() do
		if q:IsA("BasePart") and q.Name ~= "Pupila" and q:GetAttribute("Cor0") ~= nil then
			if ligado then
				q.Material = Mat.Neon
				q.Color = rgb(255, 170, 60)
			else
				q.Material = (q.Name == "Coroa" or q.Name == "PontaCoroa") and Mat.Metal or Mat.SmoothPlastic
				local c0 = q:GetAttribute("Cor0")
				if typeof(c0) == "Color3" then q.Color = c0 end
			end
		end
	end
end

-- respiracao da gola e balanco leve; pernas passam a bater so quando pula (o servidor move a Root)
function M.idle(b: any, t: number, movendo: boolean, furia: boolean?)
	if not b.model.Parent then return end
	local p = POSES.repouso
	local resp = math.sin(t * (furia and 5 or 2.2))
	aplica(b, p.y + resp * 0.35, p.pitch + (movendo and -3 or 0), p.tras, p.frente, 1 + resp * 0.07 + (furia and 0.15 or 0), 0)
end

return M
