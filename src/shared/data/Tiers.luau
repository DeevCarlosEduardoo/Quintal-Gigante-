-- QG-017 Tiers formais de ferramenta e armadura, recursos que cada tier abre, arco/flecha e escudo.
-- Fonte unica: Armas.server, Capitulo3.server, Defesa (shared/systems) e Cap3Cliente leem daqui. Nomes proprios.
-- Escala (GDD): 1 graveto/fibra, 2 pedra/vidro, 3 quitina/pedra dura, 4 boss (Louva), 5 reservado (capitulos seguintes).
local T = {}

T.NIVEIS = {
	{ n = 1, nome = "Graveto e Fibra", abre = "Quintal inicial: grama, pedrinha, folha." },
	{ n = 2, nome = "Pedra e Vidro", abre = "Pedra Dura (so Tier 2+) e os espinhos da Horta com Armadura de Quitina." },
	{ n = 3, nome = "Quitina e Pedra Dura", abre = "Caule Grosso, Concha de Orvalho (perolas do leito da Poca, so Tier 3+) e a luta do Louva-a-Deus." },
	{ n = 4, nome = "Carapaca do Louva", abre = "Foice do Louva. Reservado para o proximo capitulo." },
}

-- tier de cada ferramenta/arma (chave = id do atributo Has_<id>). O jogador usa o MAIOR que possui.
T.FERRAMENTAS = {
	machado_pedra = 1, lanca_fibra = 1,
	martelo_pedra = 2, faca_vidro = 2, arco_fibra = 2, escudo_casca = 2,
	lanca_quitina = 3, machado_dura = 3,
	foice_louva = 4,
}

-- armaduras: mult = dano recebido (menor = melhor); regen = estamina extra por tick de 0.2 s;
-- stun = segundos extras de atordoamento ao aparar; espinho = imune a espinhos da Horta
T.ARMADURAS = {
	armadura_folha = { tier = 1, nome = "Armadura de Folha", mult = 0.40, regen = 0, stun = 0, espinho = false },
	armadura_quitina = { tier = 2, nome = "Armadura de Quitina", mult = 0.33, regen = 3, stun = 0, espinho = true },
	armadura_louva = { tier = 3, nome = "Armadura do Louva", mult = 0.27, regen = 4, stun = 1.5, espinho = true, lodo = true }, -- QG-018: lodo toxico do Pantanal
}
T.EFEITO_ARMADURA = {
	armadura_folha = "Dano recebido -60%.",
	armadura_quitina = "Dano -67%, estamina volta mais rapido e os espinhos da Horta nao ferem.",
	armadura_louva = "Dano -73%, estamina volta ainda mais rapido e aparar atordoa o bicho 1.5 s a mais.",
}

-- recursos que dependem de tier de ferramenta (nos com prompt, respawn em segundos)
T.RECURSOS = {
	pedra_dura = { nome = "Pedra Dura", tier = 2, ferramenta = "Martelo de Pedra ou melhor", quantidade = { 2, 3 }, respawn = 120 },
	caule_grosso = { nome = "Caule Grosso", tier = 3, ferramenta = "Machado de Pedra Dura ou Lanca de Quitina", quantidade = { 2, 3 }, respawn = 150 },
	-- QG-018 capitulo 4 (Capitulo4.server): nos do leito da Poca. item = o que entra na mochila.
	alga_funda = { nome = "Alga Rija", item = "alga", tier = 2, ferramenta = "Martelo, Faca de Vidro, Arco ou melhor (Tier 2)", quantidade = { 2, 3 }, respawn = 90 },
	perola_orvalho = { nome = "Concha de Orvalho", item = "perola_orvalho", tier = 3, ferramenta = "Machado de Pedra Dura ou Lanca de Quitina (Tier 3)", quantidade = { 1, 2 }, respawn = 180 },
}

-- ===== mergulho (QG-018): folego base em segundos e equipamento craftavel (Has_<id>); vale o MAIOR bonus =====
T.MERGULHO = {
	base = 20,
	equipamentos = {
		mascara_mergulho = { nome = "Mascara de Mergulho", tier = 2, folego = 15 },
		traje_mergulho = { nome = "Traje de Perola", tier = 3, folego = 35 },
	},
	recupera = 9, -- segundos de ar por segundo fora d'agua
	aviso = 0.3, -- fracao do ar que acende o aviso
	dano = 6, -- vida por segundo sem ar
}

-- ===== arco e flecha =====
T.ARCO = {
	tool = "Arco de Fibra",
	dano = 15, tipo = "perfuracao",
	velocidade = 150, gravidade = 28, -- studs/s e studs/s^2 (mira do cliente compensa a queda)
	recarga = 0.6, estamina = 8,
	alcance_max = 260, voo_max = 3, -- studs / segundos
	assistencia = math.rad(6), -- servidor desvia ate 6 graus para o bicho mais perto da mira
	flechas_por_fabricar = 6, custo_fabricar = { graveto = 2, pedra = 1, fibra = 1 }, max_flechas = 60,
	pitch_max = math.rad(65),
}

-- ===== escudo =====
T.ESCUDO = {
	tool = "Escudo de Casca",
	janela_perfeito = 0.5, -- segundos apos levantar: golpe aqui = bloqueio perfeito (aparar normal: 0.35)
	recarga_levantar = 1.0, custo_levantar = 8, -- estamina
	custo_bloqueio = 10, mult_bloqueio = 0.3, -- cada golpe segurado gasta estamina; dano x0.3
	manter = 9, -- estamina perdida por tick de 0.2 s enquanto segura (regen base e 7: ~10/s liquidos)
	perfeito_estamina = 15, -- devolve ao acertar a janela
	stun_formiga = 5.5, -- aparar normal atordoa 3 s
	stun_chefe_extra = 1.7, -- somado ao atordoamento de aparar do chefe
}

-- mira simples: direcao unitaria para o projetil cair em 'alvo' saindo de 'origem' (solucao baixa da balistica)
function T.mira(origem: Vector3, alvo: Vector3): Vector3
	local v, g = T.ARCO.velocidade, T.ARCO.gravidade
	local plano = Vector3.new(alvo.X - origem.X, 0, alvo.Z - origem.Z)
	local d, h = plano.Magnitude, alvo.Y - origem.Y
	if d < 1 then return Vector3.new(0, h >= 0 and 1 or -1, 0) end
	local disc = v ^ 4 - g * (g * d * d + 2 * h * v * v)
	local ang = disc >= 0 and math.atan((v * v - math.sqrt(disc)) / (g * d)) or math.rad(45)
	ang = math.clamp(ang, -T.ARCO.pitch_max, T.ARCO.pitch_max)
	local f = plano.Unit
	return (f * math.cos(ang) + Vector3.new(0, math.sin(ang), 0)).Unit
end

return T
