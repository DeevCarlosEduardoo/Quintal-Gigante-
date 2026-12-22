-- Abertura: a maquina do tio descalibra e o quintal vira gigante.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "Intro"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")
local fundo = Instance.new("Frame")
fundo.Size = UDim2.fromScale(1, 1); fundo.BackgroundColor3 = Color3.fromRGB(5, 12, 8); fundo.BackgroundTransparency = 0.45; fundo.Parent = gui
local titulo = Instance.new("TextLabel")
titulo.AnchorPoint = Vector2.new(0.5, 0.5); titulo.Position = UDim2.fromScale(0.5, 0.38)
titulo.Size = UDim2.fromOffset(900, 110); titulo.BackgroundTransparency = 1
titulo.Text = "QUINTAL GIGANTE"; titulo.Font = Enum.Font.GothamBlack; titulo.TextSize = 72
titulo.TextColor3 = Color3.fromRGB(0, 255, 102); titulo.TextTransparency = 1; titulo.Parent = fundo
local linha = Instance.new("TextLabel")
linha.AnchorPoint = Vector2.new(0.5, 0.5); linha.Position = UDim2.fromScale(0.5, 0.55)
linha.Size = UDim2.fromOffset(820, 90); linha.BackgroundTransparency = 1; linha.TextWrapped = true
linha.Font = Enum.Font.GothamBold; linha.TextSize = 28; linha.TextColor3 = Color3.fromRGB(245, 238, 210)
linha.TextTransparency = 1; linha.Parent = fundo
local pular = Instance.new("TextButton")
pular.AnchorPoint = Vector2.new(1, 1); pular.Position = UDim2.new(1, -24, 1, -24)
pular.Size = UDim2.fromOffset(150, 48); pular.Text = "PULAR >>"
pular.Font = Enum.Font.GothamBold; pular.TextSize = 18
pular.BackgroundColor3 = Color3.fromRGB(30, 60, 40); pular.TextColor3 = Color3.new(1, 1, 1); pular.Parent = fundo
local fim = false
local function encerrar()
	if fim then return end
	fim = true
	TweenService:Create(fundo, TweenInfo.new(1.2), { BackgroundTransparency = 1 }):Play()
	task.wait(1.3)
	gui:Destroy()
end
pular.MouseButton1Click:Connect(encerrar)
task.spawn(function()
	local cam = workspace.CurrentCamera
	if cam then
		cam.FieldOfView = 55
		TweenService:Create(cam, TweenInfo.new(9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = 82 }):Play()
	end
	TweenService:Create(titulo, TweenInfo.new(1), { TextTransparency = 0 }):Play()
	local frases = {
		"A maquina de tamanho do tio inventor descalibrou na feira de ciencias...",
		"Voce encolheu. A grama virou floresta. O chinelo virou montanha.",
		"Sobreviva, construa, descubra. E ache um jeito de voltar ao normal.",
	}
	for _, f in ipairs(frases) do
		if fim then return end
		linha.Text = f
		linha.TextTransparency = 1
		TweenService:Create(linha, TweenInfo.new(0.6), { TextTransparency = 0 }):Play()
		task.wait(2.6)
		TweenService:Create(linha, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
		task.wait(0.6)
	end
	encerrar()
end)
