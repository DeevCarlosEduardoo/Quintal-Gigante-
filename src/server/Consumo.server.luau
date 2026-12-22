-- QG-010: espalha orvalho (sede) e seiva comestivel (fome) pelo quintal. Posicoes seguem Biomas.luau.
-- Orvalho perto do spawn e das trilhas (sempre ha agua a mao); seiva em plantas e na raiz da mangueira.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(ReplicatedStorage.Shared.Systems.Util)
local Consumo = require(ReplicatedStorage.Shared.Systems.Consumo)
local Biomas = require(ReplicatedStorage.Shared.Data.Biomas)
local B = Biomas.porId

local pasta = Instance.new("Folder")
pasta.Name = "Consumiveis"
pasta.Parent = workspace

local ORVALHO = {
	{ 34, -26 }, { -38, 30 }, { 8, 62 }, { -70, -40 }, { 80, -20 }, -- Grama Alta (perto do spawn)
	{ B.Horta.x + 30, B.Horta.z + 20 }, { B.Horta.x - 50, B.Horta.z - 30 },
	{ B.Pantanal.x + 70, B.Pantanal.z - 40 }, { B.Pantanal.x - 30, B.Pantanal.z + 70 },
	{ B.Raiz.x + 70, B.Raiz.z + 60 }, { B.Raiz.x - 90, B.Raiz.z - 30 },
	{ B.Areal.x - 70, B.Areal.z + 20 },
	{ B.Churrasqueira.x - 60, B.Churrasqueira.z - 70 },
	{ B.Calcada.x + 30, B.Calcada.z - 40 },
	{ 150, 110 }, { -140, 200 }, { 20, 300 },
}
local SEIVA = {
	{ -22, -34 }, { 52, 40 }, { -60, 74 }, -- Grama Alta
	{ B.Horta.x + 60, B.Horta.z - 10 },
	{ B.Raiz.x + 40, B.Raiz.z - 80 }, { B.Raiz.x - 60, B.Raiz.z + 50 }, { B.Raiz.x + 110, B.Raiz.z + 10 },
	{ B.Pantanal.x + 10, B.Pantanal.z + 110 },
	{ 190, 300 }, { -200, 40 },
}

task.spawn(function()
	local quintal = workspace:WaitForChild("Quintal", 30)
	if quintal then quintal:WaitForChild("LataInterior", 60) end
	task.wait(2)
	local n = 0
	for _, p in ORVALHO do
		local y = Util.chao(p[1], p[2])
		if y > -3 then -- ignora leito de poca/rachadura
			Consumo.orvalho(pasta, Vector3.new(p[1], y, p[2]))
			n += 1
		end
	end
	for _, p in SEIVA do
		local y = Util.chao(p[1], p[2])
		if y > -3 then
			Consumo.seiva(pasta, Vector3.new(p[1], y, p[2]))
			n += 1
		end
	end
	print("[Quintal] consumiveis: " .. n .. " pontos (orvalho/seiva)")
end)
