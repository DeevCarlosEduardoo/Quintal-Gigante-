-- QG-013 Capitulo 2 por dados: marcos-guia do quintal, mini-boss Telhadeira (a lagartixa da varanda),
-- tarefas diarias (pagam Conhecimento) e regras da mochila de morte. Nomes/historia proprios. Sem ID de monetizacao.
local D = {}

-- ===== historia curta =====
-- A Dona Cida deixou a varanda em reforma. Uma lagartixa velha, a Telhadeira, tomou as telhas soltas como ninho
-- e espanta quem sobe. Quem registrar os 4 marcos do quintal (pistas de onde ela passou) descobre como chama-la.
D.TITULO = "Capitulo 2: A Telhadeira"
D.PASSO_INICIO = 21 -- primeiro passo do capitulo em Quests.server (so salva progresso a partir daqui)

-- ===== marcos-guia (um por bioma-chave; o servidor coloca no chao seco/plano perto do centro) =====
-- bioma = id em Biomas.lista; raios = distancias do centro testadas; k = Conhecimento ao registrar (1x)
D.MARCOS = {
	pote = { nome = "Pote Rachado", bioma = "Horta", raios = { 45, 70, 95 }, cor = Color3.fromRGB(235, 130, 180), k = 6,
		pista = "Um vaso partido com marcas de dedinhos na terra: alguem passou por aqui descendo do telhado." },
	espelho = { nome = "Poca do Espelho", bioma = "Pantanal", raios = { 80, 100, 60 }, cor = Color3.fromRGB(90, 190, 220), k = 6,
		pista = "Pegadas finas ao redor da agua. A bicha vem beber de noite e volta para a varanda." },
	relogio = { nome = "Tronco do Relogio", bioma = "Raiz", raios = { 80, 100, 60 }, cor = Color3.fromRGB(110, 190, 90), k = 6,
		pista = "Um pedaco de rabo seco preso na raiz. Ela perde o rabo quando se assusta, e ele cresce de novo." },
	ralo = { nome = "Ralo Quente", bioma = "Calcada", raios = { 60, 85, 40 }, cor = Color3.fromRGB(240, 170, 80), k = 6,
		pista = "Telhas lascadas empilhadas junto do ralo. O ninho fica no alto, na varanda, entre as telhas soltas." },
}
D.ORDEM_MARCOS = { "pote", "espelho", "relogio", "ralo" }
D.RAIO_REGISTRO = 14 -- distancia maxima para registrar (servidor valida)

-- ===== ninho e mini-boss =====
D.NINHO = { x = -60, z = -350, y_padrao = 51.4, raio = 58 } -- varanda, longe da escada (x -190) e do vaso tombado (x -262)
D.CHEFE = {
	chave = "lagartixa",
	nome = "Telhadeira",
	titulo = "Telhadeira, a Lagartixa da Varanda",
	hp = 650,
	raio_desistir = 130, -- ninguem vivo por perto -> ela volta pro ninho curada
	recarga_ninho = 240, -- s ate poder chama-la de novo apos cair
	-- fases por fracao de vida: (>= x) -> fase. Rabo cai ao entrar nas fases 2 e 3 (atordoa e deixa vulneravel).
	fases = { { ate = 1.0, vel = 1.0, nome = "Calma" }, { ate = 0.6, vel = 1.2, nome = "Irritada" }, { ate = 0.3, vel = 1.4, nome = "Furiosa" } },
	atordoa_rabo = 3.2,
	-- ataques: espera = telegrafo (s). dano base; alcance em studs
	mordida = { telegrafo = 0.75, dano = 22, alcance = 15, recarga = 2.2 },
	bote = { telegrafo = 1.0, dano = 28, distancia = 34, largura = 9, recarga = 4.5 },
	chicote = { telegrafo = 1.15, dano = 24, raio = 17, recarga = 7 }, -- fase 2+
	telhas = { telegrafo = 1.35, dano = 18, raio = 7, quantidade = 5, recarga = 9 }, -- fase 3
	parry_atordoa = 2.5,
	fraqueza = { "impacto" }, resiste = { "perfuracao" },
	-- recompensa: primeira vez paga Conhecimento + item-chave; sempre paga materiais. Quem causar >= 8% da vida recebe.
	min_contribuicao = 0.08,
	premio_primeira = { k = 40, xp = 150, itens = { escama_telha = 1 } },
	premio = { itens = { quitina = 6, vidro = 4, fibra = 5, carne_crua = 2 }, k_repetida = 0 },
}

-- ===== tarefas diarias: 3 por dia (1 de combate, 1 de coleta, 1 de passeio) =====
-- attr: atributo do jogador cujos AUMENTOS contam. bioma: conta ao entrar. Servidor soma, cliente so mostra.
D.DIARIAS = {
	combate = {
		{ id = "cacar", texto = "Cace %d criaturas", attr = "Prog_caca", metas = { 3, 4, 5 }, k = 7 },
		{ id = "fraquezas", texto = "Acerte %d fraquezas de criaturas", attr = "Prog_fraqueza", metas = { 4, 5, 6 }, k = 7 },
		{ id = "aparar", texto = "Apare %d golpes (E na hora certa)", attr = "Prog_bloqueio", metas = { 2, 3 }, k = 8 },
	},
	coleta = {
		{ id = "fibra", texto = "Junte %d Fibras", attr = "Inv_fibra", metas = { 10, 14 }, k = 5 },
		{ id = "pedra", texto = "Junte %d Pedras", attr = "Inv_pedra", metas = { 8, 10 }, k = 5 },
		{ id = "carne", texto = "Cace %d Carnes Cruas", attr = "Inv_carne_crua", metas = { 3, 4 }, k = 6 },
		{ id = "quitina", texto = "Junte %d Quitinas", attr = "Inv_quitina", metas = { 4, 6 }, k = 6 },
	},
	passeio = {
		{ id = "areal", texto = "Visite o Areal do Parque", bioma = "Areal do Parque", metas = { 1 }, k = 6 },
		{ id = "brasa", texto = "Visite a Brasa da Churrasqueira", bioma = "Brasa da Churrasqueira", metas = { 1 }, k = 7 },
		{ id = "horta", texto = "Visite a Horta Florida", bioma = "Horta Florida", metas = { 1 }, k = 5 },
		{ id = "poca", texto = "Visite o Pantanal da Poca", bioma = "Pantanal da Poca", metas = { 1 }, k = 5 },
		{ id = "raiz", texto = "Visite a Raiz da Mangueira", bioma = "Raiz da Mangueira", metas = { 1 }, k = 5 },
		{ id = "calcada", texto = "Visite a Calcada Quente", bioma = "Calcada Quente", metas = { 1 }, k = 5 },
	},
}
D.ORDEM_TIPOS = { "combate", "coleta", "passeio" }
D.BONUS_TODAS_K = 6 -- todas as 3 no dia
D.MAX_DELTA = 80 -- aumento de atributo maior que isso num golpe so e carga de save: nao conta

-- ===== morte: mochila recuperavel =====
D.MORTE = {
	max_dist_recuperar = 16,
	hunger_min = 50, -- ao renascer
	thirst_min = 50,
	y_vazio = -40, -- abaixo disso (queda) a mochila vai para o ultimo ponto seguro
}

-- nomes de itens-chave exibidos no toast (alem de Descobertas.NOMES_EXTRA)
D.NOMES_ITEM = { escama_telha = "Escama de Telha" }

return D
