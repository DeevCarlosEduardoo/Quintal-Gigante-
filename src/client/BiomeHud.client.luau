-- HUD de exploracao: banner de bioma, minimapa, bussola e hotbar.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "BiomeHud"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local BIOMES = {
	{ name = "Grama Alta", sub = "Formigas operarias e joaninhas", x = 0, z = 0, r = 150, color = Color3.fromRGB(90, 170, 60) },
	{ name = "Varanda da Dona Cida", sub = "Territorio da lagartixa", x = 0, z = -230, r = 110, color = Color3.fromRGB(210, 120, 80) },
	{ name = "Horta Florida", sub = "Lagartas e o louva-a-deus", x = -230, z = -150, r = 120, color = Color3.fromRGB(235, 130, 180) },
	{ name = "Pantanal da Poca", sub = "Sapo cururu e baratas-d'agua", x = -220, z = 150, r = 140, color = Color3.fromRGB(70, 160, 190) },
	{ name = "Areal do Parque", sub = "Formigas soldado. Cuidado.", x = 240, z = 60, r = 130, color = Color3.fromRGB(235, 205, 130) },
	{ name = "Brasa da Churrasqueira", sub = "Vespas e calor de brasa", x = 210, z = 260, r = 120, color = Color3.fromRGB(230, 90, 50) },
	{ name = "Raiz da Mangueira", sub = "Sombra fresca e segredos", x = -90, z = -40, r = 90, color = Color3.fromRGB(60, 120, 55) },
	{ name = "Calcada Quente", sub = "Vidro, metal e sol forte", x = 40, z = 300, r = 110, color = Color3.fromRGB(180, 180, 185) },
}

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
map.Size = UDim2.fromOffset(210, 210)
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
-- caminhos de terra
forma(0.05, 0.92, 0.5, 0.52, Color3.fromRGB(150, 118, 78))
forma(0.92, 0.05, 0.5, 0.55, Color3.fromRGB(150, 118, 78))
-- casa/varanda ao norte
forma(0.72, 0.16, 0.5, 0.09, Color3.fromRGB(238, 220, 190))
forma(0.76, 0.05, 0.5, 0.025, Color3.fromRGB(170, 70, 45))
rotulo("CASA", 0.5, 0.14)
-- horta noroeste, poca sudoeste, areal leste, churrasqueira sudeste, calcada sul
forma(0.3, 0.22, 0.2, 0.3, Color3.fromRGB(120, 175, 80))
rotulo("HORTA", 0.2, 0.3)
forma(0.34, 0.3, 0.2, 0.72, Color3.fromRGB(70, 160, 205), true)
rotulo("POCA", 0.2, 0.72)
forma(0.32, 0.34, 0.82, 0.55, Color3.fromRGB(238, 210, 145))
rotulo("AREAL", 0.82, 0.55)
forma(0.28, 0.2, 0.8, 0.88, Color3.fromRGB(168, 82, 60))
rotulo("BRASA", 0.79, 0.88)
forma(0.34, 0.18, 0.52, 0.9, Color3.fromRGB(175, 175, 180))
rotulo("CALCADA", 0.52, 0.9)
-- mangueira, chinelo e lata
forma(0.2, 0.2, 0.16, 0.52, Color3.fromRGB(52, 112, 42), true)
rotulo("MANGUEIRA", 0.16, 0.52)
forma(0.09, 0.13, 0.5, 0.34, Color3.fromRGB(230, 90, 60), true, 20)
forma(0.09, 0.09, 0.63, 0.55, Color3.fromRGB(210, 60, 55), true)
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

local current = nil
RunService.RenderStepped:Connect(function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local p = root.Position
	me.Position = UDim2.new(0.5 + math.clamp(p.X / 700, -0.48, 0.48), 0, 0.55 + math.clamp(p.Z / 700, -0.48, 0.48), 0)
	local best, bestD = nil, math.huge
	for _, b in ipairs(BIOMES) do
		local dx, dz = p.X - b.x, p.Z - b.z
		local d = math.sqrt(dx * dx + dz * dz)
		if d < b.r and d < bestD then best, bestD = b, d end
	end
	if best and best ~= current then
		current = best
		bName.Text = best.name
		bSub.Text = best.sub
		banner.Position = UDim2.new(0.5, 0, 0, 18)
		banner.BackgroundTransparency = 1
		TweenService:Create(banner, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 0, 54), BackgroundTransparency = 0.15 }):Play()
		bannerUntil = os.clock() + 4
		player:SetAttribute("Biome", best.name)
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
	end
end)
