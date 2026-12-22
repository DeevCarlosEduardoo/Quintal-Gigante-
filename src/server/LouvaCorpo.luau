-- QG-017 corpo proprio do Louva-a-Deus (chefe da Horta), fiel a sprite: corpo verde, bracos de foice, cabeca triangular.
-- Modulo do servidor: monta o modelo (tudo soldado com Weld a uma Root ancorada, cabeca em -Z) e anima por C0.
-- API: LouvaCorpo.monta(pos) -> b { model, root, bracos = { [-1|1] = { weld, base } }, cab, abd, pernas, asas }
--      LouvaCorpo.pose(b, nome), .anima(b, de, para, t), .brilho(b, on), .camufla(b, on), .idle(b, t, movendo), .ALT
local V3, CF, rgb, rad = Vector3.new, CFrame.new, Color3.fromRGB, math.rad
local Mat = Enum.Material

local M = {}
M.ALT = 9 -- altura da Root acima do chao (pernas alcancam o chao)

local VERDE, ESCURO, CLARO, CREME = rgb(104, 190, 64), rgb(58, 128, 48), rgb(176, 214, 112), rgb(232, 226, 170)
local OLHO, PUPILA, MANDIBULA = rgb(214, 172, 56), rgb(24, 20, 12), rgb(46, 92, 38)

-- poses dos bracos: rx levanta (+), ry varre (espelhado por lado), rz abre
local POSES = {
	repouso = { rx = 35, ry = 0, rz = 0 }, -- bracos dobrados em frente ao peito
	alto = { rx = 85, ry = -30, rz = 0 }, -- foices erguidas e abertas (telegrafo)
	golpe = { rx = 8, ry = 50, rz = 0 }, -- varredura cruzando a frente
	estocada = { rx = -5, ry = 8, rz = 0 }, -- bracos esticados para frente
	ciclone = { rx = 20, ry = -80, rz = 0 }, -- abertos para os lados
}
M.POSES = POSES

local function peca(b: any, padre: BasePart, off: CFrame, size: Vector3, cor: Color3, forma: Enum.PartType?, nome: string?, mat: Enum.Material?): (Part, Weld)
	local p = Instance.new("Part")
	p.Size, p.Color, p.Material = size, cor, mat or Mat.SmoothPlastic
	p.Shape = forma or Enum.PartType.Ball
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

-- ancora invisivel animavel (Weld com C0 mutavel)
local function ancora(b: any, padre: BasePart, off: CFrame, nome: string): (Part, Weld)
	local p, w = peca(b, padre, off, V3(0.6, 0.6, 0.6), VERDE, Enum.PartType.Ball, nome)
	p.Transparency = 1
	p:SetAttribute("Cor0", nil)
	return p, w
end

-- cilindro entre dois pontos locais ao 'padre'
local function cil(b: any, padre: BasePart, a: Vector3, c: Vector3, d: number, cor: Color3, nome: string?, mat: Enum.Material?): Part
	local dir = c - a
	local up = math.abs(dir.Unit.Y) > 0.99 and V3(1, 0, 0) or V3(0, 1, 0)
	local off = CFrame.lookAt((a + c) / 2, c, up) * CFrame.Angles(0, rad(90), 0)
	return (peca(b, padre, off, V3(dir.Magnitude, d, d), cor, Enum.PartType.Cylinder, nome, mat))
end

local function monta(pos: Vector3): any
	local m = Instance.new("Model")
	m.Name = "Louva-a-Deus"
	m:SetAttribute("Especie", "louva") -- escaneamento (T) e carta no Caderno
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = V3(2, 2, 2)
	root.Shape = Enum.PartType.Ball
	root.Transparency = 1
	root.Anchored, root.CanCollide, root.CanQuery, root.CanTouch = true, false, false, false
	root.CFrame = CF(pos)
	root.Parent = m
	local b: any = { model = m, root = root, bracos = {}, pernas = {}, asas = {} }

	-- torax e pescoco (prototorax longo, tipico do louva)
	peca(b, root, CF(0, 0, 0), V3(7, 7, 8), VERDE)
	peca(b, root, CF(0, -1.8, 0), V3(5.2, 3, 6), CLARO) -- barriga
	cil(b, root, V3(0, 2.5, -2.5), V3(0, 11.5, -6.2), 3.4, VERDE, "Pescoco")
	cil(b, root, V3(0, 3, -3.6), V3(0, 11.4, -7.3), 1.6, CLARO, "PescocoFrente")
	peca(b, root, CF(0, 2.4, -2.4), V3(4.4, 4.4, 4.4), ESCURO) -- junta da base
	peca(b, root, CF(0, 11.6, -6.3), V3(4.4, 4.4, 4.4), ESCURO) -- junta do topo

	-- abdome: 3 segmentos que balancam; asas dobradas por cima
	local abd, wAbd = ancora(b, root, CF(0, 0, 3.4), "Abdome")
	b.abd, b.wAbd = abd, wAbd
	peca(b, abd, CF(0, -0.2, 4.2), V3(7.4, 6.4, 10), VERDE)
	peca(b, abd, CF(0, -0.6, 12.6), V3(6, 5.2, 9), VERDE)
	peca(b, abd, CF(0, -1.2, 19.6), V3(4.2, 4, 8), ESCURO)
	for i, z in { 1.6, 5.2, 8.8, 12.4, 16.2 } do
		local w = 7.5 - i * 0.7
		peca(b, abd, CF(0, -0.2 - i * 0.12, z + 1), V3(w, w - 0.8, 0.8), CREME, nil, "Anel")
	end
	for s = -1, 1, 2 do
		peca(b, abd, CF(s * 0.9, -1.3, 24), V3(0.6, 0.6, 3), ESCURO, Enum.PartType.Cylinder, "Cerco")
	end
	for s = -1, 1, 2 do
		local aw, ww = ancora(b, root, CF(s * 2.4, 3.2, 1) * CFrame.Angles(0, 0, rad(s * 6)), "AsaAncora")
		local asa = peca(b, aw, CF(s * 2.6, 0, 9), V3(5.2, 0.25, 19), rgb(190, 238, 150), Enum.PartType.Block, "Asa")
		asa.Transparency = 0.45
		asa:SetAttribute("Cor0", nil)
		table.insert(b.asas, { weld = ww, s = s })
	end

	-- cabeca TRIANGULAR (base larga em cima, ponta embaixo), olhos nos cantos, antenas
	local cab, wCab = ancora(b, root, CF(0, 13.8, -7.1), "Cabeca")
	b.cab, b.wCab = cab, wCab
	peca(b, cab, CF(0, 1.6, 0), V3(9.4, 3, 3.6), VERDE, Enum.PartType.Block)
	peca(b, cab, CF(0, -0.7, 0.1), V3(6.4, 2.6, 3.4), VERDE, Enum.PartType.Block)
	peca(b, cab, CF(0, -2.7, 0.2), V3(3.4, 2.4, 3.2), CLARO, Enum.PartType.Block)
	peca(b, cab, CF(0, -4.2, -0.1), V3(1.6, 1.4, 2.6), ESCURO, Enum.PartType.Block, "Focinho")
	for s = -1, 1, 2 do
		peca(b, cab, CF(s * 4.5, 2.0, -0.7), V3(3.2, 4, 3), OLHO) -- olho composto
		peca(b, cab, CF(s * 4.7, 2.1, -2.0), V3(1.1, 1.6, 0.8), PUPILA, nil, "Pupila")
		peca(b, cab, CF(s * 1.0, -4.3, -1.6), V3(0.9, 1.9, 1.1), MANDIBULA, Enum.PartType.Block, "Mandibula")
		cil(b, cab, V3(s * 1.4, 3.1, -0.4), V3(s * 3.4, 9.2, -2.4), 0.42, ESCURO, "Antena")
		peca(b, cab, CF(s * 3.4, 9.2, -2.4), V3(0.8, 0.8, 0.8), ESCURO)
	end
	for _, x in { -1.2, 0, 1.2 } do
		peca(b, cab, CF(x, 3.4, -1.7), V3(0.7, 0.7, 0.7), rgb(250, 232, 120), nil, "Ocelo")
	end

	-- bracos de foice: ombro no pescoco; femur grosso com espinhos, lamina creme serrilhada
	for s = -1, 1, 2 do
		local ombro = V3(s * 3.4, 10.4, -5.6)
		local base = CF(ombro)
		local an, w = ancora(b, root, base * CFrame.Angles(rad(POSES.repouso.rx), 0, 0), "BracoAncora")
		peca(b, an, CF(0, 0, 0), V3(3.6, 3.6, 3.6), ESCURO)
		local cotovelo = V3(s * 0.4, -2.2, -8)
		cil(b, an, V3(0, 0, 0), cotovelo, 2.5, VERDE, "Femur")
		for i = 1, 4 do
			local t = i / 5
			peca(b, an, CF(cotovelo * t + V3(0, -1.5, 0)) * CFrame.Angles(rad(-20), 0, 0), V3(0.35, 1.5, 0.7), ESCURO, Enum.PartType.Block, "Espinho")
		end
		peca(b, an, CF(cotovelo), V3(2.8, 2.8, 2.8), ESCURO)
		-- lamina: curva em 3 trechos, ponta fina
		local p1, p2, p3 = V3(s * 0.55, -3.6, -12.8), V3(s * 0.8, -5.8, -17), V3(s * 0.9, -9.2, -19.6)
		cil(b, an, cotovelo, p1, 1.7, CREME, "Lamina")
		cil(b, an, p1, p2, 1.25, CREME, "Lamina")
		cil(b, an, p2, p3, 0.7, CREME, "LaminaPonta")
		for i = 1, 5 do
			local t = i / 6
			local pt = cotovelo:Lerp(p2, t)
			peca(b, an, CF(pt + V3(-s * 0.9, 0.7, 0)) * CFrame.Angles(rad(-35), 0, 0), V3(0.3, 1.5, 0.6), MANDIBULA, Enum.PartType.Block, "Serra")
		end
		b.bracos[s] = { weld = w, base = base }
	end

	-- pernas (2 pares): coxa -> joelho alto -> pe no chao
	for _, z in { 0.2, 5.2 } do
		for s = -1, 1, 2 do
			local an, w = ancora(b, root, CF(s * 2.6, -1.8, z), "PernaAncora")
			local joelho = V3(s * 6.6, 1.2, -0.2)
			local pe = V3(s * 10, -(M.ALT - 1.8), -1.6)
			cil(b, an, V3(0, 0, 0), joelho, 1.5, VERDE, "Coxa")
			peca(b, an, CF(joelho), V3(1.9, 1.9, 1.9), ESCURO)
			cil(b, an, joelho, pe, 1.1, ESCURO, "Tibia")
			peca(b, an, CF(pe), V3(1.5, 0.7, 1.7), ESCURO, nil, "Pe")
			table.insert(b.pernas, { weld = w, base = CF(s * 2.6, -1.8, z), s = s, z = z })
		end
	end

	M.pose(b, "repouso")
	return b
end
M.monta = monta

local function aplica(b: any, rx: number, ry: number, rz: number)
	for s, br in b.bracos do
		br.weld.C0 = br.base * CFrame.Angles(rad(rx), rad(ry * s), rad(rz * s))
	end
end

function M.pose(b: any, nome: string)
	local p = POSES[nome] or POSES.repouso
	b.poseAtual = { p.rx, p.ry, p.rz }
	aplica(b, p.rx, p.ry, p.rz)
end

-- interpola dos bracos entre duas poses em 't' segundos (bloqueia; chame dentro da thread do ataque).
-- 'vivo' (opcional) devolve false para abortar cedo (chefe morreu / ataque cancelado).
function M.anima(b: any, de: string, para: string, t: number, vivo: (() -> boolean)?)
	local a, c = POSES[de] or POSES.repouso, POSES[para] or POSES.repouso
	local passos = math.max(1, math.floor(t / 0.04))
	for i = 1, passos do
		if vivo and not vivo() then return end
		local k = i / passos
		k = k * k * (3 - 2 * k) -- suaviza
		aplica(b, a.rx + (c.rx - a.rx) * k, a.ry + (c.ry - a.ry) * k, a.rz + (c.rz - a.rz) * k)
		task.wait(0.04)
	end
	b.poseAtual = { c.rx, c.ry, c.rz }
end

-- telegrafo: corpo brilha em ambar (leitura clara, sem texto)
function M.brilho(b: any, ligado: boolean)
	for _, q in b.model:GetDescendants() do
		if q:IsA("BasePart") and q.Name ~= "Pupila" and q:GetAttribute("Cor0") ~= nil then
			if ligado then
				q.Material = Mat.Neon
				q.Color = rgb(255, 170, 60)
			else
				q.Material = Mat.SmoothPlastic
				local c0 = q:GetAttribute("Cor0")
				if typeof(c0) == "Color3" then q.Color = c0 end
			end
		end
	end
end

-- camuflagem: some entre as folhas (emboscada)
function M.camufla(b: any, ligado: boolean)
	for _, q in b.model:GetDescendants() do
		if q:IsA("BasePart") and q ~= b.root and q.Name ~= "AsaAncora" and q.Name ~= "BracoAncora" and q.Name ~= "PernaAncora" and q.Name ~= "Abdome" and q.Name ~= "Cabeca" then
			if ligado then
				q:SetAttribute("TransparenciaNormal", q.Transparency)
				q.Transparency = 0.88
			else
				local t0 = q:GetAttribute("TransparenciaNormal")
				if typeof(t0) == "number" then q.Transparency = t0 end
			end
		end
	end
end

-- respiracao, balanco do abdome, asas e passadas (chamar a ~10x/s)
function M.idle(b: any, t: number, movendo: boolean, furia: boolean?)
	if not b.model.Parent then return end
	b.wAbd.C0 = CF(0, 0, 3.4) * CFrame.Angles(rad(math.sin(t * 2) * 3), rad(math.sin(t * 1.3) * 5), 0)
	b.wCab.C0 = CF(0, 13.8, -7.1) * CFrame.Angles(rad(math.sin(t * 1.7) * 4), rad(math.sin(t * 0.9) * 8), rad(math.sin(t * 1.1) * 3))
	for _, a in b.asas do
		a.weld.C0 = CF(a.s * 2.4, 3.2, 1) * CFrame.Angles(0, 0, rad(a.s * (6 + (furia and math.abs(math.sin(t * 22)) * 24 or 0))))
	end
	for i, p in b.pernas do
		local fase = movendo and math.sin(t * 8 + (i % 2) * math.pi + (p.s > 0 and 0 or math.pi / 2)) * 14 or 0
		p.weld.C0 = p.base * CFrame.Angles(rad(fase), 0, 0)
	end
end

return M
