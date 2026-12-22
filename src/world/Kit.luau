-- Kit do quintal (QG-004): helpers de partes, contador de orcamento e layout compartilhado.
-- Escala: 1 cm real ~ 4.2 studs (chinelo ~105 studs). Chao base em y = 0.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DadosBiomas = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Data"):WaitForChild("Biomas"))

local Kit = {}

local SMOOTH = Enum.Material.SmoothPlastic

-- Contador por categoria (orcamento mobile)
Kit.total = 0
Kit.porCategoria = {} :: { [string]: number }
local categoria = "geral"

function Kit.categoria(nome: string)
	categoria = nome
	Kit.porCategoria[nome] = Kit.porCategoria[nome] or 0
end

function Kit.usado(nome: string): number
	return Kit.porCategoria[nome] or 0
end

export type Opts = {
	class: string?,
	shape: Enum.PartType?,
	name: string?,
	collide: boolean?,
	shadow: boolean?,
	transparency: number?,
	reflectance: number?,
}

-- Cria parte ancorada. Por padrao: colide, sem sombra (sombra so onde importa).
function Kit.new(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, o: Opts?): BasePart
	local opts: Opts = o or {}
	local p = Instance.new(opts.class or "Part") :: Part
	if opts.shape then
		p.Shape = opts.shape
	end
	p.Name = opts.name or "Parte"
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or SMOOTH
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = opts.shadow == true
	if opts.collide == false then
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
	end
	if opts.transparency then
		p.Transparency = opts.transparency
	end
	if opts.reflectance then
		p.Reflectance = opts.reflectance
	end
	p.Parent = parent
	Kit.total += 1
	Kit.porCategoria[categoria] = (Kit.porCategoria[categoria] or 0) + 1
	return p
end

local function lookAtSafe(at: Vector3, target: Vector3): CFrame
	local dir = target - at
	if dir.Magnitude < 1e-4 then
		return CFrame.new(at)
	end
	if math.abs(dir.Unit.Y) > 0.995 then
		return CFrame.lookAt(at, target, Vector3.xAxis)
	end
	return CFrame.lookAt(at, target)
end
Kit.lookAt = lookAtSafe

-- Cilindro entre dois pontos (eixo X do cilindro alinhado a->b).
function Kit.cilindro(parent: Instance, a: Vector3, b: Vector3, d: number, color: Color3, material: Enum.Material?, o: Opts?): BasePart
	local opts: Opts = table.clone(o or {})
	opts.shape = Enum.PartType.Cylinder
	local len = (b - a).Magnitude
	local cf = lookAtSafe((a + b) / 2, b) * CFrame.Angles(0, math.rad(90), 0)
	return Kit.new(parent, Vector3.new(len, d, d), cf, color, material, opts)
end

-- Disco deitado (cilindro com eixo vertical) centrado em pos.
function Kit.disco(parent: Instance, pos: Vector3, d: number, h: number, color: Color3, material: Enum.Material?, o: Opts?, extra: CFrame?): BasePart
	local opts: Opts = table.clone(o or {})
	opts.shape = Enum.PartType.Cylinder
	local cf = CFrame.new(pos) * (extra or CFrame.identity) * CFrame.Angles(0, 0, math.rad(90))
	return Kit.new(parent, Vector3.new(h, d, d), cf, color, material, opts)
end

function Kit.bola(parent: Instance, pos: Vector3, d: number, color: Color3, material: Enum.Material?, o: Opts?): BasePart
	local opts: Opts = table.clone(o or {})
	opts.shape = Enum.PartType.Ball
	return Kit.new(parent, Vector3.new(d, d, d), CFrame.new(pos), color, material, opts)
end

-- Viga retangular entre dois pontos (largura w, altura h).
function Kit.viga(parent: Instance, a: Vector3, b: Vector3, w: number, h: number, color: Color3, material: Enum.Material?, o: Opts?): BasePart
	local len = (b - a).Magnitude
	return Kit.new(parent, Vector3.new(w, h, len), lookAtSafe((a + b) / 2, b), color, material, o)
end

-- Meia-ponta triangular (cunha) no plano XZ do frame, ponta para -Z do frame.
-- side = -1 metade esquerda, +1 metade direita. Espessura no eixo Y do frame.
function Kit.meiaPonta(parent: Instance, frame: CFrame, w: number, len: number, thick: number, side: number, color: Color3, material: Enum.Material?, o: Opts?): BasePart
	local opts: Opts = table.clone(o or {})
	opts.class = "WedgePart"
	local cf = frame * CFrame.new(side * w / 2, 0, 0) * CFrame.Angles(0, 0, -side * math.pi / 2)
	return Kit.new(parent, Vector3.new(thick, w, len), cf, color, material, opts)
end

-- Faixa organica (lamina de grama, folha): segmentos que afunilam e curvam + ponta dupla.
-- frame: origem na base, -Z = direcao de crescimento, X = largura, Y = espessura.
-- segs: { {len, largura} }, dobra positiva curva para +Y do frame.
export type Seg = { number }
function Kit.faixa(parent: Instance, frame: CFrame, segs: { Seg }, pontaLen: number, dobra: number, thick: number, cores: { Color3 }, material: Enum.Material?, o: Opts?)
	local f = frame
	local w = 1
	for i, s in segs do
		local len, largura = s[1], s[2]
		w = largura
		local cor = cores[math.min(i, #cores)]
		Kit.new(parent, Vector3.new(largura, thick, len * 1.04), f * CFrame.new(0, 0, -len / 2), cor, material, o)
		f = f * CFrame.new(0, 0, -len) * CFrame.Angles(dobra, 0, 0)
	end
	local corPonta = cores[#cores]
	local tipFrame = f * CFrame.new(0, 0, -pontaLen / 2 + 0.05)
	Kit.meiaPonta(parent, tipFrame, w / 2, pontaLen, thick, -1, corPonta, material, o)
	Kit.meiaPonta(parent, tipFrame, w / 2, pontaLen, thick, 1, corPonta, material, o)
	return f
end

-- QG-009: folha de verdade (nao placa): pecíolo + limbo que alarga e afunila em ponta, com nervura e
-- borda enrolada. frame-base em p, direcao dir (XZ). Perfil de largura: estreita, barriga, ponta.
local PERFIL_FOLHA = { 0.22, 0.62, 0.92, 1.0, 0.82, 0.55 }
function Kit.folhaReal(parent: Instance, p: Vector3, dir: Vector3, L: number, W: number, cor: Color3, cor2: Color3, nome: string)
	local inicio = p + Vector3.new(0, 0.8, 0)
	local frame = CFrame.lookAt(inicio, inicio + dir, Vector3.yAxis) * CFrame.Angles(0, 0, math.rad(((p.X * 7 + p.Z * 3) % 14) - 7))
	local segs = {}
	for i, w in PERFIL_FOLHA do
		table.insert(segs, { L * 0.8 / #PERFIL_FOLHA * (i == 1 and 0.8 or 1), W * w })
	end
	local cores = { cor2, cor, cor, cor, cor2, cor2 }
	Kit.faixa(parent, frame, segs, L * 0.28, math.rad(2.5), 0.5, cores, SMOOTH, { name = nome, collide = false })
	-- nervura central e cabinho
	Kit.cilindro(parent, inicio - dir * (L * 0.14), inicio + dir * L * 0.95 + Vector3.new(0, 0.45, 0), math.max(0.8, L * 0.02), cor2:Lerp(Color3.new(0.25, 0.2, 0.1), 0.35), SMOOTH, { name = "Nervura", collide = false })
end

-- ===== Layout compartilhado =====
-- QG-007: quintal ~2x (QG-006: 446 / 460). Fonte: shared/data/Biomas.luau
Kit.LIMITE_X = DadosBiomas.LIMITE_X
Kit.LIMITE_Z_SUL = DadosBiomas.LIMITE_Z_SUL
Kit.FRENTE_VARANDA = -260 -- face da varanda (casa ao norte, -Z)
Kit.ZONA_VARANDA = -228 -- nada de vegetacao alta ao norte disso

-- Deslocamento acumulado de cada bioma externo em relacao as coordenadas originais (QG-005)
-- dos props. Props internos do bioma andam juntos; tamanho nao muda (so a distancia).
Kit.D = {
	Areal = Vector3.new(260, 0, 0), -- QG-006 +100, QG-007 +160
	Churrasqueira = Vector3.new(230, 0, 270), -- QG-006 (+80,+90), QG-007 (+150,+180)
	Calcada = Vector3.new(0, 0, 300), -- QG-006 +110, QG-007 +190
	Pantanal = Vector3.new(-260, 0, 20), -- QG-006 (-100,-40), QG-007 (-160,+60)
	Horta = Vector3.new(-140, 0, 0), -- QG-007
}

local MARCOS = DadosBiomas.marcos
local function mp(m)
	return Vector3.new(m.x, 0, m.z)
end
Kit.SPAWN = mp(MARCOS.SPAWN)
Kit.CHINELO = mp(MARCOS.CHINELO)
Kit.LATA = mp(MARCOS.LATA)
Kit.ARVORE = mp(MARCOS.ARVORE) -- QG-007: (-290,345) -> (-435,530), dentro do bioma Raiz
Kit.VASO = mp(MARCOS.VASO) -- QG-007: vaso gigante de terracota no meio do quintal
Kit.MANGUEIRA = DadosBiomas.mangueiraJardim

-- Poca (Pantanal): uniao de circulos {x, z, raio}, superficie da agua em y ~ -2
local DP = Kit.D.Pantanal
Kit.POCAS = {
	{ -195 + DP.X, 140 + DP.Z, 62 },
	{ -160 + DP.X, 180 + DP.Z, 36 },
	{ -234 + DP.X, 98 + DP.Z, 34 },
}
Kit.AGUA_Y = -2

local DA, DC, DH, DK = Kit.D.Areal, Kit.D.Churrasqueira, Kit.D.Horta, Kit.D.Calcada
Kit.GRELHA = Vector3.new(296 + DC.X, 0, 316 + DC.Z) -- centro da churrasqueira de tijolo (= marcos.GRELHA)
-- zonas livres de obstaculos altos {x, z, raio}
Kit.zonas = {
	{ 0, 0, 48 }, -- spawn seguro
	{ 0, -120, 66 }, -- chinelo
	{ 95, 40, 40 }, -- lata
	{ Kit.ARVORE.X, Kit.ARVORE.Z, 82 }, -- tronco
	{ -255, -200, 34 }, -- rampa de terra ate o degrau
	{ Kit.POCAS[1][1], Kit.POCAS[1][2], 62 }, -- poca
	{ Kit.POCAS[2][1], Kit.POCAS[2][2], 36 },
	{ Kit.POCAS[3][1], Kit.POCAS[3][2], 34 },
	{ Kit.GRELHA.X, Kit.GRELHA.Z, 92 }, -- churrasqueira de tijolo
	{ 255 + DA.X, 0, 42 }, -- balde tombado
	{ 272 + DA.X, 130, 30 }, -- formigueiro
	{ 236 + DA.X, 92, 26 }, -- castelinho de areia
	{ -470, -205, 30 }, -- regador
	{ Kit.VASO.X, Kit.VASO.Z, 72 }, -- vaso gigante
}
-- mangueira de jardim ocupa uma faixa: um circulo por vertice
for _, p in Kit.MANGUEIRA do
	table.insert(Kit.zonas, { p.X, p.Y, 18 })
end

-- retangulos ocupados {xmin, xmax, zmin, zmax}
Kit.retangulos = {
	{ 300 + DA.X, 330 + DA.X, -62, 236 }, -- tabua da caixa de areia (leste)
	{ 164 + DA.X, 330 + DA.X, -62, -34 }, -- tabua da caixa de areia (norte)
	{ -80, 166, 190 + DK.Z, 450 + DK.Z }, -- placas da calcada
	{ -282 + DH.X, -168 + DH.X, -102, -62 }, -- canteiro A
	{ -312 + DH.X, -272 + DH.X, -174, -96 }, -- canteiro B
	{ -387, -303, -216, -184 }, -- canteiro C (QG-007: afastado da rampa da varanda)
}
Kit.CANTEIROS = {
	-- centro x, z, comprimento da leira, eixo ("x" ou "z"), borda de madeira sx, sz
	{ -225 + DH.X, -82, 100, "x", 114, 40 },
	{ -292 + DH.X, -135, 70, "z", 40, 78 },
	{ -345, -200, 84, "x", 92, 32 },
}

-- ===== Biomas (contrato QG-005/006: centro x,z / raio vem de shared/data/Biomas) =====
Kit.BIOMAS = DadosBiomas.lista
Kit.biomaPorId = {}
for _, b in Kit.BIOMAS do
	Kit.biomaPorId[b.id] = b
end

-- influencia 0..1 (1 no centro, 0 na borda); borda ondulada por ruido (transicao organica)
function Kit.influencia(b, x: number, z: number): number
	local d = math.sqrt((x - b.x) ^ 2 + (z - b.z) ^ 2)
	local n = math.noise(x / 64, z / 64, 7.31) * 0.28 * b.r
	return math.clamp(1 - (d + n) / b.r, 0, 1)
end

-- bioma dominante, segundo colocado e a folga entre eles (folga pequena = faixa de transicao)
function Kit.bioma(x: number, z: number): (string, string?, number)
	local a, ia, b2, ib = "GramaAlta", 0, nil, 0
	for _, b in Kit.BIOMAS do
		local i = Kit.influencia(b, x, z)
		if i > ia then
			b2, ib = a, ia
			a, ia = b.id, i
		elseif i > ib then
			b2, ib = b.id, i
		end
	end
	if ia <= 0 then
		return "GramaAlta", nil, 1
	end
	return a, b2, ia - ib
end

-- bioma com mistura: na faixa de transicao sorteia entre os dois vizinhos
function Kit.biomaMisto(x: number, z: number, rng: Random): string
	-- QG-009: transicao em manchas organicas (ruido de baixa frequencia), nao grao a grao; faixa mais larga
	local a, b, folga = Kit.bioma(x, z)
	if b and folga < 0.24 then
		local n = math.noise(x / 17, z / 17, 3.7) * 0.5 + 0.5 + math.noise(x / 6, z / 6, 1.3) * 0.12
		if n > 0.5 + folga / 0.24 * 0.5 then
			return b
		end
	end
	return a
end

-- Caminhos de terra batida ligando o spawn e os biomas (QG-007: vem do contrato, minimapa usa os mesmos)
Kit.caminhos = DadosBiomas.caminhos
Kit.LARGURA_CAMINHO = 11 -- meia largura (QG-007: 10 -> 11, trilha le melhor no meio da floresta)

function Kit.distCaminho(x: number, z: number): number
	local p = Vector2.new(x, z)
	local best = math.huge
	for _, c in Kit.caminhos do
		for i = 1, #c - 1 do
			local a, b = c[i], c[i + 1]
			local ab = b - a
			local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
			best = math.min(best, (p - (a + ab * t)).Magnitude)
		end
	end
	return best
end

function Kit.naPoca(x: number, z: number, margem: number): boolean
	for _, c in Kit.POCAS do
		if (x - c[1]) ^ 2 + (z - c[2]) ^ 2 < (c[3] + margem) ^ 2 then
			return true
		end
	end
	return false
end

-- Rachadura com fio de agua: do cano da varanda ate o meio-fio da calcada (QG-007: trecho sul esticado)
Kit.rachadura = {
	Vector2.new(64, -268), Vector2.new(70, -215), Vector2.new(52, -165), Vector2.new(78, -105),
	Vector2.new(58, -50), Vector2.new(60, 8), Vector2.new(36, 100), Vector2.new(62, 195),
	Vector2.new(30, 290), Vector2.new(50, 370), Vector2.new(55, 440),
}

local function distSeg(p: Vector2, a: Vector2, b: Vector2): number
	local ab = b - a
	local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
	return (p - (a + ab * t)).Magnitude
end

function Kit.distRachadura(x: number, z: number): number
	local p = Vector2.new(x, z)
	local best = math.huge
	for i = 1, #Kit.rachadura - 1 do
		best = math.min(best, distSeg(p, Kit.rachadura[i], Kit.rachadura[i + 1]))
	end
	return best
end

-- true se (x,z) esta livre para algo com raio r
function Kit.livre(x: number, z: number, r: number): boolean
	if math.abs(x) > Kit.LIMITE_X - r or z > Kit.LIMITE_Z_SUL - r or z < Kit.ZONA_VARANDA + r then
		return false
	end
	for _, zn in Kit.zonas do
		local dx, dz = x - zn[1], z - zn[2]
		if dx * dx + dz * dz < (zn[3] + r) ^ 2 then
			return false
		end
	end
	for _, q in Kit.retangulos do
		if x > q[1] - r and x < q[2] + r and z > q[3] - r and z < q[4] + r then
			return false
		end
	end
	return Kit.distRachadura(x, z) > 10 + r and Kit.distCaminho(x, z) > Kit.LARGURA_CAMINHO + r
end

-- Pontos onde caminho cruza a rachadura: {pos, dirCaminho}
function Kit.travessias(): { { any } }
	local out = {}
	for _, c in Kit.caminhos do
		for i = 1, #c - 1 do
			local p1, p2 = c[i], c[i + 1]
			for j = 1, #Kit.rachadura - 1 do
				local p3, p4 = Kit.rachadura[j], Kit.rachadura[j + 1]
				local d1, d2 = p2 - p1, p4 - p3
				local den = d1.X * d2.Y - d1.Y * d2.X
				if math.abs(den) > 1e-6 then
					local w = p3 - p1
					local t = (w.X * d2.Y - w.Y * d2.X) / den
					local u = (w.X * d1.Y - w.Y * d1.X) / den
					if t >= 0 and t <= 1 and u >= 0 and u <= 1 then
						table.insert(out, { p1 + d1 * t, d1.Unit })
					end
				end
			end
		end
	end
	return out
end

-- Elipsoide (Part + SpecialMesh esfera). Por padrao nao colide (caixa de colisao seria quadrada).
function Kit.elipse(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, o: Opts?): BasePart
	local opts: Opts = table.clone(o or {})
	if opts.collide == nil then
		opts.collide = false
	end
	local p = Kit.new(parent, size, cf, color, material, opts)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	return p
end

-- Tubo oco: anel de n placas, eixo no X local do frame. Placa i=n/2 fica no fundo (chao plano).
function Kit.tubo(parent: Instance, frame: CFrame, R: number, t: number, len: number, n: number, color: Color3, material: Enum.Material?, o: Opts?)
	local w = 2 * R * math.tan(math.pi / n) + 0.25
	for i = 0, n - 1 do
		local a = i / n * math.pi * 2
		Kit.new(parent, Vector3.new(len, t, w), frame * CFrame.Angles(a, 0, 0) * CFrame.new(0, R - t / 2, 0), color, material, o)
	end
end

-- Altura do terreno (raycast so no Terrain, ignorando agua)
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.FilterDescendantsInstances = { Workspace.Terrain }
rayParams.IgnoreWater = true

function Kit.chao(x: number, z: number): number
	local hit = Workspace:Raycast(Vector3.new(x, 400, z), Vector3.new(0, -800, 0), rayParams)
	return hit and hit.Position.Y or 0
end

function Kit.pasta(parent: Instance, nome: string): Folder
	local f = Instance.new("Folder")
	f.Name = nome
	f.Parent = parent
	return f
end

-- variacao de cor
function Kit.varia(c: Color3, rng: Random, amt: number): Color3
	local h, s, v = c:ToHSV()
	return Color3.fromHSV((h + rng:NextNumber(-amt, amt) * 0.15) % 1, math.clamp(s + rng:NextNumber(-amt, amt), 0, 1), math.clamp(v + rng:NextNumber(-amt, amt), 0, 1))
end

return Kit
