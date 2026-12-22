-- QG-026: pratos e bebidas. Cozinhar (perto de fogueira da base) gasta ingredientes e gera 1 item (Inv_<id>);
-- usar gasta o item. Um efeito de prato e um de bebida por vez (o novo do mesmo tipo substitui). Sem monetizacao.
-- efeito: saciado (fome nao cai), hidratado (sede nao cai), folego (+stamina por 0,2 s), resistencia (-fracao do dano),
-- vida (+vida a cada 2 s).
local Cozinha = {}

Cozinha.MAX_ITEM = 10
Cozinha.ALCANCE_FOGO = 22
Cozinha.SLOTS = { "prato", "bebida" }

Cozinha.ORDEM = { "pao_fibra", "caldo_folha", "espeto_brasa", "refresco_alga", "vitamina_seiva" }

Cozinha.RECEITAS = {
	pao_fibra = { nome = "Pao de Fibra", icone = "🍞", slot = "prato", custo = { fibra = 4, seiva = 1 },
		fome = 30, efeito = "saciado", valor = 1, dur = 180, desc = "+30 fome. A fome nao cai por 3 min." },
	caldo_folha = { nome = "Caldo de Folha", icone = "🥣", slot = "prato", custo = { folha = 3, seiva = 1 },
		fome = 15, efeito = "vida", valor = 3, dur = 30, desc = "+15 fome. Recupera 3 de vida a cada 2 s por 30 s." },
	espeto_brasa = { nome = "Espeto na Brasa", icone = "🍢", slot = "prato", custo = { carne_crua = 2, brasa = 1 },
		fome = 55, efeito = "resistencia", valor = 0.15, dur = 90, desc = "+55 fome. Golpes de bichos doem 15% menos por 90 s." },
	refresco_alga = { nome = "Refresco de Alga", icone = "🥤", slot = "bebida", custo = { alga = 2, petala = 1 },
		sede = 40, efeito = "hidratado", valor = 1, dur = 180, desc = "+40 sede. A sede nao cai por 3 min." },
	vitamina_seiva = { nome = "Vitamina de Seiva", icone = "🧃", slot = "bebida", custo = { seiva = 2, petala = 1 },
		sede = 15, efeito = "folego", valor = 3, dur = 90, desc = "+15 sede. Folego volta mais rapido por 90 s." },
}

Cozinha.NOMES = { fibra = "Fibra", seiva = "Seiva", folha = "Folha", carne_crua = "Carne crua", brasa = "Brasa", alga = "Alga", petala = "Petala" }

-- valor do efeito ativo do jogador (0 se nenhum). "agora" = workspace:GetServerTimeNow()
function Cozinha.valor(player: Player, efeito: string, agora: number): number
	for _, slot in Cozinha.SLOTS do
		local r = Cozinha.RECEITAS[player:GetAttribute("Buff_" .. slot) or ""]
		if r and r.efeito == efeito and agora < (player:GetAttribute("BuffFim_" .. slot) or 0) then return r.valor end
	end
	return 0
end

return Cozinha
