-- QG-012 cliente do Caderno de Campo (PC): Mesa (analisar material), Receitas, Bestiario (cartas), Adaptacoes e Comida.
-- Tecla M abre/fecha, T escaneia criatura na mira, H come carne assada. Fica em shared/systems e o servidor
-- (Descobertas.server) copia para o PlayerGui. O cliente so le atributos e pede; o servidor valida tudo.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local campoRemote = remotes:WaitForChild("Campo")
local msgRemote = remotes:WaitForChild("CampoMsg")
local cartaRemote = remotes:WaitForChild("Carta")
local Desc = require(ReplicatedStorage.Shared.Data.Descobertas)
local Reparo = require(ReplicatedStorage.Shared.Data.Reparo)
local repararRemote = remotes:WaitForChild("Reparar")

local rgb = Color3.fromRGB
local TEXTO, DOURADO, VERDE, VERMELHO, CINZA = rgb(245, 238, 210), rgb(255, 214, 120), rgb(124, 255, 154), rgb(255, 122, 122), rgb(150, 150, 140)

if player:WaitForChild("PlayerGui"):FindFirstChild("CampoHud") then return end
local gui = Instance.new("ScreenGui")
gui.Name = "CampoHud"
gui.ResetOnSpawn = false
gui.DisplayOrder = 22
gui.Parent = player:WaitForChild("PlayerGui")

local function cantos(o: GuiObject, r: number) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r) c.Parent = o end
local function borda(o: GuiObject, cor: Color3, esp: number) local s = Instance.new("UIStroke") s.Color = cor s.Thickness = esp s.Parent = o return s end
local function rotulo(pai: Instance, texto: string, tam: number, cor: Color3?, fonte: Enum.Font?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = texto
	l.TextSize = tam
	l.TextColor3 = cor or TEXTO
	l.Font = fonte or Enum.Font.GothamBold
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.TextWrapped = true
	l.Parent = pai
	return l
end
local function botao(pai: Instance, texto: string, cor: Color3, acao: (() -> ())?): TextButton
	local b = Instance.new("TextButton")
	b.Text = texto
	b.BackgroundColor3 = cor
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.AutoButtonColor = true
	b.Parent = pai
	cantos(b, 8)
	if acao then b.MouseButton1Click:Connect(acao) end
	return b
end

local function nomeItem(item: string): string
	local m = Desc.MATERIAIS[item]
	return m and m.nome or Desc.NOMES_EXTRA[item] or item
end
local function iconeItem(item: string): string
	local m = Desc.MATERIAIS[item]
	return m and m.icone or (item == "carne_cozida" and "🍖") or ""
end
local function inv(item: string): number return player:GetAttribute("Inv_" .. item) or 0 end
local function pede(...) campoRemote:FireServer(...) end

-- ===== botao fixo + aviso =====
local abrir = botao(gui, "🧪  Caderno de Campo  [M]", rgb(36, 58, 34), nil)
abrir.AnchorPoint = Vector2.new(0, 0.5)
abrir.Position = UDim2.new(0, 12, 0.5, 158) -- QG-022: ver BaseCliente (pilha esquerda sem sobrepor Cap3/Esquadrao em 720p)
abrir.Size = UDim2.fromOffset(190, 42)
abrir.BackgroundTransparency = 0.12
abrir.TextSize = 15
borda(abrir, rgb(150, 190, 90), 2)

local aviso = rotulo(gui, "", 17, TEXTO)
aviso.AnchorPoint = Vector2.new(0.5, 0)
aviso.Position = UDim2.new(0.5, 0, 0, 96)
aviso.Size = UDim2.fromOffset(620, 40)
aviso.BackgroundColor3 = rgb(16, 28, 18)
aviso.BackgroundTransparency = 0.15
aviso.TextXAlignment = Enum.TextXAlignment.Center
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

-- ===== painel =====
local painel = Instance.new("Frame")
painel.AnchorPoint = Vector2.new(0.5, 0.5)
painel.Position = UDim2.fromScale(0.5, 0.5)
painel.Size = UDim2.fromOffset(660, 500)
painel.BackgroundColor3 = rgb(22, 34, 24)
painel.BackgroundTransparency = 0.04
painel.Visible = false
painel.Parent = gui
cantos(painel, 16)
borda(painel, rgb(150, 190, 90), 2)

local titulo = rotulo(painel, "🧪  Caderno de Campo", 24, DOURADO)
titulo.Position = UDim2.fromOffset(16, 8)
titulo.Size = UDim2.fromOffset(330, 34)
local moeda = rotulo(painel, "", 20, rgb(150, 230, 255))
moeda.AnchorPoint = Vector2.new(1, 0)
moeda.Position = UDim2.new(1, -56, 0, 8)
moeda.Size = UDim2.fromOffset(250, 34)
moeda.TextXAlignment = Enum.TextXAlignment.Right
local fechar = botao(painel, "X", rgb(110, 40, 36), nil)
fechar.AnchorPoint = Vector2.new(1, 0)
fechar.Position = UDim2.new(1, -12, 0, 10)
fechar.Size = UDim2.fromOffset(34, 30)

local aba = "estudar"
local ABAS = {
	{ id = "estudar", texto = "🔬 Mesa" },
	{ id = "receitas", texto = "🛠 Receitas" },
	{ id = "bestiario", texto = "📖 Bestiario" },
	{ id = "adaptacoes", texto = "🧬 Adaptacoes" },
	{ id = "comida", texto = "🍖 Comida" },
}
local botoesAba = {}
local lista = Instance.new("ScrollingFrame")
local cabeca = rotulo(painel, "", 14, rgb(205, 218, 185), Enum.Font.Gotham)
local refresca

for i, a in ABAS do
	local b = botao(painel, a.texto, rgb(40, 60, 40), function()
		aba = a.id
		refresca()
	end)
	b.Position = UDim2.fromOffset(14 + (i - 1) * 126, 48)
	b.Size = UDim2.fromOffset(120, 30)
	botoesAba[a.id] = b
end

cabeca.Position = UDim2.fromOffset(16, 84)
cabeca.Size = UDim2.new(1, -32, 0, 44)
cabeca.TextYAlignment = Enum.TextYAlignment.Top

lista.Position = UDim2.fromOffset(10, 132)
lista.Size = UDim2.new(1, -20, 1, -170)
lista.BackgroundTransparency = 1
lista.BorderSizePixel = 0
lista.ScrollBarThickness = 6
lista.CanvasSize = UDim2.new()
lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
lista.Parent = painel
local lay = Instance.new("UIListLayout")
lay.Padding = UDim.new(0, 6)
lay.SortOrder = Enum.SortOrder.LayoutOrder
lay.Parent = lista

local rodape = rotulo(painel, "M abre/fecha   ·   T escaneia a criatura na mira   ·   H come carne assada", 12, rgb(180, 195, 165), Enum.Font.Gotham)
rodape.Position = UDim2.new(0, 16, 1, -30)
rodape.Size = UDim2.new(1, -32, 0, 22)

-- linha generica: icone, titulo, descricao, botao opcional (retorna linha e botao)
local function linha(ordem: number, icone: string, titulo_: string, desc: string, altura: number?, destaque: boolean?)
	local f = Instance.new("Frame")
	f.LayoutOrder = ordem
	f.Size = UDim2.new(1, -10, 0, altura or 62)
	f.BackgroundColor3 = destaque and rgb(48, 78, 44) or rgb(36, 50, 36)
	f.Parent = lista
	cantos(f, 10)
	if destaque then borda(f, rgb(150, 230, 120), 2) end
	local ic = rotulo(f, icone, 30, TEXTO)
	ic.Position = UDim2.fromOffset(8, 0)
	ic.Size = UDim2.new(0, 48, 1, 0)
	ic.TextXAlignment = Enum.TextXAlignment.Center
	local t = rotulo(f, titulo_, 17, TEXTO)
	t.Position = UDim2.fromOffset(62, 4)
	t.Size = UDim2.new(1, -230, 0, 22)
	local d = rotulo(f, desc, 13, rgb(205, 218, 185), Enum.Font.Gotham)
	d.Position = UDim2.fromOffset(62, 26)
	d.Size = UDim2.new(1, -230, 1, -28)
	d.TextYAlignment = Enum.TextYAlignment.Top
	return f
end
local function btnLinha(f: Frame, texto: string, cor: Color3, ativo: boolean, acao: () -> ()): TextButton
	local b = botao(f, texto, ativo and cor or rgb(70, 70, 66), ativo and acao or nil)
	b.AnchorPoint = Vector2.new(1, 0.5)
	b.Position = UDim2.new(1, -10, 0.5, 0)
	b.Size = UDim2.fromOffset(150, 34)
	if not ativo then
		b.AutoButtonColor = false
		b.TextColor3 = rgb(190, 190, 180)
	end
	return b
end

local function limpa()
	for _, c in lista:GetChildren() do
		if c:IsA("Frame") then c:Destroy() end
	end
end

local function tiposTexto(tipos: { string }): string
	if #tipos == 0 then return "nenhuma" end
	local o = {}
	for _, t in tipos do table.insert(o, Desc.TIPOS[t] or t) end
	return table.concat(o, ", ")
end

local function custoTexto(custo: { [string]: number }, k: number?): (string, boolean)
	local partes, ok = {}, true
	for item, n in custo do
		local tenho = inv(item)
		if tenho < n then ok = false end
		table.insert(partes, iconeItem(item) .. " " .. nomeItem(item) .. " " .. tenho .. "/" .. n)
	end
	table.sort(partes)
	if k and k > 0 then
		local kk = player:GetAttribute("Conhecimento") or 0
		if kk < k then ok = false end
		table.insert(partes, "🧠 Conhecimento " .. kk .. "/" .. k)
	end
	return table.concat(partes, "   "), ok
end

-- ===== abas =====
local function abaEstudar()
	local tem = player:GetAttribute("Has_mesa_campo")
	if tem then
		cabeca.Text = "Analise um material novo da mochila: gasta 1 amostra, rende Conhecimento e as vezes libera uma receita. Cada material so conta uma vez."
	else
		cabeca.Text = "⚠ Voce ainda nao tem a Mesa de Campo. Crie no CRAFT (C): 6 gravetos, 4 folhas, 2 seivas. Depois volte aqui."
	end
	for i, item in Desc.ORDEM_MATERIAIS do
		local m = Desc.MATERIAIS[item]
		local estudado = player:GetAttribute("Estudado_" .. item)
		local tenho = inv(item)
		local novo = not estudado and tenho >= 1 and tem
		local desc = "+" .. m.k .. " Conhecimento"
		if m.libera then desc ..= "   ·   Libera: " .. Desc.RECEITAS[m.libera].nome end
		if estudado then desc = "Estudado ✓" end
		local f = linha((estudado and 200 or (novo and 0 or 100)) + i, m.icone, m.nome .. "   x" .. tenho, desc, 56, novo)
		if estudado then
			btnLinha(f, "✓ Estudado", VERDE, false, function() end)
		elseif tenho < 1 then
			btnLinha(f, "Colete 1 amostra", VERDE, false, function() end)
		else
			btnLinha(f, "🔬 Analisar", rgb(40, 130, 70), tem == true, function() pede("estudar", item) end)
		end
	end
end

local function abaReceitas()
	cabeca.Text = "Receitas liberadas na Mesa. Criar gasta materiais e Conhecimento. As armas tem tipo (corte, perfuracao, impacto): cada bicho tem fraquezas."
	for i, id in Desc.ORDEM_RECEITAS do
		local r = Desc.RECEITAS[id]
		local liberada = player:GetAttribute("Livre_" .. id)
		local feita = player:GetAttribute("Has_" .. id)
		local arma
		for _, a in Desc.ARMAS do if a.id == id then arma = a end end
		local tipoTxt = arma and (" [" .. (Desc.TIPOS[arma.tipo] or arma.tipo) .. "]") or ""
		if not liberada then
			local mat = "um material"
			for item, m in Desc.MATERIAIS do if m.libera == id then mat = m.nome end end
			local f = linha(i, "🔒", r.nome .. tipoTxt, "Analise " .. mat .. " na aba Mesa para liberar.", 62)
			btnLinha(f, "Bloqueada", VERDE, false, function() end)
		else
			local texto, ok = custoTexto(r.custo, r.k)
			local gasta = feita and Reparo.gasto(player, id) > 0
			local podeReparar = false
			if gasta then
				local reparo
				reparo, podeReparar = custoTexto(Reparo.custo(player, id))
				texto = "Durabilidade " .. Reparo.durabilidade(player, id) .. "%  ·  Reparo: " .. reparo
			end
			local f = linha(i, r.icone, r.nome .. tipoTxt, r.desc .. "\n" .. texto, 74, ok and not feita)
			if gasta then
				btnLinha(f, "🔧 Reparar", rgb(150, 100, 50), podeReparar, function() repararRemote:FireServer(id) end)
			elseif feita then
				btnLinha(f, "✓ Feito", VERDE, false, function() end)
			else
				btnLinha(f, "🛠 Criar", rgb(40, 130, 70), ok and player:GetAttribute("Has_mesa_campo") == true, function() pede("criar", id) end)
			end
		end
	end
end

local function abaBestiario()
	local n = 0
	for _, key in Desc.ORDEM_CRIATURAS do if player:GetAttribute("Carta_" .. key) then n += 1 end end
	cabeca.Text = "Cartas de criatura: " .. n .. "/" .. #Desc.ORDEM_CRIATURAS .. ". Aponte a camera para um bicho (ate 70 studs) e aperte T. A 1a carta de cada especie rende +" .. Desc.K_ESCANEAR .. " Conhecimento."
	for i, key in Desc.ORDEM_CRIATURAS do
		local c = Desc.CRIATURAS[key]
		if player:GetAttribute("Carta_" .. key) then
			linha(i, "🐜", c.nome .. "   (vida " .. c.hp .. ")", c.comportamento .. "\nFraco a: " .. tiposTexto(c.fraco) .. "   ·   Resiste a: " .. tiposTexto(c.resiste) .. "\nSolta: " .. table.concat(c.drops, ", "), 92)
		else
			linha(i, "❓", "??? (carta nao descoberta)", "Escaneie esta criatura com T para revelar fraquezas e drops.", 56)
		end
	end
end

local function abaAdaptacoes()
	local slots = player:GetAttribute("SlotsAdapt") or Desc.SLOTS_BASE
	local usados = 0
	for id in Desc.ADAPTACOES do if player:GetAttribute("Adapt_" .. id) then usados += 1 end end
	cabeca.Text = "Adaptacoes se ganham jogando (bloquear, correr, cacar, acertar fraquezas) e se equipam em slots. Slots: " .. usados .. "/" .. slots .. "."
	if slots < Desc.SLOTS_BASE + 1 then
		local f = linha(0, "➕", "3o slot de adaptacao", "Custa " .. Desc.SLOT_EXTRA_K .. " Conhecimento. Equipe mais uma adaptacao ao mesmo tempo.", 56)
		btnLinha(f, "Comprar (" .. Desc.SLOT_EXTRA_K .. " 🧠)", rgb(40, 110, 160), (player:GetAttribute("Conhecimento") or 0) >= Desc.SLOT_EXTRA_K, function() pede("slot") end)
	end
	for i, id in Desc.ORDEM_ADAPTACOES do
		local a = Desc.ADAPTACOES[id]
		local ganha = player:GetAttribute("Ganha_" .. id)
		local equip = player:GetAttribute("Adapt_" .. id)
		local prog = math.min(player:GetAttribute(a.prog) or 0, a.meta)
		if ganha then
			local f = linha(i, a.icone, a.nome, a.efeito, 56, equip)
			if equip then
				btnLinha(f, "Tirar", rgb(150, 100, 50), true, function() pede("adaptar", id, false) end)
			else
				btnLinha(f, "Equipar", rgb(40, 130, 70), usados < slots, function() pede("adaptar", id, true) end)
			end
		else
			local f = linha(i, "🔒", a.nome, a.como .. "  —  " .. math.floor(prog) .. "/" .. a.meta .. "\n" .. a.efeito, 62)
			local barra = Instance.new("Frame")
			barra.AnchorPoint = Vector2.new(1, 0.5)
			barra.Position = UDim2.new(1, -10, 0.5, 0)
			barra.Size = UDim2.fromOffset(150, 12)
			barra.BackgroundColor3 = rgb(20, 30, 20)
			barra.Parent = f
			cantos(barra, 6)
			local cheia = Instance.new("Frame")
			cheia.Size = UDim2.fromScale(prog / a.meta, 1)
			cheia.BackgroundColor3 = rgb(120, 220, 130)
			cheia.Parent = barra
			cantos(cheia, 6)
		end
	end
end

local function abaComida()
	cabeca.Text = "Cace bichos inofensivos (grilos, tatuzinhos). Carne crua faz mal; asse na fogueira da base (tecla V perto dela) para ganhar Carne Assada."
	local ordem = { "cozida", "crua" }
	for i, tipo in ordem do
		local c = Desc.COMIDA[tipo]
		local tenho = inv(c.item)
		local f = linha(i, tipo == "cozida" and "🍖" or "🥩", (Desc.NOMES_EXTRA[c.item] or c.item) .. "   x" .. tenho,
			tipo == "cozida" and "+50 fome e +12 vida. Atalho: H." or "+12 fome, mas -8 vida. Melhor assar antes.", 62, tipo == "cozida" and tenho > 0)
		btnLinha(f, "Comer", tipo == "cozida" and rgb(40, 130, 70) or rgb(150, 100, 50), tenho > 0, function() pede("comer", tipo) end)
	end
end

local ABAS_FN = { estudar = abaEstudar, receitas = abaReceitas, bestiario = abaBestiario, adaptacoes = abaAdaptacoes, comida = abaComida }

local pendente = false
local function desenha()
	pendente = false
	if not painel.Visible then return end
	moeda.Text = "🧠 Conhecimento: " .. (player:GetAttribute("Conhecimento") or 0)
	for id, b in botoesAba do
		b.BackgroundColor3 = id == aba and rgb(70, 120, 60) or rgb(40, 60, 40)
	end
	limpa()
	ABAS_FN[aba]()
end
refresca = function()
	if pendente then return end
	pendente = true
	task.defer(desenha)
end

local function alterna(v: boolean?)
	painel.Visible = if v == nil then not painel.Visible else v
	refresca()
end
abrir.MouseButton1Click:Connect(function() alterna() end)
fechar.MouseButton1Click:Connect(function() alterna(false) end)
player.AttributeChanged:Connect(function(nome)
	if painel.Visible and (string.sub(nome, 1, 4) == "Inv_" or nome == "Conhecimento" or nome == "SlotsAdapt" or string.sub(nome, 1, 4) == "Has_"
		or string.sub(nome, 1, 6) == "Livre_" or string.sub(nome, 1, 9) == "Estudado_" or string.sub(nome, 1, 6) == "Carta_"
		or string.sub(nome, 1, 6) == "Ganha_" or string.sub(nome, 1, 6) == "Adapt_" or string.sub(nome, 1, 5) == "Prog_" or string.sub(nome, 1, 6) == "Gasto_") then
		refresca()
	end
end)

-- ===== carta de criatura (aparece ao escanear) =====
local carta = Instance.new("Frame")
carta.AnchorPoint = Vector2.new(1, 0.5)
carta.Position = UDim2.new(1, -16, 0.5, -40)
carta.Size = UDim2.fromOffset(300, 250)
carta.BackgroundColor3 = rgb(30, 26, 18)
carta.BackgroundTransparency = 0.04
carta.Visible = false
carta.Parent = gui
cantos(carta, 14)
borda(carta, DOURADO, 3)
local cNome = rotulo(carta, "", 20, DOURADO)
cNome.Position = UDim2.fromOffset(14, 8)
cNome.Size = UDim2.new(1, -28, 0, 28)
local cCorpo = rotulo(carta, "", 14, TEXTO, Enum.Font.Gotham)
cCorpo.Position = UDim2.fromOffset(14, 40)
cCorpo.Size = UDim2.new(1, -28, 1, -50)
cCorpo.TextYAlignment = Enum.TextYAlignment.Top
cCorpo.RichText = true
local cartaId = 0
cartaRemote.OnClientEvent:Connect(function(key, nova, ganhoK)
	local c = typeof(key) == "string" and Desc.CRIATURAS[key]
	if not c then return end
	cNome.Text = (nova and "✨ NOVA CARTA: " or "🔎 ") .. c.nome
	local linhas = {
		"❤ Vida " .. c.hp,
		c.comportamento,
		"",
		"<font color=\"#7CFF9A\">Fraco a:</font> " .. tiposTexto(c.fraco),
		"<font color=\"#FF7A7A\">Resiste a:</font> " .. tiposTexto(c.resiste),
		"",
		"<font color=\"#FFD678\">Solta:</font> " .. table.concat(c.drops, ", "),
	}
	if nova and ganhoK and ganhoK > 0 then table.insert(linhas, "<font color=\"#96E6FF\">+" .. ganhoK .. " Conhecimento</font>") end
	cCorpo.Text = table.concat(linhas, "\n")
	carta.Visible = true
	cartaId += 1
	local meu = cartaId
	task.delay(12, function() if meu == cartaId then carta.Visible = false end end)
end)

-- ===== teclas =====
local camera = workspace.CurrentCamera
UserInputService.InputBegan:Connect(function(input, processado)
	if processado then return end
	if input.KeyCode == Enum.KeyCode.M then
		alterna()
	elseif input.KeyCode == Enum.KeyCode.T then
		camera = workspace.CurrentCamera
		if camera then campoRemote:FireServer("escanear", camera.CFrame.LookVector) end
	elseif input.KeyCode == Enum.KeyCode.H then
		campoRemote:FireServer("comer", "cozida")
	end
end)
