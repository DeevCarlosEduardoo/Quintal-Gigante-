-- QG-017 cliente do Capitulo 3 (PC): mira do arco (mira + arco da flecha), contador de flechas (N fabrica), escudo
-- (botao direito ou R segura; anel dourado = janela do bloqueio perfeito), barra do Louva-a-Deus e avisos.
-- So le atributos do jogador e os remotes Cap3Msg/Cap3Fx; pede ao servidor por Arco/Escudo/Cap3Acao. O servidor decide tudo.
-- Fica em shared/systems e o servidor (Armas.server) copia para o PlayerGui.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local msgRemote = remotes:WaitForChild("Cap3Msg", 30)
local fxRemote = remotes:WaitForChild("Cap3Fx", 30)
local arcoRemote = remotes:WaitForChild("Arco", 30)
local escudoRemote = remotes:WaitForChild("Escudo", 30)
local acaoRemote = remotes:WaitForChild("Cap3Acao", 30)
local Tiers = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Data"):WaitForChild("Tiers"))
local Audio = require(ReplicatedStorage.Shared.Data.Audio)
if not (msgRemote and fxRemote and arcoRemote and escudoRemote and acaoRemote) then return end

local rgb = Color3.fromRGB
local TEXTO, DOURADO, VERDE, VERMELHO, AZUL = rgb(245, 238, 210), rgb(255, 214, 120), rgb(124, 255, 154), rgb(255, 122, 122), rgb(150, 210, 255)
local ARCO, ESCUDO = Tiers.ARCO, Tiers.ESCUDO

if player:WaitForChild("PlayerGui"):FindFirstChild("Cap3Hud") then return end
local gui = Instance.new("ScreenGui")
gui.Name = "Cap3Hud"
gui.ResetOnSpawn = false
gui.DisplayOrder = 22
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local function cantos(o: GuiObject, r: number) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r) c.Parent = o end
local function borda(o: GuiObject, cor: Color3, esp: number): UIStroke local s = Instance.new("UIStroke") s.Color = cor s.Thickness = esp s.Parent = o return s end
local function rotulo(pai: Instance, texto: string, tam: number, cor: Color3?, alinha: Enum.TextXAlignment?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = texto
	l.TextSize = tam
	l.TextColor3 = cor or TEXTO
	l.Font = Enum.Font.GothamBold
	l.TextXAlignment = alinha or Enum.TextXAlignment.Left
	l.TextWrapped = true
	l.Parent = pai
	return l
end

local function som(evento: string)
	local e = Audio.eventos[evento]
	if not e or e.id == "" then return end
	local s = Instance.new("Sound")
	s.SoundId = e.id
	s.Volume = e.volume or 0.5
	s.PlaybackSpeed = e.pitch or 1
	s.Parent = gui
	s:Play()
	task.delay(2, function() s:Destroy() end)
end

-- ===== avisos =====
local aviso = rotulo(gui, "", 17, TEXTO, Enum.TextXAlignment.Center)
aviso.AnchorPoint = Vector2.new(0.5, 0)
aviso.Position = UDim2.new(0.5, 0, 0, 150)
aviso.Size = UDim2.fromOffset(660, 52)
aviso.BackgroundColor3 = rgb(16, 28, 18)
aviso.BackgroundTransparency = 0.15
aviso.Visible = false
cantos(aviso, 10)
local grande = rotulo(gui, "", 24, TEXTO, Enum.TextXAlignment.Center)
grande.AnchorPoint = Vector2.new(0.5, 0.5)
grande.Position = UDim2.fromScale(0.5, 0.3)
grande.Size = UDim2.fromOffset(760, 110)
grande.BackgroundColor3 = rgb(12, 14, 12)
grande.BackgroundTransparency = 0.2
grande.Visible = false
cantos(grande, 14)
borda(grande, VERDE, 2)
local avisoId = 0
msgRemote.OnClientEvent:Connect(function(texto, ok, enorme)
	if typeof(texto) ~= "string" then return end
	avisoId += 1
	local meu = avisoId
	local alvo = enorme and grande or aviso
	local outro = enorme and aviso or grande
	outro.Visible = false
	alvo.Text = texto
	alvo.TextColor3 = ok and VERDE or VERMELHO
	alvo.Visible = true
	task.delay(enorme and 6.5 or 4.5, function() if meu == avisoId then alvo.Visible = false end end)
end)

-- ===== painel de status (embaixo, a esquerda): flechas, tiers, dicas de teclas =====
local painel = Instance.new("Frame")
painel.AnchorPoint = Vector2.new(0, 1)
painel.Position = UDim2.new(0, 14, 1, -88)
painel.Size = UDim2.fromOffset(268, 70)
painel.BackgroundColor3 = rgb(18, 28, 20)
painel.BackgroundTransparency = 0.2
painel.Parent = gui
cantos(painel, 10)
borda(painel, rgb(120, 170, 90), 1)
local linhaTier = rotulo(painel, "", 14, DOURADO)
linhaTier.Position = UDim2.fromOffset(10, 4)
linhaTier.Size = UDim2.new(1, -20, 0, 20)
local linhaArco = rotulo(painel, "", 14, TEXTO)
linhaArco.Position = UDim2.fromOffset(10, 25)
linhaArco.Size = UDim2.new(1, -20, 0, 20)
local linhaEscudo = rotulo(painel, "", 14, AZUL)
linhaEscudo.Position = UDim2.fromOffset(10, 46)
linhaEscudo.Size = UDim2.new(1, -20, 0, 20)

local function atualizaPainel()
	local tf, ta = player:GetAttribute("TierFerramenta") or 0, player:GetAttribute("TierArmadura") or 0
	linhaTier.Text = "Tier  ferramenta T" .. tf .. "  ·  armadura T" .. ta
	local temArco = player:GetAttribute("Has_arco_fibra")
	local temEscudo = player:GetAttribute("Has_escudo_casca")
	linhaArco.Text = temArco and ("🏹 Flechas: " .. (player:GetAttribute("Inv_flecha") or 0) .. "   [N] fabricar 6") or "🏹 Arco: faca no Caderno (M)"
	linhaEscudo.Text = temEscudo and "🛡 Escudo: segure botao direito ou [R]" or "🛡 Escudo: faca no Caderno (M)"
	painel.Visible = tf >= 1 or ta >= 1 or temArco ~= nil or temEscudo ~= nil
end
for _, a in { "TierFerramenta", "TierArmadura", "Inv_flecha", "Has_arco_fibra", "Has_escudo_casca" } do
	player:GetAttributeChangedSignal(a):Connect(atualizaPainel)
end
atualizaPainel()

-- ===== barra do chefe =====
local barra = Instance.new("Frame")
barra.AnchorPoint = Vector2.new(0.5, 0)
barra.Position = UDim2.new(0.5, 0, 0, 272)
barra.Size = UDim2.fromOffset(500, 46)
barra.BackgroundColor3 = rgb(14, 22, 14)
barra.BackgroundTransparency = 0.15
barra.Visible = false
barra.Parent = gui
cantos(barra, 10)
borda(barra, rgb(110, 190, 70), 2)
local nomeChefe = rotulo(barra, "Louva-a-Deus, o Cortador da Horta", 16, rgb(190, 250, 160))
nomeChefe.Position = UDim2.fromOffset(12, 3)
nomeChefe.Size = UDim2.new(1, -24, 0, 20)
local fundo = Instance.new("Frame")
fundo.Position = UDim2.fromOffset(12, 26)
fundo.Size = UDim2.new(1, -24, 0, 12)
fundo.BackgroundColor3 = rgb(30, 50, 26)
fundo.BorderSizePixel = 0
fundo.Parent = barra
cantos(fundo, 6)
local vida = Instance.new("Frame")
vida.Size = UDim2.fromScale(1, 1)
vida.BackgroundColor3 = rgb(120, 210, 70)
vida.BorderSizePixel = 0
vida.Parent = fundo
cantos(vida, 6)
for _, f in { 0.65, 0.3 } do -- marcas das fases (troca de casca)
	local t = Instance.new("Frame")
	t.Position = UDim2.fromScale(f, 0)
	t.Size = UDim2.new(0, 2, 1, 0)
	t.BackgroundColor3 = Color3.new(1, 1, 1)
	t.BorderSizePixel = 0
	t.Parent = fundo
end
local NOMES_FASE = { "Camuflado", "Cacador", "Frenesi" }
local function atualizaChefe()
	local hp = player:GetAttribute("Cap3BossHp")
	if typeof(hp) ~= "number" then
		barra.Visible = false
		return
	end
	barra.Visible = true
	vida.Size = UDim2.fromScale(math.clamp(hp, 0, 1), 1)
	nomeChefe.Text = "Louva-a-Deus, o Cortador da Horta  -  " .. (NOMES_FASE[player:GetAttribute("Cap3BossFase") or 1] or "")
end
player:GetAttributeChangedSignal("Cap3BossHp"):Connect(atualizaChefe)
player:GetAttributeChangedSignal("Cap3BossFase"):Connect(atualizaChefe)

-- ===== escudo: anel da janela perfeita + efeitos =====
local anel = Instance.new("Frame")
anel.AnchorPoint = Vector2.new(0.5, 0.5)
anel.Position = UDim2.fromScale(0.5, 0.5)
anel.Size = UDim2.fromOffset(150, 150)
anel.BackgroundTransparency = 1
anel.Visible = false
anel.Parent = gui
cantos(anel, 200)
local anelBorda = borda(anel, DOURADO, 5)
local anelTexto = rotulo(anel, "AGORA!", 18, DOURADO, Enum.TextXAlignment.Center)
anelTexto.AnchorPoint = Vector2.new(0.5, 0)
anelTexto.Position = UDim2.new(0.5, 0, 1, 6)
anelTexto.Size = UDim2.fromOffset(160, 24)

local flash = Instance.new("Frame")
flash.Size = UDim2.fromScale(1, 1)
flash.BackgroundColor3 = DOURADO
flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0
flash.ZIndex = 0
flash.Parent = gui
local textoFx = rotulo(gui, "", 40, DOURADO, Enum.TextXAlignment.Center)
textoFx.AnchorPoint = Vector2.new(0.5, 0.5)
textoFx.Position = UDim2.fromScale(0.5, 0.42)
textoFx.Size = UDim2.fromOffset(700, 60)
textoFx.TextStrokeTransparency = 0.2
textoFx.TextTransparency = 1
textoFx.TextStrokeTransparency = 1

local fxId = 0
local function efeito(cor: Color3, texto: string, forca: number)
	fxId += 1
	local meu = fxId
	flash.BackgroundColor3 = cor
	flash.BackgroundTransparency = 1 - forca
	TweenService:Create(flash, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
	textoFx.Text = texto
	textoFx.TextColor3 = cor
	textoFx.TextTransparency = 0
	textoFx.TextStrokeTransparency = 0.3
	task.delay(0.9, function()
		if meu == fxId then
			TweenService:Create(textoFx, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end
	end)
end

fxRemote.OnClientEvent:Connect(function(tipo)
	if tipo == "perfeito" then
		efeito(DOURADO, "BLOQUEIO PERFEITO!", 0.35)
		som("EscudoPerfeito")
	elseif tipo == "bloqueio" then
		efeito(AZUL, "BLOQUEOU", 0.12)
		som("EscudoBloqueio")
	elseif tipo == "quebrou" then
		efeito(VERMELHO, "ESCUDO QUEBROU", 0.3)
		som("EscudoQuebrou")
	elseif tipo == "cansou" then
		efeito(VERMELHO, "SEM ESTAMINA", 0.15)
	end
end)

local subiuEm = 0
local function atualizaAnel()
	local up = player:GetAttribute("EscudoUp")
	if typeof(up) ~= "number" then
		anel.Visible = false
		return
	end
	subiuEm = os.clock()
	anel.Visible = true
end
player:GetAttributeChangedSignal("EscudoUp"):Connect(atualizaAnel)

local function equipado(nome: string): Tool?
	local ch = player.Character
	local t = ch and ch:FindFirstChild(nome)
	return t and t:IsA("Tool") and t or nil
end

-- ===== mira do arco: cruz no mouse + arco previsto =====
local cam = workspace.CurrentCamera
local mira = Instance.new("Frame")
mira.AnchorPoint = Vector2.new(0.5, 0.5)
mira.Size = UDim2.fromOffset(30, 30)
mira.BackgroundTransparency = 1
mira.Visible = false
mira.Parent = gui
for _, d in { { 30, 2 }, { 2, 30 } } do
	local l = Instance.new("Frame")
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(0.5, 0.5)
	l.Size = UDim2.fromOffset(d[1], d[2])
	l.BackgroundColor3 = VERDE
	l.BorderSizePixel = 0
	l.Parent = mira
end
local mira2 = Instance.new("Frame") -- ponto central
mira2.AnchorPoint = Vector2.new(0.5, 0.5)
mira2.Position = UDim2.fromScale(0.5, 0.5)
mira2.Size = UDim2.fromOffset(6, 6)
mira2.BackgroundColor3 = VERMELHO
mira2.BorderSizePixel = 0
mira2.Parent = mira
cantos(mira2, 3)

local pastaPontos = Instance.new("Folder")
pastaPontos.Name = "Cap3MiraPontos"
pastaPontos.Parent = cam
local pontos: { Part } = {}
for i = 1, 14 do
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(0.7, 0.7, 0.7)
	p.Material = Enum.Material.Neon
	p.Color = VERDE
	p.Transparency = 0.2 + i * 0.04
	p.Parent = pastaPontos
	pontos[i] = p
end

local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.RespectCanCollide = true

local function pontaria(): (Vector3?, Vector3?)
	local ch = player.Character
	local head = ch and ch:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then return nil, nil end
	rp.FilterDescendantsInstances = { ch :: Instance, pastaPontos, workspace:FindFirstChild("Flechas") or ch :: Instance }
	local m = UserInputService:GetMouseLocation()
	local ray = cam:ViewportPointToRay(m.X, m.Y)
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 400, rp)
	local alvo = hit and hit.Position or (ray.Origin + ray.Direction * 220)
	local origem = head.Position
	return origem, Tiers.mira(origem, alvo)
end

local function esconderPontos()
	for _, p in pontos do p.Parent = nil end
end

local function desenhaArco(origem: Vector3, dir: Vector3)
	local pos, vel = origem + dir * 2.5, dir * ARCO.velocidade
	local dt = 0.045
	local parou = false
	for i, p in pontos do
		if parou then
			p.Parent = nil
		else
			local novo = pos
			for _ = 1, 2 do -- 2 passos por ponto
				vel += Vector3.new(0, -ARCO.gravidade * dt, 0)
				local prox = novo + vel * dt
				local h = workspace:Raycast(novo, prox - novo, rp)
				if h then
					novo = h.Position
					parou = true
					break
				end
				novo = prox
			end
			pos = novo
			p.Position = pos
			p.Parent = pastaPontos
		end
	end
end

RunService.RenderStepped:Connect(function()
	if equipado(ARCO.tool) and player:GetAttribute("Has_arco_fibra") then
		local m = UserInputService:GetMouseLocation()
		mira.Position = UDim2.fromOffset(m.X, m.Y)
		mira.Visible = true
		local origem, dir = pontaria()
		if origem and dir then desenhaArco(origem, dir) else esconderPontos() end
		local sem = (player:GetAttribute("Inv_flecha") or 0) < 1
		mira2.BackgroundColor3 = sem and rgb(120, 120, 120) or VERMELHO
	else
		mira.Visible = false
		esconderPontos()
	end
	-- anel da janela perfeita: encolhe em 0.5 s e vira escudo azul fixo
	if anel.Visible then
		local t = os.clock() - subiuEm
		if t <= ESCUDO.janela_perfeito then
			local k = t / ESCUDO.janela_perfeito
			anel.Size = UDim2.fromOffset(150 - 80 * k, 150 - 80 * k)
			anelBorda.Color = DOURADO
			anelBorda.Thickness = 6
			anelTexto.Text = "AGORA!"
			anelTexto.TextColor3 = DOURADO
		else
			anel.Size = UDim2.fromOffset(70, 70)
			anelBorda.Color = AZUL
			anelBorda.Thickness = 3
			anelTexto.Text = ""
		end
	end
end)

-- ===== entradas (PC) =====
local ultimoDisparo = 0
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if equipado(ARCO.tool) and player:GetAttribute("Has_arco_fibra") and not player:GetAttribute("Construindo") and os.clock() - ultimoDisparo >= ARCO.recarga then
			local _, dir = pontaria()
			if dir then
				ultimoDisparo = os.clock()
				arcoRemote:FireServer(dir)
				som("Flecha")
			end
		end
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 or (input.KeyCode == Enum.KeyCode.R and not player:GetAttribute("Construindo")) then
		if equipado(ESCUDO.tool) then escudoRemote:FireServer(true) end
	elseif input.KeyCode == Enum.KeyCode.N then
		acaoRemote:FireServer("flechas")
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 or input.KeyCode == Enum.KeyCode.R then
		if player:GetAttribute("EscudoUp") ~= nil then escudoRemote:FireServer(false) end
	end
end)
