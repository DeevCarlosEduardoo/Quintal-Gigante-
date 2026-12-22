-- HUD minimo mobile-first: vida, fome, sede, missao. Verde-folha + madeira + papel.
-- Le Humanoid.Health e atributos do Player (Hunger, Thirst: 0-100; QuestText: string) definidos pelo servidor.
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Hud = {}

local LEAF = Color3.fromRGB(86, 150, 60)
local WOOD = Color3.fromRGB(94, 64, 40)
local PAPER = Color3.fromRGB(246, 238, 214)
local INK = Color3.fromRGB(58, 44, 30)

local BARS = {
	{ key = "Health", label = "Vida", icon = "♥", color = Color3.fromRGB(226, 80, 70) },
	{ key = "Hunger", label = "Fome", icon = "●", color = Color3.fromRGB(232, 168, 56) },
	{ key = "Thirst", label = "Sede", icon = "◆", color = Color3.fromRGB(76, 170, 226) },
}

local function corner(p, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = p
end

local function stroke(p, color, t)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = t
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = p
end

local function makeBar(parent, def, order)
	local row = Instance.new("Frame")
	row.Name = def.key
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, 24)
	row.BackgroundTransparency = 1
	row.Parent = parent

	local icon = Instance.new("TextLabel")
	icon.Size = UDim2.fromOffset(24, 24)
	icon.BackgroundColor3 = def.color
	icon.Text = def.icon
	icon.TextColor3 = PAPER
	icon.Font = Enum.Font.FredokaOne
	icon.TextSize = 15
	icon.Parent = row
	corner(icon, 12)

	local back = Instance.new("Frame")
	back.Position = UDim2.fromOffset(30, 3)
	back.Size = UDim2.new(1, -30, 1, -6)
	back.BackgroundColor3 = INK
	back.BackgroundTransparency = 0.45
	back.Parent = row
	corner(back, 9)

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = def.color
	fill.Parent = back
	corner(fill, 9)

	local txt = Instance.new("TextLabel")
	txt.Name = "Value"
	txt.Size = UDim2.fromScale(1, 1)
	txt.BackgroundTransparency = 1
	txt.Font = Enum.Font.FredokaOne
	txt.TextSize = 12
	txt.TextColor3 = Color3.new(1, 1, 1)
	txt.TextStrokeTransparency = 0.5
	txt.ZIndex = 2
	txt.Parent = back
	return fill, txt
end

function Hud.mount(player: Player)
	local gui = Instance.new("ScreenGui")
	gui.Name = "QGHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.DisplayOrder = 5
	gui.Parent = player:WaitForChild("PlayerGui")

	local touch = UserInputService.TouchEnabled
	local scale = Instance.new("UIScale")
	scale.Scale = touch and 1 or 1.15
	scale.Parent = gui

	-- Painel de status (canto superior esquerdo, longe do joystick e dos botoes de acao)
	local panel = Instance.new("Frame")
	panel.Name = "Status"
	panel.Position = UDim2.fromOffset(12, 8)
	panel.Size = UDim2.fromOffset(190, 98)
	panel.BackgroundColor3 = WOOD
	panel.BackgroundTransparency = 0.12
	panel.Parent = gui
	corner(panel, 14)
	stroke(panel, LEAF, 2)

	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	pad.Parent = panel
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 6)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = panel

	local fills = {}
	for i, def in BARS do
		local fill, txt = makeBar(panel, def, i)
		fills[def.key] = { fill = fill, txt = txt }
	end

	-- Cartao de missao (papel de caderno) abaixo do status
	local card = Instance.new("Frame")
	card.Name = "Missao"
	card.Visible = false
	card.Position = UDim2.fromOffset(12, 114)
	card.Size = UDim2.fromOffset(190, 62)
	card.BackgroundColor3 = PAPER
	card.Parent = gui
	corner(card, 12)
	stroke(card, WOOD, 2)

	local head = Instance.new("TextLabel")
	head.Size = UDim2.new(1, -16, 0, 18)
	head.Position = UDim2.fromOffset(8, 4)
	head.BackgroundTransparency = 1
	head.Text = "MISSÃO"
	head.TextXAlignment = Enum.TextXAlignment.Left
	head.Font = Enum.Font.FredokaOne
	head.TextSize = 12
	head.TextColor3 = LEAF
	head.Parent = card

	local body = Instance.new("TextLabel")
	body.Name = "Texto"
	body.Position = UDim2.fromOffset(8, 22)
	body.Size = UDim2.new(1, -16, 1, -26)
	body.BackgroundTransparency = 1
	body.TextWrapped = true
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.Font = Enum.Font.GothamMedium
	body.TextSize = 13
	body.TextColor3 = INK
	body.Parent = card

	local function setBar(key, value, max)
		local e = fills[key]
		local f = math.clamp(value / max, 0, 1)
		e.fill:TweenSize(UDim2.fromScale(f, 1), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
		e.txt.Text = tostring(math.floor(value + 0.5))
	end

	local function refresh()
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			setBar("Health", hum.Health, hum.MaxHealth)
		end
		setBar("Hunger", player:GetAttribute("Hunger") or 100, 100)
		setBar("Thirst", player:GetAttribute("Thirst") or 100, 100)
		body.Text = player:GetAttribute("QuestText") or "Explore a Grama Alta. Tudo aqui é gigante!"
	end

	-- atualiza por evento + checagem leve a 4 Hz (barato no mobile)
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc >= 0.25 then
			acc = 0
			refresh()
		end
	end)
	refresh()
	return gui
end

return Hud
