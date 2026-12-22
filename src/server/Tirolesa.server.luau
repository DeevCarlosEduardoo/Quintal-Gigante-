-- QG-026 tirolesas fixas: dos topos ja escalaveis (copa da mangueira e poste do varal) ate perto da tampinha.
-- So descida. O servidor valida, ancora o jogador e move; sempre solta no fim, na morte ou em erro.
-- O jogo nao tem dano de queda, e a chegada e rente ao chao.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Util = require(ReplicatedStorage.Shared.Systems.Util)
local Dados = require(ReplicatedStorage.Shared.Data.Tirolesa)

local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local Mat = Enum.Material

local pasta = Instance.new("Folder")
pasta.Name = "Tirolesas"
pasta.Parent = workspace

local andando: { [Player]: boolean } = {}

local function placa(parte: BasePart, titulo: string, sub: string, cor: Color3)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(220, 44)
	bb.StudsOffset = V3(0, 4, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 170
	bb.Parent = parte
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Text = titulo .. "\n" .. sub
	l.Font = Enum.Font.GothamBold
	l.TextSize = 15
	l.TextColor3 = cor
	l.TextStrokeTransparency = 0.25
	l.Parent = bb
end

local function poste(base: Vector3, topo: Vector3, cor: Color3)
	Util.cilindro(pasta, base, topo, 1.4, rgb(112, 76, 46), Mat.Wood, "PosteTirolesa", false)
	return Util.parte(pasta, V3(0.3, 2.2, 3.6), CF(topo + V3(0, 0.8, 0)), cor, Mat.Neon, "BandeiraTirolesa", { collide = false })
end

local function andar(player: Player, a: Vector3, b: Vector3)
	if andando[player] or player:GetAttribute("Caido") then return end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local raiz = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hum or not raiz or hum.Health <= 0 or raiz.Anchored then return end
	andando[player] = true
	local pendura = V3(0, Dados.PENDURA, 0)
	local de, ate = a - pendura, b - pendura
	local olhar = V3(ate.X - de.X, 0, ate.Z - de.Z).Unit
	local duracao = (ate - de).Magnitude / Dados.VELOCIDADE
	local ok, erro = pcall(function()
		raiz.Anchored = true
		local t = 0
		while t < 1 and char.Parent and player.Parent and hum.Health > 0 and not player:GetAttribute("Caido") do
			t = math.min(1, t + RunService.Heartbeat:Wait() / duracao)
			local pos = de:Lerp(ate, t)
			raiz.CFrame = CFrame.lookAt(pos, pos + olhar)
		end
	end)
	if raiz.Parent then
		raiz.Anchored = false
		raiz.AssemblyLinearVelocity = Vector3.zero
	end
	andando[player] = nil
	if not ok then warn("[Quintal] tirolesa: " .. tostring(erro)) end
end

local function montar(linha, topo: Vector3)
	local x, z = linha.chegada.x, linha.chegada.z
	local chao = Util.chao(x, z)
	-- poste de saida fica deslocado do centro do topo, para nao cobrir o tesouro
	local rumo = V3(x - topo.X, 0, z - topo.Z).Unit
	local pe = topo + rumo * 9
	local a = pe + V3(0, Dados.ALTURA_CABO, 0)
	local b = V3(x, chao + Dados.ALTURA_CABO, z)
	poste(pe, a, linha.cor)
	poste(V3(x, chao - 1, z), b, linha.cor)
	Util.cilindro(pasta, a, b, 0.5, linha.cor, Mat.Metal, "CaboTirolesa", false)

	local punho = Util.parte(pasta, V3(3, 0.6, 0.6), CFrame.lookAt(a - V3(0, 1.5, 0), a - V3(0, 1.5, 0) + rumo), linha.cor, Mat.Wood, "Punho", { collide = false })
	placa(punho, "🪂 " .. linha.nome, "desce ate perto da tampinha", linha.cor)
	local marco = Util.parte(pasta, V3(3, 0.4, 3), CF(x, chao + 0.3, z), linha.cor, Mat.Neon, "MarcoChegada", { collide = false })
	placa(marco, "Chegada", linha.nome, linha.cor)

	local ancora = Util.parte(pasta, V3(1, 1, 1), CF(pe + V3(0, 4, 0)), linha.cor, nil, "Anchor", { transparency = 1, collide = false })
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = "Descer"
	pr.ObjectText = linha.nome
	pr.HoldDuration = 0.5
	pr.MaxActivationDistance = 12
	pr.RequiresLineOfSight = false
	pr.Parent = ancora
	pr.Triggered:Connect(function(player)
		if Util.distancia(player, ancora.Position) > 22 then return end
		andar(player, a, b)
	end)
end

Players.PlayerRemoving:Connect(function(p) andando[p] = nil end)

task.spawn(function()
	local rotas = workspace:WaitForChild("Verticalidade", 60)
	if not rotas then
		warn("[Quintal] tirolesa: rotas de verticalidade ausentes")
		return
	end
	for _, linha in Dados.linhas do
		local limite = os.clock() + 90
		while not rotas:GetAttribute(linha.topo) and os.clock() < limite do task.wait(0.5) end
		local topo = rotas:GetAttribute(linha.topo)
		if typeof(topo) == "Vector3" then
			montar(linha, topo)
		else
			warn("[Quintal] tirolesa sem topo: " .. linha.id)
		end
	end
	print("[Quintal] tirolesas prontas (QG-026)")
end)
