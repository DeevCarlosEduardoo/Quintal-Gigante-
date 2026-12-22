-- QG-015: injeta o cliente de onboarding/feedback no PlayerGui (mesmo padrao dos outros sistemas). Sem estado, sem save.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function injeta(p: Player)
	local pg = p:WaitForChild("PlayerGui")
	if pg:FindFirstChild("TutorialCliente") then return end
	local c = ReplicatedStorage.Shared.Systems:WaitForChild("TutorialCliente"):Clone()
	c.Name = "TutorialCliente"
	c.Enabled = true
	c.Parent = pg
end
Players.PlayerAdded:Connect(function(p) task.spawn(injeta, p) end)
for _, p in Players:GetPlayers() do task.spawn(injeta, p) end
