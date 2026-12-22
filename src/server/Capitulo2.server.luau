-- QG-013 Capitulo 2: marcos-guia do quintal, mini-boss Telhadeira (lagartixa da varanda), tarefas diarias que pagam
-- Conhecimento e morte com mochila recuperavel (respawn na cama/abrigo). Servidor valida tudo; o cliente
-- (Cap2Cliente) so mostra: le atributos do jogador (Cap2*, Diaria*) e o remote Cap2Msg.
-- Estado salvo em data.cap2 (SaveService v4): marcos, chefe, passo, diaria, morte. Dano ao chefe chega por
-- ServerStorage.ChefeAPI (BindableFunction), chamada por Combat.server no golpe do jogador.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Debris = game:GetService("Debris")

local SaveService = require(script.Parent.SaveService)
local Squad = require(script.Parent.SquadService) -- QG-014: credito justo do esquadrao
local RAIO_ESQUADRAO = 90 -- studs: companheiro tem que estar por perto para dividir credito
local Util = require(ReplicatedStorage.Shared.Systems.Util)
local Desc = require(ReplicatedStorage.Shared.Data.Descobertas)
local Defesa = require(ReplicatedStorage.Shared.Systems.Defesa) -- QG-017: armadura por tier, escudo, bloqueio perfeito
local DadosTiers = require(ReplicatedStorage.Shared.Data.Tiers)
local Dados = require(ReplicatedStorage.Shared.Data.Capitulo2)
local Biomas = require(ReplicatedStorage.Shared.Data.Biomas)

local V3, CF, rgb, rad = Vector3.new, CFrame.new, Color3.fromRGB, math.rad
local Mat = Enum.Material
local C = Dados.CHEFE
local NINHO = Dados.NINHO

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local msgRemote = Instance.new("RemoteEvent")
msgRemote.Name = "Cap2Msg" -- servidor -> cliente: texto, ok, grande?
msgRemote.Parent = remotes
local dmgRemote = remotes:WaitForChild("DamageNumber", 30) -- criado por Combat.server

local pasta = Instance.new("Folder")
pasta.Name = "Capitulo2"
pasta.Parent = workspace
local pastaMochilas = Instance.new("Folder")
pastaMochilas.Name = "Mochilas"
pastaMochilas.Parent = pasta

local estado: { [Player]: any } = {} -- player -> data.cap2 (tabela viva do save)
local ultimoSeguro: { [Player]: Vector3 } = {}
local mochilaDe: { [Player]: Model } = {}
local suspende: { [Player]: boolean } = {} -- recuperar mochila nao conta como "coleta" nas diarias
local marcoPos: { [string]: Vector3 } = {}
local chefeViva: any = nil -- boss ativo (ver chamar)
local ninhoPos: Vector3 = V3(NINHO.x, NINHO.y_padrao, NINHO.z)
local ninhoPrompt: ProximityPrompt? = nil
local proxChamada = 0

-- ===== utilitarios =====
local function num(v: any): boolean
	return typeof(v) == "number" and v == v and math.abs(v) < 1e6
end

local function msg(player: Player, texto: string, ok: boolean?, grande: boolean?)
	msgRemote:FireClient(player, texto, ok ~= false, grande == true)
end

local function raizDe(player: Player): (BasePart?, Humanoid?)
	local c = player.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if r and h and h.Health > 0 then return r :: BasePart, h end
	return nil, nil
end

local function salvar(player: Player)
	local data = SaveService.cache[player]
	if data then task.spawn(pcall, SaveService.save, player, data) end
end

-- Conhecimento mora em data.discoveries.k (Descobertas.server espelha no atributo)
local function darK(player: Player, n: number): boolean
	local data = SaveService.cache[player]
	local d = data and data.discoveries
	if type(d) ~= "table" or not num(d.k) then return false end
	d.k += n
	player:SetAttribute("Conhecimento", d.k)
	return true
end

local function nomeItem(item: string): string
	local m = Desc.MATERIAIS[item]
	return (m and m.nome) or Desc.NOMES_EXTRA[item] or Dados.NOMES_ITEM[item] or item
end

local function dar(player: Player, item: string, n: number)
	Util.addInv(player, item, n)
	Util.avisar(player, nomeItem(item), n, Util.inv(player, item), item)
end

-- chao plano para colocar marcos: terreno seco, ou laje larga (calcada, piso). nil se prop/agua/rampa.
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local function atualizaFiltro()
	local lista: { Instance } = { pasta }
	local cr = workspace:FindFirstChild("Criaturas")
	if cr then table.insert(lista, cr) end
	for _, nome in { "Verticalidade", "RochasGrandes", "BasesJogadores", "Base" } do
		local f = workspace:FindFirstChild(nome)
		if f then table.insert(lista, f) end
	end
	local quintal = workspace:FindFirstChild("Quintal")
	if quintal then
		for _, nome in { "GramaGigante", "CapimTrilha" } do
			local f = quintal:FindFirstChild(nome, true)
			if f then table.insert(lista, f) end
		end
	end
	params.FilterDescendantsInstances = lista
end

local function chaoPlano(x: number, z: number, topo: number): number?
	local h = workspace:Raycast(V3(x, topo, z), V3(0, -(topo + 40), 0), params)
	if not h or h.Normal.Y < 0.9 then return nil end
	local i = h.Instance
	if i:IsA("Terrain") then
		if h.Material == Mat.Water or h.Position.Y < -5 then return nil end
		return h.Position.Y
	end
	if i:IsA("BasePart") and i.Anchored and math.min(i.Size.X, i.Size.Z) >= 16 then return h.Position.Y end
	return nil
end

local function terrenoPlano(x: number, z: number, topo: number): number?
	local y = chaoPlano(x, z, topo)
	if not y then return nil end
	for _, o in { V3(6, 0, 0), V3(-6, 0, 4), V3(0, 0, -6) } do
		local y2 = chaoPlano(x + o.X, z + o.Z, topo)
		if not y2 or math.abs(y2 - y) > 3 then return nil end
	end
	return y
end

-- ===== visuais =====
local function pedestal(pai: Instance, pos: Vector3, cor: Color3)
	Util.disco(pai, pos + V3(0, 0.6, 0), 9, 1.2, rgb(112, 104, 96), Mat.Slate, "Base", true)
	for i = 0, 4 do
		local a = i / 5 * math.pi * 2
		Util.bola(pai, pos + V3(math.cos(a) * 3.8, 1.2, math.sin(a) * 3.8), 2.2 + (i % 2) * 0.6, rgb(128, 120, 112), Mat.Rock, "Pedrinha", false)
	end
	return cor
end

local function montaMarco(id: string, def: any, pos: Vector3)
	local m = Instance.new("Model")
	m.Name = "Marco: " .. def.nome
	m:SetAttribute("Marco", id)
	m.Parent = pasta
	pedestal(m, pos, def.cor)
	-- poste de rolha e graveto, chama de cor propria no topo
	Util.cilindro(m, pos + V3(0, 1.2, 0), pos + V3(0, 11, 0), 2.6, rgb(168, 128, 82), Mat.Wood, "Poste", true)
	Util.disco(m, pos + V3(0, 6.5, 0), 5.6, 1, rgb(120, 86, 54), Mat.Wood, "Tampa", false)
	local chama = Util.bola(m, pos + V3(0, 12.4, 0), 4.2, def.cor, Mat.Neon, "Chama", false)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Shadows = def.cor, 30, 1.4, false
	luz.Parent = chama
	Util.faisca(chama, def.cor, 5, 1)
	local feixe = Util.cilindro(m, pos + V3(0, 14, 0), pos + V3(0, 110, 0), 1.6, def.cor, Mat.Neon, "Feixe", false)
	feixe.Transparency = 0.7
	local ancora = Util.parte(m, V3(2, 2, 2), CF(pos + V3(0, 4, 0)), Color3.new(1, 1, 1), nil, "Anchor", { transparency = 1, collide = false })
	m.PrimaryPart = ancora
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(220, 30)
	bb.StudsOffset = V3(0, 17, 0)
	bb.MaxDistance = 180
	bb.AlwaysOnTop = true
	bb.Parent = ancora
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Text = "Marco: " .. def.nome
	l.Font = Enum.Font.GothamBold
	l.TextSize = 16
	l.TextColor3 = def.cor
	l.TextStrokeTransparency = 0.3
	l.Parent = bb
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Registrar marco"
	prompt.ObjectText = def.nome
	prompt.HoldDuration = 0.6
	prompt.MaxActivationDistance = Dados.RAIO_REGISTRO
	prompt.RequiresLineOfSight = false
	prompt.Parent = ancora
	-- registra 1x por jogador (c.marcos[id]); companheiros de esquadrao por perto recebem o mesmo credito, sem duplicar
	local function registra(player: Player, dividido: boolean): boolean
		local c = estado[player]
		if not c or c.marcos[id] then return false end
		c.marcos[id] = true
		player:SetAttribute("Cap2_Marco_" .. id, true)
		darK(player, def.k)
		local restantes = 0
		for _, outro in Dados.ORDEM_MARCOS do
			if not c.marcos[outro] then restantes += 1 end
		end
		local fim = restantes == 0 and " Todos os marcos! Suba a varanda e chame a Telhadeira." or (" Faltam " .. restantes .. " marco(s).")
		msg(player, def.nome .. " registrado" .. (dividido and " pelo esquadrao" or "") .. " (+" .. def.k .. " Conhecimento). " .. def.pista .. fim, true, true)
		salvar(player)
		return true
	end
	prompt.Triggered:Connect(function(player)
		if not estado[player] then return end
		if Util.distancia(player, pos) > Dados.RAIO_REGISTRO + 10 then return end
		if not registra(player, false) then
			msg(player, "Voce ja registrou o " .. def.nome .. ".", false)
			return
		end
		for _, m in Squad.membros(player) do
			if m ~= player and Util.distancia(m, pos) <= RAIO_ESQUADRAO then registra(m, true) end
		end
	end)
end

local function montaNinho(y: number)
	local m = Instance.new("Model")
	m.Name = "Ninho da Telhadeira"
	m.Parent = pasta
	local p = V3(NINHO.x, y, NINHO.z)
	Util.disco(m, p + V3(0, 0.4, 0), 28, 0.8, rgb(96, 78, 64), Mat.Slate, "Chao", false)
	-- telhas lascadas empilhadas e inclinadas (ninho de telhas soltas)
	local rng = Random.new(1313)
	for i = 1, 14 do
		local a = rng:NextNumber(0, math.pi * 2)
		local d = rng:NextNumber(2, 10)
		local cor = (i % 3 == 0) and rgb(176, 78, 54) or rgb(150, 66, 48)
		Util.parte(m, V3(7.5, 0.9, 5), CF(p + V3(math.cos(a) * d, 0.9 + (i % 4) * 0.6, math.sin(a) * d)) * CFrame.Angles(rad(rng:NextNumber(-14, 14)), rng:NextNumber(0, 6.28), rad(rng:NextNumber(-14, 14))), cor, Mat.Slate, "Telha", { collide = i % 2 == 0 })
	end
	local ancora = Util.parte(m, V3(2, 2, 2), CF(p + V3(0, 5, 0)), Color3.new(1, 1, 1), nil, "Anchor", { transparency = 1, collide = false })
	m.PrimaryPart = ancora
	local luz = Util.bola(m, p + V3(0, 3.4, 0), 1.6, rgb(255, 170, 90), Mat.Neon, "Brasa", false)
	Util.faisca(luz, rgb(255, 190, 120), 4, 0.9)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(230, 30)
	bb.StudsOffset = V3(0, 6, 0)
	bb.MaxDistance = 160
	bb.AlwaysOnTop = true
	bb.Parent = ancora
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Text = "Ninho da Telhadeira"
	l.Font = Enum.Font.GothamBold
	l.TextSize = 16
	l.TextColor3 = rgb(255, 190, 140)
	l.TextStrokeTransparency = 0.3
	l.Parent = bb
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Chamar a Telhadeira"
	prompt.ObjectText = "Ninho (exige os 4 marcos)"
	prompt.HoldDuration = 1.2
	prompt.MaxActivationDistance = 16
	prompt.RequiresLineOfSight = false
	prompt.Parent = ancora
	ninhoPrompt = prompt
	return prompt
end

-- ===== mini-boss: Telhadeira =====
local function p2(pai: Instance, root: BasePart, size: Vector3, off: CFrame, cor: Color3, forma: Enum.PartType?, nome: string?): Part
	local p = Instance.new("Part")
	p.Size, p.Color, p.Material = size, cor, Mat.SmoothPlastic
	p.Shape = forma or Enum.PartType.Ball
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Name = nome or "Corpo"
	p.CFrame = root.CFrame * off
	p:SetAttribute("Cor0", cor)
	p.Parent = pai
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = root, p
	w.Parent = p
	return p
end

local TAN, TAN_ESC, CREME = rgb(198, 170, 118), rgb(142, 112, 74), rgb(232, 214, 172)

local function montaRabo(b: any)
	local pai = b.model
	b.rabo = {}
	local tam, z, y = V3(4.4, 3.2, 5.5), 10.2, -0.1
	for i = 1, 5 do
		local seg = p2(pai, b.root, tam, CF((i % 2 == 0 and 0.8 or -0.8), y, z + tam.Z / 2 - 1.2), i % 2 == 0 and TAN_ESC or TAN, nil, "Rabo")
		table.insert(b.rabo, seg)
		z += tam.Z - 1.3
		y -= 0.15
		tam = tam * 0.78
	end
end

local function montaCorpo(pos: Vector3): any
	local m = Instance.new("Model")
	m.Name = C.nome
	m:SetAttribute("Especie", C.chave) -- escaneamento (T) e carta no Caderno
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = V3(2, 2, 2)
	root.Shape = Enum.PartType.Ball
	root.Transparency = 1
	root.Anchored, root.CanCollide, root.CanQuery, root.CanTouch = true, false, false, false
	root.CFrame = CF(pos)
	root.Parent = m
	local b: any = { model = m, root = root }
	-- corpo (cabeca para -Z, como as outras criaturas)
	p2(m, root, V3(7, 4.6, 15), CF(0, 0.3, 2), TAN)
	p2(m, root, V3(5.6, 3, 12), CF(0, -0.7, 2), CREME)
	for i = 0, 2 do
		p2(m, root, V3(5.6, 1.2, 1.8), CF(0, 2.35, -1.5 + i * 3.6), TAN_ESC)
	end
	p2(m, root, V3(6.2, 4.2, 7), CF(0, 0.6, -8), TAN)
	p2(m, root, V3(4, 2.8, 4.5), CF(0, 0.1, -11.4), TAN)
	for s = -1, 1, 2 do
		p2(m, root, V3(2.4, 2.8, 2.4), CF(s * 2.5, 2.5, -8.6), rgb(244, 196, 70)) -- olho
		p2(m, root, V3(0.5, 2.3, 0.6), CF(s * 2.5, 2.55, -9.7), rgb(20, 16, 12), nil, "Pupila")
		p2(m, root, V3(2.4, 3.2, 4.8), CF(s * 3.7, -0.9, -4), TAN)
		p2(m, root, V3(2.4, 3.2, 4.8), CF(s * 3.7, -0.9, 6.5), TAN)
		for _, lz in { -5, 6 } do
			p2(m, root, V3(4, 0.9, 3.4), CF(s * 5, -2.7, lz - 0.6), TAN_ESC)
			for t = -1, 1 do
				p2(m, root, V3(1, 0.9, 1), CF(s * 5 + t * 1.2, -2.8, lz - 2.7), rgb(224, 150, 130)) -- ponta do dedo (ventosa)
			end
		end
	end
	montaRabo(b)
	return b
end

-- cor de telegrafo: o corpo brilha antes de cada golpe (leitura clara, sem texto)
local function brilho(b: any, ligado: boolean)
	for _, q in b.model:GetDescendants() do
		if q:IsA("BasePart") and q.Name ~= "Pupila" and q:GetAttribute("Cor0") ~= nil then
			if ligado then
				q.Material = Mat.Neon
				q.Color = rgb(255, 150, 70)
			else
				q.Material = Mat.SmoothPlastic
				local c0 = q:GetAttribute("Cor0")
				if typeof(c0) == "Color3" then q.Color = c0 end
			end
		end
	end
end

local function marcador(b: any, cf: CFrame, size: Vector3, forma: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Size, p.CFrame = size, cf
	p.Color, p.Material, p.Transparency = rgb(255, 70, 50), Mat.Neon, 0.62
	p.Shape = forma or Enum.PartType.Block
	p.Parent = b.model
	Debris:AddItem(p, 4)
	return p
end

local function faseDe(frac: number): number
	local f = 1
	for i, def in C.fases do
		if i > 1 and frac <= def.ate then f = i end
	end
	return f
end

local function vivos(): { { p: Player, r: BasePart, h: Humanoid } }
	local out = {}
	for _, pl in Players:GetPlayers() do
		local r, h = raizDe(pl)
		if r and h and (r.Position - ninhoPos).Magnitude <= C.raio_desistir and math.abs(r.Position.Y - ninhoPos.Y) < 40 then
			table.insert(out, { p = pl, r = r, h = h })
		end
	end
	return out
end

local function avisaPerto(b: any, texto: string, ok: boolean?, grande: boolean?)
	for _, j in vivos() do msg(j.p, texto, ok, grande) end
end

local function posChefe(b: any, pos: Vector3, olhar: Vector3, desceY: number?, pitch: number?)
	local y = b.piso + 3.2 - (desceY or 0)
	local p = V3(pos.X, y, pos.Z)
	local flat = V3(olhar.X, 0, olhar.Z)
	if flat.Magnitude < 0.01 then flat = V3(0, 0, -1) end
	b.root.CFrame = CFrame.lookAt(p, p + flat.Unit) * CFrame.Angles(pitch or 0, 0, 0)
	b.pos = V3(pos.X, 0, pos.Z)
	b.olhar = flat.Unit
end

-- o golpe da Telhadeira respeita aparar (E), esquiva (Q) e armadura, como as formigas
local function acerta(b: any, alvo: any, dano: number, aparavel: boolean, rotulo: string)
	local r, h = raizDe(alvo)
	if not r or not h then return end
	local agora = os.clock()
	local estado = Defesa.avalia(alvo, agora, aparavel) -- QG-017
	if estado == "parry" or estado == "perfeito" then
		b.token += 1
		b.atordoadoAte = agora + C.parry_atordoa + Defesa.stunExtra(alvo) + (estado == "perfeito" and DadosTiers.ESCUDO.stun_chefe_extra or 0)
		if estado == "perfeito" then
			Defesa.perfeito(alvo)
		else
			alvo:SetAttribute("Prog_bloqueio", (alvo:GetAttribute("Prog_bloqueio") or 0) + 1)
		end
		dmgRemote:FireClient(alvo, 0, estado == "perfeito" and "BLOQUEIO PERFEITO!" or "PARRY! ATORDOADA", b.root.Position)
		return
	end
	if agora < (alvo:GetAttribute("DodgeUntil") or 0) then
		dmgRemote:FireClient(alvo, 0, "ESQUIVOU", r.Position)
		return
	end
	local d = math.ceil(dano * (1 + 0.1 * (b.fase - 1)))
	d = math.ceil(d * Defesa.multArmadura(alvo))
	if estado == "bloqueio" or estado == "perfeito" then d = math.ceil(d * Defesa.bloqueio(alvo)) end
	if alvo:GetAttribute("Adapt_casco") then d = math.ceil(d * Desc.EFEITOS.casco_reducao) end
	h:TakeDamage(d)
	dmgRemote:FireClient(alvo, d, rotulo, r.Position)
end

-- espera com aborto: false se o chefe morreu, foi removido ou o ataque foi cancelado (parry, fase nova)
local function espera(b: any, t: number, token: number): boolean
	task.wait(t)
	return b.ativo and b.hp > 0 and b.token == token
end

local function telegrafo(b: any, base: number): number
	return base * (1 - 0.12 * (b.fase - 1))
end

local function ataqueMordida(b: any, alvo: any, token: number)
	local A = C.mordida
	local frente = b.olhar
	local m = marcador(b, CFrame.lookAt(V3(b.pos.X, b.piso + 0.4, b.pos.Z) + frente * (A.alcance / 2), V3(b.pos.X, b.piso + 0.4, b.pos.Z) + frente * A.alcance), V3(A.alcance * 0.9, 0.2, A.alcance))
	brilho(b, true)
	posChefe(b, b.pos, frente, 0, rad(-14)) -- recua a cabeca antes de morder
	local ok = espera(b, telegrafo(b, A.telegrafo), token)
	brilho(b, false)
	m:Destroy()
	if not ok then return end
	posChefe(b, b.pos + frente * 3, frente, 0, rad(8))
	for _, j in vivos() do
		local v = V3(j.r.Position.X - b.pos.X, 0, j.r.Position.Z - b.pos.Z)
		if v.Magnitude <= A.alcance + 2 and (v.Magnitude < 3 or v.Unit:Dot(frente) > 0.2) then acerta(b, j.p, A.dano, true, "MORDIDA") end
	end
	task.wait(0.25)
	if b.token == token then posChefe(b, b.pos, frente) end
end

local function ataqueBote(b: any, alvo: any, token: number)
	local A = C.bote
	local de = b.pos
	local dir = V3(alvo.r.Position.X - de.X, 0, alvo.r.Position.Z - de.Z)
	if dir.Magnitude < 1 then dir = b.olhar end
	dir = dir.Unit
	local dist = math.min(A.distancia, math.max(14, (alvo.r.Position - V3(de.X, alvo.r.Position.Y, de.Z)).Magnitude + 6))
	local centro = V3(de.X, b.piso + 0.4, de.Z) + dir * (dist / 2)
	local m = marcador(b, CFrame.lookAt(centro, centro + dir), V3(A.largura, 0.2, dist))
	brilho(b, true)
	posChefe(b, de, dir, 1.4) -- agacha para saltar
	local ok = espera(b, telegrafo(b, A.telegrafo), token)
	brilho(b, false)
	if not ok then
		m:Destroy()
		return
	end
	-- salto rapido ao longo da linha (limitado pelo ninho)
	local fim = de + dir * dist
	local do_ninho = V3(fim.X - ninhoPos.X, 0, fim.Z - ninhoPos.Z)
	if do_ninho.Magnitude > NINHO.raio then fim = V3(ninhoPos.X, 0, ninhoPos.Z) + do_ninho.Unit * NINHO.raio end
	for i = 1, 7 do
		posChefe(b, de:Lerp(fim, i / 7), dir, 0, rad(-6))
		task.wait(0.05)
		if b.token ~= token then
			m:Destroy()
			return
		end
	end
	m:Destroy()
	for _, j in vivos() do
		local rel = V3(j.r.Position.X - de.X, 0, j.r.Position.Z - de.Z)
		local ao_longo = rel:Dot(dir)
		local lado = (rel - dir * ao_longo).Magnitude
		if ao_longo >= -4 and ao_longo <= dist + 6 and lado <= A.largura / 2 + 3 then acerta(b, j.p, A.dano, true, "BOTE") end
	end
	task.wait(0.35)
	if b.token == token then posChefe(b, b.pos, dir) end
end

local function ataqueChicote(b: any, alvo: any, token: number)
	local A = C.chicote
	local centro = V3(b.pos.X, b.piso + 0.4, b.pos.Z)
	local m = marcador(b, CF(centro) * CFrame.Angles(0, 0, rad(90)), V3(0.2, A.raio * 2, A.raio * 2), Enum.PartType.Cylinder)
	brilho(b, true)
	posChefe(b, b.pos, b.olhar, 0.6)
	for _, j in vivos() do dmgRemote:FireClient(j.p, 0, "PULE!", b.root.Position + V3(0, 6, 0)) end
	local ok = espera(b, telegrafo(b, A.telegrafo), token)
	brilho(b, false)
	m:Destroy()
	if not ok then return end
	for i = 1, 4 do -- giro do corpo
		posChefe(b, b.pos, CFrame.Angles(0, rad(90) * i, 0):VectorToWorldSpace(b.olhar), 0)
		task.wait(0.04)
	end
	for _, j in vivos() do
		local v = V3(j.r.Position.X - b.pos.X, 0, j.r.Position.Z - b.pos.Z)
		if v.Magnitude <= A.raio and j.r.Position.Y - b.piso < 9.4 then -- quem pula por cima escapa
			acerta(b, j.p, A.dano, false, "CHICOTE")
		end
	end
	task.wait(0.2)
end

local function ataqueTelhas(b: any, alvo: any, token: number)
	local A = C.telhas
	local pontos: { Vector3 } = {}
	local js = vivos()
	for _, j in js do table.insert(pontos, V3(j.r.Position.X, b.piso + 0.4, j.r.Position.Z)) end
	local rng = Random.new(os.clock() * 1000)
	while #pontos < A.quantidade do
		local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(4, NINHO.raio - 8)
		table.insert(pontos, V3(ninhoPos.X + math.cos(a) * d, b.piso + 0.4, ninhoPos.Z + math.sin(a) * d))
	end
	local discos = {}
	for _, p in pontos do
		table.insert(discos, marcador(b, CF(p) * CFrame.Angles(0, 0, rad(90)), V3(0.2, A.raio * 2, A.raio * 2), Enum.PartType.Cylinder))
	end
	brilho(b, true)
	posChefe(b, b.pos, b.olhar, 0, rad(-18))
	local ok = espera(b, telegrafo(b, A.telegrafo), token)
	brilho(b, false)
	for _, d in discos do d:Destroy() end
	if not ok then return end
	for _, p in pontos do
		local t = Instance.new("Part")
		t.Anchored, t.CanCollide, t.CanQuery, t.CanTouch = true, false, false, false
		t.Size = V3(6, 0.8, 4)
		t.CFrame = CF(p + V3(0, 0.6, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
		t.Color, t.Material = rgb(176, 78, 54), Mat.Slate
		t.Parent = b.model
		Debris:AddItem(t, 1.2)
	end
	for _, j in vivos() do
		for _, p in pontos do
			local v = V3(j.r.Position.X - p.X, 0, j.r.Position.Z - p.Z)
			if v.Magnitude <= A.raio and j.r.Position.Y - b.piso < 8 then
				acerta(b, j.p, A.dano, false, "TELHA")
				break -- uma telha por vez
			end
		end
	end
	posChefe(b, b.pos, b.olhar)
	task.wait(0.3)
end

-- rabo solto: atordoa (vulneravel, dano x2) e cresce de novo
local function soltaRabo(b: any)
	for _, seg in b.rabo do
		if seg.Parent then
			local w = seg:FindFirstChildOfClass("WeldConstraint")
			if w then w:Destroy() end
			seg.Anchored, seg.Massless, seg.CanCollide = false, false, false
			seg.AssemblyLinearVelocity = V3(math.random(-12, 12), 24, math.random(8, 20))
			Debris:AddItem(seg, 5)
		end
	end
	b.rabo = {}
	task.delay(7, function()
		if b.ativo and b.hp > 0 and b.model.Parent then montaRabo(b) end
	end)
end

local function entraFase(b: any, nova: number)
	b.fase = nova
	b.token += 1 -- cancela ataque em curso
	b.atordoadoAte = os.clock() + C.atordoa_rabo
	brilho(b, false)
	soltaRabo(b)
	posChefe(b, b.pos, b.olhar, 1.2)
	avisaPerto(b, "A Telhadeira soltou o rabo! Aproveite: ela esta atordoada!", true, true)
	for _, j in vivos() do dmgRemote:FireClient(j.p, 0, "RABO SOLTO!", b.root.Position + V3(0, 6, 0)) end
end

local function premiar(b: any)
	local total = b.max
	-- candidatos: quem bateu + quem estava no ninho. Elegivel: dano proprio >= 8% OU esquadrao somou >= 8% e ele estava presente.
	-- Cada jogador entra uma unica vez (tabela), entao a recompensa nunca duplica.
	local cand: { [Player]: number } = {}
	for pl, dano in b.dano do cand[pl] = dano end
	for _, j in vivos() do
		if cand[j.p] == nil then cand[j.p] = 0 end
	end
	for pl, dano in cand do
		local somaEsq = 0
		for _, m in Squad.membros(pl) do somaEsq += b.dano[m] or 0 end
		local presente = Util.distancia(pl, ninhoPos) <= C.raio_desistir
		local elegivel = dano >= total * C.min_contribuicao or (presente and somaEsq >= total * C.min_contribuicao)
		if pl.Parent and elegivel and estado[pl] then
			local c = estado[pl]
			local primeira = c.chefe == 0
			for item, n in C.premio.itens do dar(pl, item, n) end
			if primeira then
				local P = C.premio_primeira
				darK(pl, P.k)
				pl:SetAttribute("XP", (pl:GetAttribute("XP") or 0) + P.xp)
				for item, n in P.itens do dar(pl, item, n) end
			end
			c.chefe += 1
			pl:SetAttribute("Cap2_ChefeDerrotado", true)
			msg(pl, primeira and ("Telhadeira derrotada! +" .. C.premio_primeira.k .. " Conhecimento e a Escama de Telha. O Capitulo 2 esta quase completo.")
				or "Telhadeira derrotada de novo! Materiais recolhidos.", true, true)
			salvar(pl)
		elseif pl.Parent then
			msg(pl, "Telhadeira derrotada, mas voce causou pouco dano para a recompensa.", false)
		end
	end
end

local function removeChefe(b: any, cooldown: number)
	b.ativo = false
	b.token += 1
	if b.model then b.model:Destroy() end
	if chefeViva == b then chefeViva = nil end
	for _, pl in Players:GetPlayers() do
		pl:SetAttribute("Cap2BossHp", nil)
		pl:SetAttribute("Cap2BossMax", nil)
		pl:SetAttribute("Cap2BossFase", nil)
	end
	proxChamada = os.clock() + cooldown
	task.delay(cooldown + 0.1, function()
		if ninhoPrompt and not chefeViva then ninhoPrompt.Enabled = true end
	end)
end

local function chefeMorreu(b: any)
	b.hp = 0
	b.token += 1
	brilho(b, false)
	posChefe(b, b.pos, b.olhar, 2.4)
	avisaPerto(b, "A Telhadeira fugiu pelas telhas! Voce venceu.", true, true)
	premiar(b)
	task.delay(3, function() removeChefe(b, C.recarga_ninho) end)
end

-- dano do jogador ao chefe (Combat.server chama apenas se ela estiver mais perto que a formiga mais proxima)
local function danoChefe(player: Player, tipo: any, dmg: any): boolean
	local b = chefeViva
	local etiqueta = ""
	if table.find(C.fraqueza, tipo) then
		dmg *= player:GetAttribute("Adapt_faro") and Desc.EFEITOS.faro_mult_fraqueza or Desc.MULT_FRAQUEZA
		etiqueta = "FRAQUEZA!"
		player:SetAttribute("Prog_fraqueza", (player:GetAttribute("Prog_fraqueza") or 0) + 1)
	elseif table.find(C.resiste, tipo) then
		dmg *= Desc.MULT_RESISTE
		etiqueta = "RESISTE"
	end
	if player:GetAttribute("Adapt_garra") then dmg *= Desc.EFEITOS.garra_dano end
	local crit = b.atordoadoAte > os.clock()
	if crit then dmg *= 2 end
	dmg = math.max(1, math.floor(dmg + 0.5))
	b.hp = math.max(0, b.hp - dmg)
	b.dano[player] = (b.dano[player] or 0) + dmg
	dmgRemote:FireClient(player, dmg, crit and "CRITICO" or etiqueta, b.root.Position + V3(0, 5, 0))
	if b.hp <= 0 then
		chefeMorreu(b)
	else
		local nova = faseDe(b.hp / b.max)
		if nova > b.fase then entraFase(b, nova) end
	end
	return true
end

local function golpeChefe(player: Player, tipo: any, dmg: any, limite: any): boolean
	local b = chefeViva
	if not b or not b.ativo or b.hp <= 0 or typeof(tipo) ~= "string" or not num(dmg) then return false end
	local r = raizDe(player)
	if not r then return false end
	local d = (r.Position - b.root.Position).Magnitude
	if d > 22 or (num(limite) and d >= limite) then return false end
	return danoChefe(player, tipo, dmg)
end

-- QG-017: flecha (segmento a->b) acerta o corpo se passar a <= 11 studs do centro; sem limite de alcance do jogador
local function flechaChefe(player: Player, a: any, b2: any, dmg: any): boolean
	local b = chefeViva
	if not b or not b.ativo or b.hp <= 0 or typeof(a) ~= "Vector3" or typeof(b2) ~= "Vector3" or not num(dmg) then return false end
	local seg = b2 - a
	local t = math.clamp((b.root.Position - a):Dot(seg) / math.max(seg:Dot(seg), 1e-6), 0, 1)
	if (a + seg * t - b.root.Position).Magnitude > 11 then return false end
	return danoChefe(player, DadosTiers.ARCO.tipo, dmg)
end

local function alvoMaisPerto(b: any)
	local melhor, md = nil, NINHO.raio + 30
	for _, j in vivos() do
		local d = (j.r.Position - b.root.Position).Magnitude
		if d < md then melhor, md = j, d end
	end
	return melhor, md
end

local function escolheAtaque(b: any, d: number, agora: number): string?
	local lista = {}
	if d <= C.mordida.alcance - 2 and agora >= b.cd.mordida then table.insert(lista, "mordida") end
	if d >= 12 and d <= 42 and agora >= b.cd.bote then table.insert(lista, "bote") end
	if b.fase >= 2 and d <= 26 and agora >= b.cd.chicote then table.insert(lista, "chicote") end
	if b.fase >= 3 and agora >= b.cd.telhas then table.insert(lista, "telhas") end
	if #lista == 0 then return nil end
	if table.find(lista, "telhas") and math.random() < 0.5 then return "telhas" end
	return lista[math.random(1, #lista)]
end

local ATAQUES = { mordida = ataqueMordida, bote = ataqueBote, chicote = ataqueChicote, telhas = ataqueTelhas }

local function atualizaHud(b: any)
	local frac = math.floor(b.hp / b.max * 1000 + 0.5) / 1000
	for _, pl in Players:GetPlayers() do
		local r = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
		local perto = r and (r.Position - ninhoPos).Magnitude <= C.raio_desistir + 20
		pl:SetAttribute("Cap2BossHp", perto and frac or nil)
		pl:SetAttribute("Cap2BossMax", perto and b.max or nil)
		pl:SetAttribute("Cap2BossFase", perto and b.fase or nil)
	end
end

local function laco(b: any)
	local semAlvo = 0
	local ultimo = os.clock()
	while b.ativo and b.hp > 0 do
		task.wait(0.1)
		local agora = os.clock()
		local dt = math.min(0.3, agora - ultimo)
		ultimo = agora
		atualizaHud(b)
		local alvo, d = alvoMaisPerto(b)
		if not alvo then
			semAlvo += dt
			if semAlvo > 10 then
				avisaPerto(b, "A Telhadeira voltou para o ninho.", false)
				removeChefe(b, 5)
				return
			end
		else
			semAlvo = 0
		end
		if alvo and not b.ocupado and agora >= b.atordoadoAte and agora >= b.ataqueAte then
			local escolha = escolheAtaque(b, d, agora)
			if escolha then
				local A = C[escolha]
				b.cd[escolha] = agora + A.recarga
				b.ocupado = true
				b.token += 1
				local token = b.token
				task.spawn(function()
					local ok, err = pcall(ATAQUES[escolha], b, alvo, token)
					if not ok then warn("[Quintal] Telhadeira " .. escolha .. ": " .. tostring(err)) end
					brilho(b, false)
					b.ocupado = false
					b.ataqueAte = os.clock() + 0.9 / C.fases[b.fase].vel
				end)
			end
		end
		if alvo and not b.ocupado and agora >= b.atordoadoAte then
			-- aproxima ate a distancia de mordida (anda; nao flutua)
			local vel = 15 * C.fases[b.fase].vel * dt
			local v = V3(alvo.r.Position.X - b.pos.X, 0, alvo.r.Position.Z - b.pos.Z)
			if v.Magnitude > 9 then
				local novo = b.pos + v.Unit * math.min(vel, v.Magnitude - 9)
				local do_ninho = V3(novo.X - ninhoPos.X, 0, novo.Z - ninhoPos.Z)
				if do_ninho.Magnitude > NINHO.raio then novo = V3(ninhoPos.X, 0, ninhoPos.Z) + do_ninho.Unit * NINHO.raio end
				posChefe(b, novo, v)
			else
				posChefe(b, b.pos, v)
			end
		end
	end
end

local function chamar(player: Player)
	local c = estado[player]
	if not c or chefeViva then return end
	if os.clock() < proxChamada then
		msg(player, "A Telhadeira ainda esta se recuperando. Volte em instantes.", false)
		return
	end
	if Util.distancia(player, ninhoPos) > 30 then return end
	for _, id in Dados.ORDEM_MARCOS do
		if not c.marcos[id] then
			msg(player, "As telhas estao vazias... Registre os 4 marcos do quintal para saber como chama-la (falta o " .. Dados.MARCOS[id].nome .. ").", false)
			return
		end
	end
	local r, h = raizDe(player)
	if not r or not h then return end
	atualizaFiltro()
	local piso = chaoPlano(NINHO.x, NINHO.z, 200) or NINHO.y_padrao
	local b = montaCorpo(V3(NINHO.x, piso + 3.2, NINHO.z + 6))
	b.ativo, b.hp, b.max, b.fase = true, C.hp, C.hp, 1
	b.token, b.dano, b.cd = 0, {}, { mordida = 0, bote = 0, chicote = 0, telhas = 0 }
	b.atordoadoAte, b.ocupado, b.ataqueAte = 0, false, os.clock() + 3 -- 3s de rugido antes do 1o ataque
	b.piso, b.pos, b.olhar = piso, V3(NINHO.x, 0, NINHO.z + 6), V3(0, 0, -1)
	chefeViva = b
	if ninhoPrompt then ninhoPrompt.Enabled = false end
	local cr = workspace:FindFirstChild("Criaturas")
	b.model.Parent = cr or workspace
	posChefe(b, b.pos, b.olhar)
	avisaPerto(b, "A Telhadeira acordou! Cada golpe dela brilha antes de acertar: aparar (E), esquivar ou pular.", false, true)
	task.spawn(laco, b)
end

-- ===== diarias =====
local function dia(): number
	return math.floor(os.time() / 86400)
end

local function defDiaria(tipo: string, id: string): any
	for _, d in Dados.DIARIAS[tipo] or {} do
		if d.id == id then return d end
	end
	return nil
end

local function sorteiaDia(n: number): { any }
	local rng = Random.new(n * 7919 + 13)
	local itens = {}
	for _, tipo in Dados.ORDEM_TIPOS do
		local pool = Dados.DIARIAS[tipo]
		local def = pool[rng:NextInteger(1, #pool)]
		table.insert(itens, { tipo = tipo, id = def.id, meta = def.metas[rng:NextInteger(1, #def.metas)], p = 0, ok = false })
	end
	return itens
end

local function espelhaDiarias(player: Player)
	local c = estado[player]
	if not c or not c.diaria then return end
	for i, it in c.diaria.itens do
		local def = defDiaria(it.tipo, it.id)
		player:SetAttribute("Diaria" .. i, def and string.format(def.texto, it.meta) or "?")
		player:SetAttribute("Diaria" .. i .. "_P", math.min(it.p, it.meta))
		player:SetAttribute("Diaria" .. i .. "_M", it.meta)
		player:SetAttribute("Diaria" .. i .. "_K", def and def.k or 0)
		player:SetAttribute("Diaria" .. i .. "_Ok", it.ok)
	end
	player:SetAttribute("DiariaBonus", c.diaria.bonus == true)
	player:SetAttribute("DiariaBonusK", Dados.BONUS_TODAS_K)
	player:SetAttribute("DiariaResetEm", (c.diaria.dia + 1) * 86400)
end

local function garanteDia(player: Player)
	local c = estado[player]
	if not c then return end
	local hoje = dia()
	if not c.diaria or c.diaria.dia ~= hoje then
		c.diaria = { dia = hoje, itens = sorteiaDia(hoje), bonus = false }
		espelhaDiarias(player)
		msg(player, "Novas tarefas do dia! Abra com J. Pagam Conhecimento.", true)
	end
end

local function concluiu(player: Player, it: any)
	local c = estado[player]
	local def = defDiaria(it.tipo, it.id)
	if not c or not def or it.ok then return end
	it.ok = true
	darK(player, def.k)
	msg(player, "Tarefa do dia cumprida: " .. string.format(def.texto, it.meta) .. " (+" .. def.k .. " Conhecimento)", true)
	local todas = true
	for _, o in c.diaria.itens do
		if not o.ok then todas = false end
	end
	if todas and not c.diaria.bonus then
		c.diaria.bonus = true
		darK(player, Dados.BONUS_TODAS_K)
		msg(player, "Todas as tarefas de hoje! Bonus de +" .. Dados.BONUS_TODAS_K .. " Conhecimento.", true, true)
	end
	espelhaDiarias(player)
	salvar(player)
end

local function somaProgresso(player: Player, attr: string?, bioma: string?, delta: number)
	local c = estado[player]
	if not c or not c.diaria then return end
	for _, it in c.diaria.itens do
		if not it.ok then
			local def = defDiaria(it.tipo, it.id)
			if def and ((attr and def.attr == attr) or (bioma and def.bioma == bioma)) then
				it.p = math.min(it.meta, it.p + delta)
				if it.p >= it.meta then concluiu(player, it) else espelhaDiarias(player) end
			end
		end
	end
end

local function observaDiarias(player: Player)
	local vistos: { [string]: boolean } = {}
	for _, tipo in Dados.ORDEM_TIPOS do
		for _, def in Dados.DIARIAS[tipo] do
			local attr = def.attr
			if attr and not vistos[attr] then
				vistos[attr] = true
				local antes = player:GetAttribute(attr) or 0
				player:GetAttributeChangedSignal(attr):Connect(function()
					local agora = player:GetAttribute(attr)
					local delta = (num(agora) and agora or 0) - antes
					antes = num(agora) and agora or 0
					if delta > 0 and delta <= Dados.MAX_DELTA and not suspende[player] then
						somaProgresso(player, attr, nil, delta)
						-- caca do esquadrao conta para quem esta por perto (so a diaria; o atributo do amigo nao muda, sem duplicar)
						if attr == "Prog_caca" and Squad.tamanho(player) > 1 then
							local r = raizDe(player)
							for _, m in Squad.membros(player) do
								local rm = m ~= player and raizDe(m)
								if rm and r and (rm.Position - r.Position).Magnitude <= RAIO_ESQUADRAO then somaProgresso(m, attr, nil, delta) end
							end
						end
					end
				end)
			end
		end
	end
end

-- ===== morte: mochila recuperavel =====
local function pontoDaMochila(player: Player, de: Vector3): Vector3
	local base = de
	if base.Y < Dados.MORTE.y_vazio and ultimoSeguro[player] then base = ultimoSeguro[player] end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local lista: { Instance } = { pastaMochilas }
	if player.Character then table.insert(lista, player.Character) end
	local cr = workspace:FindFirstChild("Criaturas")
	if cr then table.insert(lista, cr) end
	rp.FilterDescendantsInstances = lista
	local h = workspace:Raycast(base + V3(0, 6, 0), V3(0, -60, 0), rp)
	return h and (h.Position + V3(0, 1.8, 0)) or (base + V3(0, 1.5, 0))
end

local function removeMochila(player: Player)
	local m = mochilaDe[player]
	if m then m:Destroy() end
	mochilaDe[player] = nil
	player:SetAttribute("Cap2Mochila", nil)
end

local function montaMochila(player: Player, pos: Vector3, itens: { [string]: number })
	removeMochila(player)
	local m = Instance.new("Model")
	m.Name = "Mochila de " .. player.DisplayName
	m:SetAttribute("Dono", player.UserId)
	m.Parent = pastaMochilas
	local marrom, fita = rgb(150, 108, 66), rgb(224, 190, 90)
	Util.bola(m, pos, 3.6, marrom, Mat.Fabric, "Saco", false)
	Util.bola(m, pos + V3(0, 2, 0), 1.7, rgb(124, 88, 52), Mat.Fabric, "Nozinho", false)
	Util.parte(m, V3(3.8, 0.5, 3.8), CF(pos + V3(0, 0.6, 0)), fita, Mat.Fabric, "Fita", { shape = Enum.PartType.Cylinder, collide = false })
	local ancora = Util.parte(m, V3(2, 2, 2), CF(pos + V3(0, 1, 0)), Color3.new(1, 1, 1), nil, "Anchor", { transparency = 1, collide = false })
	m.PrimaryPart = ancora
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Shadows = rgb(120, 220, 255), 16, 1.1, false
	luz.Parent = ancora
	Util.faisca(ancora, rgb(150, 230, 255), 5, 0.8)
	local feixe = Util.cilindro(m, pos, pos + V3(0, 60, 0), 1, rgb(120, 220, 255), Mat.Neon, "Feixe", false)
	feixe.Transparency = 0.72
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(200, 26)
	bb.StudsOffset = V3(0, 4, 0)
	bb.MaxDistance = 220
	bb.AlwaysOnTop = true
	bb.Parent = ancora
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Text = "Mochila de " .. player.DisplayName
	l.Font = Enum.Font.GothamBold
	l.TextSize = 15
	l.TextColor3 = rgb(150, 230, 255)
	l.TextStrokeTransparency = 0.3
	l.Parent = bb
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Recuperar mochila"
	prompt.ObjectText = "Mochila de " .. player.DisplayName
	prompt.HoldDuration = 0.8
	prompt.MaxActivationDistance = Dados.MORTE.max_dist_recuperar
	prompt.RequiresLineOfSight = false
	prompt.Parent = ancora
	prompt.Triggered:Connect(function(quem)
		if quem ~= player then
			msg(quem, "Essa mochila nao e sua.", false)
			return
		end
		if mochilaDe[player] ~= m or Util.distancia(player, pos) > Dados.MORTE.max_dist_recuperar + 8 then return end
		local c = estado[player]
		suspende[player] = true
		for item, n in itens do dar(player, item, n) end
		suspende[player] = nil
		if c then c.morte = nil end
		removeMochila(player)
		msg(player, "Mochila recuperada!", true, true)
		salvar(player)
	end)
	mochilaDe[player] = m
	player:SetAttribute("Cap2Mochila", pos)
end

local function aoMorrer(player: Player, hum: Humanoid, char: Model)
	local c = estado[player]
	if not c then return end
	local raiz = char:FindFirstChild("HumanoidRootPart")
	local de = (raiz and raiz:IsA("BasePart")) and raiz.Position or ultimoSeguro[player] or V3(0, 5, 0)
	local itens: { [string]: number } = {}
	local total = 0
	for nome, v in player:GetAttributes() do
		if string.sub(nome, 1, 4) == "Inv_" and num(v) and v >= 1 then
			itens[string.sub(nome, 5)] = math.floor(v)
			total += math.floor(v)
		end
	end
	if total == 0 then
		msg(player, "Voce desmaiou. Sua mochila estava vazia: nada se perdeu.", true, true)
		return
	end
	local velha = c.morte ~= nil
	for item in itens do player:SetAttribute("Inv_" .. item, 0) end
	local pos = pontoDaMochila(player, de)
	c.morte = { x = pos.X, y = pos.Y, z = pos.Z, itens = itens }
	montaMochila(player, pos, itens)
	msg(player, "Voce desmaiou! Sua mochila caiu no local (siga a seta azul)." .. (velha and " A mochila antiga se perdeu." or "") .. " Voce acorda na cama ou no abrigo.", false, true)
	salvar(player)
end

local function aoNascer(player: Player, char: Model, primeira: boolean)
	local hum = char:WaitForChild("Humanoid", 10) :: Humanoid?
	if not hum then return end
	hum.Died:Connect(function() aoMorrer(player, hum, char) end)
	if primeira then return end
	task.wait(0.5)
	local fome = player:GetAttribute("Hunger") or 100
	local sede = player:GetAttribute("Thirst") or 100
	player:SetAttribute("Hunger", math.max(fome, Dados.MORTE.hunger_min))
	player:SetAttribute("Thirst", math.max(sede, Dados.MORTE.thirst_min))
	local rl = player.RespawnLocation
	local onde = (rl and rl.Parent) and "na sua cama" or "no abrigo da tampinha"
	msg(player, "Voce acordou " .. onde .. ". Recupere a mochila!", true)
end

-- ===== objetivo guiado (seta no HUD) =====
local function alvoDoJogador(player: Player): (Vector3?, string?)
	local c = estado[player]
	if not c or (player:GetAttribute("QuestStep") or 1) < Dados.PASSO_INICIO then return nil, nil end
	for _, id in Dados.ORDEM_MARCOS do
		if not c.marcos[id] and marcoPos[id] then return marcoPos[id], "Marco: " .. Dados.MARCOS[id].nome end
	end
	if c.chefe == 0 then return ninhoPos, "Ninho da Telhadeira" end
	-- QG-017: capitulo 3 (Capitulo3.server) publica o proprio alvo nestes atributos; a seta do HUD e a mesma
	local p3, n3 = player:GetAttribute("Cap3Alvo"), player:GetAttribute("Cap3AlvoNome")
	if typeof(p3) == "Vector3" and typeof(n3) == "string" then return p3, n3 end
	-- QG-018: capitulo 4 (Capitulo4.server) publica Cap4Alvo/Cap4AlvoNome
	local p4, n4 = player:GetAttribute("Cap4Alvo"), player:GetAttribute("Cap4AlvoNome")
	if typeof(p4) == "Vector3" and typeof(n4) == "string" then return p4, n4 end
	return nil, nil
end

local function atualizaAlvo(player: Player)
	local pos, nome = alvoDoJogador(player)
	if player:GetAttribute("Cap2Alvo") ~= pos then player:SetAttribute("Cap2Alvo", pos) end
	if player:GetAttribute("Cap2AlvoNome") ~= nome then player:SetAttribute("Cap2AlvoNome", nome) end
end

-- ===== carregar / ciclo de vida =====
local function carregar(player: Player)
	local t0 = os.clock()
	while not SaveService.cache[player] and player.Parent and os.clock() - t0 < 20 do task.wait(0.25) end
	local data = SaveService.cache[player]
	if not data or not player.Parent then return end
	if type(data.cap2) ~= "table" then data.cap2 = {} end
	local c = data.cap2
	if type(c.marcos) ~= "table" then c.marcos = {} end
	for id in c.marcos do
		if not Dados.MARCOS[id] then c.marcos[id] = nil end
	end
	c.chefe = (num(c.chefe) and c.chefe >= 0) and math.floor(c.chefe) or 0
	c.passo = (num(c.passo) and c.passo >= 1) and math.floor(c.passo) or nil
	if type(c.diaria) ~= "table" or type(c.diaria.itens) ~= "table" or #c.diaria.itens ~= #Dados.ORDEM_TIPOS or not num(c.diaria.dia) then
		c.diaria = nil
	else
		for _, it in c.diaria.itens do
			if type(it) ~= "table" or not defDiaria(tostring(it.tipo), tostring(it.id)) or not num(it.meta) or not num(it.p) then
				c.diaria = nil
				break
			end
			it.ok = it.ok == true
		end
	end
	local m = c.morte
	if type(m) == "table" and num(m.x) and num(m.y) and num(m.z) and type(m.itens) == "table" then
		for item, n in m.itens do
			if typeof(item) ~= "string" or not num(n) or n < 1 then m.itens[item] = nil end
		end
	else
		c.morte = nil
	end
	estado[player] = c
	for id in c.marcos do player:SetAttribute("Cap2_Marco_" .. id, true) end
	if c.chefe > 0 then player:SetAttribute("Cap2_ChefeDerrotado", true) end
	if c.morte and next(c.morte.itens) then
		task.spawn(function()
			montaMochila(player, V3(c.morte.x, c.morte.y, c.morte.z), c.morte.itens)
			msg(player, "Sua mochila ainda esta no chao onde voce desmaiou (seta azul).", false)
		end)
	end
	player:SetAttribute("Cap2Pronto", true)
	garanteDia(player)
	espelhaDiarias(player)
	-- so conta progresso depois que Descobertas.server terminou de carregar (evita contar o save como ganho)
	local t1 = os.clock()
	while player:GetAttribute("Conhecimento") == nil and player.Parent and os.clock() - t1 < 25 do task.wait(0.25) end
	task.wait(0.5)
	if player.Parent then observaDiarias(player) end
end

local function injetaCliente(player: Player)
	local pg = player:WaitForChild("PlayerGui")
	if pg:FindFirstChild("Cap2Cliente") then return end
	local modelo = ReplicatedStorage.Shared.Systems:WaitForChild("Cap2Cliente")
	local c = modelo:Clone()
	c.Name = "Cap2Cliente"
	c.Enabled = true
	c.Parent = pg
end

local function entrou(player: Player)
	task.spawn(injetaCliente, player)
	task.spawn(carregar, player)
	local primeira = true
	local ligado: Model? = nil
	local function personagem(char: Model)
		if ligado == char then return end -- CharacterAdded e Player.Character podem entregar o mesmo personagem
		ligado = char
		local eraPrimeira = primeira
		primeira = false
		task.spawn(aoNascer, player, char, eraPrimeira)
	end
	player.CharacterAdded:Connect(personagem)
	if player.Character then task.spawn(personagem, player.Character) end
end

Players.PlayerAdded:Connect(entrou)
for _, p in Players:GetPlayers() do task.spawn(entrou, p) end
Players.PlayerRemoving:Connect(function(player)
	if mochilaDe[player] then mochilaDe[player]:Destroy() end
	estado[player], mochilaDe[player], ultimoSeguro[player], suspende[player] = nil, nil, nil, nil
end)

-- laco de 1s: ultimo ponto seguro, passeio (bioma por posicao: o atributo Biome do cliente nao chega ao servidor),
-- virada do dia (UTC) e seta de objetivo
task.spawn(function()
	local tick = 0
	while true do
		task.wait(1)
		tick += 1
		for _, player in Players:GetPlayers() do
			if estado[player] then
				local r, h = raizDe(player)
				if r and h then
					if not r.Anchored and h.FloorMaterial ~= Enum.Material.Air and r.Position.Y > Dados.MORTE.y_vazio + 10 then ultimoSeguro[player] = r.Position end -- QG-026: nao vale no meio da tirolesa
					local b = Biomas.em(r.Position.X, r.Position.Z)
					if b then somaProgresso(player, nil, b.nome, 1) end
				end
				if tick % 30 == 0 then garanteDia(player) end
				atualizaAlvo(player)
			end
		end
	end
end)

-- ===== mundo: marcos e ninho (esperam o quintal existir) =====
task.spawn(function()
	local quintal = workspace:WaitForChild("Quintal", 60)
	if quintal then quintal:WaitForChild("LataInterior", 90) end
	task.wait(6) -- recursos e props assentam primeiro
	atualizaFiltro()
	local colocados = 0
	for _, id in Dados.ORDEM_MARCOS do
		local def = Dados.MARCOS[id]
		local bioma = Biomas.porId[def.bioma]
		local achou = false
		if bioma then
			for _, raio in def.raios do
				for k = 0, 7 do
					local a = (k / 8 + (colocados * 0.13)) * math.pi * 2
					local x, z = bioma.x + math.cos(a) * raio, bioma.z + math.sin(a) * raio
					if math.abs(x) < Biomas.LIMITE_X - 40 and z < Biomas.LIMITE_Z_SUL - 40 and z > Biomas.LIMITE_Z_NORTE + 40 then
						local y = terrenoPlano(x, z, 70)
						if y then
							marcoPos[id] = V3(x, y, z)
							montaMarco(id, def, V3(x, y, z))
							colocados += 1
							achou = true
							break
						end
					end
				end
				if achou then break end
			end
		end
		if not achou then warn("[Quintal] Capitulo2: sem lugar plano para o marco " .. id) end
	end
	local piso = chaoPlano(NINHO.x, NINHO.z, 200) or NINHO.y_padrao
	ninhoPos = V3(NINHO.x, piso, NINHO.z)
	local prompt = montaNinho(piso)
	prompt.Triggered:Connect(chamar)
	print("[Quintal] QG-013 capitulo 2: " .. colocados .. " marcos, ninho em y=" .. string.format("%.1f", piso))
end)

local apiChefe = Instance.new("BindableFunction")
apiChefe.Name = "ChefeAPI"
apiChefe.Parent = ServerStorage
apiChefe.OnInvoke = function(cmd, player, tipo, dmg, limite)
	if cmd == "golpe" and typeof(player) == "Instance" and player:IsA("Player") then
		return golpeChefe(player, tipo, dmg, limite)
	elseif cmd == "flecha" and typeof(player) == "Instance" and player:IsA("Player") then
		return flechaChefe(player, tipo, dmg, limite) -- (player, a, b, dmg)
	end
	return false
end
