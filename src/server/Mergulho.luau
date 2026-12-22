-- QG-018 Mergulho: oxigenio da Poca. Modulo do servidor (Capitulo4.server chama iniciar). So o servidor decide:
-- submerso = cabeca abaixo da superficie dentro de uma poça. Ar em segundos (Tiers.MERGULHO.base + melhor equipamento).
-- Atributos do jogador (o cliente Cap4Cliente so le): O2, O2Max, Submerso, O2Aviso, O2Sufoca.
-- Fora d'agua o ar volta rapido; bolhas de ar (dentro da Toca Submersa) enchem o ar; sem ar a vida cai por segundo.
-- Mordida de girino soma O2Golpe (Combat.server); aqui e consumido (limite Capitulo4.AR.extra_max por vez).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tiers = require(ReplicatedStorage.Shared.Data.Tiers)
local Dados = require(ReplicatedStorage.Shared.Data.Capitulo4)

local V3 = Vector3.new
local MG, AR = Tiers.MERGULHO, Dados.AR

local M = {}
M.bolhas = {} :: { Vector3 } -- preenchida por Capitulo4.server ao montar a Toca

local ESTADO: { [Player]: { o2: number, avisou: boolean, sufocou: boolean, acum: number } } = {}

-- folego maximo do jogador: base + o MAIOR bonus entre os equipamentos que ele possui (Has_<id>)
function M.folegoMax(player: Player): number
	local extra = 0
	for id, eq in MG.equipamentos do
		if eq.folego > extra and player:GetAttribute("Has_" .. id) then extra = eq.folego end
	end
	return MG.base + extra
end

local function cabecaDe(player: Player): (Vector3?, Humanoid?)
	if player:GetAttribute("Caido") then return nil, nil end
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local cab = c and c:FindFirstChild("Head")
	if h and cab and cab:IsA("BasePart") and h.Health > 0 then return cab.Position, h end
	return nil, nil
end

local function emBolha(pos: Vector3): boolean
	for _, b in M.bolhas do
		if (pos - b).Magnitude <= AR.bolha_raio then return true end
	end
	return false
end

-- cfg = { estado = { [Player] = data.cap4 (tabela viva) }, msg = function(player, texto, ok, grande), salvar = function(player) }
function M.iniciar(cfg: any)
	Players.PlayerRemoving:Connect(function(p) ESTADO[p] = nil end)
	local ultimo = os.clock()
	while true do
		task.wait(0.25)
		local agora = os.clock()
		local dt = math.min(0.6, agora - ultimo)
		ultimo = agora
		for _, player in Players:GetPlayers() do
			local okJogador, erroJogador = pcall(function() -- QG-019: erro com um jogador nao mata o laco de ar de todos
			local st = ESTADO[player]
			if not st then
				st = { o2 = M.folegoMax(player), avisou = false, sufocou = false, acum = 0 }
				ESTADO[player] = st
			end
			local maxO2 = M.folegoMax(player)
			local pos, hum = cabecaDe(player)
			local submerso = false
			if pos and (pos.X - Dados.CENTRO.x) ^ 2 + (pos.Z - Dados.CENTRO.z) ^ 2 < 260 ^ 2 then
				submerso = Dados.naPoca(pos.X, pos.Z, 1)
					and pos.Y < Dados.AGUA_Y - 0.3 and pos.Y > Dados.AGUA_Y - AR.profundidade_max
			end
			-- equipamento novo ou personagem novo: ar cheio so se estava cheio; limita ao maximo
			if st.o2 > maxO2 then st.o2 = maxO2 end
			if submerso and pos and hum then
				local golpe = math.min(AR.extra_max, player:GetAttribute("O2Golpe") or 0)
				if golpe > 0 then player:SetAttribute("O2Golpe", 0) end
				st.o2 -= dt + golpe
				if emBolha(pos) then st.o2 = math.min(maxO2, st.o2 + (AR.bolha_refil + 1) * dt) end
				-- tempo submerso (persistente) -> passo "mergulhe 10 s"
				local c = cfg.estado[player]
				if c then
					st.acum += dt
					c.mergulho = (c.mergulho or 0) + dt
					if c.mergulho >= AR.meta_passo and not player:GetAttribute("Cap4_Mergulhou") then
						player:SetAttribute("Cap4_Mergulhou", true)
						cfg.msg(player, "Mergulho cumprido! Fique de olho na barra de ar. A Mascara de Mergulho aumenta o folego.", true)
					end
				end
				if st.o2 <= 0 then
					st.o2 = 0
					hum:TakeDamage(MG.dano * dt)
					if not st.sufocou then
						st.sufocou = true
						cfg.msg(player, "SEM AR! Suba a superficie agora ou procure uma bolha de ar.", false, true)
					end
				else
					st.sufocou = false
				end
				if st.o2 <= maxO2 * MG.aviso and not st.avisou then
					st.avisou = true
					cfg.msg(player, "Pouco ar! Suba para respirar.", false, false)
				end
			else
				st.o2 = math.min(maxO2, st.o2 + MG.recupera * dt)
				st.sufocou = false
				if st.o2 > maxO2 * (MG.aviso + 0.2) then st.avisou = false end
				if player:GetAttribute("O2Golpe") then player:SetAttribute("O2Golpe", nil) end
			end
			local arred = math.floor(st.o2 * 10 + 0.5) / 10
			if player:GetAttribute("O2") ~= arred then player:SetAttribute("O2", arred) end
			if player:GetAttribute("O2Max") ~= maxO2 then player:SetAttribute("O2Max", maxO2) end
			if player:GetAttribute("Submerso") ~= submerso then player:SetAttribute("Submerso", submerso) end
			local aviso = submerso and st.o2 <= maxO2 * MG.aviso
			if player:GetAttribute("O2Aviso") ~= aviso then player:SetAttribute("O2Aviso", aviso) end
			-- quem respawna recomeca com ar cheio
			if not pos and st.o2 < maxO2 then st.o2 = maxO2 end
			end)
			if not okJogador then warn("[Quintal] Mergulho: " .. tostring(erroJogador)) end
		end
	end
end

return M
