-- QG-011 base do jogador: pecas por dados. Custos em itens do inventario (Inv_<item>). Sem ID de monetizacao.
-- tipo "borda" = encaixa na borda de uma fundacao; "topo" = encaixa no teto da fundacao (acima das paredes);
-- "piso" = pousa em cima de uma fundacao; "solo" = fundacao (grade) ; "livre" = chao ou fundacao.
local Base = {}

Base.GRADE = 12 -- lado da fundacao (studs); grade global alinhada em multiplos de 12
Base.ALTURA_PAREDE = 8
Base.MAX_POR_JOGADOR = 90
Base.MAX_TOTAL = 360
Base.ALCANCE = 70 -- distancia maxima entre jogador e ponto de construcao (servidor valida com folga)
Base.SPAWN_LIVRE = 32 -- raio sem construcao em volta da tampinha (kit inicial)
Base.REEMBOLSO = 0.7

-- ordem do menu
Base.ORDEM = { "fundacao", "parede", "janela", "porta", "portao", "mureta", "escada", "andar", "teto", "meiaagua", "cama", "bau", "fogueira" }

-- QG-026: pecas de borda que contam como parede (sustentam teto/andar)
Base.PAREDES = { parede = true, janela = true, porta = true, portao = true }
Base.ALTURA_MAX = 30 -- piso de andar mais alto permitido acima do chao (2 andares)

Base.pecas = {
	janela = { nome = "Parede com Janela", icone = "🪟", modo = "borda", raio = 6,
		custo = { folha = 3, graveto = 3 }, desc = "Parede com vao para olhar o quintal." },
	portao = { nome = "Porta de Graveto", icone = "🚪", modo = "borda", raio = 6,
		custo = { graveto = 6, fibra = 2 }, desc = "Porta que abre e fecha (E). Sustenta teto e andar." },
	mureta = { nome = "Mureta de Graveto", icone = "🚧", modo = "borda", raio = 6,
		custo = { graveto = 3, fibra = 1 }, desc = "Meia parede: guarda-corpo para o andar de cima." },
	escada = { nome = "Rampa de Gravetos", icone = "📐", modo = "escada", raio = 7,
		custo = { graveto = 8, fibra = 2 }, desc = "Sobe um andar. R gira o lado da subida." },
	andar = { nome = "Piso de Andar", icone = "🟫", modo = "andar", raio = 8.5,
		custo = { graveto = 6, fibra = 3 }, desc = "Segundo piso. Precisa de parede embaixo (ou piso vizinho apoiado)." },
	meiaagua = { nome = "Telhado Inclinado", icone = "📎", modo = "topo", raio = 7,
		custo = { folha = 5, graveto = 3 }, desc = "Telhado simples de uma agua. R gira a queda." },
	fundacao = { nome = "Fundacao de Graveto", icone = "🪵", modo = "solo", raio = 8.5,
		custo = { graveto = 6, fibra = 2 }, desc = "Piso de gravetos. Base de tudo; encaixa na grade e nas vizinhas." },
	parede = { nome = "Parede de Folha", icone = "🍃", modo = "borda", raio = 6,
		custo = { folha = 4, graveto = 2 }, desc = "Encaixa na borda de uma fundacao. Aponte para o lado desejado." },
	porta = { nome = "Arco de Folha", icone = "🚪", modo = "borda", raio = 6,
		custo = { folha = 3, graveto = 3 }, desc = "Parede com passagem. Use no lugar de uma parede." },
	teto = { nome = "Teto de Folha", icone = "⛺", modo = "topo", raio = 7,
		custo = { folha = 6, fibra = 3, graveto = 2 }, desc = "Cobre uma fundacao com paredes. R gira a cumeeira." },
	cama = { nome = "Cama de Folha", icone = "🛏️", modo = "piso", raio = 5,
		custo = { folha = 8, fibra = 4 }, desc = "Dormir nela define onde voce renasce." },
	bau = { nome = "Bau de Casca", icone = "📦", modo = "piso", raio = 2.8,
		custo = { graveto = 8, fibra = 3 }, desc = "Guarda itens. Qualquer um da base pode abrir." },
	fogueira = { nome = "Fogueira", icone = "🔥", modo = "livre", raio = 3,
		custo = { graveto = 5, pedra = 4 }, desc = "Luz, refugio contra a noite e cozinhar (E calda, G cha)." },
}

-- itens exibidos no bau e nos custos (ordem da UI)
Base.ITENS = { "graveto", "pedra", "fibra", "folha", "seiva", "petala", "alga", "areia", "quitina", "brasa", "vidro" }
Base.NOMES = {
	graveto = "Graveto", pedra = "Pedra", fibra = "Fibra", folha = "Folha", seiva = "Seiva", petala = "Petala",
	alga = "Alga", areia = "Areia", quitina = "Quitina", brasa = "Brasa", vidro = "Vidro",
}

-- cozinhar na fogueira (servidor valida custo e distancia)
Base.COZINHAR = {
	calda = { nome = "Calda de Seiva", custo = { seiva = 2, graveto = 1 }, attr = "Hunger", ganho = 45, tecla = "E", acao = "Cozinhar Calda (2 seiva)", offset = -68 },
	cha = { nome = "Cha de Petala", custo = { petala = 2 }, attr = "Thirst", ganho = 45, tecla = "G", acao = "Ferver Cha (2 petala)", offset = 68 },
	-- QG-012: carne crua vira Carne Assada (item), comida depois pelo Caderno de Campo (tecla H)
	carne = { nome = "Carne Assada", custo = { carne_crua = 1 }, produz = "carne_cozida", tecla = "V", acao = "Assar Carne (1 carne crua)", offset = 0 },
}

return Base
