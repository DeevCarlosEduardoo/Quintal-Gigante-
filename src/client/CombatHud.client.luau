-- Botoes de combate + rastreador de missao + numeros de dano.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local gui = Instance.new("ScreenGui")
gui.Name = "CombatHud"; gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local quest = Instance.new("Frame")
quest.AnchorPoint = Vector2.new(0, 0)
quest.Position = UDim2.fromOffset(14, 150)
quest.Size = UDim2.fromOffset(320, 0)
quest.AutomaticSize = Enum.AutomaticSize.Y -- QG-024: cartao cresce com texto + falta + onde
quest.BackgroundColor3 = Color3.fromRGB(245, 238, 210)
quest.Parent = gui
local qc = Instance.new("UICorner"); qc.CornerRadius = UDim.new(0, 14); qc.Parent = quest
local qLista = Instance.new("UIListLayout"); qLista.SortOrder = Enum.SortOrder.LayoutOrder; qLista.Padding = UDim.new(0, 3); qLista.Parent = quest
local qPad = Instance.new("UIPadding")
qPad.PaddingLeft, qPad.PaddingRight, qPad.PaddingTop, qPad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 4), UDim.new(0, 8)
qPad.Parent = quest
local function linha(ordem, tam, cor)
	local l = Instance.new("TextLabel")
	l.LayoutOrder = ordem
	l.Size = UDim2.new(1, 0, 0, 0); l.AutomaticSize = Enum.AutomaticSize.Y
	l.BackgroundTransparency = 1; l.TextWrapped = true
	l.Font = Enum.Font.GothamBold; l.TextSize = tam; l.TextColor3 = cor
	l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = quest
	return l
end
local qTitle = linha(1, 16, Color3.fromRGB(0, 140, 60))
local qText = linha(2, 15, Color3.fromRGB(60, 45, 25))
local qFalta = linha(3, 14, Color3.fromRGB(170, 70, 20))
local qOnde = linha(4, 14, Color3.fromRGB(35, 95, 140))
local function refreshQuest()
	local step = player:GetAttribute("QuestStep") or 1
	local total = player:GetAttribute("QuestTotal") -- QG-020: servidor define (45)
	qTitle.Text = total and ("📜 MISSAO " .. step .. "/" .. total) or ("📜 MISSAO " .. step)
	qText.Text = player:GetAttribute("QuestText") or "Explore o quintal"
	local falta, onde = player:GetAttribute("QuestFalta") or "", player:GetAttribute("QuestOnde") or ""
	qFalta.Text, qFalta.Visible = "Falta: " .. falta, falta ~= ""
	qOnde.Text, qOnde.Visible = "➜ " .. onde, onde ~= ""
end
for _, attr in { "QuestText", "QuestTotal", "QuestStep", "QuestFalta", "QuestOnde" } do
	player:GetAttributeChangedSignal(attr):Connect(refreshQuest)
end
refreshQuest()

local Audio = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Data"):WaitForChild("Audio"))
-- QG-024: aviso unico de missao, disparado pelo servidor (restaurar o save nao dispara)
local missao = Instance.new("TextLabel")
missao.AnchorPoint = Vector2.new(0.5, 0)
missao.Position = UDim2.new(0.5, 0, 0, 136)
missao.Size = UDim2.fromOffset(520, 48)
missao.BackgroundTransparency = 1
missao.Font = Enum.Font.GothamBlack
missao.TextSize = 32
missao.TextColor3 = Color3.fromRGB(0, 255, 102)
missao.TextStrokeTransparency = 0.3
missao.Visible = false
missao.Parent = gui
local missaoId = 0
task.spawn(function()
	remotes:WaitForChild("Feedback").OnClientEvent:Connect(function(tipo, valor)
		if tipo ~= "missao" then return end
		missaoId += 1
		local meu = missaoId
		missao.Text, missao.Visible = "✅ MISSAO COMPLETA  +" .. valor .. " XP", true
		Audio.tocar("MissaoCumprida", gui)
		task.delay(2.4, function() if meu == missaoId then missao.Visible = false end end)
	end)
end)

local staminaBg = Instance.new("Frame")
staminaBg.Name = "StaminaBar"
staminaBg.AnchorPoint = Vector2.new(0.5, 1)
staminaBg.Position = UDim2.new(0.5, 0, 1, -92)
staminaBg.Size = UDim2.fromOffset(320, 16)
staminaBg.BackgroundColor3 = Color3.fromRGB(35, 45, 30)
staminaBg.BorderSizePixel = 0
staminaBg.Parent = gui
local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(1, 0); sc.Parent = staminaBg
local staminaFill = Instance.new("Frame")
staminaFill.Size = UDim2.fromScale(1, 1)
staminaFill.BackgroundColor3 = Color3.fromRGB(90, 220, 90)
staminaFill.BorderSizePixel = 0
staminaFill.Parent = staminaBg
local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = staminaFill
player:GetAttributeChangedSignal("Stamina"):Connect(function()
	staminaFill.Size = UDim2.fromScale((player:GetAttribute("Stamina") or 100) / 100, 1)
end)
local function botao(label, x, y, size, cor, remoteName)
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(1, 1)
	b.Position = UDim2.new(1, x, 1, y)
	b.Size = UDim2.fromOffset(size, size)
	b.BackgroundColor3 = cor
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 17
	b.Text = label
	b.Parent = gui
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = b
	b.MouseButton1Click:Connect(function() remotes:WaitForChild(remoteName):FireServer() end)
	return b
end
botao("⚔️\nATACAR", -150, -190, 104, Color3.fromRGB(220, 60, 55), "Attack")
botao("💨\nESQUIVA", -268, -170, 84, Color3.fromRGB(70, 150, 220), "Dodge")
botao("🛡️\nPARRY", -150, -306, 84, Color3.fromRGB(240, 170, 40), "Parry")
UserInputService.InputBegan:Connect(function(input, processed)
	-- QG-021: ProximityPrompt (tecla E) marca o input como processed; o parry nao pode ser engolido. Ignora so se digitando.
	if input.KeyCode == Enum.KeyCode.E and not UserInputService:GetFocusedTextBox() then
		remotes:WaitForChild("Parry"):FireServer() -- servidor valida combate/estamina; o prompt (pegar/reviver) segue funcionando em paralelo
		return
	end
	if processed then return end
	if input.KeyCode == Enum.KeyCode.F then remotes:WaitForChild("Attack"):FireServer() end
	if input.KeyCode == Enum.KeyCode.Q then remotes:WaitForChild("Dodge"):FireServer() end
end)

remotes:WaitForChild("DamageNumber").OnClientEvent:Connect(function(dmg, tag, pos)
	if string.find(tag, "PARRY") then Audio.tocar("Parry", gui) end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(180, 54); bb.AlwaysOnTop = true
	local anchor = Instance.new("Part")
	anchor.Anchored = true; anchor.CanCollide = false; anchor.Transparency = 1
	anchor.Size = Vector3.new(1, 1, 1); anchor.Position = pos + Vector3.new(0, 5, 0)
	anchor.Parent = workspace
	bb.Parent = anchor
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1
	l.Text = (tag ~= "" and tag .. "\n" or "") .. (dmg > 0 and tostring(dmg) or "")
	l.Font = Enum.Font.GothamBold
	l.TextSize = tag == "CRITICO" and 34 or 26
	l.TextColor3 = tag == "CRITICO" and Color3.fromRGB(255, 210, 40) or (tag == "MORDIDA" and Color3.fromRGB(255, 90, 80) or Color3.new(1, 1, 1))
	l.TextStrokeTransparency = 0.25
	l.Parent = bb
	task.spawn(function()
		for i = 1, 18 do
			anchor.Position += Vector3.new(0, 0.28, 0)
			task.wait(0.05)
		end
		anchor:Destroy()
	end)
end)

-- Hotbar PC: itens craftados aparecem com modelo 3D, teclas 1/2 equipam na mao.
local hotbar = Instance.new("Frame")
hotbar.Name = "HotbarItens"
hotbar.AnchorPoint = Vector2.new(0.5, 1)
hotbar.Position = UDim2.new(0.5, 0, 1, -14)
hotbar.Size = UDim2.fromOffset(720, 68)
hotbar.BackgroundTransparency = 1
hotbar.Parent = gui
local ITENS_HOT = {
	{ attr = "Has_machado_pedra", nome = "Machado", tool = "Machado de Pedra", cor = Color3.fromRGB(135, 135, 142) },
	{ attr = "Has_lanca_fibra", nome = "Lanca", tool = "Lanca de Fibra", cor = Color3.fromRGB(160, 160, 168) },
	{ attr = "Has_armadura_folha", nome = "Armadura", tool = nil, cor = Color3.fromRGB(80, 175, 65) },
	{ attr = "Has_fogueira", nome = "Fogueira", tool = nil, cor = Color3.fromRGB(255, 140, 40) },
	{ attr = "Has_mesa_campo", nome = "Mesa", tool = nil, cor = Color3.fromRGB(150, 105, 65) },
	{ attr = "Has_cantil_orvalho", nome = "Cantil", tool = nil, cor = Color3.fromRGB(90, 180, 255) },
	-- QG-021: equipaveis do Ato 1 (teclas 7/8/9 equipam; mascara/traje so aparecem, ficam equipados por atributo)
	{ attr = "Has_arco_fibra", nome = "Arco", tool = "Arco de Fibra", cor = Color3.fromRGB(150, 100, 55) },
	{ attr = "Has_escudo_casca", nome = "Escudo", tool = "Escudo de Casca", cor = Color3.fromRGB(190, 150, 90) },
	{ attr = "Has_foice_louva", nome = "Foice", tool = "Foice do Louva", cor = Color3.fromRGB(120, 200, 110) },
	{ attr = "Has_mascara_mergulho", attr2 = "Has_traje_mergulho", nome = "Mascara", nome2 = "Traje", tool = nil, cor = Color3.fromRGB(70, 190, 200) },
}
local function equipaTool(nomeTool)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local tool = player.Backpack:FindFirstChild(nomeTool)
	if hum and tool then hum:EquipTool(tool) end
end
local slots = {}
for i, def in ipairs(ITENS_HOT) do
	local slot = Instance.new("TextButton")
	slot.Size = UDim2.fromOffset(64, 64)
	slot.Position = UDim2.fromOffset((i - 1) * 72, 2)
	slot.BackgroundColor3 = Color3.fromRGB(24, 36, 24)
	slot.BackgroundTransparency = 0.25
	slot.Text = ""
	slot.Parent = hotbar
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = slot
	local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(120, 110, 80); st.Thickness = 2; st.Parent = slot
	local num = Instance.new("TextLabel")
	num.Size = UDim2.fromOffset(20, 18); num.Position = UDim2.fromOffset(4, 2)
	num.BackgroundTransparency = 1; num.Text = tostring(i % 10)
	num.Font = Enum.Font.GothamBold; num.TextSize = 13; num.TextColor3 = Color3.fromRGB(245, 238, 210)
	num.Parent = slot
	local view = Instance.new("ViewportFrame")
	view.Size = UDim2.fromOffset(56, 42); view.Position = UDim2.fromOffset(4, 4)
	view.BackgroundTransparency = 1; view.Parent = slot
	local world = Instance.new("WorldModel"); world.Parent = view
	local cabo = Instance.new("Part")
	cabo.Size = Vector3.new(0.35, 3.4, 0.35); cabo.Color = Color3.fromRGB(120, 82, 50)
	cabo.Material = Enum.Material.Wood; cabo.Shape = Enum.PartType.Cylinder
	cabo.CFrame = CFrame.Angles(0, 0, math.rad(35)); cabo.Parent = world
	local cabeca = Instance.new("Part")
	cabeca.Size = Vector3.new(1.4, 1.4, 0.6); cabeca.Color = def.cor
	cabeca.Material = Enum.Material.SmoothPlastic; cabeca.Shape = Enum.PartType.Ball
	cabeca.CFrame = CFrame.new(1, 1.4, 0); cabeca.Parent = world
	local cam = Instance.new("Camera")
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 0.4, 7), Vector3.new(0, 0.2, 0))
	cam.Parent = view
	view.CurrentCamera = cam
	local rotulo = Instance.new("TextLabel")
	rotulo.Size = UDim2.new(1, 0, 0, 16); rotulo.Position = UDim2.new(0, 0, 1, -17)
	rotulo.BackgroundTransparency = 1; rotulo.Text = ""
	rotulo.Font = Enum.Font.GothamBold; rotulo.TextSize = 11; rotulo.TextColor3 = Color3.new(1, 1, 1)
	rotulo.Parent = slot
	slots[i] = { def = def, slot = slot, view = view, rotulo = rotulo, stroke = st }
	slot.MouseButton1Click:Connect(function()
		if def.tool then equipaTool(def.tool) end
	end)
end
local function refreshHotbar()
	for _, s in ipairs(slots) do
		local d = s.def
		local upgrade = d.attr2 and player:GetAttribute(d.attr2)
		local tem = upgrade or player:GetAttribute(d.attr)
		s.view.Visible = tem and true or false
		s.rotulo.Text = tem and ((upgrade and d.nome2) or d.nome) or ""
		s.stroke.Color = tem and Color3.fromRGB(0, 224, 101) or Color3.fromRGB(120, 110, 80)
	end
end
for _, def in ipairs(ITENS_HOT) do
	player:GetAttributeChangedSignal(def.attr):Connect(refreshHotbar)
	if def.attr2 then player:GetAttributeChangedSignal(def.attr2):Connect(refreshHotbar) end
end
refreshHotbar()
local TECLA_SLOT = {
	[Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Seven] = 7,
	[Enum.KeyCode.Eight] = 8, [Enum.KeyCode.Nine] = 9,
}
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	local n = TECLA_SLOT[input.KeyCode]
	if n and slots[n] and slots[n].def.tool then equipaTool(slots[n].def.tool) end
end)

-- Toast de coleta: som agradavel, quantidade pega, total e quanto falta pra missao.
local META_MISSAO = {
	[1] = { item = "pedra", meta = 2 }, [2] = { item = "graveto", meta = 2 },
	[4] = { item = "fibra", meta = 3 }, [6] = { item = "folha", meta = 6 },
}
-- QG-024: um toast so (coletas em sequencia nao empilham; mesmo item soma a quantidade)
local toast = Instance.new("TextLabel")
toast.Name = "PickupToast"
toast.AnchorPoint = Vector2.new(0.5, 1)
toast.Position = UDim2.new(0.5, 0, 1, -196) -- acima da dica do tutorial
toast.Size = UDim2.fromOffset(560, 40)
toast.BackgroundColor3 = Color3.fromRGB(18, 32, 20)
toast.BackgroundTransparency = 0.15
toast.Font = Enum.Font.GothamBold
toast.TextSize = 18
toast.TextWrapped = true
toast.TextColor3 = Color3.fromRGB(220, 255, 225)
toast.Visible = false
toast.Parent = gui
local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(0, 12); tc.Parent = toast
local toastId, toastItem, toastSoma = 0, nil, 0
remotes:WaitForChild("Notify").OnClientEvent:Connect(function(tipo, nome, qtd, total, item)
	if tipo ~= "Pickup" then return end
	local passo = player:GetAttribute("QuestStep") or 1
	local meta = META_MISSAO[passo]
	local falta = ""
	if meta and meta.item == item then
		local restam = math.max(0, meta.meta - total)
		falta = restam > 0 and ("  •  faltam " .. restam .. " pra missao") or "  •  missao pronta!"
	end
	if item and item ~= "" then
		toastSoma = (toast.Visible and toastItem == item) and toastSoma + qtd or qtd
		toast.Text = "+" .. toastSoma .. "  " .. nome .. "   (voce tem " .. total .. ")" .. falta
		Audio.tocar("Coleta", gui)
	else
		-- avisos sem item (sede saciada, barriga cheia, falta machado): sem "+0" nem total falso
		toastSoma = 0
		toast.Text = qtd > 0 and ("+" .. qtd .. "  " .. nome) or nome
		if qtd > 0 then Audio.tocar("Coleta", gui) end
	end
	toastItem = item
	toast.Visible = true
	toastId += 1
	local meu = toastId
	task.delay(2, function() if meu == toastId then toast.Visible = false end end)
end)
