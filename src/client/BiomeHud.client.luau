-- HUD de exploracao: banner de bioma, minimapa, bussola e hotbar.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "BiomeHud"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- QG-024: posicoes vem de shared/data/Biomas (antes eram as do mapa antigo: banner e minimapa apontavam errado)
local Biomas = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Data"):WaitForChild("Biomas"))
local LARGURA, FUNDO = Biomas.LIMITE_X * 2, Biomas.LIMITE_Z_SUL - Biomas.LIMITE_Z_NORTE
local function noMapa(x: number, z: number): (number, number)
	return (x + Biomas.LIMITE_X) / LARGURA, (z - Biomas.LIMITE_Z_NORTE) / FUNDO
end

local function label(parent, text, size, pos, fontSize, color, bold)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text
	l.Size = size
	l.Position = pos
	l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	l.TextSize = fontSize
	l.TextColor3 = color or Color3.new(1, 1, 1)
	l.Parent = parent
	return l
end

-- Banner de bioma (topo, centro)
local banner = Instance.new("Frame")
banner.AnchorPoint = Vector2.new(0.5, 0)
banner.Position = UDim2.new(0.5, 0, 0, 54)
banner.Size = UDim2.fromOffset(460, 78)
banner.BackgroundColor3 = Color3.fromRGB(18, 30, 18)
banner.BackgroundTransparency = 1
banner.Parent = gui
local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 16); bc.Parent = banner
local bName = label(banner, "", UDim2.new(1, 0, 0, 42), UDim2.fromOffset(0, 6), 34, Color3.fromRGB(0, 224, 101), true)
local bSub = label(banner, "", UDim2.new(1, 0, 0, 26), UDim2.fromOffset(0, 46), 17, Color3.fromRGB(245, 238, 210), false)
local bannerUntil = 0

-- Minimapa vista de cima do quintal (casa ao norte, poca, areal, churrasqueira, calcada)
local map = Instance.new("Frame")
map.AnchorPoint = Vector2.new(1, 0)
map.Position = UDim2.new(1, -16, 0, 54)
map.Size = UDim2.fromOffset(168, 168) -- QG-024: nao cobre o botao de tarefas (y=236)
map.BackgroundColor3 = Color3.fromRGB(86, 138, 62)
map.ClipsDescendants = true
map.Parent = gui
local mc = Instance.new("UICorner"); mc.CornerRadius = UDim.new(0, 18); mc.Parent = map
local function forma(sx, sy, px, py, cor, redondo, rot)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = UDim2.fromScale(sx, sy)
	f.Position = UDim2.fromScale(px, py)
	f.BackgroundColor3 = cor
	f.BorderSizePixel = 0
	f.Rotation = rot or 0
	f.Parent = map
	if redondo then local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = f end
	return f
end
local function rotulo(txt, px, py)
	local l = label(map, txt, UDim2.fromOffset(90, 14), UDim2.new(px, -45, py, -7), 10, Color3.new(1, 1, 1), true)
	l.TextStrokeTransparency = 0.35
end
-- trilhas, biomas e marcos desenhados a partir de shared/data/Biomas
for _, trilha in Biomas.caminhos do
	for i = 1, #trilha - 1 do
		local ax, ay = noMapa(trilha[i].X, trilha[i].Y)
		local bx, by = noMapa(trilha[i + 1].X, trilha[i + 1].Y)
		local dx, dy = bx - ax, by - ay
		forma(math.sqrt(dx * dx + dy * dy), 0.025, (ax + bx) / 2, (ay + by) / 2, Color3.fromRGB(150, 118, 78), false, math.deg(math.atan2(dy, dx)))
	end
end
local ROTULOS = { Varanda = "CASA", Horta = "HORTA", Pantanal = "POCA", Raiz = "RAIZ", Areal = "AREAL", Churrasqueira = "BRASA", Calcada = "CALCADA" }
for _, b in Biomas.lista do
	local nome = ROTULOS[b.id]
	if nome then
		local px, py = noMapa(b.x, b.z)
		forma(b.r * 1.6 / LARGURA, b.r * 1.6 / FUNDO, px, py, b.cor, true)
		rotulo(nome, px, math.max(py, 0.14))
	end
end
for _, id in { "CHINELO", "LATA" } do
	local m = Biomas.marcos[id]
	local px, py = noMapa(m.x, m.z)
	forma(0.06, 0.06, px, py, m.cor, true)
end
label(map, "QUINTAL  N ^", UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 2), 13, Color3.new(1, 1, 1), true)
local me = Instance.new("Frame")
me.Size = UDim2.fromOffset(13, 13)
me.AnchorPoint = Vector2.new(0.5, 0.5)
me.BackgroundColor3 = Color3.new(1, 1, 1)
me.BorderSizePixel = 0
me.ZIndex = 5
me.Parent = map
local mec = Instance.new("UICorner"); mec.CornerRadius = UDim.new(1, 0); mec.Parent = me
local mest = Instance.new("UIStroke"); mest.Color = Color3.fromRGB(0, 170, 80); mest.Thickness = 3; mest.Parent = me

-- Bussola simples
local compass = label(gui, "N", UDim2.fromOffset(320, 26), UDim2.new(0.5, -160, 0, 14), 18, Color3.fromRGB(245, 238, 210), true)

-- Hotbar (baixo, centro)
local hotRef = nil
local hot = Instance.new("Frame")
hot.Visible = false
hot.AnchorPoint = Vector2.new(0.5, 1)
hot.Position = UDim2.new(0.5, 0, 1, -14)
hot.Size = UDim2.fromOffset(372, 62)
hot.BackgroundTransparency = 1
hot.Parent = gui
for i = 1, 6 do
	local slot = Instance.new("Frame")
	slot.Size = UDim2.fromOffset(56, 56)
	slot.Position = UDim2.fromOffset((i - 1) * 63, 3)
	slot.BackgroundColor3 = Color3.fromRGB(30, 42, 28)
	slot.BackgroundTransparency = i == 1 and 0.05 or 0.35
	slot.Parent = hot
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = slot
	local st = Instance.new("UIStroke"); st.Color = i == 1 and Color3.fromRGB(0, 224, 101) or Color3.fromRGB(120, 110, 80); st.Thickness = 2; st.Parent = slot
	label(slot, tostring(i), UDim2.fromOffset(20, 18), UDim2.fromOffset(4, 2), 13, Color3.fromRGB(245, 238, 210), true)
end

-- QG-026: "minha base" (atributos BaseX/BaseZ do servidor): casinha no minimapa e rumo sob a bussola
local casa = label(map, "🏠", UDim2.fromOffset(18, 18), UDim2.fromScale(0.5, 0.5), 15)
casa.AnchorPoint = Vector2.new(0.5, 0.5)
casa.ZIndex = 4
casa.Visible = false
local rumoBase = label(gui, "", UDim2.fromOffset(320, 16), UDim2.new(0.5, -160, 0, 38), 13, Color3.fromRGB(255, 214, 120), true)
rumoBase.TextStrokeTransparency = 0.4
rumoBase.Visible = false
local SETAS = { "↑", "↗", "→", "↘", "↓", "↙", "←", "↖" }

local current = nil
RunService.RenderStepped:Connect(function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local p = root.Position
	local mx, my = noMapa(p.X, p.Z)
	me.Position = UDim2.fromScale(math.clamp(mx, 0.03, 0.97), math.clamp(my, 0.03, 0.97))
	local best = Biomas.em(p.X, p.Z)
	if best and best ~= current then
		current = best
		bName.Text = best.nome
		bSub.Text = best.sub
		banner.Position = UDim2.new(0.5, 0, 0, 18)
		banner.BackgroundTransparency = 1
		TweenService:Create(banner, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 0, 54), BackgroundTransparency = 0.15 }):Play()
		bannerUntil = os.clock() + 4 -- o atributo Biome agora e do servidor (Quests)
	end
	if os.clock() > bannerUntil and banner.BackgroundTransparency < 1 then
		TweenService:Create(banner, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
	end
	local cam = workspace.CurrentCamera
	if cam then
		local look = cam.CFrame.LookVector
		local ang = math.deg(math.atan2(look.X, -look.Z))
		local dirs = { "N", "NE", "L", "SE", "S", "SO", "O", "NO" }
		local idx = math.floor(((ang + 360) % 360) / 45 + 0.5) % 8 + 1
		compass.Text = "—  " .. dirs[idx] .. "  —"
		local bx, bz = player:GetAttribute("BaseX"), player:GetAttribute("BaseZ")
		casa.Visible = bx ~= nil and bz ~= nil
		local longe = false
		if casa.Visible then
			local cx, cy = noMapa(bx, bz)
			casa.Position = UDim2.fromScale(math.clamp(cx, 0.06, 0.94), math.clamp(cy, 0.06, 0.94))
			local dx, dz = bx - p.X, bz - p.Z
			local dist = math.sqrt(dx * dx + dz * dz)
			longe = dist > 40 -- perto da base o texto some
			if longe then
				local rel = math.deg(math.atan2(dx, -dz)) - ang
				rumoBase.Text = "🏠 " .. SETAS[math.floor((rel % 360) / 45 + 0.5) % 8 + 1] .. " " .. math.floor(dist) .. " m"
			end
		end
		rumoBase.Visible = longe
	end
end)
