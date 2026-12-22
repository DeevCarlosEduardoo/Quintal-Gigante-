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
quest.Size = UDim2.fromOffset(320, 76)
quest.BackgroundColor3 = Color3.fromRGB(245, 238, 210)
quest.Parent = gui
local qc = Instance.new("UICorner"); qc.CornerRadius = UDim.new(0, 14); qc.Parent = quest
local qTitle = Instance.new("TextLabel")
qTitle.Size = UDim2.new(1, -16, 0, 24); qTitle.Position = UDim2.fromOffset(8, 4)
qTitle.BackgroundTransparency = 1; qTitle.Text = "📜 MISSAO"
qTitle.Font = Enum.Font.GothamBold; qTitle.TextSize = 16; qTitle.TextColor3 = Color3.fromRGB(0, 140, 60)
qTitle.TextXAlignment = Enum.TextXAlignment.Left; qTitle.Parent = quest
local qText = Instance.new("TextLabel")
qText.Size = UDim2.new(1, -16, 0, 44); qText.Position = UDim2.fromOffset(8, 28)
qText.BackgroundTransparency = 1; qText.TextWrapped = true
qText.Font = Enum.Font.GothamBold; qText.TextSize = 17; qText.TextColor3 = Color3.fromRGB(60, 45, 25)
qText.TextXAlignment = Enum.TextXAlignment.Left; qText.TextYAlignment = Enum.TextYAlignment.Top; qText.Parent = quest
local function refreshQuest()
	local step = player:GetAttribute("QuestStep") or 1
	local total = player:GetAttribute("QuestTotal") -- QG-020: servidor define (45)
	qTitle.Text = total and ("📜 MISSAO " .. step .. "/" .. total) or ("📜 MISSAO " .. step)
	qText.Text = player:GetAttribute("QuestText") or "Explore o quintal"
end
player:GetAttributeChangedSignal("QuestText"):Connect(refreshQuest)
player:GetAttributeChangedSignal("QuestTotal"):Connect(refreshQuest)
local ultimoPasso = player:GetAttribute("QuestStep") or 1
player:GetAttributeChangedSignal("QuestStep"):Connect(function()
	refreshQuest()
	local passo = player:GetAttribute("QuestStep") or 1
	if passo > ultimoPasso then
		local som = Instance.new("Sound")
		som.Name = "MissaoCompleta"
		som.SoundId = "rbxasset://sounds/snap.wav"
		som.Volume = 0.9
		som.PlaybackSpeed = 0.75
		som.Parent = gui
		som:Play()
		local aviso = Instance.new("TextLabel")
		aviso.AnchorPoint = Vector2.new(0.5, 0)
		aviso.Position = UDim2.new(0.5, 0, 0, 120)
		aviso.Size = UDim2.fromOffset(520, 56)
		aviso.BackgroundTransparency = 1
		aviso.Text = "✅ MISSAO COMPLETA  +25 XP"
		aviso.Font = Enum.Font.GothamBlack
		aviso.TextSize = 34
		aviso.TextColor3 = Color3.fromRGB(0, 255, 102)
		aviso.TextStrokeTransparency = 0.3
		aviso.Parent = gui
		task.delay(2.4, function() aviso:Destroy() som:Destroy() end)
	end
	ultimoPasso = passo
end)
refreshQuest()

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
remotes:WaitForChild("Notify").OnClientEvent:Connect(function(tipo, nome, qtd, total, item)
	if tipo ~= "Pickup" then return end
	local som = Instance.new("Sound")
	som.SoundId = "rbxasset://sounds/snap.wav"
	som.Volume = 0.55
	som.PlaybackSpeed = 1.25
	som.Parent = gui
	som:Play()
	local passo = player:GetAttribute("QuestStep") or 1
	local meta = META_MISSAO[passo]
	local falta = ""
	if meta and meta.item == item then
		local restam = math.max(0, meta.meta - total)
		falta = restam > 0 and ("  •  faltam " .. restam .. " pra missao") or "  •  missao pronta!"
	end
	local toast = Instance.new("TextLabel")
	toast.Name = "PickupToast"
	toast.AnchorPoint = Vector2.new(0.5, 1)
	toast.Position = UDim2.new(0.5, 0, 1, -150)
	toast.Size = UDim2.fromOffset(560, 44)
	toast.BackgroundColor3 = Color3.fromRGB(18, 32, 20)
	toast.BackgroundTransparency = 0.15
	toast.Text = "+" .. qtd .. "  " .. nome .. "   (voce tem " .. total .. ")" .. falta
	toast.Font = Enum.Font.GothamBold
	toast.TextSize = 20
	toast.TextColor3 = Color3.fromRGB(220, 255, 225)
	toast.Parent = gui
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = toast
	task.delay(1.8, function() toast:Destroy() som:Destroy() end)
end)
