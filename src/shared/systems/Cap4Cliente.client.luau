-- QG-018 cliente do Capitulo 4 (PC): barra de AR clara do mergulho (aviso quando acaba, vinheta vermelha sem ar),
-- barra do Rei Sapo Cururu e avisos. So le atributos do jogador (O2, O2Max, Submerso, O2Aviso, Cap4Boss*) e o remote Cap4Msg.
-- O servidor (Mergulho.luau / Capitulo4.server) decide tudo. Fica em shared/systems e o servidor copia para o PlayerGui.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local msgRemote = remotes:WaitForChild("Cap4Msg", 30)
if not msgRemote then return end

local rgb = Color3.fromRGB
local TEXTO, VERDE, VERMELHO, CIANO, AMARELO = rgb(245, 238, 210), rgb(124, 255, 154), rgb(255, 122, 122), rgb(120, 232, 255), rgb(255, 214, 90)

if player:WaitForChild("PlayerGui"):FindFirstChild("Cap4Hud") then return end
local gui = Instance.new("ScreenGui")
gui.Name = "Cap4Hud"
gui.ResetOnSpawn = false
gui.DisplayOrder = 23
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

-- ===== avisos =====
local aviso = rotulo(gui, "", 17, TEXTO, Enum.TextXAlignment.Center)
aviso.AnchorPoint = Vector2.new(0.5, 0)
aviso.Position = UDim2.new(0.5, 0, 0, 205)
aviso.Size = UDim2.fromOffset(660, 52)
aviso.BackgroundColor3 = rgb(14, 26, 30)
aviso.BackgroundTransparency = 0.15
aviso.Visible = false
cantos(aviso, 10)
local grande = rotulo(gui, "", 24, TEXTO, Enum.TextXAlignment.Center)
grande.AnchorPoint = Vector2.new(0.5, 0.5)
grande.Position = UDim2.fromScale(0.5, 0.3)
grande.Size = UDim2.fromOffset(760, 110)
grande.BackgroundColor3 = rgb(10, 18, 22)
grande.BackgroundTransparency = 0.2
grande.Visible = false
cantos(grande, 14)
borda(grande, CIANO, 2)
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

-- ===== barra de AR (so aparece mergulhando ou ate o ar voltar ao maximo) =====
local arBox = Instance.new("Frame")
arBox.AnchorPoint = Vector2.new(0.5, 1)
arBox.Position = UDim2.new(0.5, 0, 1, -118)
arBox.Size = UDim2.fromOffset(340, 40)
arBox.BackgroundColor3 = rgb(8, 30, 42)
arBox.BackgroundTransparency = 0.12
arBox.Visible = false
arBox.Parent = gui
cantos(arBox, 12)
local arBorda = borda(arBox, CIANO, 2)
local arTexto = rotulo(arBox, "AR", 14, TEXTO, Enum.TextXAlignment.Center)
arTexto.Position = UDim2.fromOffset(0, 2)
arTexto.Size = UDim2.new(1, 0, 0, 16)
arTexto.ZIndex = 3
local arFundo = Instance.new("Frame")
arFundo.Position = UDim2.fromOffset(10, 21)
arFundo.Size = UDim2.new(1, -20, 0, 12)
arFundo.BackgroundColor3 = rgb(14, 52, 70)
arFundo.BorderSizePixel = 0
arFundo.Parent = arBox
cantos(arFundo, 6)
local arBarra = Instance.new("Frame")
arBarra.Size = UDim2.fromScale(1, 1)
arBarra.BackgroundColor3 = CIANO
arBarra.BorderSizePixel = 0
arBarra.Parent = arFundo
cantos(arBarra, 6)
local arAlerta = rotulo(gui, "POUCO AR! SUBA!", 28, AMARELO, Enum.TextXAlignment.Center)
arAlerta.AnchorPoint = Vector2.new(0.5, 1)
arAlerta.Position = UDim2.new(0.5, 0, 1, -164)
arAlerta.Size = UDim2.fromOffset(420, 36)
arAlerta.Visible = false
arAlerta.TextStrokeTransparency = 0.2
local vinheta = Instance.new("Frame")
vinheta.Size = UDim2.fromScale(1, 1)
vinheta.BackgroundColor3 = rgb(200, 30, 30)
vinheta.BackgroundTransparency = 1
vinheta.BorderSizePixel = 0
vinheta.ZIndex = 0
vinheta.Parent = gui
local azul = Instance.new("Frame") -- tom azul leve debaixo d'agua
azul.Size = UDim2.fromScale(1, 1)
azul.BackgroundColor3 = rgb(30, 110, 150)
azul.BackgroundTransparency = 1
azul.BorderSizePixel = 0
azul.ZIndex = 0
azul.Parent = gui

local function atualizaAr()
	local o2, mx = player:GetAttribute("O2"), player:GetAttribute("O2Max")
	if typeof(o2) ~= "number" or typeof(mx) ~= "number" or mx <= 0 then
		arBox.Visible = false
		return
	end
	local sub = player:GetAttribute("Submerso") == true
	arBox.Visible = sub or o2 < mx - 0.2
	local f = math.clamp(o2 / mx, 0, 1)
	arBarra.Size = UDim2.fromScale(f, 1)
	arTexto.Text = string.format("AR  %d / %d s", math.ceil(o2), mx)
	local alerta = player:GetAttribute("O2Aviso") == true
	arBarra.BackgroundColor3 = (o2 <= 0 and VERMELHO) or (alerta and AMARELO) or CIANO
	arBorda.Color = (o2 <= 0 and VERMELHO) or (alerta and AMARELO) or CIANO
	arAlerta.Visible = alerta or (sub and o2 <= 0)
	arAlerta.Text = o2 <= 0 and "SEM AR! SUBA JA!" or "POUCO AR! SUBA!"
	arAlerta.TextColor3 = o2 <= 0 and VERMELHO or AMARELO
	azul.BackgroundTransparency = sub and 0.88 or 1
end
for _, a in { "O2", "O2Max", "Submerso", "O2Aviso" } do
	player:GetAttributeChangedSignal(a):Connect(atualizaAr)
end
atualizaAr()

-- pulsa o aviso e a vinheta so enquanto precisa (nada rodando de graca)
RunService.RenderStepped:Connect(function()
	local o2 = player:GetAttribute("O2") or 1
	if player:GetAttribute("O2Aviso") == true then
		local p = (math.sin(os.clock() * 7) + 1) / 2
		arAlerta.TextTransparency = 0.45 * (1 - p)
		vinheta.BackgroundTransparency = o2 <= 0 and (0.75 - 0.2 * p) or 0.95 - 0.05 * p
	elseif vinheta.BackgroundTransparency < 1 then
		vinheta.BackgroundTransparency = 1
		arAlerta.TextTransparency = 0
	end
end)

-- ===== barra do chefe =====
local barra = Instance.new("Frame")
barra.AnchorPoint = Vector2.new(0.5, 0)
barra.Position = UDim2.new(0.5, 0, 0, 272)
barra.Size = UDim2.fromOffset(520, 46)
barra.BackgroundColor3 = rgb(10, 24, 20)
barra.BackgroundTransparency = 0.15
barra.Visible = false
barra.Parent = gui
cantos(barra, 10)
borda(barra, rgb(90, 200, 150), 2)
local nomeChefe = rotulo(barra, "Rei Sapo Cururu", 16, rgb(170, 250, 200))
nomeChefe.Position = UDim2.fromOffset(12, 3)
nomeChefe.Size = UDim2.new(1, -24, 0, 20)
local fundo = Instance.new("Frame")
fundo.Position = UDim2.fromOffset(12, 26)
fundo.Size = UDim2.new(1, -24, 0, 12)
fundo.BackgroundColor3 = rgb(20, 46, 36)
fundo.BorderSizePixel = 0
fundo.Parent = barra
cantos(fundo, 6)
local vida = Instance.new("Frame")
vida.Size = UDim2.fromScale(1, 1)
vida.BackgroundColor3 = rgb(80, 210, 140)
vida.BorderSizePixel = 0
vida.Parent = fundo
cantos(vida, 6)
for _, f in { 0.6, 0.3 } do -- marcas das fases (gola inflada)
	local t = Instance.new("Frame")
	t.Position = UDim2.fromScale(f, 0)
	t.Size = UDim2.new(0, 2, 1, 0)
	t.BackgroundColor3 = Color3.new(1, 1, 1)
	t.BorderSizePixel = 0
	t.Parent = fundo
end
local NOMES_FASE = { "Coaxo", "Salto Real", "Furia da Poca" }
local function atualizaChefe()
	local hp = player:GetAttribute("Cap4BossHp")
	if typeof(hp) ~= "number" then
		barra.Visible = false
		return
	end
	barra.Visible = true
	vida.Size = UDim2.fromScale(math.clamp(hp, 0, 1), 1)
	nomeChefe.Text = "Rei Sapo Cururu, Soberano da Poca  -  " .. (NOMES_FASE[player:GetAttribute("Cap4BossFase") or 1] or "")
end
player:GetAttributeChangedSignal("Cap4BossHp"):Connect(atualizaChefe)
player:GetAttributeChangedSignal("Cap4BossFase"):Connect(atualizaChefe)
atualizaChefe()
