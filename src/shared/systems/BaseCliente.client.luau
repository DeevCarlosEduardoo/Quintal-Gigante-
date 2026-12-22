-- QG-011 cliente da base (PC): menu de construcao (tecla K; B e a Mochila do CraftHud), fantasma verde/vermelho, demolir e painel do bau.
-- Fica em shared/systems e o servidor (Base.server) copia para o PlayerGui. O cliente so mostra e pede:
-- quem decide se pode construir e o servidor (mesmas regras em BaseRegras).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local construirRemote = remotes:WaitForChild("Construir")
local msgRemote = remotes:WaitForChild("BaseMsg")
local bauAbrirRemote = remotes:WaitForChild("BauAbrir")
local bauMoverRemote = remotes:WaitForChild("BauMover")
local Dados = require(ReplicatedStorage.Shared.Data.Base)
local BasePecas = require(ReplicatedStorage.Shared.Systems.BasePecas)
local BaseRegras = require(ReplicatedStorage.Shared.Systems.BaseRegras)

local rgb = Color3.fromRGB
local VERDE, VERMELHO = rgb(124, 255, 154), rgb(255, 122, 122)

-- ===== UI base =====
if player:WaitForChild("PlayerGui"):FindFirstChild("BaseHud") then return end -- ja rodando (evita copia dupla)
local gui = Instance.new("ScreenGui")
gui.Name = "BaseHud"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")

local function cantos(o: GuiObject, r: number) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r) c.Parent = o end
local function borda(o: GuiObject, cor: Color3, esp: number) local s = Instance.new("UIStroke") s.Color = cor s.Thickness = esp s.Parent = o return s end
local function rotulo(pai: Instance, texto: string, tam: number, cor: Color3?, fonte: Enum.Font?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = texto
	l.TextSize = tam
	l.TextColor3 = cor or rgb(245, 238, 210)
	l.Font = fonte or Enum.Font.GothamBold
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = pai
	return l
end

-- botao fixo para abrir o menu
local botao = Instance.new("TextButton")
botao.Name = "BotaoConstruir"
botao.AnchorPoint = Vector2.new(0, 0.5)
botao.Position = UDim2.new(0, 12, 0.5, 110) -- QG-022: sobe para nao cobrir o painel de tier (Cap3) em 1280x720
botao.Size = UDim2.fromOffset(150, 42)
botao.BackgroundColor3 = rgb(36, 58, 34)
botao.BackgroundTransparency = 0.12
botao.Text = "🏗  Construir  [K]"
botao.Font = Enum.Font.GothamBold
botao.TextSize = 16
botao.TextColor3 = rgb(245, 238, 210)
botao.AutoButtonColor = true
botao.Parent = gui
cantos(botao, 12)
borda(botao, rgb(150, 190, 90), 2)

-- painel do menu
local painel = Instance.new("Frame")
painel.Name = "MenuConstrucao"
painel.AnchorPoint = Vector2.new(0, 0.5)
painel.Position = UDim2.new(0, 12, 0.5, -20)
painel.Size = UDim2.fromOffset(316, 500)
painel.BackgroundColor3 = rgb(20, 34, 22)
painel.BackgroundTransparency = 0.06
painel.Visible = false
painel.Parent = gui
cantos(painel, 14)
borda(painel, rgb(150, 190, 90), 2)

local titulo = rotulo(painel, "🏗  Construir sua base", 20)
titulo.Position = UDim2.fromOffset(14, 8)
titulo.Size = UDim2.new(1, -28, 0, 26)
local sub = rotulo(painel, "Escolha uma peca, aponte no chao e clique.", 12, rgb(190, 205, 170), Enum.Font.Gotham)
sub.Position = UDim2.fromOffset(14, 34)
sub.Size = UDim2.new(1, -28, 0, 16)

local lista = Instance.new("ScrollingFrame")
lista.Position = UDim2.fromOffset(8, 56)
lista.Size = UDim2.new(1, -16, 1, -160)
lista.BackgroundTransparency = 1
lista.BorderSizePixel = 0
lista.ScrollBarThickness = 5
lista.CanvasSize = UDim2.new()
lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
lista.Parent = painel
local lay = Instance.new("UIListLayout")
lay.Padding = UDim.new(0, 6)
lay.SortOrder = Enum.SortOrder.LayoutOrder
lay.Parent = lista

local demolirBtn = Instance.new("TextButton")
demolirBtn.Position = UDim2.new(0, 10, 1, -98)
demolirBtn.Size = UDim2.new(0.5, -14, 0, 34)
demolirBtn.BackgroundColor3 = rgb(110, 40, 36)
demolirBtn.Text = "🔨 Demolir"
demolirBtn.Font = Enum.Font.GothamBold
demolirBtn.TextSize = 15
demolirBtn.TextColor3 = rgb(255, 232, 220)
demolirBtn.Parent = painel
cantos(demolirBtn, 10)
local fecharBtn = demolirBtn:Clone()
fecharBtn.Position = UDim2.new(0.5, 4, 1, -98)
fecharBtn.BackgroundColor3 = rgb(48, 70, 46)
fecharBtn.Text = "Fechar [K]"
fecharBtn.Parent = painel
cantos(fecharBtn, 10)
local ajuda = rotulo(painel, "Clique = colocar   R = girar   X = cancelar\nParedes e portas encaixam na borda da fundacao.\nDemolir devolve 70% do material.", 11, rgb(190, 205, 170), Enum.Font.Gotham)
ajuda.Position = UDim2.new(0, 12, 1, -58)
ajuda.Size = UDim2.new(1, -24, 0, 50)
ajuda.TextYAlignment = Enum.TextYAlignment.Top
ajuda.TextWrapped = true

-- dica sobre o fantasma (centro, acima da hotbar)
local dica = Instance.new("TextLabel")
dica.AnchorPoint = Vector2.new(0.5, 1)
dica.Position = UDim2.new(0.5, 0, 1, -100)
dica.Size = UDim2.fromOffset(520, 32)
dica.BackgroundColor3 = rgb(16, 28, 18)
dica.BackgroundTransparency = 0.2
dica.Font = Enum.Font.GothamBold
dica.TextSize = 16
dica.TextColor3 = rgb(245, 238, 210)
dica.Visible = false
dica.Parent = gui
cantos(dica, 10)

-- toast de mensagem do servidor
local toast = Instance.new("TextLabel")
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, 74)
toast.Size = UDim2.fromOffset(480, 38)
toast.BackgroundColor3 = rgb(18, 32, 20)
toast.BackgroundTransparency = 0.12
toast.Font = Enum.Font.GothamBold
toast.TextSize = 17
toast.Visible = false
toast.Parent = gui
cantos(toast, 12)
local toastId = 0
local function aviso(texto: string, ok: boolean)
	toastId += 1
	local meu = toastId
	toast.Text = texto
	toast.TextColor3 = ok and rgb(220, 255, 225) or rgb(255, 205, 195)
	toast.Visible = true
	task.delay(2.4, function()
		if meu == toastId then toast.Visible = false end
	end)
end
msgRemote.OnClientEvent:Connect(aviso)

-- ===== cartas das pecas =====
local cartas = {}
local function custoRico(custo: { [string]: number }): string
	local partes = {}
	for _, item in Dados.ITENS do
		local n = custo[item]
		if n then
			local tem = (player:GetAttribute("Inv_" .. item) or 0) >= n
			local cor = tem and "#7CFF9A" or "#FF7A7A"
			table.insert(partes, string.format('<font color="%s">%d %s</font>', cor, n, Dados.NOMES[item] or item))
		end
	end
	return table.concat(partes, "   ")
end

local function atualizaCustos()
	for tipo, c in cartas do
		c.custo.Text = custoRico(Dados.pecas[tipo].custo)
	end
end

local selecionado: string? = nil
local demolindo = false
local giro = 0
local setModo

for ordem, tipo in Dados.ORDEM do
	local def = Dados.pecas[tipo]
	local carta = Instance.new("TextButton")
	carta.LayoutOrder = ordem
	carta.Size = UDim2.new(1, -6, 0, 70)
	carta.BackgroundColor3 = rgb(32, 52, 34)
	carta.Text = ""
	carta.AutoButtonColor = true
	carta.Parent = lista
	cantos(carta, 10)
	local st = borda(carta, rgb(100, 120, 80), 1.5)
	local ic = rotulo(carta, def.icone, 30)
	ic.Size = UDim2.fromOffset(46, 70)
	ic.Position = UDim2.fromOffset(6, 0)
	ic.TextXAlignment = Enum.TextXAlignment.Center
	local nome = rotulo(carta, def.nome, 15)
	nome.Position = UDim2.fromOffset(54, 5)
	nome.Size = UDim2.new(1, -60, 0, 18)
	local custo = rotulo(carta, "", 13, nil, Enum.Font.GothamMedium)
	custo.RichText = true
	custo.Position = UDim2.fromOffset(54, 24)
	custo.Size = UDim2.new(1, -60, 0, 16)
	local desc = rotulo(carta, def.desc, 11, rgb(190, 205, 170), Enum.Font.Gotham)
	desc.Position = UDim2.fromOffset(54, 41)
	desc.Size = UDim2.new(1, -60, 0, 26)
	desc.TextWrapped = true
	desc.TextYAlignment = Enum.TextYAlignment.Top
	cartas[tipo] = { botao = carta, stroke = st, custo = custo }
	carta.MouseButton1Click:Connect(function() setModo(tipo) end)
end

-- ===== fantasma e mira =====
local camera = workspace.CurrentCamera
local fantasma: Model? = nil
local fantasmaValido: boolean? = nil
local ultimoRes = nil
local ultimoAlvo: Vector3? = nil
local realce = Instance.new("Highlight")
realce.FillColor = rgb(255, 60, 60)
realce.FillTransparency = 0.55
realce.OutlineColor = rgb(255, 120, 100)
realce.Parent = gui
local alvoDemolir: Model? = nil

local terraParams = RaycastParams.new()
terraParams.FilterDescendantsInstances = { workspace.Terrain }
terraParams.FilterType = Enum.RaycastFilterType.Include
terraParams.IgnoreWater = true
local function chao(x: number, z: number): number?
	local h = workspace:Raycast(Vector3.new(x, 1200, z), Vector3.new(0, -1400, 0), terraParams)
	return h and h.Position.Y or nil
end

-- QG-026: a mira tambem pega pecas da base (paredes, andares) para construir no nivel de cima
local miraParams = RaycastParams.new()
miraParams.FilterType = Enum.RaycastFilterType.Include
miraParams.IgnoreWater = true

local function limpaFantasma()
	if fantasma then fantasma:Destroy() end
	fantasma, fantasmaValido, ultimoRes = nil, nil, nil
end

setModo = function(tipo: string?)
	-- tipo = nome de peca | "demolir" | nil (cancela)
	limpaFantasma()
	realce.Adornee = nil
	alvoDemolir = nil
	selecionado = nil
	demolindo = false
	if tipo == "demolir" then
		demolindo = true
	elseif tipo and Dados.pecas[tipo] then
		selecionado = tipo
		fantasma = BasePecas.construir(tipo)
		if fantasma then
			fantasma.Parent = camera
			BasePecas.fantasma(fantasma, false)
			fantasma:PivotTo(CFrame.new(0, -1000, 0))
			fantasmaValido = false
		end
	end
	for t, c in cartas do
		local ativo = t == selecionado
		c.stroke.Color = ativo and rgb(124, 255, 154) or rgb(100, 120, 80)
		c.stroke.Thickness = ativo and 3 or 1.5
	end
	demolirBtn.BackgroundColor3 = demolindo and rgb(190, 60, 52) or rgb(110, 40, 36)
	dica.Visible = selecionado ~= nil or demolindo
	-- QG-019: R gira a peca na construcao; o escudo (Cap3Cliente) ignora R enquanto isto for true
	player:SetAttribute("Construindo", selecionado ~= nil or nil)
end

local function abreMenu(abrir: boolean)
	painel.Visible = abrir
	if abrir then atualizaCustos() else setModo(nil) end
end

botao.MouseButton1Click:Connect(function() abreMenu(not painel.Visible) end)
fecharBtn.MouseButton1Click:Connect(function() abreMenu(false) end)
demolirBtn.MouseButton1Click:Connect(function() setModo(demolindo and nil or "demolir") end)
player.AttributeChanged:Connect(function(nome)
	if string.sub(nome, 1, 4) == "Inv_" and painel.Visible then atualizaCustos() end
end)

local function raioMouse()
	local loc = UserInputService:GetMouseLocation()
	return camera:ViewportPointToRay(loc.X, loc.Y)
end

local function filtro(): { Instance }
	local f: { Instance } = {}
	local pasta = workspace:FindFirstChild("Base")
	if pasta then table.insert(f, pasta) end
	local cr = workspace:FindFirstChild("Criaturas")
	if cr then table.insert(f, cr) end
	for _, p in Players:GetPlayers() do
		if p.Character then table.insert(f, p.Character) end
	end
	return f
end

local acumulado = 0
RunService.RenderStepped:Connect(function(dt)
	if not painel.Visible then return end
	acumulado += dt
	if acumulado < 0.06 then return end
	acumulado = 0
	camera = workspace.CurrentCamera
	local raio = raioMouse()
	local char = player.Character
	local raiz = char and char:FindFirstChild("HumanoidRootPart")

	if demolindo then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char, camera }
		local h = workspace:Raycast(raio.Origin, raio.Direction * 300, params)
		local m: Instance? = h and h.Instance
		alvoDemolir = nil
		while m and m ~= workspace do
			if m:IsA("Model") and m.Parent == workspace:FindFirstChild("Base") then
				if m:GetAttribute("Dono") == player.UserId then alvoDemolir = m end
				break
			end
			m = m.Parent
		end
		realce.Adornee = alvoDemolir
		dica.Text = alvoDemolir and ("Clique para desmontar: " .. (Dados.pecas[alvoDemolir:GetAttribute("Tipo")] and Dados.pecas[alvoDemolir:GetAttribute("Tipo")].nome or "peca")) or "Aponte para uma peca sua   ·   X cancela"
		dica.TextColor3 = alvoDemolir and VERMELHO or rgb(245, 238, 210)
		return
	end

	if not selecionado or not fantasma then return end
	miraParams.FilterDescendantsInstances = { workspace.Terrain, workspace:FindFirstChild("Base") }
	local hit = workspace:Raycast(raio.Origin, raio.Direction * 600, miraParams)
	if not hit then
		fantasma:PivotTo(CFrame.new(0, -1000, 0))
		ultimoRes, ultimoAlvo = nil, nil
		dica.Text = "Aponte para o chao"
		dica.TextColor3 = rgb(245, 238, 210)
		return
	end
	ultimoAlvo = hit.Position
	local res = BaseRegras.resolver(selecionado, hit.Position, giro, {
		pecas = BaseRegras.lerPecas(workspace:FindFirstChild("Base")), chao = chao,
		jogador = raiz and raiz.Position or nil, alcance = Dados.ALCANCE, filtro = filtro(),
	})
	ultimoRes = res
	local def = Dados.pecas[selecionado]
	local falta = false
	for item, n in def.custo do
		if (player:GetAttribute("Inv_" .. item) or 0) < n then falta = true end
	end
	local valido = res.ok and not falta
	fantasma:PivotTo(res.cf or CFrame.new(hit.Position))
	if fantasmaValido ~= valido then
		fantasmaValido = valido
		BasePecas.fantasma(fantasma, valido)
	end
	if not res.ok then
		dica.Text = "✖  " .. (res.motivo or "Nao da para construir aqui")
		dica.TextColor3 = VERMELHO
	elseif falta then
		dica.Text = "✖  Faltam materiais (veja o custo no menu)"
		dica.TextColor3 = VERMELHO
	else
		dica.Text = "✔  " .. def.nome .. "  ·  clique para colocar  ·  R gira"
		dica.TextColor3 = VERDE
	end
end)

UserInputService.InputBegan:Connect(function(input, processado)
	if input.UserInputType == Enum.UserInputType.MouseButton1 and not processado and painel.Visible then
		if demolindo and alvoDemolir then
			construirRemote:FireServer("demolir", alvoDemolir)
		elseif selecionado and ultimoRes and ultimoAlvo then
			if ultimoRes.ok and fantasmaValido then
				construirRemote:FireServer("colocar", selecionado, ultimoAlvo, giro)
			else
				aviso(ultimoRes.ok and "Faltam materiais" or (ultimoRes.motivo or "Nao da para construir aqui"), false)
			end
		end
		return
	end
	if processado or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	if input.KeyCode == Enum.KeyCode.K then
		abreMenu(not painel.Visible)
	elseif input.KeyCode == Enum.KeyCode.X and painel.Visible then
		setModo(nil)
	elseif input.KeyCode == Enum.KeyCode.R and selecionado then
		giro = (giro + 1) % 4
	end
end)

-- ===== painel do bau =====
local bau = Instance.new("Frame")
bau.Name = "PainelBau"
bau.AnchorPoint = Vector2.new(0.5, 0.5)
bau.Position = UDim2.fromScale(0.5, 0.5)
bau.Size = UDim2.fromOffset(430, 440)
bau.BackgroundColor3 = rgb(34, 26, 18)
bau.BackgroundTransparency = 0.04
bau.Visible = false
bau.Parent = gui
cantos(bau, 14)
borda(bau, rgb(214, 170, 90), 2)
local bauTitulo = rotulo(bau, "📦  Bau de Casca", 20)
bauTitulo.Position = UDim2.fromOffset(14, 8)
bauTitulo.Size = UDim2.new(1, -60, 0, 28)
local bauFechar = Instance.new("TextButton")
bauFechar.Position = UDim2.new(1, -42, 0, 8)
bauFechar.Size = UDim2.fromOffset(30, 28)
bauFechar.BackgroundColor3 = rgb(110, 40, 36)
bauFechar.Text = "✕"
bauFechar.Font = Enum.Font.GothamBold
bauFechar.TextSize = 16
bauFechar.TextColor3 = rgb(255, 232, 220)
bauFechar.Parent = bau
cantos(bauFechar, 8)
local cab = rotulo(bau, "Item                        No bau    Voce        Guardar        Pegar", 11, rgb(214, 190, 140), Enum.Font.Gotham)
cab.Position = UDim2.fromOffset(14, 38)
cab.Size = UDim2.new(1, -28, 0, 16)
local bauLista = Instance.new("ScrollingFrame")
bauLista.Position = UDim2.fromOffset(8, 58)
bauLista.Size = UDim2.new(1, -16, 1, -66)
bauLista.BackgroundTransparency = 1
bauLista.BorderSizePixel = 0
bauLista.ScrollBarThickness = 5
bauLista.AutomaticCanvasSize = Enum.AutomaticSize.Y
bauLista.CanvasSize = UDim2.new()
bauLista.Parent = bau
local bauLay = Instance.new("UIListLayout")
bauLay.Padding = UDim.new(0, 4)
bauLay.Parent = bauLista

local bauAtual: Model? = nil
local linhasBau = {}
local function pequenoBotao(pai: Instance, texto: string, x: number, cor: Color3, acao: () -> ())
	local b = Instance.new("TextButton")
	b.Position = UDim2.new(0, x, 0.5, -13)
	b.Size = UDim2.fromOffset(34, 26)
	b.BackgroundColor3 = cor
	b.Text = texto
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Parent = pai
	cantos(b, 7)
	b.MouseButton1Click:Connect(acao)
end

for i, item in Dados.ITENS do
	local linha = Instance.new("Frame")
	linha.LayoutOrder = i
	linha.Size = UDim2.new(1, -8, 0, 36)
	linha.BackgroundColor3 = rgb(52, 40, 28)
	linha.Parent = bauLista
	cantos(linha, 8)
	local n = rotulo(linha, Dados.NOMES[item] or item, 14)
	n.Position = UDim2.fromOffset(10, 0)
	n.Size = UDim2.fromOffset(100, 36)
	local noBau = rotulo(linha, "0", 14, rgb(255, 214, 140))
	noBau.Position = UDim2.fromOffset(112, 0)
	noBau.Size = UDim2.fromOffset(48, 36)
	local comigo = rotulo(linha, "0", 14, rgb(170, 230, 170))
	comigo.Position = UDim2.fromOffset(164, 0)
	comigo.Size = UDim2.fromOffset(48, 36)
	local function mover(qtd: number, sentido: string)
		if bauAtual then bauMoverRemote:FireServer(bauAtual, item, qtd, sentido) end
	end
	pequenoBotao(linha, "+1", 218, rgb(60, 120, 64), function() mover(1, "guardar") end)
	pequenoBotao(linha, "+10", 256, rgb(60, 120, 64), function() mover(10, "guardar") end)
	pequenoBotao(linha, "-1", 308, rgb(150, 100, 50), function() mover(1, "pegar") end)
	pequenoBotao(linha, "-10", 346, rgb(150, 100, 50), function() mover(10, "pegar") end)
	linhasBau[item] = { noBau = noBau, comigo = comigo }
end

local function atualizaBau()
	for item, l in linhasBau do
		l.noBau.Text = tostring(bauAtual and bauAtual:GetAttribute("C_" .. item) or 0)
		l.comigo.Text = tostring(player:GetAttribute("Inv_" .. item) or 0)
	end
end
local function fechaBau()
	bau.Visible = false
	bauAtual = nil
end
bauFechar.MouseButton1Click:Connect(fechaBau)
bauAbrirRemote.OnClientEvent:Connect(function(m)
	if typeof(m) ~= "Instance" or not m:IsA("Model") then return end
	bauAtual = m
	bau.Visible = true
	atualizaBau()
end)
player.AttributeChanged:Connect(function(nome)
	if bau.Visible and string.sub(nome, 1, 4) == "Inv_" then atualizaBau() end
end)
local bauAcc = 0
RunService.Heartbeat:Connect(function(dt)
	if not bau.Visible then return end
	bauAcc += dt
	if bauAcc < 0.25 then return end -- QG-015: 4 atualizacoes/s bastam para o painel do bau
	bauAcc = 0
	local char = player.Character
	local raiz = char and char:FindFirstChild("HumanoidRootPart")
	if not bauAtual or not bauAtual.Parent or not raiz or (raiz.Position - bauAtual:GetPivot().Position).Magnitude > 28 then
		fechaBau()
	else
		atualizaBau()
	end
end)
