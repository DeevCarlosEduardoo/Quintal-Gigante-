-- QG-026 cliente da cozinha (PC): tecla U abre/fecha; cozinhar pede fogueira perto, usar vale em qualquer lugar.
-- Mostra tambem os efeitos ativos com o tempo que falta. Copiado ao PlayerGui por Cozinha.server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local pedido = remotes:WaitForChild("Cozinha")
local avisoRemote = remotes:WaitForChild("CozinhaMsg")
local Dados = require(ReplicatedStorage.Shared.Data.Cozinha)

if player:WaitForChild("PlayerGui"):FindFirstChild("CozinhaHud") then return end

local rgb = Color3.fromRGB
local TEXTO, VERDE, VERMELHO = rgb(245, 238, 210), rgb(124, 255, 154), rgb(255, 122, 122)

local gui = Instance.new("ScreenGui")
gui.Name = "CozinhaHud"
gui.ResetOnSpawn = false
gui.DisplayOrder = 23
gui.Parent = player.PlayerGui

local function cantos(o: GuiObject, r: number) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r) c.Parent = o end
local function rotulo(pai: Instance, texto: string, tam: number, cor: Color3?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = texto
	l.TextSize = tam
	l.TextColor3 = cor or TEXTO
	l.Font = Enum.Font.GothamBold
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextWrapped = true
	l.Parent = pai
	return l
end
local function botao(pai: Instance, texto: string, cor: Color3, acao: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Text = texto
	b.BackgroundColor3 = cor
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.Parent = pai
	cantos(b, 8)
	b.MouseButton1Click:Connect(acao)
	return b
end

local painel = Instance.new("Frame")
painel.AnchorPoint = Vector2.new(0.5, 0.5)
painel.Position = UDim2.fromScale(0.5, 0.5)
painel.Size = UDim2.fromOffset(580, 470)
painel.BackgroundColor3 = rgb(40, 30, 20)
painel.Visible = false
painel.Parent = gui
cantos(painel, 16)
local titulo = rotulo(painel, "🍲 Cozinha", 24, rgb(255, 214, 120))
titulo.Position = UDim2.fromOffset(16, 8)
titulo.Size = UDim2.fromOffset(300, 32)
local sub = rotulo(painel, "Cozinhe perto da fogueira da base; use em qualquer lugar. 1 prato e 1 bebida ativos por vez.", 12, rgb(215, 200, 170))
sub.Position = UDim2.fromOffset(16, 40)
sub.Size = UDim2.new(1, -32, 0, 18)
local fechar = botao(painel, "X", rgb(110, 40, 36), function() painel.Visible = false end)
fechar.Position = UDim2.new(1, -46, 0, 10)
fechar.Size = UDim2.fromOffset(34, 30)

local linhas = {}
for i, id in Dados.ORDEM do
	local r = Dados.RECEITAS[id]
	local f = Instance.new("Frame")
	f.Position = UDim2.fromOffset(10, 66 + (i - 1) * 80)
	f.Size = UDim2.new(1, -20, 0, 74)
	f.BackgroundColor3 = rgb(62, 46, 30)
	f.Parent = painel
	cantos(f, 10)
	local ic = rotulo(f, r.icone, 30)
	ic.Position = UDim2.fromOffset(8, 0)
	ic.Size = UDim2.fromOffset(40, 74)
	local nome = rotulo(f, "", 16)
	nome.Position = UDim2.fromOffset(54, 4)
	nome.Size = UDim2.new(1, -184, 0, 20)
	local desc = rotulo(f, r.desc, 12, rgb(215, 200, 170))
	desc.Position = UDim2.fromOffset(54, 25)
	desc.Size = UDim2.new(1, -184, 0, 30)
	local custo = rotulo(f, "", 12)
	custo.Position = UDim2.fromOffset(54, 55)
	custo.Size = UDim2.new(1, -184, 0, 16)
	local fazer = botao(f, "Cozinhar", rgb(150, 95, 40), function() pedido:FireServer("cozinhar", id) end)
	fazer.Position = UDim2.new(1, -120, 0, 8)
	fazer.Size = UDim2.fromOffset(110, 27)
	local usar = botao(f, "Usar", rgb(40, 130, 70), function() pedido:FireServer("usar", id) end)
	usar.Position = UDim2.new(1, -120, 0, 40)
	usar.Size = UDim2.fromOffset(110, 27)
	linhas[id] = { nome = nome, custo = custo, usar = usar }
end

local function refresca()
	if not painel.Visible then return end
	for id, l in linhas do
		local r = Dados.RECEITAS[id]
		local tenho = player:GetAttribute("Inv_" .. id) or 0
		l.nome.Text = r.nome .. "  x" .. tenho
		l.usar.BackgroundColor3 = tenho > 0 and rgb(40, 130, 70) or rgb(80, 76, 70)
		local partes, ok = {}, true
		for item, n in r.custo do
			local tem = player:GetAttribute("Inv_" .. item) or 0
			if tem < n then ok = false end
			table.insert(partes, (Dados.NOMES[item] or item) .. " " .. tem .. "/" .. n)
		end
		table.sort(partes)
		l.custo.Text = table.concat(partes, "   ")
		l.custo.TextColor3 = ok and VERDE or VERMELHO
	end
end
player.AttributeChanged:Connect(function(nome)
	if string.sub(nome, 1, 4) == "Inv_" then refresca() end
end)

local function alterna(abrir: boolean?)
	painel.Visible = if abrir == nil then not painel.Visible else abrir
	refresca()
end

-- aviso
local toast = rotulo(gui, "", 16)
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, 190)
toast.Size = UDim2.fromOffset(560, 40)
toast.BackgroundColor3 = rgb(32, 24, 16)
toast.BackgroundTransparency = 0.12
toast.TextXAlignment = Enum.TextXAlignment.Center
toast.Visible = false
cantos(toast, 10)
local toastId = 0
avisoRemote.OnClientEvent:Connect(function(texto, ok)
	if texto == "abrir" then return alterna(true) end
	toastId += 1
	local meu = toastId
	toast.Text = texto
	toast.TextColor3 = ok and VERDE or VERMELHO
	toast.Visible = true
	task.delay(3, function() if meu == toastId then toast.Visible = false end end)
end)

-- efeitos ativos (acima da barra de estamina; so aparece com efeito)
local ativos = rotulo(gui, "", 14, rgb(255, 232, 170))
ativos.AnchorPoint = Vector2.new(0.5, 1)
ativos.Position = UDim2.new(0.5, 0, 1, -146)
ativos.Size = UDim2.fromOffset(520, 18)
ativos.TextXAlignment = Enum.TextXAlignment.Center
ativos.TextStrokeTransparency = 0.35
ativos.Visible = false
task.spawn(function()
	while gui.Parent do
		local partes = {}
		for _, slot in Dados.SLOTS do
			local r = Dados.RECEITAS[player:GetAttribute("Buff_" .. slot) or ""]
			local resta = (player:GetAttribute("BuffFim_" .. slot) or 0) - workspace:GetServerTimeNow()
			if r and resta > 0 then table.insert(partes, string.format("%s %s %ds", r.icone, r.nome, math.ceil(resta))) end
		end
		ativos.Visible = #partes > 0
		ativos.Text = table.concat(partes, "   ·   ")
		task.wait(0.5)
	end
end)

UserInputService.InputBegan:Connect(function(input, processado)
	if processado then return end
	if input.KeyCode == Enum.KeyCode.U then alterna() end
end)
