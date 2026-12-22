-- Formigas Operarias 3D + combate: sem arma quase nao machuca, lanca/armadura mudam o jogo.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local function remote(name)
	local r = Instance.new("RemoteEvent"); r.Name = name; r.Parent = remotes; return r
end
local attackRemote, dodgeRemote, parryRemote, dmgRemote = remote("Attack"), remote("Dodge"), remote("Parry"), remote("DamageNumber")

local folder = Instance.new("Folder"); folder.Name = "Criaturas"; folder.Parent = workspace
local ants = {}
local rng = Random.new(99)

local function part(parent, size, cf, color, shape)
	local p = Instance.new("Part")
	p.Anchored = false; p.CanCollide = false; p.Massless = true -- soldada na raiz ancorada: acompanha o movimento
	p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function groundY(x, z)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { folder }
	params.FilterType = Enum.RaycastFilterType.Exclude
	local hit = workspace:Raycast(Vector3.new(x, 200, z), Vector3.new(0, -400, 0), params)
	return hit and hit.Position.Y or 2
end

local DadosBiomas = require(ReplicatedStorage.Shared.Data.Biomas)
local GRELHA = DadosBiomas.marcos.GRELHA
local Desc = require(ReplicatedStorage.Shared.Data.Descobertas) -- QG-012: armas por tipo, fraquezas, adaptacoes
local Util = require(ReplicatedStorage.Shared.Systems.Util)
local Defesa = require(ReplicatedStorage.Shared.Systems.Defesa) -- QG-017: armadura por tier, escudo, bloqueio perfeito
local DadosTiers = require(ReplicatedStorage.Shared.Data.Tiers)
local Cap4 = require(ReplicatedStorage.Shared.Data.Capitulo4) -- QG-018: poças (girino/barata ficam na agua)

-- QG-010: variantes por dados. modo: hostil (caca), passivo (so foge se atacada), emboscada (parada, reage de
-- perto), patrulha (circula um ponto e caca quem entra). voo = altura extra (vespa). vel = studs por tick (0.25s).
local VARIANTES = {
	operaria = { nome = "Formiga Operaria", hp = 45, dmg = 10, drop = "quitina", killKey = "Kills_formiga", modo = "neutro" },
	lagarta = { nome = "Lagarta Verde", hp = 60, dmg = 10, drop = "petala", carne = 1, killKey = "Kills_lagarta", cor = Color3.fromRGB(90, 190, 80), modo = "hostil", alcance = 30, vel = 1.6, forma = "lagarta", ritmo = 7 },
	sapo = { nome = "Sapo do Brejo", hp = 140, dmg = 22, drop = "alga", killKey = "Kills_sapo", cor = Color3.fromRGB(70, 140, 70), modo = "emboscada", alcance = 14, vel = 2.6, forma = "sapo", andar = "salto", ritmo = 7 },
	vespa = { nome = "Vespa", hp = 80, dmg = 20, drop = "brasa", killKey = "Kills_vespa", cor = Color3.fromRGB(240, 190, 40), modo = "patrulha", alcance = 36, vel = 2.4, voo = 7, centro = Vector3.new(GRELHA.x, 0, GRELHA.z), raioPatrulha = 70, forma = "vespa" },
	soldado = { nome = "Formiga Soldado", hp = 95, dmg = 20, drop = "quitina", killKey = "Kills_soldado", cor = Color3.fromRGB(150, 45, 35), modo = "hostil", alcance = 46, forma = "soldado" },
	vermelha = { nome = "Formiga Vermelha", hp = 65, dmg = 16, drop = "quitina", killKey = "Kills_formiga", cor = Color3.fromRGB(215, 40, 35), modo = "hostil" },
	saqueadora = { nome = "Formiga Saqueadora", hp = 70, dmg = 14, drop = "quitina", killKey = "Kills_formiga", cor = Color3.fromRGB(70, 45, 70), modo = "hostil", alcance = 34, vel = 2.2, efemera = true }, -- QG-011 raid leve
	joaninha = { nome = "Joaninha", hp = 70, dmg = 0, drop = "seiva", killKey = "Kills_joaninha", cor = Color3.fromRGB(220, 45, 45), modo = "passivo", vel = 0.9, medroso = 16, forma = "joaninha", ritmo = 7 },
	pulgao = { nome = "Pulgao", hp = 20, dmg = 0, drop = "seiva", killKey = "Kills_pulgao", modo = "passivo", vel = 0.7, medroso = 12, forma = "pulgao", ritmo = 14 },
	-- QG-012: bichos inofensivos. medroso = distancia em que fogem de quem chega; carne = carne crua base (min..max)
	grilo = { nome = "Grilo Sossegado", hp = 50, dmg = 0, drop = "fibra", killKey = "Kills_grilo", modo = "passivo", vel = 1.0, medroso = 22, forma = "grilo", andar = "salto", ritmo = 8, carne = { 1, 2 } },
	tatuzinho = { nome = "Tatuzinho de Jardim", hp = 90, dmg = 0, drop = "quitina", killKey = "Kills_tatuzinho", modo = "passivo", vel = 0.8, medroso = 18, forma = "tatu", carne = { 2, 3 } },
	-- QG-017: Canteiro Selvagem da Horta (Capitulo3.server mantem 4 vivas; efemera = sem respawn proprio)
	lagarta_brava = { nome = "Lagarta Brava", hp = 120, dmg = 17, drop = "petala", carne = 2, killKey = "Kills_lagarta_brava", cor = Color3.fromRGB(60, 150, 40), modo = "hostil", alcance = 36, vel = 1.9, forma = "lagarta", ritmo = 7, efemera = true },
	-- QG-018 Pantanal da Poca (Capitulo4.server mantem a populacao). aguaMargem: so anda dentro da poça (+margem em studs).
	-- dropQtd = quantidade do drop (padrao 2); dropExtra = { item, chance, qtd }; o2 = segundos de ar que a mordida rouba de quem mergulha.
	girino = { nome = "Girino", hp = 55, dmg = 9, drop = "alga", dropQtd = 1, carne = 1, killKey = "Kills_girino", modo = "hostil", alcance = 34, vel = 2.1, forma = "girino", andar = "nado", ritmo = 11, voo = -1.6, aguaMargem = -3, nada3d = true, o2 = 4, efemera = true },
	barata_agua = { nome = "Barata-d'agua", hp = 110, dmg = 20, drop = "quitina", dropQtd = 1, carne = { 1, 2 }, dropExtra = { item = "perola_orvalho", chance = 0.35, qtd = 1 }, killKey = "Kills_barata_agua", modo = "patrulha", alcance = 38, vel = 2.3,
		forma = "barata", ritmo = 9, aguaMargem = 10, centro = Vector3.new(Cap4.POCAS[1][1], 0, Cap4.POCAS[1][2]), raioPatrulha = Cap4.POCAS[1][3] - 22, efemera = true },
}
for chave, v in VARIANTES do v.key = chave end -- Especie do modelo (carta de criatura, fraquezas)

local function carneBase(def): number
	local c = def.carne
	if type(c) == "table" then return rng:NextInteger(c[1], c[2]) end
	return c or 0
end

-- QG-016: corpos e animacao por especie vivem em CriaturaCorpos.luau (modulo)
local Corpos = require(script.Parent.CriaturaCorpos)({ part = part, groundY = groundY, folder = folder, rng = rng, ants = ants, VARIANTES = VARIANTES })
local spawnAnt, piscar = Corpos.spawnAnt, Corpos.piscar

--[==[ QG-016: spawnAnt antigo (substituido por CriaturaCorpos.luau; remover quando o diretor confirmar)
local function spawnAnt(x, z, def)
	def = def or VARIANTES.operaria
	local y = groundY(x, z) + (def.voo or 0)
	local m = Instance.new("Model"); m.Name = "FormigaOperaria"; m.Parent = folder
	local brown, dark = Color3.fromRGB(165, 82, 45), Color3.fromRGB(120, 55, 32)
	local root = part(m, Vector3.new(2, 2, 2), CFrame.new(x, y + 2.4, z), brown, Enum.PartType.Ball)
	root.Transparency = 1; root.Name = "Root"; root.Anchored = true
	local function weld(p) local w = Instance.new("WeldConstraint"); w.Part0 = root; w.Part1 = p; w.Parent = p end
	local function corpo(size, cf, cor, forma)
		local q = part(m, size, cf, cor, forma or Enum.PartType.Ball)
		q.Name = "Corpo"
		weld(q)
		return q
	end
	if def.forma then
		FORMAS[def.forma](corpo, x, y + 0.4, z)
	else
	corpo(Vector3.new(3.2, 2.9, 4.4), CFrame.new(x, y + 2.7, z + 1.9), brown) -- abdomen
	corpo(Vector3.new(3.35, 2.2, 1.1), CFrame.new(x, y + 2.9, z + 2.9), dark) -- listra abdomen
	corpo(Vector3.new(2.2, 2.1, 2.5), CFrame.new(x, y + 2.6, z - 0.7), dark) -- torax
	corpo(Vector3.new(2.9, 2.7, 2.7), CFrame.new(x, y + 3.5, z - 3.1), brown) -- cabeca
	corpo(Vector3.new(1.5, 1.1, 1.2), CFrame.new(x, y + 2.9, z - 4.4), dark) -- focinho/mandibula
	for side = -1, 1, 2 do
		weld(part(m, Vector3.new(0.85, 1.05, 0.85), CFrame.new(x + side * 0.85, y + 4, z - 4.15), Color3.new(1, 1, 1), Enum.PartType.Ball)) -- olho branco
		weld(part(m, Vector3.new(0.45, 0.6, 0.45), CFrame.new(x + side * 0.85, y + 4.05, z - 4.55), Color3.new(0.05, 0.05, 0.05), Enum.PartType.Ball)) -- pupila
		-- antena em 2 segmentos com bolinha na ponta
		weld(part(m, Vector3.new(0.28, 2.2, 0.28), CFrame.new(x + side * 0.75, y + 5.3, z - 3.7) * CFrame.Angles(math.rad(-30), 0, math.rad(side * 28)), dark, Enum.PartType.Cylinder))
		weld(part(m, Vector3.new(0.55, 0.55, 0.55), CFrame.new(x + side * 1.55, y + 6.25, z - 4.35), dark, Enum.PartType.Ball))
		-- 3 pernas por lado, 2 segmentos colados no torax
		for i = 0, 2 do
			local lz = z - 1.7 + i * 1.55
			weld(part(m, Vector3.new(0.42, 2.6, 0.42), CFrame.new(x + side * 1.75, y + 1.9, lz) * CFrame.Angles(0, 0, math.rad(side * 52)), dark, Enum.PartType.Cylinder))
			weld(part(m, Vector3.new(0.36, 2.3, 0.36), CFrame.new(x + side * 2.85, y + 0.85, lz) * CFrame.Angles(0, 0, math.rad(side * -18)), dark, Enum.PartType.Cylinder))
			weld(part(m, Vector3.new(0.8, 0.35, 0.8), CFrame.new(x + side * 3.25, y + 0.18, lz), dark, Enum.PartType.Ball)) -- pezinho
		end
	end
	local folha = part(m, Vector3.new(4.4, 0.22, 2.9), CFrame.new(x, y + 5.15, z + 1.1) * CFrame.Angles(math.rad(-26), 0, math.rad(12)), Color3.fromRGB(80, 170, 60))
	folha.Name = "Folha"
	weld(folha)
	end -- formas proprias vs corpo de formiga
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(92, 30); bb.MaxDistance = 90; bb.StudsOffset = Vector3.new(0, 4.6, 0); bb.AlwaysOnTop = true; bb.Parent = root
	local name = Instance.new("TextLabel")
	name.Size = UDim2.new(1, 0, 0, 18); name.BackgroundTransparency = 1; name.Text = "Formiga Operaria"
	name.Font = Enum.Font.GothamBold; name.TextSize = 14; name.TextColor3 = Color3.new(1, 1, 1); name.TextStrokeTransparency = 0.3; name.Parent = bb
	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -16, 0, 9); barBg.Position = UDim2.fromOffset(8, 20)
	barBg.BackgroundColor3 = Color3.fromRGB(40, 20, 20); barBg.BorderSizePixel = 0; barBg.Parent = bb
	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromScale(1, 1); bar.BackgroundColor3 = Color3.fromRGB(230, 60, 50); bar.BorderSizePixel = 0; bar.Parent = barBg
	local ant = { model = m, root = root, hp = def.hp, maxHp = def.hp, dmg = def.dmg, drop = def.drop, killKey = def.killKey, bar = bar, home = Vector3.new(x, y + 2.4, z), target = nil, biteAt = 0, stunUntil = 0, wanderAt = 0, dest = nil, def = def, modo = def.modo, fleeUntil = 0, fleeFrom = nil, provocadoAte = 0, ang = rng:NextNumber(0, math.pi * 2), biting = false }
	m.Name = def.nome
	m:SetAttribute("Especie", def.key) -- QG-012: Descobertas.server (escaneamento) le a especie
	for _, q in ipairs(m:GetDescendants()) do
		if q:IsA("TextLabel") and q.Text == "Formiga Operaria" then q.Text = def.nome end
		if def.cor and q:IsA("BasePart") and q.Name == "Corpo" then q.Color = def.cor end
	end
	table.insert(ants, ant)
	return ant
end
]==]

task.spawn(function()
	task.wait(4)
	for i = 1, 8 do
		local a = i / 6 * math.pi * 2
		spawnAnt(math.cos(a) * rng:NextNumber(38, 68), math.sin(a) * rng:NextNumber(38, 68))
	end
	spawnAnt(-180, -120, VARIANTES.lagarta)
	spawnAnt(-230, -170, VARIANTES.lagarta)
	spawnAnt(-228, 108, VARIANTES.sapo)
	local v1 = spawnAnt(GRELHA.x + 70, GRELHA.z, VARIANTES.vespa)
	local v2 = spawnAnt(GRELHA.x - 70, GRELHA.z, VARIANTES.vespa)
	v2.ang = v1.ang + math.pi -- patrulham lados opostos
	spawnAnt(320, 150, VARIANTES.soldado)
	spawnAnt(150, -120, VARIANTES.vermelha) -- QG-022: afastada do spawn (antes (48,28), a 55 studs da tampinha)
	spawnAnt(-60, 60, VARIANTES.joaninha)
	spawnAnt(-85, 90, VARIANTES.joaninha)
	spawnAnt(90, -55, VARIANTES.joaninha)
	-- QG-012: caca pequena e inofensiva (foge de quem chega perto, solta carne crua)
	for _, p in ipairs({ { 42, 74 }, { -52, -46 }, { 112, 22 }, { -122, 12 } }) do spawnAnt(p[1], p[2], VARIANTES.grilo) end
	for _, p in ipairs({ { 132, -32 }, { -142, 72 }, { 22, 124 } }) do spawnAnt(p[1], p[2], VARIANTES.tatuzinho) end
	for _, p in ipairs({ { 30, 46 }, { 38, 52 }, { -34, 40 }, { -28, 50 }, { 56, -30 }, { -64, -22 } }) do spawnAnt(p[1], p[2], VARIANTES.pulgao) end
	print("[Quintal] criaturas nos biomas")
end)

-- QG-011: API para a Base (raid leve). spawn {x,z,variante,home} -> modelo; remover modelo.
local ServerStorage = game:GetService("ServerStorage")
local playerRoot, aplicaGolpe -- QG-018: declaradas aqui; a API de flecha (abaixo) as chama antes das definicoes
local apiCriaturas = Instance.new("BindableFunction")
apiCriaturas.Name = "CriaturasAPI"
apiCriaturas.Parent = ServerStorage
apiCriaturas.OnInvoke = function(cmd, arg, extra1, extra2, extra3)
	if cmd == "spawn" and type(arg) == "table" and VARIANTES[arg.variante] and VARIANTES[arg.variante].efemera then
		local ant = spawnAnt(arg.x, arg.z, VARIANTES[arg.variante])
		if typeof(arg.home) == "Vector3" then ant.home = arg.home end
		return ant.model
	elseif cmd == "remover" and typeof(arg) == "Instance" then
		for i, ant in ipairs(ants) do
			if ant.model == arg then table.remove(ants, i) break end
		end
		arg:Destroy()
	elseif cmd == "flecha" and typeof(arg) == "Instance" and arg:IsA("Player") then
		-- QG-017: segmento a->b da flecha; acerta a criatura mais perto do trecho (raio por tamanho). Devolve true se acertou.
		local a, b, dmg = extra1, extra2, extra3
		if typeof(a) ~= "Vector3" or typeof(b) ~= "Vector3" or type(dmg) ~= "number" then return false end
		local seg = b - a
		local len2 = math.max(seg:Dot(seg), 1e-6)
		local melhor, melhorT = nil, 2
		for _, ant in ipairs(ants) do
			if ant.hp > 0 and ant.root.Parent then
				local c = ant.root.Position
				local t = math.clamp((c - a):Dot(seg) / len2, 0, 1)
				local raio = (ant.def.forma == "soldado" and 5.5) or ((ant.def.forma == "pulgao" or ant.def.forma == "grilo") and 2.6) or 4.2
				if (a + seg * t - c).Magnitude <= raio and t < melhorT then melhor, melhorT = ant, t end
			end
		end
		if not melhor then return false end
		local pr = playerRoot(arg)
		if not pr then return false end
		aplicaGolpe(arg, pr, melhor, DadosTiers.ARCO.tipo, dmg)
		return true
	end
	return nil
end

function playerRoot(player)
	if player:GetAttribute("Caido") then return nil, nil end -- QG-014: amigo caido nao e alvo
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChildOfClass("Humanoid")
end

local function gastarStamina(player, custo)
	local atual = player:GetAttribute("Stamina") or 100
	if atual < custo then return false end
	player:SetAttribute("Stamina", atual - custo)
	return true
end
task.spawn(function()
	while true do
		task.wait(0.2)
		for _, player in ipairs(Players:GetPlayers()) do
			local atual = player:GetAttribute("Stamina") or 100
			if atual < 100 then player:SetAttribute("Stamina", math.min(100, atual + (player:GetAttribute("Adapt_folego") and 7 + Desc.EFEITOS.folego_regen or 7) + Defesa.regenEstamina(player))) end
		end
	end
end)
-- QG-012: arma na mao (Tool) define tipo e dano; sem Tool equipada cai no melhor que o jogador possui (como antes)
local Desgaste = require(game:GetService("ReplicatedStorage").Shared.Systems.Desgaste)
local function armaBase(player)
	local char = player.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	local a = tool and Desc.ARMAS[tool.Name]
	if a and player:GetAttribute("Has_" .. a.id) then return a.tipo, a.dano, a.id end
	if player:GetAttribute("Has_machado_pedra") then return "corte", 18, "machado_pedra" end
	if player:GetAttribute("Has_lanca_fibra") then return "perfuracao", 12, "lanca_fibra" end
	return "impacto", 2, nil
end
-- QG-025: arma gasta causa metade do dano
local function armaDe(player)
	local tipo, dano, id = armaBase(player)
	if Desgaste.gastoTotal(player, id) then dano *= 0.5 end
	return tipo, dano, id
end
attackRemote.OnServerEvent:Connect(function(player)
	if not gastarStamina(player, 22) then return end
	task.wait(0.28) -- windup: golpe pesa, nao e instantaneo
	local root = playerRoot(player)
	if not root then return end
	local best, bestD = nil, 16
	for _, ant in ipairs(ants) do
		if ant.hp > 0 then
			local d = (ant.root.Position - root.Position).Magnitude
			if d < bestD then best, bestD = ant, d end
		end
	end
	-- QG-013: mini-boss (Capitulo2.server) recebe o golpe se estiver mais perto que a formiga mais proxima
	-- QG-017: capitulo 3 registra o proprio chefe (ChefeAPI3); mesma regra de "mais perto que a formiga"
	for _, nomeApi in { "ChefeAPI", "ChefeAPI3", "ChefeAPI4" } do
		local chefeApi = game:GetService("ServerStorage"):FindFirstChild(nomeApi)
		if chefeApi then
			local tipoC, dmgC, idC = armaDe(player)
			if chefeApi:Invoke("golpe", player, tipoC, dmgC, best and bestD or nil) then
				Desgaste.usar(player, idC)
				return
			end
		end
	end
	if not best then return end
	local tipo, dmg, id = armaDe(player)
	aplicaGolpe(player, root, best, tipo, dmg)
	Desgaste.usar(player, id)
end)
-- QG-017: dano em uma criatura (corpo a corpo e flecha usam o mesmo caminho)
aplicaGolpe = function(player, root, best, tipo, dmg)
	-- QG-012: tipo da arma na mao x fraqueza/resistencia da especie (Descobertas.CRIATURAS)
	local info = Desc.CRIATURAS[best.def.key]
	local etiqueta = ""
	if info then
		if table.find(info.fraco, tipo) then
			dmg *= player:GetAttribute("Adapt_faro") and Desc.EFEITOS.faro_mult_fraqueza or Desc.MULT_FRAQUEZA
			etiqueta = "FRAQUEZA!"
			player:SetAttribute("Prog_fraqueza", (player:GetAttribute("Prog_fraqueza") or 0) + 1)
		elseif table.find(info.resiste, tipo) then
			dmg *= Desc.MULT_RESISTE
			etiqueta = "RESISTE"
		end
	end
	if player:GetAttribute("Adapt_garra") then dmg *= Desc.EFEITOS.garra_dano end
	local crit = best.stunUntil > os.clock()
	if crit then dmg *= 2 end
	dmg = math.max(1, math.floor(dmg + 0.5))
	best.hp -= dmg
	piscar(best)
	-- QG-010: atacada, a passiva foge; as demais (sapo parado, etc.) passam a perseguir quem bateu
	best.provocadoAte = os.clock() + 8
	if best.modo == "passivo" then
		best.fleeUntil = os.clock() + 8
		best.fleeFrom = root.Position
	end
	-- QG-012: enxame defende a especie. Vizinhas da mesma especie (60 studs) ficam hostis (neutras) ou fogem (passivas).
	local alertou = false
	for _, outra in ipairs(ants) do
		if outra ~= best and outra.hp > 0 and outra.def == best.def and (outra.root.Position - best.root.Position).Magnitude <= 60 then
			if outra.modo == "passivo" then
				outra.fleeUntil = os.clock() + 8
				outra.fleeFrom = root.Position
			else
				outra.provocadoAte = os.clock() + 12
				if outra.modo == "neutro" then alertou = true end
			end
		end
	end
	best.bar.Size = UDim2.fromScale(math.max(best.hp, 0) / best.maxHp, 1)
	dmgRemote:FireClient(player, dmg, crit and "CRITICO" or etiqueta, best.root.Position)
	if alertou and best.hp > 0 then dmgRemote:FireClient(player, 0, "ENXAME ALERTADO!", best.root.Position + Vector3.new(0, 4, 0)) end
	if best.hp <= 0 then
		player:SetAttribute(best.killKey, (player:GetAttribute(best.killKey) or 0) + 1)
		player:SetAttribute("Prog_caca", (player:GetAttribute("Prog_caca") or 0) + 1)
		player:SetAttribute("XP", (player:GetAttribute("XP") or 0) + math.ceil(best.maxHp / 10)) -- QG-024: recompensa por presa
		player:SetAttribute("Inv_" .. best.drop, (player:GetAttribute("Inv_" .. best.drop) or 0) + (best.def.dropQtd or 2))
		player:SetAttribute("Inv_fibra", (player:GetAttribute("Inv_fibra") or 0) + 1)
		local extra = best.def.dropExtra -- QG-018: chance de item raro (perola da barata-d'agua)
		if extra and math.random() < extra.chance then
			Util.addInv(player, extra.item, extra.qtd)
			Util.avisar(player, "Perola de Orvalho", extra.qtd, Util.inv(player, extra.item), extra.item)
		end
		local carne = carneBase(best.def)
		if carne > 0 then
			if player:GetAttribute("Adapt_faro") then carne += Desc.EFEITOS.faro_carne end
			Util.addInv(player, "carne_crua", carne)
			Util.avisar(player, "Carne Crua", carne, Util.inv(player, "carne_crua"), "carne_crua")
		end
		local home, def = best.home, best.def
		best.model:Destroy()
		local i = table.find(ants, best)
		if i then table.remove(ants, i) end
		if not def.efemera then task.delay(30, function() spawnAnt(home.X, home.Z, def) end) end -- volta como a mesma criatura (e nao formiga generica)
	end
end
dodgeRemote.OnServerEvent:Connect(function(player)
	if not gastarStamina(player, player:GetAttribute("Adapt_folego") and Desc.EFEITOS.folego_esquiva or 30) then return end
	player:SetAttribute("DodgeUntil", os.clock() + 0.45)
	local root = playerRoot(player)
	if root then root.AssemblyLinearVelocity += root.CFrame.LookVector * 42 + Vector3.new(0, 8, 0) end
end)
parryRemote.OnServerEvent:Connect(function(player)
	-- QG-021: o cliente dispara E mesmo com ProximityPrompt (pegar/reviver); sem criatura viva por perto nao gasta nada
	local root = playerRoot(player)
	if not root then return end
	local perto = false
	for _, ant in ipairs(ants) do
		if ant.hp > 0 and ant.root.Parent and (ant.root.Position - root.Position).Magnitude < 40 then perto = true break end
	end
	if not perto then return end
	if not gastarStamina(player, 15) then return end
	player:SetAttribute("ParryUntil", os.clock() + 0.35)
end)

-- mordida em corrotina propria: o laco de IA nao trava durante o telegrafo
local function morder(ant, alvo, mult)
	ant.biting = true
	ant.biteStart = os.clock()
	local noite = workspace:GetAttribute("Noite") or 0
	for _, q in ipairs(ant.model:GetDescendants()) do
		if q:IsA("BasePart") and q.Transparency < 1 then q.Material = Enum.Material.Neon end
	end
	task.wait(0.55 * (1 - 0.25 * noite)) -- telegrafo: brilha antes de morder; mais curto a noite
	if ant.hp > 0 and ant.model.Parent then
		ant.golpeAt = os.clock() -- anima o avanco do golpe
		for _, q in ipairs(ant.model:GetDescendants()) do
			if q:IsA("BasePart") and q.Transparency < 1 then q.Material = Enum.Material.SmoothPlastic end
		end
		local root, hum = playerRoot(alvo)
		if root and (root.Position - ant.root.Position).Magnitude < 14 then
			local estado = Defesa.avalia(alvo, os.clock()) -- QG-017: aparar (E), escudo erguido, bloqueio perfeito
				if estado == "perfeito" then
					ant.stunUntil = os.clock() + DadosTiers.ESCUDO.stun_formiga + Defesa.stunExtra(alvo)
					Defesa.perfeito(alvo)
					dmgRemote:FireClient(alvo, 0, "BLOQUEIO PERFEITO!", ant.root.Position)
				elseif estado == "parry" then
				ant.stunUntil = os.clock() + 3 + Defesa.stunExtra(alvo)
				alvo:SetAttribute("Prog_bloqueio", (alvo:GetAttribute("Prog_bloqueio") or 0) + 1) -- QG-012: progresso da adaptacao Casco
				dmgRemote:FireClient(alvo, 0, "PARRY! ATORDOADO", ant.root.Position)
			elseif os.clock() >= (alvo:GetAttribute("DodgeUntil") or 0) then
				local dmg = math.ceil(ant.dmg * mult * Defesa.multArmadura(alvo))
				if estado == "bloqueio" then dmg = math.ceil(dmg * Defesa.bloqueio(alvo)) end
				if alvo:GetAttribute("Adapt_casco") then dmg = math.ceil(dmg * Desc.EFEITOS.casco_reducao) end
				if hum then hum:TakeDamage(dmg) end
				if ant.def.o2 and alvo:GetAttribute("Submerso") then -- QG-018: mordida de girino rouba ar (Mergulho.luau consome O2Golpe)
					alvo:SetAttribute("O2Golpe", (alvo:GetAttribute("O2Golpe") or 0) + ant.def.o2)
				end
				dmgRemote:FireClient(alvo, dmg, estado == "bloqueio" and "BLOQUEOU" or "MORDIDA", root.Position)
			else
				dmgRemote:FireClient(alvo, 0, "ESQUIVOU", root.Position)
			end
		end
	end
	ant.biting = false
end

local ENTROU = setmetatable({}, { __mode = "k" }) -- QG-022: player -> os.clock() da 1a vez que a IA o viu
local GRACA_SPAWN, RAIO_GRACA = 300, 80 -- segundos de protecao e raio (studs) em volta da tampinha (0,0)

-- QG-010: IA por modo. Noite (workspace "Noite" 0..1) deixa hostis mais longe, mais rapidos e mais fortes;
-- jogador com luz de refugio (Player "Refugio" x noite >= 0.5) e ignorado pelas criaturas.
task.spawn(function()
	while true do
		task.wait(0.25)
		local agora = os.clock()
		local noite = workspace:GetAttribute("Noite") or 0
		-- QG-015: raiz de cada jogador resolvida 1x por tick (antes: ate 3x por criatura)
		local jogadores, raizes = Players:GetPlayers(), {}
		for _, pl in ipairs(jogadores) do
			raizes[pl] = playerRoot(pl)
			if not ENTROU[pl] then ENTROU[pl] = agora end
		end
		for _, ant in ipairs(table.clone(ants)) do
			local okIA, erroIA = pcall(function() -- QG-019: erro numa criatura nao derruba a IA de todas
			if ant.hp > 0 and ant.root.Parent then
				local def, modo = ant.def, ant.modo
				local hostil = modo ~= "passivo" and modo ~= "neutro" or agora < ant.provocadoAte
				local vel = def.vel or 2.1
				local alcance = def.alcance or 42
				local mult = 1
				local cd = 1.9
				if hostil then
					vel *= 1 + 0.6 * noite
					alcance *= 1 + 0.7 * noite
					mult = 1 + 0.25 * noite
					cd *= 1 - 0.3 * noite
				end
				if agora < ant.provocadoAte then alcance = math.max(alcance, 40) end

				local nearest, nd = nil, math.huge
				if hostil then
					for _, player in ipairs(jogadores) do
						local root = raizes[player]
						if root then
							local d = (root.Position - ant.root.Position).Magnitude
							local seguro = (player:GetAttribute("Refugio") or 0) * noite >= 0.5 and agora >= ant.provocadoAte
							-- QG-022: spawn seguro. Nos primeiros minutos ninguem hostil mira quem esta a <100 studs da tampinha
							-- nem sai de perto dela (<80); criatura provocada pelo jogador ignora a regra.
							if agora >= ant.provocadoAte and agora - (ENTROU[player] or agora) < GRACA_SPAWN then
								local rp, ap = root.Position, ant.root.Position
								if math.sqrt(rp.X * rp.X + rp.Z * rp.Z) < RAIO_GRACA + 20 or math.sqrt(ap.X * ap.X + ap.Z * ap.Z) < RAIO_GRACA then seguro = true end
							end
							if not seguro and d < alcance and d < nd then nearest, nd = player, d end
						end
					end
				end

				-- QG-012: bicho medroso foge de quem chega perto, sem precisar ser atacado
				local susto = nil
				if modo == "passivo" and def.medroso then
					for _, player in ipairs(jogadores) do
						local root = raizes[player]
						if root and (root.Position - ant.root.Position).Magnitude < def.medroso then susto = root.Position break end
					end
				end

				local dest, passo = nil, vel
				if agora < ant.stunUntil then
					dest = nil
				elseif modo == "passivo" and agora < ant.fleeUntil and ant.fleeFrom then
					-- atacada: foge do agressor (so isso, nunca revida)
					local away = Vector3.new(ant.root.Position.X - ant.fleeFrom.X, 0, ant.root.Position.Z - ant.fleeFrom.Z)
					if away.Magnitude < 1 then away = Vector3.new(1, 0, 0) end
					dest = ant.root.Position + away.Unit * 30
					passo = 2.6
				elseif susto then
					local away = Vector3.new(ant.root.Position.X - susto.X, 0, ant.root.Position.Z - susto.Z)
					if away.Magnitude < 1 then away = Vector3.new(1, 0, 0) end
					dest = ant.root.Position + away.Unit * 24
					passo = 3.2
				elseif nearest then
					local root = raizes[nearest] or playerRoot(nearest)
					dest = root.Position
					if nd < 8 and agora > ant.biteAt and not ant.biting then
						ant.biteAt = agora + cd
						task.spawn(morder, ant, nearest, mult)
					end
				elseif modo == "patrulha" then
					-- vespa: orbita o ponto (churrasqueira), sempre em movimento
					ant.ang += 0.09
					local c = def.centro
					dest = Vector3.new(c.X + math.cos(ant.ang) * def.raioPatrulha, 0, c.Z + math.sin(ant.ang) * def.raioPatrulha)
					passo = vel * 0.8
				elseif modo == "emboscada" then
					-- sapo: parado no lugar; depois de uma perseguicao volta pra casa e fica quieto
					local casa = Vector3.new(ant.home.X, ant.root.Position.Y, ant.home.Z)
					if (casa - ant.root.Position).Magnitude > 4 then dest = casa end
				elseif modo == "passivo" then
					-- joaninha pastando: anda pouco, para muito, nunca ataca
					if agora > ant.wanderAt then
						ant.wanderAt = agora + rng:NextNumber(4, 9)
						if rng:NextNumber() < 0.45 then
							ant.dest = nil -- pasta parada
						else
							ant.dest = ant.home + Vector3.new(rng:NextNumber(-14, 14), 0, rng:NextNumber(-14, 14))
						end
					end
					dest = ant.dest
				else
					if agora > ant.wanderAt then
						ant.wanderAt = agora + rng:NextNumber(3, 6)
						ant.dest = ant.home + Vector3.new(rng:NextNumber(-26, 26), 0, rng:NextNumber(-26, 26))
					end
					dest = ant.dest
				end
				if dest then
					-- QG-018: bicho nadador (girino) acompanha a profundidade de quem persegue e volta a superficie (home.Y) depois
					local ty = ant.root.Position.Y
					if def.nada3d then
						ty = nearest and math.clamp(dest.Y, Cap4.AGUA_Y - 14, Cap4.AGUA_Y - 1) or ant.home.Y
					end
					local flat = Vector3.new(dest.X, ty, dest.Z)
					local dir = flat - ant.root.Position
					if dir.Magnitude > 3 then
						local novo = ant.root.Position + dir.Unit * math.min(passo, dir.Magnitude)
						-- QG-018: bicho da poça nao sai d'agua (girino dentro; barata ate 10 studs da margem)
						if not def.aguaMargem or Cap4.naPoca(novo.X, novo.Z, def.aguaMargem) then
							ant.movAt = agora
							ant.root.CFrame = CFrame.lookAt(novo, flat)
						end
					end
				end
			end
			end)
			if not okIA then warn("[Quintal] Combat IA: " .. tostring(erroIA)) end
		end
	end
end)
