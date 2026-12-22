-- QG-017 defesa e tiers (modulo, so servidor usa): tier do jogador, efeito real das armaduras e resolucao de golpe
-- recebido (aparar E, escudo erguido, bloqueio perfeito). Combat e os chefes chamam daqui: uma regra so.
-- Estado do escudo vive em atributos do jogador (EscudoUp = os.clock() de quando levantou), escritos so pelo servidor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Tiers = require(ReplicatedStorage.Shared.Data.Tiers)
local Desgaste = require(ReplicatedStorage.Shared.Systems.Desgaste)
local Cozinha = require(ReplicatedStorage.Shared.Data.Cozinha)

local D = {}

function D.tierFerramenta(player: Player): number
	local melhor = 0
	for id, t in Tiers.FERRAMENTAS do
		if t > melhor and player:GetAttribute("Has_" .. id) then melhor = t end
	end
	return melhor
end

-- melhor armadura possuida: id, definicao (nil, nil se nenhuma)
function D.armadura(player: Player): (string?, any)
	local id, def = nil, nil
	for aid, a in Tiers.ARMADURAS do
		if player:GetAttribute("Has_" .. aid) and (not def or a.tier > def.tier) then id, def = aid, a end
	end
	return id, def
end

function D.tierArmadura(player: Player): number
	local _, a = D.armadura(player)
	return a and a.tier or 0
end

-- chamar so quando um golpe acerta: QG-025 gasta a armadura (gasta = metade da protecao)
function D.multArmadura(player: Player): number
	-- QG-026: prato de resistencia vale para todo golpe que passa por aqui, com ou sem armadura
	local prato = 1 - Cozinha.valor(player, "resistencia", workspace:GetServerTimeNow())
	local id, a = D.armadura(player)
	if not a then return prato end
	local mult = Desgaste.gastoTotal(player, id) and (1 + a.mult) / 2 or a.mult
	Desgaste.usar(player, id)
	return mult * prato
end

-- estamina extra por ciclo do Combat: armadura + bebida de folego
function D.regenEstamina(player: Player): number
	local _, a = D.armadura(player)
	return (a and a.regen or 0) + Cozinha.valor(player, "folego", workspace:GetServerTimeNow())
end

function D.stunExtra(player: Player): number
	local _, a = D.armadura(player)
	return a and a.stun or 0
end

-- QG-018: lodo toxico do Pantanal (so a Armadura do Louva protege)
function D.imuneLodo(player: Player): boolean
	local _, a = D.armadura(player)
	return a ~= nil and a.lodo == true
end

function D.imuneEspinho(player: Player): boolean
	local _, a = D.armadura(player)
	return a ~= nil and a.espinho == true
end

local function fxRemote(): RemoteEvent?
	local r = ReplicatedStorage:FindFirstChild("Remotes")
	local f = r and r:FindFirstChild("Cap3Fx")
	return f and f:IsA("RemoteEvent") and f or nil
end

function D.fx(player: Player, tipo: string)
	local f = fxRemote()
	if f then f:FireClient(player, tipo) end
end

-- como o golpe que chega agora encontra o jogador: "parry" (E), "perfeito" (escudo na janela), "bloqueio" (escudo erguido) ou nil
function D.avalia(alvo: Player, agora: number, aparavel: boolean?): string?
	if aparavel ~= false and agora < (alvo:GetAttribute("ParryUntil") or 0) then return "parry" end
	local up = alvo:GetAttribute("EscudoUp")
	if typeof(up) ~= "number" then return nil end
	if aparavel ~= false and agora - up <= Tiers.ESCUDO.janela_perfeito then return "perfeito" end
	return "bloqueio"
end

-- recompensa do bloqueio perfeito (progresso de adaptacao, estamina de volta, som/visual no cliente)
function D.perfeito(alvo: Player)
	alvo:SetAttribute("Prog_bloqueio", (alvo:GetAttribute("Prog_bloqueio") or 0) + 1)
	alvo:SetAttribute("Stamina", math.min(100, (alvo:GetAttribute("Stamina") or 0) + Tiers.ESCUDO.perfeito_estamina))
	D.fx(alvo, "perfeito")
end

-- escudo erguido segura o golpe: devolve o multiplicador de dano. Sem estamina o escudo quebra (dano cheio).
function D.bloqueio(alvo: Player): number
	local est = alvo:GetAttribute("Stamina") or 0
	if est < Tiers.ESCUDO.custo_bloqueio then
		alvo:SetAttribute("EscudoUp", nil)
		D.fx(alvo, "quebrou")
		return 1
	end
	alvo:SetAttribute("Stamina", est - Tiers.ESCUDO.custo_bloqueio)
	D.fx(alvo, "bloqueio")
	local gasto = Desgaste.gastoTotal(alvo, "escudo_casca")
	Desgaste.usar(alvo, "escudo_casca")
	return gasto and (1 + Tiers.ESCUDO.mult_bloqueio) / 2 or Tiers.ESCUDO.mult_bloqueio
end

return D
