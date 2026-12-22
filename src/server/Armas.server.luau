-- QG-017 arco e flecha, escudo e bloqueio perfeito, armas/armaduras de tier (Machado de Pedra Dura, Foice do Louva,
-- Armadura de Quitina/Louva). Servidor valida tudo (equipado, municao, recarga, estamina, direcao); o cliente
-- (Cap3Cliente, copiado ao PlayerGui por aqui) so mira, mostra e pede. Dados em shared/data/Tiers.luau.
-- Remotes: Arco (dir), Escudo (bool), Cap3Acao ("flechas"), Cap3Fx (S->C: perfeito|bloqueio|quebrou|cansou), Cap3Msg (S->C: texto, ok, grande).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local Util = require(ReplicatedStorage.Shared.Systems.Util)
local Defesa = require(ReplicatedStorage.Shared.Systems.Defesa)
local Desgaste = require(ReplicatedStorage.Shared.Systems.Desgaste)
local Tiers = require(ReplicatedStorage.Shared.Data.Tiers)

local V3, CF, rgb, rad = Vector3.new, CFrame.new, Color3.fromRGB, math.rad
local Mat = Enum.Material
local ARCO, ESCUDO = Tiers.ARCO, Tiers.ESCUDO

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local function novoRemote(nome: string): RemoteEvent
	local r = Instance.new("RemoteEvent")
	r.Name = nome
	r.Parent = remotes
	return r
end
local arcoRemote, escudoRemote, acaoRemote = novoRemote("Arco"), novoRemote("Escudo"), novoRemote("Cap3Acao")
local fxRemote, msgRemote = novoRemote("Cap3Fx"), novoRemote("Cap3Msg")

local function msg(player: Player, texto: string, ok: boolean?, grande: boolean?)
	msgRemote:FireClient(player, texto, ok ~= false, grande == true)
end

local function num(v: any): boolean
	return typeof(v) == "number" and v == v and math.abs(v) < 1e6
end

local function raizDe(player: Player): (BasePart?, Humanoid?)
	local c = player.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if r and h and h.Health > 0 and not player:GetAttribute("Caido") then return r :: BasePart, h end
	return nil, nil
end

-- ===== ferramentas (Tool) =====
local function parte(pai: Instance, size: Vector3, cf: CFrame, cor: Color3, mat: Enum.Material?, forma: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Size, p.CFrame, p.Color = size, cf, cor
	p.Material = mat or Mat.SmoothPlastic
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

local MADEIRA, FIBRA, PEDRA_ESC = rgb(120, 82, 50), rgb(90, 170, 60), rgb(70, 74, 92)

local FERRAMENTAS = {
	arco_fibra = { nome = ARCO.tool, constroi = function(tool: Tool, h: Part)
		h.Size = V3(0.4, 4, 0.4)
		for _, s in { 1, -1 } do
			local braco = parte(tool, V3(0.35, 2, 0.35), CF(0, s * 2.7, -0.55) * CFrame.Angles(rad(s * -28), 0, 0), MADEIRA, Mat.Wood)
			solda(h, braco)
		end
		solda(h, parte(tool, V3(0.1, 6.2, 0.1), CF(0, 0, 0.35), rgb(236, 232, 214), Mat.Fabric)) -- corda
		solda(h, parte(tool, V3(0.55, 0.9, 0.55), CF(0, 0, 0), FIBRA, Mat.Grass, Enum.PartType.Cylinder)) -- empunhadura de fibra
	end },
	escudo_casca = { nome = ESCUDO.tool, constroi = function(tool: Tool, h: Part)
		h.Size = V3(0.5, 1.2, 0.5)
		solda(h, parte(tool, V3(3.6, 4, 0.5), CF(0, 0.4, -0.5), rgb(112, 76, 50), Mat.SmoothPlastic)) -- casca
		solda(h, parte(tool, V3(2.6, 3, 0.55), CF(0, 0.4, -0.55), rgb(150, 104, 66), Mat.SmoothPlastic)) -- centro mais claro
		solda(h, parte(tool, V3(3.9, 0.35, 0.6), CF(0, 2.4, -0.5), rgb(224, 190, 90), Mat.Metal)) -- friso dourado
		solda(h, parte(tool, V3(0.9, 0.9, 0.7), CF(0, 0.4, -0.85), rgb(224, 190, 90), Mat.Metal, Enum.PartType.Ball)) -- umbigo do escudo
	end },
	machado_dura = { nome = "Machado de Pedra Dura", constroi = function(tool: Tool, h: Part)
		h.Size = V3(0.4, 3.8, 0.4)
		solda(h, parte(tool, V3(0.7, 1.5, 2), CF(0, 1.6, -0.5), PEDRA_ESC, Mat.Slate)) -- lamina larga
		solda(h, parte(tool, V3(0.55, 0.5, 0.55), CF(0, 1.2, 0), rgb(80, 210, 220), Mat.Neon)) -- veio brilhante da pedra dura
		solda(h, parte(tool, V3(0.5, 0.7, 0.5), CF(0, 1.3, 0.1), FIBRA, Mat.Grass, Enum.PartType.Cylinder))
	end },
	foice_louva = { nome = "Foice do Louva", constroi = function(tool: Tool, h: Part)
		h.Size = V3(0.4, 3.4, 0.4)
		solda(h, parte(tool, V3(0.3, 2.6, 0.5), CF(0, 2.3, -0.2) * CFrame.Angles(rad(-14), 0, 0), rgb(228, 222, 170), Mat.SmoothPlastic)) -- lamina
		solda(h, parte(tool, V3(0.3, 1.6, 0.45), CF(0, 3.9, -1.1) * CFrame.Angles(rad(-40), 0, 0), rgb(228, 222, 170), Mat.SmoothPlastic)) -- ponta curva
		for i = 0, 2 do
			solda(h, parte(tool, V3(0.25, 0.6, 0.3), CF(0, 1.5 + i * 0.7, 0.3) * CFrame.Angles(rad(30), 0, 0), rgb(60, 130, 50), Mat.Grass)) -- espinhos verdes
		end
	end },
}

local function darFerramentas(player: Player)
	local bp = player:FindFirstChildOfClass("Backpack")
	if not bp then return end
	for id, def in FERRAMENTAS do
		if player:GetAttribute("Has_" .. id) and not bp:FindFirstChild(def.nome) and not (player.Character and player.Character:FindFirstChild(def.nome)) then
			local tool = Instance.new("Tool")
			tool.Name = def.nome
			tool.RequiresHandle = true
			tool.CanBeDropped = false
			local handle = parte(tool, V3(0.35, 3.6, 0.35), CFrame.new(), MADEIRA, Mat.Wood)
			handle.Name = "Handle"
			def.constroi(tool, handle)
			tool.Parent = bp
		end
	end
end

-- ===== armadura por tier (visual) + espelho de tier em atributos =====
local function placa(pasta: Instance, torso: BasePart, size: Vector3, off: CFrame, cor: Color3, mat: Enum.Material, forma: Enum.PartType?, reflexo: number?)
	local p = parte(pasta, size, torso.CFrame * off, cor, mat, forma)
	if reflexo then p.Reflectance = reflexo end
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = torso, p
	w.Parent = p
end

local function vestir(player: Player, id: string)
	local char = player.Character
	local torso = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
	if not char or not torso or not torso:IsA("BasePart") then return end
	local pasta = Instance.new("Folder")
	pasta.Name = "ArmaduraTier"
	pasta:SetAttribute("Id", id)
	pasta.Parent = char
	if id == "armadura_quitina" then
		local marrom, escuro = rgb(112, 72, 48), rgb(78, 50, 34)
		placa(pasta, torso, V3(2.2, 2.4, 0.4), CF(0, 0, -0.78), marrom, Mat.SmoothPlastic, nil, 0.14) -- peito lustroso
		placa(pasta, torso, V3(2.2, 2.4, 0.4), CF(0, 0, 0.78), escuro, Mat.SmoothPlastic, nil, 0.1)
		for s = -1, 1, 2 do
			placa(pasta, torso, V3(1.3, 0.7, 1.4), CF(s * 1.45, 1.0, 0), marrom, Mat.SmoothPlastic, Enum.PartType.Ball, 0.14) -- ombreira em concha
		end
		placa(pasta, torso, V3(2.3, 0.7, 1.6), CF(0, -1.2, 0), escuro, Mat.SmoothPlastic, nil, 0.1)
	elseif id == "armadura_louva" then
		local verde, creme = rgb(96, 176, 70), rgb(228, 222, 170)
		placa(pasta, torso, V3(2.3, 2.5, 0.45), CF(0, 0, -0.8), verde, Mat.SmoothPlastic, nil, 0.1)
		placa(pasta, torso, V3(2.3, 2.5, 0.45), CF(0, 0, 0.8), rgb(60, 130, 50), Mat.SmoothPlastic)
		for s = -1, 1, 2 do
			placa(pasta, torso, V3(1.4, 0.8, 1.5), CF(s * 1.5, 1.05, 0), verde, Mat.SmoothPlastic, Enum.PartType.Ball, 0.1)
			placa(pasta, torso, V3(0.3, 2.1, 0.5), CF(s * 1.9, 0.9, -0.2) * CFrame.Angles(rad(-18), 0, rad(s * 8)), creme, Mat.SmoothPlastic) -- laminas das ombreiras
		end
		placa(pasta, torso, V3(2.4, 0.8, 1.7), CF(0, -1.25, 0), rgb(60, 130, 50), Mat.SmoothPlastic)
	end
end

local function atualizaArmadura(player: Player)
	local id, def = Defesa.armadura(player)
	player:SetAttribute("TierArmadura", def and def.tier or 0)
	player:SetAttribute("TierFerramenta", Defesa.tierFerramenta(player))
	local char = player.Character
	if not char then return end
	local atual = char:FindFirstChild("ArmaduraTier")
	if atual and (not def or def.tier < 2 or atual:GetAttribute("Id") ~= id) then atual:Destroy() atual = nil end
	if def and def.tier >= 2 then
		if not atual and id then vestir(player, id) end
		local folha = char:FindFirstChild("ArmaduraFolha") -- Equip.server veste a de folha; a de tier maior substitui
		if folha then folha:Destroy() end
	end
end

-- ===== escudo =====
local ultimoLevantar: { [Player]: number } = {}
local function baixaEscudo(player: Player)
	if player:GetAttribute("EscudoUp") ~= nil then player:SetAttribute("EscudoUp", nil) end
end

escudoRemote.OnServerEvent:Connect(function(player, subir)
	if typeof(subir) ~= "boolean" then return end
	if not subir then
		baixaEscudo(player)
		return
	end
	local r = raizDe(player)
	if not r or not player:GetAttribute("Has_escudo_casca") or not player.Character:FindFirstChild(ESCUDO.tool) then return end
	local agora = os.clock()
	if player:GetAttribute("EscudoUp") ~= nil then return end
	if agora - (ultimoLevantar[player] or 0) < ESCUDO.recarga_levantar then return end
	local est = player:GetAttribute("Stamina") or 100
	if est < ESCUDO.custo_levantar then
		msg(player, "Sem estamina para levantar o escudo.", false)
		return
	end
	ultimoLevantar[player] = agora
	player:SetAttribute("Stamina", est - ESCUDO.custo_levantar)
	player:SetAttribute("EscudoUp", agora) -- janela perfeita: Defesa.avalia compara com este instante
end)

-- manter o escudo erguido cansa; sem estamina ele cai (o resto da luta decide quem aguenta)
task.spawn(function()
	while true do
		task.wait(0.2)
		for _, pl in Players:GetPlayers() do
			if pl:GetAttribute("EscudoUp") ~= nil then
				local est = (pl:GetAttribute("Stamina") or 0) - ESCUDO.manter
				local char = pl.Character
				if est <= 0 or not char or not char:FindFirstChild(ESCUDO.tool) or pl:GetAttribute("Caido") then
					baixaEscudo(pl)
					if est <= 0 then fxRemote:FireClient(pl, "cansou") end
				else
					pl:SetAttribute("Stamina", est)
				end
			end
		end
	end
end)

-- ===== arco e flecha =====
local pastaFlechas = Instance.new("Folder")
pastaFlechas.Name = "Flechas"
pastaFlechas.Parent = workspace

local flechas: { any } = {}
local ultimoTiro: { [Player]: number } = {}

local function alturaDoTiro(player: Player, r: BasePart): Vector3
	local head = player.Character and player.Character:FindFirstChild("Head")
	return (head and head:IsA("BasePart")) and head.Position or (r.Position + V3(0, 1.5, 0))
end

-- assistencia leve: ajusta so o rumo (azimute) para o bicho mais perto da mira; a queda continua da fisica
local function assiste(origem: Vector3, dir: Vector3): Vector3
	local cr = workspace:FindFirstChild("Criaturas")
	if not cr then return dir end
	local plano = V3(dir.X, 0, dir.Z)
	if plano.Magnitude < 0.05 then return dir end
	plano = plano.Unit
	local melhor, melhorA = nil, ARCO.assistencia
	for _, m in cr:GetChildren() do
		local rt = m:FindFirstChild("Root")
		if rt and rt:IsA("BasePart") then
			local v = rt.Position - origem
			local vp = V3(v.X, 0, v.Z)
			if vp.Magnitude > 6 and vp.Magnitude < ARCO.alcance_max then
				local a = math.acos(math.clamp(vp.Unit:Dot(plano), -1, 1))
				if a < melhorA then melhor, melhorA = vp.Unit, a end
			end
		end
	end
	if not melhor then return dir end
	local ruido = V3(dir.X, 0, dir.Z).Magnitude -- mantem o mesmo componente horizontal
	return (melhor * ruido + V3(0, dir.Y, 0)).Unit
end

local function atirar(player: Player, dirCliente: any)
	if typeof(dirCliente) ~= "Vector3" or not num(dirCliente.X) or not num(dirCliente.Y) or not num(dirCliente.Z) then return end
	if dirCliente.Magnitude < 0.5 or dirCliente.Magnitude > 1.5 then return end
	local r = raizDe(player)
	if not r or not player:GetAttribute("Has_arco_fibra") then return end
	local char = player.Character :: Model
	if not char:FindFirstChild(ARCO.tool) then return end
	local agora = os.clock()
	if agora - (ultimoTiro[player] or 0) < ARCO.recarga then return end
	if Util.inv(player, "flecha") < 1 then
		ultimoTiro[player] = agora
		msg(player, "Sem flechas! Aperte N para fabricar (2 gravetos, 1 pedra, 1 fibra = 6 flechas).", false)
		return
	end
	local est = player:GetAttribute("Stamina") or 100
	if est < ARCO.estamina then return end
	ultimoTiro[player] = agora
	player:SetAttribute("Stamina", est - ARCO.estamina)
	Util.addInv(player, "flecha", -1)
	local dano = Desgaste.gastoTotal(player, "arco_fibra") and math.ceil(ARCO.dano * 0.5) or ARCO.dano
	Desgaste.usar(player, "arco_fibra")
	local dir = dirCliente.Unit
	local pitch = math.clamp(math.asin(math.clamp(dir.Y, -1, 1)), -ARCO.pitch_max, ARCO.pitch_max)
	local plano = V3(dir.X, 0, dir.Z)
	dir = (plano.Magnitude < 0.01 and V3(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z).Unit or plano.Unit) * math.cos(pitch) + V3(0, math.sin(pitch), 0)
	local origem = alturaDoTiro(player, r)
	dir = assiste(origem, dir)
	origem += dir * 2.5

	local p = Instance.new("Part")
	p.Name = "Flecha"
	p.Size = V3(0.28, 0.28, 3.2)
	p.Color, p.Material = rgb(200, 170, 120), Mat.Wood
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.CFrame = CFrame.lookAt(origem, origem + dir)
	local ponta = parte(p, V3(0.5, 0.5, 0.9), p.CFrame * CF(0, 0, -1.9), rgb(150, 150, 158), Mat.Rock)
	ponta.Anchored, ponta.CanQuery, ponta.CanTouch = true, false, false
	ponta.Name = "Ponta"
	p.Parent = pastaFlechas
	local excluir: { Instance } = { pastaFlechas }
	for _, pl in Players:GetPlayers() do
		if pl.Character then table.insert(excluir, pl.Character) end
	end
	for _, nome in { "Criaturas", "Mochilas" } do
		local f = workspace:FindFirstChild(nome, true)
		if f then table.insert(excluir, f) end
	end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = excluir
	rp.RespectCanCollide = true
	table.insert(flechas, { part = p, ponta = ponta, pos = origem, vel = dir * ARCO.velocidade, dono = player, t0 = agora, orig = origem, rp = rp, dano = dano })
end

arcoRemote.OnServerEvent:Connect(atirar)

local function fixaFlecha(f: any, cf: CFrame)
	f.part.CFrame = cf
	f.ponta.CFrame = cf * CF(0, 0, -1.9)
	Debris:AddItem(f.part, 5)
end

local function chefeApis(): { any }
	local lista = {}
	for _, nome in { "ChefeAPI", "ChefeAPI3", "ChefeAPI4" } do
		local a = ServerStorage:FindFirstChild(nome)
		if a then table.insert(lista, a) end
	end
	return lista
end

RunService.Heartbeat:Connect(function(dt)
	for i = #flechas, 1, -1 do
		local f = flechas[i]
		local morta = false
		if not f.part.Parent or not f.dono.Parent then
			morta = true
		else
			f.vel += V3(0, -ARCO.gravidade * dt, 0)
			local novo = f.pos + f.vel * dt
			local mundo = workspace:Raycast(f.pos, novo - f.pos, f.rp)
			local fim = mundo and mundo.Position or novo
			-- criaturas e chefes: o servidor decide o acerto no trecho percorrido neste quadro
			local acertou = false
			for _, api in chefeApis() do
				if api:Invoke("flecha", f.dono, f.pos, fim, f.dano) then acertou = true break end
			end
			if not acertou then
				local c = ServerStorage:FindFirstChild("CriaturasAPI")
				if c and c:Invoke("flecha", f.dono, f.pos, fim, f.dano) then acertou = true end
			end
			if acertou then
				f.part:Destroy()
				morta = true
			elseif mundo then
				fixaFlecha(f, CFrame.lookAt(mundo.Position - f.vel.Unit * 1.4, mundo.Position))
				morta = true
			elseif os.clock() - f.t0 > ARCO.voo_max or (novo - f.orig).Magnitude > ARCO.alcance_max then
				f.part:Destroy()
				morta = true
			else
				local cf = CFrame.lookAt(novo, novo + f.vel)
				f.part.CFrame = cf
				f.ponta.CFrame = cf * CF(0, 0, -1.9)
				f.pos = novo
			end
		end
		if morta then table.remove(flechas, i) end
	end
end)

-- ===== fabricar flechas =====
local ultimaAcao: { [Player]: number } = {}
acaoRemote.OnServerEvent:Connect(function(player, acao)
	if acao ~= "flechas" then return end
	local agora = os.clock()
	if agora - (ultimaAcao[player] or 0) < 0.5 then return end
	ultimaAcao[player] = agora
	if not raizDe(player) then return end
	if not player:GetAttribute("Has_arco_fibra") then
		msg(player, "Faca o Arco de Fibra no Caderno de Campo (M) antes de fabricar flechas.", false)
		return
	end
	if Util.inv(player, "flecha") + ARCO.flechas_por_fabricar > ARCO.max_flechas then
		msg(player, "Aljava cheia (maximo " .. ARCO.max_flechas .. " flechas).", false)
		return
	end
	for item, n in ARCO.custo_fabricar do
		if Util.inv(player, item) < n then
			msg(player, "Faltam materiais: 2 gravetos, 1 pedra e 1 fibra para 6 flechas.", false)
			return
		end
	end
	for item, n in ARCO.custo_fabricar do Util.addInv(player, item, -n) end
	Util.addInv(player, "flecha", ARCO.flechas_por_fabricar)
	Util.avisar(player, "Flecha", ARCO.flechas_por_fabricar, Util.inv(player, "flecha"), "flecha")
end)

-- ===== ciclo de vida =====
local function injetaCliente(player: Player)
	local pg = player:WaitForChild("PlayerGui")
	if pg:FindFirstChild("Cap3Cliente") then return end
	local modelo = ReplicatedStorage.Shared.Systems:WaitForChild("Cap3Cliente")
	local c = modelo:Clone()
	c.Name = "Cap3Cliente"
	c.Enabled = true
	c.Parent = pg
end

local function entrou(player: Player)
	task.spawn(injetaCliente, player)
	if player:GetAttribute("Inv_flecha") == nil then player:SetAttribute("Inv_flecha", 0) end
	for id in FERRAMENTAS do
		player:GetAttributeChangedSignal("Has_" .. id):Connect(function()
			task.wait(0.3)
			darFerramentas(player)
			atualizaArmadura(player)
		end)
	end
	for id in Tiers.ARMADURAS do
		player:GetAttributeChangedSignal("Has_" .. id):Connect(function()
			task.wait(0.3) -- Equip.server veste a folha no mesmo evento
			atualizaArmadura(player)
		end)
	end
	for id in Tiers.FERRAMENTAS do
		player:GetAttributeChangedSignal("Has_" .. id):Connect(function() atualizaArmadura(player) end)
	end
	local function personagem(char: Model)
		baixaEscudo(player)
		char.ChildRemoved:Connect(function(c)
			if c.Name == ESCUDO.tool then baixaEscudo(player) end
		end)
		local hum = char:WaitForChild("Humanoid", 10) :: Humanoid?
		if hum then hum.Died:Connect(function() baixaEscudo(player) end) end
		task.wait(1.3)
		darFerramentas(player)
		atualizaArmadura(player)
	end
	player.CharacterAdded:Connect(personagem)
	if player.Character then task.spawn(personagem, player.Character) end
	task.spawn(atualizaArmadura, player)
end

Players.PlayerAdded:Connect(entrou)
for _, p in Players:GetPlayers() do task.spawn(entrou, p) end
Players.PlayerRemoving:Connect(function(player)
	ultimoLevantar[player], ultimoTiro[player], ultimaAcao[player] = nil, nil, nil
end)
print("[Quintal] QG-017 armas/escudo/arco/tiers ok")
