-- Detalhes do chao: gravetos, folhas secas caidas; particulas de polen/poeira na luz e
-- brilho correndo no fio de agua da rachadura. Texturas so rbxasset:// embutidas (sem Toolbox).
local Kit = require(script.Parent:WaitForChild("Kit"))

local M = {}
local Mat = Enum.Material
local rgb = Color3.fromRGB

local TEX_BRILHO = "rbxasset://textures/particles/sparkles_main.dds"

local function graveto(f: Instance, rng: Random, p: Vector3)
	local ang = rng:NextNumber(0, math.pi * 2)
	local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
	local len = rng:NextNumber(50, 110)
	local d = rng:NextNumber(4.5, 8)
	local a = p + Vector3.new(0, d * 0.25, 0) - dir * len / 2
	local b = p + Vector3.new(0, d * 0.45 + rng:NextNumber(0, 3), 0) + dir * len / 2
	local cor = Kit.varia(rgb(118, 88, 60), rng, 0.05)
	Kit.cilindro(f, a, b, d, cor, Mat.Wood, { name = "Graveto", shadow = true })
	-- galhinhos
	for _ = 1, rng:NextInteger(1, 2) do
		local t = rng:NextNumber(0.3, 0.8)
		local o = a:Lerp(b, t)
		local lado = rng:NextNumber() < 0.5 and -1 or 1
		local galhoDir = (CFrame.Angles(0, lado * rng:NextNumber(0.5, 0.9), 0) * dir).Unit
		local fim = o + galhoDir * rng:NextNumber(14, 30) + Vector3.new(0, rng:NextNumber(1, 6), 0)
		Kit.cilindro(f, o, fim, d * 0.45, cor, Mat.Wood, { name = "Galhinho" })
	end
end

local CORES_SECAS = { rgb(152, 124, 72), rgb(128, 98, 62), rgb(110, 120, 58), rgb(170, 146, 92), rgb(104, 78, 52), rgb(84, 118, 52) }
local function folhaCaida(f: Instance, rng: Random, p: Vector3)
	local ang = rng:NextNumber(0, math.pi * 2)
	local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
	local L = rng:NextNumber(14, 24)
	local W = L * rng:NextNumber(0.34, 0.48)
	local cor = CORES_SECAS[rng:NextInteger(1, #CORES_SECAS)]
	local c2 = cor:Lerp(rgb(70, 52, 36), 0.25)
	Kit.folhaReal(f, p - dir * L * 0.5, dir, L, W, cor, c2, "FolhaSeca")
end

local function particulasLuz(root: Instance)
	local f = Kit.pasta(root, "PolenPoeira")
	local A = Kit.ARVORE
	local volumes = { -- QG-007: cobre o quintal ~2x (trilhas e floresta de capim)
		{ Vector3.new(0, 26, -10), Vector3.new(150, 40, 150), 12 }, -- em volta do spawn (primeira impressao)
		{ Vector3.new(-230, 40, 100), Vector3.new(200, 70, 200), 6 },
		{ Vector3.new(200, 40, -130), Vector3.new(200, 70, 180), 6 },
		{ Vector3.new(-120, 50, -200), Vector3.new(260, 70, 60), 5 }, -- faixa de luz na frente da varanda
		{ Vector3.new(170, 40, 260), Vector3.new(220, 60, 200), 6 },
		{ Vector3.new(A.X + 60, 80, A.Z - 60), Vector3.new(200, 110, 160), 6 }, -- sob a mangueira
		{ Vector3.new(500, 36, 80), Vector3.new(200, 40, 200), 5 }, -- poeira dourada no Areal
		{ Vector3.new(-80, 40, 380), Vector3.new(220, 70, 200), 5 },
		{ Vector3.new(-420, 30, 170), Vector3.new(200, 40, 200), 4 }, -- mosquitinhos da poca
		{ Vector3.new(330, 50, 430), Vector3.new(200, 70, 160), 4 },
	}
	for i, v in volumes do
		local p = Kit.new(f, v[2], CFrame.new(v[1]), Color3.new(), nil, { name = "VolumeParticulas", collide = false, transparency = 1 })
		local e = Instance.new("ParticleEmitter")
		e.Name = "Polen"
		e.Texture = TEX_BRILHO
		e.Shape = Enum.ParticleEmitterShape.Box
		e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		e.Rate = math.max(2, math.floor(v[3] * 0.7)) -- QG-023b: ~-30% (59/s -> 37/s), vida 8-12 s: ~370 vivas no total
		e.Lifetime = NumberRange.new(8, 12)
		e.Speed = NumberRange.new(0.3, 1.2)
		e.SpreadAngle = Vector2.new(180, 180)
		e.Acceleration = Vector3.new(0.5, 0.12, 0.2)
		e.Drag = 0.4
		e.RotSpeed = NumberRange.new(-30, 30)
		e.Rotation = NumberRange.new(0, 360)
		e.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15, 0.05),
			NumberSequenceKeypoint.new(0.5, 0.42, 0.12),
			NumberSequenceKeypoint.new(1, 0.15, 0.05),
		})
		e.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.25),
			NumberSequenceKeypoint.new(0.8, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		})
		e.Color = ColorSequence.new(rgb(255, 240, 190), rgb(255, 222, 150))
		e.LightEmission = 0.9
		e.LightInfluence = 0.2
		e.Parent = p
		-- fiapos maiores (semente de dente-de-leao) em alguns volumes
		if i % 2 == 1 then
			local g = e:Clone()
			g.Name = "Fiapo"
			g.Rate = 0.5
			g.Lifetime = NumberRange.new(14, 20)
			g.Size = NumberSequence.new(1.1, 1.6)
			g.Color = ColorSequence.new(rgb(255, 252, 240))
			g.LightEmission = 0.6
			g.Parent = p
		end
	end
end

local function brilhoAgua(root: Instance)
	local f = Kit.pasta(root, "FioAguaFX")
	local pts = Kit.rachadura
	for i = 1, #pts - 1 do
		local a = Vector3.new(pts[i].X, -3.6, pts[i].Y)
		local b = Vector3.new(pts[i + 1].X, -3.6, pts[i + 1].Y)
		local len = (b - a).Magnitude
		local p = Kit.new(f, Vector3.new(3, 0.2, len), CFrame.lookAt((a + b) / 2, b), Color3.new(), nil, { name = "Correnteza", collide = false, transparency = 1 })
		local e = Instance.new("ParticleEmitter")
		e.Name = "BrilhoCorrente"
		e.Texture = TEX_BRILHO
		e.Shape = Enum.ParticleEmitterShape.Box
		e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		e.EmissionDirection = Enum.NormalId.Front -- segue o fluxo (-Z do segmento)
		e.Speed = NumberRange.new(7, 10)
		e.SpreadAngle = Vector2.new(3, 3)
		e.Lifetime = NumberRange.new(len / 14, len / 9)
		e.Rate = math.clamp(len / 14, 2, 6) -- QG-023b: antes clamp(len/7, 4, 12) = ~600 vivas ao longo da rachadura
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0.6) })
		e.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		})
		e.Color = ColorSequence.new(rgb(230, 250, 255))
		e.LightEmission = 0.8
		e.Orientation = Enum.ParticleOrientation.FacingCamera
		e.Parent = p
	end
	-- respingo onde o cano despeja
	local s = Kit.new(f, Vector3.new(4, 1, 4), CFrame.new(64.5, -3.4, Kit.FRENTE_VARANDA + 15), Color3.new(), nil, { name = "Respingo", collide = false, transparency = 1 })
	local e = Instance.new("ParticleEmitter")
	e.Name = "Respingo"
	e.Texture = TEX_BRILHO
	e.EmissionDirection = Enum.NormalId.Top
	e.Speed = NumberRange.new(4, 9)
	e.SpreadAngle = Vector2.new(50, 50)
	e.Acceleration = Vector3.new(0, -40, 0)
	e.Lifetime = NumberRange.new(0.3, 0.6)
	e.Rate = 22
	e.Size = NumberSequence.new(0.5, 0.2)
	e.Color = ColorSequence.new(rgb(220, 245, 255))
	e.LightEmission = 0.6
	e.Parent = s
end

function M.build(root: Instance)
	local rng = Random.new(9090)
	Kit.categoria("chao")
	local f = Kit.pasta(root, "Galhos")
	local feitos, tent = 0, 0
	while feitos < 22 and tent < 800 do -- QG-007: 12 -> 22 (area ~2x)
		tent += 1
		local x, z = rng:NextNumber(-Kit.LIMITE_X + 36, Kit.LIMITE_X - 36), rng:NextNumber(-210, Kit.LIMITE_Z_SUL - 40)
		if Kit.livre(x, z, 30) then
			feitos += 1
			graveto(f, rng, Vector3.new(x, Kit.chao(x, z), z))
		end
	end
	local fl = Kit.pasta(root, "FolhasCaidas")
	feitos, tent = 0, 0
	while feitos < 28 and tent < 800 do -- QG-007: 16 -> 28
		tent += 1
		-- concentra folhas perto da arvore e espalha o resto
		local x, z
		if feitos < 12 then
			x, z = Kit.ARVORE.X + rng:NextNumber(-150, 220), Kit.ARVORE.Z + rng:NextNumber(-220, 150)
		else
			x, z = rng:NextNumber(-Kit.LIMITE_X + 26, Kit.LIMITE_X - 26), rng:NextNumber(-210, Kit.LIMITE_Z_SUL - 40)
		end
		local d = math.sqrt(x * x + z * z)
		if d > 26 and Kit.livre(x, z, 0) then
			feitos += 1
			folhaCaida(fl, rng, Vector3.new(x, Kit.chao(x, z), z))
		end
	end
	Kit.categoria("fx")
	particulasLuz(root)
	brilhoAgua(root)
end

return M
