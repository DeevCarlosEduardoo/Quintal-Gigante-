-- QG-008: vinheta sutil + sons ambientes. Roblox nao sintetiza audio por codigo; os SoundIds ficam em
-- shared/data/Audio.luau (vazios = silencio). Preencher com assets proprios/aprovados quando houver.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local gui = Instance.new("ScreenGui")
gui.Name = "Vinheta"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = -5
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

-- vinheta: 4 bordas com gradiente de transparencia (sem imagem externa)
local function borda(pos: UDim2, size: UDim2, rot: number)
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Color3.fromRGB(20, 16, 10)
	f.BorderSizePixel = 0
	f.Position, f.Size, f.Active = pos, size, false
	local g = Instance.new("UIGradient")
	g.Rotation = rot
	g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
	g.Parent = f
	f.Parent = gui
end
borda(UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.16), 90)
borda(UDim2.fromScale(0, 0.84), UDim2.fromScale(1, 0.16), -90)
borda(UDim2.fromScale(0, 0), UDim2.fromScale(0.12, 1), 0)
borda(UDim2.fromScale(0.88, 0), UDim2.fromScale(0.12, 1), 180)

local ok, Audio = pcall(function()
	return require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Data"):WaitForChild("Audio"))
end)
if ok then
	for nome, c in Audio.ambiente do
		if c.id ~= "" then
			local s = Instance.new("Sound")
			s.Name = nome
			s.SoundId = c.id
			s.Volume = c.volume
			s.Looped = true
			s.Parent = SoundService
			s:Play()
		end
	end
end
