-- QG-025 desgaste (so servidor usa): consome durabilidade, avisa e repara. Dados em shared/data/Reparo.luau.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Reparo = require(ReplicatedStorage.Shared.Data.Reparo)
local Util = require(ReplicatedStorage.Shared.Systems.Util)

local D = {}

local function avisa(player: Player, texto: string)
	Util.avisar(player, texto, 0, 0, "")
end

function D.gastoTotal(player: Player, id: string?): boolean
	return id ~= nil and Reparo.MAX[id] ~= nil and Reparo.gasto(player, id) >= Reparo.MAX[id]
end

function D.usar(player: Player, id: string?)
	local max = id and Reparo.MAX[id]
	if not id or not max or not player:GetAttribute("Has_" .. id) then return end
	local g = Reparo.gasto(player, id)
	if g >= max then return end
	player:SetAttribute("Gasto_" .. id, g + 1)
	if g + 1 == max then
		avisa(player, Reparo.nome(id) .. " esta gasto e ficou mais fraco. Repare no CRAFT (C) ou Caderno (M).")
	elseif g + 1 == math.floor(max * 0.75) then
		avisa(player, Reparo.nome(id) .. " esta desgastando (25% restante).")
	end
end

function D.reparar(player: Player, id: string): boolean
	if not Reparo.MAX[id] or not player:GetAttribute("Has_" .. id) or Reparo.gasto(player, id) <= 0 then return false end
	local custo = Reparo.custo(player, id)
	for item, n in custo do
		if Util.inv(player, item) < n then
			avisa(player, "Falta material para reparar " .. Reparo.nome(id) .. ".")
			return false
		end
	end
	for item, n in custo do Util.addInv(player, item, -n) end
	player:SetAttribute("Gasto_" .. id, 0)
	avisa(player, Reparo.nome(id) .. " reparado!")
	return true
end

return D
