-- QG-026 cozinha: cozinhar e usar pratos/bebidas. Servidor valida tudo; o cliente (CozinhaCliente) so pede.
-- Efeitos temporarios ficam em atributos (nao salvam e acabam ao morrer). Os itens salvam como qualquer Inv_.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Util = require(ReplicatedStorage.Shared.Systems.Util)
local Dados = require(ReplicatedStorage.Shared.Data.Cozinha)

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local pedido = Instance.new("RemoteEvent") -- cliente -> servidor: "cozinhar"|"usar", id
pedido.Name = "Cozinha"
pedido.Parent = remotes
local aviso = Instance.new("RemoteEvent") -- servidor -> cliente: texto, ok
aviso.Name = "CozinhaMsg"
aviso.Parent = remotes

local function msg(player: Player, texto: string, ok: boolean)
	aviso:FireClient(player, texto, ok)
end

local function humanoVivo(player: Player): Humanoid?
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 and not player:GetAttribute("Caido") then return hum end
	return nil
end

local function pertoDoFogo(player: Player): boolean
	local base = workspace:FindFirstChild("Base")
	if not base then return false end
	for _, m in base:GetChildren() do
		if m:GetAttribute("Tipo") == "fogueira" and Util.distancia(player, (m :: Model):GetPivot().Position) <= Dados.ALCANCE_FOGO then
			return true
		end
	end
	return false
end

local function cozinhar(player: Player, id: string, r)
	if not pertoDoFogo(player) then return msg(player, "Chegue perto de uma fogueira da base para cozinhar.", false) end
	if Util.inv(player, id) >= Dados.MAX_ITEM then return msg(player, "Voce ja carrega o maximo de " .. r.nome .. ".", false) end
	for item, n in r.custo do
		if Util.inv(player, item) < n then return msg(player, "Faltam ingredientes para " .. r.nome .. ".", false) end
	end
	for item, n in r.custo do Util.addInv(player, item, -n) end
	Util.addInv(player, id, 1)
	msg(player, r.nome .. " pronto! Use quando quiser (U).", true)
end

local function usar(player: Player, id: string, r)
	local hum = humanoVivo(player)
	if not hum then return end
	if Util.inv(player, id) < 1 then return msg(player, "Voce nao tem " .. r.nome .. ".", false) end
	Util.addInv(player, id, -1)
	if r.fome then player:SetAttribute("Hunger", math.min(100, (player:GetAttribute("Hunger") or 100) + r.fome)) end
	if r.sede then player:SetAttribute("Thirst", math.min(100, (player:GetAttribute("Thirst") or 100) + r.sede)) end
	player:SetAttribute("Buff_" .. r.slot, id)
	player:SetAttribute("BuffFim_" .. r.slot, workspace:GetServerTimeNow() + r.dur)
	msg(player, r.nome .. ": " .. r.desc, true)
end

local ultimo: { [Player]: number } = {}
pedido.OnServerEvent:Connect(function(player, acao, id)
	if typeof(id) ~= "string" then return end
	local r = Dados.RECEITAS[id]
	if not r then return end
	local agora = os.clock()
	if agora - (ultimo[player] or 0) < 0.4 then return end
	ultimo[player] = agora
	if acao == "cozinhar" then
		cozinhar(player, id, r)
	elseif acao == "usar" then
		usar(player, id, r)
	end
end)

-- efeito "vida": pulso a cada 2 s
task.spawn(function()
	while true do
		task.wait(2)
		for _, player in Players:GetPlayers() do
			local cura = Dados.valor(player, "vida", workspace:GetServerTimeNow())
			local hum = cura > 0 and humanoVivo(player)
			if hum then hum.Health = math.min(hum.MaxHealth, hum.Health + cura) end
		end
	end
end)

local function entrou(player: Player)
	player.CharacterAdded:Connect(function() -- morreu: efeitos acabam
		for _, slot in Dados.SLOTS do
			player:SetAttribute("Buff_" .. slot, nil)
			player:SetAttribute("BuffFim_" .. slot, nil)
		end
	end)
	local pg = player:WaitForChild("PlayerGui")
	if not pg:FindFirstChild("CozinhaCliente") then
		local c = ReplicatedStorage.Shared.Systems:WaitForChild("CozinhaCliente"):Clone()
		c.Enabled = true
		c.Parent = pg
	end
end

Players.PlayerAdded:Connect(entrou)
for _, p in Players:GetPlayers() do task.spawn(entrou, p) end
Players.PlayerRemoving:Connect(function(p) ultimo[p] = nil end)
