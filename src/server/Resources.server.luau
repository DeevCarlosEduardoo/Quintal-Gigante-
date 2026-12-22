-- Nos de recurso por bioma + coleta + crafting validado no servidor.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Recipes = require(ReplicatedStorage.Shared.Data.Recipes)

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local craftRemote = Instance.new("RemoteEvent")
craftRemote.Name = "Craft"
craftRemote.Parent = remotes
local Desgaste = require(ReplicatedStorage.Shared.Systems.Desgaste)
local repararRemote = Instance.new("RemoteEvent") -- QG-025
repararRemote.Name = "Reparar"
repararRemote.Parent = remotes
local ultimoReparo = setmetatable({}, { __mode = "k" })
repararRemote.OnServerEvent:Connect(function(player, id)
	if typeof(id) ~= "string" or os.clock() - (ultimoReparo[player] or 0) < 0.3 then return end
	ultimoReparo[player] = os.clock()
	Desgaste.reparar(player, id)
end)

-- QG-007: spots seguem o quintal ~2x (shared/data/Biomas.luau). Essenciais do comeco (pedra, graveto,
-- fibra, folha, seiva) nunca sao raros: muitos nos na Grama Alta + ao longo das trilhas.
local DadosBiomas = require(ReplicatedStorage.Shared.Data.Biomas)
local B = DadosBiomas.porId
local ARV = DadosBiomas.marcos.ARVORE
local NODES = {
	-- item, nome, cor, spots {x,z,raio,quantidade}
	{ item = "fibra", name = "Talo de Fibra", color = Color3.fromRGB(90, 170, 60), spots = { {0,0,170,20}, {-150,-60,80,8}, {150,150,90,8} } },
	{ item = "graveto", name = "Graveto", color = Color3.fromRGB(120, 85, 50), spots = { {0,0,170,18}, {ARV.x + 60,ARV.z - 60,110,10}, {-200,200,90,6}, {200,-60,90,6} } },
	{ item = "seiva", name = "Gota de Seiva", color = Color3.fromRGB(240, 180, 60), spots = { {ARV.x + 50,ARV.z - 50,90,6}, {-150,180,70,5}, {170,-110,70,4} } },
	{ item = "pedra", name = "Pedrinha", color = Color3.fromRGB(150, 150, 155), spots = { {0,0,170,16}, {B.Calcada.x,B.Calcada.z - 60,100,10}, {-180,60,80,6}, {220,40,80,6} } },
	{ item = "folha", name = "Folha Larga", color = Color3.fromRGB(60, 150, 70), spots = { {B.Horta.x,B.Horta.z,120,12}, {B.Pantanal.x + 60,B.Pantanal.z,120,8}, {-90,90,90,8}, {110,-90,90,6} } },
	{ item = "petala", name = "Petala", color = Color3.fromRGB(240, 140, 190), spots = { {B.Horta.x,B.Horta.z,120,10} } },
	{ item = "alga", name = "Alga da Poca", color = Color3.fromRGB(50, 170, 150), spots = { {-455,160,90,10} } },
	{ item = "areia", name = "Areia Fina", color = Color3.fromRGB(235, 205, 130), spots = { {B.Areal.x - 5,B.Areal.z + 30,100,10} } },
	{ item = "quitina", name = "Quitina", color = Color3.fromRGB(90, 60, 40), spots = { {B.Areal.x - 5,B.Areal.z + 30,100,6} } },
	{ item = "brasa", name = "Brasa Viva", color = Color3.fromRGB(240, 100, 40), spots = { {B.Churrasqueira.x,B.Churrasqueira.z,90,8} } },
	{ item = "vidro", name = "Caco de Vidro", color = Color3.fromRGB(170, 220, 235), spots = { {B.Calcada.x,B.Calcada.z - 60,100,8}, {0,-210,90,5} } },
}
-- QG-007: kit inicial GARANTIDO em volta da tampinha (spawn): posicoes fixas, sem sorteio
local INICIAIS = {
	pedra = { {14, 8}, {-12, 12}, {4, -16}, {20, -8}, {-18, -6}, {9, 22} },
	graveto = { {-6, 18}, {17, 15}, {-20, 4}, {12, -18}, {-10, -20}, {24, 2} },
}
local ESCALA = 1.35 -- QG-007: todo no de recurso maior (le de longe)
local ESCALA_INICIAL = 1.8
local DIST_PROMPT = 16 -- QG-007: era 11
local DIST_PROMPT_INICIAL = 20
local ITEMS = { "fibra","graveto","seiva","pedra","folha","petala","alga","areia","quitina","brasa","vidro" }

local function inv(player, item) return player:GetAttribute("Inv_" .. item) or 0 end
local function addInv(player, item, n) player:SetAttribute("Inv_" .. item, inv(player, item) + n) end

Players.PlayerAdded:Connect(function(player)
	for _, item in ipairs(ITEMS) do
		if player:GetAttribute("Inv_" .. item) == nil then player:SetAttribute("Inv_" .. item, 0) end
	end
end)

local folder = Instance.new("Folder")
folder.Name = "Recursos"
folder.Parent = workspace
local rng = Random.new(20261221)

-- QG-006: chao valido para o no. Antes o raio saia de y=200 (dentro do tronco de 900) e
-- aceitava qualquer coisa: no nascia dentro da mangueira, em cima de tabua/churrasqueira,
-- no fundo da rachadura ou boiando na poca. Agora rejeita e o chamador sorteia de novo.
local LIMITE_X, LIMITE_Z_SUL, LIMITE_Z_NORTE = DadosBiomas.LIMITE_X, DadosBiomas.LIMITE_Z_SUL, DadosBiomas.LIMITE_Z_NORTE
local hitParams = RaycastParams.new()
hitParams.FilterDescendantsInstances = { folder }
hitParams.FilterType = Enum.RaycastFilterType.Exclude
hitParams.RespectCanCollide = true -- ignora grama/decoracao sem colisao
local terraParams = RaycastParams.new()
terraParams.FilterDescendantsInstances = { workspace.Terrain }
terraParams.FilterType = Enum.RaycastFilterType.Include
terraParams.IgnoreWater = true

local function groundY(x, z, aceitaAgua)
	if math.abs(x) > LIMITE_X - 6 or z > LIMITE_Z_SUL - 6 or z < LIMITE_Z_NORTE then
		return nil
	end
	local origem, dir = Vector3.new(x, 1200, z), Vector3.new(0, -1400, 0)
	local terra = workspace:Raycast(origem, dir, terraParams)
	local hit = workspace:Raycast(origem, dir, hitParams)
	if not terra or not hit then
		return nil
	end
	if hit.Instance == workspace.Terrain then
		if hit.Material == Enum.Material.Water then
			return aceitaAgua and hit.Position.Y or nil
		end
		if hit.Position.Y < -5 and not aceitaAgua then
			return nil -- fundo da rachadura / leito da poca
		end
		return hit.Position.Y
	end
	-- parte: so aceita superficie baixa e andavel (placa da calcada, raiz rasteira)
	if hit.Position.Y - terra.Position.Y > 6 then
		return nil
	end
	return hit.Position.Y
end

local function part(parent, size, cf, color, material, shape, transparency)
	local q = Instance.new("Part")
	q.Anchored = true
	q.CanCollide = false
	q.Size = size
	q.CFrame = cf
	q.Color = color
	q.Material = material or Enum.Material.SmoothPlastic
	if shape then q.Shape = shape end
	q.Transparency = transparency or 0
	q.TopSurface = Enum.SurfaceType.Smooth
	q.BottomSurface = Enum.SurfaceType.Smooth
	q.Parent = parent
	return q
end

local function buildVisual(def, model, x, y, z)
	local item = def.item
	local base = CFrame.new(x, y, z)
	if item == "fibra" then
		for i = -2, 2 do
			part(model, Vector3.new(0.35, 4.6, 0.9), base * CFrame.new(i * 0.55, 2.1, 0) * CFrame.Angles(math.rad(i * 7), 0, math.rad(i * 9)), def.color, Enum.Material.Grass)
		end
	elseif item == "graveto" then
		part(model, Vector3.new(5.2, 0.55, 0.55), base * CFrame.new(0, 0.7, 0) * CFrame.Angles(0, math.rad(25), math.rad(8)), def.color, Enum.Material.Wood, Enum.PartType.Cylinder)
		part(model, Vector3.new(2.2, 0.4, 0.4), base * CFrame.new(0.8, 1.25, 0.4) * CFrame.Angles(0, math.rad(-30), math.rad(38)), def.color, Enum.Material.Wood, Enum.PartType.Cylinder)
	elseif item == "seiva" then
		part(model, Vector3.new(0.35, 2.6, 0.35), base * CFrame.new(0, 1.3, 0), Color3.fromRGB(110, 75, 45), Enum.Material.Wood, Enum.PartType.Cylinder)
		part(model, Vector3.new(1.1, 1.7, 1.1), base * CFrame.new(0, 3, 0), def.color, Enum.Material.Glass, Enum.PartType.Ball, 0.2)
	elseif item == "pedra" then
		-- QG-006: blocos tortos sobrepostos = seixo facetado (2 cunhas liam como rampa/telha)
		local R = math.rad
		part(model, Vector3.new(3.2, 2.1, 2.7), base * CFrame.new(0, 0.85, 0) * CFrame.Angles(R(14), R(35), R(-9)), def.color, Enum.Material.Rock)
		part(model, Vector3.new(2.3, 1.8, 2.1), base * CFrame.new(0.5, 1.35, 0.35) * CFrame.Angles(R(-22), R(68), R(27)), Color3.fromRGB(168, 164, 158), Enum.Material.Rock)
		part(model, Vector3.new(1.5, 1.1, 1.4), base * CFrame.new(2.1, 0.45, -0.9) * CFrame.Angles(R(31), R(12), R(41)), Color3.fromRGB(118, 116, 122), Enum.Material.Rock)
	elseif item == "folha" then
		part(model, Vector3.new(4.6, 0.25, 2.6), base * CFrame.new(0, 1.5, 0) * CFrame.Angles(math.rad(-18), math.rad(20), math.rad(10)), def.color, Enum.Material.Grass)
		part(model, Vector3.new(0.3, 2.2, 0.3), base * CFrame.new(-1.8, 0.8, -0.5) * CFrame.Angles(0, 0, math.rad(35)), Color3.fromRGB(70, 120, 50), Enum.Material.Grass, Enum.PartType.Cylinder)
	elseif item == "petala" then
		for i = 0, 4 do
			local a = math.rad(i * 72)
			part(model, Vector3.new(2.2, 0.22, 1.4), base * CFrame.new(math.cos(a) * 1.25, 1.15, math.sin(a) * 1.25) * CFrame.Angles(0, -a, math.rad(-16)), def.color, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		end
		part(model, Vector3.new(1, 1, 1), base * CFrame.new(0, 1.25, 0), Color3.fromRGB(250, 210, 70), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		part(model, Vector3.new(0.3, 2.3, 0.3), base * CFrame.new(0, 0.55, 0), Color3.fromRGB(70, 140, 60), Enum.Material.Grass, Enum.PartType.Cylinder)
	elseif item == "alga" then
		for i = -2, 2 do
			part(model, Vector3.new(0.45, 4.2, 0.8), base * CFrame.new(i * 0.6, 1.9, math.sin(i) * 0.5) * CFrame.Angles(math.rad(i * 10), 0, math.rad(i * 12)), def.color, Enum.Material.Grass)
		end
	elseif item == "areia" then
		part(model, Vector3.new(4.4, 1.7, 4.4), base * CFrame.new(0, 0.55, 0), def.color, Enum.Material.Sand, Enum.PartType.Ball)
		part(model, Vector3.new(2.4, 1.2, 2.4), base * CFrame.new(0.5, 1.25, 0.3), Color3.fromRGB(245, 220, 160), Enum.Material.Sand, Enum.PartType.Ball)
	elseif item == "quitina" then
		-- QG-006: caco de carapaca = placas finas em V (casca quebrada), brilho de besouro
		local R = math.rad
		local a = part(model, Vector3.new(2.8, 0.3, 2.2), base * CFrame.new(-0.6, 0.9, 0) * CFrame.Angles(R(-8), R(18), R(24)), def.color, Enum.Material.SmoothPlastic)
		local b = part(model, Vector3.new(2.4, 0.3, 2.0), base * CFrame.new(0.9, 0.9, 0.2) * CFrame.Angles(R(6), R(18), R(-28)), Color3.fromRGB(125, 82, 52), Enum.Material.SmoothPlastic)
		part(model, Vector3.new(1.4, 0.25, 1.1), base * CFrame.new(1.9, 0.35, -1.2) * CFrame.Angles(R(14), R(-40), R(9)), def.color, Enum.Material.SmoothPlastic)
		a.Reflectance, b.Reflectance = 0.12, 0.12
	elseif item == "brasa" then
		-- QG-006: carvao em pedacos angulosos com rachaduras acesas (nao mais bola + bola neon)
		local R = math.rad
		local carvao = Color3.fromRGB(45, 38, 36)
		part(model, Vector3.new(2.6, 1.5, 2.1), base * CFrame.new(0, 0.7, 0) * CFrame.Angles(R(10), R(25), R(-7)), carvao, Enum.Material.Slate)
		part(model, Vector3.new(1.7, 1.2, 1.5), base * CFrame.new(1.4, 0.55, 0.9) * CFrame.Angles(R(-18), R(60), R(20)), Color3.fromRGB(60, 50, 46), Enum.Material.Slate)
		part(model, Vector3.new(0.35, 0.3, 1.9), base * CFrame.new(-0.3, 1.47, 0.1) * CFrame.Angles(R(10), R(25), R(-7)), def.color, Enum.Material.Neon)
		local glow = part(model, Vector3.new(1.6, 0.3, 0.35), base * CFrame.new(0.2, 1.45, -0.3) * CFrame.Angles(R(10), R(25), R(-7)), def.color, Enum.Material.Neon)
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 120, 40)
		light.Range = 11
		light.Brightness = 1.4
		light.Parent = glow
	elseif item == "vidro" then
		part(model, Vector3.new(0.35, 3.8, 2), base * CFrame.new(0, 1.8, 0) * CFrame.Angles(0, math.rad(20), math.rad(14)), def.color, Enum.Material.Glass, nil, 0.35)
		part(model, Vector3.new(0.3, 2.5, 1.4), base * CFrame.new(1.1, 1.2, 0.5) * CFrame.Angles(0, math.rad(-25), math.rad(-20)), def.color, Enum.Material.Glass, nil, 0.35)
	end
end

-- QG-007: brilho leve (faisca lenta) em todo no; luz quente so no kit inicial (barato no mobile)
local TEX_BRILHO = "rbxasset://textures/particles/sparkles_main.dds"
local function brilho(anchor, inicial)
	local e = Instance.new("ParticleEmitter")
	e.Name = "BrilhoRecurso"
	e.Texture = TEX_BRILHO
	e.Rate = inicial and 2.5 or 0.7 -- QG-022: 3/1.2 -> 2.5/0.7 (menos particulas vivas por no; brilho continua legivel)
	e.Lifetime = NumberRange.new(1.2, 1.8)
	e.Speed = NumberRange.new(0.6, 1.4)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Acceleration = Vector3.new(0, 1.2, 0)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.4, inicial and 0.9 or 0.65), NumberSequenceKeypoint.new(1, 0.1) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.15), NumberSequenceKeypoint.new(1, 1) })
	e.Color = ColorSequence.new(Color3.fromRGB(255, 244, 196))
	e.LightEmission = 0.9
	e.Parent = anchor
	if inicial then
		local l = Instance.new("PointLight")
		l.Name = "LuzRecurso"
		l.Color = Color3.fromRGB(255, 226, 160)
		l.Range = 9
		l.Brightness = 0.7
		l.Shadows = false
		l.Parent = anchor
	end
end

local function makeNode(def, x, z, y, inicial)
	local model = Instance.new("Model")
	model.Name = def.name
	model:SetAttribute("Item", def.item) -- QG-007: beacon de missao acha o no mais perto pelo item
	model:SetAttribute("Ativo", true)
	model.Parent = folder
	buildVisual(def, model, x, y, z)
	-- escala em volta do ponto no chao (nao afunda nem flutua)
	model.WorldPivot = CFrame.new(x, y, z)
	model:ScaleTo(inicial and ESCALA_INICIAL or ESCALA)
	local anchor = Instance.new("Part")
	anchor.Name = "Anchor"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(2, 2, 2)
	anchor.Position = Vector3.new(x, y + 2.5, z)
	anchor.Parent = model
	model.PrimaryPart = anchor
	brilho(anchor, inicial)
	local prompt = Instance.new("ProximityPrompt")
	local precisaMachado = def.item == "fibra" or def.item == "folha"
	prompt.ActionText = precisaMachado and "Cortar com Machado" or "Coletar"
	prompt.ObjectText = precisaMachado and (def.name .. " (precisa do Machado de Pedra)") or def.name
	prompt.HoldDuration = 0.35
	prompt.MaxActivationDistance = inicial and DIST_PROMPT_INICIAL or DIST_PROMPT
	prompt.RequiresLineOfSight = false -- grama/capim na frente nao esconde o prompt
	prompt.Parent = anchor
	local busy = false
	prompt.Triggered:Connect(function(player)
		if busy then return end
		if precisaMachado and not player:GetAttribute("Has_machado_pedra") then
			local n = ReplicatedStorage.Remotes:FindFirstChild("Notify")
			if n then n:FireClient(player, "Pickup", "Precisa do Machado de Pedra (C) para cortar", 0, 0, "") end
			return
		end
		-- servidor valida a distancia (o prompt e do cliente)
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root or (root.Position - anchor.Position).Magnitude > prompt.MaxActivationDistance + 8 then return end
		busy = true
		local bonus = (player:GetAttribute("Has_machado_pedra") and not Desgaste.gastoTotal(player, "machado_pedra")) and 2 or 1
		if precisaMachado then Desgaste.usar(player, "machado_pedra") end
		addInv(player, def.item, bonus)
		local notify = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
		notify = notify and notify:FindFirstChild("Notify")
		if notify then notify:FireClient(player, "Pickup", def.name, bonus, inv(player, def.item), def.item) end
		model:SetAttribute("Ativo", false)
		for _, q in ipairs(model:GetDescendants()) do
			if q:IsA("BasePart") and q ~= anchor then q.Transparency = 1 end
			if q:IsA("PointLight") or q:IsA("ParticleEmitter") then q.Enabled = false end
		end
		prompt.Enabled = false
		task.delay(inicial and 20 or 45, function() -- kit inicial volta rapido
			model:Destroy()
			makeNode(def, x, z, y, inicial)
		end)
	end)
end

task.spawn(function()
	task.wait(3) -- espera o mundo montar
	-- QG-006: groundY agora rejeita chao ausente; garante que o ultimo bloco do mundo (Biomas) ja existe
	local quintal = workspace:WaitForChild("Quintal", 30)
	if quintal then
		quintal:WaitForChild("LataInterior", 60)
	end
	local feitos, falhas = 0, 0
	-- QG-007: kit inicial garantido (posicao fixa; se o raio falhar, usa o chao do terreno)
	for _, def in ipairs(NODES) do
		local pos = INICIAIS[def.item]
		if pos then
			for _, p in ipairs(pos) do
				local y = groundY(p[1], p[2], false)
				if not y then
					local t = workspace:Raycast(Vector3.new(p[1], 1200, p[2]), Vector3.new(0, -1400, 0), terraParams)
					y = t and t.Position.Y or 0
				end
				makeNode(def, p[1], p[2], y, true)
				feitos += 1
			end
		end
	end
	for _, def in ipairs(NODES) do
		local agua = def.item == "alga"
		for _, spot in ipairs(def.spots) do
			for _ = 1, spot[4] do
				local achou = false
				for _ = 1, 14 do -- sorteia ate achar chao valido
					local a = rng:NextNumber(0, math.pi * 2)
					local d = rng:NextNumber(agua and 0 or 18, spot[3])
					local x, z = spot[1] + math.cos(a) * d, spot[2] + math.sin(a) * d
					local y = groundY(x, z, agua)
					if y then
						makeNode(def, x, z, y)
						feitos += 1
						achou = true
						break
					end
				end
				if not achou then
					falhas += 1
				end
			end
		end
	end
	print(string.format("[Quintal] recursos espalhados por bioma: %d nos (%d sem chao valido)", feitos, falhas))
end)

craftRemote.OnServerEvent:Connect(function(player, recipeId)
	if typeof(recipeId) ~= "string" then return end
	for _, r in ipairs(Recipes) do
		if r.id == recipeId then
			if player:GetAttribute("Has_" .. r.id) then return end
			for item, n in pairs(r.cost) do
				if inv(player, item) < n then return end
			end
			for item, n in pairs(r.cost) do addInv(player, item, -n) end
			player:SetAttribute("Has_" .. r.id, true)
			print("[Quintal] " .. player.Name .. " craftou " .. r.name)
			return
		end
	end
end)
