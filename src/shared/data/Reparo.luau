-- QG-025 desgaste e reparo (dados, cliente+servidor). Atributo Gasto_<id> = usos ja gastos.
-- Gasto ate o maximo nao quebra nem some: o equipamento so fica mais fraco ate ser reparado.
local Recipes = require(script.Parent.Recipes)
local Desc = require(script.Parent.Descobertas)

local R = {}

R.MAX = { -- usos: golpe que acerta, corte, flecha, golpe segurado ou golpe recebido (armadura)
	machado_pedra = 120, lanca_fibra = 80, martelo_pedra = 100, faca_vidro = 90, lanca_quitina = 120,
	arco_fibra = 100, escudo_casca = 60, machado_dura = 160, foice_louva = 200,
	armadura_folha = 60, armadura_quitina = 100, armadura_louva = 140,
}
R.FRACAO = 0.4 -- reparo completo custa 40% da receita
R.FORA = { lamina_louva = true, carapaca_louva = true, perola_orvalho = true } -- material raro nunca entra no reparo

local CUSTOS, NOMES = {}, {}
for _, r in Recipes do CUSTOS[r.id], NOMES[r.id] = r.cost, r.name end
for id, r in Desc.RECEITAS do CUSTOS[id], NOMES[id] = r.custo, r.nome end

function R.nome(id: string): string
	return NOMES[id] or id
end

function R.gasto(player: Player, id: string): number
	return math.clamp(player:GetAttribute("Gasto_" .. id) or 0, 0, R.MAX[id] or 0)
end

-- durabilidade em % (100 = novo)
function R.durabilidade(player: Player, id: string): number
	local max = R.MAX[id]
	return max and math.ceil(100 * (1 - R.gasto(player, id) / max)) or 100
end

-- custo proporcional ao desgaste (minimo 1 de cada material comum da receita)
function R.custo(player: Player, id: string): { [string]: number }
	local custo, parte = {}, R.gasto(player, id) / (R.MAX[id] or 1)
	for item, n in CUSTOS[id] or {} do
		if not R.FORA[item] then custo[item] = math.max(1, math.ceil(n * R.FRACAO * parte)) end
	end
	return custo
end

return R
