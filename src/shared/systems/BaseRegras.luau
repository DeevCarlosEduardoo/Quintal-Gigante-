-- QG-011: regras de encaixe da base. MESMA funcao no cliente (fantasma verde/vermelho) e no servidor (valida de verdade).
-- Entrada: tipo, ponto apontado, giro (0..3 x 90 graus), ctx { pecas, chao, jogador?, alcance?, filtro? }.
-- Saida: { ok, motivo, cf, centro }.
local Dados = require(script.Parent.Parent.Data.Base)
local Biomas = require(script.Parent.Parent.Data.Biomas)

local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local G = Dados.GRADE
local METADE = G / 2

local BaseRegras = {}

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

local function fundacaoSob(pecas, x: number, z: number, folga: number)
	local melhor, md = nil, math.huge
	for _, q in pecas do
		if q.tipo == "fundacao" and math.abs(q.x - x) <= METADE + folga and math.abs(q.z - z) <= METADE + folga then
			local d = (q.x - x) ^ 2 + (q.z - z) ^ 2
			if d < md then melhor, md = q, d end
		end
	end
	return melhor
end

local function contemEm(pecas, tipos: { [string]: boolean }, x: number, z: number, raio: number)
	for _, q in pecas do
		if tipos[q.tipo] and math.abs(q.x - x) <= raio and math.abs(q.z - z) <= raio then return q end
	end
	return nil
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
		local melhor, md = nil, math.huge
		for _, q in pecas do
			if q.tipo == "fundacao" and math.abs(q.x - alvo.X) <= G and math.abs(q.z - alvo.Z) <= G then
				for _, e in { { 0, -METADE, 0 }, { 0, METADE, 0 }, { -METADE, 0, 90 }, { METADE, 0, 90 } } do
					local d = (V3(q.x + e[1], 0, q.z + e[2]) - V3(alvo.X, 0, alvo.Z)).Magnitude
					if d < md then melhor, md = { q = q, ex = q.x + e[1], ez = q.z + e[2], r = e[3] }, d end
				end
			end
		end
		if not melhor or md > 9 then return falha("Aponte para a borda de uma fundacao") end
		if contemEm(pecas, { parede = true, porta = true }, melhor.ex, melhor.ez, 1.5) then return falha("Esta borda ja tem parede") end
		return { ok = true, cf = CF(melhor.ex, melhor.q.y, melhor.ez) * CFrame.Angles(0, rad(melhor.r), 0), centro = V3(melhor.ex, melhor.q.y, melhor.ez) }

	elseif modo == "topo" then
		local f = fundacaoSob(pecas, alvo.X, alvo.Z, 1)
		if not f then return falha("Aponte para uma fundacao") end
		if contemEm(pecas, { teto = true }, f.x, f.z, 1) then return falha("Ja tem teto aqui") end
		local paredes = 0
		for _, q in pecas do
			if (q.tipo == "parede" or q.tipo == "porta") and math.abs(q.x - f.x) <= METADE + 0.5 and math.abs(q.z - f.z) <= METADE + 0.5 and math.abs(q.y - f.y) < 1 then
				paredes += 1
			end
		end
		if paredes < 1 then return falha("Precisa de pelo menos uma parede") end
		local y = f.y + Dados.ALTURA_PAREDE
		return { ok = true, cf = CF(f.x, y, f.z) * CFrame.Angles(0, rad(rot % 180), 0), centro = V3(f.x, y, f.z) }

	else -- piso (cama, bau) e livre (fogueira)
		local hx, hz = pegadaGirada(tipo, rot)
		local f = fundacaoSob(pecas, alvo.X, alvo.Z, 0.5)
		local x, z, y
		if f then
			local lim = 5.3
			x = math.clamp(math.floor(alvo.X * 2 + 0.5) / 2, f.x - lim + hx, f.x + lim - hx)
			z = math.clamp(math.floor(alvo.Z * 2 + 0.5) / 2, f.z - lim + hz, f.z + lim - hz)
			y = f.y
		elseif modo == "piso" then
			return falha("Precisa estar sobre uma fundacao")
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
