-- Missoes-tutorial guiadas: cada passo ensina uma mecanica e libera o proximo perigo.
-- QG-024: `g` = o que falta / onde ir (Guia.luau).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SaveService = require(script.Parent.SaveService)
local Guia = require(script.Parent.Guia)
local Biomas = require(ReplicatedStorage.Shared.Data.Biomas)

local FORMIGAS = { "operaria", "vermelha" }
local function formigas(n) return { kill = { { "Kills_formiga", n, "Formigas", FORMIGAS } } } end
local function seta(falta) return { falta = falta, onde = "Siga a seta dourada" } end
local MARCO = seta("Registrar o marco com E")

local STEPS = {
	{ text = "Pegue 2 Pedrinhas no chao", g = { itens = { { "pedra", 2 } } }, check = function(p) return (p:GetAttribute("Inv_pedra") or 0) >= 2 or p:GetAttribute("Has_machado_pedra") end },
	{ text = "Pegue 2 Gravetos", g = { itens = { { "graveto", 2 } } }, check = function(p) return (p:GetAttribute("Inv_graveto") or 0) >= 2 or p:GetAttribute("Has_machado_pedra") end },
	{ text = "Abra o CRAFT (C) e faca o Machado de Pedra", g = { craft = "machado_pedra" }, check = function(p) return p:GetAttribute("Has_machado_pedra") end },
	{ text = "Com o machado, corte grama e junte 3 Fibras", g = { itens = { { "fibra", 3 } } }, check = function(p) return (p:GetAttribute("Inv_fibra") or 0) >= 3 or p:GetAttribute("Has_lanca_fibra") end },
	{ text = "Faca a Lanca de Fibra, sua primeira arma", g = { craft = "lanca_fibra" }, check = function(p) return p:GetAttribute("Has_lanca_fibra") end },
	{ text = "Corte 6 Folhas e junte 4 Fibras", g = { itens = { { "folha", 6 }, { "fibra", 4 } } }, check = function(p) return (p:GetAttribute("Inv_folha") or 0) >= 6 and (p:GetAttribute("Inv_fibra") or 0) >= 4 or p:GetAttribute("Has_armadura_folha") end },
	{ text = "Faca a Armadura de Folha", g = { craft = "armadura_folha" }, check = function(p) return p:GetAttribute("Has_armadura_folha") end },
	{ text = "Agora sim: derrote 1 Formiga Operaria", g = formigas(1), check = function(p) return (p:GetAttribute("Kills_formiga") or 0) >= 1 end },
	{ text = "Explore a Lata Gigante e entre nela", g = { pos = Vector3.new(95, 3, 40), nome = "Lata Gigante", falta = "Entrar na lata", onde = "Siga a seta: Lata Gigante" }, check = function(p) return p:GetAttribute("Visited_lata") end },
	{ text = "Faca a Mesa de Campo e estude o quintal", g = { craft = "mesa_campo" }, check = function(p) return p:GetAttribute("Has_mesa_campo") end },
	{ text = "Junte gravetos e pedras e faca o Kit Fogueira", g = { craft = "fogueira" }, check = function(p) return p:GetAttribute("Has_fogueira") end },
	{ text = "Capitulo 2: suba no Chinelo Gigante", g = { pos = Vector3.new(0, 8, -120), nome = "Chinelo Gigante", falta = "Subir no chinelo", onde = "Siga a seta e pule em cima da sola" }, check = function(p) return p:GetAttribute("Visited_chinelo") end },
	{ text = "Derrote 3 Formigas Operarias", g = formigas(3), check = function(p) return (p:GetAttribute("Kills_formiga") or 0) >= 3 end },
	{ text = "Junte 4 Quitinas para o proximo equipamento", g = { itens = { { "quitina", 4 } } }, check = function(p) return (p:GetAttribute("Inv_quitina") or 0) >= 4 end },
	{ text = "Explore a Calcada Quente", g = { lugar = "Calcada" }, check = function(p) return p:GetAttribute("Biome") == "Calcada Quente" end },
	{ text = "Colete 3 Vidros na calcada", g = { itens = { { "vidro", 3 } } }, check = function(p) return (p:GetAttribute("Inv_vidro") or 0) >= 3 end },
	{ text = "Explore a Horta Florida", g = { lugar = "Horta" }, check = function(p) return p:GetAttribute("Biome") == "Horta Florida" end },
	{ text = "Derrote 1 Lagarta Verde", g = { kill = { { "Kills_lagarta", 1, "Lagarta Verde", { "lagarta" } } } }, check = function(p) return (p:GetAttribute("Kills_lagarta") or 0) >= 1 end },
	{ text = "Explore o Pantanal da Poca", g = { lugar = "Pantanal" }, check = function(p) return p:GetAttribute("Biome") == "Pantanal da Poca" end },
	{ text = "Sobreviva a uma noite no quintal", g = { noite = true, onde = "Fogueira espanta os bichos. Fique longe dos hostis" }, check = function(p) return p:GetAttribute("SurvivedNight") end },
	-- QG-013 capitulo 2 (marcos e mini-boss em Capitulo2.server; a seta do HUD aponta o proximo alvo)
	{ text = "Capitulo 2: registre o Pote Rachado, na Horta Florida", g = MARCO, check = function(p) return p:GetAttribute("Cap2_Marco_pote") end },
	{ text = "Registre a Poca do Espelho, no Pantanal da Poca", g = MARCO, check = function(p) return p:GetAttribute("Cap2_Marco_espelho") end },
	{ text = "Registre o Tronco do Relogio, na Raiz da Mangueira", g = MARCO, check = function(p) return p:GetAttribute("Cap2_Marco_relogio") end },
	{ text = "Registre o Ralo Quente, na Calcada Quente", g = MARCO, check = function(p) return p:GetAttribute("Cap2_Marco_ralo") end },
	{ text = "Suba a varanda, chame a Telhadeira no ninho e derrote-a", g = seta("Derrotar a Telhadeira"), check = function(p) return p:GetAttribute("Cap2_ChefeDerrotado") end },
	-- QG-017 capitulo 3 (Capitulo3.server: Canteiro, marco, Louva-a-Deus; Armas.server: arco/escudo/tiers). Receitas: Caderno de Campo (M)
	{ text = "Capitulo 3: faca o Martelo de Pedra (analise Pedra na Mesa, tecla M). Tier 2", g = { craft = "martelo_pedra" }, check = function(p) return p:GetAttribute("Has_martelo_pedra") end },
	{ text = "Quebre Pedra Dura (so Tier 2+): junte 3. Procure na Calcada, no Areal e na Horta", g = { itens = { { "pedra_dura", 3 } } }, check = function(p) return (p:GetAttribute("Inv_pedra_dura") or 0) >= 3 end },
	{ text = "Faca o Arco de Fibra (M) e fabrique flechas com N", g = { craft = "arco_fibra", itens = { { "flecha", 6 } } }, check = function(p) return p:GetAttribute("Has_arco_fibra") and (p:GetAttribute("Inv_flecha") or 0) >= 6 end },
	{ text = "Faca o Escudo de Casca (M). Segure botao direito ou R: bloqueio perfeito na hora certa", g = { craft = "escudo_casca" }, check = function(p) return p:GetAttribute("Has_escudo_casca") end },
	{ text = "Faca a Armadura de Quitina (M): Tier 2, protege dos espinhos da Horta", g = { craft = "armadura_quitina" }, check = function(p) return p:GetAttribute("Has_armadura_quitina") end },
	{ text = "Entre no Canteiro Selvagem da Horta e registre o Espantalho Torto", g = seta("Registrar o Espantalho com E"), check = function(p) return p:GetAttribute("Cap3_Marco_espantalho") end },
	{ text = "Derrote 3 Lagartas Bravas do Canteiro", g = { kill = { { "Kills_lagarta_brava", 3, "Lagarta Brava", { "lagarta_brava" } } } }, check = function(p) return (p:GetAttribute("Kills_lagarta_brava") or 0) >= 3 end },
	{ text = "Chame o Louva-a-Deus na arena da Horta e derrote-o (flecha e lanca doem)", g = seta("Derrotar o Louva-a-Deus"), check = function(p) return p:GetAttribute("Cap3_ChefeDerrotado") end },
	{ text = "Faca a Armadura do Louva (M): Tier 3. Colete Caule Grosso com o Machado de Pedra Dura", g = { craft = "armadura_louva" }, check = function(p) return p:GetAttribute("Has_armadura_louva") end },
	{ text = "Capitulo 3 completo! A Horta e segura. De noite a agua da Poca brilha: volte ao Pantanal da Poca", g = { lugar = "Pantanal" }, check = function(p) return p:GetAttribute("Biome") == "Pantanal da Poca" end },
	-- QG-018 capitulo 4 Segredos da Poca (Capitulo4.server + Mergulho.luau; a seta do HUD le Cap4Alvo)
	{ text = "Capitulo 4: junte 4 Algas na Poca e analise a Alga na Mesa de Campo (M)", g = { itens = { { "alga", 4 } }, estudar = "alga" }, check = function(p) return p:GetAttribute("Estudado_alga") end },
	{ text = "Faca a Mascara de Mergulho (M): mais folego debaixo d'agua. Cuidado com a barra de ar", g = { craft = "mascara_mergulho" }, check = function(p) return p:GetAttribute("Has_mascara_mergulho") end },
	{ text = "Mergulhe na Poca e fique 10 segundos debaixo d'agua (barra de ar azul). Girinos roubam ar", g = { lugar = "Pantanal", falta = "Ficar 10 s debaixo d'agua" }, check = function(p) return p:GetAttribute("Cap4_Mergulhou") end },
	{ text = "Derrote 3 Girinos e 2 Baratas-d'agua do Brejo Fundo (o lodo verde fere sem Armadura do Louva)", g = { kill = { { "Kills_girino", 3, "Girino", { "girino" } }, { "Kills_barata_agua", 2, "Barata-d'agua", { "barata_agua" } } } }, check = function(p) return (p:GetAttribute("Kills_girino") or 0) >= 3 and (p:GetAttribute("Kills_barata_agua") or 0) >= 2 end },
	{ text = "Junte 4 Perolas de Orvalho: conchas do leito (Tier 3) ou baratas-d'agua. Analise a Perola (M)", g = { itens = { { "perola_orvalho", 4 } }, estudar = "perola_orvalho" }, check = function(p) return p:GetAttribute("Estudado_perola_orvalho") and (p:GetAttribute("Inv_perola_orvalho") or 0) >= 4 or p:GetAttribute("Has_traje_mergulho") end },
	{ text = "Faca o Traje de Perola (M): ate 55 s de ar", g = { craft = "traje_mergulho" }, check = function(p) return p:GetAttribute("Has_traje_mergulho") end },
	{ text = "Mergulhe fundo ate a Toca Submersa e abra o Bau do Fundo (bolhas de ar la dentro)", g = seta("Abrir o Bau do Fundo"), check = function(p) return p:GetAttribute("Cap4_Toca") end },
	{ text = "Chame o Rei Sapo Cururu na Arena do Nenufar e derrote-o (machado e faca cortam sua pele)", g = seta("Derrotar o Rei Sapo"), check = function(p) return p:GetAttribute("Cap4_ChefeDerrotado") end },
	{ text = "Mergulhe na Toca e pegue a Engrenagem Mestra, a primeira peca da Maquina", g = seta("Pegar a Engrenagem Mestra"), check = function(p) return p:GetAttribute("Cap4_Peca") end },
	{ text = "Capitulo 4 completo! A Engrenagem Mestra aponta para o Formigueiro...", g = { onde = "Fim do Ato 1. Explore e faca as tarefas do dia (J)" }, check = function() return false end },
}

-- QG-024: o servidor avisa missao/nivel so quando acontece de verdade (restaurar save nao gera toast)
local feedback = Instance.new("RemoteEvent")
feedback.Name = "Feedback"
feedback.Parent = ReplicatedStorage:WaitForChild("Remotes")
local XP_POR_NIVEL = 100
local function nivelDe(xp: number): number return 1 + xp // XP_POR_NIVEL end

-- XP salvo em data.xp; Nivel e derivado dele
local function ligaXP(player: Player, save: any)
	local salvo = save and type(save.xp) == "number" and save.xp >= 0 and math.floor(save.xp) or 0
	player:SetAttribute("XP", salvo + (player:GetAttribute("XP") or 0))
	local nivel = nivelDe(player:GetAttribute("XP"))
	player:SetAttribute("Nivel", nivel)
	player:GetAttributeChangedSignal("XP"):Connect(function()
		local xp = player:GetAttribute("XP") or 0
		if save then save.xp = xp end
		if nivelDe(xp) > nivel then
			nivel = nivelDe(xp)
			player:SetAttribute("Nivel", nivel)
			feedback:FireClient(player, "nivel", nivel)
		end
	end)
end

local function entrou(player: Player)
	if not player:GetAttribute("QuestStep") then player:SetAttribute("QuestStep", 1) end
	player:SetAttribute("QuestTotal", #STEPS) -- QG-019: HUD le
	task.spawn(function()
		-- restaura o passo do save (QG-024: todos os passos; Capitulo2.server valida cap2.passo e marca Cap2Pronto)
		local t0 = os.clock()
		while not (player:GetAttribute("Cap2Pronto") and player:GetAttribute("Cap3Pronto") and player:GetAttribute("Cap4Pronto")) and player.Parent and os.clock() - t0 < 25 do task.wait(0.25) end
		local save = SaveService.cache[player]
		local c = save and save.cap2
		local c3 = save and save.cap3 -- QG-017: xpPasso evita pagar XP de novo quando os Has_ restaurados cumprem passos antigos de uma vez
		if c and type(c.passo) == "number" and c.passo >= 1 and c.passo <= #STEPS then
			player:SetAttribute("QuestStep", math.max(player:GetAttribute("QuestStep") or 1, math.floor(c.passo)))
		end
		ligaXP(player, save)
		while player.Parent do
			local step = player:GetAttribute("QuestStep") or 1
			local def = STEPS[step]
			if def then
				player:SetAttribute("QuestText", def.text)
				if def.check(player) then
					player:SetAttribute("QuestStep", step + 1)
					if not c3 or step + 1 > (c3.xpPasso or 0) then
						feedback:FireClient(player, "missao", 25)
						player:SetAttribute("XP", (player:GetAttribute("XP") or 0) + 25)
						if c3 then c3.xpPasso = step + 1 end
					end
					if c and (c.passo or 0) < step + 1 then c.passo = step + 1 end
				else
					Guia.atualiza(player, def.g)
				end
			end
			-- visita a lata (95,40)
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root then
				-- QG-024: o bioma so era marcado no cliente (nao replica): passos de explorar nunca concluiam
				local bioma = Biomas.em(root.Position.X, root.Position.Z)
				player:SetAttribute("Biome", bioma and bioma.nome or nil)
				local d = (root.Position - Vector3.new(95, root.Position.Y, 40)).Magnitude
				if d < 24 then player:SetAttribute("Visited_lata", true) end
				-- QG-024: chinelo fica em z=-120 e o topo da sola em y~7 (raiz ~10); o antigo y>14 quase nunca passava
				local dc = (root.Position - Vector3.new(0, root.Position.Y, -120)).Magnitude
				if dc < 62 and root.Position.Y > 8.5 then player:SetAttribute("Visited_chinelo", true) end
				local hora = game:GetService("Lighting").ClockTime
				if hora > 19 or hora < 5 then player:SetAttribute("WasNight", true) end
				if player:GetAttribute("WasNight") and hora > 6 and hora < 18 then player:SetAttribute("SurvivedNight", true) end
			end
			task.wait(0.6)
		end
	end)
end
-- o WaitForChild("Remotes") acima pode ceder: cobre quem entrou antes da conexao
Players.PlayerAdded:Connect(entrou)
for _, p in Players:GetPlayers() do task.spawn(entrou, p) end
