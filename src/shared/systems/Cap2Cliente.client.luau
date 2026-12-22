-- QG-013 cliente do Capitulo 2 (PC): barra da Telhadeira, setas de objetivo e de mochila, tarefas do dia (tecla J)
-- e avisos grandes (morte, marco, vitoria). So le atributos do jogador e o remote Cap2Msg; o servidor decide tudo.
-- Fica em shared/systems e o servidor (Capitulo2.server) copia para o PlayerGui.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local msgRemote = remotes:WaitForChild("Cap2Msg")

local rgb = Color3.fromRGB
local TEXTO, DOURADO, VERDE, VERMELHO, AZUL = rgb(245, 238, 210), rgb(255, 214, 120), rgb(124, 255, 154), rgb(255, 122, 122), rgb(150, 230, 255)

if player:WaitForChild("PlayerGui"):FindFirstChild("Cap2Hud") then return end
local gui = Instance.new("ScreenGui")
gui.Name = "Cap2Hud"
gui.ResetOnSpawn = false
gui.DisplayOrder = 21
gui.Parent = player:WaitForChild("PlayerGui")

local function cantos(o: GuiObject, r: number) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r) c.Parent = o end
local function borda(o: GuiObject, cor: Color3, esp: number) local s = Instance.new("UIStroke") s.Color = cor s.Thickness = esp s.Parent = o return s end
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

-- ===== avisos: pequeno (topo) e grande (centro) =====
local aviso = rotulo(gui, "", 17, TEXTO, Enum.TextXAlignment.Center)
aviso.AnchorPoint = Vector2.new(0.5, 0)
aviso.Position = UDim2.new(0.5, 0, 0, 150)
aviso.Size = UDim2.fromOffset(640, 52)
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
borda(grande, DOURADO, 2)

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

-- ===== barra do mini-boss =====
local barra = Instance.new("Frame")
barra.AnchorPoint = Vector2.new(0.5, 0)
barra.Position = UDim2.new(0.5, 0, 0, 218)
barra.Size = UDim2.fromOffset(480, 46)
barra.BackgroundColor3 = rgb(20, 14, 12)
barra.BackgroundTransparency = 0.15
barra.Visible = false
barra.Parent = gui
cantos(barra, 10)
borda(barra, rgb(210, 120, 70), 2)
local nomeChefe = rotulo(barra, "Telhadeira, a Lagartixa da Varanda", 16, rgb(255, 196, 140))
nomeChefe.Position = UDim2.fromOffset(12, 3)
nomeChefe.Size = UDim2.new(1, -24, 0, 20)
local fundo = Instance.new("Frame")
fundo.Position = UDim2.fromOffset(12, 26)
fundo.Size = UDim2.new(1, -24, 0, 12)
fundo.BackgroundColor3 = rgb(50, 24, 20)
fundo.BorderSizePixel = 0
fundo.Parent = barra
cantos(fundo, 6)
local vida = Instance.new("Frame")
vida.Size = UDim2.fromScale(1, 1)
vida.BackgroundColor3 = rgb(230, 90, 60)
vida.BorderSizePixel = 0
vida.Parent = fundo
cantos(vida, 6)
for _, f in { 0.6, 0.3 } do -- marcas das fases (rabo cai)
	local t = Instance.new("Frame")
	t.Position = UDim2.fromScale(f, 0)
	t.Size = UDim2.new(0, 2, 1, 0)
	t.BackgroundColor3 = Color3.new(1, 1, 1)
	t.BorderSizePixel = 0
	t.Parent = fundo
end
local NOMES_FASE = { "Calma", "Irritada", "Furiosa" }
local function atualizaChefe()
	local hp = player:GetAttribute("Cap2BossHp")
	if typeof(hp) ~= "number" then
		barra.Visible = false
		return
	end
	barra.Visible = true
	vida.Size = UDim2.fromScale(math.clamp(hp, 0, 1), 1)
	local fase = player:GetAttribute("Cap2BossFase") or 1
	nomeChefe.Text = "Telhadeira, a Lagartixa da Varanda  -  " .. (NOMES_FASE[fase] or "")
end
player:GetAttributeChangedSignal("Cap2BossHp"):Connect(atualizaChefe)
player:GetAttributeChangedSignal("Cap2BossFase"):Connect(atualizaChefe)
atualizaChefe()

-- ===== setas na borda da tela: objetivo (dourada) e mochila (azul) =====
-- QG-024: setas em gui propria sem inset: WorldToViewportPoint mede a tela inteira (antes saiam ~58 px abaixo)
local guiSetas = Instance.new("ScreenGui")
guiSetas.Name = "Cap2Setas"
guiSetas.ResetOnSpawn = false
guiSetas.IgnoreGuiInset = true
guiSetas.DisplayOrder = 20
guiSetas.Parent = player:WaitForChild("PlayerGui")

local function criaSeta(cor: Color3): TextLabel
	local l = rotulo(guiSetas, "", 15, cor, Enum.TextXAlignment.Center)
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Size = UDim2.fromOffset(190, 40)
	l.BackgroundColor3 = rgb(14, 18, 16)
	l.BackgroundTransparency = 0.25
	l.Visible = false
	cantos(l, 10)
	borda(l, cor, 2)
	return l
end
local setaObjetivo, setaMochila = criaSeta(DOURADO), criaSeta(AZUL)

local function posiciona(l: TextLabel, alvo: Vector3?, titulo: string)
	local cam = workspace.CurrentCamera
	local char = player.Character
	local raiz = char and char:FindFirstChild("HumanoidRootPart")
	if not alvo or not cam or not raiz then
		l.Visible = false
		return
	end
	local v = cam:WorldToViewportPoint(alvo + Vector3.new(0, 10, 0))
	local vp = cam.ViewportSize
	local cx, cy = vp.X / 2, vp.Y / 2
	local dx, dy = v.X - cx, v.Y - cy
	local dentro = v.Z > 0 and math.abs(dx) < cx - 110 and math.abs(dy) < cy - 70
	if not dentro then
		if v.Z < 0 then
			-- atras da camera a projecao nao serve: usa o lado no espaco da camera e empurra para baixo
			local rel = cam.CFrame:PointToObjectSpace(alvo)
			dx, dy = rel.X, math.max(math.abs(rel.Z), 1)
		end
		local k = math.min((cx - 110) / math.max(math.abs(dx), 1), (cy - 70) / math.max(math.abs(dy), 1))
		dx, dy = dx * k, dy * k
	end
	l.Position = UDim2.fromOffset(cx + dx, cy + dy)
	local d = math.floor((alvo - raiz.Position).Magnitude)
	local seta = dentro and "▼ " or (math.abs(dx) > math.abs(dy) and (dx > 0 and "► " or "◄ ") or (dy > 0 and "▼ " or "▲ "))
	l.Text = seta .. titulo .. "  " .. d .. "m"
	l.Visible = true
end

-- QG-024: coluna de luz local no alvo da missao (some de perto)
local coluna = Instance.new("Part")
coluna.Name = "ColunaMissao"
coluna.Anchored, coluna.CanCollide, coluna.CanQuery, coluna.CanTouch, coluna.CastShadow = true, false, false, false, false
coluna.Shape = Enum.PartType.Cylinder
coluna.Size = Vector3.new(90, 1.4, 1.4)
coluna.Color, coluna.Material, coluna.Transparency = DOURADO, Enum.Material.Neon, 0.65

local acc = 0
RunService.RenderStepped:Connect(function(dt)
	acc += dt
	if acc < 0.05 then return end -- QG-015: 20 atualizacoes/s das setas bastam
	acc = 0
	-- alvo da missao (GuiaAlvo, mais especifico) tem prioridade; senao o dos capitulos (Cap2Alvo)
	local alvo, nomeAlvo = player:GetAttribute("GuiaAlvo"), player:GetAttribute("GuiaAlvoNome")
	if typeof(alvo) ~= "Vector3" then alvo, nomeAlvo = player:GetAttribute("Cap2Alvo"), player:GetAttribute("Cap2AlvoNome") end
	local mochila = player:GetAttribute("Cap2Mochila")
	local raiz = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if typeof(alvo) == "Vector3" and raiz and (Vector3.new(alvo.X, raiz.Position.Y, alvo.Z) - raiz.Position).Magnitude > 18 then
		coluna.CFrame = CFrame.new(alvo + Vector3.new(0, 49, 0)) * CFrame.Angles(0, 0, math.rad(90))
		coluna.Parent = workspace
	else
		coluna.Parent = nil
	end
	posiciona(setaObjetivo, typeof(alvo) == "Vector3" and alvo or nil, tostring(nomeAlvo or "Objetivo"))
	posiciona(setaMochila, typeof(mochila) == "Vector3" and mochila or nil, "Mochila")
end)

-- ===== tarefas do dia (J) =====
local abrir = Instance.new("TextButton")
abrir.Text = "📋  Tarefas do Dia  [J]"
abrir.BackgroundColor3 = rgb(36, 58, 34)
abrir.BackgroundTransparency = 0.12
abrir.TextColor3 = Color3.new(1, 1, 1)
abrir.Font = Enum.Font.GothamBold
abrir.TextSize = 14
abrir.AnchorPoint = Vector2.new(1, 0)
abrir.Position = UDim2.new(1, -12, 0, 236)
abrir.Size = UDim2.fromOffset(190, 36)
abrir.Parent = gui
cantos(abrir, 8)
borda(abrir, rgb(150, 190, 90), 2)

local painel = Instance.new("Frame")
painel.AnchorPoint = Vector2.new(0.5, 0.5) -- QG-022: centro (antes colava na direita e cobria ATACAR/PARRY em 720p)
painel.Position = UDim2.new(0.5, 0, 0.5, 50)
painel.Size = UDim2.fromOffset(330, 232)
painel.BackgroundColor3 = rgb(22, 34, 24)
painel.BackgroundTransparency = 0.05
painel.Visible = false
painel.Parent = gui
cantos(painel, 12)
borda(painel, rgb(150, 190, 90), 2)
local tituloP = rotulo(painel, "📋  Tarefas do Dia", 18, DOURADO)
tituloP.Position = UDim2.fromOffset(12, 6)
tituloP.Size = UDim2.new(1, -24, 0, 26)
local linhas = {}
for i = 1, 3 do
	local l = rotulo(painel, "", 14, TEXTO)
	l.Position = UDim2.fromOffset(12, 36 + (i - 1) * 50)
	l.Size = UDim2.new(1, -24, 0, 46)
	l.TextYAlignment = Enum.TextYAlignment.Top
	linhas[i] = l
end
local rodape = rotulo(painel, "", 13, AZUL)
rodape.Position = UDim2.fromOffset(12, 190)
rodape.Size = UDim2.new(1, -24, 0, 36)
rodape.TextYAlignment = Enum.TextYAlignment.Top

local function horas(seg: number): string
	seg = math.max(0, math.floor(seg))
	return string.format("%dh%02d", seg // 3600, (seg % 3600) // 60)
end
local function atualizaDiarias()
	local feitas = 0
	for i = 1, 3 do
		local texto = player:GetAttribute("Diaria" .. i)
		if typeof(texto) == "string" then
			local p, m = player:GetAttribute("Diaria" .. i .. "_P") or 0, player:GetAttribute("Diaria" .. i .. "_M") or 1
			local ok = player:GetAttribute("Diaria" .. i .. "_Ok") == true
			if ok then feitas += 1 end
			linhas[i].Text = (ok and "✔ " or "• ") .. texto .. string.format("\n   %d/%d   +%d Conhecimento", p, m, player:GetAttribute("Diaria" .. i .. "_K") or 0)
			linhas[i].TextColor3 = ok and VERDE or TEXTO
		else
			linhas[i].Text = "Carregando tarefas..."
		end
	end
	local reset = player:GetAttribute("DiariaResetEm")
	local falta = typeof(reset) == "number" and horas(reset - os.time()) or "?"
	local bonus = player:GetAttribute("DiariaBonus") == true
	rodape.Text = (bonus and "✔ Bonus do dia recebido. " or ("Todas as 3: +" .. (player:GetAttribute("DiariaBonusK") or 0) .. " Conhecimento. ")) .. "Novas em " .. falta .. "."
	abrir.Text = "📋  Tarefas do Dia  " .. feitas .. "/3  [J]"
end
for i = 1, 3 do
	for _, suf in { "", "_P", "_M", "_K", "_Ok" } do
		player:GetAttributeChangedSignal("Diaria" .. i .. suf):Connect(atualizaDiarias)
	end
end
player:GetAttributeChangedSignal("DiariaBonus"):Connect(atualizaDiarias)
player:GetAttributeChangedSignal("DiariaResetEm"):Connect(atualizaDiarias)
task.spawn(function()
	while gui.Parent do
		task.wait(30)
		if painel.Visible then atualizaDiarias() end
	end
end)
atualizaDiarias()

local function alterna()
	painel.Visible = not painel.Visible
	if painel.Visible then atualizaDiarias() end
end
abrir.MouseButton1Click:Connect(alterna)
UserInputService.InputBegan:Connect(function(input, processado)
	if processado then return end
	if input.KeyCode == Enum.KeyCode.J then alterna() end
end)
