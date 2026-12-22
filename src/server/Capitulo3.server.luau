-- QG-017 Capitulo 3 (Horta): Canteiro Selvagem (area perigosa: espinheiros + lagartas bravas), Espantalho Torto (marco),
-- recursos que dependem de tier (Pedra Dura T2, Caule Grosso T3), arena e chefe Louva-a-Deus (corpo em LouvaCorpo.luau),
-- e persistencia de Has_* (tiers) em data.cap3 (SaveService v5). Servidor valida tudo; o cliente (Cap3Cliente, injetado por
-- Armas.server) so le atributos (Cap3BossHp/Max/Fase, TierFerramenta/TierArmadura) e os remotes Cap3Msg/Cap3Fx.
-- Dano ao chefe chega por ServerStorage.ChefeAPI3 (golpe/flecha), chamada por Combat.server e Armas.server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Debris = game:GetService("Debris")

local SaveService = require(script.Parent.SaveService)
local Squad = require(script.Parent.SquadService)
local LC = require(script.Parent.LouvaCorpo)
local Util = require(ReplicatedStorage.Shared.Systems.Util)
local Defesa = require(ReplicatedStorage.Shared.Systems.Defesa)
local Desc = require(ReplicatedStorage.Shared.Data.Descobertas)
local Dados = require(ReplicatedStorage.Shared.Data.Capitulo3)
local Tiers = require(ReplicatedStorage.Shared.Data.Tiers)
local Recipes = require(ReplicatedStorage.Shared.Data.Recipes)
local Biomas = require(ReplicatedStorage.Shared.Data.Biomas)

local V3, CF, rgb, rad = Vector3.new, CFrame.new, Color3.fromRGB, math.rad
local Mat = Enum.Material
local C, CANT, ARENA, MARCO = Dados.CHEFE, Dados.CANTEIRO, Dados.ARENA, Dados.MARCO
local RAIO_ESQUADRAO = 90

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local msgRemote = remotes:WaitForChild("Cap3Msg", 30) -- criado por Armas.server
local dmgRemote = remotes:WaitForChild("DamageNumber", 30) -- criado por Combat.server

local pasta = Instance.new("Folder")
pasta.Name = "Capitulo3"
pasta.Parent = workspace

local estado: { [Player]: any } = {} -- player -> data.cap3 (tabela viva do save)
local arenaPos: Vector3 = V3(Biomas.porId.Horta.x - 85, 0, Biomas.porId.Horta.z)
local canteiroPos: Vector3 = V3(Biomas.porId.Horta.x, 0, Biomas.porId.Horta.z + 95)
local marcoPos: Vector3? = nil
local arenaPrompt: ProximityPrompt? = nil
local chefeViva: any = nil
local proxChamada = 0
local espinhos: { { pos: Vector3 } } = {}
local lagartas: { Model } = {}
local adds: { Model } = {}

-- ===== utilitarios =====
local function num(v: any): boolean
	return typeof(v) == "number" and v == v and math.abs(v) < 1e6
end

local function msg(player: Player, texto: string, ok: boolean?, grande: boolean?)
	if msgRemote then msgRemote:FireClient(player, texto, ok ~= false, grande == true) end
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
	for _, nome in { "Criaturas", "Verticalidade", "RochasGrandes", "BasesJogadores", "Base", "Capitulo2", "Flechas" } do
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

-- acha chao plano a partir do centro da Horta: angulo e raios preferidos; raioLivre = quanto em volta precisa estar nivelado
local function achaPlano(ang: number, raios: { number }, raioLivre: number): Vector3?
	local horta = Biomas.porId.Horta
	for _, raio in raios do
		for k = 0, 11 do
			local a = ang + (k % 2 == 0 and 1 or -1) * math.ceil(k / 2) * rad(14)
			local x, z = horta.x + math.cos(a) * raio, horta.z + math.sin(a) * raio
			local y = chaoPlano(x, z)
			if y then
				local ok = true
				for _, o in { V3(raioLivre, 0, 0), V3(-raioLivre, 0, 0), V3(0, 0, raioLivre), V3(0, 0, -raioLivre) } do
					local y2 = chaoPlano(x + o.X, z + o.Z)
					if not y2 or math.abs(y2 - y) > 5 then ok = false break end
				end
				if ok then return V3(x, y, z) end
			end
		end
	end
	return nil
end

local function etiqueta(pai: Instance, texto: string, cor: Color3, alt: number, dist: number)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(240, 28)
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

-- ===== persistencia: Has_* (ferramentas, armas, armaduras) em data.cap3.has =====
local CONHECIDOS: { [string]: boolean } = {}
for _, r in Recipes do CONHECIDOS[r.id] = true end
for id in Desc.RECEITAS do CONHECIDOS[id] = true end
for id in Tiers.FERRAMENTAS do CONHECIDOS[id] = true end
for id in Tiers.ARMADURAS do CONHECIDOS[id] = true end

local function observaHas(player: Player)
	local pendente = false
	for id in CONHECIDOS do
		player:GetAttributeChangedSignal("Has_" .. id):Connect(function()
			local c = estado[player]
			if not c then return end
			c.has[id] = player:GetAttribute("Has_" .. id) == true or nil
			if not pendente then
				pendente = true
				task.delay(2, function()
					pendente = false
					if player.Parent then salvar(player) end
				end)
			end
		end)
	end
end

local function carregar(player: Player)
	local t0 = os.clock()
	while not SaveService.cache[player] and player.Parent and os.clock() - t0 < 20 do task.wait(0.25) end
	local data = SaveService.cache[player]
	if not data or not player.Parent then return end
	if type(data.cap3) ~= "table" then data.cap3 = {} end
	local c = data.cap3
	if type(c.has) ~= "table" then c.has = {} end
	if type(c.marcos) ~= "table" then c.marcos = {} end
	for id in c.has do
		if not CONHECIDOS[id] then c.has[id] = nil end
	end
	for id in c.marcos do
		if id ~= MARCO.id then c.marcos[id] = nil end
	end
	c.chefe = (num(c.chefe) and c.chefe >= 0) and math.floor(c.chefe) or 0
	c.xpPasso = (num(c.xpPasso) and c.xpPasso >= 0) and math.floor(c.xpPasso) or 0
	estado[player] = c
	for id in c.has do player:SetAttribute("Has_" .. id, true) end -- Equip/Armas/Descobertas entregam as ferramentas pelo evento
	if c.marcos[MARCO.id] then player:SetAttribute("Cap3_Marco_" .. MARCO.id, true) end
	if c.chefe > 0 then player:SetAttribute("Cap3_ChefeDerrotado", true) end
	observaHas(player)
	player:SetAttribute("Cap3Pronto", true)
end

-- ===== recursos que dependem de tier =====
local function visualPedraDura(m: Model, pos: Vector3)
	local rng = Random.new(math.floor(pos.X * 7 + pos.Z * 3))
	local cores = { rgb(70, 78, 98), rgb(88, 94, 112), rgb(58, 64, 84) }
	for i = 1, 3 do
		local a = rng:NextNumber(0, math.pi * 2)
		local s = rng:NextNumber(3.2, 5.4)
		Util.parte(m, V3(s, s * 1.1, s * 0.9), CF(pos + V3(math.cos(a) * 1.6, s * 0.4, math.sin(a) * 1.6)) * CFrame.Angles(rad(rng:NextNumber(-20, 20)), rng:NextNumber(0, 6.28), rad(rng:NextNumber(-20, 20))), cores[i], Mat.Slate, "Bloco", { sombra = true })
	end
	local veio = Util.parte(m, V3(0.5, 3.4, 0.5), CF(pos + V3(0, 2.8, 0)) * CFrame.Angles(0, 0, rad(18)), rgb(90, 220, 230), Mat.Neon, "Veio", { collide = false })
	Util.faisca(veio, rgb(160, 240, 250), 2, 0.8)
end

local function visualCaule(m: Model, pos: Vector3)
	Util.cilindro(m, pos, pos + V3(0, 11, 0), 2.8, rgb(86, 160, 58), Mat.Grass, "Caule", false)
	for i = 1, 3 do
		Util.disco(m, pos + V3(0, 2.5 + i * 2.6, 0), 3.6, 0.5, rgb(64, 130, 46), Mat.Grass, "No", false)
	end
	for i = 0, 3 do
		local a = i * math.pi / 2 + 0.4
		Util.parte(m, V3(5.2, 0.3, 2.4), CF(pos + V3(math.cos(a) * 3.2, 9 + (i % 2), math.sin(a) * 3.2)) * CFrame.Angles(0, -a, rad(-16)), rgb(98, 176, 64), Mat.Grass, "Folha", { collide = false })
	end
end

local function criaNo(item: string, pos: Vector3)
	local def = Tiers.RECURSOS[item]
	local modelo = Util.ponto({
		pos = pos, pai = pasta, nome = def.nome, acao = item == "pedra_dura" and "Quebrar" or "Cortar", objeto = def.nome .. " (Tier " .. def.tier .. ")",
		dist = 14, hold = 1.1, respawn = def.respawn, altPrompt = 3,
		visual = item == "pedra_dura" and visualPedraDura or visualCaule,
		usar = function(player: Player): boolean
			local t = Defesa.tierFerramenta(player)
			if t < def.tier then
				msg(player, def.nome .. " exige ferramenta Tier " .. def.tier .. " (" .. def.ferramenta .. "). Voce tem Tier " .. t .. ". Veja o Caderno (M).", false, true)
				return false
			end
			dar(player, item, math.random(def.quantidade[1], def.quantidade[2]))
			return true
		end,
	})
	modelo:SetAttribute("Item", item) -- QG-024: seta da missao
end

local function espalhaNos()
	local rng = Random.new(1717)
	local ov = OverlapParams.new()
	ov.FilterDescendantsInstances = { pasta }
	ov.FilterType = Enum.RaycastFilterType.Exclude
	local B = Biomas.porId
	-- {item, cx, cz, rmin, rmax, quantidade}
	local focos = {
		{ "pedra_dura", canteiroPos.X, canteiroPos.Z, CANT.raio + 6, CANT.raio + 50, CANT.pedra_nos },
		{ "pedra_dura", B.Areal.x - 5, B.Areal.z + 30, 25, 100, 3 },
		{ "pedra_dura", B.Calcada.x, B.Calcada.z - 40, 25, 90, 3 },
		{ "caule_grosso", canteiroPos.X, canteiroPos.Z, 8, CANT.raio - 6, CANT.caule_nos },
		{ "caule_grosso", B.Horta.x, B.Horta.z, 40, 110, 3 },
	}
	local feitos = 0
	for _, f in focos do
		for _ = 1, f[6] do
			for _ = 1, 24 do
				local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(f[4], f[5])
				local x, z = f[2] + math.cos(a) * d, f[3] + math.sin(a) * d
				local y = chaoPlano(x, z)
				if y and #workspace:GetPartBoundsInRadius(V3(x, y + 4, z), 5, ov) == 0 then
					criaNo(f[1], V3(x, y, z))
					feitos += 1
					break
				end
			end
		end
	end
	return feitos
end

-- ===== Canteiro Selvagem: espinheiros e lagartas bravas =====
local function montaEspinheiro(pos: Vector3)
	local m = Instance.new("Model")
	m.Name = "Espinheiro"
	m.Parent = pasta
	Util.disco(m, pos + V3(0, 0.15, 0), CANT.espinho_raio * 2, 0.2, rgb(210, 70, 60), Mat.Neon, "Aviso", false).Transparency = 0.8 -- area de dano legivel
	local rng = Random.new(math.floor(pos.X * 13 + pos.Z))
	for i = 1, 7 do
		local a = i / 7 * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
		local topo = pos + V3(math.cos(a) * 2.2, rng:NextNumber(3.5, 5.5), math.sin(a) * 2.2)
		Util.cilindro(m, pos + V3(math.cos(a) * 0.6, 0.2, math.sin(a) * 0.6), topo, 0.7, rgb(58, 92, 40), Mat.Wood, "Galho", false)
		Util.bola(m, topo, 0.9, rgb(210, 50, 50), Mat.SmoothPlastic, "Ponta", false)
	end
	Util.cilindro(m, pos, pos + V3(0, 3, 0), 1.5, rgb(46, 76, 34), Mat.Wood, "Tronco", false)
end

local function montaCanteiro()
	local rng = Random.new(2024)
	for i = 1, CANT.espinhos do
		for _ = 1, 8 do
			local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(14, CANT.raio - 6)
			local x, z = canteiroPos.X + math.cos(a) * d, canteiroPos.Z + math.sin(a) * d
			local y = chaoPlano(x, z)
			-- nao em cima do marco/arena: espinho so em chao plano livre
			if y and (not marcoPos or (V3(x, 0, z) - V3(marcoPos.X, 0, marcoPos.Z)).Magnitude > 14) then
				local p = V3(x, y, z)
				montaEspinheiro(p)
				table.insert(espinhos, { pos = p })
				break
			end
		end
	end
	-- limite do canteiro: estacas de graveto com fita vermelha
	local n = 18
	for i = 1, n do
		local a = i / n * math.pi * 2
		local x, z = canteiroPos.X + math.cos(a) * (CANT.raio + 2), canteiroPos.Z + math.sin(a) * (CANT.raio + 2)
		local y = chaoPlano(x, z)
		if y then
			Util.cilindro(pasta, V3(x, y, z), V3(x, y + 7, z), 0.9, rgb(130, 96, 60), Mat.Wood, "Estaca", false)
			Util.parte(pasta, V3(0.2, 1.8, 1.4), CF(V3(x, y + 6.2, z)) * CFrame.Angles(0, a, rad(10)), rgb(210, 70, 60), Mat.Fabric, "Fita", { collide = false })
		end
	end
end

local avisoEspinho: { [Player]: number } = {}
-- laco de 1s: espinhos feririam quem nao tem Armadura de Quitina; so roda com jogador por perto do canteiro
local function lacoEspinhos()
	while true do
		task.wait(Dados.CANTEIRO.espinho_intervalo)
		if #espinhos > 0 then
			for _, pl in Players:GetPlayers() do
				local r, h = raizDe(pl)
				if r and h and (V3(r.Position.X, 0, r.Position.Z) - V3(canteiroPos.X, 0, canteiroPos.Z)).Magnitude <= CANT.raio + CANT.espinho_raio + 8 then
					local imune = Defesa.imuneEspinho(pl)
					for _, e in espinhos do
						local dx, dz = r.Position.X - e.pos.X, r.Position.Z - e.pos.Z
						if dx * dx + dz * dz <= CANT.espinho_raio ^ 2 and math.abs(r.Position.Y - e.pos.Y) < 6 then
							if not imune then
								h:TakeDamage(CANT.espinho_dano)
								dmgRemote:FireClient(pl, CANT.espinho_dano, "ESPINHOS", r.Position)
								if os.clock() - (avisoEspinho[pl] or 0) > 15 then
									avisoEspinho[pl] = os.clock()
									msg(pl, "Espinheiros ferem! A Armadura de Quitina (Tier 2) protege. Saia da area vermelha.", false)
								end
							end
							break
						end
					end
				end
			end
		end
	end
end

local function limpaLista(lista: { Model })
	for i = #lista, 1, -1 do
		if not lista[i].Parent then table.remove(lista, i) end
	end
end

local function spawnLagarta(centro: Vector3, raio: number, lista: { Model }): Model?
	local api = ServerStorage:FindFirstChild("CriaturasAPI")
	if not api then return nil end
	for _ = 1, 6 do
		local a, d = math.random() * math.pi * 2, 10 + math.random() * raio
		local x, z = centro.X + math.cos(a) * d, centro.Z + math.sin(a) * d
		if chaoPlano(x, z) then
			local m = api:Invoke("spawn", { x = x, z = z, variante = CANT.variante, home = V3(x, centro.Y + 2.4, z) })
			if typeof(m) == "Instance" then
				table.insert(lista, m)
				return m
			end
		end
	end
	return nil
end

local function removeLista(lista: { Model })
	local api = ServerStorage:FindFirstChild("CriaturasAPI")
	for _, m in lista do
		if m.Parent and api then api:Invoke("remover", m) end
	end
	table.clear(lista)
end

local function lacoLagartas()
	local semJogador = 0
	while true do
		task.wait(CANT.reaparece)
		local perto = false
		for _, pl in Players:GetPlayers() do
			if Util.distancia(pl, canteiroPos) <= CANT.longe then perto = true break end
		end
		if perto then
			semJogador = 0
			limpaLista(lagartas)
			while #lagartas < CANT.lagartas do
				if not spawnLagarta(canteiroPos, CANT.raio - 10, lagartas) then break end
			end
		else
			semJogador += CANT.reaparece
			if semJogador >= 60 and #lagartas > 0 then removeLista(lagartas) end
		end
	end
end

-- ===== marco: Espantalho Torto =====
local function montaMarco(pos: Vector3)
	local m = Instance.new("Model")
	m.Name = "Marco: " .. MARCO.nome
	m:SetAttribute("Marco", MARCO.id)
	m.Parent = pasta
	Util.disco(m, pos + V3(0.5, 0.5, 0), 9, 1, rgb(112, 104, 96), Mat.Slate, "Base", true)
	Util.cilindro(m, pos + V3(0, 1, 0), pos + V3(0, 12, 0), 1.6, rgb(140, 102, 64), Mat.Wood, "Poste", true)
	Util.cilindro(m, pos + V3(-6.5, 9, 0), pos + V3(6.5, 9.8, 0), 1.1, rgb(140, 102, 64), Mat.Wood, "Braco", false)
	Util.bola(m, pos + V3(0, 13.4, 0), 3.8, rgb(214, 190, 130), Mat.Fabric, "Cabeca", false)
	Util.disco(m, pos + V3(0, 15.4, 0), 6.4, 0.5, rgb(120, 86, 54), Mat.Wood, "Chapeu", false)
	Util.cilindro(m, pos + V3(0, 15.6, 0), pos + V3(0.6, 18.4, 0), 2.6, rgb(120, 86, 54), Mat.Wood, "Copa", false)
	Util.parte(m, V3(0.5, 5, 3.4), CF(pos + V3(0, 6, 0.8)), rgb(176, 70, 60), Mat.Fabric, "Trapo", { collide = false })
	local chama = Util.bola(m, pos + V3(0, 20.5, 0), 3.2, MARCO.cor, Mat.Neon, "Chama", false)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Shadows = MARCO.cor, 28, 1.3, false
	luz.Parent = chama
	Util.faisca(chama, MARCO.cor, 5, 1)
	local feixe = Util.cilindro(m, pos + V3(0, 22, 0), pos + V3(0, 110, 0), 1.5, MARCO.cor, Mat.Neon, "Feixe", false)
	feixe.Transparency = 0.7
	local ancora = Util.parte(m, V3(2, 2, 2), CF(pos + V3(0, 4, 0)), Color3.new(1, 1, 1), nil, "Anchor", { transparency = 1, collide = false })
	m.PrimaryPart = ancora
	etiqueta(ancora, "Marco: " .. MARCO.nome, MARCO.cor, 17, 180)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Registrar marco"
	prompt.ObjectText = MARCO.nome
	prompt.HoldDuration = 0.6
	prompt.MaxActivationDistance = MARCO.raio_registro
	prompt.RequiresLineOfSight = false
	prompt.Parent = ancora
	local function registra(player: Player, dividido: boolean): boolean
		local c = estado[player]
		if not c or c.marcos[MARCO.id] then return false end
		c.marcos[MARCO.id] = true
		player:SetAttribute("Cap3_Marco_" .. MARCO.id, true)
		darK(player, MARCO.k)
		msg(player, MARCO.nome .. " registrado" .. (dividido and " pelo esquadrao" or "") .. " (+" .. MARCO.k .. " Conhecimento). " .. MARCO.pista .. " Derrote 3 Lagartas Bravas e depois chame o Louva-a-Deus na arena.", true, true)
		salvar(player)
		return true
	end
	prompt.Triggered:Connect(function(player)
		if not estado[player] or Util.distancia(player, pos) > MARCO.raio_registro + 10 then return end
		if not registra(player, false) then
			msg(player, "Voce ja registrou o " .. MARCO.nome .. ".", false)
			return
		end
		for _, mem in Squad.membros(player) do
			if mem ~= player and Util.distancia(mem, pos) <= RAIO_ESQUADRAO then registra(mem, true) end
		end
	end)
end

-- ===== arena e chefe =====
local function montaArena(piso: number)
	local m = Instance.new("Model")
	m.Name = "Canteiro do Louva"
	m.Parent = pasta
	local p = V3(arenaPos.X, piso, arenaPos.Z)
	-- anel de pedras: mostra o limite da luta (vaos largos: da pra fugir a pe)
	local rng = Random.new(777)
	for i = 1, 16 do
		local a = i / 16 * math.pi * 2
		local x, z = p.X + math.cos(a) * (ARENA.raio - 4), p.Z + math.sin(a) * (ARENA.raio - 4)
		local y = chaoPlano(x, z) or piso
		Util.parte(m, V3(rng:NextNumber(5, 8), rng:NextNumber(3, 5), rng:NextNumber(5, 8)), CF(V3(x, y + 1, z)) * CFrame.Angles(rad(rng:NextNumber(-8, 8)), rng:NextNumber(0, 6.28), rad(rng:NextNumber(-8, 8))), rgb(124, 120, 112), Mat.Rock, "Pedra", { sombra = true })
	end
	Util.disco(m, p + V3(0, 0.6, 0), 11, 1.2, rgb(110, 104, 96), Mat.Slate, "Pedestal", true)
	local brasa = Util.bola(m, p + V3(0, 2.4, 0), 2, rgb(120, 230, 110), Mat.Neon, "Broto", false)
	Util.faisca(brasa, rgb(170, 250, 150), 4, 0.9)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Shadows = rgb(120, 230, 110), 22, 1.1, false
	luz.Parent = brasa
	local ancora = Util.parte(m, V3(2, 2, 2), CF(p + V3(0, 5, 0)), Color3.new(1, 1, 1), nil, "Anchor", { transparency = 1, collide = false })
	m.PrimaryPart = ancora
	etiqueta(ancora, "Canteiro do Louva-a-Deus", rgb(170, 250, 150), 6, 170)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Chamar o Louva-a-Deus"
	prompt.ObjectText = "Arena (exige Tier 2 e o Espantalho)"
	prompt.HoldDuration = 1.4
	prompt.MaxActivationDistance = 16
	prompt.RequiresLineOfSight = false
	prompt.Parent = ancora
	arenaPrompt = prompt
	return prompt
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
	local p = V3(pos.X, b.piso + LC.ALT - (desceY or 0), pos.Z)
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
		dmgRemote:FireClient(alvo, 0, est == "perfeito" and "BLOQUEIO PERFEITO!" or "PARRY! ATORDOADO", b.root.Position + V3(0, 8, 0))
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

local function ataqueFoices(b: any, alvo: any, token: number)
	local A = C.foices
	local frente = b.olhar
	local base = V3(b.pos.X, b.piso + 0.4, b.pos.Z)
	local m = marcador(b, CFrame.lookAt(base + frente * (A.alcance / 2), base + frente * A.alcance), V3(A.alcance * 1.1, 0.2, A.alcance))
	LC.brilho(b, true)
	task.spawn(LC.anima, b, "repouso", "alto", telegrafo(b, A.telegrafo) * 0.9, vivoToken(b, token))
	local ok = espera(b, telegrafo(b, A.telegrafo), token)
	LC.brilho(b, false)
	m:Destroy()
	if not ok then return end
	LC.anima(b, "alto", "golpe", 0.12, vivoToken(b, token))
	for _, j in vivos() do
		local v = V3(j.r.Position.X - b.pos.X, 0, j.r.Position.Z - b.pos.Z)
		if v.Magnitude <= A.alcance + 2 and (v.Magnitude < 4 or v.Unit:Dot(frente) > 0.5) then acerta(b, j.p, A.dano, true, "FOICE") end
	end
	task.wait(0.2)
	if b.token == token then LC.anima(b, "golpe", "repouso", 0.3, vivoToken(b, token)) end
end

local function ataqueEstocada(b: any, alvo: any, token: number)
	local A = C.estocada
	local de = b.pos
	local dir = V3(alvo.r.Position.X - de.X, 0, alvo.r.Position.Z - de.Z)
	if dir.Magnitude < 1 then dir = b.olhar end
	dir = dir.Unit
	local dist = math.min(A.distancia, math.max(16, (V3(alvo.r.Position.X, 0, alvo.r.Position.Z) - de).Magnitude + 8))
	local centro = V3(de.X, b.piso + 0.4, de.Z) + dir * (dist / 2)
	local m = marcador(b, CFrame.lookAt(centro, centro + dir), V3(A.largura, 0.2, dist))
	LC.brilho(b, true)
	posChefe(b, de, dir, 1.6)
	task.spawn(LC.anima, b, "repouso", "alto", telegrafo(b, A.telegrafo) * 0.9, vivoToken(b, token))
	local ok = espera(b, telegrafo(b, A.telegrafo), token)
	LC.brilho(b, false)
	if not ok then
		m:Destroy()
		return
	end
	LC.pose(b, "estocada")
	local fim = de + dir * dist
	for i = 1, 7 do
		posChefe(b, de:Lerp(fim, i / 7), dir, 0, rad(-4))
		task.wait(0.05)
		if b.token ~= token then
			m:Destroy()
			return
		end
	end
	m:Destroy()
	local acertou = false
	for _, j in vivos() do
		local rel = V3(j.r.Position.X - de.X, 0, j.r.Position.Z - de.Z)
		local ao_longo = rel:Dot(dir)
		local lado = (rel - dir * ao_longo).Magnitude
		if ao_longo >= -4 and ao_longo <= dist + 6 and lado <= A.largura / 2 + 3 then
			acerta(b, j.p, A.dano, true, "ESTOCADA")
			acertou = true
		end
	end
	if not acertou and b.token == token then
		-- errou: cabeca exposta (dano x2) por um instante; flechas na cabeca doem ainda mais
		b.atordoadoAte = os.clock() + A.exposta
		for _, j in vivos() do dmgRemote:FireClient(j.p, 0, "CABECA EXPOSTA!", b.root.Position + V3(0, 14, 0)) end
		task.wait(A.exposta)
	else
		task.wait(0.3)
	end
	if b.token == token then
		posChefe(b, b.pos, dir)
		LC.anima(b, "estocada", "repouso", 0.3, vivoToken(b, token))
	end
end

local function ataqueEmboscada(b: any, alvo: any, token: number)
	local A = C.emboscada
	LC.camufla(b, true)
	for _, j in vivos() do dmgRemote:FireClient(j.p, 0, "SUMIU...", b.root.Position + V3(0, 10, 0)) end
	if not espera(b, 0.6, token) then
		LC.camufla(b, false)
		return
	end
	local ponto = V3(alvo.r.Position.X, b.piso + 0.4, alvo.r.Position.Z)
	local m = marcador(b, CF(ponto) * CFrame.Angles(0, 0, rad(90)), V3(0.2, A.raio * 2, A.raio * 2), Enum.PartType.Cylinder)
	for _, j in vivos() do dmgRemote:FireClient(j.p, 0, "SAIA DA MARCA!", ponto + V3(0, 6, 0)) end
	local ok = espera(b, telegrafo(b, A.telegrafo) - 0.6, token)
	m:Destroy()
	if not ok then
		LC.camufla(b, false)
		return
	end
	local olhar = V3(alvo.r.Position.X - b.pos.X, 0, alvo.r.Position.Z - b.pos.Z)
	posChefe(b, ponto, olhar, 0)
	LC.camufla(b, false)
	LC.pose(b, "alto")
	LC.anima(b, "alto", "golpe", 0.1, vivoToken(b, token))
	for _, j in vivos() do
		local v = V3(j.r.Position.X - ponto.X, 0, j.r.Position.Z - ponto.Z)
		if v.Magnitude <= A.raio and j.r.Position.Y - b.piso < 8 then acerta(b, j.p, A.dano, false, "EMBOSCADA") end
	end
	task.wait(0.4)
	if b.token == token then LC.anima(b, "golpe", "repouso", 0.3, vivoToken(b, token)) end
end

local function ataqueCiclone(b: any, alvo: any, token: number)
	local A = C.ciclone
	local centro = V3(b.pos.X, b.piso + 0.4, b.pos.Z)
	local m = marcador(b, CF(centro) * CFrame.Angles(0, 0, rad(90)), V3(0.2, A.raio * 2, A.raio * 2), Enum.PartType.Cylinder)
	LC.brilho(b, true)
	for _, j in vivos() do dmgRemote:FireClient(j.p, 0, "SAIA DO ANEL!", b.root.Position + V3(0, 14, 0)) end
	task.spawn(LC.anima, b, "repouso", "ciclone", telegrafo(b, A.telegrafo) * 0.9, vivoToken(b, token))
	local ok = espera(b, telegrafo(b, A.telegrafo), token)
	LC.brilho(b, false)
	m:Destroy()
	if not ok then return end
	for i = 1, 8 do -- giro do corpo com os bracos abertos
		posChefe(b, b.pos, CFrame.Angles(0, rad(45) * i, 0):VectorToWorldSpace(b.olhar), 0)
		task.wait(0.04)
		if b.token ~= token then return end
	end
	for _, j in vivos() do
		local v = V3(j.r.Position.X - b.pos.X, 0, j.r.Position.Z - b.pos.Z)
		if v.Magnitude <= A.raio then acerta(b, j.p, A.dano, false, "CICLONE") end
	end
	task.wait(0.25)
	if b.token == token then LC.anima(b, "ciclone", "repouso", 0.3, vivoToken(b, token)) end
end

local ATAQUES = { foices = ataqueFoices, estocada = ataqueEstocada, emboscada = ataqueEmboscada, ciclone = ataqueCiclone }

local function escolheAtaque(b: any, d: number, agora: number): string?
	local lista = {}
	if d <= C.foices.alcance - 2 and agora >= b.cd.foices then table.insert(lista, "foices") end
	if d >= 14 and d <= 48 and agora >= b.cd.estocada then table.insert(lista, "estocada") end
	if b.fase >= 2 and d >= 10 and agora >= b.cd.emboscada then table.insert(lista, "emboscada") end
	if b.fase >= 3 and d <= 40 and agora >= b.cd.ciclone then table.insert(lista, "ciclone") end
	if #lista == 0 then return nil end
	if table.find(lista, "ciclone") and math.random() < 0.5 then return "ciclone" end
	return lista[math.random(1, #lista)]
end

local function entraFase(b: any, nova: number)
	b.fase = nova
	b.token += 1 -- cancela ataque em curso
	b.atordoadoAte = os.clock() + C.muda_atordoa
	LC.brilho(b, false)
	LC.camufla(b, false)
	LC.pose(b, "repouso")
	posChefe(b, b.pos, b.olhar, 2.2)
	avisaPerto("O Louva-a-Deus esta trocando de casca! Atordoado: aproveite!", true, true)
	for _, j in vivos() do dmgRemote:FireClient(j.p, 0, "TROCA DE CASCA!", b.root.Position + V3(0, 14, 0)) end
	limpaLista(adds)
	for _ = 1, C.lagartas_fase do spawnLagarta(arenaPos, ARENA.raio - 12, adds) end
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
			pl:SetAttribute("Cap3_ChefeDerrotado", true)
			msg(pl, primeira and ("Louva-a-Deus derrotado! +" .. C.premio_primeira.k .. " Conhecimento, Carapacas e Laminas. Analise a Carapaca de Louva no Caderno (M) para a Armadura do Louva.")
				or "Louva-a-Deus derrotado de novo! Materiais recolhidos.", true, true)
			salvar(pl)
		elseif pl.Parent then
			msg(pl, "Louva-a-Deus derrotado, mas voce causou pouco dano para a recompensa.", false)
		end
	end
end

local function removeChefe(b: any, cooldown: number)
	b.ativo = false
	b.token += 1
	if b.model then b.model:Destroy() end
	if chefeViva == b then chefeViva = nil end
	removeLista(adds)
	for _, pl in Players:GetPlayers() do
		pl:SetAttribute("Cap3BossHp", nil)
		pl:SetAttribute("Cap3BossMax", nil)
		pl:SetAttribute("Cap3BossFase", nil)
	end
	proxChamada = os.clock() + cooldown
	task.delay(cooldown + 0.1, function()
		if arenaPrompt and not chefeViva then arenaPrompt.Enabled = true end
	end)
end

local function chefeMorreu(b: any)
	b.hp = 0
	b.token += 1
	LC.brilho(b, false)
	LC.camufla(b, false)
	LC.pose(b, "repouso")
	posChefe(b, b.pos, b.olhar, 4)
	avisaPerto("O Louva-a-Deus tombou entre as folhas. Voce venceu!", true, true)
	premiar(b)
	task.delay(3, function() removeChefe(b, C.recarga_arena) end)
end

-- dano ao chefe (ja validado por quem chama): fraqueza/resistencia, atordoado x2 e cabeca (flecha) x1.6
local function danoChefe(player: Player, tipo: string, dmg: number, naCabeca: boolean): boolean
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
	if naCabeca then
		dmg *= C.cabeca.mult
		rotulo = "CABECA!"
	end
	local crit = b.atordoadoAte > os.clock()
	if crit then dmg *= 2 end
	dmg = math.max(1, math.floor(dmg + 0.5))
	b.hp = math.max(0, b.hp - dmg)
	b.dano[player] = (b.dano[player] or 0) + dmg
	dmgRemote:FireClient(player, dmg, crit and "CRITICO" or rotulo, b.root.Position + V3(0, 8, 0))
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
	if d > 26 or (num(limite) and d >= limite) then return false end
	return danoChefe(player, tipo, dmg, false)
end

local function flechaChefe(player: Player, a: any, b2: any, dmg: any): boolean
	local b = chefeViva
	if not b or not b.ativo or b.hp <= 0 or typeof(a) ~= "Vector3" or typeof(b2) ~= "Vector3" or not num(dmg) then return false end
	local seg = b2 - a
	local len2 = math.max(seg:Dot(seg), 1e-6)
	local function distSeg(p: Vector3): number
		local t = math.clamp((p - a):Dot(seg) / len2, 0, 1)
		return (a + seg * t - p).Magnitude
	end
	local cabeca = b.cab and b.cab.Position or (b.root.Position + V3(0, C.cabeca.altura, 0))
	if distSeg(cabeca) <= C.cabeca.raio then return danoChefe(player, Tiers.ARCO.tipo, dmg, true) end
	local corpo = b.root.Position
	if distSeg(corpo) <= 13 or distSeg(b.abd and b.abd.Position + V3(0, 0, 0) or corpo) <= 9 then return danoChefe(player, Tiers.ARCO.tipo, dmg, false) end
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
		pl:SetAttribute("Cap3BossHp", perto and frac or nil)
		pl:SetAttribute("Cap3BossMax", perto and b.max or nil)
		pl:SetAttribute("Cap3BossFase", perto and b.fase or nil)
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
				avisaPerto("O Louva-a-Deus voltou a se esconder entre as folhas.", false)
				removeChefe(b, 5)
				return
			end
		else
			semAlvo = 0
		end
		local movendo = false
		if alvo and not b.ocupado and agora >= b.atordoadoAte and agora >= b.ataqueAte then
			local escolha = escolheAtaque(b, d, agora)
			if escolha then
				b.cd[escolha] = agora + C[escolha].recarga
				b.ocupado = true
				b.token += 1
				local token = b.token
				task.spawn(function()
					local ok, err = pcall(ATAQUES[escolha], b, alvo, token)
					if not ok then warn("[Quintal] Louva " .. escolha .. ": " .. tostring(err)) end
					LC.brilho(b, false)
					LC.camufla(b, false)
					b.ocupado = false
					b.ataqueAte = os.clock() + 0.9 / C.fases[b.fase].vel
				end)
			end
		end
		if alvo and not b.ocupado and agora >= b.atordoadoAte then
			local vel = 17 * C.fases[b.fase].vel * dt
			local v = V3(alvo.r.Position.X - b.pos.X, 0, alvo.r.Position.Z - b.pos.Z)
			if v.Magnitude > 12 then
				posChefe(b, b.pos + v.Unit * math.min(vel, v.Magnitude - 12), v)
				movendo = true
			else
				posChefe(b, b.pos, v)
			end
		end
		if not b.ocupado then LC.idle(b, agora, movendo, b.fase >= 3) end
	end
end

local function chamar(player: Player)
	local c = estado[player]
	if not c or chefeViva then return end
	if os.clock() < proxChamada then
		msg(player, "O Louva-a-Deus ainda esta se recuperando. Volte em instantes.", false)
		return
	end
	if Util.distancia(player, arenaPos) > 30 then return end
	if not c.marcos[MARCO.id] then
		msg(player, "O canteiro esta quieto demais... Registre o " .. MARCO.nome .. " (Canteiro Selvagem) para saber como chama-lo.", false)
		return
	end
	local tf, ta = Defesa.tierFerramenta(player), Defesa.tierArmadura(player)
	if tf < 2 or ta < 2 then
		msg(player, "Sem preparo (ferramenta Tier " .. tf .. ", armadura Tier " .. ta .. "). Voce precisa de Tier 2 em ambas: Martelo/Arco/Escudo e Armadura de Quitina.", false, true)
		return
	end
	local r, h = raizDe(player)
	if not r or not h then return end
	atualizaFiltro()
	local piso = chaoPlano(arenaPos.X, arenaPos.Z) or ARENA.y_padrao
	local b: any = LC.monta(V3(arenaPos.X, piso + LC.ALT, arenaPos.Z + 14))
	b.ativo, b.hp, b.max, b.fase = true, C.hp, C.hp, 1
	b.token, b.dano, b.cd = 0, {}, { foices = 0, estocada = 0, emboscada = 0, ciclone = 0 }
	b.atordoadoAte, b.ocupado, b.ataqueAte = 0, false, os.clock() + 3
	b.piso, b.pos, b.olhar = piso, V3(arenaPos.X, 0, arenaPos.Z + 14), V3(0, 0, -1)
	chefeViva = b
	if arenaPrompt then arenaPrompt.Enabled = false end
	local cr = workspace:FindFirstChild("Criaturas")
	b.model.Parent = cr or workspace
	posChefe(b, b.pos, b.olhar)
	avisaPerto("O Louva-a-Deus se desfaz das folhas! Cada golpe brilha antes de acertar. Flecha na cabeca, lanca e aparar/escudo na hora certa.", false, true)
	task.spawn(laco, b)
end

-- ===== objetivo guiado (seta do HUD: Capitulo2.server le Cap3Alvo) =====
local function atualizaAlvo(player: Player)
	local step = player:GetAttribute("QuestStep") or 1
	local pos, nome = nil, nil
	if step == Dados.PASSO_INICIO + 5 and marcoPos then
		pos, nome = marcoPos, "Marco: " .. MARCO.nome
	elseif step == Dados.PASSO_INICIO + 6 then
		pos, nome = canteiroPos, "Canteiro Selvagem"
	elseif step == Dados.PASSO_INICIO + 7 then
		pos, nome = arenaPos, "Canteiro do Louva-a-Deus"
	end
	if player:GetAttribute("Cap3Alvo") ~= pos then player:SetAttribute("Cap3Alvo", pos) end
	if player:GetAttribute("Cap3AlvoNome") ~= nome then player:SetAttribute("Cap3AlvoNome", nome) end
end

local function entrou(player: Player)
	task.spawn(carregar, player)
end
Players.PlayerAdded:Connect(entrou)
for _, p in Players:GetPlayers() do task.spawn(entrou, p) end
Players.PlayerRemoving:Connect(function(player)
	estado[player], avisoEspinho[player] = nil, nil
end)

task.spawn(function()
	while true do
		task.wait(1)
		for _, player in Players:GetPlayers() do
			if estado[player] then atualizaAlvo(player) end
		end
	end
end)

-- ===== mundo (espera o quintal existir) =====
task.spawn(function()
	local quintal = workspace:WaitForChild("Quintal", 60)
	if quintal then quintal:WaitForChild("LataInterior", 90) end
	task.wait(8) -- recursos, rochas e marcos do capitulo 2 assentam primeiro
	atualizaFiltro()
	local c = achaPlano(Dados.CANTEIRO.ang, Dados.CANTEIRO.raios, 10)
	if c then canteiroPos = c else warn("[Quintal] Capitulo3: sem chao plano para o Canteiro; usando o centro previsto") canteiroPos = V3(canteiroPos.X, Util.chao(canteiroPos.X, canteiroPos.Z), canteiroPos.Z) end
	local a = achaPlano(ARENA.ang, ARENA.raios, 18)
	if a then arenaPos = a else warn("[Quintal] Capitulo3: sem chao plano para a arena; usando o centro previsto") arenaPos = V3(arenaPos.X, Util.chao(arenaPos.X, arenaPos.Z), arenaPos.Z) end
	-- marco na entrada do canteiro (entre a Horta e o canteiro)
	local mpos = achaPlano(Dados.CANTEIRO.marco_ang, Dados.CANTEIRO.marco_raios, 8)
	if mpos and (V3(mpos.X, 0, mpos.Z) - V3(canteiroPos.X, 0, canteiroPos.Z)).Magnitude < 24 then mpos = nil end
	marcoPos = mpos or V3(canteiroPos.X + 18, canteiroPos.Y, canteiroPos.Z)
	montaMarco(marcoPos)
	montaCanteiro()
	local prompt = montaArena(arenaPos.Y)
	prompt.Triggered:Connect(chamar)
	local nos = espalhaNos()
	task.spawn(lacoEspinhos)
	task.spawn(lacoLagartas)
	print(string.format("[Quintal] QG-017 capitulo 3: canteiro (%.0f,%.0f) arena (%.0f,%.0f) %d espinheiros %d nos de tier", canteiroPos.X, canteiroPos.Z, arenaPos.X, arenaPos.Z, #espinhos, nos))
end)

local api = Instance.new("BindableFunction")
api.Name = "ChefeAPI3"
api.Parent = ServerStorage
api.OnInvoke = function(cmd, player, a, b, c)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false end
	if cmd == "golpe" then return golpeChefe(player, a, b, c) end -- (player, tipo, dmg, limite)
	if cmd == "flecha" then return flechaChefe(player, a, b, c) end -- (player, a, b, dmg)
	return false
end
