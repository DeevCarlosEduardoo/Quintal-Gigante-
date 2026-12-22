-- QG-018 Capitulo 4 (Segredos da Poca): mergulho (Mergulho.luau), Brejo Fundo (lodo toxico + girinos + baratas-d'agua),
-- nos de recurso do leito que dependem de tier (Alga Rija T2, Concha de Orvalho T3), Toca Submersa (Bau do Fundo +
-- Engrenagem Mestra, primeira peca da Maquina), arena e chefe Rei Sapo Cururu (corpo em ReiSapoCorpo.luau) e save v6
-- (data.cap4). Servidor valida tudo; o cliente (Cap4Cliente, copiado ao PlayerGui por aqui) so le atributos
-- (O2, O2Max, Submerso, O2Aviso, Cap4BossHp/Max/Fase) e o remote Cap4Msg.
-- Dano ao chefe chega por ServerStorage.ChefeAPI4 (golpe/flecha), chamada por Combat.server e Armas.server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Debris = game:GetService("Debris")

local SaveService = require(script.Parent.SaveService)
local Squad = require(script.Parent.SquadService)
local RS = require(script.Parent.ReiSapoCorpo)
local Mergulho = require(script.Parent.Mergulho)
local Util = require(ReplicatedStorage.Shared.Systems.Util)
local Defesa = require(ReplicatedStorage.Shared.Systems.Defesa)
local Desc = require(ReplicatedStorage.Shared.Data.Descobertas)
local Dados = require(ReplicatedStorage.Shared.Data.Capitulo4)
local Tiers = require(ReplicatedStorage.Shared.Data.Tiers)

local V3, CF, rgb, rad = Vector3.new, CFrame.new, Color3.fromRGB, math.rad
local Mat = Enum.Material
local C, ARENA, TOCA, LODO, NOS = Dados.CHEFE, Dados.ARENA, Dados.TOCA, Dados.LODO, Dados.NOS
local RAIO_ESQUADRAO = 90
local P1 = Dados.POCAS[1]

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local msgRemote = Instance.new("RemoteEvent")
msgRemote.Name = "Cap4Msg"
msgRemote.Parent = remotes
local dmgRemote = remotes:WaitForChild("DamageNumber", 30) -- criado por Combat.server

local pasta = Instance.new("Folder")
pasta.Name = "Capitulo4"
pasta.Parent = workspace

local estado: { [Player]: any } = {} -- player -> data.cap4 (tabela viva do save)
local centroPantanal = V3(Dados.CENTRO.x, 0, Dados.CENTRO.z)
local arenaPos: Vector3 = V3(Dados.CENTRO.x + 100, 0, Dados.CENTRO.z)
local tocaPos: Vector3 = V3(P1[1] + TOCA.dx, Dados.AGUA_Y - 14, P1[2] + TOCA.dz)
local arenaPrompt: ProximityPrompt? = nil
local chefeViva: any = nil
local proxChamada = 0
local lodos: { Vector3 } = {}
local girinos: { Model } = {}
local baratas: { Model } = {}

-- ===== utilitarios =====
local function num(v: any): boolean
	return typeof(v) == "number" and v == v and math.abs(v) < 1e7
end

local function msg(player: Player, texto: string, ok: boolean?, grande: boolean?)
	msgRemote:FireClient(player, texto, ok ~= false, grande == true)
end

local function raizDe(player: Player): (BasePart?, Humanoid?)
	if player:GetAttribute("Caido") then return nil, nil end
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

local function darK(player: Player, n: number)
	local data = SaveService.cache[player]
	local d = data and data.discoveries
	if type(d) ~= "table" or not num(d.k) then return end
	d.k += n
	player:SetAttribute("Conhecimento", d.k)
end

local function nomeItem(item: string): string
	local m = Desc.MATERIAIS[item]
	return (m and m.nome) or Desc.NOMES_EXTRA[item] or Dados.NOMES_ITEM[item] or item
end

local function dar(player: Player, item: string, n: number)
	Util.addInv(player, item, n)
	Util.avisar(player, nomeItem(item), n, Util.inv(player, item), item)
end

-- ===== chao =====
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local function atualizaFiltro()
	local lista: { Instance } = { pasta }
	for _, nome in { "Criaturas", "Verticalidade", "RochasGrandes", "BasesJogadores", "Base", "Capitulo2", "Capitulo3", "Flechas" } do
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

local function chaoPlano(x: number, z: number): number?
	local h = workspace:Raycast(V3(x, 200, z), V3(0, -260, 0), params)
	if not h or h.Normal.Y < 0.9 then return nil end
	local i = h.Instance
	if i:IsA("Terrain") then
		if h.Material == Mat.Water or h.Position.Y < -5 then return nil end
		return h.Position.Y
	end
	if i:IsA("BasePart") and i.Anchored and math.min(i.Size.X, i.Size.Z) >= 16 then return h.Position.Y end
	return nil
end

local function etiqueta(pai: Instance, texto: string, cor: Color3, alt: number, dist: number)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(260, 28)
	bb.StudsOffset = V3(0, alt, 0)
	bb.MaxDistance = dist
	bb.AlwaysOnTop = true
	bb.Parent = pai
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Text = texto
	l.Font = Enum.Font.GothamBold
	l.TextSize = 16
	l.TextColor3 = cor
	l.TextStrokeTransparency = 0.3
	l.Parent = bb
end

local function ancoraInvisivel(pai: Instance, pos: Vector3): Part
	return Util.parte(pai, V3(2, 2, 2), CF(pos), Color3.new(1, 1, 1), nil, "Anchor", { transparency = 1, collide = false })
end

local function promptEm(ancora: Part, acao: string, objeto: string, hold: number, dist: number): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.ActionText, p.ObjectText, p.HoldDuration = acao, objeto, hold
	p.MaxActivationDistance = dist
	p.RequiresLineOfSight = false
	p.Parent = ancora
	return p
end

-- ===== persistencia: data.cap4 =====
local function carregar(player: Player)
	local t0 = os.clock()
	while not SaveService.cache[player] and player.Parent and os.clock() - t0 < 20 do task.wait(0.25) end
	local data = SaveService.cache[player]
	if not data or not player.Parent then return end
	if type(data.cap4) ~= "table" then data.cap4 = {} end
	local c = data.cap4
	if type(c.marcos) ~= "table" then c.marcos = {} end
	for id in c.marcos do
		if id ~= "toca" then c.marcos[id] = nil end
	end
	c.chefe = (num(c.chefe) and c.chefe >= 0) and math.floor(c.chefe) or 0
	c.peca = c.peca == true
	c.mergulho = (num(c.mergulho) and c.mergulho >= 0) and c.mergulho or 0
	estado[player] = c
	if c.marcos.toca then player:SetAttribute("Cap4_Toca", true) end
	if c.chefe > 0 then player:SetAttribute("Cap4_ChefeDerrotado", true) end
	if c.peca then
		player:SetAttribute("Cap4_Peca", true)
		-- QG-025: o inventario persiste; so repoe (save antigo) se ela nao estiver na mochila caida
		local caida = data.cap2 and data.cap2.morte and data.cap2.morte.itens
		if Util.inv(player, "engrenagem_mestra") < 1 and not (caida and caida.engrenagem_mestra) then player:SetAttribute("Inv_engrenagem_mestra", 1) end
	end
	if c.mergulho >= Dados.AR.meta_passo then player:SetAttribute("Cap4_Mergulhou", true) end
	player:SetAttribute("Cap4Pronto", true)
end

local function injetaCliente(player: Player)
	local pg = player:WaitForChild("PlayerGui")
	if pg:FindFirstChild("Cap4Cliente") then return end
	local modelo = ReplicatedStorage.Shared.Systems:WaitForChild("Cap4Cliente")
	local c = modelo:Clone()
	c.Name = "Cap4Cliente"
	c.Enabled = true
	c.Parent = pg
end

-- ===== nos de recurso do leito (dependem de tier) =====
local function visualAlga(m: Model, pos: Vector3)
	local rng = Random.new(math.floor(pos.X * 5 + pos.Z))
	for i = -2, 2 do
		local topo = pos + V3(i * 0.7 + rng:NextNumber(-0.3, 0.3), rng:NextNumber(5, 8), rng:NextNumber(-0.6, 0.6))
		Util.cilindro(m, pos + V3(i * 0.6, 0.2, 0), topo, 0.6, rgb(40, 150, 120), Mat.Grass, "Alga", false)
	end
	Util.bola(m, pos + V3(0, 1, 0), 1.6, rgb(30, 110, 90), Mat.Grass, "Raiz", false)
end

local function visualConcha(m: Model, pos: Vector3)
	Util.parte(m, V3(5, 2.6, 4.4), CF(pos + V3(0, 1.3, 0)), rgb(230, 214, 200), Mat.SmoothPlastic, "ConchaBaixo", { shape = Enum.PartType.Ball, sombra = true })
	Util.parte(m, V3(5.1, 1.6, 4.5), CF(pos + V3(0, 2.7, 0.5)) * CFrame.Angles(rad(-28), 0, 0), rgb(210, 190, 186), Mat.SmoothPlastic, "ConchaTopo", { shape = Enum.PartType.Ball })
	local perola = Util.bola(m, pos + V3(0, 2.2, 0), 1.7, rgb(190, 235, 255), Mat.Neon, "Perola", false)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Shadows = rgb(170, 225, 255), 14, 1.1, false
	luz.Parent = perola
	Util.faisca(perola, rgb(190, 235, 255), 3, 0.7)
end

local function criaNo(chave: string, pos: Vector3)
	local def = Tiers.RECURSOS[chave]
	local modelo = Util.ponto({
		pos = pos, pai = pasta, nome = def.nome, acao = chave == "perola_orvalho" and "Abrir" or "Cortar", objeto = def.nome .. " (Tier " .. def.tier .. ")",
		dist = 13, hold = 1.0, respawn = def.respawn, altPrompt = 2.5,
		visual = chave == "perola_orvalho" and visualConcha or visualAlga,
		usar = function(player: Player): boolean
			local t = Defesa.tierFerramenta(player)
			if t < def.tier then
				msg(player, def.nome .. " exige ferramenta Tier " .. def.tier .. " (" .. def.ferramenta .. "). Voce tem Tier " .. t .. ". Veja o Caderno (M).", false, true)
				return false
			end
			dar(player, def.item, math.random(def.quantidade[1], def.quantidade[2]))
			return true
		end,
	})
	modelo:SetAttribute("Item", def.item) -- QG-024: seta da missao
end

local function espalhaNos()
	local rng = Random.new(1818)
	local ov = OverlapParams.new()
	ov.FilterDescendantsInstances = { pasta }
	ov.FilterType = Enum.RaycastFilterType.Exclude
	local feitos = 0
	local function sorteia(chave: string, n: number)
		for _ = 1, n do
			for _ = 1, 20 do
				local idx = rng:NextInteger(1, #Dados.POCAS)
				local pc = Dados.POCAS[idx]
				local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(0, pc[3] * NOS.fundo_raio)
				local x, z = pc[1] + math.cos(a) * d, pc[2] + math.sin(a) * d
				-- longe da Toca (a entrada fica livre)
				if (V3(x, 0, z) - V3(tocaPos.X, 0, tocaPos.Z)).Magnitude > TOCA.raio + 6 then
					local y = Util.chao(x, z) -- leito (ignora a agua)
					if y < Dados.AGUA_Y - 3 and #workspace:GetPartBoundsInRadius(V3(x, y + 3, z), 4, ov) == 0 then
						criaNo(chave, V3(x, y, z))
						feitos += 1
						break
					end
				end
			end
		end
	end
	sorteia("perola_orvalho", NOS.conchas)
	sorteia("alga_funda", NOS.algas)
	return feitos
end

-- ===== Brejo Fundo: lodo toxico (area perigosa) =====
local function montaLodo()
	local rng = Random.new(2828)
	local f = Instance.new("Folder")
	f.Name = "LodoToxico"
	f.Parent = pasta
	for _ = 1, LODO.quantidade do
		for _ = 1, 12 do
			local a, d = rng:NextNumber(0, math.pi * 2), P1[3] + rng:NextNumber(LODO.anel_min, LODO.anel_max)
			local x, z = P1[1] + math.cos(a) * d, P1[2] + math.sin(a) * d
			local y = chaoPlano(x, z)
			if y and not Dados.naPoca(x, z, 6) and not Dados.naPoca(x + LODO.raio, z, 0) then
				local p = V3(x, y, z)
				local m = Instance.new("Model")
				m.Name = "Lodo Toxico"
				m.Parent = f
				local disco = Util.disco(m, p + V3(0, 0.25, 0), LODO.raio * 2, 0.4, LODO.cor, Mat.Neon, "Lodo", false)
				disco.Transparency = 0.5
				for i = 1, 4 do
					local bx, bz = x + rng:NextNumber(-LODO.raio * 0.6, LODO.raio * 0.6), z + rng:NextNumber(-LODO.raio * 0.6, LODO.raio * 0.6)
					local bolha = Util.bola(m, V3(bx, y + 0.9, bz), rng:NextNumber(1.4, 2.6), rgb(190, 215, 80), Mat.SmoothPlastic, "BolhaLodo", false)
					bolha.Transparency = 0.35
					if i == 1 then Util.faisca(bolha, LODO.cor, 4, 0.9) end
				end
				table.insert(lodos, p)
				break
			end
		end
	end
end

local avisoLodo: { [Player]: number } = {}
-- laco de 1s: so mede jogador perto da poça grande
local function lacoLodo()
	while true do
		task.wait(LODO.intervalo)
		if #lodos > 0 then
			for _, pl in Players:GetPlayers() do
				local r, h = raizDe(pl)
				if r and h and (V3(r.Position.X, 0, r.Position.Z) - centroPantanal).Magnitude <= 230 and not Defesa.imuneLodo(pl) then
					for _, p in lodos do
						local dx, dz = r.Position.X - p.X, r.Position.Z - p.Z
						if dx * dx + dz * dz <= LODO.raio ^ 2 and math.abs(r.Position.Y - p.Y) < 6 then
							h:TakeDamage(LODO.dano)
							dmgRemote:FireClient(pl, LODO.dano, "LODO TOXICO", r.Position)
							if os.clock() - (avisoLodo[pl] or 0) > 15 then
								avisoLodo[pl] = os.clock()
								msg(pl, "Lodo toxico queima! Contorne as manchas verdes. A Armadura do Louva (Tier 3) protege.", false)
							end
							break
						end
					end
				end
			end
		end
	end
end

-- ===== populacao da Poca: girinos (dentro d'agua) e baratas-d'agua (superficie) =====
local Y_SUP = { girino = Dados.AGUA_Y - 1.6 + 2.4, barata_agua = Dados.AGUA_Y + 2.4 } -- altura da Root (igual ao spawnAnt do Combat)

local function limpaLista(lista: { Model })
	for i = #lista, 1, -1 do
		if not lista[i].Parent then table.remove(lista, i) end
	end
end

local function spawnAgua(variante: string, x: number, z: number, lista: { Model }): Model?
	local api = ServerStorage:FindFirstChild("CriaturasAPI")
	if not api then return nil end
	local ySup = Y_SUP[variante]
	local m = api:Invoke("spawn", { x = x, z = z, variante = variante, home = V3(x, ySup, z) })
	if typeof(m) ~= "Instance" then return nil end
	local root = m:FindFirstChild("Root")
	if root and root:IsA("BasePart") and math.abs(root.Position.Y - ySup) > 0.8 then -- groundY achou o leito: corrige para a superficie
		root.CFrame = CFrame.new(root.Position.X, ySup, root.Position.Z) * (root.CFrame - root.CFrame.Position)
	end
	table.insert(lista, m)
	return m
end

local function removeLista(lista: { Model })
	local api = ServerStorage:FindFirstChild("CriaturasAPI")
	for _, m in lista do
		if m.Parent and api then api:Invoke("remover", m) end
	end
	table.clear(lista)
end

local function mantemPopulacao()
	local rng = Random.new(os.time())
	local semJogador = 0
	local K = Dados.CRIATURAS
	while true do
		task.wait(K.reaparece)
		local perto = false
		for _, pl in Players:GetPlayers() do
			if Util.distancia(pl, centroPantanal) <= K.longe then perto = true break end
		end
		if perto then
			semJogador = 0
			limpaLista(girinos)
			limpaLista(baratas)
			local total = 0
			for _, g in Dados.GIRINOS do total += g[2] end
			local tries = 0
			while #girinos < total and tries < total * 3 do
				tries += 1
				-- reparte entre as poças proporcionalmente (mais girinos na grande)
				local sorte, acum, escolhida = rng:NextInteger(1, total), 0, Dados.GIRINOS[1]
				for _, g in Dados.GIRINOS do
					acum += g[2]
					if sorte <= acum then escolhida = g break end
				end
				local pc = Dados.POCAS[escolhida[1]]
				local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(0, pc[3] - 8)
				spawnAgua(K.variante_girino, pc[1] + math.cos(a) * d, pc[2] + math.sin(a) * d, girinos)
			end
			tries = 0
			while #baratas < Dados.BARATAS.quantidade and tries < 8 do
				tries += 1
				local a = (#baratas + 1) / Dados.BARATAS.quantidade * math.pi * 2
				local m = spawnAgua(K.variante_barata, P1[1] + math.cos(a) * Dados.BARATAS.raio_patrulha, P1[2] + math.sin(a) * Dados.BARATAS.raio_patrulha, baratas)
				if not m then break end
			end
		else
			semJogador += K.reaparece
			if semJogador >= 60 and (#girinos > 0 or #baratas > 0) then
				removeLista(girinos)
				removeLista(baratas)
			end
		end
	end
end

-- ===== Toca Submersa =====
local function montaToca()
	local yb = Util.chao(tocaPos.X, tocaPos.Z)
	if yb > Dados.AGUA_Y - 4 then
		warn("[Quintal] Capitulo4: leito da Poca nao encontrado; Toca em y padrao")
		yb = Dados.AGUA_Y - 14
	end
	tocaPos = V3(tocaPos.X, yb, tocaPos.Z)
	local m = Instance.new("Model")
	m.Name = "Toca Submersa"
	m.Parent = pasta
	local T = tocaPos
	local rng = Random.new(3838)
	Util.disco(m, T + V3(0, 0.3, 0), TOCA.raio * 2 + 6, 0.8, rgb(96, 82, 62), Mat.Mud, "PisoToca", true)
	-- paredes de pedra em anel (entrada voltada para +X: sem pedras no setor de +-30 graus)
	for i = 0, 15 do
		local a = i / 16 * math.pi * 2
		local graus = math.deg(a)
		if not (graus < 32 or graus > 328) then
			local s = rng:NextNumber(7, 9.5)
			Util.parte(m, V3(s, rng:NextNumber(8, 11), s), CF(T + V3(math.cos(a) * TOCA.raio, 4.5, math.sin(a) * TOCA.raio)) * CFrame.Angles(rad(rng:NextNumber(-8, 8)), rng:NextNumber(0, 6.28), rad(rng:NextNumber(-8, 8))), rgb(104, 106, 112), Mat.Rock, "PedraToca", { sombra = true })
		end
	end
	-- teto de lajes
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2 + 0.3
		Util.parte(m, V3(12, 3, 12), CF(T + V3(math.cos(a) * 6.5, 9.6, math.sin(a) * 6.5)) * CFrame.Angles(0, a, 0), rgb(92, 94, 100), Mat.Rock, "LajeToca", { sombra = true })
	end
	Util.parte(m, V3(13, 3, 13), CF(T + V3(0, 10.2, 0)), rgb(88, 90, 96), Mat.Rock, "LajeCentro", { sombra = true })
	-- luz fria dentro + coluna de bolhas ate a superficie (sinal de longe)
	local brilho = Util.bola(m, T + V3(0, 6.5, 0), 1.6, rgb(160, 225, 255), Mat.Neon, "LuzToca", false)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Shadows = rgb(160, 225, 255), 30, 1.4, false
	luz.Parent = brilho
	local coluna = Util.cilindro(m, T + V3(0, 11.5, 0), V3(T.X, Dados.AGUA_Y + 36, T.Z), 1.4, rgb(170, 230, 255), Mat.Neon, "ColunaBolhas", false)
	coluna.Transparency = 0.8
	local topo = ancoraInvisivel(m, V3(T.X, Dados.AGUA_Y + 8, T.Z))
	etiqueta(topo, "Toca Submersa", rgb(170, 230, 255), 6, 200)
	-- bolhas de ar (refil de oxigenio)
	table.clear(Mergulho.bolhas)
	for _, a in { rad(100), rad(235) } do
		local p = T + V3(math.cos(a) * 5, 4.2, math.sin(a) * 5)
		local b = Util.bola(m, p, 5.2, rgb(190, 235, 255), Mat.Neon, "BolhaDeAr", false)
		b.Transparency = 0.72
		Util.faisca(b, rgb(220, 245, 255), 8, 0.9)
		table.insert(Mergulho.bolhas, p)
	end
	local pAr = T + V3(TOCA.raio - 2, 4, 0) -- uma bolha perto da entrada
	local bAr = Util.bola(m, pAr, 5.2, rgb(190, 235, 255), Mat.Neon, "BolhaDeAr", false)
	bAr.Transparency = 0.72
	Util.faisca(bAr, rgb(220, 245, 255), 8, 0.9)
	table.insert(Mergulho.bolhas, pAr)

	-- Bau do Fundo (1x por jogador): perolas, alga, quitina, Conhecimento e a pista da historia
	local bauPos = T + V3(-5.5, 0, 0)
	Util.parte(m, V3(5, 2.8, 3.4), CF(bauPos + V3(0, 1.8, 0)), rgb(112, 78, 46), Mat.Wood, "Bau", { sombra = true })
	Util.parte(m, V3(5.2, 1.4, 3.6), CF(bauPos + V3(0, 3.5, 0)), rgb(130, 92, 56), Mat.Wood, "TampaBau", { sombra = true })
	Util.parte(m, V3(0.6, 3.4, 3.8), CF(bauPos + V3(0, 2.6, 0)), rgb(238, 188, 58), Mat.Metal, "FitaBau", { collide = false })
	local brilhoBau = Util.bola(m, bauPos + V3(0, 5.2, 0), 1.4, rgb(255, 224, 120), Mat.Neon, "BrilhoBau", false)
	Util.faisca(brilhoBau, rgb(255, 224, 120), 4, 0.8)
	local ancBau = ancoraInvisivel(m, bauPos + V3(0, 3, 0))
	etiqueta(ancBau, "Bau do Fundo", rgb(255, 224, 120), 4, 60)
	local pBau = promptEm(ancBau, "Abrir", TOCA.bau.msg_prefixo, 0.9, 12)
	pBau.Triggered:Connect(function(player)
		local c = estado[player]
		if not c or Util.distancia(player, bauPos) > 22 then return end
		if c.marcos.toca then
			msg(player, "Voce ja abriu o Bau do Fundo.", false)
			return
		end
		c.marcos.toca = true
		player:SetAttribute("Cap4_Toca", true)
		for item, n in TOCA.bau.itens do dar(player, item, n) end
		darK(player, TOCA.bau.k)
		msg(player, "Bau do Fundo aberto (+" .. TOCA.bau.k .. " Conhecimento). " .. Dados.HISTORIA.toca .. " O Rei Sapo Cururu guarda o resto: chame-o na Arena do Nenufar.", true, true)
		salvar(player)
	end)

	-- Pedestal da Engrenagem Mestra: so se pega depois de derrotar o Rei Sapo
	local pedPos = T + V3(0, 0, -6.2)
	Util.disco(m, pedPos + V3(0, 1.1, 0), 7, 2.2, rgb(112, 112, 120), Mat.Slate, "Pedestal", true)
	local gear = Instance.new("Model")
	gear.Name = "Engrenagem Mestra"
	gear.Parent = m
	local gp = pedPos + V3(0, 5.2, 0)
	local ouro, ferro = rgb(238, 188, 58), rgb(126, 132, 148)
	Util.parte(gear, V3(0.9, 5.6, 5.6), CF(gp) * CFrame.Angles(0, 0, 0), ouro, Mat.Metal, "Disco", { shape = Enum.PartType.Cylinder, collide = false })
	Util.parte(gear, V3(1.1, 2.2, 2.2), CF(gp), ferro, Mat.Metal, "Eixo", { shape = Enum.PartType.Cylinder, collide = false })
	for i = 0, 9 do
		local a = i / 10 * math.pi * 2
		Util.parte(gear, V3(1.0, 1.5, 1.2), CF(gp + V3(0, math.cos(a) * 3.4, math.sin(a) * 3.4)) * CFrame.Angles(a, 0, 0), ouro, Mat.Metal, "Dente", { collide = false })
	end
	local ancGear = ancoraInvisivel(m, gp)
	local luzG = Instance.new("PointLight")
	luzG.Color, luzG.Range, luzG.Brightness, luzG.Shadows = ouro, 18, 1.2, false
	luzG.Parent = ancGear
	etiqueta(ancGear, "Engrenagem Mestra", ouro, 5, 70)
	local pGear = promptEm(ancGear, "Pegar", "Engrenagem Mestra", 1.4, 12)
	pGear.Triggered:Connect(function(player)
		local c = estado[player]
		if not c or Util.distancia(player, gp) > 22 then return end
		if c.peca then
			msg(player, "Voce ja pegou a Engrenagem Mestra.", false)
			return
		end
		if c.chefe < 1 then
			msg(player, "A Engrenagem esta presa por correntes de lodo e o Rei Sapo Cururu a vigia. Derrote-o na Arena do Nenufar.", false, true)
			return
		end
		c.peca = true
		player:SetAttribute("Cap4_Peca", true)
		dar(player, C.peca.id, 1)
		darK(player, C.peca.k)
		msg(player, Dados.HISTORIA.peca .. " (+" .. C.peca.k .. " Conhecimento)", true, true)
		salvar(player)
	end)
end

-- ===== arena e chefe =====
local function montaArena(piso: number)
	local m = Instance.new("Model")
	m.Name = "Arena do Nenufar"
	m.Parent = pasta
	local p = V3(arenaPos.X, piso, arenaPos.Z)
	local rng = Random.new(1919)
	for i = 1, 14 do -- nenufares em anel: limite da luta (vaos largos)
		local a = i / 14 * math.pi * 2
		local x, z = p.X + math.cos(a) * (ARENA.raio - 4), p.Z + math.sin(a) * (ARENA.raio - 4)
		local y = chaoPlano(x, z) or piso
		Util.disco(m, V3(x, y + 0.3, z), rng:NextNumber(8, 12), 0.6, rgb(64, 150, 84), Mat.Grass, "Nenufar", false)
		Util.disco(m, V3(x + 1, y + 0.7, z), 3.2, 0.5, rgb(240, 150, 190), Mat.SmoothPlastic, "Flor", false)
	end
	Util.disco(m, p + V3(0, 0.5, 0), 15, 1, rgb(54, 128, 78), Mat.Grass, "NenufarCentral", true)
	local esporo = Util.bola(m, p + V3(0, 3, 0), 2.2, rgb(130, 240, 200), Mat.Neon, "Esporo", false)
	Util.faisca(esporo, rgb(160, 250, 220), 4, 0.9)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Shadows = rgb(130, 240, 200), 22, 1.1, false
	luz.Parent = esporo
	local ancora = ancoraInvisivel(m, p + V3(0, 5, 0))
	etiqueta(ancora, "Arena do Nenufar", rgb(160, 250, 220), 6, 170)
	local prompt = promptEm(ancora, "Chamar o Rei Sapo Cururu", "Arena (exige Tier 3 e a Toca)", 1.4, 16)
	arenaPrompt = prompt
	return prompt
end

-- procura chao plano para a arena: anel de pontos nivelados e longe d'agua
local function achaArena(): Vector3?
	local melhor, melhorScore = nil, -1
	for _, raio in ARENA.raios do
		for k = 0, ARENA.angulos - 1 do
			local a = k / ARENA.angulos * math.pi * 2
			local x, z = Dados.CENTRO.x + math.cos(a) * raio, Dados.CENTRO.z + math.sin(a) * raio
			local y0 = chaoPlano(x, z)
			if y0 and not Dados.naPoca(x, z, ARENA.raio + 4) then
				local score = 1
				for i = 0, 15 do
					local b = i / 16 * math.pi * 2
					local y = chaoPlano(x + math.cos(b) * ARENA.raio * 0.85, z + math.sin(b) * ARENA.raio * 0.85)
					if y and math.abs(y - y0) <= 4 then score += 1 end
				end
				if score > melhorScore then melhor, melhorScore = V3(x, y0, z), score end
				if score == 17 then return melhor end
			end
		end
	end
	return melhor
end

local function marcador(b: any, cf: CFrame, size: Vector3, forma: Enum.PartType?, cor: Color3?): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Size, p.CFrame = size, cf
	p.Color, p.Material, p.Transparency = cor or rgb(255, 70, 50), Mat.Neon, 0.62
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
		if r and h and (r.Position - arenaPos).Magnitude <= C.raio_desistir and math.abs(r.Position.Y - arenaPos.Y) < 40 then
			table.insert(out, { p = pl, r = r, h = h })
		end
	end
	return out
end

local function avisaPerto(texto: string, ok: boolean?, grande: boolean?)
	for _, j in vivos() do msg(j.p, texto, ok, grande) end
end

local function posChefe(b: any, pos: Vector3, olhar: Vector3, desceY: number?, pitch: number?)
	local p = V3(pos.X, b.piso + RS.ALT - (desceY or 0), pos.Z)
	local do_centro = V3(p.X - arenaPos.X, 0, p.Z - arenaPos.Z)
	if do_centro.Magnitude > ARENA.raio then -- nunca sai do anel
		p = V3(arenaPos.X + do_centro.Unit.X * ARENA.raio, p.Y, arenaPos.Z + do_centro.Unit.Z * ARENA.raio)
	end
	local flat = V3(olhar.X, 0, olhar.Z)
	if flat.Magnitude < 0.01 then flat = V3(0, 0, -1) end
	b.root.CFrame = CFrame.lookAt(p, p + flat.Unit) * CFrame.Angles(pitch or 0, 0, 0)
	b.pos = V3(p.X, 0, p.Z)
	b.olhar = flat.Unit
end

-- golpe do chefe: respeita aparar (E), escudo (perfeito/bloqueio), esquiva e armadura por tier
local function acerta(b: any, alvo: Player, dano: number, aparavel: boolean, rotulo: string)
	local r, h = raizDe(alvo)
	if not r or not h then return end
	local agora = os.clock()
	local est = Defesa.avalia(alvo, agora, aparavel)
	if est == "parry" or est == "perfeito" then
		b.token += 1
		b.atordoadoAte = agora + C.parry_atordoa + Defesa.stunExtra(alvo) + (est == "perfeito" and Tiers.ESCUDO.stun_chefe_extra or 0)
		if est == "perfeito" then
			Defesa.perfeito(alvo)
		else
			alvo:SetAttribute("Prog_bloqueio", (alvo:GetAttribute("Prog_bloqueio") or 0) + 1)
		end
		dmgRemote:FireClient(alvo, 0, est == "perfeito" and "BLOQUEIO PERFEITO!" or "PARRY! ATORDOADO", b.root.Position + V3(0, 10, 0))
		return
	end
	if agora < (alvo:GetAttribute("DodgeUntil") or 0) then
		dmgRemote:FireClient(alvo, 0, "ESQUIVOU", r.Position)
		return
	end
	local d = math.ceil(dano * (1 + 0.1 * (b.fase - 1)) * Defesa.multArmadura(alvo))
	if est == "bloqueio" then d = math.ceil(d * Defesa.bloqueio(alvo)) end
	if alvo:GetAttribute("Adapt_casco") then d = math.ceil(d * Desc.EFEITOS.casco_reducao) end
	h:TakeDamage(d)
	dmgRemote:FireClient(alvo, d, est == "bloqueio" and "BLOQUEOU" or rotulo, r.Position)
end

local function espera(b: any, t: number, token: number): boolean
	task.wait(t)
	return b.ativo and b.hp > 0 and b.token == token
end

local function vivoToken(b: any, token: number): () -> boolean
	return function() return b.ativo and b.hp > 0 and b.token == token end
end

local function telegrafo(b: any, base: number): number
	return base * (1 - 0.12 * (b.fase - 1))
end

-- arco do pulo entre dois pontos (sapo sobe e desce); devolve false se o ataque foi cancelado
local function salta(b: any, destino: Vector3, token: number, altura: number, dur: number): boolean
	local de = b.pos
	local passos = math.max(4, math.floor(dur / 0.04))
	local dir = V3(destino.X - de.X, 0, destino.Z - de.Z)
	if dir.Magnitude < 0.5 then dir = b.olhar end
	for i = 1, passos do
		local k = i / passos
		local arco = 4 * k * (1 - k) * altura
		posChefe(b, de:Lerp(destino, k), dir, -arco, rad(-18) * math.sin(k * math.pi))
		task.wait(0.04)
		if b.token ~= token or not b.ativo then return false end
	end
	posChefe(b, destino, dir, 0)
	return true
end

local function ataqueLingua(b: any, alvo: any, token: number)
	local A = C.lingua
	local de = b.pos
	local dir = V3(alvo.r.Position.X - de.X, 0, alvo.r.Position.Z - de.Z)
	if dir.Magnitude < 1 then dir = b.olhar end
	dir = dir.Unit
	posChefe(b, de, dir, 0)
	local boca = de + dir * 15
	local dist = math.min(A.distancia, math.max(18, (V3(alvo.r.Position.X, 0, alvo.r.Position.Z) - boca).Magnitude + 6))
	local centro = V3(boca.X, b.piso + 0.4, boca.Z) + dir * (dist / 2)
	local m = marcador(b, CFrame.lookAt(centro, centro + dir), V3(A.largura, 0.2, dist))
	RS.brilho(b, true)
	task.spawn(RS.anima, b, "repouso", "lingua", telegrafo(b, A.telegrafo) * 0.8, vivoToken(b, token))
	local ok = espera(b, telegrafo(b, A.telegrafo), token)
	RS.brilho(b, false)
	m:Destroy()
	if not ok then
		RS.lingua(b, nil)
		return
	end
	for i = 1, 5 do -- a lingua dispara
		RS.lingua(b, dist * i / 5)
		task.wait(0.03)
	end
	for _, j in vivos() do
		local rel = V3(j.r.Position.X - boca.X, 0, j.r.Position.Z - boca.Z)
		local ao_longo = rel:Dot(dir)
		local lado = (rel - dir * ao_longo).Magnitude
		if ao_longo >= -3 and ao_longo <= dist + 3 and lado <= A.largura / 2 + 2.5 then acerta(b, j.p, A.dano, true, "LINGUADA") end
	end
	task.wait(0.18)
	for i = 4, 0, -1 do
		RS.lingua(b, i > 0 and dist * i / 5 or nil)
		task.wait(0.03)
	end
	if b.token == token then RS.anima(b, "lingua", "repouso", 0.3, vivoToken(b, token)) end
end

local function ataqueSalto(b: any, alvo: any, token: number)
	local A = C.salto
	local ponto = V3(alvo.r.Position.X, b.piso + 0.4, alvo.r.Position.Z)
	local dentro = V3(ponto.X - arenaPos.X, 0, ponto.Z - arenaPos.Z)
	if dentro.Magnitude > ARENA.raio - A.raio * 0.5 then -- marca dentro do anel
		local q = dentro.Unit * (ARENA.raio - A.raio * 0.5)
		ponto = V3(arenaPos.X + q.X, ponto.Y, arenaPos.Z + q.Z)
	end
	local m = marcador(b, CF(ponto) * CFrame.Angles(0, 0, rad(90)), V3(0.2, A.raio * 2, A.raio * 2), Enum.PartType.Cylinder)
	RS.brilho(b, true)
	for _, j in vivos() do dmgRemote:FireClient(j.p, 0, "SAIA DA MARCA!", ponto + V3(0, 6, 0)) end
	task.spawn(RS.anima, b, "repouso", "agacha", telegrafo(b, A.telegrafo) * 0.9, vivoToken(b, token))
	local ok = espera(b, telegrafo(b, A.telegrafo), token)
	RS.brilho(b, false)
	if not ok then
		m:Destroy()
		return
	end
	RS.pose(b, "salto")
	local pousou = salta(b, V3(ponto.X, 0, ponto.Z), token, 18, 0.65)
	m:Destroy()
	if not pousou then return end
	RS.pose(b, "agacha")
	local acertou = false
	for _, j in vivos() do
		local v = V3(j.r.Position.X - ponto.X, 0, j.r.Position.Z - ponto.Z)
		if v.Magnitude <= A.raio and j.r.Position.Y - b.piso < 9 then
			acerta(b, j.p, A.dano, false, "SALTO")
			acertou = true
		end
	end
	local onda = marcador(b, CF(ponto) * CFrame.Angles(0, 0, rad(90)), V3(0.3, A.raio * 2.6, A.raio * 2.6), Enum.PartType.Cylinder, rgb(180, 240, 200))
	onda.Transparency = 0.7
	Debris:AddItem(onda, 0.3)
	if not acertou and b.token == token then
		-- errou: barriga exposta (dano x2) por um instante
		b.atordoadoAte = os.clock() + A.exposta
		for _, j in vivos() do dmgRemote:FireClient(j.p, 0, "BARRIGA EXPOSTA!", b.root.Position + V3(0, 12, 0)) end
		task.wait(A.exposta)
	else
		task.wait(0.35)
	end
	if b.token == token then RS.anima(b, "agacha", "repouso", 0.3, vivoToken(b, token)) end
end

local function ataqueBolhas(b: any, alvo: any, token: number)
	local A = C.bolhas
	local marcas: { Part } = {}
	local pontos: { Vector3 } = {}
	local base = V3(alvo.r.Position.X, b.piso + 0.4, alvo.r.Position.Z)
	for i = 1, A.quantidade do
		local off = i == 1 and V3(0, 0, 0) or V3(math.random(-A.espalha, A.espalha), 0, math.random(-A.espalha, A.espalha))
		local p = base + off
		local dentro = V3(p.X - arenaPos.X, 0, p.Z - arenaPos.Z)
		if dentro.Magnitude > ARENA.raio - 3 then
			local q = dentro.Unit * (ARENA.raio - 3)
			p = V3(arenaPos.X + q.X, p.Y, arenaPos.Z + q.Z)
		end
		table.insert(pontos, p)
		table.insert(marcas, marcador(b, CF(p) * CFrame.Angles(0, 0, rad(90)), V3(0.2, A.raio * 2, A.raio * 2), Enum.PartType.Cylinder, rgb(90, 200, 255)))
	end
	RS.brilho(b, true)
	for _, j in vivos() do dmgRemote:FireClient(j.p, 0, "BOLHAS!", b.root.Position + V3(0, 12, 0)) end
	task.spawn(RS.anima, b, "repouso", "coaxo", telegrafo(b, A.telegrafo) * 0.8, vivoToken(b, token))
	local ok = espera(b, telegrafo(b, A.telegrafo), token)
	RS.brilho(b, false)
	if not ok then
		for _, mk in marcas do mk:Destroy() end
		return
	end
	local atingidos: { [Player]: boolean } = {}
	for i, p in pontos do
		for _, j in vivos() do
			local v = V3(j.r.Position.X - p.X, 0, j.r.Position.Z - p.Z)
			if not atingidos[j.p] and v.Magnitude <= A.raio and j.r.Position.Y - b.piso < 10 then
				atingidos[j.p] = true
				acerta(b, j.p, A.dano, false, "BOLHA")
			end
		end
		marcas[i].Transparency = 0.2
		Debris:AddItem(marcas[i], 0.25)
	end
	task.wait(0.4)
	if b.token == token then RS.anima(b, "coaxo", "repouso", 0.3, vivoToken(b, token)) end
end

local function ataqueCoaxo(b: any, alvo: any, token: number)
	local A = C.coaxo
	local centro = V3(b.pos.X, b.piso + 0.4, b.pos.Z)
	local m = marcador(b, CF(centro) * CFrame.Angles(0, 0, rad(90)), V3(0.2, A.raio * 2, A.raio * 2), Enum.PartType.Cylinder)
	RS.brilho(b, true)
	for _, j in vivos() do dmgRemote:FireClient(j.p, 0, "AFASTE-SE DO COAXO!", b.root.Position + V3(0, 14, 0)) end
	task.spawn(RS.anima, b, "repouso", "coaxo", telegrafo(b, A.telegrafo) * 0.9, vivoToken(b, token))
	local ok = espera(b, telegrafo(b, A.telegrafo), token)
	RS.brilho(b, false)
	m:Destroy()
	if not ok then return end
	local onda = marcador(b, CF(centro) * CFrame.Angles(0, 0, rad(90)), V3(0.3, A.raio * 2, A.raio * 2), Enum.PartType.Cylinder, rgb(190, 245, 220))
	onda.Transparency = 0.6
	Debris:AddItem(onda, 0.35)
	for _, j in vivos() do
		local v = V3(j.r.Position.X - b.pos.X, 0, j.r.Position.Z - b.pos.Z)
		if v.Magnitude <= A.raio and j.r.Position.Y - b.piso < 10 then acerta(b, j.p, A.dano, false, "COAXO") end
	end
	task.wait(0.35)
	if b.token == token then RS.anima(b, "coaxo", "repouso", 0.35, vivoToken(b, token)) end
end

local ATAQUES = { lingua = ataqueLingua, salto = ataqueSalto, bolhas = ataqueBolhas, coaxo = ataqueCoaxo }

local function escolheAtaque(b: any, d: number, agora: number): string?
	local lista = {}
	if d >= 9 and d <= C.lingua.distancia and agora >= b.cd.lingua then table.insert(lista, "lingua") end
	if d >= 5 and d <= 62 and agora >= b.cd.salto then table.insert(lista, "salto") end
	if b.fase >= 2 and d >= 8 and agora >= b.cd.bolhas then table.insert(lista, "bolhas") end
	if b.fase >= 3 and d <= 36 and agora >= b.cd.coaxo then table.insert(lista, "coaxo") end
	if #lista == 0 then return nil end
	if table.find(lista, "coaxo") and math.random() < 0.5 then return "coaxo" end
	return lista[math.random(1, #lista)]
end

local function entraFase(b: any, nova: number)
	b.fase = nova
	b.token += 1 -- cancela ataque em curso
	b.atordoadoAte = os.clock() + C.muda_atordoa
	RS.brilho(b, false)
	RS.lingua(b, nil)
	RS.pose(b, "inflado")
	posChefe(b, b.pos, b.olhar, 0)
	avisaPerto("O Rei Sapo infla a gola e urra! Atordoado: aproveite!", true, true)
	for _, j in vivos() do dmgRemote:FireClient(j.p, 0, "GOLA INFLADA!", b.root.Position + V3(0, 14, 0)) end
end

local function premiar(b: any)
	local total = b.max
	local cand: { [Player]: number } = {}
	for pl, dano in b.dano do cand[pl] = dano end
	for _, j in vivos() do
		if cand[j.p] == nil then cand[j.p] = 0 end
	end
	for pl, dano in cand do
		local somaEsq = 0
		for _, mem in Squad.membros(pl) do somaEsq += b.dano[mem] or 0 end
		local presente = Util.distancia(pl, arenaPos) <= C.raio_desistir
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
			pl:SetAttribute("Cap4_ChefeDerrotado", true)
			msg(pl, primeira and ("Rei Sapo Cururu derrotado! +" .. C.premio_primeira.k .. " Conhecimento e Perolas. Mergulhe na Toca Submersa: a Engrenagem Mestra esta livre!")
				or "Rei Sapo Cururu derrotado de novo! Materiais recolhidos.", true, true)
			salvar(pl)
		elseif pl.Parent then
			msg(pl, "Rei Sapo derrotado, mas voce causou pouco dano para a recompensa.", false)
		end
	end
end

local function removeChefe(b: any, cooldown: number)
	b.ativo = false
	b.token += 1
	if b.model then b.model:Destroy() end
	if chefeViva == b then chefeViva = nil end
	for _, pl in Players:GetPlayers() do
		pl:SetAttribute("Cap4BossHp", nil)
		pl:SetAttribute("Cap4BossMax", nil)
		pl:SetAttribute("Cap4BossFase", nil)
	end
	proxChamada = os.clock() + cooldown
	task.delay(cooldown + 0.1, function()
		if arenaPrompt and not chefeViva then arenaPrompt.Enabled = true end
	end)
end

local function chefeMorreu(b: any)
	b.hp = 0
	b.token += 1
	RS.brilho(b, false)
	RS.lingua(b, nil)
	RS.pose(b, "repouso")
	posChefe(b, b.pos, b.olhar, 5, rad(-8))
	avisaPerto("O Rei Sapo Cururu tombou na lama. Voce venceu!", true, true)
	premiar(b)
	task.delay(3, function() removeChefe(b, C.recarga_arena) end)
end

-- dano ao chefe (ja validado por quem chama): fraqueza/resistencia e barriga exposta/atordoado x2
local function danoChefe(player: Player, tipo: string, dmg: number): boolean
	local b = chefeViva
	if not b or not b.ativo or b.hp <= 0 then return false end
	local rotulo = ""
	if table.find(C.fraqueza, tipo) then
		dmg *= player:GetAttribute("Adapt_faro") and Desc.EFEITOS.faro_mult_fraqueza or Desc.MULT_FRAQUEZA
		rotulo = "FRAQUEZA!"
		player:SetAttribute("Prog_fraqueza", (player:GetAttribute("Prog_fraqueza") or 0) + 1)
	elseif table.find(C.resiste, tipo) then
		dmg *= Desc.MULT_RESISTE
		rotulo = "RESISTE"
	end
	if player:GetAttribute("Adapt_garra") then dmg *= Desc.EFEITOS.garra_dano end
	local crit = b.atordoadoAte > os.clock()
	if crit then dmg *= 2 end
	dmg = math.max(1, math.floor(dmg + 0.5))
	b.hp = math.max(0, b.hp - dmg)
	b.dano[player] = (b.dano[player] or 0) + dmg
	dmgRemote:FireClient(player, dmg, crit and "CRITICO" or rotulo, b.root.Position + V3(0, 9, 0))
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
	if d > 30 or (num(limite) and d >= limite) then return false end
	return danoChefe(player, tipo, dmg)
end

local function flechaChefe(player: Player, a: any, b2: any, dmg: any): boolean
	local b = chefeViva
	if not b or not b.ativo or b.hp <= 0 or typeof(a) ~= "Vector3" or typeof(b2) ~= "Vector3" or not num(dmg) then return false end
	local seg = b2 - a
	local len2 = math.max(seg:Dot(seg), 1e-6)
	local t = math.clamp((b.root.Position - a):Dot(seg) / len2, 0, 1)
	if (a + seg * t - b.root.Position).Magnitude <= 14 then return danoChefe(player, Tiers.ARCO.tipo, dmg) end
	return false
end

local function alvoMaisPerto(b: any)
	local melhor, md = nil, ARENA.raio + 40
	for _, j in vivos() do
		local d = (j.r.Position - b.root.Position).Magnitude
		if d < md then melhor, md = j, d end
	end
	return melhor, md
end

local function atualizaHud(b: any)
	local frac = math.floor(b.hp / b.max * 1000 + 0.5) / 1000
	for _, pl in Players:GetPlayers() do
		local r = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
		local perto = r and (r.Position - arenaPos).Magnitude <= C.raio_desistir + 20
		pl:SetAttribute("Cap4BossHp", perto and frac or nil)
		pl:SetAttribute("Cap4BossMax", perto and b.max or nil)
		pl:SetAttribute("Cap4BossFase", perto and b.fase or nil)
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
				avisaPerto("O Rei Sapo Cururu mergulhou de volta na Poca.", false)
				removeChefe(b, 5)
				return
			end
		else
			semAlvo = 0
		end
		if alvo and not b.ocupado and agora >= b.atordoadoAte and agora >= b.ataqueAte then
			local escolha = escolheAtaque(b, d, agora)
			if escolha then
				b.cd[escolha] = agora + C[escolha].recarga
				b.ocupado = true
				b.token += 1
				local token = b.token
				task.spawn(function()
					local ok, err = pcall(ATAQUES[escolha], b, alvo, token)
					if not ok then warn("[Quintal] ReiSapo " .. escolha .. ": " .. tostring(err)) end
					RS.brilho(b, false)
					RS.lingua(b, nil)
					b.ocupado = false
					b.ataqueAte = os.clock() + 1.0 / C.fases[b.fase].vel
				end)
			elseif d > 18 then
				-- sem ataque disponivel e longe: pula em direcao ao alvo (5 a 18 studs por pulo)
				b.ocupado = true
				b.token += 1
				local token = b.token
				task.spawn(function()
					local v = V3(alvo.r.Position.X - b.pos.X, 0, alvo.r.Position.Z - b.pos.Z)
					local passo = math.min(18 * C.fases[b.fase].vel, v.Magnitude - 12)
					if passo > 3 then
						RS.pose(b, "agacha")
						task.wait(0.18)
						RS.pose(b, "salto")
						pcall(salta, b, b.pos + v.Unit * passo, token, 6, 0.5)
						RS.pose(b, "repouso")
					end
					b.ocupado = false
				end)
			end
		end
		if alvo and not b.ocupado then
			local v = V3(alvo.r.Position.X - b.pos.X, 0, alvo.r.Position.Z - b.pos.Z)
			if v.Magnitude > 0.1 then posChefe(b, b.pos, v) end
		end
		if not b.ocupado and agora >= b.atordoadoAte then RS.idle(b, agora, false, b.fase >= 3) end
	end
end

local function chamar(player: Player)
	local c = estado[player]
	if not c or chefeViva then return end
	if os.clock() < proxChamada then
		msg(player, "O Rei Sapo ainda esta se recuperando. Volte em instantes.", false)
		return
	end
	if Util.distancia(player, arenaPos) > 30 then return end
	if not c.marcos.toca then
		msg(player, "Os nenufares tremem... mas voce ainda nao sabe a quem chamar. Abra o Bau da Toca Submersa primeiro.", false, true)
		return
	end
	local tf, ta = Defesa.tierFerramenta(player), Defesa.tierArmadura(player)
	if tf < 3 or ta < 3 then
		msg(player, "Sem preparo (ferramenta Tier " .. tf .. ", armadura Tier " .. ta .. "). Voce precisa de Tier 3 em ambas: Machado de Pedra Dura/Lanca de Quitina e Armadura do Louva.", false, true)
		return
	end
	local r, h = raizDe(player)
	if not r or not h then return end
	atualizaFiltro()
	local piso = chaoPlano(arenaPos.X, arenaPos.Z) or ARENA.y_padrao
	local b: any = RS.monta(V3(arenaPos.X, piso + RS.ALT, arenaPos.Z + 16))
	b.ativo, b.hp, b.max, b.fase = true, C.hp, C.hp, 1
	b.token, b.dano, b.cd = 0, {}, { lingua = 0, salto = 0, bolhas = 0, coaxo = 0 }
	b.atordoadoAte, b.ocupado, b.ataqueAte = 0, false, os.clock() + 3
	b.piso, b.pos, b.olhar = piso, V3(arenaPos.X, 0, arenaPos.Z + 16), V3(0, 0, -1)
	chefeViva = b
	if arenaPrompt then arenaPrompt.Enabled = false end
	local cr = workspace:FindFirstChild("Criaturas")
	b.model.Parent = cr or workspace
	posChefe(b, b.pos, b.olhar)
	avisaPerto("O Rei Sapo Cururu emerge da lama! Todo golpe brilha antes de acertar. Machado e faca cortam sua pele; aparar/escudo na hora certa.", false, true)
	task.spawn(laco, b)
end

-- ===== objetivo guiado (seta do HUD: Capitulo2.server le Cap4Alvo) =====
local function atualizaAlvo(player: Player)
	local step = player:GetAttribute("QuestStep") or 1
	local I = Dados.PASSO_INICIO
	local pos, nome = nil, nil
	-- QG-024: passos 35-40 usam a seta da missao (Guia), que aponta o material/bicho que falta
	if step == I + 6 or step == I + 8 then
		pos, nome = V3(tocaPos.X, 0, tocaPos.Z), "Toca Submersa"
	elseif step == I + 7 then
		pos, nome = V3(arenaPos.X, 0, arenaPos.Z), "Arena do Nenufar"
	end
	if player:GetAttribute("Cap4Alvo") ~= pos then player:SetAttribute("Cap4Alvo", pos) end
	if player:GetAttribute("Cap4AlvoNome") ~= nome then player:SetAttribute("Cap4AlvoNome", nome) end
end

local function entrou(player: Player)
	task.spawn(carregar, player)
	task.spawn(injetaCliente, player)
end
Players.PlayerAdded:Connect(entrou)
for _, p in Players:GetPlayers() do task.spawn(entrou, p) end
Players.PlayerRemoving:Connect(function(player)
	estado[player], avisoLodo[player] = nil, nil
end)

task.spawn(function()
	while true do
		task.wait(1)
		for _, player in Players:GetPlayers() do
			if estado[player] then atualizaAlvo(player) end
		end
	end
end)

-- mergulho: laco proprio (0.25 s) dentro do modulo
task.spawn(Mergulho.iniciar, { estado = estado, msg = msg })

-- ===== mundo (espera o quintal existir) =====
task.spawn(function()
	local quintal = workspace:WaitForChild("Quintal", 60)
	if quintal then quintal:WaitForChild("LataInterior", 90) end
	task.wait(10) -- recursos, marcos e capitulo 3 assentam primeiro
	atualizaFiltro()
	local a = achaArena()
	if a then arenaPos = a else warn("[Quintal] Capitulo4: sem chao plano para a arena; usando o centro previsto") arenaPos = V3(arenaPos.X, Util.chao(arenaPos.X, arenaPos.Z), arenaPos.Z) end
	montaToca()
	montaLodo()
	local prompt = montaArena(arenaPos.Y)
	prompt.Triggered:Connect(chamar)
	local nos = espalhaNos()
	task.spawn(lacoLodo)
	task.spawn(mantemPopulacao)
	print(string.format("[Quintal] QG-018 capitulo 4: toca (%.0f,%.0f,%.0f) arena (%.0f,%.0f) %d lodos %d nos do leito", tocaPos.X, tocaPos.Y, tocaPos.Z, arenaPos.X, arenaPos.Z, #lodos, nos))
end)

local api = Instance.new("BindableFunction")
api.Name = "ChefeAPI4"
api.Parent = ServerStorage
api.OnInvoke = function(cmd, player, a, b, c)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false end
	if cmd == "golpe" then return golpeChefe(player, a, b, c) end -- (player, tipo, dmg, limite)
	if cmd == "flecha" then return flechaChefe(player, a, b, c) end -- (player, a, b, dmg)
	return false
end
