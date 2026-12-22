-- QG-011: visual de cada peca da base (servidor monta a real; cliente monta o fantasma). So partes ancoradas.
-- Pivot de cada modelo: fundacao = centro do topo; parede/porta/teto/cama/bau/fogueira = centro da base.
local Dados = require(script.Parent.Parent.Data.Base)

local V3, CF, rgb, rad = Vector3.new, CFrame.new, Color3.fromRGB, math.rad
local MAT = Enum.Material
local CIL = Enum.PartType.Cylinder
local BOLA = Enum.PartType.Ball

local BasePecas = {}

local MADEIRA = { rgb(132, 92, 56), rgb(118, 80, 48), rgb(145, 104, 64), rgb(124, 88, 52) }
local FOLHA = { rgb(84, 168, 66), rgb(66, 146, 58), rgb(104, 184, 74) }

local function p(pai: Instance, tam: Vector3, cf: CFrame, cor: Color3, mat: Enum.Material?, forma: Enum.PartType?, colide: boolean?, nome: string?): Part
	local q = Instance.new("Part")
	q.Name = nome or "P"
	q.Anchored = true
	q.Size = tam
	q.CFrame = cf
	q.Color = cor
	q.Material = mat or MAT.SmoothPlastic
	if forma then q.Shape = forma end
	q.CanCollide = colide == true
	q.CastShadow = true
	q.TopSurface = Enum.SurfaceType.Smooth
	q.BottomSurface = Enum.SurfaceType.Smooth
	q.Parent = pai
	return q
end

-- cilindro vertical (eixo Y) com centro em cf
local function vertical(pai: Instance, h: number, d: number, cf: CFrame, cor: Color3, mat: Enum.Material?, colide: boolean?)
	return p(pai, V3(h, d, d), cf * CFrame.Angles(0, 0, rad(90)), cor, mat or MAT.Wood, CIL, colide)
end

-- colisor invisivel (a folha inclinada sozinha deixa fresta; o colisor da corpo a parede)
local function colisor(pai: Instance, tam: Vector3, cf: CFrame)
	local q = p(pai, tam, cf, rgb(255, 255, 255), nil, nil, true, "Colisor")
	q.Transparency = 1
	q.CastShadow = false
	return q
end

local function folhaPlaca(pai: Instance, tam: Vector3, cf: CFrame, i: number)
	local rx, rz = ((i * 37) % 9 - 4) * 1.2, ((i * 53) % 9 - 4) * 1.4
	return p(pai, tam, cf * CFrame.Angles(rad(rx), 0, rad(rz)), FOLHA[i % 3 + 1], MAT.Grass)
end

local function fundacao(m: Model)
	for i = 0, 5 do
		p(m, V3(1.86, 0.7, 12), CF(-5 + i * 2, -0.35, 0), MADEIRA[i % 4 + 1], MAT.Wood, nil, true, "Tabua")
	end
	for _, z in { -4.5, 0, 4.5 } do
		p(m, V3(12.4, 1.1, 1.1), CF(0, -1.25, z) * CFrame.Angles(0, 0, 0), rgb(98, 66, 40), MAT.Wood, CIL, false, "Viga").CFrame = CF(0, -1.25, z)
	end
	for _, x in { -5.2, 5.2 } do
		for _, z in { -5.2, 5.2 } do
			vertical(m, 2.6, 1.2, CF(x, -1.6, z), rgb(96, 64, 40), MAT.Wood, false)
		end
	end
	-- pontas de graveto saindo dos cantos (acabamento)
	for k, c in { { -6.1, -6.1 }, { 6.1, -6.1 }, { -6.1, 6.1 }, { 6.1, 6.1 } } do
		vertical(m, 0.8, 0.9, CF(c[1], -0.4, c[2]), MADEIRA[k], MAT.Wood, false)
	end
end

local function montante(m: Model, x: number, h: number)
	vertical(m, h, 0.95, CF(x, h / 2, 0), rgb(112, 76, 46), MAT.Wood, false)
end

local function painel(m: Model, x0: number, larg: number, y0: number, y1: number, seed: number)
	local linhas = math.max(1, math.floor((y1 - y0) / 2.6 + 0.5))
	local alt = (y1 - y0) / linhas
	local cols = math.max(1, math.floor(larg / 3.7 + 0.5))
	local lw = larg / cols
	local n = seed
	for r = 0, linhas - 1 do
		for c = 0, cols - 1 do
			n += 1
			local desloc = (r % 2) * 0.35
			folhaPlaca(m, V3(lw + 0.15, alt + 0.2, 0.4), CF(x0 + lw * (c + 0.5) + desloc * 0.4, y0 + alt * (r + 0.5), 0.05 * ((n % 3) - 1)), n)
		end
	end
end

local function parede(m: Model)
	local H = Dados.ALTURA_PAREDE
	montante(m, -5.8, H + 0.2)
	montante(m, 5.8, H + 0.2)
	for _, y in { 2.7, 5.5 } do
		p(m, V3(11.6, 0.55, 0.55), CF(0, y, 0.45) * CFrame.Angles(0, 0, 0), rgb(120, 84, 50), MAT.Wood, CIL, false, "Travessa").CFrame = CF(0, y, 0.45)
	end
	painel(m, -5.5, 11, 0.1, H, 0)
	colisor(m, V3(11.6, H, 1), CF(0, H / 2, 0))
end

local function porta(m: Model)
	local H = Dados.ALTURA_PAREDE
	montante(m, -5.8, H + 0.2)
	montante(m, 5.8, H + 0.2)
	montante(m, -2.2, 6.6)
	montante(m, 2.2, 6.6)
	-- verga e folhas laterais
	p(m, V3(4.6, 0.7, 0.8), CF(0, 6.7, 0), rgb(120, 84, 50), MAT.Wood, nil, false, "Verga")
	painel(m, -5.5, 3.3, 0.1, H, 20)
	painel(m, 2.2, 3.3, 0.1, H, 40)
	painel(m, -2.2, 4.4, 6.9, H, 60)
	-- cortina de folha na entrada (so decoracao)
	for i, x in { -1.4, 0, 1.4 } do
		p(m, V3(0.9, 1.9, 0.18), CF(x, 6.0, 0.1) * CFrame.Angles(rad(8), 0, rad((i - 2) * 6)), FOLHA[i], MAT.Grass)
	end
	colisor(m, V3(3.6, H, 1), CF(-4, H / 2, 0))
	colisor(m, V3(3.6, H, 1), CF(4, H / 2, 0))
	colisor(m, V3(4.4, 1.7, 1), CF(0, H - 0.85, 0))
end

local function teto(m: Model)
	local alt, meia = 3.2, 6.6
	local ang = math.atan2(alt, meia)
	local comp = math.sqrt(meia * meia + alt * alt) + 0.9
	for lado = -1, 1, 2 do
		local base = CF(lado * meia / 2, alt / 2 + 0.1, 0) * CFrame.Angles(0, 0, -lado * ang)
		for k = 0, 2 do
			local z = -4.4 + k * 4.4
			local cor = FOLHA[(k + (lado > 0 and 1 or 0)) % 3 + 1]
			p(m, V3(comp, 0.6, 4.55), base * CF(0, 0, z), cor, MAT.Grass, nil, true, "Placa")
		end
	end
	p(m, V3(13.4, 1.0, 1.0), CF(0, alt + 0.2, 0), rgb(120, 82, 48), MAT.Wood, CIL, false, "Cumeeira").CFrame = CF(0, alt + 0.2, 0) * CFrame.Angles(0, rad(90), 0)
	for _, z in { -5.8, 5.8 } do
		p(m, V3(12.6, 0.6, 0.6), CF(0, 0.3, z), rgb(104, 70, 44), MAT.Wood, CIL, false, "Caibro")
	end
	-- pontinhas de folha nos beirais
	for i = -2, 2 do
		for lado = -1, 1, 2 do
			p(m, V3(1.1, 0.25, 2), CF(lado * 6.7, -0.15, i * 2.6) * CFrame.Angles(0, 0, rad(lado * 20)), FOLHA[(i + 2) % 3 + 1], MAT.Grass)
		end
	end
end

local function cama(m: Model)
	p(m, V3(5.4, 0.7, 9.4), CF(0, 0.35, 0), rgb(122, 84, 50), MAT.Wood, nil, true, "Estrado")
	for _, x in { -2.5, 2.5 } do
		for _, z in { -4.4, 4.4 } do
			vertical(m, 1.0, 0.7, CF(x, 0.5, z), rgb(98, 66, 40), MAT.Wood, false)
		end
	end
	p(m, V3(4.7, 0.95, 8.6), CF(0, 1.15, 0), rgb(150, 205, 112), MAT.Grass, nil, true, "Colchao")
	for i = -3, 3 do
		p(m, V3(4.4, 0.35, 1.0), CF(0, 1.65, i * 1.1) * CFrame.Angles(rad(i * 3), 0, 0), FOLHA[(i + 3) % 3 + 1], MAT.Grass)
	end
	p(m, V3(3.2, 1.2, 2.0), CF(0, 1.95, -3.2), rgb(246, 236, 204), MAT.Fabric, BOLA, false, "Travesseiro")
	p(m, V3(4.8, 0.55, 4.4), CF(0, 1.75, 2.1) * CFrame.Angles(rad(-4), 0, 0), rgb(70, 160, 78), MAT.Grass, nil, false, "Coberta")
end

local function bau(m: Model)
	local casca, escura = rgb(104, 70, 42), rgb(64, 46, 34)
	p(m, V3(4.6, 2.0, 3.2), CF(0, 1.0, 0), casca, MAT.Wood, nil, true, "Corpo")
	p(m, V3(4.6, 3.2, 3.2), CF(0, 2.0, 0), rgb(124, 86, 52), MAT.Wood, CIL, false, "Tampa")
	for _, x in { -1.55, 1.55 } do
		p(m, V3(0.4, 3.3, 3.3), CF(x, 2.0, 0), escura, MAT.Metal, CIL, false, "Cinta")
		p(m, V3(0.5, 2.05, 3.25), CF(x, 1.0, 0), escura, MAT.Metal, nil, false, "CintaCorpo")
	end
	p(m, V3(0.7, 0.8, 0.5), CF(0, 2.05, 1.7), rgb(232, 190, 80), MAT.Metal, BOLA, false, "Fecho")
	p(m, V3(4.8, 0.3, 3.4), CF(0, 0.15, 0), escura, MAT.Wood, nil, false, "Base")
end

local function fogueira(m: Model)
	local cinza = { rgb(138, 138, 144), rgb(112, 112, 118), rgb(156, 154, 150) }
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		p(m, V3(1.5 + (i % 3) * 0.2, 1.1, 1.3), CF(math.cos(a) * 2.25, 0.5, math.sin(a) * 2.25) * CFrame.Angles(0, -a, 0), cinza[i % 3 + 1], MAT.Rock, nil, true, "Pedra")
	end
	for i = 0, 3 do
		local a = i / 4 * math.pi * 2 + 0.4
		local base = CF(math.cos(a) * 0.6, 0.7, math.sin(a) * 0.6) * CFrame.Angles(0, -a, rad(-24))
		p(m, V3(3.4, 0.75, 0.75), base, MADEIRA[i % 4 + 1], MAT.Wood, CIL, false, "Lenha")
	end
	p(m, V3(2, 0.7, 2), CF(0, 0.35, 0), rgb(46, 34, 30), MAT.Slate, BOLA, false, "Cinzas")
	p(m, V3(1.5, 0.9, 1.5), CF(0, 0.85, 0), rgb(255, 120, 40), MAT.Neon, BOLA, false, "Brasa")
end

local CONSTRUTORES = {
	fundacao = fundacao, parede = parede, porta = porta, teto = teto, cama = cama, bau = bau, fogueira = fogueira,
}

-- cria o modelo na origem; PrimaryPart = Pivot (ponto de referencia da peca)
function BasePecas.construir(tipo: string): Model?
	local f = CONSTRUTORES[tipo]
	if not f then return nil end
	local m = Instance.new("Model")
	m.Name = tipo
	local pivot = p(m, V3(0.2, 0.2, 0.2), CF(), rgb(255, 255, 255), nil, nil, false, "Pivot")
	pivot.Transparency = 1
	pivot.CanQuery = false
	pivot.CanTouch = false
	pivot.CastShadow = false
	m.PrimaryPart = pivot
	f(m)
	return m
end

-- pinta como fantasma (verde = pode, vermelho = nao pode); tira colisao/consulta e sombras
function BasePecas.fantasma(m: Model, valido: boolean)
	local cor = valido and rgb(70, 255, 120) or rgb(255, 70, 70)
	for _, q in m:GetDescendants() do
		if q:IsA("BasePart") then
			q.CanCollide = false
			q.CanQuery = false
			q.CanTouch = false
			q.CastShadow = false
			if q.Name == "Colisor" or q.Name == "Pivot" then
				q.Transparency = 1
			else
				q.Color = cor
				q.Material = MAT.Neon
				q.Transparency = 0.6
			end
		end
	end
end

-- ===== QG-026: pecas novas =====
function CONSTRUTORES.janela(m: Model)
	local H = Dados.ALTURA_PAREDE
	montante(m, -5.8, H + 0.2)
	montante(m, 5.8, H + 0.2)
	painel(m, -5.5, 3, 0.1, H, 0)
	painel(m, 2.5, 3, 0.1, H, 20)
	painel(m, -2.5, 5, 0.1, 3, 40)
	painel(m, -2.5, 5, 6, H, 60)
	for _, y in { 3, 6 } do
		p(m, V3(5.4, 0.5, 0.9), CF(0, y, 0), rgb(120, 84, 50), MAT.Wood, nil, false, "Moldura")
	end
	p(m, V3(0.35, 3, 0.35), CF(0, 4.5, 0), rgb(120, 84, 50), MAT.Wood, nil, false, "Moldura")
	colisor(m, V3(3.3, H, 1), CF(-4.15, H / 2, 0))
	colisor(m, V3(3.3, H, 1), CF(4.15, H / 2, 0))
	colisor(m, V3(5, 3, 1), CF(0, 1.5, 0))
	colisor(m, V3(5, 2, 1), CF(0, 7, 0))
end

function CONSTRUTORES.portao(m: Model)
	local H = Dados.ALTURA_PAREDE
	montante(m, -5.8, H + 0.2)
	montante(m, 5.8, H + 0.2)
	montante(m, -2.4, 6.6)
	montante(m, 2.4, 6.6)
	painel(m, -5.5, 3.1, 0.1, H, 20)
	painel(m, 2.4, 3.1, 0.1, H, 40)
	painel(m, -2.4, 4.8, 6.9, H, 60)
	p(m, V3(5, 0.7, 0.8), CF(0, 6.7, 0), rgb(120, 84, 50), MAT.Wood, nil, false, "Verga")
	colisor(m, V3(3.4, H, 1), CF(-4.1, H / 2, 0))
	colisor(m, V3(3.4, H, 1), CF(4.1, H / 2, 0))
	colisor(m, V3(4.8, 1.7, 1), CF(0, H - 0.85, 0))
	-- folha da porta (atributo Porta: o servidor gira em volta da dobradica x = -2.1)
	local folhas = {}
	for i = 0, 3 do
		table.insert(folhas, p(m, V3(1.02, 6.2, 0.45), CF(-1.53 + i * 1.02, 3.15, 0), MADEIRA[i + 1], MAT.Wood, nil, false, "Tabua"))
	end
	for _, y in { 1.3, 5 } do
		table.insert(folhas, p(m, V3(4, 0.45, 0.75), CF(0, y, 0), rgb(84, 58, 36), MAT.Wood, nil, false, "Travessa"))
	end
	table.insert(folhas, p(m, V3(0.6, 0.6, 1), CF(1.4, 3.2, 0), rgb(232, 190, 80), MAT.Metal, BOLA, false, "Puxador"))
	table.insert(folhas, colisor(m, V3(4.3, 6.4, 0.9), CF(0, 3.2, 0)))
	for _, q in folhas do q:SetAttribute("Porta", true) end
end

function CONSTRUTORES.mureta(m: Model)
	for _, x in { -5.8, -2, 2, 5.8 } do
		montante(m, x, 3.2)
	end
	for _, y in { 1.6, 3.1 } do
		p(m, V3(11.6, 0.55, 0.55), CF(0, y, 0), rgb(120, 84, 50), MAT.Wood, CIL, false, "Travessa")
	end
	colisor(m, V3(11.6, 3.3, 0.8), CF(0, 1.65, 0))
end

-- sobe de z=+6 (nivel do piso) ate z=-6 (um andar acima)
function CONSTRUTORES.escada(m: Model)
	local H = Dados.ALTURA_PAREDE
	local ang, comp = math.atan2(H, 12), math.sqrt(144 + H * H)
	local base = CF(0, H / 2, 0) * CFrame.Angles(ang, 0, 0)
	p(m, V3(7, 0.8, comp), base * CF(0, -0.4, 0), MADEIRA[2], MAT.Wood, nil, true, "Prancha")
	for i = 1, 7 do
		p(m, V3(7, 0.3, 0.5), base * CF(0, 0.1, -comp / 2 + i * comp / 8), MADEIRA[i % 4 + 1], MAT.Wood, nil, false, "Ripa")
	end
	for _, x in { -3.6, 3.6 } do
		p(m, V3(0.6, 0.8, comp), base * CF(x, 0, 0), rgb(98, 66, 40), MAT.Wood, nil, false, "Borda")
		vertical(m, H - 1, 0.8, CF(x, (H - 1) / 2, -5.4), rgb(96, 64, 40), MAT.Wood, false)
	end
end

function CONSTRUTORES.andar(m: Model)
	for i = 0, 5 do
		p(m, V3(1.94, 0.7, 12), CF(-5 + i * 2, -0.35, 0), MADEIRA[(i + 2) % 4 + 1], MAT.Wood, nil, true, "Tabua")
	end
	for _, z in { -5, 5 } do
		p(m, V3(12, 0.7, 0.7), CF(0, -0.9, z), rgb(98, 66, 40), MAT.Wood, CIL, false, "Viga")
	end
end

function CONSTRUTORES.meiaagua(m: Model)
	local alt, larg = 3.2, 13
	local ang, comp = math.atan2(alt, larg), math.sqrt(alt * alt + larg * larg)
	local base = CF(0, alt / 2 + 0.2, 0) * CFrame.Angles(ang, 0, 0)
	for k = 0, 2 do
		p(m, V3(4.45, 0.6, comp), base * CF(-4.4 + k * 4.4, 0, 0), FOLHA[k + 1], MAT.Grass, nil, true, "Placa")
	end
	for _, x in { -6, 6 } do
		vertical(m, alt, 0.7, CF(x, alt / 2, -6), rgb(104, 70, 44), MAT.Wood, false)
		p(m, V3(0.5, 0.5, comp), base * CF(x, -0.45, 0), rgb(104, 70, 44), MAT.Wood, nil, false, "Caibro")
	end
end

return BasePecas
