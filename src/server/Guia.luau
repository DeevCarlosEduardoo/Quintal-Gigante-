-- QG-024: guia da missao. A partir do spec `g` de cada passo (Quests.server) diz o que falta e onde ir:
-- atributos QuestFalta / QuestOnde (texto) e GuiaAlvo / GuiaAlvoNome (seta e coluna de luz no Cap2Cliente).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Recipes = require(ReplicatedStorage.Shared.Data.Recipes)
local Desc = require(ReplicatedStorage.Shared.Data.Descobertas)
local Biomas = require(ReplicatedStorage.Shared.Data.Biomas)

local BASICAS = {}
for _, r in Recipes do BASICAS[r.id] = r end

local NOMES = {
	pedra = "Pedrinha", graveto = "Graveto", fibra = "Fibra", folha = "Folha", seiva = "Seiva", quitina = "Quitina",
	vidro = "Vidro", alga = "Alga", brasa = "Brasa", flecha = "Flecha", pedra_dura = "Pedra Dura",
	caule_grosso = "Caule Grosso", carapaca_louva = "Carapaca de Louva", lamina_louva = "Lamina de Louva",
	perola_orvalho = "Perola de Orvalho",
}
-- especies que soltam o item (alem dos nos do chao)
local FONTES = {
	quitina = { "operaria", "vermelha", "soldado", "tatuzinho" },
	perola_orvalho = { "barata_agua" },
}
local PASTAS = { "Recursos", "Capitulo3", "Capitulo4" }

local function inv(player: Player, item: string): number
	return player:GetAttribute("Inv_" .. item) or 0
end

local function raiz(player: Player): BasePart?
	local c = player.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

-- no de recurso ativo ou criatura mais perto do jogador
local function maisPerto(player: Player, item: string?, especies: { string }?): Vector3?
	local r = raiz(player)
	if not r then return nil end
	local melhor, md = nil, math.huge
	local function testa(pos: Vector3)
		local d = (pos - r.Position).Magnitude
		if d < md then melhor, md = pos, d end
	end
	if item then
		for _, nome in PASTAS do
			local pasta = workspace:FindFirstChild(nome)
			if pasta then
				for _, m in pasta:GetChildren() do
					if m:GetAttribute("Item") == item and m:GetAttribute("Ativo") and m:IsA("Model") and m.PrimaryPart then testa(m.PrimaryPart.Position) end
				end
			end
		end
	end
	local criaturas = especies and workspace:FindFirstChild("Criaturas")
	if criaturas then
		for _, m in criaturas:GetChildren() do
			local root = table.find(especies, m:GetAttribute("Especie")) and m:FindFirstChild("Root")
			if root then testa(root.Position) end
		end
	end
	-- arredonda: a seta nao precisa replicar cada passo da criatura
	return melhor and Vector3.new(math.round(melhor.X / 3) * 3, math.round(melhor.Y), math.round(melhor.Z / 3) * 3)
end

type Saida = { falta: string, onde: string, alvo: Vector3?, nome: string? }

-- primeiro material que falta: progresso de todos + seta para a fonte dele. nil se nada falta.
local function coleta(player: Player, lista: { { any } }): Saida?
	local partes, primeiro = {}, nil
	for _, par in lista do
		local item, meta = par[1], par[2]
		local tem = inv(player, item)
		table.insert(partes, (NOMES[item] or item) .. " " .. math.min(tem, meta) .. "/" .. meta)
		if tem < meta and not primeiro then primeiro = item end
	end
	if not primeiro then return nil end
	local alvo = maisPerto(player, primeiro, FONTES[primeiro])
	local nome = NOMES[primeiro] or primeiro
	local onde = alvo and ("Siga a seta: " .. nome) or ("Procure " .. nome .. " pelo quintal")
	if primeiro == "carapaca_louva" or primeiro == "lamina_louva" then onde = "Venca o Louva-a-Deus na arena da Horta" end
	if primeiro == "flecha" then onde = "Aperte N para fabricar (2 gravetos, 1 pedra, 1 fibra)" end
	return { falta = table.concat(partes, "  |  "), onde = onde, alvo = alvo, nome = nome }
end

local function ordenado(custo: { [string]: number }): { { any } }
	local nomes = {}
	for item in custo do table.insert(nomes, item) end
	table.sort(nomes)
	local lista = {}
	for _, item in nomes do table.insert(lista, { item, custo[item] }) end
	return lista
end

local function craft(player: Player, id: string): Saida?
	if player:GetAttribute("Has_" .. id) then return nil end
	local basica = BASICAS[id]
	if basica then
		return coleta(player, ordenado(basica.cost))
			or { falta = "Materiais completos", onde = "Aperte C e fabrique: " .. basica.name }
	end
	local r = Desc.RECEITAS[id]
	if not r then return nil end
	if not player:GetAttribute("Has_mesa_campo") then
		return craft(player, "mesa_campo")
	end
	if not player:GetAttribute("Livre_" .. id) then
		for item, m in Desc.MATERIAIS do
			if m.libera == id then
				return coleta(player, { { item, 1 } })
					or { falta = "Analisar " .. m.nome, onde = "Aperte M e analise " .. m.nome .. " na aba Mesa" }
			end
		end
	end
	for _, req in r.requer or {} do
		local antes = craft(player, req)
		if antes then return antes end
	end
	local mats = coleta(player, ordenado(r.custo))
	if mats then return mats end
	local k = player:GetAttribute("Conhecimento") or 0
	if k < r.k then
		return { falta = "Conhecimento " .. k .. "/" .. r.k, onde = "Analise materiais novos (M) ou escaneie bichos (T)" }
	end
	return { falta = "Materiais completos", onde = "Aperte M e crie: " .. r.nome }
end

local Guia = {}

function Guia.atualiza(player: Player, g: any)
	g = g or {}
	local out: Saida? = nil
	if g.craft then out = craft(player, g.craft) end
	if not out and g.itens then out = coleta(player, g.itens) end
	if not out and g.kill then
		local partes, especies, nome = {}, nil, nil
		for _, k in g.kill do
			local tem = player:GetAttribute(k[1]) or 0
			table.insert(partes, k[3] .. " " .. math.min(tem, k[2]) .. "/" .. k[2])
			if tem < k[2] and not especies then especies, nome = k[4], k[3] end
		end
		if especies then
			local alvo = maisPerto(player, nil, especies)
			out = { falta = table.concat(partes, "  |  "), onde = alvo and ("Siga a seta e ataque com F: " .. nome) or ("Aguarde " .. nome .. " voltar"), alvo = alvo, nome = nome }
		end
	end
	if not out and g.estudar and not player:GetAttribute("Estudado_" .. g.estudar) then
		out = { falta = "Analisar " .. Desc.MATERIAIS[g.estudar].nome, onde = "Aperte M e analise na aba Mesa (precisa da Mesa de Campo)" }
	end
	if not out and g.lugar then
		local b = Biomas.porId[g.lugar]
		out = { falta = g.falta or ("Chegar em " .. b.nome), onde = "Siga a seta: " .. b.nome, alvo = Vector3.new(b.x, 3, b.z), nome = b.nome }
	end
	if not out then
		out = {
			falta = g.falta or "",
			onde = g.onde or "",
			alvo = g.pos,
			nome = g.nome,
		}
	end
	if g.noite then
		local hora = game:GetService("Lighting").ClockTime
		out.falta = player:GetAttribute("WasNight") and "Aguentar ate amanhecer" or ((hora > 19 or hora < 5) and "A noite chegou: sobreviva" or "Esperar anoitecer")
	end
	player:SetAttribute("QuestFalta", out.falta)
	player:SetAttribute("QuestOnde", out.onde)
	player:SetAttribute("GuiaAlvo", out.alvo)
	player:SetAttribute("GuiaAlvoNome", out.nome)
end

return Guia
