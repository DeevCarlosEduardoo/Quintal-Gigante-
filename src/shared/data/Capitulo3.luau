-- QG-017 Capitulo 3 por dados: Canteiro Selvagem (area perigosa da Horta), marco, arena e chefe Louva-a-Deus.
-- Nomes/historia proprios. Sem ID de monetizacao.
local D = {}

-- Historia: apos expulsar a Telhadeira, a Dona Cida volta a plantar. Algo corta os talos da Horta de noite:
-- um louva-a-deus gigante escondido entre as folhas. O Espantalho Torto marca o limite do canteiro dele.
D.TITULO = "Capitulo 3: O Louva da Horta"
D.PASSO_INICIO = 26 -- primeiro passo do capitulo em Quests.server (QG-019: era 27, deslocado 1 vs STEPS; seta usa +5 marco, +6 canteiro, +7 arena)

D.MARCO = { id = "espantalho", nome = "Espantalho Torto", k = 8, cor = Color3.fromRGB(240, 200, 90), raio_registro = 14,
	pista = "Cortes limpos nos talos, de cima a baixo: foices, nao dentes. O que mora aqui se disfarca de folha." }

-- area perigosa: espinheiros ferem quem nao tem Armadura de Quitina; lagartas bravas rondam
D.CANTEIRO = {
	raio = 58, -- area (para nos de recurso e lagartas)
	espinhos = 14, espinho_raio = 6, espinho_dano = 6, espinho_intervalo = 1,
	lagartas = 4, variante = "lagarta_brava", reaparece = 14, longe = 280, -- some se ninguem a < 280 studs
	marco_ang = math.rad(90), marco_raios = { 60, 80, 45 }, -- onde o servidor procura chao plano (a partir do centro da Horta)
	ang = math.rad(90), raios = { 95, 75, 110 },
	caule_nos = 6, pedra_nos = 3,
}
D.ARENA = { ang = math.rad(180), raios = { 85, 65, 105 }, raio = 52, y_padrao = 4 }

D.CHEFE = {
	chave = "louva",
	nome = "Louva-a-Deus",
	titulo = "Louva-a-Deus, o Cortador da Horta",
	hp = 1400,
	raio_desistir = 125,
	recarga_arena = 300,
	fases = { { ate = 1.0, vel = 1.0, nome = "Camuflado" }, { ate = 0.65, vel = 1.15, nome = "Cacador" }, { ate = 0.3, vel = 1.35, nome = "Frenesi" } },
	muda_atordoa = 3.4, -- ao entrar nas fases 2 e 3 ele troca de casca: atordoado (dano x2)
	-- ataques (telegrafo em s; dano base; alcance em studs). Todo golpe brilha antes de acertar.
	foices = { telegrafo = 0.85, dano = 26, alcance = 24, recarga = 2.6 }, -- corte frontal com os dois bracos: apare (E/escudo) ou recue
	estocada = { telegrafo = 1.05, dano = 32, distancia = 42, largura = 9, recarga = 5.5, exposta = 1.8 }, -- investida em linha; errar expoe a cabeca
	emboscada = { telegrafo = 1.5, dano = 30, raio = 11, recarga = 12 }, -- fase 2+: some e ressurge sobre o alvo (marca no chao)
	ciclone = { telegrafo = 1.35, dano = 24, raio = 26, recarga = 10 }, -- fase 3: gira os bracos; saia do anel ou esquive
	parry_atordoa = 2.8,
	fraqueza = { "perfuracao" }, resiste = { "corte" }, -- flecha/lanca doem; machado e faca escorregam na carapaca
	cabeca = { altura = 11, raio = 7, mult = 1.6 }, -- flecha na cabeca (alta) rende x1.6
	min_contribuicao = 0.08,
	premio_primeira = { k = 60, xp = 220, itens = { lamina_louva = 2, carapaca_louva = 3 } },
	premio = { itens = { quitina = 8, seiva = 4, petala = 4, carne_crua = 3, carapaca_louva = 1 } },
	lagartas_fase = 2, -- chama 2 lagartas bravas ao entrar nas fases 2 e 3
}

D.NOMES_ITEM = {
	pedra_dura = "Pedra Dura", caule_grosso = "Caule Grosso", carapaca_louva = "Carapaca de Louva",
	lamina_louva = "Lamina de Louva", flecha = "Flecha",
}

return D
