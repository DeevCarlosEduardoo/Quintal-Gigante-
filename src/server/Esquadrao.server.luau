-- QG-014 co-op: esquadrao de ate 4 (convidar/aceitar/sair), estado "caido" e reviver amigo.
-- Servidor valida tudo. O cliente (EsquadraoCliente) so mostra atributos do jogador e envia pedidos em EsqAcao.
-- Atributos: EsqIds (userIds do esquadrao, lider primeiro), EsqConvite (nome de quem convidou), Caido (bool), CaidoAte (hora do servidor).
-- Caido: so em esquadrao com outro membro de pe. O Humanoid fica com vida 0 sem morrer (estado Dead desligado),
-- criaturas e chefe ignoram (Health <= 0 / Caido). Sem socorro no tempo -> morte normal (mochila do QG-013).
-- Solo: nada muda, morre direto e perde itens na mochila como antes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Squad = require(script.Parent.SquadService)

local TEMPO_CAIDO = 45 -- s para ser reanimado
local HOLD_REVIVER = 3.5 -- s segurando E
local DIST_REVIVER = 12 -- studs (servidor valida)
local VIDA_VOLTA = 0.25 -- fracao da vida maxima

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local acaoRemote = Instance.new("RemoteEvent")
acaoRemote.Name = "EsqAcao" -- cliente -> servidor: "convidar", userId | "aceitar" | "recusar" | "sair"
acaoRemote.Parent = remotes
local msgRemote = Instance.new("RemoteEvent")
msgRemote.Name = "EsqMsg" -- servidor -> cliente: texto, ok
msgRemote.Parent = remotes

local caido: { [Player]: { token: number, prompt: ProximityPrompt?, hum: Humanoid } } = {}
local ultimaAcao: { [Player]: number } = {}
local contaToken = 0

local function msg(p: Player, texto: string, ok: boolean?)
	msgRemote:FireClient(p, texto, ok ~= false)
end

local function viva(p: Player): (BasePart?, Humanoid?)
	local c = p.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if r and h and h.Health > 0 and not caido[p] then return r :: BasePart, h end
	return nil, nil
end

local function algumDePe(p: Player): boolean
	for _, m in Squad.membros(p) do
		if m ~= p and viva(m) then return true end
	end
	return false
end

-- ===== publica atributos do esquadrao =====
local function publica(p: Player)
	if p.Parent ~= Players then return end
	local l = Squad.membros(p)
	if #l <= 1 then
		p:SetAttribute("EsqIds", nil)
	else
		local ids = {}
		for _, m in l do table.insert(ids, m.UserId) end
		p:SetAttribute("EsqIds", table.concat(ids, ","))
	end
end

-- ===== caido =====
local function liberaCaido(p: Player)
	local d = caido[p]
	if not d then return end
	caido[p] = nil
	if d.prompt then d.prompt:Destroy() end
	p:SetAttribute("Caido", nil)
	p:SetAttribute("CaidoAte", nil)
	if d.hum.Parent then
		d.hum.PlatformStand = false
		if Squad.tamanho(p) <= 1 then d.hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true) end
	end
end

-- tempo acabou / ninguem de pe / saiu do esquadrao: morre de verdade (Capitulo2 cria a mochila)
local function morreDeVez(p: Player)
	local d = caido[p]
	if not d then return end
	local hum, char = d.hum, p.Character
	liberaCaido(p)
	if hum.Parent and hum.Health <= 0 and char then
		hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
		char:BreakJoints()
	end
end

local function verificaEquipe(p: Player)
	for _, m in Squad.membros(p) do
		if caido[m] and not algumDePe(m) then morreDeVez(m) end
	end
end

local function reviver(alvo: Player, por: Player)
	local d = caido[alvo]
	if not d then return end
	local hum = d.hum
	liberaCaido(alvo)
	if hum.Parent then
		hum.Health = math.max(1, math.floor(hum.MaxHealth * VIDA_VOLTA))
	end
	msg(alvo, por.DisplayName .. " te levantou! Fique perto do esquadrao.", true)
	msg(por, "Voce reanimou " .. alvo.DisplayName .. ".", true)
end

local function entraCaido(p: Player, hum: Humanoid, char: Model)
	if caido[p] then return end
	if not algumDePe(p) then
		-- ultimo de pe: sem socorro possivel, morte normal
		hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
		char:BreakJoints()
		task.defer(verificaEquipe, p)
		return
	end
	contaToken += 1
	local token = contaToken
	local d = { token = token, prompt = nil :: ProximityPrompt?, hum = hum }
	caido[p] = d
	hum.PlatformStand = true
	p:SetAttribute("Caido", true)
	p:SetAttribute("CaidoAte", workspace:GetServerTimeNow() + TEMPO_CAIDO)
	msg(p, "Voce caiu! Um amigo precisa segurar E perto de voce (" .. TEMPO_CAIDO .. "s).", false)
	for _, m in Squad.membros(p) do
		if m ~= p then msg(m, p.DisplayName .. " caiu! Corra e segure E perto dele.", false) end
	end
	local raiz = char:FindFirstChild("HumanoidRootPart")
	if raiz then
		local pr = Instance.new("ProximityPrompt")
		pr.ActionText = "Reviver"
		pr.ObjectText = p.DisplayName
		pr.HoldDuration = HOLD_REVIVER
		pr.MaxActivationDistance = DIST_REVIVER - 2
		pr.RequiresLineOfSight = false
		pr.KeyboardKeyCode = Enum.KeyCode.E
		pr.Parent = raiz
		d.prompt = pr
		pr.Triggered:Connect(function(quem)
			if caido[p] ~= d or quem == p or not Squad.mesmo(quem, p) then return end
			local rq = viva(quem)
			local rp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if not rq or not rp or (rq.Position - rp.Position).Magnitude > DIST_REVIVER then return end
			reviver(p, quem)
		end)
	end
	task.delay(TEMPO_CAIDO, function()
		if caido[p] and caido[p].token == token then
			msg(p, "Ninguem chegou a tempo.", false)
			morreDeVez(p)
			verificaEquipe(p)
		end
	end)
	verificaEquipe(p)
end

-- liga a protecao ao personagem: so no esquadrao o Humanoid nao morre ao chegar em 0
local function guarda(p: Player, char: Model)
	local hum = char:WaitForChild("Humanoid", 10) :: Humanoid?
	if not hum then return end
	hum.HealthChanged:Connect(function(v)
		if v > 0 or caido[p] or p.Character ~= char then return end
		if Squad.tamanho(p) <= 1 or hum:GetState() == Enum.HumanoidStateType.Dead then return end
		entraCaido(p, hum, char)
	end)
	if Squad.tamanho(p) > 1 then hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end
end

local function aoMudarEsquadrao(p: Player)
	publica(p)
	local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	if Squad.tamanho(p) <= 1 then
		if caido[p] then morreDeVez(p) end
		if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true) end
		p:SetAttribute("EsqConvite", nil)
	elseif hum and hum.Health > 0 then
		hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
	end
	verificaEquipe(p)
end
Squad.aoMudar(aoMudarEsquadrao)

-- ===== pedidos do cliente =====
local function emConvite(para: Player)
	local de = Squad.conviteDe(para)
	para:SetAttribute("EsqConvite", de and de.DisplayName or nil)
end

acaoRemote.OnServerEvent:Connect(function(p, acao, alvoId)
	if typeof(acao) ~= "string" then return end
	local agora = os.clock()
	if agora - (ultimaAcao[p] or 0) < 0.6 then return end
	ultimaAcao[p] = agora
	if acao == "convidar" then
		if typeof(alvoId) ~= "number" or alvoId ~= alvoId then return end
		local alvo = Players:GetPlayerByUserId(alvoId)
		if not alvo then return end
		local ok, texto = Squad.convidar(p, alvo)
		msg(p, texto, ok)
		if ok then
			msg(alvo, p.DisplayName .. " convidou voce para o esquadrao. Aceite no painel (tecla P).", true)
			emConvite(alvo)
			task.delay(Squad.CONVITE_VALE + 1, function() if alvo.Parent then emConvite(alvo) end end)
		end
	elseif acao == "aceitar" then
		local de = Squad.conviteDe(p)
		local ok, texto = Squad.aceitar(p)
		msg(p, texto, ok)
		if ok and de then
			for _, m in Squad.membros(p) do
				if m ~= p then msg(m, p.DisplayName .. " entrou no esquadrao.", true) end
			end
		end
		emConvite(p)
	elseif acao == "recusar" then
		Squad.recusar(p)
		emConvite(p)
	elseif acao == "sair" then
		if Squad.tamanho(p) > 1 then
			local resto = Squad.membros(p)
			Squad.sair(p)
			msg(p, "Voce saiu do esquadrao.", true)
			for _, m in resto do
				if m ~= p then msg(m, p.DisplayName .. " saiu do esquadrao.", false) end
			end
		end
	end
end)

local function entrou(p: Player)
	p.CharacterAdded:Connect(function(char)
		liberaCaido(p) -- personagem novo: sem estado antigo
		task.spawn(guarda, p, char)
	end)
	if p.Character then task.spawn(guarda, p, p.Character) end
end

Players.PlayerAdded:Connect(entrou)
for _, p in Players:GetPlayers() do task.spawn(entrou, p) end
Players.PlayerRemoving:Connect(function(p)
	local resto = Squad.membros(p)
	liberaCaido(p)
	ultimaAcao[p] = nil
	task.defer(function()
		for _, m in resto do
			if m ~= p and m.Parent == Players then verificaEquipe(m) end
		end
	end)
end)

-- injeta o cliente no PlayerGui (mesmo padrao dos outros sistemas)
local function injeta(p: Player)
	local pg = p:WaitForChild("PlayerGui")
	if pg:FindFirstChild("EsquadraoCliente") then return end
	local modelo = ReplicatedStorage.Shared.Systems:WaitForChild("EsquadraoCliente")
	local c = modelo:Clone()
	c.Name = "EsquadraoCliente"
	c.Enabled = true
	c.Parent = pg
end
Players.PlayerAdded:Connect(function(p) task.spawn(injeta, p) end)
for _, p in Players:GetPlayers() do task.spawn(injeta, p) end

print("[Quintal] QG-014 esquadrao pronto (max " .. Squad.MAX .. ")")
