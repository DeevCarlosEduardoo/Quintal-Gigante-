-- QG-014 cliente do esquadrao (PC): lista no HUD (vida e distancia), painel P para convidar/aceitar/sair, aviso de caido.
-- So le atributos (EsqIds, EsqConvite, Caido, CaidoAte), vida do Humanoid dos amigos e envia pedidos em EsqAcao.
-- O servidor valida tudo. Fica em shared/systems e Esquadrao.server copia para o PlayerGui.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local acao = remotes:WaitForChild("EsqAcao")
local msgRemote = remotes:WaitForChild("EsqMsg")

local rgb = Color3.fromRGB
local TEXTO, VERDE, VERMELHO, AZUL, DOURADO = rgb(245, 238, 210), rgb(124, 255, 154), rgb(255, 122, 122), rgb(150, 230, 255), rgb(255, 214, 120)

if player:WaitForChild("PlayerGui"):FindFirstChild("EsquadraoHud") then return end
local gui = Instance.new("ScreenGui")
gui.Name = "EsquadraoHud"
gui.ResetOnSpawn = false
gui.DisplayOrder = 22
gui.Parent = player.PlayerGui

local function cantos(o: GuiObject, r: number) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r) c.Parent = o end
local function borda(o: GuiObject, cor: Color3, esp: number) local s = Instance.new("UIStroke") s.Color = cor s.Thickness = esp s.Parent = o end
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
local function botao(pai: Instance, texto: string, cor: Color3, tam: UDim2, pos: UDim2): TextButton
	local b = Instance.new("TextButton")
	b.Text = texto
	b.BackgroundColor3 = cor
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.Size, b.Position = tam, pos
	b.Parent = pai
	cantos(b, 6)
	return b
end

-- ===== aviso curto =====
local aviso = rotulo(gui, "", 16, TEXTO, Enum.TextXAlignment.Center)
aviso.AnchorPoint = Vector2.new(0.5, 0)
aviso.Position = UDim2.new(0.5, 0, 0, 100)
aviso.Size = UDim2.fromOffset(560, 40)
aviso.BackgroundColor3 = rgb(16, 24, 30)
aviso.BackgroundTransparency = 0.15
aviso.Visible = false
cantos(aviso, 10)
local avisoId = 0
msgRemote.OnClientEvent:Connect(function(texto, ok)
	if typeof(texto) ~= "string" then return end
	avisoId += 1
	local meu = avisoId
	aviso.Text = texto
	aviso.TextColor3 = ok and VERDE or VERMELHO
	aviso.Visible = true
	task.delay(4.5, function() if meu == avisoId then aviso.Visible = false end end)
end)

-- ===== aviso proprio de caido =====
local caidoTxt = rotulo(gui, "", 26, VERMELHO, Enum.TextXAlignment.Center)
caidoTxt.AnchorPoint = Vector2.new(0.5, 0.5)
caidoTxt.Position = UDim2.fromScale(0.5, 0.45)
caidoTxt.Size = UDim2.fromOffset(620, 90)
caidoTxt.BackgroundColor3 = rgb(30, 10, 10)
caidoTxt.BackgroundTransparency = 0.25
caidoTxt.Visible = false
cantos(caidoTxt, 14)

-- ===== lista do esquadrao (esquerda) =====
local lista = Instance.new("Frame")
lista.Position = UDim2.fromOffset(12, 330)
lista.Size = UDim2.fromOffset(230, 10)
lista.BackgroundTransparency = 1
lista.Visible = false
lista.Parent = gui
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = lista

local linhas: { [number]: { quadro: Frame, nome: TextLabel, barra: Frame, info: TextLabel } } = {}
local function linha(i: number)
	if linhas[i] then return linhas[i] end
	local q = Instance.new("Frame")
	q.Size = UDim2.fromOffset(230, 40)
	q.BackgroundColor3 = rgb(16, 24, 30)
	q.BackgroundTransparency = 0.2
	q.LayoutOrder = i
	q.Parent = lista
	cantos(q, 8)
	borda(q, AZUL, 1)
	local n = rotulo(q, "", 14, TEXTO)
	n.Position, n.Size = UDim2.fromOffset(8, 2), UDim2.new(1, -90, 0, 18)
	local info = rotulo(q, "", 13, AZUL, Enum.TextXAlignment.Right)
	info.Position, info.Size = UDim2.new(1, -86, 0, 2), UDim2.fromOffset(78, 18)
	local fundo = Instance.new("Frame")
	fundo.Position, fundo.Size = UDim2.fromOffset(8, 25), UDim2.new(1, -16, 0, 9)
	fundo.BackgroundColor3 = rgb(50, 22, 22)
	fundo.BorderSizePixel = 0
	fundo.Parent = q
	cantos(fundo, 4)
	local v = Instance.new("Frame")
	v.Size = UDim2.fromScale(1, 1)
	v.BackgroundColor3 = VERDE
	v.BorderSizePixel = 0
	v.Parent = fundo
	cantos(v, 4)
	linhas[i] = { quadro = q, nome = n, barra = v, info = info }
	return linhas[i]
end

local function membros(): { Player }
	local out = {}
	local ids = player:GetAttribute("EsqIds")
	if typeof(ids) ~= "string" or ids == "" then return out end
	for s in string.gmatch(ids, "%d+") do
		local p = Players:GetPlayerByUserId(tonumber(s) :: number)
		if p then table.insert(out, p) end
	end
	return out
end

local function atualizaLista()
	local ms = membros()
	lista.Visible = #ms > 1
	local minhaRaiz = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local n = 0
	for _, p in ms do
		if p ~= player then
			n += 1
			local l = linha(n)
			l.quadro.Visible = true
			local c = p.Character
			local h = c and c:FindFirstChildOfClass("Humanoid")
			local r = c and c:FindFirstChild("HumanoidRootPart")
			local caido = p:GetAttribute("Caido") == true
			l.nome.Text = (ms[1] == p and "★ " or "") .. p.DisplayName
			local frac = (h and h.MaxHealth > 0) and math.clamp(h.Health / h.MaxHealth, 0, 1) or 0
			l.barra.Size = UDim2.fromScale(frac, 1)
			l.barra.BackgroundColor3 = caido and DOURADO or (frac < 0.3 and VERMELHO or VERDE)
			if caido then
				local ate = p:GetAttribute("CaidoAte")
				local resta = typeof(ate) == "number" and math.max(0, math.ceil(ate - workspace:GetServerTimeNow())) or 0
				l.info.Text = "CAIDO " .. resta .. "s"
				l.info.TextColor3 = DOURADO
			else
				local d = (r and minhaRaiz) and math.floor((r.Position - minhaRaiz.Position).Magnitude) or nil
				l.info.Text = d and (d .. "m") or "--"
				l.info.TextColor3 = AZUL
			end
		end
	end
	for i = n + 1, #linhas do linhas[i].quadro.Visible = false end
	lista.Size = UDim2.fromOffset(230, math.max(10, n * 44))
	-- proprio estado de caido
	if player:GetAttribute("Caido") == true then
		local ate = player:GetAttribute("CaidoAte")
		local resta = typeof(ate) == "number" and math.max(0, math.ceil(ate - workspace:GetServerTimeNow())) or 0
		caidoTxt.Text = "VOCE CAIU!\nUm amigo precisa segurar E perto de voce: " .. resta .. "s"
		caidoTxt.Visible = true
	else
		caidoTxt.Visible = false
	end
end

-- ===== painel P =====
local abrir = botao(gui, "👥 Esquadrao [P]", rgb(26, 50, 70), UDim2.fromOffset(150, 30), UDim2.fromOffset(12, 292))
borda(abrir, AZUL, 2)

local painel = Instance.new("Frame")
painel.Position = UDim2.fromOffset(12, 330)
painel.Size = UDim2.fromOffset(300, 340)
painel.BackgroundColor3 = rgb(16, 26, 34)
painel.BackgroundTransparency = 0.05
painel.Visible = false
painel.ZIndex = 5
painel.Parent = gui
cantos(painel, 12)
borda(painel, AZUL, 2)
local titulo = rotulo(painel, "👥 Esquadrao (ate 4)", 17, DOURADO)
titulo.Position, titulo.Size = UDim2.fromOffset(12, 6), UDim2.new(1, -24, 0, 24)
local conviteTxt = rotulo(painel, "", 14, TEXTO)
conviteTxt.Position, conviteTxt.Size = UDim2.fromOffset(12, 34), UDim2.new(1, -24, 0, 36)
local aceitarB = botao(painel, "Aceitar", rgb(40, 110, 60), UDim2.fromOffset(90, 26), UDim2.fromOffset(12, 72))
local recusarB = botao(painel, "Recusar", rgb(120, 50, 50), UDim2.fromOffset(90, 26), UDim2.fromOffset(110, 72))
local sairB = botao(painel, "Sair do esquadrao", rgb(120, 50, 50), UDim2.fromOffset(160, 26), UDim2.fromOffset(12, 72))
local sub = rotulo(painel, "Jogadores no servidor:", 13, AZUL)
sub.Position, sub.Size = UDim2.fromOffset(12, 104), UDim2.new(1, -24, 0, 18)
local rolagem = Instance.new("ScrollingFrame")
rolagem.Position, rolagem.Size = UDim2.fromOffset(10, 124), UDim2.new(1, -20, 1, -132)
rolagem.BackgroundTransparency = 1
rolagem.BorderSizePixel = 0
rolagem.ScrollBarThickness = 4
rolagem.AutomaticCanvasSize = Enum.AutomaticSize.Y
rolagem.CanvasSize = UDim2.new()
rolagem.Parent = painel
local lay2 = Instance.new("UIListLayout")
lay2.Padding = UDim.new(0, 4)
lay2.Parent = rolagem

local function reconstroiPainel()
	for _, f in rolagem:GetChildren() do
		if f:IsA("Frame") then f:Destroy() end
	end
	local ms = membros()
	local emEsq = #ms > 1
	local lider = ms[1]
	local convite = player:GetAttribute("EsqConvite")
	local temConvite = typeof(convite) == "string" and not emEsq
	conviteTxt.Text = temConvite and (convite .. " convidou voce!") or (emEsq and ("Membros: " .. #ms .. "/4") or "Voce esta sozinho. Convide alguem (o dono do convite vira lider).")
	aceitarB.Visible, recusarB.Visible = temConvite, temConvite
	sairB.Visible = emEsq
	for _, p in Players:GetPlayers() do
		if p ~= player then
			local f = Instance.new("Frame")
			f.Size = UDim2.new(1, -6, 0, 28)
			f.BackgroundColor3 = rgb(28, 42, 52)
			f.ZIndex = 6
			f.Parent = rolagem
			cantos(f, 6)
			local nm = rotulo(f, p.DisplayName .. ((table.find(ms, p)) and "  ✔" or ""), 13, TEXTO)
			nm.Position, nm.Size = UDim2.fromOffset(8, 0), UDim2.new(1, -90, 1, 0)
			nm.ZIndex = 7
			if not table.find(ms, p) and (not emEsq or lider == player) and #ms < 4 then
				local b = botao(f, "Convidar", rgb(34, 90, 130), UDim2.fromOffset(70, 22), UDim2.new(1, -76, 0, 3))
				b.ZIndex = 7
				b.MouseButton1Click:Connect(function()
					acao:FireServer("convidar", p.UserId)
				end)
			end
		end
	end
end

aceitarB.MouseButton1Click:Connect(function() acao:FireServer("aceitar") end)
recusarB.MouseButton1Click:Connect(function() acao:FireServer("recusar") end)
sairB.MouseButton1Click:Connect(function() acao:FireServer("sair") end)

local function alterna()
	painel.Visible = not painel.Visible
	lista.Position = UDim2.fromOffset(12, painel.Visible and 678 or 330)
	if painel.Visible then reconstroiPainel() end
end
abrir.MouseButton1Click:Connect(alterna)
UserInputService.InputBegan:Connect(function(input, processado)
	if processado then return end
	if input.KeyCode == Enum.KeyCode.P then alterna() end
end)

local function reabre() if painel.Visible then reconstroiPainel() end end
player:GetAttributeChangedSignal("EsqIds"):Connect(reabre)
player:GetAttributeChangedSignal("EsqConvite"):Connect(function()
	reabre()
	if typeof(player:GetAttribute("EsqConvite")) == "string" and not painel.Visible then alterna() end -- convite abre o painel
end)
Players.PlayerAdded:Connect(reabre)
Players.PlayerRemoving:Connect(function() task.defer(reabre) end)

-- laco leve (5x por segundo) so atualiza texto/barras de ate 3 amigos
task.spawn(function()
	while gui.Parent do
		atualizaLista()
		task.wait(0.2)
	end
end)
