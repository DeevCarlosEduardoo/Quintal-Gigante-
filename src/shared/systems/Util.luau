-- QG-010: helpers de servidor compartilhados (partes ancoradas, chao, inventario, premios com prompt).
-- Usado por Verticalidade, Vida e Consumo. So roda no servidor (cria instancias no workspace).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Util = {}

local V3 = Vector3.new

local terraParams = RaycastParams.new()
terraParams.FilterDescendantsInstances = { workspace.Terrain }
terraParams.FilterType = Enum.RaycastFilterType.Include
terraParams.IgnoreWater = true

-- altura do terreno em (x,z); 0 se nao achar
function Util.chao(x: number, z: number): number
	local h = workspace:Raycast(V3(x, 1200, z), V3(0, -1400, 0), terraParams)
	return h and h.Position.Y or 0
end

function Util.parte(pai: Instance, size: Vector3, cf: CFrame, cor: Color3, mat: Enum.Material?, nome: string?, o: { [string]: any }?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = cor
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Name = nome or "Parte"
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = false
	if o then
		if o.shape then p.Shape = o.shape end
		if o.transparency then p.Transparency = o.transparency end
		if o.sombra then p.CastShadow = true end
		if o.collide == false then
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
		end
	end
	p.Parent = pai
	return p
end

-- cilindro entre dois pontos
function Util.cilindro(pai: Instance, a: Vector3, b: Vector3, d: number, cor: Color3, mat: Enum.Material?, nome: string?, collide: boolean?): Part
	local dir = b - a
	local mid = (a + b) / 2
	local up = math.abs(dir.Unit.Y) > 0.99 and Vector3.xAxis or Vector3.yAxis
	local cf = CFrame.lookAt(mid, b, up) * CFrame.Angles(0, math.rad(90), 0)
	return Util.parte(pai, V3(dir.Magnitude, d, d), cf, cor, mat, nome, { shape = Enum.PartType.Cylinder, collide = collide })
end

function Util.bola(pai: Instance, pos: Vector3, d: number, cor: Color3, mat: Enum.Material?, nome: string?, collide: boolean?): Part
	return Util.parte(pai, V3(d, d, d), CFrame.new(pos), cor, mat, nome, { shape = Enum.PartType.Ball, collide = collide })
end

-- disco horizontal (eixo vertical), centro em pos
function Util.disco(pai: Instance, pos: Vector3, d: number, h: number, cor: Color3, mat: Enum.Material?, nome: string?, collide: boolean?): Part
	return Util.parte(pai, V3(h, d, d), CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)), cor, mat, nome, { shape = Enum.PartType.Cylinder, collide = collide })
end

function Util.inv(player: Player, item: string): number
	return player:GetAttribute("Inv_" .. item) or 0
end

function Util.addInv(player: Player, item: string, n: number)
	player:SetAttribute("Inv_" .. item, Util.inv(player, item) + n)
end

-- toast de coleta do cliente (tipo "Pickup": nome, qtd, total, item)
function Util.avisar(player: Player, nome: string, qtd: number, total: number, item: string?)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local notify = remotes and remotes:FindFirstChild("Notify")
	if notify then
		notify:FireClient(player, "Pickup", nome, qtd, total, item or "")
	end
end

function Util.distancia(player: Player, pos: Vector3): number
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	return root and (root.Position - pos).Magnitude or math.huge
end

-- brilho de particula (faisca lenta); cor e tamanho ajustaveis
function Util.faisca(pai: Instance, cor: Color3, taxa: number, tamanho: number)
	local e = Instance.new("ParticleEmitter")
	e.Name = "Faisca"
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Rate = taxa
	e.Lifetime = NumberRange.new(1.2, 2)
	e.Speed = NumberRange.new(0.6, 1.6)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Acceleration = Vector3.new(0, 1.2, 0)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.4, tamanho), NumberSequenceKeypoint.new(1, 0.1) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.15), NumberSequenceKeypoint.new(1, 1) })
	e.Color = ColorSequence.new(cor)
	e.LightEmission = 0.9
	e.Parent = pai
	return e
end

-- Ponto interativo com prompt (orvalho, seiva, tesouro de topo). Servidor valida distancia e consumo.
-- cfg: pos, pai, nome, acao, objeto, dist, hold, respawn, visual(model, pos), usar(player) -> boolean (consumiu?)
function Util.ponto(cfg)
	local model = Instance.new("Model")
	model.Name = cfg.nome
	model:SetAttribute("Ativo", true)
	model.Parent = cfg.pai
	cfg.visual(model, cfg.pos)
	local anchor = Util.parte(model, V3(2, 2, 2), CFrame.new(cfg.pos + V3(0, cfg.altPrompt or 2.5, 0)), Color3.new(1, 1, 1), nil, "Anchor", { transparency = 1, collide = false })
	model.PrimaryPart = anchor
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = cfg.acao
	prompt.ObjectText = cfg.objeto
	prompt.HoldDuration = cfg.hold or 0.5
	prompt.MaxActivationDistance = cfg.dist or 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = anchor
	local originais = {}
	for _, q in model:GetDescendants() do
		if q:IsA("BasePart") and q ~= anchor then originais[q] = q.Transparency end
	end
	local ocupado = false
	prompt.Triggered:Connect(function(player)
		if ocupado or not model:GetAttribute("Ativo") then return end
		if Util.distancia(player, anchor.Position) > prompt.MaxActivationDistance + 8 then return end
		if not cfg.usar(player) then return end
		ocupado = true
		model:SetAttribute("Ativo", false)
		prompt.Enabled = false
		for q in originais do q.Transparency = 1 end
		for _, q in model:GetDescendants() do
			if q:IsA("PointLight") or q:IsA("ParticleEmitter") then q.Enabled = false end
		end
		task.delay(cfg.respawn or 60, function()
			for q, t in originais do q.Transparency = t end
			for _, q in model:GetDescendants() do
				if q:IsA("PointLight") or q:IsA("ParticleEmitter") then q.Enabled = true end
			end
			prompt.Enabled = true
			model:SetAttribute("Ativo", true)
			ocupado = false
		end)
	end)
	return model, prompt
end

-- 0 (dia) .. 1 (noite fechada), atributo do workspace mantido por Noite.server
function Util.noite(): number
	return workspace:GetAttribute("Noite") or 0
end

return Util
