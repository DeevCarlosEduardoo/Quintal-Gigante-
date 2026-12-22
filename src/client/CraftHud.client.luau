-- Mochila (botao + grade de itens) e crafting com icone, nome e custo de cada receita.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local Recipes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Data"):WaitForChild("Recipes"))
local craftRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Craft")
local repararRemote = ReplicatedStorage.Remotes:WaitForChild("Reparar")
local Reparo = require(ReplicatedStorage.Shared.Data.Reparo)

local ICON = {
	fibra = "🌿", graveto = "🌿", seiva = "🍯", pedra = "⛰️", folha = "🍃", petala = "🌸",
	alga = "🌊", areia = "🏖️", quitina = "🛡️", brasa = "🔥", vidro = "🔷",
	lanca_fibra = "🗡️", machado_pedra = "🪓", armadura_folha = "🦺", fogueira = "🔥",
	mesa_campo = "🧪", cantil_orvalho = "💧",
	-- QG-021: itens do Ato 1 (caps 3-4)
	pedra_dura = "💎", caule_grosso = "🌾", carapaca_louva = "🪲", lamina_louva = "🌙",
	perola_orvalho = "🫧", flecha = "🏹", carne_crua = "🥩",
}
local NOME = {
	fibra = "Fibra", graveto = "Graveto", seiva = "Seiva", pedra = "Pedra", folha = "Folha",
	petala = "Petala", alga = "Alga", areia = "Areia", quitina = "Quitina", brasa = "Brasa", vidro = "Vidro",
	pedra_dura = "P. Dura", caule_grosso = "Caule", carapaca_louva = "Carapaca", lamina_louva = "Lamina",
	perola_orvalho = "Perola", flecha = "Flecha", carne_crua = "Carne",
}
local ITEMS = { "fibra","graveto","seiva","pedra","folha","petala","alga","areia","quitina","brasa","vidro",
	"pedra_dura","caule_grosso","carapaca_louva","lamina_louva","perola_orvalho","flecha","carne_crua" }

local gui = Instance.new("ScreenGui")
gui.Name = "CraftHud"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(parent, r)
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = parent
end
local function text(parent, str, size, pos, fontSize, color, bold, align)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = str
	l.Size = size
	l.Position = pos
	l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	l.TextSize = fontSize
	l.TextColor3 = color or Color3.fromRGB(245, 238, 210)
	l.TextXAlignment = align or Enum.TextXAlignment.Center
	l.Parent = parent
	return l
end

-- Botoes: mochila e craft
local function botao(label, y, cor)
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(1, 1)
	b.Position = UDim2.new(1, -18, 1, y)
	b.Size = UDim2.fromOffset(132, 60)
	b.BackgroundColor3 = cor
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 21
	b.Text = label
	b.Parent = gui
	corner(b, 16)
	return b
end
local btnMochila = botao("🎒 MOCHILA", -168, Color3.fromRGB(140, 95, 45))
local btnCraft = botao("🔨 CRAFT", -96, Color3.fromRGB(0, 170, 80))

-- Painel da mochila: grade de itens com icone, nome e quantidade
local mochila = Instance.new("Frame")
mochila.AnchorPoint = Vector2.new(0.5, 0.5)
mochila.Position = UDim2.fromScale(0.5, 0.5)
mochila.Size = UDim2.fromOffset(560, 460)
mochila.BackgroundColor3 = Color3.fromRGB(38, 30, 20)
mochila.Visible = false
mochila.Parent = gui
corner(mochila, 18)
text(mochila, "🎒 MOCHILA", UDim2.new(1, 0, 0, 46), UDim2.fromOffset(0, 4), 28, Color3.fromRGB(255, 205, 120), true)
local slots = {}
for i, item in ipairs(ITEMS) do
	local col, row = (i - 1) % 6, math.floor((i - 1) / 6)
	local slot = Instance.new("Frame")
	slot.Size = UDim2.fromOffset(86, 108)
	slot.Position = UDim2.fromOffset(16 + col * 90, 58 + row * 118)
	slot.BackgroundColor3 = Color3.fromRGB(56, 44, 28)
	slot.Parent = mochila
	corner(slot, 14)
	text(slot, ICON[item], UDim2.new(1, 0, 0, 52), UDim2.fromOffset(0, 4), 40)
	text(slot, NOME[item], UDim2.new(1, 0, 0, 24), UDim2.fromOffset(0, 58), 14, nil, true)
	slots[item] = text(slot, "x0", UDim2.new(1, 0, 0, 24), UDim2.fromOffset(0, 80), 18, Color3.fromRGB(0, 224, 101), true)
end
text(mochila, "[K] Construir base (R gira, X cancela)  ·  [C] Craft  ·  [M] Caderno", UDim2.new(1, -20, 0, 26), UDim2.new(0, 10, 1, -32), 15, Color3.fromRGB(200, 210, 190), false)

-- Painel de craft: icone grande, nome, descricao e custo item a item
local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(560, 520)
panel.BackgroundColor3 = Color3.fromRGB(26, 38, 24)
panel.Visible = false
panel.Parent = gui
corner(panel, 18)
text(panel, "🔨 CRIAR ITENS", UDim2.new(1, 0, 0, 46), UDim2.fromOffset(0, 4), 28, Color3.fromRGB(0, 224, 101), true)
text(panel, "[K] Construir base · [M] Caderno: armas e armaduras novas", UDim2.new(1, -20, 0, 22), UDim2.new(0, 10, 1, -26), 14, Color3.fromRGB(200, 210, 190), false)
local rows = {}
for i, r in ipairs(Recipes) do
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, -28, 0, 70)
	row.Position = UDim2.fromOffset(14, 56 + (i - 1) * 76)
	row.BackgroundColor3 = Color3.fromRGB(38, 54, 34)
	row.Text = ""
	row.Parent = panel
	corner(row, 14)
	text(row, ICON[r.id] or "📦", UDim2.fromOffset(64, 70), UDim2.fromOffset(2, 0), 42)
	text(row, r.name, UDim2.new(1, -80, 0, 28), UDim2.fromOffset(70, 5), 20, nil, true, Enum.TextXAlignment.Left)
	text(row, r.desc, UDim2.new(1, -80, 0, 20), UDim2.fromOffset(70, 31), 14, Color3.fromRGB(200, 210, 190), false, Enum.TextXAlignment.Left)
	local custo = text(row, "", UDim2.new(1, -80, 0, 22), UDim2.fromOffset(70, 48), 16, Color3.fromRGB(255, 220, 140), true, Enum.TextXAlignment.Left)
	rows[r.id] = { row = row, recipe = r, custo = custo }
	row.MouseButton1Click:Connect(function()
		if player:GetAttribute("Has_" .. r.id) then
			repararRemote:FireServer(r.id) -- QG-025: item feito e gasto = clique repara
		else
			craftRemote:FireServer(r.id)
		end
	end)
end

local function refresh()
	for _, item in ipairs(ITEMS) do
		slots[item].Text = "x" .. (player:GetAttribute("Inv_" .. item) or 0)
	end
	for _, entry in pairs(rows) do
		local r = entry.recipe
		local parts, can = {}, true
		for item, n in pairs(r.cost) do
			local have = player:GetAttribute("Inv_" .. item) or 0
			table.insert(parts, (ICON[item] or "") .. " " .. NOME[item] .. " " .. have .. "/" .. n)
			if have < n then can = false end
		end
		local owned = player:GetAttribute("Has_" .. r.id)
		entry.custo.Text = owned and "✅ JA FEITO" or table.concat(parts, "   ")
		entry.row.BackgroundColor3 = owned and Color3.fromRGB(30, 80, 45) or (can and Color3.fromRGB(52, 110, 44) or Color3.fromRGB(38, 54, 34))
		if owned and Reparo.gasto(player, r.id) > 0 then
			local reparo, pode = {}, true
			for item, n in Reparo.custo(player, r.id) do
				local have = player:GetAttribute("Inv_" .. item) or 0
				table.insert(reparo, NOME[item] .. " " .. have .. "/" .. n)
				if have < n then pode = false end
			end
			entry.custo.Text = "🔧 " .. Reparo.durabilidade(player, r.id) .. "% · clique p/ reparar: " .. table.concat(reparo, "  ")
			entry.row.BackgroundColor3 = pode and Color3.fromRGB(130, 95, 35) or Color3.fromRGB(80, 55, 35)
		end
	end
end
player.AttributeChanged:Connect(refresh)
refresh()
btnMochila.MouseButton1Click:Connect(function() mochila.Visible = not mochila.Visible; panel.Visible = false; refresh() end)
btnCraft.MouseButton1Click:Connect(function() panel.Visible = not panel.Visible; mochila.Visible = false; refresh() end)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.B then mochila.Visible = not mochila.Visible; panel.Visible = false; refresh() end
	if input.KeyCode == Enum.KeyCode.C then panel.Visible = not panel.Visible; mochila.Visible = false; refresh() end
end)
