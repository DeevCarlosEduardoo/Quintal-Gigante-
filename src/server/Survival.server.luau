-- Fome, sede e ciclo dia/noite.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Cozinha = require(game:GetService("ReplicatedStorage").Shared.Data.Cozinha)
Players.PlayerAdded:Connect(function(player)
	player:SetAttribute("Hunger", 100)
	player:SetAttribute("Thirst", 100)
	task.spawn(function()
		-- QG-015 balanceamento inicial: sede cai 1,5/tick em media (2 e 1 alternados; antes 2 fixo: seca em ~8 min,
		-- agora ~11 min) e o dano por fome/sede caiu 2 -> 1 por tick (de 20 s de vida/min para 10). Fome igual (1/tick).
		local tick = 0
		while player.Parent do
			task.wait(10)
			tick += 1
			if tick <= 12 then continue end -- QG-024: 2 min sem gastar fome/sede para aprender o basico
			-- QG-026: pratos/bebidas podem segurar a fome ou a sede por um tempo
			local agora = workspace:GetServerTimeNow()
			local gastoFome = Cozinha.valor(player, "saciado", agora) > 0 and 0 or 1
			local gastoSede = Cozinha.valor(player, "hidratado", agora) > 0 and 0 or (tick % 2 == 0 and 2 or 1)
			local h = math.max(0, (player:GetAttribute("Hunger") or 100) - gastoFome)
			local t = math.max(0, (player:GetAttribute("Thirst") or 100) - gastoSede)
			player:SetAttribute("Hunger", h)
			player:SetAttribute("Thirst", t)
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 and (h == 0 or t == 0) then hum:TakeDamage(1) end
		end
	end)
end)
-- QG-007: o ciclo comecava as 10h e apagava o fim de tarde do mundo (16.3h). Agora comeca no fim
-- de tarde e passa devagar pela hora dourada (16.3h-18h ~ 6,5 min); resto do ciclo no ritmo antigo.
local INICIO = 16.3
task.spawn(function()
	Lighting.ClockTime = INICIO
	while true do
		task.wait(5)
		local t = Lighting.ClockTime
		local passo = (t >= 15.5 and t < 18) and 0.022 or 0.045
		-- QG-010: madrugada fechada passa mais rapido (noite perigosa dura ~8 min, nao ~16)
		if t >= 21 or t < 4.5 then passo = 0.09 end
		Lighting.ClockTime = (t + passo) % 24
	end
end)
