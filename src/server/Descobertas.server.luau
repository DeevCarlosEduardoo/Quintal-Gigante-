-- QG-012 descoberta e progressao: Mesa de Campo (analisar -> receita + Conhecimento), armas novas, grama cortavel,
-- rochas quebraveis, escaneamento de criaturas (carta), comida (carne) e adaptacoes ganhas jogando.
-- Servidor valida tudo; o cliente (CampoCliente) so mostra e pede. Estado vive em data.discoveries (SaveService.cache).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SaveService = require(script.Parent.SaveService)
local Util = require(ReplicatedStorage.Shared.Systems.Util)
local Desgaste = require(ReplicatedStorage.Shared.Systems.Desgaste)
local Desc = require(ReplicatedStorage.Shared.Data.Descobertas)
local DadosBiomas = require(ReplicatedStorage.Shared.Data.Biomas)

local V3, rgb, rad = Vector3.new, Color3.fromRGB, math.rad
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local function novoRemote(nome: string): RemoteEvent
	local r = Instance.new("RemoteEvent")
	r.Name = nome
	r.Parent = remotes
	return r
end
local campoRemote = novoRemote("Campo") -- cliente -> servidor: acao, a, b
local msgRemote = novoRemote("CampoMsg") -- servidor -> cliente: texto, ok
local cartaRemote = novoRemote("Carta") -- servidor -> cliente: chave da especie, nova, ganhoK

local PROGS = { "Prog_bloqueio", "Prog_corrida", "Prog_caca", "Prog_fraqueza" }
local dadosDe: { [Player]: any } = {} -- player -> data.discoveries (tabela viva do save)

local function msg(player: Player, texto: string, ok: boolean?)
	msgRemote:FireClient(player, texto, ok ~= false)
end

local function raizDe(player: Player): BasePart?
	local c = player.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if r and h and h.Health > 0 then return r :: BasePart end
	return nil
end

local function num(v: any): boolean
	return typeof(v) == "number" and v == v and math.abs(v) < 1e6
end

-- ===== estado: carrega do save e espelha em atributos (o cliente le so atributos) =====
local function livre(d: any, id: string): boolean
	for item, m in Desc.MATERIAIS do
		if m.libera == id and d.estudados[item] then return true end
	end
	return false
end

local function slotsDe(d: any): number
	return Desc.SLOTS_BASE + (d.slotExtra and 1 or 0)
end

local function espelha(player: Player, d: any)
	player:SetAttribute("Conhecimento", d.k)
	player:SetAttribute("SlotsAdapt", slotsDe(d))
	for item in Desc.MATERIAIS do
		player:SetAttribute("Estudado_" .. item, d.estudados[item] and true or nil)
	end
	for id in Desc.RECEITAS do
		player:SetAttribute("Livre_" .. id, livre(d, id) and true or nil)
	end
	for key in Desc.CRIATURAS do
		player:SetAttribute("Carta_" .. key, d.cartas[key] and true or nil)
	end
	for id in Desc.ADAPTACOES do
		player:SetAttribute("Ganha_" .. id, d.ganhas[id] and true or nil)
		player:SetAttribute("Adapt_" .. id, (d.ganhas[id] and d.equipadas[id]) and true or nil)
	end
end

local function carregar(player: Player)
	local t0 = os.clock()
	while not SaveService.cache[player] and player.Parent and os.clock() - t0 < 20 do task.wait(0.25) end
	local data = SaveService.cache[player]
	if not data or not player.Parent then return end
	if type(data.discoveries) ~= "table" then data.discoveries = {} end
	local d = data.discoveries
	d.k = num(d.k) and math.max(0, math.floor(d.k)) or 0
	for _, campo in { "estudados", "cartas", "ganhas", "equipadas", "prog" } do
		if type(d[campo]) ~= "table" then d[campo] = {} end
	end
	d.slotExtra = d.slotExtra == true
	-- limpa lixo de save antigo/adulterado
	for item in d.estudados do if not Desc.MATERIAIS[item] then d.estudados[item] = nil end end
	for key in d.cartas do if not Desc.CRIATURAS[key] then d.cartas[key] = nil end end
	for id in d.ganhas do if not Desc.ADAPTACOES[id] then d.ganhas[id] = nil end end
	local usados = 0
	for id in d.equipadas do
		if not Desc.ADAPTACOES[id] or not d.ganhas[id] or usados >= slotsDe(d) then d.equipadas[id] = nil else usados += 1 end
	end
	for _, nome in PROGS do
		local salvo = num(d.prog[nome]) and d.prog[nome] or 0
		d.prog[nome] = salvo
		player:SetAttribute(nome, math.max(player:GetAttribute(nome) or 0, salvo))
	end
	dadosDe[player] = d
	espelha(player, d)
	print(string.format("[Quintal] descobertas de %s carregadas (%d Conhecimento) em %.2fs", player.Name, d.k, os.clock() - t0))
end

local function ganhaConhecimento(player: Player, d: any, n: number)
	d.k += n
	player:SetAttribute("Conhecimento", d.k)
end

-- ===== adaptacoes: progresso vem dos atributos Prog_* (Combat e corrida) =====
local function checaAdaptacoes(player: Player)
	local d = dadosDe[player]
	if not d then return end
	for _, id in Desc.ORDEM_ADAPTACOES do
		local a = Desc.ADAPTACOES[id]
		if not d.ganhas[id] and (player:GetAttribute(a.prog) or 0) >= a.meta then
			d.ganhas[id] = true
			player:SetAttribute("Ganha_" .. id, true)
			msg(player, "Adaptacao conquistada: " .. a.nome .. "! Equipe no Caderno de Campo (M).", true)
		end
	end
end

local function observaProgresso(player: Player)
	for _, nome in PROGS do
		player:GetAttributeChangedSignal(nome):Connect(function()
			local d = dadosDe[player]
			if d then d.prog[nome] = player:GetAttribute(nome) or 0 end
			checaAdaptacoes(player)
		end)
	end
end

-- correr: distancia horizontal em velocidade de corrida (anti-teleporte: ignora saltos grandes)
task.spawn(function()
	local ultimo: { [Player]: Vector3 } = {}
	local acum: { [Player]: number } = {}
	while true do
		task.wait(0.5)
		for _, player in Players:GetPlayers() do
			local raiz = raizDe(player)
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if raiz and hum and dadosDe[player] then
				local p = raiz.Position
				local antes = ultimo[player]
				ultimo[player] = p
				if antes and hum.MoveDirection.Magnitude > 0.1 and hum.FloorMaterial ~= Enum.Material.Air then
					local dist = (V3(p.X, 0, p.Z) - V3(antes.X, 0, antes.Z)).Magnitude
					if dist >= 6 and dist <= 30 then
						acum[player] = (acum[player] or 0) + dist
						if acum[player] >= 10 then
							local inteiro = math.floor(acum[player])
							acum[player] -= inteiro
							player:SetAttribute("Prog_corrida", (player:GetAttribute("Prog_corrida") or 0) + inteiro)
						end
					end
				end
			else
				ultimo[player] = nil
			end
		end
	end
end)

-- ===== ferramentas novas (martelo, faca, lanca de quitina), recriadas a cada respawn =====
local function parte(pai: Instance, size: Vector3, cf: CFrame, cor: Color3, mat: Enum.Material?, forma: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Size, p.CFrame, p.Color = size, cf, cor
	p.Material = mat or Enum.Material.SmoothPlastic
	if forma then p.Shape = forma end
	p.CanCollide, p.Massless = false, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = pai
	return p
end

local function solda(handle: Part, p: Part)
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = handle, p
	w.Parent = p
end

local CONSTROI = {
	martelo_pedra = function(tool: Tool, handle: Part)
		handle.Size = V3(0.4, 3.4, 0.4)
		solda(handle, parte(tool, V3(1.5, 1.1, 1.1), CFrame.new(0, 1.9, 0), rgb(128, 128, 136), Enum.Material.Rock))
		solda(handle, parte(tool, V3(1.7, 0.3, 1.3), CFrame.new(0, 1.35, 0), rgb(90, 170, 60), Enum.Material.Grass)) -- amarra de fibra
	end,
	faca_vidro = function(tool: Tool, handle: Part)
		handle.Size = V3(0.35, 2.2, 0.35)
		local lamina = Instance.new("WedgePart")
		lamina.Size = V3(0.2, 2, 0.8)
		lamina.CFrame = CFrame.new(0, 2.1, 0)
		lamina.Color, lamina.Material, lamina.Transparency = rgb(170, 222, 236), Enum.Material.Glass, 0.2
		lamina.CanCollide, lamina.Massless = false, true
		lamina.Parent = tool
		solda(handle, lamina)
		solda(handle, parte(tool, V3(0.5, 0.5, 0.5), CFrame.new(0, 1.2, 0), rgb(90, 170, 60), Enum.Material.Grass, Enum.PartType.Cylinder))
	end,
	lanca_quitina = function(tool: Tool, handle: Part)
		handle.Size = V3(0.3, 5.2, 0.3)
		local ponta = Instance.new("WedgePart")
		ponta.Size = V3(0.6, 1.9, 0.6)
		ponta.CFrame = CFrame.new(0, 3.5, 0)
		ponta.Color, ponta.Material = rgb(96, 62, 42), Enum.Material.SmoothPlastic
		ponta.Reflectance = 0.12
		ponta.CanCollide, ponta.Massless = false, true
		ponta.Parent = tool
		solda(handle, ponta)
		solda(handle, parte(tool, V3(0.48, 0.6, 0.48), CFrame.new(0, 2.5, 0), rgb(90, 170, 60), Enum.Material.Grass, Enum.PartType.Cylinder))
	end,
}

-- acoes de swing (definidas abaixo; ligadas ao Tool.Activated)
local cortarGrama, quebrarRocha

local function ligar(player: Player, tool: Instance)
	if not tool:IsA("Tool") then return end
	local arma = Desc.ARMAS[tool.Name]
	if not arma or tool:GetAttribute("CampoLig") then return end
	tool:SetAttribute("CampoLig", true)
	tool.Activated:Connect(function()
		-- QG-025: so gasta quando cortou/acertou de fato
		local usou = arma.corta and cortarGrama(player, arma.id)
		if arma.quebra then usou = quebrarRocha(player, arma.id) or usou end
		if usou then Desgaste.usar(player, arma.id) end
	end)
end

local function darFerramentas(player: Player)
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack then return end
	for id, constroi in CONSTROI do
		local nome = Desc.RECEITAS[id].nome
		if player:GetAttribute("Has_" .. id) and not backpack:FindFirstChild(nome) and not (player.Character and player.Character:FindFirstChild(nome)) then
			local tool = Instance.new("Tool")
			tool.Name = nome
			tool.RequiresHandle = true
			tool.CanBeDropped = false
			local handle = parte(tool, V3(0.35, 3.6, 0.35), CFrame.new(), rgb(120, 82, 50), Enum.Material.Wood, Enum.PartType.Cylinder)
			handle.Name = "Handle"
			constroi(tool, handle)
			tool.Parent = backpack
		end
	end
	-- liga machado/faca/martelo (inclusive os de Equip.server) ao swing
	for _, t in backpack:GetChildren() do ligar(player, t) end
	if player.Character then
		for _, t in player.Character:GetChildren() do ligar(player, t) end
	end
end

-- ===== grama cortavel de verdade =====
-- indice espacial das laminas (GramaGigante + CapimTrilha). Cortar esconde as partes; volta em 90 s.
local CELULA = 16
local grade: { [number]: { BasePart } } = {}
local ordem: { [BasePart]: { arr: { BasePart }, i: number } } = {}
local cortadas: { [BasePart]: number } = {}
local function chaveCelula(cx: number, cz: number): number
	return (cx + 2048) * 8192 + (cz + 2048)
end

local function indexaGrama()
	local quintal = workspace:WaitForChild("Quintal", 60)
	if not quintal then return end
	quintal:WaitForChild("LataInterior", 90) -- ultimo bloco do mundo: grama ja existe
	local total = 0
	for _, nome in { "GramaGigante", "CapimTrilha" } do
		local pasta = quintal:FindFirstChild(nome, true)
		if pasta then
			local arr = {}
			for _, p in pasta:GetChildren() do
				if p:IsA("BasePart") then table.insert(arr, p) end
			end
			for i, p in arr do
				local c = chaveCelula(math.floor(p.Position.X / CELULA), math.floor(p.Position.Z / CELULA))
				grade[c] = grade[c] or {}
				table.insert(grade[c], p)
				ordem[p] = { arr = arr, i = i }
				total += 1
			end
		end
	end
	print("[Quintal] grama cortavel indexada: " .. total .. " partes")
end
task.spawn(indexaGrama)

local ultimoSwing: { [Player]: number } = {}

cortarGrama = function(player: Player, id: string)
	local agora = os.clock()
	if agora - (ultimoSwing[player] or 0) < 0.7 then return end
	ultimoSwing[player] = agora
	local raiz = raizDe(player)
	if not raiz then return end
	local alvo = raiz.Position + raiz.CFrame.LookVector * 7
	local R = 9
	local cx, cz = math.floor(alvo.X / CELULA), math.floor(alvo.Z / CELULA)
	local sementes: { BasePart } = {}
	for dx = -1, 1 do
		for dz = -1, 1 do
			local cel = grade[chaveCelula(cx + dx, cz + dz)]
			if cel then
				for _, p in cel do
					if not cortadas[p] and p.Position.Y < raiz.Position.Y + 14 then
						local dxp, dzp = p.Position.X - alvo.X, p.Position.Z - alvo.Z
						if dxp * dxp + dzp * dzp <= R * R then table.insert(sementes, p) end
					end
				end
			end
		end
	end
	if #sementes == 0 then return end
	local n = 0
	local function corta(p: BasePart)
		if cortadas[p] then return end
		cortadas[p] = p.Transparency
		p.Transparency = 1
		n += 1
		task.delay(90, function()
			if p.Parent and cortadas[p] then
				p.Transparency = cortadas[p]
				cortadas[p] = nil
			end
		end)
	end
	for _, s in sementes do
		corta(s)
		-- laminas sao partes consecutivas na pasta: leva junto o resto da mesma lamina (ponta nao fica flutuando)
		local o = ordem[s]
		if o then
			for j = math.max(1, o.i - 3), math.min(#o.arr, o.i + 3) do
				local q = o.arr[j]
				local dh = V3(q.Position.X - s.Position.X, 0, q.Position.Z - s.Position.Z).Magnitude
				if q ~= s and dh <= 45 then corta(q) end
			end
		end
	end
	local fibras = Desgaste.gastoTotal(player, id) and 1 or math.clamp(math.floor(#sementes / 4), 1, 3)
	Util.addInv(player, "fibra", fibras)
	Util.avisar(player, "Fibra", fibras, Util.inv(player, "fibra"), "fibra")
	return true
end

-- ===== rochas grandes: so o Martelo de Pedra quebra =====
local pastaRochas = Instance.new("Folder")
pastaRochas.Name = "RochasGrandes"
pastaRochas.Parent = workspace

local terraParams = RaycastParams.new()
terraParams.FilterDescendantsInstances = { workspace.Terrain }
terraParams.FilterType = Enum.RaycastFilterType.Include
terraParams.IgnoreWater = false

local ROCHA_VIDA = 3
local rochas: { Model } = {}

local function montaRocha(x: number, y: number, z: number): Model
	local m = Instance.new("Model")
	m.Name = "Rocha Grande"
	m:SetAttribute("Vida", ROCHA_VIDA)
	local base = CFrame.new(x, y, z) * CFrame.Angles(0, rad((x * 7 + z * 3) % 360), 0)
	local cinza = { rgb(128, 128, 134), rgb(150, 146, 140), rgb(110, 108, 116), rgb(138, 132, 126) }
	local blocos = {
		{ V3(11, 7, 9), CFrame.new(0, 2.6, 0) * CFrame.Angles(rad(8), rad(20), rad(-6)) },
		{ V3(8, 6, 7), CFrame.new(3.4, 2.1, 2.2) * CFrame.Angles(rad(-14), rad(55), rad(18)) },
		{ V3(7, 5, 6), CFrame.new(-3.6, 1.8, -2) * CFrame.Angles(rad(12), rad(-35), rad(22)) },
		{ V3(5, 4.5, 5), CFrame.new(-0.5, 6, 0.6) * CFrame.Angles(rad(-20), rad(70), rad(-14)) },
	}
	for i, b in blocos do
		local p = Util.parte(m, b[1], base * b[2], cinza[i], Enum.Material.Rock, "Bloco", { sombra = true })
		p:SetAttribute("Cor", p.Color)
	end
	m.PrimaryPart = m:FindFirstChild("Bloco") :: BasePart
	-- rotulo flutuante: avisa que precisa do martelo (quebrar e com a arma na mao, sem prompt)
	local ancora = Util.parte(m, V3(2, 2, 2), base * CFrame.new(0, 9, 0), rgb(255, 255, 255), nil, "Anchor", { transparency = 1, collide = false })
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(190, 24)
	bb.MaxDistance = 40
	bb.AlwaysOnTop = true
	bb.Parent = ancora
	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.fromScale(1, 1)
	txt.BackgroundTransparency = 1
	txt.Text = "Rocha Grande - use o Martelo"
	txt.Font = Enum.Font.GothamBold
	txt.TextSize = 14
	txt.TextColor3 = Color3.new(1, 1, 1)
	txt.TextStrokeTransparency = 0.3
	txt.Parent = bb
	m.Parent = pastaRochas
	return m
end

local function chaoRocha(x: number, z: number): number?
	if math.abs(x) > DadosBiomas.LIMITE_X - 40 or z > DadosBiomas.LIMITE_Z_SUL - 40 or z < DadosBiomas.LIMITE_Z_NORTE + 40 then return nil end
	local h = workspace:Raycast(V3(x, 1200, z), V3(0, -1400, 0), terraParams)
	if not h or h.Material == Enum.Material.Water or h.Position.Y < -5 then return nil end
	return h.Position.Y
end

local function espalhaRochas()
	local quintal = workspace:WaitForChild("Quintal", 60)
	if quintal then quintal:WaitForChild("LataInterior", 90) end
	task.wait(4) -- recursos e props assentam primeiro
	local B = DadosBiomas.porId
	local focos = {
		{ 0, 0, 45, 130, 5 }, { B.Calcada.x, B.Calcada.z - 40, 20, 90, 3 }, { B.Areal.x, B.Areal.z + 30, 20, 90, 3 },
		{ -180, 60, 10, 80, 2 }, { 220, 40, 10, 80, 2 }, { B.Horta.x, B.Horta.z, 30, 100, 2 },
	}
	local rng = Random.new(1221)
	local params = OverlapParams.new()
	params.FilterDescendantsInstances = { pastaRochas }
	params.FilterType = Enum.RaycastFilterType.Exclude
	local feitas = 0
	for _, f in focos do
		for _ = 1, f[5] do
			for _ = 1, 20 do
				local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(f[3], f[4])
				local x, z = f[1] + math.cos(a) * d, f[2] + math.sin(a) * d
				local y = chaoRocha(x, z)
				if y and #workspace:GetPartBoundsInRadius(V3(x, y + 4, z), 9, params) == 0 then
					-- terreno plano em volta (nao enterra nem flutua)
					local y2, y3 = chaoRocha(x + 7, z), chaoRocha(x - 7, z + 7)
					if y2 and y3 and math.abs(y2 - y) < 3 and math.abs(y3 - y) < 3 then
						local m = montaRocha(x, y - 0.8, z)
						m:SetAttribute("X", x)
						m:SetAttribute("Y", y - 0.8)
						m:SetAttribute("Z", z)
						table.insert(rochas, m)
						feitas += 1
						break
					end
				end
			end
		end
	end
	print("[Quintal] rochas grandes: " .. feitas)
end
task.spawn(espalhaRochas)

local function quebraRocha(m: Model, player: Player)
	local x, y, z = m:GetAttribute("X"), m:GetAttribute("Y"), m:GetAttribute("Z")
	local i = table.find(rochas, m)
	if i then table.remove(rochas, i) end
	m:Destroy()
	local pedras = math.random(5, 7)
	Util.addInv(player, "pedra", pedras)
	Util.avisar(player, "Pedra", pedras, Util.inv(player, "pedra"), "pedra")
	if math.random() < 0.3 then
		Util.addInv(player, "vidro", 1)
		Util.avisar(player, "Vidro", 1, Util.inv(player, "vidro"), "vidro")
	end
	msg(player, "A rocha se partiu em pedras!", true)
	task.delay(150, function() -- volta sozinha
		if type(x) == "number" and type(y) == "number" and type(z) == "number" then
			local novo = montaRocha(x, y, z)
			novo:SetAttribute("X", x)
			novo:SetAttribute("Y", y)
			novo:SetAttribute("Z", z)
			table.insert(rochas, novo)
		end
	end)
end

quebrarRocha = function(player: Player, id: string)
	local agora = os.clock()
	if agora - (ultimoSwing[player] or 0) < 0.7 then return end
	ultimoSwing[player] = agora
	local raiz = raizDe(player)
	if not raiz then return end
	local melhor: Model?, melhorD = nil, 17
	for _, m in rochas do
		if m.Parent and m.PrimaryPart then
			local v = m.PrimaryPart.Position - raiz.Position
			local d = v.Magnitude
			-- na frente do jogador (cone largo) e perto
			if d < melhorD and (d < 9 or v.Unit:Dot(raiz.CFrame.LookVector) > 0.3) then melhor, melhorD = m, d end
		end
	end
	if not melhor then return end
	local forca = Desgaste.gastoTotal(player, id) and 0.5 or 1
	local vida = (melhor:GetAttribute("Vida") or ROCHA_VIDA) - forca
	melhor:SetAttribute("Vida", vida)
	if vida <= 0 then
		quebraRocha(melhor, player)
	else
		for _, p in melhor:GetChildren() do
			if p:IsA("BasePart") and p.Name == "Bloco" then
				p.Color = rgb(215, 205, 190) -- faisca de impacto, volta ja
				task.delay(0.12, function() local c = p:GetAttribute("Cor") if p.Parent and c then p.Color = c end end)
			end
		end
		local faltam = math.ceil(vida / forca)
		msg(player, "A rocha rachou! (" .. faltam .. " golpe" .. (faltam > 1 and "s" or "") .. ")", true)
	end
	return true
end

-- ===== escaneamento de criatura -> carta =====
local ultimoScan: { [Player]: number } = {}
local function escanear(player: Player, dir: any)
	local d = dadosDe[player]
	if not d then return end
	if os.clock() - (ultimoScan[player] or 0) < 1 then return end
	ultimoScan[player] = os.clock()
	if typeof(dir) ~= "Vector3" or not num(dir.X) or not num(dir.Y) or not num(dir.Z) or dir.Magnitude < 0.5 or dir.Magnitude > 1.5 then return end
	dir = dir.Unit
	local raiz = raizDe(player)
	local pasta = workspace:FindFirstChild("Criaturas")
	if not raiz or not pasta then return end
	local melhor: string?, melhorDot = nil, 0.93
	for _, m in pasta:GetChildren() do
		local esp = m:GetAttribute("Especie")
		local r = m:FindFirstChild("Root")
		if typeof(esp) == "string" and Desc.CRIATURAS[esp] and r and r:IsA("BasePart") then
			local v = r.Position - raiz.Position
			if v.Magnitude <= 70 and v.Magnitude > 0.5 then
				local dot = v.Unit:Dot(dir)
				if dot > melhorDot then melhor, melhorDot = esp, dot end
			end
		end
	end
	if not melhor then
		msg(player, "Nenhuma criatura na mira. Aponte a camera para o bicho (ate 70 studs).", false)
		return
	end
	local nova = not d.cartas[melhor]
	if nova then
		d.cartas[melhor] = true
		player:SetAttribute("Carta_" .. melhor, true)
		ganhaConhecimento(player, d, Desc.K_ESCANEAR)
	end
	cartaRemote:FireClient(player, melhor, nova, nova and Desc.K_ESCANEAR or 0)
end

-- ===== acoes do Caderno de Campo =====
local function estudar(player: Player, d: any, item: any)
	if typeof(item) ~= "string" or not Desc.MATERIAIS[item] then return end
	if not player:GetAttribute("Has_mesa_campo") then
		msg(player, "Voce precisa da Mesa de Campo (CRAFT, tecla C).", false)
		return
	end
	if d.estudados[item] then
		msg(player, "Esse material ja foi estudado.", false)
		return
	end
	if Util.inv(player, item) < 1 then
		msg(player, "Colete 1 " .. Desc.MATERIAIS[item].nome .. " para analisar.", false)
		return
	end
	local m = Desc.MATERIAIS[item]
	Util.addInv(player, item, -1)
	d.estudados[item] = true
	player:SetAttribute("Estudado_" .. item, true)
	ganhaConhecimento(player, d, m.k)
	if m.libera then
		player:SetAttribute("Livre_" .. m.libera, true)
		msg(player, "Analisou " .. m.nome .. ": +" .. m.k .. " Conhecimento! Receita liberada: " .. Desc.RECEITAS[m.libera].nome .. ".", true)
	else
		msg(player, "Analisou " .. m.nome .. ": +" .. m.k .. " Conhecimento.", true)
	end
end

local function criar(player: Player, d: any, id: any)
	if typeof(id) ~= "string" or not Desc.RECEITAS[id] then return end
	local r = Desc.RECEITAS[id]
	if not player:GetAttribute("Has_mesa_campo") then return end
	if not livre(d, id) then
		msg(player, "Receita ainda bloqueada. Analise o material na Mesa.", false)
		return
	end
	if player:GetAttribute("Has_" .. id) then
		msg(player, "Voce ja tem " .. r.nome .. ".", false)
		return
	end
	if d.k < r.k then
		msg(player, "Faltam " .. (r.k - d.k) .. " Conhecimento.", false)
		return
	end
	-- QG-017: tier anterior obrigatorio (ex.: Armadura de Louva exige Armadura de Quitina)
	for _, req in r.requer or {} do
		if not player:GetAttribute("Has_" .. req) then
			local anterior = Desc.RECEITAS[req]
			msg(player, r.nome .. " exige antes: " .. (anterior and anterior.nome or req) .. ".", false)
			return
		end
	end
	for item, n in r.custo do
		if Util.inv(player, item) < n then
			msg(player, "Faltam materiais para " .. r.nome .. ".", false)
			return
		end
	end
	for item, n in r.custo do Util.addInv(player, item, -n) end
	d.k -= r.k
	player:SetAttribute("Conhecimento", d.k)
	player:SetAttribute("Has_" .. id, true)
	darFerramentas(player)
	msg(player, r.nome .. " criado! Veja na mochila de ferramentas.", true)
end

local function comer(player: Player, d: any, tipo: any)
	local c = typeof(tipo) == "string" and Desc.COMIDA[tipo]
	if not c then return end
	if Util.inv(player, c.item) < 1 then
		msg(player, "Voce nao tem " .. (Desc.NOMES_EXTRA[c.item] or c.item) .. ".", false)
		return
	end
	local fome = player:GetAttribute("Hunger") or 100
	if tipo == "cozida" and fome >= 99 then
		msg(player, "Sem fome agora.", false)
		return
	end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	Util.addInv(player, c.item, -1)
	player:SetAttribute("Hunger", math.min(100, fome + c.fome))
	if c.vida > 0 then hum.Health = math.min(hum.MaxHealth, hum.Health + c.vida) else hum:TakeDamage(-c.vida) end
	msg(player, c.msg, tipo == "cozida")
end

local function adaptar(player: Player, d: any, id: any, ligado: any)
	if typeof(id) ~= "string" or not Desc.ADAPTACOES[id] or typeof(ligado) ~= "boolean" then return end
	if not d.ganhas[id] then
		msg(player, "Adaptacao ainda nao conquistada.", false)
		return
	end
	if ligado then
		local usados = 0
		for _ in d.equipadas do usados += 1 end
		if not d.equipadas[id] and usados >= slotsDe(d) then
			msg(player, "Slots cheios. Tire uma adaptacao antes.", false)
			return
		end
		d.equipadas[id] = true
	else
		d.equipadas[id] = nil
	end
	player:SetAttribute("Adapt_" .. id, d.equipadas[id] and true or nil)
end

local function comprarSlot(player: Player, d: any)
	if d.slotExtra then return end
	if d.k < Desc.SLOT_EXTRA_K then
		msg(player, "Faltam " .. (Desc.SLOT_EXTRA_K - d.k) .. " Conhecimento para o 3o slot.", false)
		return
	end
	d.k -= Desc.SLOT_EXTRA_K
	d.slotExtra = true
	player:SetAttribute("Conhecimento", d.k)
	player:SetAttribute("SlotsAdapt", slotsDe(d))
	msg(player, "3o slot de adaptacao liberado!", true)
end

local ultimoPedido: { [Player]: number } = {}
campoRemote.OnServerEvent:Connect(function(player, acao, a, b)
	if typeof(acao) ~= "string" then return end
	local agora = os.clock()
	if agora - (ultimoPedido[player] or 0) < 0.12 then return end
	ultimoPedido[player] = agora
	local d = dadosDe[player]
	if not d then return end
	if acao == "estudar" then estudar(player, d, a)
	elseif acao == "criar" then criar(player, d, a)
	elseif acao == "comer" then comer(player, d, a)
	elseif acao == "adaptar" then adaptar(player, d, a, b)
	elseif acao == "slot" then comprarSlot(player, d)
	elseif acao == "escanear" then escanear(player, a)
	end
end)

-- ===== ciclo de vida do jogador =====
local function injetaCliente(player: Player)
	local pg = player:WaitForChild("PlayerGui")
	if pg:FindFirstChild("CampoCliente") then return end
	local modelo = ReplicatedStorage.Shared.Systems:WaitForChild("CampoCliente")
	local c = modelo:Clone()
	c.Name = "CampoCliente"
	c.Enabled = true
	c.Parent = pg
end

local function entrou(player: Player)
	observaProgresso(player)
	task.spawn(injetaCliente, player)
	task.spawn(carregar, player)
	for _, nome in { "carne_crua", "carne_cozida" } do
		if player:GetAttribute("Inv_" .. nome) == nil then player:SetAttribute("Inv_" .. nome, 0) end
	end
	local function personagem(char: Model)
		task.wait(0.8)
		darFerramentas(player)
		char.ChildAdded:Connect(function(t) ligar(player, t) end)
	end
	player.CharacterAdded:Connect(personagem)
	if player.Character then task.spawn(personagem, player.Character) end
	for _, attr in { "Has_machado_pedra", "Has_martelo_pedra", "Has_faca_vidro", "Has_lanca_quitina" } do
		player:GetAttributeChangedSignal(attr):Connect(function()
			task.wait(0.6) -- Equip.server cria o machado no mesmo evento
			darFerramentas(player)
		end)
	end
	player.ChildAdded:Connect(function(c)
		if c:IsA("Backpack") then
			c.ChildAdded:Connect(function(t) ligar(player, t) end)
		end
	end)
	local bp = player:FindFirstChildOfClass("Backpack")
	if bp then bp.ChildAdded:Connect(function(t) ligar(player, t) end) end
end

Players.PlayerAdded:Connect(entrou)
for _, p in Players:GetPlayers() do task.spawn(entrou, p) end
Players.PlayerRemoving:Connect(function(player)
	dadosDe[player], ultimoPedido[player], ultimoScan[player], ultimoSwing[player] = nil, nil, nil, nil
end)
print("[Quintal] QG-012 descobertas ok")
