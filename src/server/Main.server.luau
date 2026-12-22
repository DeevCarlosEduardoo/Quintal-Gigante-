-- Main: bootstrap do servidor (QG-001/002, Sephirot na programacao).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SaveService = require(script.Parent.SaveService)
local Remotes = require(ReplicatedStorage.Shared.Contracts.Remotes)

local folder = Instance.new("Folder")
folder.Name = "Remotes"
folder.Parent = ReplicatedStorage
local ping = Instance.new("RemoteEvent"); ping.Name = Remotes.Ping; ping.Parent = folder
local notify = Instance.new("RemoteEvent"); notify.Name = Remotes.Notify; notify.Parent = folder

local saves, lastPing = {}, {}
ping.OnServerEvent:Connect(function(player)
	local now = os.clock()
	if lastPing[player] and now - lastPing[player] < 1 then return end
	lastPing[player] = now
	ping:FireClient(player, "pong")
end)

local function entrou(player)
	local data = SaveService.load(player)
	if not player.Parent then return end
	saves[player] = data
	notify:FireClient(player, "Bem-vindo ao Quintal Gigante")
end
Players.PlayerAdded:Connect(entrou)
for _, p in Players:GetPlayers() do task.spawn(entrou, p) end
Players.PlayerRemoving:Connect(function(player)
	if saves[player] then SaveService.save(player, saves[player], true) end
	saves[player], lastPing[player] = nil, nil
end)
game:BindToClose(function()
	for player, data in pairs(saves) do SaveService.save(player, data, true) end
end)
print("[QuintalGigante] servidor v0.1.0 fundacao ok")
