-- Fundo do quintal: varanda com piso vermelhao, degrau, parede da casa, porta, pilares,
-- cano de PVC pingando na rachadura, vaso tombado, cercas de madeira e limites invisiveis.
local Kit = require(script.Parent:WaitForChild("Kit"))

local M = {}
local Mat = Enum.Material
local rgb = Color3.fromRGB

local FRENTE = Kit.FRENTE_VARANDA -- -260
local TOPO = 50 -- altura do piso da varanda
local FUNDO = -440 -- parede da casa
local LARG = Kit.LIMITE_X * 2 + 48 -- QG-006: largura da varanda acompanha o mapa (era 700)

local function varanda(root: Instance)
	local f = Kit.pasta(root, "Varanda")
	local prof = FRENTE - FUNDO
	local cz = (FRENTE + FUNDO) / 2
	Kit.new(f, Vector3.new(LARG, TOPO, prof), CFrame.new(0, TOPO / 2, cz), rgb(196, 190, 178), Mat.Concrete, { name = "Laje", shadow = true })
	Kit.new(f, Vector3.new(LARG, 1.4, prof - 2), CFrame.new(0, TOPO + 0.7, cz - 1), rgb(158, 66, 50), Mat.CeramicTiles, { name = "PisoVermelhao" })
	Kit.new(f, Vector3.new(LARG, 3, 4), CFrame.new(0, TOPO - 0.5, FRENTE + 1), rgb(176, 170, 160), Mat.Concrete, { name = "Pingadeira", shadow = true })
	-- encardido da base (terra respingada)
	local rngE = Random.new(616) -- QG-023b: terra respingada em manchas (antes faixa reta de 700+ studs)
	for i = 1, 14 do
		Kit.elipse(f, Vector3.new(rngE:NextNumber(40, 90), rngE:NextNumber(7, 14), 1.2), CFrame.new(-LARG / 2 + (i - 0.5) * LARG / 14 + rngE:NextNumber(-12, 12), rngE:NextNumber(3, 6), FRENTE + 0.5), rgb(128, 104, 82):Lerp(rgb(96, 78, 60), rngE:NextNumber(0, 0.5)), Mat.Concrete, { name = "Encardido" })
	end
	-- degrau
	Kit.new(f, Vector3.new(320, 25, 40), CFrame.new(-180, 12.5, FRENTE + 20), rgb(186, 180, 168), Mat.Concrete, { name = "Degrau", shadow = true })
	Kit.new(f, Vector3.new(320, 1.2, 40), CFrame.new(-180, 25.6, FRENTE + 20), rgb(150, 62, 48), Mat.CeramicTiles, { name = "PisoDegrau" })
	-- pilares da varanda (sobem para fora da vista)
	for _, x in { -(Kit.LIMITE_X - 40), -200, 200, Kit.LIMITE_X - 40 } do -- QG-007: varanda mais larga, 4 pilares
		Kit.new(f, Vector3.new(34, 760, 34), CFrame.new(x, TOPO + 380, FRENTE - 20), rgb(236, 230, 214), Mat.Plaster, { name = "Pilar", shadow = true })
		Kit.new(f, Vector3.new(42, 10, 42), CFrame.new(x, TOPO + 5, FRENTE - 20), rgb(200, 194, 180), Mat.Concrete, { name = "BasePilar" })
	end
end

local function parede(root: Instance)
	local f = Kit.pasta(root, "ParedeCasa")
	Kit.new(f, Vector3.new(LARG + 300, 800, 20), CFrame.new(0, 400, FUNDO - 10), rgb(232, 218, 186), Mat.Plaster, { name = "Parede", shadow = true })
	Kit.new(f, Vector3.new(LARG, 22, 4), CFrame.new(0, TOPO + 11, FUNDO + 2), rgb(116, 92, 72), Mat.Wood, { name = "Rodape" })
	-- faixa de umidade na base da parede
	-- QG-023b: manchas de umidade irregulares (antes uma faixa retangular de 700+ studs)
	local rngU = Random.new(515)
	for i = 1, 12 do
		local w = rngU:NextNumber(50, 110)
		Kit.elipse(f, Vector3.new(w, rngU:NextNumber(24, 44), 1), CFrame.new(-LARG / 2 + (i - 0.5) * LARG / 12 + rngU:NextNumber(-20, 20), TOPO + rngU:NextNumber(30, 46), FUNDO + 0.6), rgb(206, 192, 160):Lerp(rgb(170, 154, 124), rngU:NextNumber(0, 0.5)), Mat.Plaster, { name = "Umidade" })
	end
	-- porta de madeira com batente e soleira
	local px = -110
	Kit.new(f, Vector3.new(170, 470, 4), CFrame.new(px, TOPO + 235, FUNDO + 2), rgb(112, 74, 48), Mat.WoodPlanks, { name = "Porta" })
	Kit.new(f, Vector3.new(12, 490, 8), CFrame.new(px - 91, TOPO + 245, FUNDO + 4), rgb(240, 236, 226), Mat.Wood, { name = "Batente" })
	Kit.new(f, Vector3.new(12, 490, 8), CFrame.new(px + 91, TOPO + 245, FUNDO + 4), rgb(240, 236, 226), Mat.Wood, { name = "Batente" })
	Kit.new(f, Vector3.new(190, 5, 26), CFrame.new(px, TOPO + 2.5, FUNDO + 13), rgb(120, 116, 110), Mat.Granite, { name = "Soleira" })
	Kit.new(f, Vector3.new(14, 14, 10), CFrame.new(px + 66, TOPO + 220, FUNDO + 6), rgb(196, 170, 90), Mat.Metal, { name = "Macaneta", reflectance = 0.2 })
	-- tapete
	-- QG-023b: capacho com borda de franja (antes bloco liso)
	local capacho = CFrame.new(px, TOPO + 2, FUNDO + 70) * CFrame.Angles(0, math.rad(4), 0)
	Kit.new(f, Vector3.new(150, 1.2, 70), capacho, rgb(120, 96, 70), Mat.Fabric, { name = "Capacho" })
	Kit.new(f, Vector3.new(128, 1.4, 48), capacho * CFrame.new(0, 0.1, 0), rgb(96, 72, 50), Mat.Fabric, { name = "MiolioCapacho", collide = false })
	for i = -6, 6 do
		Kit.new(f, Vector3.new(2.2, 0.8, 9), capacho * CFrame.new(i * 11.5, 0.2, 39), rgb(150, 124, 92), Mat.Fabric, { name = "FranjaCapacho", collide = false })
	end
end

local function cano(root: Instance)
	local f = Kit.pasta(root, "CanoPVC")
	local x = 64
	Kit.cilindro(f, Vector3.new(x, 9, FRENTE - 4), Vector3.new(x, 9, FRENTE + 12), 9, rgb(226, 226, 220), Mat.SmoothPlastic, { name = "Cano", shadow = true })
	Kit.disco(f, Vector3.new(x, 9, FRENTE + 12.1), 6.5, 0.4, rgb(38, 40, 40), Mat.SmoothPlastic, { name = "BocaCano", collide = false }, CFrame.Angles(math.rad(90), 0, 0))
	-- fio d'agua caindo na rachadura
	Kit.cilindro(f, Vector3.new(x, 7, FRENTE + 13), Vector3.new(x + 0.5, -5, FRENTE + 15), 2.4, rgb(170, 210, 225), Mat.Glass, { name = "FioAgua", collide = false, transparency = 0.35 })
	-- limo verde embaixo do cano
	for i, m in { { 0, 4, 12 }, { -7, 2.5, 8 }, { 6, 3, 7 } } do -- QG-023b: limo em manchas arredondadas (era uma placa em pe)
		Kit.elipse(f, Vector3.new(m[3], m[3] * 0.7, 1.6), CFrame.new(x + m[1], m[2], FRENTE + 0.6), i == 2 and rgb(86, 114, 56) or rgb(70, 96, 50), Mat.Grass, { name = "Limo" })
	end
end

local function vasos(root: Instance, plantas)
	local f = Kit.pasta(root, "Vasos")
	local terracota = rgb(176, 92, 58)
	-- vaso tombado: terra derramou e virou rampa (ver Terreno.rampas)
	local c = Vector3.new(-262, TOPO + 26, -300)
	local cf = CFrame.new(c) * CFrame.Angles(0, math.rad(-80), 0) -- boca virada para o quintal (+Z)
	Kit.new(f, Vector3.new(70, 52, 52), cf, terracota, Mat.Slate, { name = "VasoTombado", shape = Enum.PartType.Cylinder, shadow = true })
	Kit.new(f, Vector3.new(6, 58, 58), cf * CFrame.new(33, 0, 0), rgb(160, 82, 50), Mat.Slate, { name = "BordaVaso", shape = Enum.PartType.Cylinder })
	Kit.new(f, Vector3.new(1, 46, 46), cf * CFrame.new(36.2, 0, 0), rgb(84, 62, 44), Mat.Ground, { name = "TerraVaso", shape = Enum.PartType.Cylinder, collide = false })
	-- vaso em pe com folhagem
	local v = Vector3.new(170, TOPO, -340)
	Kit.disco(f, v + Vector3.new(0, 30, 0), 64, 60, terracota, Mat.Slate, { name = "Vaso", shadow = true })
	Kit.disco(f, v + Vector3.new(0, 62, 0), 70, 6, rgb(160, 82, 50), Mat.Slate, { name = "BordaVaso" })
	Kit.disco(f, v + Vector3.new(0, 64.2, 0), 60, 1, rgb(84, 62, 44), Mat.Ground, { name = "TerraVaso" })
	if plantas then
		plantas.folhaLarga(f, v + Vector3.new(0, 64, 0), 1.3, Random.new(77))
	end
end

local function cercas(root: Instance)
	local f = Kit.pasta(root, "Cerca")
	local rng = Random.new(808)
	local madeira = rgb(150, 122, 92)
	for _, lado in { -1, 1 } do
		local x = lado * (Kit.LIMITE_X + 14) -- QG-006: era 340
		local z = -210
		while z < Kit.LIMITE_Z_SUL + 40 do
			local h = rng:NextNumber(250, 275)
			local cor = Kit.varia(madeira, rng, 0.06)
			local inc = CFrame.Angles(math.rad(rng:NextNumber(-1.5, 1.5)), 0, math.rad(rng:NextNumber(-1.2, 1.2)))
			local base = CFrame.new(x, -8, z) * inc
			Kit.new(f, Vector3.new(6, h, 30), base * CFrame.new(0, h / 2, 0), cor, Mat.WoodPlanks, { name = "Ripa", shadow = true })
			-- ponta em diamante
			Kit.new(f, Vector3.new(6, 21.2, 21.2), base * CFrame.new(0, h, 0) * CFrame.Angles(math.rad(45), 0, 0), cor, Mat.WoodPlanks, { name = "PontaRipa" })
			z += rng:NextNumber(44, 48)
		end
		for _, y in { 60, 200 } do
			Kit.new(f, Vector3.new(6, 18, Kit.LIMITE_Z_SUL + 260), CFrame.new(x + lado * 6, y, (Kit.LIMITE_Z_SUL - 210) / 2), rgb(128, 102, 76), Mat.WoodPlanks, { name = "Travessa" })
		end
	end
end

local function limites(root: Instance)
	local f = Kit.pasta(root, "Limites")
	local o = { name = "LimiteInvisivel", transparency = 1 }
	-- QG-006: comprimentos derivados dos limites (cobrem da parede da casa ao fundo sul)
	local zc, comp = (Kit.LIMITE_Z_SUL + 10 + FUNDO) / 2, Kit.LIMITE_Z_SUL + 10 - FUNDO + 40
	Kit.new(f, Vector3.new(4, 600, comp), CFrame.new(-Kit.LIMITE_X - 6, 300, zc), Color3.new(), nil, o)
	Kit.new(f, Vector3.new(4, 600, comp), CFrame.new(Kit.LIMITE_X + 6, 300, zc), Color3.new(), nil, o)
	Kit.new(f, Vector3.new(Kit.LIMITE_X * 2 + 40, 600, 4), CFrame.new(0, 300, Kit.LIMITE_Z_SUL + 10), Color3.new(), nil, o)
end

function M.build(root: Instance, plantas)
	varanda(root)
	parede(root)
	cano(root)
	vasos(root, plantas)
	cercas(root)
	limites(root)
end

return M
