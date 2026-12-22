-- QG-011 base do jogador: construcao validada no servidor, bau, cama (respawn), fogueira (luz/cozinhar),
-- save das posicoes (data.base) e raid leve de formigas a noite. Servidor decide tudo; cliente so mostra e pede.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local SaveService = require(script.Parent.SaveService)
local Util = require(ReplicatedStorage.Shared.Systems.Util)
local BasePecas = require(ReplicatedStorage.Shared.Systems.BasePecas)
local BaseRegras = require(ReplicatedStorage.Shared.Systems.BaseRegras)
local Dados = require(ReplicatedStorage.Shared.Data.Base)

local V3, CF, rgb, rad = Vector3.new, CFrame.new, Color3.fromRGB, math.rad
local remotes = ReplicatedStorage:WaitForChild("Remotes")

local function novoRemote(nome: string): RemoteEvent
	local r = Instance.new("RemoteEvent")
	r.Name = nome
	r.Parent = remotes
	return r
end
local construirRemote = novoRemote("Construir") -- cliente -> servidor: "colocar", tipo, alvo, giro | "demolir", modelo
local msgRemote = novoRemote("BaseMsg") -- servidor -> cliente: texto, ok
local bauAbrirRemote = novoRemote("BauAbrir") -- servidor -> cliente: modelo do bau
local bauMoverRemote = novoRemote("BauMover") -- cliente -> servidor: modelo, item, qtd, "guardar"|"pegar"

local pasta = Instance.new("Folder")
pasta.Name = "Base"
pasta.Parent = workspace

local ITEM_VALIDO = {}
for _, i in Dados.ITENS do ITEM_VALIDO[i] = true end

-- estado
local dadosDe: { [Player]: any } = {} -- player -> data.base (mesma tabela do save)
local entradaDe: { [Model]: { dono: Player, entry: any } } = {}
local fogueiras: { Model } = {}
local ultimoPedido: { [Player]: number } = {}

local marcaBase: (Player) -> () -- definida antes de materializar

local function msg(player: Player, texto: string, ok: boolean?)
	msgRemote:FireClient(player, texto, ok ~= false)
end

local function num(v: any): boolean
	return typeof(v) == "number" and v == v and math.abs(v) < 1e6
end

local function filtro(): { Instance }
	local f: { Instance } = { pasta }
	local cr = workspace:FindFirstChild("Criaturas")
	if cr then table.insert(f, cr) end
	for _, p in Players:GetPlayers() do
		if p.Character then table.insert(f, p.Character) end
	end
	return f
end

local function raizDe(player: Player): BasePart?
	local c = player.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if r and h and h.Health > 0 then return r :: BasePart end
	return nil
end

local function temCusto(player: Player, custo: { [string]: number }): boolean
	for item, n in custo do
		if Util.inv(player, item) < n then return false end
	end
	return true
end

local function pagar(player: Player, custo: { [string]: number }, sinal: number)
	for item, n in custo do Util.addInv(player, item, -n * sinal) end
end

-- ===== extras por tipo (prompts, luzes) =====
local function ancora(model: Model, local_: Vector3): Part
	local a = Instance.new("Part")
	a.Name = "Anchor"
	a.Anchored = true
	a.CanCollide, a.CanQuery, a.CanTouch = false, false, false
	a.Transparency = 1
	a.Size = V3(1, 1, 1)
	a.CFrame = model:GetPivot() * CF(local_)
	a.Parent = model
	return a
end

local function prompt(a: Part, acao: string, objeto: string, tecla: Enum.KeyCode?, hold: number?): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.ActionText = acao
	p.ObjectText = objeto
	p.HoldDuration = hold or 0.4
	p.MaxActivationDistance = 12
	p.RequiresLineOfSight = false
	if tecla then p.KeyboardKeyCode = tecla end
	p.Parent = a
	return p
end

local function cozinhar(player: Player, a: Part, id: string)
	local r = Dados.COZINHAR[id]
	if Util.distancia(player, a.Position) > 22 then return end
	if not temCusto(player, r.custo) then
		msg(player, "Faltam ingredientes para " .. r.nome, false)
		return
	end
	if r.produz then
		pagar(player, r.custo, 1)
		Util.addInv(player, r.produz, 1)
		Util.avisar(player, r.nome, 1, Util.inv(player, r.produz), r.produz)
		msg(player, r.nome .. " pronta! Coma pelo Caderno de Campo (H).", true)
		return
	end
	local atual = player:GetAttribute(r.attr) or 100
	if atual >= 99 then
		msg(player, "Voce nao precisa disso agora", false)
		return
	end
	pagar(player, r.custo, 1)
	player:SetAttribute(r.attr, math.min(100, atual + r.ganho))
	msg(player, r.nome .. " pronta! +" .. r.ganho .. (r.attr == "Hunger" and " fome" or " sede"), true)
end

-- QG-026: porta abre/fecha girando as partes com atributo Porta em volta da dobradica (estado nao salva: nasce fechada)
local function ligaPorta(model: Model)
	local a = ancora(model, V3(0, 3.2, 0))
	local pr = prompt(a, "Abrir", "Porta de Graveto", nil, 0)
	local aberta, ultimo = false, 0
	pr.Triggered:Connect(function(jogador)
		if os.clock() - ultimo < 0.5 or Util.distancia(jogador, a.Position) > 22 then return end
		ultimo = os.clock()
		aberta = not aberta
		local dobradica = model:GetPivot() * CF(-2.1, 0, 0)
		local gira = dobradica * CFrame.Angles(0, rad(aberta and 100 or -100), 0) * dobradica:Inverse()
		for _, q in model:GetDescendants() do
			if q:IsA("BasePart") and q:GetAttribute("Porta") then
				q.CFrame = gira * q.CFrame
				if q.Name == "Colisor" then q.CanCollide = not aberta end
			end
		end
		pr.ActionText = aberta and "Fechar" or "Abrir"
	end)
end

local function extras(model: Model, tipo: string, dono: Player, entry: any)
	if tipo == "portao" then
		ligaPorta(model)
	elseif tipo == "cama" then
		local sp = Instance.new("SpawnLocation")
		sp.Name = "CamaSpawn"
		sp.Anchored = true
		sp.Size = V3(4, 0.4, 4)
		sp.CFrame = model:GetPivot() * CF(0, 2.5, 0)
		sp.Transparency = 1
		sp.CanCollide, sp.CanQuery, sp.CanTouch = false, false, false
		sp.Neutral = true
		sp.Duration = 0
		sp.AllowTeamChangeOnTouch = false
		sp.Parent = model
		local a = ancora(model, V3(0, 2.4, 0))
		local pr = prompt(a, "Dormir aqui", "Cama de " .. dono.DisplayName, nil, 0.6)
		pr.Triggered:Connect(function(jogador)
			if Util.distancia(jogador, a.Position) > 22 then return end
			jogador.RespawnLocation = sp
			local meus = dadosDe[jogador]
			if meus then meus.cama = (jogador == dono) and entry.id or meus.cama end
			marcaBase(jogador)
			msg(jogador, "Voce renasce aqui agora. Boa soneca!", true)
		end)
	elseif tipo == "bau" then
		local a = ancora(model, V3(0, 2.6, 0))
		local pr = prompt(a, "Abrir", "Bau de Casca de " .. dono.DisplayName)
		pr.Triggered:Connect(function(jogador)
			if Util.distancia(jogador, a.Position) > 22 then return end
			bauAbrirRemote:FireClient(jogador, model)
		end)
	elseif tipo == "fogueira" then
		local base = model.PrimaryPart :: BasePart
		local fogo = Instance.new("Fire")
		fogo.Size = 6
		fogo.Heat = 8
		fogo.Color = rgb(255, 150, 50)
		fogo.SecondaryColor = rgb(255, 70, 30)
		fogo.Parent = base
		local luz = Instance.new("PointLight")
		luz.Name = "LuzFogueira"
		luz.Color = rgb(255, 160, 80)
		luz.Range = 30
		luz.Brightness = 2.2
		luz.Shadows = false
		luz.Parent = base
		Util.faisca(base, rgb(255, 190, 90), 6, 0.5)
		local a = ancora(model, V3(0, 2.4, 0))
		for id, r in Dados.COZINHAR do
			local pr = prompt(a, r.acao, "Fogueira", Enum.KeyCode[r.tecla], 0.8)
			pr.UIOffset = Vector2.new(0, r.offset or 0)
			pr.Triggered:Connect(function(jogador) cozinhar(jogador, a, id) end)
		end
		-- QG-026: abre o painel de pratos e bebidas (Cozinha.server)
		local cozinha = prompt(a, "Pratos e bebidas (U)", "Fogueira", Enum.KeyCode.Z, 0.2)
		cozinha.UIOffset = Vector2.new(0, -136)
		cozinha.Triggered:Connect(function(jogador)
			local r = remotes:FindFirstChild("CozinhaMsg")
			if r and Util.distancia(jogador, a.Position) <= 22 then r:FireClient(jogador, "abrir", true) end
		end)
		table.insert(fogueiras, model)
	end
end

-- QG-026: marcador "minha base" (bussola/minimapa): a cama escolhida, senao a 1a fundacao
function marcaBase(player: Player)
	local b = dadosDe[player]
	local alvo = nil
	if b then
		for _, e in b.pecas do
			if e.t == "cama" and e.id == b.cama then alvo = e break end
			if e.t == "fundacao" and not alvo then alvo = e end
		end
	end
	player:SetAttribute("BaseX", alvo and alvo.x or nil)
	player:SetAttribute("BaseZ", alvo and alvo.z or nil)
end

-- ===== materializacao =====
local function materializar(player: Player, entry: any): Model?
	local m = BasePecas.construir(entry.t)
	if not m then return nil end
	m:PivotTo(CF(entry.x, entry.y, entry.z) * CFrame.Angles(0, rad(entry.r), 0))
	m:SetAttribute("Tipo", entry.t)
	m:SetAttribute("Dono", player.UserId)
	m:SetAttribute("Id", entry.id)
	if entry.t == "bau" and type(entry.c) == "table" then
		for item, n in entry.c do
			if ITEM_VALIDO[item] and num(n) and n > 0 then m:SetAttribute("C_" .. item, math.floor(n)) end
		end
	end
	m.Parent = pasta
	entradaDe[m] = { dono = player, entry = entry }
	extras(m, entry.t, player, entry)
	return m
end

local function modeloDe(entry: any): Model?
	for m, e in entradaDe do
		if e.entry == entry then return m end
	end
	return nil
end

local function entradaValida(e: any): boolean
	return type(e) == "table" and Dados.pecas[e.t] ~= nil and num(e.x) and num(e.y) and num(e.z) and num(e.r) and num(e.id)
end

local function carregar(player: Player)
	local deadline = os.clock() + 20
	while not SaveService.cache[player] and os.clock() < deadline and player.Parent do task.wait(0.2) end
	local data = SaveService.cache[player]
	if not data or not player.Parent then return end
	if type(data.base) ~= "table" then data.base = { pecas = {}, prox = 1 } end
	local b = data.base
	if type(b.pecas) ~= "table" then b.pecas = {} end
	b.prox = num(b.prox) and b.prox or 1
	local limpas = {}
	for _, e in b.pecas do
		if entradaValida(e) and #limpas < Dados.MAX_POR_JOGADOR then
			e.r = math.floor(e.r + 0.5) % 360
			table.insert(limpas, e)
			b.prox = math.max(b.prox, e.id + 1)
		end
	end
	b.pecas = limpas
	dadosDe[player] = b
	for _, e in limpas do materializar(player, e) end
	if num(b.cama) then
		for m, ent in entradaDe do
			if ent.dono == player and ent.entry.id == b.cama and ent.entry.t == "cama" then
				local sp = m:FindFirstChild("CamaSpawn")
				if sp then player.RespawnLocation = sp :: SpawnLocation end
			end
		end
	end
	marcaBase(player)
	if #limpas > 0 then msg(player, "Sua base foi restaurada (" .. #limpas .. " pecas).", true) end
end

local function descarregar(player: Player)
	for m, ent in entradaDe do
		if ent.dono == player then
			local i = table.find(fogueiras, m)
			if i then table.remove(fogueiras, i) end
			entradaDe[m] = nil
			m:Destroy()
		end
	end
	dadosDe[player] = nil
	ultimoPedido[player] = nil
end

-- ===== colocar / demolir =====
local function chao(x: number, z: number): number?
	local y = Util.chao(x, z)
	return y
end

local function colocar(player: Player, tipo: any, alvo: any, giro: any)
	local def = typeof(tipo) == "string" and Dados.pecas[tipo]
	if not def or typeof(alvo) ~= "Vector3" or not num(alvo.X) or not num(alvo.Y) or not num(alvo.Z) or not num(giro) then return end
	local b = dadosDe[player]
	local raiz = raizDe(player)
	if not b or not raiz then return end
	if #b.pecas >= Dados.MAX_POR_JOGADOR then return msg(player, "Limite de pecas da base atingido", false) end
	if #pasta:GetChildren() >= Dados.MAX_TOTAL then return msg(player, "O quintal esta cheio de construcoes", false) end
	if not temCusto(player, def.custo) then return msg(player, "Faltam materiais para " .. def.nome, false) end
	local res = BaseRegras.resolver(tipo, alvo, giro, {
		pecas = BaseRegras.lerPecas(pasta), chao = chao, jogador = raiz.Position, alcance = Dados.ALCANCE + 14, filtro = filtro(),
	})
	if not res.ok then return msg(player, res.motivo or "Nao da para construir aqui", false) end
	pagar(player, def.custo, 1)
	local _, ry = res.cf:ToOrientation()
	local entry = { id = b.prox, t = tipo, x = res.cf.X, y = res.cf.Y, z = res.cf.Z, r = math.floor(math.deg(ry) + 0.5) % 360 }
	b.prox += 1
	table.insert(b.pecas, entry)
	local m = materializar(player, entry)
	if tipo == "cama" and m and not player.RespawnLocation then
		local sp = m:FindFirstChild("CamaSpawn")
		if sp then
			player.RespawnLocation = sp :: SpawnLocation
			b.cama = entry.id
		end
	end
	marcaBase(player)
	msg(player, def.nome .. " colocada", true)
end

local function demolir(player: Player, m: any)
	if typeof(m) ~= "Instance" or not m:IsA("Model") or m.Parent ~= pasta then return end
	local ent = entradaDe[m]
	if not ent or ent.dono ~= player then return msg(player, "So o dono pode desmontar", false) end
	local raiz = raizDe(player)
	if not raiz or (raiz.Position - m:GetPivot().Position).Magnitude > Dados.ALCANCE + 14 then return end
	local e = ent.entry
	-- QG-026: regras por nivel (nada fica no ar)
	local pecas = BaseRegras.lerPecas(pasta)
	local esta = nil
	for _, q in pecas do
		if q.modelo == m then esta = q break end
	end
	if not esta then return end
	if e.t == "fundacao" or e.t == "andar" then
		for _, q in pecas do
			local dy = q.y - e.y
			local emCima = q.tipo ~= "fundacao" and q.tipo ~= "andar" and math.abs(q.x - e.x) <= 7 and math.abs(q.z - e.z) <= 7 and math.abs(dy) < 0.5
			local cobre = (q.tipo == "andar" or q.tipo == "teto" or q.tipo == "meiaagua") and math.abs(q.x - e.x) <= 1 and math.abs(q.z - e.z) <= 1 and math.abs(dy - Dados.ALTURA_PAREDE) < 1.5
			if q.modelo ~= m and (emCima or cobre) then return msg(player, "Remova o que esta sobre o piso primeiro", false) end
		end
	end
	if not BaseRegras.podeRemover(pecas, esta) then return msg(player, "Isto sustenta um andar. Remova o piso de cima primeiro", false) end
	local def = Dados.pecas[e.t]
	for item, n in def.custo do
		Util.addInv(player, item, math.floor(n * Dados.REEMBOLSO))
	end
	if e.c then
		for item, n in e.c do
			if ITEM_VALIDO[item] then Util.addInv(player, item, math.floor(n)) end
		end
	end
	local b = dadosDe[player]
	if b then
		local i = table.find(b.pecas, e)
		if i then table.remove(b.pecas, i) end
		if b.cama == e.id then
			b.cama = nil
			if player.RespawnLocation and player.RespawnLocation:IsDescendantOf(m) then player.RespawnLocation = nil end
		end
	end
	for _, p2 in Players:GetPlayers() do -- ninguem renasce numa cama que sumiu
		if p2.RespawnLocation and p2.RespawnLocation:IsDescendantOf(m) then p2.RespawnLocation = nil end
	end
	local i = table.find(fogueiras, m)
	if i then table.remove(fogueiras, i) end
	entradaDe[m] = nil
	m:Destroy()
	marcaBase(player)
	msg(player, def.nome .. " desmontada (recuperou parte do material)", true)
end

construirRemote.OnServerEvent:Connect(function(player, acao, a, b, c)
	local agora = os.clock()
	if agora - (ultimoPedido[player] or 0) < 0.2 then return end
	ultimoPedido[player] = agora
	if acao == "colocar" then
		colocar(player, a, b, c)
	elseif acao == "demolir" then
		demolir(player, a)
	end
end)

-- ===== bau =====
bauMoverRemote.OnServerEvent:Connect(function(player, m, item, qtd, sentido)
	if typeof(m) ~= "Instance" or m.Parent ~= pasta or typeof(item) ~= "string" or not ITEM_VALIDO[item] then return end
	if not num(qtd) or qtd < 1 or qtd > 99 or (sentido ~= "guardar" and sentido ~= "pegar") then return end
	qtd = math.floor(qtd)
	local ent = entradaDe[m :: Model]
	if not ent or ent.entry.t ~= "bau" then return end
	if Util.distancia(player, (m :: Model):GetPivot().Position) > 26 then return end
	local atual = m:GetAttribute("C_" .. item) or 0
	local novo
	if sentido == "guardar" then
		qtd = math.min(qtd, Util.inv(player, item), 999 - atual)
		if qtd <= 0 then return end
		Util.addInv(player, item, -qtd)
		novo = atual + qtd
	else
		qtd = math.min(qtd, atual)
		if qtd <= 0 then return end
		Util.addInv(player, item, qtd)
		novo = atual - qtd
	end
	m:SetAttribute("C_" .. item, novo > 0 and novo or nil)
	ent.entry.c = ent.entry.c or {}
	ent.entry.c[item] = novo > 0 and novo or nil
end)

-- ===== fogueira vira refugio (Noite.server le FogueiraBase) =====
task.spawn(function()
	while true do
		task.wait(1)
		for _, player in Players:GetPlayers() do
			local perto = 0
			for _, f in fogueiras do
				if f.Parent and Util.distancia(player, f:GetPivot().Position) <= 26 then
					perto = 1
					break
				end
			end
			if (player:GetAttribute("FogueiraBase") or 0) ~= perto then player:SetAttribute("FogueiraBase", perto) end
		end
	end
end)

-- ===== raid leve: a noite, formigas saqueadoras rondam bases (nunca destroem pecas) =====
local MAX_RAID_POR_BASE, MAX_RAID_TOTAL = 3, 6
local raid: { [Player]: { Model } } = {}

local function api(...)
	local f = ServerStorage:FindFirstChild("CriaturasAPI")
	if f and f:IsA("BindableFunction") then
		local ok, r = pcall(function(...) return f:Invoke(...) end, ...)
		if ok then return r end
	end
	return nil
end

local function raidVivas(): number
	local n = 0
	for _, lista in raid do
		for i = #lista, 1, -1 do
			if lista[i].Parent then n += 1 else table.remove(lista, i) end
		end
	end
	return n
end

local function centroBase(player: Player): Vector3?
	local soma, n = V3(), 0
	for m, ent in entradaDe do
		if ent.dono == player and ent.entry.t == "fundacao" then
			soma += m:GetPivot().Position
			n += 1
		end
	end
	return n > 0 and soma / n or nil
end

local rng = Random.new(os.time())
task.spawn(function()
	while true do
		task.wait(18)
		local noite = Util.noite()
		if noite < 0.25 then
			-- amanheceu: as saqueadoras recuam
			for dono, lista in raid do
				for _, m in lista do
					if m.Parent then api("remover", m) end
				end
				raid[dono] = nil
			end
		elseif noite >= 0.6 then
			for player, _ in dadosDe do
				local centro = centroBase(player)
				raid[player] = raid[player] or {}
				if centro and raidVivas() < MAX_RAID_TOTAL and #raid[player] < MAX_RAID_POR_BASE and rng:NextNumber() < 0.55 then
					local a = rng:NextNumber(0, math.pi * 2)
					local d = rng:NextNumber(48, 70)
					local x, z = centro.X + math.cos(a) * d, centro.Z + math.sin(a) * d
					local m = api("spawn", { x = x, z = z, variante = "saqueadora", home = centro })
					if m then
						table.insert(raid[player], m)
						msg(player, "Formigas saqueadoras rondam sua base! Acenda uma fogueira.", false)
					end
				end
			end
		end
	end
end)

-- ===== save periodico e ciclo de vida =====
task.spawn(function()
	while true do
		task.wait(90)
		for player in dadosDe do
			local data = SaveService.cache[player]
			if data then task.spawn(SaveService.save, player, data) end
		end
	end
end)

local function injetaCliente(player: Player)
	local pg = player:WaitForChild("PlayerGui")
	if pg:FindFirstChild("BaseCliente") then return end
	local modelo = ReplicatedStorage.Shared.Systems:WaitForChild("BaseCliente")
	local c = modelo:Clone()
	c.Name = "BaseCliente"
	c.Enabled = true
	c.Parent = pg
end

local function entrou(player: Player)
	task.spawn(injetaCliente, player)
	task.spawn(carregar, player)
end

Players.PlayerAdded:Connect(entrou)
for _, p in Players:GetPlayers() do entrou(p) end
Players.PlayerRemoving:Connect(function(player)
	descarregar(player)
	if raid[player] then
		for _, m in raid[player] do
			if m.Parent then api("remover", m) end
		end
		raid[player] = nil
	end
	task.delay(5, function() SaveService.cache[player] = nil end) -- Main salva no mesmo evento; cache limpa depois
end)

print("[Quintal] base do jogador pronta (QG-011)")
