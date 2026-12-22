-- QG-018 Capitulo 4 por dados: Segredos da Poca (Pantanal). Mergulho com oxigenio, Brejo Fundo (area perigosa),
-- Toca Submersa (recompensa + primeira peca grande da Maquina), girino, barata-d'agua e o chefe Rei Sapo Cururu.
-- Nomes/historia proprios. Sem ID de monetizacao. Servidor valida tudo (Capitulo4.server, Mergulho, ReiSapoCorpo).
local D = {}

D.TITULO = "Capitulo 4: Segredos da Poca"
D.PASSO_INICIO = 36 -- primeiro passo novo em Quests.server (QG-019: era 37, deslocado 1; o 35 e o fim do capitulo 3 que manda ao Pantanal)

-- Historia: a Horta esta segura, mas a agua da Poca brilha de noite. No fundo ha uma toca com a marca da Maquina
-- (a mesma do chinelo). O Rei Sapo Cururu guarda a Engrenagem Mestra, a primeira peca grande para voltar ao tamanho normal.
D.HISTORIA = {
	toca = "Na lama seca da toca, uma marca: uma engrenagem dentro de uma gota. A mesma do Chinelo. Algo foi trazido para ca e escondido no fundo.",
	peca = "A Engrenagem Mestra, grande como uma roda, ainda morna. Os dentes apontam para o Formigueiro. Primeira peca da Maquina!",
}

-- circulos das poças {x, z, raio}. FONTE: src/world/Kit.luau (Kit.POCAS) com Kit.D.Pantanal = (-260,0,20). Se o mapa mudar, atualizar aqui.
D.POCAS = { { -455, 160, 62 }, { -420, 200, 36 }, { -494, 118, 34 } }
D.AGUA_Y = -2 -- superficie (Kit.AGUA_Y)
D.CENTRO = { x = -470, z = 165 } -- centro do bioma Pantanal (Biomas.porId.Pantanal)

function D.naPoca(x: number, z: number, margem: number): boolean
	for _, c in D.POCAS do
		local dx, dz = x - c[1], z - c[2]
		local r = c[3] + margem
		if r > 0 and dx * dx + dz * dz <= r * r then return true end
	end
	return false
end

-- ar: Tiers.MERGULHO tem folego base/equipamento. Aqui: onde ha bolhas de ar (refil) e quanto vale o aviso.
D.AR = {
	profundidade_max = 22, -- abaixo disso (y < AGUA_Y - 22) o jogador nao conta como submerso valido (leito/rachadura)
	bolha_raio = 5, bolha_refil = 14, -- segundos de ar por segundo dentro de uma bolha
	extra_max = 12, -- mordida de girino rouba ate isso de uma vez
	meta_passo = 10, -- segundos submerso para o passo "mergulhe"
}

-- Toca Submersa: perto do centro da maior poça (leito fundo). Entrada voltada para +X.
D.TOCA = { dx = -12, dz = 8, raio = 11, k = 25, alt_pedestal = 1.4,
	bau = { k = 25, itens = { perola_orvalho = 2, alga = 4, quitina = 4 }, msg_prefixo = "Bau do Fundo" } }

-- Brejo Fundo: lodo toxico (area perigosa) em volta da poça grande. So a Armadura do Louva protege.
D.LODO = { quantidade = 9, raio = 7, dano = 5, intervalo = 1, anel_min = 8, anel_max = 46, cor = Color3.fromRGB(150, 170, 40) }

-- nos de recurso do leito (Tiers.RECURSOS: alga_funda T2, perola_orvalho T3)
D.NOS = { conchas = 7, algas = 8, fundo_raio = 0.55 }

-- criaturas da poça (Combat.server tem as VARIANTES; aqui so a manutencao da populacao)
D.GIRINOS = { { 1, 8 }, { 2, 3 }, { 3, 3 } } -- { indice da poça, quantidade }
D.BARATAS = { quantidade = 4, raio_patrulha = 40 } -- na poça 1, orbitando a superficie
D.CRIATURAS = { reaparece = 15, longe = 260, variante_girino = "girino", variante_barata = "barata_agua" }

-- arena do chefe em chao plano na margem (servidor procura), longe d'agua
D.ARENA = { raio = 48, y_padrao = 2, angulos = 24, raios = { 70, 85, 100, 115, 130, 145 } }

D.CHEFE = {
	chave = "rei_sapo",
	nome = "Rei Sapo Cururu",
	titulo = "Rei Sapo Cururu, Soberano da Poca",
	hp = 2200,
	raio_desistir = 140,
	recarga_arena = 360,
	fases = { { ate = 1.0, vel = 1.0, nome = "Coaxo" }, { ate = 0.6, vel = 1.15, nome = "Salto Real" }, { ate = 0.3, vel = 1.35, nome = "Furia da Poca" } },
	muda_atordoa = 3.2, -- ao entrar nas fases 2 e 3 ele infla a gola: atordoado (dano x2)
	-- todo golpe brilha antes de acertar; marca vermelha no chao mostra a area
	lingua = { telegrafo = 0.95, dano = 28, distancia = 46, largura = 7, recarga = 5 }, -- linha reta; aparavel (E/escudo)
	salto = { telegrafo = 1.45, dano = 36, raio = 13, recarga = 7, exposta = 2.0 }, -- cai sobre a marca; errar expoe a barriga
	bolhas = { telegrafo = 1.3, dano = 22, raio = 6.5, quantidade = 5, espalha = 16, recarga = 11 }, -- fase 2+: bolhas explodem nas marcas
	coaxo = { telegrafo = 1.25, dano = 24, raio = 30, recarga = 13 }, -- fase 3: onda em volta dele; afaste-se ou esquive
	parry_atordoa = 2.6,
	fraqueza = { "corte" }, resiste = { "impacto" }, -- machado/faca cortam a pele; martelo afunda na gordura
	min_contribuicao = 0.08,
	premio_primeira = { k = 70, xp = 260, itens = { perola_orvalho = 3, alga = 6 } },
	premio = { itens = { alga = 6, quitina = 6, perola_orvalho = 1, carne_crua = 3 } },
	peca = { id = "engrenagem_mestra", nome = "Engrenagem Mestra", k = 40 },
}

D.NOMES_ITEM = {
	perola_orvalho = "Perola de Orvalho", engrenagem_mestra = "Engrenagem Mestra", alga = "Alga",
}

return D
