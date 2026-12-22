-- QG-012 descoberta e progressao por dados: Mesa de Campo (analisar material -> receita + Conhecimento),
-- armas por tipo, cartas de criatura (fraquezas/drops) e adaptacoes ganhas jogando. Nomes proprios. Sem ID de monetizacao.
local D = {}

-- ===== Mesa de Campo: material novo -> Conhecimento (moeda) e, as vezes, libera receita =====
-- analisar gasta 1 amostra do material e so vale uma vez por material.
D.MATERIAIS = {
	graveto = { nome = "Graveto", icone = "🪵", k = 2 },
	fibra = { nome = "Fibra", icone = "🌿", k = 2, libera = "arco_fibra" },
	folha = { nome = "Folha", icone = "🍃", k = 2 },
	seiva = { nome = "Seiva", icone = "🍯", k = 3, libera = "escudo_casca" },
	pedra = { nome = "Pedra", icone = "⛰️", k = 4, libera = "martelo_pedra" },
	petala = { nome = "Petala", icone = "🌸", k = 4 },
	areia = { nome = "Areia", icone = "🏖️", k = 5 },
	alga = { nome = "Alga", icone = "🌊", k = 5, libera = "mascara_mergulho" }, -- QG-018
	vidro = { nome = "Vidro", icone = "🔷", k = 6, libera = "faca_vidro" },
	quitina = { nome = "Quitina", icone = "🛡️", k = 8, libera = "lanca_quitina" },
	brasa = { nome = "Brasa", icone = "🔥", k = 8, libera = "armadura_quitina" },
	carne_crua = { nome = "Carne Crua", icone = "🥩", k = 5 },
	-- QG-017 capitulo 3: recursos de tier e drops do Louva-a-Deus
	pedra_dura = { nome = "Pedra Dura", icone = "💎", k = 6, libera = "machado_dura" },
	caule_grosso = { nome = "Caule Grosso", icone = "🎋", k = 6 },
	carapaca_louva = { nome = "Carapaca de Louva", icone = "🪲", k = 10, libera = "armadura_louva" },
	lamina_louva = { nome = "Lamina de Louva", icone = "🗡️", k = 12, libera = "foice_louva" },
	-- QG-018 capitulo 4: perola do leito da Poca
	perola_orvalho = { nome = "Perola de Orvalho", icone = "🫧", k = 9, libera = "traje_mergulho" },
}
D.ORDEM_MATERIAIS = { "graveto", "fibra", "folha", "seiva", "pedra", "petala", "areia", "alga", "vidro", "quitina", "brasa", "carne_crua", "pedra_dura", "caule_grosso", "carapaca_louva", "lamina_louva", "perola_orvalho" }

-- itens que existem so por esse sistema (nome de exibicao)
D.NOMES_EXTRA = { carne_crua = "Carne Crua", carne_cozida = "Carne Assada", escama_telha = "Escama de Telha", flecha = "Flecha", engrenagem_mestra = "Engrenagem Mestra" }

-- ===== Receitas da Mesa (liberadas ao analisar o material). Criar gasta itens + Conhecimento =====
-- Cada uma vira o atributo Has_<id> e a ferramenta de mesmo nome (Descobertas.server cria).
D.RECEITAS = {
	martelo_pedra = { nome = "Martelo de Pedra", icone = "🔨", custo = { pedra = 4, graveto = 2, fibra = 2 }, k = 3,
		desc = "Quebra Rochas Grandes. Dano 16, bom contra carapaca." },
	faca_vidro = { nome = "Faca de Vidro", icone = "🔪", custo = { vidro = 2, fibra = 2, graveto = 1 }, k = 3,
		desc = "Corta grama e bichos moles. Dano 14." },
	lanca_quitina = { nome = "Lanca de Quitina", icone = "🔱", custo = { quitina = 3, graveto = 2, fibra = 3 }, k = 5,
		desc = "Perfura couro e casca. Dano 17." },
}
-- QG-017 tiers (shared/data/Tiers.luau): `requer` = Has_<id> que o jogador precisa ter (tier anterior). Armaduras e arco
-- nao sao Tool de melee; Armas.server cria a Tool do arco/escudo/machado/foice e veste a armadura.
D.RECEITAS.arco_fibra = { nome = "Arco de Fibra", icone = "🏹", custo = { fibra = 6, graveto = 3, seiva = 2 }, k = 4, requer = { "lanca_fibra" },
	desc = "Tier 2. Mira no mouse, atira de longe (tecla N fabrica 6 flechas). Perfuracao 15." }
D.RECEITAS.escudo_casca = { nome = "Escudo de Casca", icone = "🛡️", custo = { quitina = 4, fibra = 3, graveto = 2 }, k = 5, requer = { "armadura_folha" },
	desc = "Tier 2. Segure botao direito ou R: bloqueia. Nos 0.5 s apos levantar, bloqueio PERFEITO atordoa o bicho." }
D.RECEITAS.armadura_quitina = { nome = "Armadura de Quitina", icone = "🦺", custo = { quitina = 8, fibra = 5, vidro = 2 }, k = 6, requer = { "armadura_folha" },
	desc = "Tier 2. Dano -67%, estamina volta mais rapido e os espinhos da Horta nao ferem." }
D.RECEITAS.machado_dura = { nome = "Machado de Pedra Dura", icone = "🪓", custo = { pedra_dura = 5, quitina = 3, graveto = 2, fibra = 2 }, k = 8, requer = { "martelo_pedra" },
	desc = "Tier 3. Corta Caule Grosso e grama. Dano 24." }
D.RECEITAS.armadura_louva = { nome = "Armadura do Louva", icone = "🪲", custo = { carapaca_louva = 3, caule_grosso = 3, quitina = 4 }, k = 10, requer = { "armadura_quitina" },
	desc = "Tier 3. Dano -73%, aparar atordoa 1.5 s a mais." }
D.RECEITAS.foice_louva = { nome = "Foice do Louva", icone = "🌙", custo = { lamina_louva = 1, caule_grosso = 4, pedra_dura = 4, quitina = 4 }, k = 12, requer = { "machado_dura" },
	desc = "Tier 4. Corte 30, corta grama. Feita da lamina do chefe." }
-- QG-018 mergulho (Tiers.MERGULHO tem o folego): so atributo Has_<id>, sem Tool
D.RECEITAS.mascara_mergulho = { nome = "Mascara de Mergulho", icone = "🤿", custo = { alga = 6, fibra = 4, seiva = 2, quitina = 2 }, k = 6, requer = { "armadura_quitina" },
	desc = "Tier 2. Folego debaixo d'agua 20 s -> 35 s. Segura bolha de alga no rosto." }
D.RECEITAS.traje_mergulho = { nome = "Traje de Perola", icone = "🫧", custo = { perola_orvalho = 4, alga = 6, caule_grosso = 3, quitina = 4 }, k = 10, requer = { "mascara_mergulho", "machado_dura" },
	desc = "Tier 3. Folego debaixo d'agua 20 s -> 55 s. Bolhas de perola respiram por voce." }
D.ORDEM_RECEITAS = { "martelo_pedra", "faca_vidro", "lanca_quitina", "arco_fibra", "escudo_casca", "armadura_quitina", "machado_dura", "armadura_louva", "foice_louva", "mascara_mergulho", "traje_mergulho" }

-- ===== Armas por tipo (chave = nome da Tool). tipo: corte | perfuracao | impacto =====
D.TIPOS = { corte = "Corte", perfuracao = "Perfuracao", impacto = "Impacto" }
D.ARMAS = {
	["Machado de Pedra"] = { id = "machado_pedra", tipo = "corte", dano = 18, corta = true },
	["Lanca de Fibra"] = { id = "lanca_fibra", tipo = "perfuracao", dano = 12 },
	["Martelo de Pedra"] = { id = "martelo_pedra", tipo = "impacto", dano = 16, quebra = true },
	["Faca de Vidro"] = { id = "faca_vidro", tipo = "corte", dano = 14, corta = true },
	["Lanca de Quitina"] = { id = "lanca_quitina", tipo = "perfuracao", dano = 17 },
	["Machado de Pedra Dura"] = { id = "machado_dura", tipo = "corte", dano = 24, corta = true }, -- QG-017 tier 3
	["Foice do Louva"] = { id = "foice_louva", tipo = "corte", dano = 30, corta = true }, -- QG-017 tier 4
}
D.MULT_FRAQUEZA = 1.5
D.MULT_RESISTE = 0.7

-- ===== Cartas de criatura (chave = variante em Combat.server). Revelada ao escanear (tecla T) =====
-- fraco/resiste: tipos de arma. drops: texto (Combat entrega de fato). K_ESCANEAR: Conhecimento na 1a carta.
D.K_ESCANEAR = 6
D.CRIATURAS = {
	operaria = { nome = "Formiga Operaria", hp = 45, comportamento = "Neutra. Se uma for atacada, o enxame todo defende.", fraco = { "corte" }, resiste = {}, drops = { "Quitina x2", "Fibra x1" } },
	lagarta = { nome = "Lagarta Verde", hp = 60, comportamento = "Hostil. Corpo mole, lenta.", fraco = { "corte" }, resiste = { "impacto" }, drops = { "Petala x2", "Fibra x1", "Carne Crua x1" } },
	sapo = { nome = "Sapo do Brejo", hp = 140, comportamento = "Emboscada. Fica parado e salta em quem chega perto.", fraco = { "perfuracao" }, resiste = { "corte" }, drops = { "Alga x2", "Fibra x1" } },
	vespa = { nome = "Vespa", hp = 80, comportamento = "Patrulha a churrasqueira e ataca quem entra.", fraco = { "impacto" }, resiste = { "perfuracao" }, drops = { "Brasa x2", "Fibra x1" } },
	soldado = { nome = "Formiga Soldado", hp = 95, comportamento = "Hostil. Carapaca grossa, mordida forte.", fraco = { "impacto" }, resiste = { "corte" }, drops = { "Quitina x2", "Fibra x1" } },
	vermelha = { nome = "Formiga Vermelha", hp = 65, comportamento = "Hostil e rapida.", fraco = { "perfuracao" }, resiste = {}, drops = { "Quitina x2", "Fibra x1" } },
	saqueadora = { nome = "Formiga Saqueadora", hp = 70, comportamento = "Ronda bases a noite. A fogueira afasta.", fraco = { "corte" }, resiste = { "impacto" }, drops = { "Quitina x2", "Fibra x1" } },
	joaninha = { nome = "Joaninha", hp = 70, comportamento = "Inofensiva. Foge quando alguem chega perto.", fraco = { "impacto" }, resiste = { "perfuracao" }, drops = { "Seiva x2", "Fibra x1" } },
	grilo = { nome = "Grilo Sossegado", hp = 50, comportamento = "Inofensivo. Salta para longe ao ver voce.", fraco = { "corte" }, resiste = {}, drops = { "Carne Crua x1-2", "Fibra x1" } },
	tatuzinho = { nome = "Tatuzinho de Jardim", hp = 90, comportamento = "Inofensivo. Foge devagar e se protege.", fraco = { "perfuracao" }, resiste = { "corte" }, drops = { "Carne Crua x2-3", "Quitina x2", "Fibra x1" } },
}
-- QG-013: mini-boss da varanda (Capitulo2.server). Fraqueza/resistencia valem no golpe do jogador.
D.CRIATURAS.lagartixa = { nome = "Telhadeira", hp = 650, comportamento = "Mini-boss da varanda. Cada golpe brilha antes de acertar. Solta o rabo ao ficar irritada e fica atordoada.", fraco = { "impacto" }, resiste = { "perfuracao" }, drops = { "Quitina x6", "Vidro x4", "Escama de Telha (1a vez)" } }
-- QG-017: lagarta brava do Canteiro Selvagem e o chefe da Horta
D.CRIATURAS.lagarta_brava = { nome = "Lagarta Brava", hp = 120, comportamento = "Hostil. Vive no Canteiro Selvagem, mais forte e rapida que a lagarta comum.", fraco = { "corte" }, resiste = { "impacto" }, drops = { "Petala x2", "Fibra x1", "Carne Crua x2" } }
D.CRIATURAS.louva = { nome = "Louva-a-Deus", hp = 1400, comportamento = "Chefe da Horta. Foices em cone, investida em linha, some e ressurge sobre voce, ciclone na fase final. Cabeca exposta apos errar a investida.", fraco = { "perfuracao" }, resiste = { "corte" }, drops = { "Quitina x8", "Seiva x4", "Petala x4", "Carapaca de Louva x1", "Lamina de Louva x2 (1a vez)" } }
-- QG-018: Pantanal da Poca
D.CRIATURAS.girino = { nome = "Girino", hp = 55, comportamento = "Nada em bando na Poca e morde quem mergulha: cada mordida rouba ar.", fraco = { "perfuracao" }, resiste = { "impacto" }, drops = { "Alga x2", "Carne Crua x1" } }
D.CRIATURAS.barata_agua = { nome = "Barata-d'agua", hp = 110, comportamento = "Patrulha a margem sobre a agua e ataca forte. Carapaca lisa de poca.", fraco = { "impacto" }, resiste = { "corte" }, drops = { "Quitina x2", "Perola de Orvalho (chance)", "Carne Crua x2" } }
D.CRIATURAS.rei_sapo = { nome = "Rei Sapo Cururu", hp = 2200, comportamento = "Chefe da Poca. Lingua em linha, salto com marca no chao, chuva de bolhas e coaxo em onda. Errar o salto expoe a barriga.", fraco = { "corte" }, resiste = { "impacto" }, drops = { "Alga x6", "Quitina x6", "Perola de Orvalho x1", "Carne Crua x3", "Engrenagem Mestra (1a vez, na Toca Submersa)" } }
D.ORDEM_CRIATURAS = { "operaria", "lagarta", "lagarta_brava", "sapo", "vespa", "soldado", "vermelha", "saqueadora", "joaninha", "grilo", "tatuzinho", "lagartixa", "louva", "girino", "barata_agua", "rei_sapo" }

-- ===== Adaptacoes: ganhas jogando, equipadas em slots (2 + 1 comprado com Conhecimento) =====
-- prog = atributo do jogador (contado por Combat/Descobertas), meta = quanto precisa. efeito: texto; os numeros ficam nos sistemas.
D.SLOTS_BASE = 2
D.SLOT_EXTRA_K = 40
D.ADAPTACOES = {
	casco = { nome = "Casco de Reflexo", icone = "🛡️", prog = "Prog_bloqueio", meta = 10, como = "Bloqueie (aparar) 10 golpes",
		efeito = "Dano recebido -15%." },
	folego = { nome = "Folego de Corredor", icone = "💨", prog = "Prog_corrida", meta = 2500, como = "Corra 2500 studs",
		efeito = "Estamina volta mais rapido e a esquiva custa menos." },
	faro = { nome = "Faro de Cacador", icone = "👃", prog = "Prog_caca", meta = 8, como = "Cace 8 bichos",
		efeito = "Mais carne por presa e fraquezas doem mais." },
	garra = { nome = "Garra Certeira", icone = "🎯", prog = "Prog_fraqueza", meta = 12, como = "Acerte 12 fraquezas",
		efeito = "Seu dano sobe 10%." },
}
D.ORDEM_ADAPTACOES = { "casco", "folego", "faro", "garra" }

-- numeros usados pelos sistemas
D.EFEITOS = { casco_reducao = 0.85, folego_regen = 4, folego_esquiva = 22, faro_mult_fraqueza = 1.7, faro_carne = 1, garra_dano = 1.1 }

-- ===== comida =====
D.COMIDA = {
	crua = { item = "carne_crua", fome = 12, vida = -8, msg = "Carne crua... voce passa mal (-8 vida)." },
	cozida = { item = "carne_cozida", fome = 50, vida = 12, msg = "Carne assada! +50 fome e +12 vida." },
}

return D
