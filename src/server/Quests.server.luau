-- Missoes-tutorial guiadas: cada passo ensina uma mecanica e libera o proximo perigo.
local Players = game:GetService("Players")
local SaveService = require(script.Parent.SaveService)
local STEPS = {
	{ text = "Pegue 2 Pedrinhas no chao", check = function(p) return (p:GetAttribute("Inv_pedra") or 0) >= 2 end },
	{ text = "Pegue 2 Gravetos", check = function(p) return (p:GetAttribute("Inv_graveto") or 0) >= 2 end },
	{ text = "Abra o CRAFT (C) e faca o Machado de Pedra", check = function(p) return p:GetAttribute("Has_machado_pedra") end },
	{ text = "Com o machado, corte grama e junte 3 Fibras", check = function(p) return (p:GetAttribute("Inv_fibra") or 0) >= 3 end },
	{ text = "Faca a Lanca de Fibra, sua primeira arma", check = function(p) return p:GetAttribute("Has_lanca_fibra") end },
	{ text = "Corte 6 Folhas e junte 4 Fibras", check = function(p) return (p:GetAttribute("Inv_folha") or 0) >= 6 and (p:GetAttribute("Inv_fibra") or 0) >= 4 end },
	{ text = "Faca a Armadura de Folha", check = function(p) return p:GetAttribute("Has_armadura_folha") end },
	{ text = "Agora sim: derrote 1 Formiga Operaria", check = function(p) return (p:GetAttribute("Kills_formiga") or 0) >= 1 end },
	{ text = "Explore a Lata Gigante e entre nela", check = function(p) return p:GetAttribute("Visited_lata") end },
	{ text = "Faca a Mesa de Campo e estude o quintal", check = function(p) return p:GetAttribute("Has_mesa_campo") end },
	{ text = "Junte gravetos e pedras e faca o Kit Fogueira", check = function(p) return p:GetAttribute("Has_fogueira") end },
	{ text = "Capitulo 2: suba no Chinelo Gigante", check = function(p) return p:GetAttribute("Visited_chinelo") end },
	{ text = "Derrote 3 Formigas Operarias", check = function(p) return (p:GetAttribute("Kills_formiga") or 0) >= 3 end },
	{ text = "Junte 4 Quitinas para o proximo equipamento", check = function(p) return (p:GetAttribute("Inv_quitina") or 0) >= 4 end },
	{ text = "Explore a Calcada Quente", check = function(p) return p:GetAttribute("Biome") == "Calcada Quente" end },
	{ text = "Colete 3 Vidros na calcada", check = function(p) return (p:GetAttribute("Inv_vidro") or 0) >= 3 end },
	{ text = "Explore a Horta Florida", check = function(p) return p:GetAttribute("Biome") == "Horta Florida" end },
	{ text = "Derrote 1 Lagarta Verde", check = function(p) return (p:GetAttribute("Kills_lagarta") or 0) >= 1 end },
	{ text = "Explore o Pantanal da Poca", check = function(p) return p:GetAttribute("Biome") == "Pantanal da Poca" end },
	{ text = "Sobreviva a uma noite no quintal", check = function(p) return p:GetAttribute("SurvivedNight") end },
	-- QG-013 capitulo 2 (marcos e mini-boss em Capitulo2.server; a seta do HUD aponta o proximo alvo)
	{ text = "Capitulo 2: registre o Pote Rachado, na Horta Florida", check = function(p) return p:GetAttribute("Cap2_Marco_pote") end },
	{ text = "Registre a Poca do Espelho, no Pantanal da Poca", check = function(p) return p:GetAttribute("Cap2_Marco_espelho") end },
	{ text = "Registre o Tronco do Relogio, na Raiz da Mangueira", check = function(p) return p:GetAttribute("Cap2_Marco_relogio") end },
	{ text = "Registre o Ralo Quente, na Calcada Quente", check = function(p) return p:GetAttribute("Cap2_Marco_ralo") end },
	{ text = "Suba a varanda, chame a Telhadeira no ninho e derrote-a", check = function(p) return p:GetAttribute("Cap2_ChefeDerrotado") end },
	-- QG-017 capitulo 3 (Capitulo3.server: Canteiro, marco, Louva-a-Deus; Armas.server: arco/escudo/tiers). Receitas: Caderno de Campo (M)
	{ text = "Capitulo 3: faca o Martelo de Pedra (analise Pedra na Mesa, tecla M). Tier 2", check = function(p) return p:GetAttribute("Has_martelo_pedra") end },
	{ text = "Quebre Pedra Dura (so Tier 2+): junte 3. Procure na Calcada, no Areal e na Horta", check = function(p) return (p:GetAttribute("Inv_pedra_dura") or 0) >= 3 end },
	{ text = "Faca o Arco de Fibra (M) e fabrique flechas com N", check = function(p) return p:GetAttribute("Has_arco_fibra") and (p:GetAttribute("Inv_flecha") or 0) >= 6 end },
	{ text = "Faca o Escudo de Casca (M). Segure botao direito ou R: bloqueio perfeito na hora certa", check = function(p) return p:GetAttribute("Has_escudo_casca") end },
	{ text = "Faca a Armadura de Quitina (M): Tier 2, protege dos espinhos da Horta", check = function(p) return p:GetAttribute("Has_armadura_quitina") end },
	{ text = "Entre no Canteiro Selvagem da Horta e registre o Espantalho Torto", check = function(p) return p:GetAttribute("Cap3_Marco_espantalho") end },
	{ text = "Derrote 3 Lagartas Bravas do Canteiro", check = function(p) return (p:GetAttribute("Kills_lagarta_brava") or 0) >= 3 end },
	{ text = "Chame o Louva-a-Deus na arena da Horta e derrote-o (flecha e lanca doem)", check = function(p) return p:GetAttribute("Cap3_ChefeDerrotado") end },
	{ text = "Faca a Armadura do Louva (M): Tier 3. Colete Caule Grosso com o Machado de Pedra Dura", check = function(p) return p:GetAttribute("Has_armadura_louva") end },
	{ text = "Capitulo 3 completo! A Horta e segura. De noite a agua da Poca brilha: volte ao Pantanal da Poca", check = function(p) return p:GetAttribute("Biome") == "Pantanal da Poca" end },
	-- QG-018 capitulo 4 Segredos da Poca (Capitulo4.server + Mergulho.luau; a seta do HUD le Cap4Alvo)
	{ text = "Capitulo 4: junte 4 Algas na Poca e analise a Alga na Mesa de Campo (M)", check = function(p) return p:GetAttribute("Estudado_alga") end },
	{ text = "Faca a Mascara de Mergulho (M): mais folego debaixo d'agua. Cuidado com a barra de ar", check = function(p) return p:GetAttribute("Has_mascara_mergulho") end },
	{ text = "Mergulhe na Poca e fique 10 segundos debaixo d'agua (barra de ar azul). Girinos roubam ar", check = function(p) return p:GetAttribute("Cap4_Mergulhou") end },
	{ text = "Derrote 3 Girinos e 2 Baratas-d'agua do Brejo Fundo (o lodo verde fere sem Armadura do Louva)", check = function(p) return (p:GetAttribute("Kills_girino") or 0) >= 3 and (p:GetAttribute("Kills_barata_agua") or 0) >= 2 end },
	{ text = "Junte 4 Perolas de Orvalho: conchas do leito (Tier 3) ou baratas-d'agua. Analise a Perola (M)", check = function(p) return p:GetAttribute("Estudado_perola_orvalho") and (p:GetAttribute("Inv_perola_orvalho") or 0) >= 4 or p:GetAttribute("Has_traje_mergulho") end },
	{ text = "Faca o Traje de Perola (M): ate 55 s de ar", check = function(p) return p:GetAttribute("Has_traje_mergulho") end },
	{ text = "Mergulhe fundo ate a Toca Submersa e abra o Bau do Fundo (bolhas de ar la dentro)", check = function(p) return p:GetAttribute("Cap4_Toca") end },
	{ text = "Chame o Rei Sapo Cururu na Arena do Nenufar e derrote-o (machado e faca cortam sua pele)", check = function(p) return p:GetAttribute("Cap4_ChefeDerrotado") end },
	{ text = "Mergulhe na Toca e pegue a Engrenagem Mestra, a primeira peca da Maquina", check = function(p) return p:GetAttribute("Cap4_Peca") end },
	{ text = "Capitulo 4 completo! A Engrenagem Mestra aponta para o Formigueiro...", check = function() return false end },
}
local PASSO_CAP2 = 21 -- primeiro passo do capitulo 2 (Dados.Capitulo2.PASSO_INICIO); so ele e salvo
Players.PlayerAdded:Connect(function(player)
	if not player:GetAttribute("QuestStep") then player:SetAttribute("QuestStep", 1) end
	player:SetAttribute("QuestTotal", #STEPS) -- QG-019: HUD pode ler (CombatHud ainda mostra /21 fixo)
	task.spawn(function()
		-- QG-013: restaura o passo do capitulo 2 do save (Capitulo2.server marca Cap2Pronto ao carregar)
		local t0 = os.clock()
		while not (player:GetAttribute("Cap2Pronto") and player:GetAttribute("Cap3Pronto") and player:GetAttribute("Cap4Pronto")) and player.Parent and os.clock() - t0 < 25 do task.wait(0.25) end
		local save = SaveService.cache[player]
		local c = save and save.cap2
		local c3 = save and save.cap3 -- QG-017: xpPasso evita pagar XP de novo quando os Has_ restaurados cumprem passos antigos de uma vez
		if c and type(c.passo) == "number" and c.passo >= PASSO_CAP2 and c.passo <= #STEPS then
			player:SetAttribute("QuestStep", math.max(player:GetAttribute("QuestStep") or 1, math.floor(c.passo)))
		end
		while player.Parent do
			local step = player:GetAttribute("QuestStep") or 1
			local def = STEPS[step]
			if def then
				player:SetAttribute("QuestText", def.text)
				if def.check(player) then
					player:SetAttribute("QuestStep", step + 1)
					if not c3 or step + 1 > (c3.xpPasso or 0) then
						player:SetAttribute("XP", (player:GetAttribute("XP") or 0) + 25)
						if c3 then c3.xpPasso = step + 1 end
					end
					if step + 1 >= PASSO_CAP2 and c and (c.passo or 0) < step + 1 then c.passo = step + 1 end
				end
			end
			-- visita a lata (95,40)
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root then
				local d = (root.Position - Vector3.new(95, root.Position.Y, 40)).Magnitude
				if d < 24 then player:SetAttribute("Visited_lata", true) end
				local dc = (root.Position - Vector3.new(0, root.Position.Y, -95)).Magnitude
				if dc < 45 and root.Position.Y > 14 then player:SetAttribute("Visited_chinelo", true) end
				local hora = game:GetService("Lighting").ClockTime
				if hora > 19 or hora < 5 then player:SetAttribute("WasNight", true) end
				if player:GetAttribute("WasNight") and hora > 6 and hora < 18 then player:SetAttribute("SurvivedNight", true) end
			end
			task.wait(0.6)
		end
	end)
end)
