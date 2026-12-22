-- Itens equipaveis de verdade: machado/lanca na mao, armadura no corpo.
local Players = game:GetService("Players")

local function part(parent, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.CanCollide = false; p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function makeTool(nome, build)
	local tool = Instance.new("Tool")
	tool.Name = nome
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	local handle = part(tool, Vector3.new(0.35, 3.6, 0.35), CFrame.new(), Color3.fromRGB(120, 82, 50), Enum.Material.Wood, Enum.PartType.Cylinder)
	handle.Name = "Handle"
	build(tool, handle)
	return tool
end

local function weldTo(handle, p)
	local w = Instance.new("WeldConstraint")
	w.Part0 = handle; w.Part1 = p; w.Parent = p
end

local function darFerramentas(player)
	local backpack = player:WaitForChild("Backpack")
	if player:GetAttribute("Has_machado_pedra") and not backpack:FindFirstChild("Machado de Pedra") and not (player.Character and player.Character:FindFirstChild("Machado de Pedra")) then
		makeTool("Machado de Pedra", function(tool, handle)
			local pedra = Instance.new("WedgePart")
			pedra.Size = Vector3.new(1.5, 1.6, 0.6)
			pedra.CFrame = CFrame.new(0.55, 1.55, 0) * CFrame.Angles(0, 0, math.rad(-90))
			pedra.Color = Color3.fromRGB(135, 135, 142)
			pedra.Material = Enum.Material.Rock
			pedra.CanCollide = false; pedra.Massless = true
			pedra.Parent = tool
			weldTo(handle, pedra)
			weldTo(handle, part(tool, Vector3.new(0.5, 0.7, 0.5), CFrame.new(0, 1.35, 0), Color3.fromRGB(90, 170, 60), Enum.Material.Grass, Enum.PartType.Cylinder))
		end).Parent = backpack
	end
	if player:GetAttribute("Has_lanca_fibra") and not backpack:FindFirstChild("Lanca de Fibra") and not (player.Character and player.Character:FindFirstChild("Lanca de Fibra")) then
		makeTool("Lanca de Fibra", function(tool, handle)
			handle.Size = Vector3.new(0.3, 5.2, 0.3)
			local ponta = Instance.new("WedgePart")
			ponta.Size = Vector3.new(0.55, 1.7, 0.55)
			ponta.CFrame = CFrame.new(0, 3.35, 0)
			ponta.Color = Color3.fromRGB(160, 160, 168)
			ponta.Material = Enum.Material.Rock
			ponta.CanCollide = false; ponta.Massless = true
			ponta.Parent = tool
			weldTo(handle, ponta)
			weldTo(handle, part(tool, Vector3.new(0.48, 0.6, 0.48), CFrame.new(0, 2.45, 0), Color3.fromRGB(90, 170, 60), Enum.Material.Grass, Enum.PartType.Cylinder))
		end).Parent = backpack
	end
end

local function vestirArmadura(player)
	local char = player.Character
	if not char or char:FindFirstChild("ArmaduraFolha") then return end
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if not torso then return end
	local folder = Instance.new("Folder")
	folder.Name = "ArmaduraFolha"
	folder.Parent = char
	local verde, verdeEscuro = Color3.fromRGB(80, 175, 65), Color3.fromRGB(55, 130, 48)
	local function placa(size, offset, cor)
		local p = part(folder, size, torso.CFrame * offset, cor, Enum.Material.Grass)
		local w = Instance.new("WeldConstraint")
		w.Part0 = torso; w.Part1 = p; w.Parent = p
	end
	placa(Vector3.new(2.1, 2.3, 0.35), CFrame.new(0, 0, -0.75), verde) -- peito
	placa(Vector3.new(2.1, 2.3, 0.35), CFrame.new(0, 0, 0.75), verdeEscuro) -- costas
	placa(Vector3.new(1.1, 0.4, 1.1), CFrame.new(-1.35, 0.95, 0), verde) -- ombro E
	placa(Vector3.new(1.1, 0.4, 1.1), CFrame.new(1.35, 0.95, 0), verde) -- ombro D
	placa(Vector3.new(2.2, 0.9, 1.5), CFrame.new(0, -1.25, 0), verdeEscuro) -- saia de folha
end

Players.PlayerAdded:Connect(function(player)
	for _, attr in ipairs({ "Has_machado_pedra", "Has_lanca_fibra" }) do
		player:GetAttributeChangedSignal(attr):Connect(function() darFerramentas(player) end)
	end
	player:GetAttributeChangedSignal("Has_armadura_folha"):Connect(function()
		if player:GetAttribute("Has_armadura_folha") then vestirArmadura(player) end
	end)
	player.CharacterAdded:Connect(function()
		task.wait(0.5)
		darFerramentas(player)
		if player:GetAttribute("Has_armadura_folha") then vestirArmadura(player) end
	end)
end)
