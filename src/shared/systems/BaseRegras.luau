-- QG-011: regras de encaixe da base. MESMA funcao no cliente (fantasma verde/vermelho) e no servidor (valida de verdade).
-- Entrada: tipo, ponto apontado, giro (0..3 x 90 graus), ctx { pecas, chao, jogador?, alcance?, filtro? }.
-- Saida: { ok, motivo, cf, centro }.
local Dados = require(script.Parent.Parent.Data.Base)
local Biomas = require(script.Parent.Parent.Data.Biomas)

local Tirolesa = require(script.Parent.Parent.Data.Tirolesa)

local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local G = Dados.GRADE
local METADE = G / 2

local BaseRegras = {}

local ALT = Dados.ALTURA_PAREDE
local PAREDES = Dados.PAREDES
local BORDAS = { parede = true, janela = true, porta = true, portao = true, mureta = true }
local COBERTURA = { andar = true, teto = true, meiaagua = true }

-- meia-pegada (x, z) de pecas pequenas sem giro
local PEGADA = { cama = { 2.7, 4.7 }, bau = { 2.3, 1.6 }, fogueira = { 2.6, 2.6 } }

-- le as pecas ja colocadas (pasta workspace.Base): { tipo, x, y, z, rot, dono, modelo }
function BaseRegras.lerPecas(pasta: Instance?): { any }
	local out = {}
	if not pasta then return out end
	for _, m in pasta:GetChildren() do
		local tipo = m:GetAttribute("Tipo")
		if tipo and m:IsA("Model") then
			local cf = m:GetPivot()
			local _, ry = cf:ToOrientation()
			table.insert(out, { tipo = tipo, x = cf.X, y = cf.Y, z = cf.Z, rot = math.deg(ry), dono = m:GetAttribute("Dono"), modelo = m })
		end
	end
	return out
end

local function falha(motivo: string)
	return { ok = false, motivo = motivo, cf = nil, centro = nil }
end

local function pegadaGirada(tipo: string, rot: number): (number, number)
	local p = PEGADA[tipo]
	local hx, hz = p[1], p[2]
	if math.floor(math.abs(rot) / 90 + 0.5) % 2 == 1 then return hz, hx end
	return hx, hz
end

-- primeira peca dos tipos na celula (x,z) e, se dado, no nivel y
local function contemEm(pecas, tipos: { [string]: boolean }, x: number, z: number, raio: number, y: number?)
	for _, q in pecas do
		if tipos[q.tipo] and math.abs(q.x - x) <= raio and math.abs(q.z - z) <= raio and (not y or math.abs(q.y - y) < 1.5) then return q end
	end
	return nil
end

-- escolhe o nivel: o apoio mais alto que nao passa do ponto apontado; se todos passam, o mais baixo
local function nivel(lista, alvoY: number)
	local abaixo, baixo = nil, nil
	for _, q in lista do
		if q.y <= alvoY + 1.5 and (not abaixo or q.y > abaixo.y) then abaixo = q end
		if not baixo or q.y < baixo.y then baixo = q end
	end
	return abaixo or baixo
end

-- QG-026: apoio = fundacao ou piso de andar sob o ponto
local function apoioSob(pecas, alvo: Vector3, folga: number)
	local lista, md = {}, math.huge
	for _, q in pecas do
		if (q.tipo == "fundacao" or q.tipo == "andar") and math.abs(q.x - alvo.X) <= METADE + folga and math.abs(q.z - alvo.Z) <= METADE + folga then
			local d = (q.x - alvo.X) ^ 2 + (q.z - alvo.Z) ^ 2
			if d < md - 0.01 then lista, md = { q }, d elseif d <= md + 0.01 then table.insert(lista, q) end
		end
	end
	return nivel(lista, alvo.Y)
end

local function paredesEm(pecas, x: number, z: number, y: number): number
	local n = 0
	for _, q in pecas do
		if PAREDES[q.tipo] and math.abs(q.x - x) <= METADE + 0.5 and math.abs(q.z - z) <= METADE + 0.5 and math.abs(q.y - y) < 1.5 then n += 1 end
	end
	return n
end

local function vizinhas(a, x: number, z: number): boolean
	return (math.abs(a.x - x) < 1 and math.abs(math.abs(a.z - z) - G) < 1) or (math.abs(a.z - z) < 1 and math.abs(math.abs(a.x - x) - G) < 1)
end

-- um piso de andar se sustenta com parede embaixo ou encostado em outro piso que tenha parede embaixo
local function andarSustentado(pecas, x: number, z: number, y: number): boolean
	if paredesEm(pecas, x, z, y - ALT) > 0 then return true end
	for _, q in pecas do
		if q.tipo == "andar" and math.abs(q.y - y) < 1.5 and vizinhas(q, x, z) and paredesEm(pecas, q.x, q.z, y - ALT) > 0 then return true end
	end
	return false
end

-- demolir: false se tirar "alvo" (mesma tabela contida em "pecas") deixaria algum piso de andar no ar
function BaseRegras.podeRemover(pecas, alvo): boolean
	local resto = {}
	for _, q in pecas do
		if q ~= alvo then table.insert(resto, q) end
	end
	for _, q in resto do
		if q.tipo == "andar" and andarSustentado(pecas, q.x, q.z, q.y) and not andarSustentado(resto, q.x, q.z, q.y) then return false end
	end
	return true
end

-- recursos/consumiveis (nao colidem, mas ficariam soterrados)
local function recursoNaArea(cx: number, cz: number, hx: number, hz: number): boolean
	for _, nome in { "Recursos", "Consumiveis" } do
		local pasta = workspace:FindFirstChild(nome)
		if pasta then
			for _, m in pasta:GetChildren() do
				if m:IsA("Model") and m.PrimaryPart and m:GetAttribute("Ativo") ~= false then
					local pos = m.PrimaryPart.Position
					if math.abs(pos.X - cx) <= hx and math.abs(pos.Z - cz) <= hz then return true end
				end
			end
		end
	end
	return false
end

local function solidoNaArea(cf: CFrame, tam: Vector3, filtro: { Instance }?): boolean
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = filtro or {}
	op.RespectCanCollide = true
	op.MaxParts = 1
	return #workspace:GetPartBoundsInBox(cf, tam, op) > 0
end

local function inclinacao(chao, cx: number, cz: number, hx: number, hz: number)
	local mn, mx = math.huge, -math.huge
	for _, d in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 }, { 0, 0 } } do
		local y = chao(cx + d[1] * hx, cz + d[2] * hz)
		if not y then return nil end
		mn, mx = math.min(mn, y), math.max(mx, y)
	end
	return mn, mx
end

function BaseRegras.resolver(tipo: string, alvo: Vector3, giro: number, ctx)
	local def = Dados.pecas[tipo]
	if not def then return falha("Peca desconhecida") end
	local pecas, chao = ctx.pecas, ctx.chao
	giro = math.floor(tonumber(giro) or 0) % 4
	local rot = giro * 90

	if ctx.jogador and (alvo - ctx.jogador).Magnitude > (ctx.alcance or Dados.ALCANCE) then
		return falha("Longe demais")
	end
	if math.abs(alvo.X) > Biomas.LIMITE_X - 24 or alvo.Z > Biomas.LIMITE_Z_SUL - 24 or alvo.Z < Biomas.LIMITE_Z_NORTE + 24 then
		return falha("Fora do quintal")
	end
	if math.sqrt(alvo.X ^ 2 + alvo.Z ^ 2) < Dados.SPAWN_LIVRE then
		return falha("Muito perto da tampinha")
	end
	for _, l in Tirolesa.linhas do
		if math.sqrt((alvo.X - l.chegada.x) ^ 2 + (alvo.Z - l.chegada.z) ^ 2) < Tirolesa.RAIO_LIVRE then
			return falha("Chegada da tirolesa: deixe livre")
		end
	end

	local modo = def.modo

	if modo == "solo" then
		local cx, cz = math.floor(alvo.X / G + 0.5) * G, math.floor(alvo.Z / G + 0.5) * G
		if contemEm(pecas, { fundacao = true }, cx, cz, 1) then return falha("Ja existe fundacao aqui") end
		local mn, mx = inclinacao(chao, cx, cz, METADE - 0.5, METADE - 0.5)
		if not mn then return falha("Sem chao") end
		if mn < -2 then return falha("Agua ou buraco") end
		if mx - mn > 4 then return falha("Terreno muito inclinado") end
		local t = mx + 0.4
		-- piso nivelado com a vizinha, se couber
		for _, q in pecas do
			if q.tipo == "fundacao" and ((math.abs(q.x - cx) == G and q.z == cz) or (math.abs(q.z - cz) == G and q.x == cx)) then
				if q.y >= mx + 0.2 and q.y - mn <= 6 then t = q.y end
			end
		end
		if recursoNaArea(cx, cz, METADE + 1, METADE + 1) then return falha("Tem recurso no caminho") end
		if solidoNaArea(CF(cx, t + 2.6, cz), V3(G - 1, 3.4, G - 1), ctx.filtro) then return falha("Algo no caminho") end
		return { ok = true, cf = CF(cx, t, cz), centro = V3(cx, t, cz) }

	elseif modo == "borda" then
		local lista, md = {}, math.huge
		for _, q in pecas do
			if (q.tipo == "fundacao" or q.tipo == "andar") and math.abs(q.x - alvo.X) <= G and math.abs(q.z - alvo.Z) <= G then
				for _, e in { { 0, -METADE, 0 }, { 0, METADE, 0 }, { -METADE, 0, 90 }, { METADE, 0, 90 } } do
					local d = (V3(q.x + e[1], 0, q.z + e[2]) - V3(alvo.X, 0, alvo.Z)).Magnitude
					local cand = { y = q.y, ex = q.x + e[1], ez = q.z + e[2], r = e[3] }
					if d < md - 0.01 then lista, md = { cand }, d elseif d <= md + 0.01 then table.insert(lista, cand) end
				end
			end
		end
		local m = nivel(lista, alvo.Y)
		if not m or md > 9 then return falha("Aponte para a borda de um piso") end
		if contemEm(pecas, BORDAS, m.ex, m.ez, 1.5, m.y) then return falha("Esta borda ja tem parede") end
		return { ok = true, cf = CF(m.ex, m.y, m.ez) * CFrame.Angles(0, rad(m.r), 0), centro = V3(m.ex, m.y, m.ez) }

	elseif modo == "topo" then
		local f = apoioSob(pecas, alvo, 1)
		if not f then return falha("Aponte para um piso com paredes") end
		if contemEm(pecas, COBERTURA, f.x, f.z, 1, f.y + ALT) then return falha("Ja tem cobertura aqui") end
		if contemEm(pecas, { escada = true }, f.x, f.z, 1, f.y) then return falha("A rampa precisa do vao aberto") end
		if paredesEm(pecas, f.x, f.z, f.y) < 1 then return falha("Precisa de pelo menos uma parede") end
		local y = f.y + ALT
		local r = tipo == "teto" and rot % 180 or rot
		return { ok = true, cf = CF(f.x, y, f.z) * CFrame.Angles(0, rad(r), 0), centro = V3(f.x, y, f.z) }

	elseif modo == "andar" then
		local cx, cz = math.floor(alvo.X / G + 0.5) * G, math.floor(alvo.Z / G + 0.5) * G
		local f = apoioSob(pecas, V3(cx, alvo.Y, cz), -1)
		local y = f and f.y + ALT
		if not y then -- varanda: celula sem piso embaixo, ao lado de um andar
			local lados = {}
			for _, q in pecas do
				if q.tipo == "andar" and vizinhas(q, cx, cz) then table.insert(lados, q) end
			end
			local v = nivel(lados, alvo.Y)
			y = v and v.y
		end
		if not y then return falha("Precisa de piso e paredes embaixo") end
		if contemEm(pecas, COBERTURA, cx, cz, 1, y) then return falha("Ja tem cobertura aqui") end
		if contemEm(pecas, { escada = true }, cx, cz, 1, y - ALT) then return falha("A rampa precisa do vao aberto") end
		if not andarSustentado(pecas, cx, cz, y) then return falha("Precisa de uma parede embaixo") end
		local base = chao(cx, cz)
		if not base or y - base > Dados.ALTURA_MAX then return falha("Alto demais") end
		return { ok = true, cf = CF(cx, y, cz), centro = V3(cx, y, cz) }

	elseif modo == "escada" then
		local f = apoioSob(pecas, alvo, 0.5)
		if not f then return falha("Precisa estar sobre um piso") end
		if contemEm(pecas, { escada = true, cama = true, bau = true, fogueira = true }, f.x, f.z, METADE, f.y) then return falha("Ocupado por outra peca") end
		if contemEm(pecas, COBERTURA, f.x, f.z, 1, f.y + ALT) then return falha("Tem cobertura em cima") end
		return { ok = true, cf = CF(f.x, f.y, f.z) * CFrame.Angles(0, rad(rot), 0), centro = V3(f.x, f.y, f.z) }

	else -- piso (cama, bau) e livre (fogueira)
		local hx, hz = pegadaGirada(tipo, rot)
		local f = apoioSob(pecas, alvo, 0.5)
		local x, z, y
		if f then
			local lim = 5.3
			x = math.clamp(math.floor(alvo.X * 2 + 0.5) / 2, f.x - lim + hx, f.x + lim - hx)
			z = math.clamp(math.floor(alvo.Z * 2 + 0.5) / 2, f.z - lim + hz, f.z + lim - hz)
			y = f.y
		elseif modo == "piso" then
			return falha("Precisa estar sobre um piso")
		else
			x, z = alvo.X, alvo.Z
			-- colada demais em fundacao existente
			for _, q in pecas do
				if q.tipo == "fundacao" and math.abs(q.x - x) < METADE + hx + 1.5 and math.abs(q.z - z) < METADE + hz + 1.5 then
					return falha("Muito colada na fundacao")
				end
			end
			local mn, mx = inclinacao(chao, x, z, hx, hz)
			if not mn then return falha("Sem chao") end
			if mn < -2 then return falha("Agua ou buraco") end
			if mx - mn > 2.5 then return falha("Terreno muito inclinado") end
			y = mx
			if recursoNaArea(x, z, hx + 1, hz + 1) then return falha("Tem recurso no caminho") end
			if solidoNaArea(CF(x, y + 1.9, z), V3(hx * 2, 2.4, hz * 2), ctx.filtro) then return falha("Algo no caminho") end
		end
		if contemEm(pecas, { escada = true }, x, z, METADE, y) then return falha("Ocupado pela rampa") end
		-- sobreposicao com outras pecas pequenas
		for _, q in pecas do
			if PEGADA[q.tipo] then
				local qx, qz = pegadaGirada(q.tipo, q.rot)
				if math.abs(q.x - x) < hx + qx + 0.3 and math.abs(q.z - z) < hz + qz + 0.3 and math.abs(q.y - y) < 3 then
					return falha("Ocupado por outra peca")
				end
			end
		end
		return { ok = true, cf = CF(x, y, z) * CFrame.Angles(0, rad(rot), 0), centro = V3(x, y, z) }
	end
end

return BaseRegras
