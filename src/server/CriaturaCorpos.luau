-- QG-016: corpos proprios por especie (cabeca para -Z) + animacao procedural.
-- corpo(size, cf, cor, forma?, anim?) : sem anim = rigido no Tronco; com anim = Weld animado (ver animar()).
-- anim = { k = "perna"|"asa"|"antena"|"ondula"|"mandibula", pivo = ponto mundo da articulacao, fase, amp, eixo, sinal }
-- Modulo: require(...)(env) devolve { spawnAnt, piscar }. env = { part, groundY, folder, rng, ants, VARIANTES } (vem do Combat).
local Players = game:GetService("Players")
return function(env)
local part, groundY, folder, rng, ants, VARIANTES = env.part, env.groundY, env.folder, env.rng, env.ants, env.VARIANTES
local B, BLK = Enum.PartType.Ball, Enum.PartType.Block
local V3, rgb = Vector3.new, Color3.fromRGB
local PI = math.pi

local FORMAS = {
	grilo = function(corpo, x, y, z)
		local verde, escuro = rgb(112, 142, 52), rgb(78, 100, 38)
		corpo(V3(2, 1.9, 4.6), CFrame.new(x, y + 2, z + 0.6), verde, B)
		corpo(V3(1.8, 1.8, 2), CFrame.new(x, y + 2.7, z - 2.3), escuro, B)
		for s = -1, 1, 2 do
			corpo(V3(0.6, 0.7, 0.6), CFrame.new(x + s * 0.7, y + 3.1, z - 3.1), Color3.new(0.05, 0.05, 0.05), B) -- olho
			corpo(V3(0.22, 0.22, 0.22), CFrame.new(x + s * 0.8, y + 3.3, z - 3.38), Color3.new(1, 1, 1), B) -- brilho do olho
			corpo(V3(0.16, 0.16, 2.2), CFrame.new(x + s * 0.5, y + 1.6, z + 3.4) * CFrame.Angles(math.rad(-12), 0, 0), escuro, BLK, { k = "antena", pivo = V3(x + s * 0.5, y + 1.8, z + 2.6), fase = s + 2 }) -- cerco (apendice da traseira)
			corpo(V3(0.18, 0.14, 3.6), CFrame.new(x + s * 0.55, y + 3.05, z + 1.2), rgb(150, 170, 74), BLK) -- asa dobrada sobre o dorso
			corpo(V3(0.14, 4, 0.14), CFrame.new(x + s * 0.5, y + 4.6, z - 3.3) * CFrame.Angles(math.rad(-30), 0, math.rad(s * 22)), escuro, BLK, { k = "antena", pivo = V3(x + s * 0.5, y + 3, z - 3.1), fase = s })
			local hip = V3(x + s * 0.8, y + 3.0, z + 1.2)
			corpo(V3(0.45, 3.4, 0.55), CFrame.new(x + s * 1.35, y + 2.3, z + 1.5) * CFrame.Angles(0, 0, math.rad(s * 38)), escuro, BLK, { k = "perna", pivo = hip, amp = 0.7 }) -- coxa de salto
			corpo(V3(0.35, 2.8, 0.4), CFrame.new(x + s * 2.3, y + 0.9, z + 2.3) * CFrame.Angles(0, 0, math.rad(s * -22)), verde, BLK, { k = "perna", pivo = hip, amp = 0.7 })
			for i = 0, 1 do
				corpo(V3(0.3, 1.9, 0.3), CFrame.new(x + s * 1.2, y + 0.9, z - 0.6 + i * 1.2) * CFrame.Angles(0, 0, math.rad(s * 28)), escuro, BLK, { k = "perna", pivo = V3(x + s * 0.8, y + 1.8, z - 0.6 + i * 1.2), fase = i * PI, amp = 0.5 })
			end
		end
	end,
	tatu = function(corpo, x, y, z)
		local casca, banda = rgb(132, 126, 138), rgb(104, 98, 112)
		corpo(V3(4.4, 3.8, 5.4), CFrame.new(x, y + 2.3, z + 0.6), casca, B)
		for i = -1, 1 do
			corpo(V3(4.6, 3.3, 1), CFrame.new(x, y + 2.4, z + 0.6 + i * 1.5), banda, B)
		end
		corpo(V3(1.9, 1.7, 2.2), CFrame.new(x, y + 1.4, z - 2.9), rgb(176, 164, 168), B)
		corpo(V3(0.8, 0.8, 0.8), CFrame.new(x, y + 1.25, z - 4.0), rgb(230, 170, 170), B) -- focinho
		for s = -1, 1, 2 do
			corpo(V3(0.55, 0.65, 0.55), CFrame.new(x + s * 0.65, y + 1.9, z - 3.7), Color3.new(0.05, 0.05, 0.05), B)
			corpo(V3(0.2, 0.2, 0.2), CFrame.new(x + s * 0.72, y + 2.1, z - 3.95), Color3.new(1, 1, 1), B) -- brilho do olho
			corpo(V3(0.9, 1.1, 1.3), CFrame.new(x + s * 0.9, y + 2.9, z - 2.6), casca, B) -- orelha
			for i = 0, 1 do
				local pz = z - 0.6 + i * 3
				corpo(V3(0.7, 1.3, 0.9), CFrame.new(x + s * 1.6, y + 0.6, pz), rgb(176, 164, 168), B, { k = "perna", pivo = V3(x + s * 1.6, y + 1.3, pz), fase = (i + (s > 0 and 0 or 1)) * PI, amp = 0.6 })
			end
		end
	end,

	-- joaninha: cupula vermelha redonda com linha central e pintas pretas, cabecinha preta, perninhas
	joaninha = function(corpo, x, y, z)
		local verm, preto, branco = rgb(214, 40, 40), rgb(24, 24, 28), rgb(250, 250, 250)
		local cy, cz = 3.0, z + 0.8
		corpo(V3(6.4, 4.8, 6.6), CFrame.new(x, y + cy, cz), verm, B)
		for i = -3, 3 do -- linha das asas acompanhando a curva da cupula
			local zz = i * 0.9
			local r = math.sqrt(math.max(0, 1 - (zz / 3.3) ^ 2))
			corpo(V3(0.45, 0.45, 0.9), CFrame.new(x, y + cy + 2.4 * r - 0.05, cz + zz), preto, B)
		end
		for _, p in ipairs({ { -1.7, -1.4 }, { 1.7, -1.4 }, { -2.0, 0.9 }, { 2.0, 0.9 }, { -1.0, 2.3 }, { 1.0, 2.3 } }) do
			local q = 1 - (p[1] / 3.2) ^ 2 - (p[2] / 3.3) ^ 2
			if q > 0.05 then corpo(V3(1.2, 0.55, 1.2), CFrame.new(x + p[1], y + cy + 2.4 * math.sqrt(q) - 0.05, cz + p[2]), preto, B) end
		end
		corpo(V3(3.0, 2.3, 2.2), CFrame.new(x, y + cy - 0.1, z - 2.9), preto, B) -- cabecinha
		for s = -1, 1, 2 do
			corpo(V3(0.95, 0.95, 0.6), CFrame.new(x + s * 0.9, y + cy + 0.4, z - 3.8), branco, B)
			corpo(V3(0.45, 0.45, 0.4), CFrame.new(x + s * 0.9, y + cy + 0.4, z - 4.05), preto, B)
			corpo(V3(0.16, 1.7, 0.16), CFrame.new(x + s * 0.6, y + cy + 1.7, z - 3.5) * CFrame.Angles(math.rad(-25), 0, math.rad(s * -20)), preto, BLK, { k = "antena", pivo = V3(x + s * 0.5, y + cy + 0.9, z - 3.3), fase = s })
			for i = 0, 2 do
				local lz = z - 0.6 + i * 1.6
				corpo(V3(0.35, 1.5, 0.35), CFrame.new(x + s * 2.6, y + 0.8, lz) * CFrame.Angles(0, 0, math.rad(s * 15)), preto, BLK, { k = "perna", pivo = V3(x + s * 2.3, y + 1.5, lz), fase = (i + (s > 0 and 0 or 1)) * PI, amp = 0.55 })
			end
		end
	end,

	-- lagarta: cabeca + 6 segmentos redondos alternando verdes, pintas amarelas, pezinhos; onda ao andar
	lagarta = function(corpo, x, y, z)
		local v1, v2, amar, preto = rgb(102, 196, 74), rgb(70, 156, 58), rgb(236, 214, 80), rgb(20, 20, 20)
		for i = 0, 5 do
			local d = 3.5 - i * 0.18
			local zz = z + 0.4 + i * 2.3
			local onda = { k = "ondula", fase = i * 0.9 }
			corpo(V3(d, d * 0.9, d * 1.05), CFrame.new(x, y + d * 0.45 + 0.5, zz), (i % 2 == 0) and v1 or v2, B, onda)
			corpo(V3(0.8, 0.5, 0.8), CFrame.new(x, y + d * 0.9 + 0.38, zz), amar, B, onda)
			for s = -1, 1, 2 do
				corpo(V3(0.7, 0.7, 0.9), CFrame.new(x + s * d * 0.38, y + 0.45, zz), rgb(230, 150, 70), B, { k = "perna", pivo = V3(x + s * d * 0.38, y + 1.1, zz), fase = (i % 2) * PI, amp = 0.6 })
			end
		end
		local cab = { k = "ondula", fase = -0.9 }
		corpo(V3(3.6, 3.3, 3.2), CFrame.new(x, y + 2.5, z - 2.0), rgb(130, 210, 90), B, cab)
		for s = -1, 1, 2 do
			corpo(V3(0.85, 0.95, 0.7), CFrame.new(x + s * 0.95, y + 3.0, z - 3.45), preto, B, cab)
			corpo(V3(0.3, 0.3, 0.3), CFrame.new(x + s * 0.8, y + 3.3, z - 3.75), Color3.new(1, 1, 1), B, cab)
			corpo(V3(0.12, 1.3, 0.12), CFrame.new(x + s * 0.5, y + 4.4, z - 2.6) * CFrame.Angles(math.rad(-20), 0, math.rad(s * -22)), preto, BLK, cab)
		end
		corpo(V3(0.9, 0.4, 0.6), CFrame.new(x, y + 1.5, z - 3.55), preto, B, cab)
	end,

	-- sapo: corpo gordo, barriga clara, olhos saltados NO TOPO, boca larga, patas traseiras dobradas
	sapo = function(corpo, x, y, z)
		local verde, escuro, claro, ouro, preto = rgb(74, 138, 66), rgb(52, 104, 50), rgb(190, 200, 120), rgb(235, 190, 60), rgb(15, 15, 15)
		corpo(V3(8.4, 5.6, 8.2), CFrame.new(x, y + 3.1, z + 0.6), verde, B)
		corpo(V3(6.2, 3.4, 6.0), CFrame.new(x, y + 2.2, z - 0.6), claro, B)
		corpo(V3(5.4, 0.3, 0.5), CFrame.new(x, y + 2.8, z - 3.3), preto, BLK) -- boca larga
		for _, w in ipairs({ { -1.2, 0.2 }, { 1.4, 0.8 }, { -2.2, 2.4 }, { 2.0, 2.6 }, { 0.2, 3.2 } }) do
			local q = 1 - (w[1] / 4.2) ^ 2 - (w[2] / 4.1) ^ 2
			if q > 0.05 then corpo(V3(0.9, 0.6, 0.9), CFrame.new(x + w[1], y + 3.1 + 2.8 * math.sqrt(q) - 0.05, z + 0.6 + w[2]), escuro, B) end
		end
		for s = -1, 1, 2 do
			corpo(V3(2.3, 2.3, 2.3), CFrame.new(x + s * 2.2, y + 5.7, z - 1.6), verde, B) -- globo do olho
			corpo(V3(1.7, 1.7, 1.0), CFrame.new(x + s * 2.2, y + 6.0, z - 2.6), ouro, B)
			corpo(V3(1.0, 1.4, 0.5), CFrame.new(x + s * 2.2, y + 6.0, z - 3.05), preto, B)
			local frente = V3(x + s * 3.0, y + 2.6, z - 2.2)
			corpo(V3(1.2, 2.6, 1.2), CFrame.new(x + s * 3.2, y + 1.3, z - 2.4) * CFrame.Angles(0, 0, math.rad(s * 10)), verde, B, { k = "perna", pivo = frente, fase = (s > 0 and 0 or 1) * PI, amp = 0.4 })
			corpo(V3(2.0, 0.5, 1.8), CFrame.new(x + s * 3.5, y + 0.3, z - 3.2), verde, B, { k = "perna", pivo = frente, fase = (s > 0 and 0 or 1) * PI, amp = 0.4 })
			local anca = V3(x + s * 3.4, y + 2.5, z + 1.5)
			corpo(V3(3.2, 3.4, 6.0), CFrame.new(x + s * 4.1, y + 2.1, z + 2.2), escuro, B, { k = "perna", pivo = anca, amp = 0.5 })
			corpo(V3(1.6, 0.5, 3.6), CFrame.new(x + s * 4.6, y + 0.3, z - 0.2), verde, B, { k = "perna", pivo = anca, amp = 0.5 })
		end
	end,

	-- vespa: abdome listrado amarelo/preto com ferrao, torax preto, cabeca laranja, olhos grandes, 4 asas
	vespa = function(corpo, x, y, z)
		local amarelo, preto, laranja, vidro = rgb(250, 200, 30), rgb(22, 20, 18), rgb(230, 120, 30), rgb(220, 235, 255)
		local cy = 2.6
		corpo(V3(3.4, 3.2, 6.0), CFrame.new(x, y + cy - 0.2, z + 3.4), amarelo, B)
		for _, dz in ipairs({ -1.6, -0.2, 1.2, 2.4 }) do
			local r = math.sqrt(1 - (dz / 3) ^ 2)
			corpo(V3(3.4 * r + 0.15, 3.2 * r + 0.15, 0.85), CFrame.new(x, y + cy - 0.2, z + 3.4 + dz), preto, B)
		end
		corpo(V3(0.5, 0.5, 2.4), CFrame.new(x, y + cy - 1.0, z + 7.5) * CFrame.Angles(math.rad(20), 0, 0), preto, BLK) -- ferrao
		corpo(V3(3.0, 2.9, 3.0), CFrame.new(x, y + cy + 0.1, z - 0.4), preto, B)
		corpo(V3(1.0, 0.6, 2.2), CFrame.new(x, y + cy + 1.5, z - 0.4), laranja, B)
		corpo(V3(2.8, 2.6, 2.4), CFrame.new(x, y + cy + 0.2, z - 2.8), laranja, B)
		corpo(V3(1.2, 0.7, 0.8), CFrame.new(x, y + cy - 0.8, z - 4.0), preto, B)
		for s = -1, 1, 2 do
			corpo(V3(1.2, 1.6, 1.4), CFrame.new(x + s * 1.15, y + cy + 0.6, z - 3.3), preto, B)
			corpo(V3(0.4, 0.4, 0.4), CFrame.new(x + s * 1.3, y + cy + 1.0, z - 3.9), Color3.new(1, 1, 1), B)
			corpo(V3(0.14, 2.0, 0.14), CFrame.new(x + s * 0.6, y + cy + 1.9, z - 3.5) * CFrame.Angles(math.rad(-35), 0, math.rad(s * -20)), preto, BLK, { k = "antena", pivo = V3(x + s * 0.5, y + cy + 1.2, z - 3.3), fase = s })
			local asa1 = corpo(V3(5.0, 0.12, 2.2), CFrame.new(x + s * 3.3, y + cy + 2.2, z - 0.2) * CFrame.Angles(0, 0, math.rad(s * 18)), vidro, BLK, { k = "asa", pivo = V3(x + s * 0.8, y + cy + 1.5, z - 0.2), eixo = "Z", sinal = s, amp = 0.55 })
			asa1.Transparency = 0.45
			local asa2 = corpo(V3(3.8, 0.1, 1.5), CFrame.new(x + s * 2.6, y + cy + 2.0, z + 1.6) * CFrame.Angles(0, 0, math.rad(s * 14)), vidro, BLK, { k = "asa", pivo = V3(x + s * 0.8, y + cy + 1.4, z + 1.6), eixo = "Z", sinal = s, amp = 0.5, fase = 1 })
			asa2.Transparency = 0.5
			for i = 0, 2 do
				local lz = z - 1.4 + i * 1.0
				corpo(V3(0.3, 2.0, 0.3), CFrame.new(x + s * 0.9, y + cy - 1.5, lz) * CFrame.Angles(0, 0, math.rad(s * 12)), preto, BLK, { k = "perna", pivo = V3(x + s * 0.6, y + cy - 0.5, lz), fase = i * 1.3, amp = 0.3 })
			end
		end
	end,

	-- soldado: formiga grande de cabecao e mandibulas enormes que abrem ao atacar
	soldado = function(corpo, x, y, z)
		local k = 1.4
		local verm, escuro, claro, osso = rgb(150, 45, 35), rgb(104, 30, 26), rgb(176, 58, 44), rgb(58, 28, 22)
		local function C(dx, dy, dz) return CFrame.new(x + dx * k, y + dy * k, z + dz * k) end
		local function S(a, b, c) return V3(a * k, b * k, c * k) end
		corpo(S(3.2, 2.9, 4.4), C(0, 2.7, 1.9), verm, B)
		corpo(S(3.35, 2.2, 1.1), C(0, 2.9, 2.9), escuro, B)
		corpo(S(2.2, 2.1, 2.5), C(0, 2.6, -0.7), escuro, B)
		corpo(S(3.8, 3.5, 3.4), C(0, 3.4, -3.3), claro, B) -- cabecao
		for s = -1, 1, 2 do
			local base = V3(s * 1.5, 2.7, -4.6)
			local a, a2 = math.rad(20), math.rad(55)
			local d1 = V3(-s * math.sin(a), 0, -math.cos(a))
			local d2 = V3(-s * math.sin(a2), 0, -math.cos(a2))
			local c1, ponta = base + d1 * 1.6, base + d1 * 3.1
			local c2 = ponta + d2 * 0.9
			local pivo = V3(x + base.X * k, y + base.Y * k, z + base.Z * k)
			local anim = { k = "mandibula", pivo = pivo, eixo = "Y", sinal = s }
			corpo(S(0.9, 0.8, 3.2), CFrame.new(x + c1.X * k, y + c1.Y * k, z + c1.Z * k) * CFrame.Angles(0, s * a, 0), osso, BLK, anim)
			corpo(S(0.6, 0.6, 1.8), CFrame.new(x + c2.X * k, y + c2.Y * k, z + c2.Z * k) * CFrame.Angles(0, s * a2, 0), osso, BLK, anim)
			corpo(S(0.9, 1.1, 0.8), C(s * 1.0, 3.9, -4.5), Color3.new(0.05, 0.05, 0.05), B)
			corpo(S(0.25, 2.2, 0.25), C(s * 0.8, 5.0, -4.2) * CFrame.Angles(math.rad(-30), 0, math.rad(s * -26)), escuro, BLK, { k = "antena", pivo = V3(x + s * 0.8 * k, y + 4.4 * k, z - 4.0 * k), fase = s })
			for i = 0, 2 do
				local lz = -1.7 + i * 1.55
				local anim2 = { k = "perna", pivo = V3(x + s * 1.2 * k, y + 2.6 * k, z + lz * k), fase = (i + (s > 0 and 0 or 1)) * PI, amp = 0.5 }
				corpo(S(0.42, 2.6, 0.42), C(s * 1.75, 1.9, lz) * CFrame.Angles(0, 0, math.rad(s * 52)), escuro, BLK, anim2)
				corpo(S(0.36, 2.3, 0.36), C(s * 2.85, 0.85, lz) * CFrame.Angles(0, 0, math.rad(s * -18)), escuro, BLK, anim2)
			end
		end
	end,

	-- pulgao: bolinha verde bem pequena, cabecinha, sifunculos e pernas finas
	pulgao = function(corpo, x, y, z)
		local verde, claro, preto = rgb(150, 214, 92), rgb(196, 236, 140), rgb(30, 60, 20)
		corpo(V3(3.0, 2.8, 3.6), CFrame.new(x, y + 1.7, z + 0.5), verde, B)
		corpo(V3(1.6, 0.9, 2.0), CFrame.new(x, y + 2.9, z + 0.2), claro, B)
		corpo(V3(1.7, 1.5, 1.5), CFrame.new(x, y + 1.6, z - 1.7), rgb(110, 176, 70), B)
		for s = -1, 1, 2 do
			corpo(V3(0.55, 0.55, 0.55), CFrame.new(x + s * 0.6, y + 1.9, z - 2.3), preto, B)
			corpo(V3(0.2, 0.2, 0.2), CFrame.new(x + s * 0.68, y + 2.05, z - 2.55), Color3.new(1, 1, 1), B) -- brilho do olho
			corpo(V3(0.3, 0.9, 0.3), CFrame.new(x + s * 0.8, y + 2.7, z + 1.8) * CFrame.Angles(math.rad(15), 0, math.rad(s * -10)), preto, BLK)
			corpo(V3(0.1, 1.4, 0.1), CFrame.new(x + s * 0.4, y + 2.9, z - 2.0) * CFrame.Angles(math.rad(-30), 0, math.rad(s * -20)), preto, BLK, { k = "antena", pivo = V3(x + s * 0.3, y + 2.3, z - 1.9), fase = s })
			for i = 0, 2 do
				local lz = z - 0.6 + i * 1.2
				corpo(V3(0.2, 1.1, 0.2), CFrame.new(x + s * 1.5, y + 0.55, lz) * CFrame.Angles(0, 0, math.rad(s * 20)), preto, BLK, { k = "perna", pivo = V3(x + s * 1.2, y + 1.0, lz), fase = (i + (s > 0 and 0 or 1)) * PI, amp = 0.8 })
			end
		end
	end,

	-- girino (QG-018): cabeca-corpo redonda e escura, olhos saltados em cima, barriga clara, cauda achatada que ondula
	girino = function(corpo, x, y, z)
		local escuro, medio, barriga, barbatana, preto = rgb(46, 62, 40), rgb(74, 96, 52), rgb(176, 190, 130), rgb(120, 150, 100), rgb(10, 12, 10)
		corpo(V3(4.6, 3.8, 5.0), CFrame.new(x, y + 2.2, z - 0.4), escuro, B)
		corpo(V3(3.4, 2.2, 3.8), CFrame.new(x, y + 1.4, z - 0.2), barriga, B)
		corpo(V3(2.6, 0.5, 2.2), CFrame.new(x, y + 3.9, z - 0.8), medio, B) -- dorso mais claro
		corpo(V3(1.6, 0.35, 0.5), CFrame.new(x, y + 2.0, z - 2.85), preto, BLK) -- boca
		for s = -1, 1, 2 do
			corpo(V3(1.4, 1.4, 1.4), CFrame.new(x + s * 1.2, y + 3.8, z - 1.7), escuro, B) -- globo do olho
			corpo(V3(1.0, 1.0, 0.7), CFrame.new(x + s * 1.25, y + 3.95, z - 2.3), Color3.new(0.95, 0.95, 0.85), B)
			corpo(V3(0.55, 0.65, 0.4), CFrame.new(x + s * 1.25, y + 3.95, z - 2.65), preto, B)
			corpo(V3(0.9, 0.7, 1.1), CFrame.new(x + s * 2.0, y + 1.3, z + 1.3), medio, B, { k = "perna", pivo = V3(x + s * 1.6, y + 1.8, z + 1.2), fase = s * 1.5, amp = 0.5 }) -- pernas traseiras em broto
		end
		-- cauda: 3 segmentos que afinam, com barbatana translucida
		for i = 0, 2 do
			local zz = z + 2.9 + i * 1.9
			local d = 2.6 - i * 0.7
			local a = { k = "cauda", pivo = V3(x, y + 2.2, z + 2.4), fase = i * 0.7, amp = 0.28 + i * 0.2 }
			corpo(V3(d * 0.8, d, 2.2), CFrame.new(x, y + 2.1, zz), escuro, B, a)
			local fb = corpo(V3(0.18, d * 1.8, 2.0), CFrame.new(x, y + 2.1, zz + 0.2), barbatana, BLK, a)
			fb.Transparency = 0.45
		end
	end,

	-- barata-d'agua (QG-018): casco oval achatado marrom com linha central, cabeca pequena com olhos, patas dianteiras
	-- de captura, rostro (bico) para baixo e pernas de remo; tubinhos de respirar na traseira
	barata = function(corpo, x, y, z)
		local marrom, escuro, claro, osso = rgb(112, 82, 50), rgb(66, 48, 32), rgb(168, 134, 88), rgb(214, 196, 150)
		corpo(V3(6.2, 2.2, 9.2), CFrame.new(x, y + 2.3, z + 1.8), marrom, B) -- casco
		corpo(V3(0.5, 0.45, 8.2), CFrame.new(x, y + 3.35, z + 1.8), escuro, BLK) -- linha das asas
		corpo(V3(5.2, 1.0, 7.4), CFrame.new(x, y + 3.1, z + 2.0), claro, B)
		corpo(V3(3.6, 1.8, 2.6), CFrame.new(x, y + 2.3, z - 2.6), escuro, B) -- torax / pescoco
		corpo(V3(3.0, 1.9, 2.6), CFrame.new(x, y + 2.4, z - 4.1), marrom, B) -- cabeca
		corpo(V3(0.9, 0.8, 2.0), CFrame.new(x, y + 1.3, z - 5.2) * CFrame.Angles(math.rad(25), 0, 0), osso, BLK) -- rostro
		for _, dz in ipairs({ 5.2, 5.9 }) do
			corpo(V3(0.35, 0.3, 2.2), CFrame.new(x + (dz - 5.55) * 1.4, y + 2.2, z + dz + 1.2), osso, BLK) -- tubos de respirar
		end
		for s = -1, 1, 2 do
			corpo(V3(1.3, 1.3, 1.1), CFrame.new(x + s * 1.2, y + 3.0, z - 4.6), claro, B)
			corpo(V3(0.6, 0.6, 0.4), CFrame.new(x + s * 1.3, y + 3.1, z - 5.1), Color3.new(0.04, 0.04, 0.04), B)
			corpo(V3(0.16, 2.0, 0.16), CFrame.new(x + s * 0.7, y + 3.6, z - 5.2) * CFrame.Angles(math.rad(-40), 0, math.rad(s * -20)), escuro, BLK, { k = "antena", pivo = V3(x + s * 0.6, y + 2.9, z - 4.9), fase = s })
			-- pata dianteira de captura: femur grosso + garra curva
			local ombro = V3(x + s * 2.0, y + 2.0, z - 3.2)
			local anim = { k = "perna", pivo = ombro, fase = (s > 0 and 0 or 1) * PI, amp = 0.18 }
			corpo(V3(1.3, 1.3, 3.6), CFrame.new(x + s * 2.3, y + 1.9, z - 4.8) * CFrame.Angles(0, math.rad(s * -12), 0), marrom, B, anim)
			corpo(V3(0.6, 0.6, 2.4), CFrame.new(x + s * 1.9, y + 1.5, z - 7.0) * CFrame.Angles(math.rad(-20), math.rad(s * 30), 0), osso, BLK, anim)
			for i = 0, 2 do -- 3 pernas de remo por lado
				local lz = z + 0.4 + i * 2.2
				local a = { k = "perna", pivo = V3(x + s * 2.6, y + 2.0, lz), fase = (i + (s > 0 and 0 or 1)) * PI, amp = 0.55 }
				corpo(V3(0.4, 0.4, 3.6), CFrame.new(x + s * 4.2, y + 1.6, lz) * CFrame.Angles(0, math.rad(s * 22), math.rad(s * 10)), escuro, BLK, a)
				corpo(V3(0.35, 1.9, 0.35), CFrame.new(x + s * 5.6, y + 0.8, lz + 0.6) * CFrame.Angles(0, 0, math.rad(s * -20)), escuro, BLK, a)
			end
		end
	end,
}

local function rot(eixo, a)
	if eixo == "Y" then return CFrame.Angles(0, a, 0) elseif eixo == "Z" then return CFrame.Angles(0, 0, a) end
	return CFrame.Angles(a, 0, 0)
end

local function spawnAnt(x, z, def)
	def = def or VARIANTES.operaria
	local y = groundY(x, z) + (def.voo or 0)
	local m = Instance.new("Model"); m.Name = "FormigaOperaria"; m.Parent = folder
	local brown, dark = Color3.fromRGB(165, 82, 45), Color3.fromRGB(120, 55, 32)
	local root = part(m, Vector3.new(2, 2, 2), CFrame.new(x, y + 2.4, z), brown, Enum.PartType.Ball)
	root.Transparency = 1; root.Name = "Root"; root.Anchored = true
	-- Tronco: peca invisivel animada (balanco, pulo, avanco do ataque); o corpo rigido pendura nela
	local tronco = part(m, Vector3.new(0.5, 0.5, 0.5), root.CFrame, brown)
	tronco.Transparency = 1; tronco.Name = "Tronco"
	local wt = Instance.new("Weld"); wt.Part0 = root; wt.Part1 = tronco; wt.Parent = tronco
	local anim = { tronco = wt, partes = {}, estrelas = nil, topo = 6 }
	local function anexar(q, a)
		if a then
			local w = Instance.new("Weld"); w.Part0 = tronco; w.Part1 = q
			w.C0 = tronco.CFrame:ToObjectSpace(q.CFrame); w.Parent = q
			table.insert(anim.partes, {
				w = w, c0 = w.C0, k = a.k, fase = a.fase or 0, amp = a.amp or 0.5, eixo = a.eixo or "X", sinal = a.sinal or 1,
				piv = a.pivo and tronco.CFrame:PointToObjectSpace(a.pivo) or Vector3.zero,
			})
		else
			local w = Instance.new("WeldConstraint"); w.Part0 = tronco; w.Part1 = q; w.Parent = q
		end
	end
	local function weld(p) anexar(p) end
	local function corpo(size, cf, cor, forma, a)
		local q = part(m, size, cf, cor, forma or Enum.PartType.Ball)
		q.Name = def.forma and "Parte" or "Corpo" -- "Corpo" = recolorivel por def.cor (formiga generica)
		anexar(q, a)
		return q
	end
	if def.forma then
		FORMAS[def.forma](corpo, x, y + 0.4, z)
	else
		corpo(Vector3.new(3.2, 2.9, 4.4), CFrame.new(x, y + 2.7, z + 1.9), brown) -- abdomen
		corpo(Vector3.new(3.35, 2.2, 1.1), CFrame.new(x, y + 2.9, z + 2.9), dark) -- listra abdomen
		corpo(Vector3.new(2.2, 2.1, 2.5), CFrame.new(x, y + 2.6, z - 0.7), dark) -- torax
		corpo(Vector3.new(2.9, 2.7, 2.7), CFrame.new(x, y + 3.5, z - 3.1), brown) -- cabeca
		corpo(Vector3.new(1.5, 1.1, 1.2), CFrame.new(x, y + 2.9, z - 4.4), dark) -- focinho/mandibula
		for side = -1, 1, 2 do
			weld(part(m, Vector3.new(0.85, 1.05, 0.85), CFrame.new(x + side * 0.85, y + 4, z - 4.15), Color3.new(1, 1, 1), Enum.PartType.Ball)) -- olho branco
			weld(part(m, Vector3.new(0.45, 0.6, 0.45), CFrame.new(x + side * 0.85, y + 4.05, z - 4.55), Color3.new(0.05, 0.05, 0.05), Enum.PartType.Ball)) -- pupila
			-- antena em 2 segmentos com bolinha na ponta
			anexar(part(m, Vector3.new(0.28, 2.2, 0.28), CFrame.new(x + side * 0.75, y + 5.3, z - 3.7) * CFrame.Angles(math.rad(-30), 0, math.rad(side * 28)), dark, BLK), { k = "antena", pivo = V3(x + side * 0.6, y + 4.3, z - 3.5), fase = side })
			weld(part(m, Vector3.new(0.55, 0.55, 0.55), CFrame.new(x + side * 1.55, y + 6.25, z - 4.35), dark, Enum.PartType.Ball))
			-- 3 pernas por lado, 2 segmentos colados no torax, balancam ao andar
			for i = 0, 2 do
				local lz = z - 1.7 + i * 1.55
				local a = { k = "perna", pivo = V3(x + side * 1.2, y + 2.6, lz), fase = (i + (side > 0 and 0 or 1)) * PI, amp = 0.5 }
				anexar(part(m, Vector3.new(0.42, 2.6, 0.42), CFrame.new(x + side * 1.75, y + 1.9, lz) * CFrame.Angles(0, 0, math.rad(side * 52)), dark, BLK), a)
				anexar(part(m, Vector3.new(0.36, 2.3, 0.36), CFrame.new(x + side * 2.85, y + 0.85, lz) * CFrame.Angles(0, 0, math.rad(side * -18)), dark, BLK), a)
				anexar(part(m, Vector3.new(0.8, 0.35, 0.8), CFrame.new(x + side * 3.25, y + 0.18, lz), dark, Enum.PartType.Ball), a) -- pezinho
			end
		end
		local folha = part(m, Vector3.new(4.4, 0.22, 2.9), CFrame.new(x, y + 5.15, z + 1.1) * CFrame.Angles(math.rad(-26), 0, math.rad(12)), Color3.fromRGB(80, 170, 60))
		folha.Name = "Folha"
		weld(folha)
	end -- formas proprias vs corpo de formiga
	-- QG-023: acabamento por especie (so propriedades; sem partes extras alem de 1 sombra)
	local verniz = { joaninha = 0.18, vespa = 0.1, soldado = 0.1, barata = 0.12, tatu = 0.05 } -- carapaca lustrosa
	local molhado = { sapo = 0.1, girino = 0.14, lagarta = 0.04 } -- pele umida
	local rf = def.forma and (verniz[def.forma] or molhado[def.forma]) or 0.1
	for _, q in ipairs(m:GetChildren()) do
		if q:IsA("BasePart") and q.Transparency == 0 and q ~= root and q.Material == Enum.Material.SmoothPlastic and q.Name ~= "Estrela" then
			local c = q.Color
			if c.R + c.G + c.B > 0.12 and c.R + c.G + c.B < 2.7 then q.Reflectance = rf end -- olho preto/branco ficam foscos
		end
	end
	local bbCf, bbSize = m:GetBoundingBox()
	anim.topo = bbCf.Position.Y + bbSize.Y / 2 - root.Position.Y
	-- sombra de contato (1 disco achatado preso a raiz): ancora a criatura no chao e ajuda a ler a silhueta
	local sombra = part(m, Vector3.new(0.12, math.clamp(bbSize.X * 0.9, 3, 14), math.clamp(bbSize.Z * 0.8, 3, 14)), CFrame.new(bbCf.Position.X, y + 0.45, bbCf.Position.Z) * CFrame.Angles(0, 0, math.rad(90)), Color3.new(0.04, 0.05, 0.03), Enum.PartType.Cylinder)
	sombra.Name = "Sombra"; sombra.Transparency = 0.62; sombra.CastShadow = false; sombra.Material = Enum.Material.SmoothPlastic
	local ws = Instance.new("WeldConstraint"); ws.Part0 = root; ws.Part1 = sombra; ws.Parent = sombra
	-- nome/barra so de perto
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(92, 30); bb.MaxDistance = 38; bb.StudsOffset = Vector3.new(0, anim.topo + 1.6, 0); bb.AlwaysOnTop = true; bb.Parent = root
	local name = Instance.new("TextLabel")
	name.Size = UDim2.new(1, 0, 0, 18); name.BackgroundTransparency = 1; name.Text = "Formiga Operaria"
	name.Font = Enum.Font.GothamBold; name.TextSize = 14; name.TextColor3 = Color3.new(1, 1, 1); name.TextStrokeTransparency = 0.3; name.Parent = bb
	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -16, 0, 9); barBg.Position = UDim2.fromOffset(8, 20)
	barBg.BackgroundColor3 = Color3.fromRGB(40, 20, 20); barBg.BorderSizePixel = 0; barBg.Parent = bb
	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromScale(1, 1); bar.BackgroundColor3 = Color3.fromRGB(230, 60, 50); bar.BorderSizePixel = 0; bar.Parent = barBg
	local ant = { model = m, root = root, hp = def.hp, maxHp = def.hp, dmg = def.dmg, drop = def.drop, killKey = def.killKey, bar = bar, home = Vector3.new(x, y + 2.4, z), target = nil, biteAt = 0, stunUntil = 0, wanderAt = 0, dest = nil, def = def, modo = def.modo, fleeUntil = 0, fleeFrom = nil, provocadoAte = 0, ang = rng:NextNumber(0, math.pi * 2), biting = false,
		anim = anim, mov = 0, movAt = 0, hitAt = 0, golpeAt = 0, biteStart = 0, fase = rng:NextNumber(0, 6) }
	m.Name = def.nome
	m:SetAttribute("Especie", def.key) -- QG-012: Descobertas.server (escaneamento) le a especie
	for _, q in ipairs(m:GetDescendants()) do
		if q:IsA("TextLabel") and q.Text == "Formiga Operaria" then q.Text = def.nome end
		if def.cor and not def.forma and q:IsA("BasePart") and q.Name == "Corpo" then q.Color = def.cor end
	end
	table.insert(ants, ant)
	return ant
end

-- estrelinhas girando sobre a cabeca de quem esta atordoada
local function criarEstrelas(ant)
	local lista = {}
	for i = 1, 3 do
		local a = part(ant.model, Vector3.new(0.9, 0.9, 0.2), ant.root.CFrame, Color3.fromRGB(255, 235, 90))
		a.Material = Enum.Material.Neon; a.Name = "Estrela"
		local b = part(ant.model, Vector3.new(0.9, 0.9, 0.2), ant.root.CFrame * CFrame.Angles(0, 0, math.rad(45)), Color3.fromRGB(255, 235, 90))
		b.Material = Enum.Material.Neon; b.Name = "Estrela"
		local w = Instance.new("WeldConstraint"); w.Part0 = a; w.Part1 = b; w.Parent = b
		local j = Instance.new("Weld"); j.Part0 = ant.root; j.Part1 = a; j.Parent = a
		lista[i] = j
	end
	return lista
end

-- dano: pisca em vermelho 3x
local function piscar(ant)
	ant.hitAt = os.clock()
	local h = Instance.new("Highlight")
	h.Adornee = ant.model; h.FillColor = Color3.fromRGB(255, 70, 60); h.OutlineTransparency = 1; h.FillTransparency = 1; h.Parent = ant.model
	task.spawn(function()
		for _ = 1, 3 do
			h.FillTransparency = 0.25; task.wait(0.07)
			h.FillTransparency = 1; task.wait(0.07)
		end
		h:Destroy()
	end)
end

local function animar(ant, t)
	local A, def = ant.anim, ant.def
	local movendo = (t - ant.movAt) < 0.5
	ant.mov += ((movendo and 1 or 0) - ant.mov) * 0.4
	local mov = ant.mov
	local salto = def.andar == "salto"
	local ciclo = t * (def.ritmo or 9) + ant.fase
	local atordoada = t < ant.stunUntil
	local bob, roll, pitch, recuo = 0, 0, 0, 0
	if def.andar == "nado" then -- QG-018: girino flutua e balanca de leve; nadando, mais forte
		bob = math.sin(t * 2.4 + ant.fase) * (0.15 + 0.2 * mov)
		roll = math.sin(ciclo) * 0.1 * mov
	elseif salto then
		bob = math.abs(math.sin(ciclo * 0.5)) * 1.7 * mov
		pitch = -math.sin(ciclo * 0.5) * 0.22 * mov
	else
		bob = math.abs(math.sin(ciclo)) * 0.22 * mov
		roll = math.sin(ciclo) * 0.09 * mov
	end
	bob += math.sin(t * 2.2 + ant.fase) * 0.05
	if def.voo then bob += math.sin(t * 3 + ant.fase) * 0.45 end
	local abertura = 0
	if ant.biting then -- prepara o bote: recua e empina
		local p = math.clamp((t - ant.biteStart) / 0.55, 0, 1)
		recuo = 0.9 * p; pitch += 0.25 * p; abertura = p
	elseif t - ant.golpeAt < 0.28 then -- avanca no golpe
		local p = math.sin((t - ant.golpeAt) / 0.28 * PI)
		recuo = -3.2 * p; pitch -= 0.35 * p
	end
	if t - ant.hitAt < 0.18 then recuo += 1.2; roll += 0.2 end
	if atordoada then roll += math.sin(t * 7) * 0.25; pitch += 0.1 end
	A.tronco.C0 = CFrame.new(0, bob, recuo) * CFrame.Angles(pitch, 0, roll)
	for _, p in ipairs(A.partes) do
		local k, off = p.k, nil
		if k == "perna" then
			local ang
			if salto then ang = math.sin(ciclo * 0.5) * p.amp * mov else ang = math.sin(ciclo + p.fase) * p.amp * mov end
			off = CFrame.new(p.piv) * CFrame.Angles(ang, 0, 0) * CFrame.new(-p.piv)
		elseif k == "asa" then
			local ang = p.sinal * math.sin(t * 20 + p.fase) * p.amp
			off = CFrame.new(p.piv) * CFrame.Angles(0, 0, ang) * CFrame.new(-p.piv)
		elseif k == "antena" then
			off = CFrame.new(p.piv) * CFrame.Angles(math.sin(t * 2.6 + p.fase * 2) * 0.18, 0, 0) * CFrame.new(-p.piv)
		elseif k == "ondula" then
			off = CFrame.new(0, math.sin(t * 6 - p.fase) * 0.55 * mov + math.sin(t * 2 - p.fase) * 0.06, 0)
		elseif k == "cauda" then -- QG-018: cauda do girino ondula de lado, mais rapido ao nadar
			off = CFrame.new(p.piv) * rot("Y", math.sin(t * (5 + 6 * mov) - p.fase) * p.amp) * CFrame.new(-p.piv)
		elseif k == "mandibula" then
			local ang = -p.sinal * (0.12 + abertura * 0.6 + math.sin(t * 2) * 0.05)
			off = CFrame.new(p.piv) * rot("Y", ang) * CFrame.new(-p.piv)
		end
		if off then p.w.C0 = off * p.c0 end
	end
	if atordoada then
		if not A.estrelas then A.estrelas = criarEstrelas(ant) end
		for i, j in ipairs(A.estrelas) do
			local a = t * 5 + i * 2.094
			j.C0 = CFrame.new(math.cos(a) * 2.2, A.topo + 0.9 + bob, math.sin(a) * 2.2) * CFrame.Angles(0, t * 4, 0)
		end
	elseif A.estrelas then
		for _, q in ipairs(ant.model:GetChildren()) do
			if q.Name == "Estrela" then q:Destroy() end
		end
		A.estrelas = nil
	end
end

-- laco de animacao: so criaturas a menos de 130 studs de algum jogador (Weld C0 ~16x/s)
task.spawn(function()
	while true do
		task.wait(0.06)
		local t = os.clock()
		local pontos = {}
		for _, pl in ipairs(Players:GetPlayers()) do
			local r = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
			if r then table.insert(pontos, r.Position) end
		end
		if #pontos > 0 then
			for _, ant in ipairs(ants) do
				if ant.hp > 0 and ant.model.Parent and ant.anim then
					local p = ant.root.Position
					for _, q in ipairs(pontos) do
						if (q - p).Magnitude < 130 then
							animar(ant, t)
							break
						end
					end
				end
			end
		end
	end
end)

return { spawnAnt = spawnAnt, piscar = piscar }
end
