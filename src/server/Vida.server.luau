-- QG-010 comportamento: fila de formigas carregando folha rumo ao formigueiro do areal (cenario vivo, sem
-- combate). Joaninha pastando, sapo parado e vespa patrulhando vivem em Combat.server.luau (VARIANTES).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(ReplicatedStorage.Shared.Systems.Util)

local V3, rgb = Vector3.new, Color3.fromRGB

-- formigueiro do Areal: mesma conta do mundo (272 + 260, 130 / buraco em 258 + 260, 118)
local BURACO = V3(518, 0, 118)
-- trilha (segue o caminho spawn -> Areal e termina no buraco); ate o ponto 4 e a trilha de terra
local TRILHA = { V3(70, 0, -20), V3(170, 0, -14), V3(260, 0, 18), V3(350, 0, 50), V3(430, 0, 78), V3(488, 0, 104), BURACO }
local LADO = 7 -- a fila anda ao lado da trilha, nao em cima do centro
local VEL = 6 -- studs/s
local PASSO = 0.15 -- s por atualizacao
local CARREGANDO, VOLTANDO = 12, 5

local pasta = Instance.new("Folder")
pasta.Name = "FilaFormigas"
pasta.Parent = workspace

-- comprimento acumulado da trilha
local acumulado, total = { 0 }, 0
for i = 2, #TRILHA do
	total += (TRILHA[i] - TRILHA[i - 1]).Magnitude
	acumulado[i] = total
end

-- ponto e direcao na distancia s da trilha
local function naTrilha(s: number): (Vector3, Vector3)
	s = math.clamp(s, 0, total)
	for i = 2, #TRILHA do
		if s <= acumulado[i] then
			local a, b = TRILHA[i - 1], TRILHA[i]
			local dir = (b - a).Unit
			local lateral = V3(-dir.Z, 0, dir.X)
			return a + dir * (s - acumulado[i - 1]) + lateral * LADO, dir
		end
	end
	return TRILHA[#TRILHA], V3(1, 0, 0)
end

local function novaFormiga(carrega: boolean)
	local m = Instance.new("Model")
	m.Name = carrega and "FormigaCarregando" or "FormigaVoltando"
	local marrom, escuro = rgb(150, 70, 38), rgb(112, 50, 30)
	local s = 0.75
	local corpo = Util.bola(m, V3(), 2.6 * s, marrom, Enum.Material.SmoothPlastic, "Abdomen", false)
	Util.bola(m, V3(0, 0, -1.7 * s), 1.9 * s, escuro, Enum.Material.SmoothPlastic, "Torax", false)
	Util.bola(m, V3(0, 0.3 * s, -3.2 * s), 2.2 * s, marrom, Enum.Material.SmoothPlastic, "Cabeca", false)
	for lado = -1, 1, 2 do
		Util.cilindro(m, V3(lado * 0.4, 0, -1.4) * s, V3(lado * 2.2, -1.5, -1.4) * s, 0.3 * s, escuro, Enum.Material.SmoothPlastic, "Pata", false)
		Util.cilindro(m, V3(lado * 0.4, 0, -2.4) * s, V3(lado * 2.2, -1.5, -2.9) * s, 0.3 * s, escuro, Enum.Material.SmoothPlastic, "Pata", false)
	end
	if carrega then
		-- folha em pe sobre o dorso (maior que a formiga: a imagem classica)
		Util.parte(m, V3(5, 0.25, 3.4) * s, CFrame.new(0, 2.6 * s, -1.2 * s) * CFrame.Angles(math.rad(-35), 0, math.rad(8)), rgb(78, 170, 62), Enum.Material.Grass, "FolhaCarregada", { collide = false })
	end
	m.PrimaryPart = corpo
	m.Parent = pasta
	return m
end

local formigas = {}
for i = 1, CARREGANDO do
	table.insert(formigas, { m = novaFormiga(true), s = (i - 1) * (total / CARREGANDO), ida = true, pausa = 0 })
end
for i = 1, VOLTANDO do
	table.insert(formigas, { m = novaFormiga(false), s = total - (i - 1) * (total / VOLTANDO), ida = false, pausa = 0 })
end

local function poe(f, s: number)
	local pos, dir = naTrilha(s)
	local lado = V3(-dir.Z, 0, dir.X) * (f.ida and 0 or -2 * LADO) -- as que voltam usam a faixa do outro lado
	local p = pos + lado
	local y = Util.chao(p.X, p.Z) + 1.6 + math.abs(math.sin(os.clock() * 7 + s)) * 0.25
	local alvo = f.ida and dir or -dir
	f.m:PivotTo(CFrame.lookAt(V3(p.X, y, p.Z), V3(p.X + alvo.X, y, p.Z + alvo.Z)))
end

task.spawn(function()
	local quintal = workspace:WaitForChild("Quintal", 30)
	if quintal then quintal:WaitForChild("LataInterior", 60) end
	task.wait(2)
	local Players = game:GetService("Players")
	while true do
		-- QG-015: so move o modelo (PivotTo + raycast do chao) se algum jogador estiver a menos de 380 studs
		local posJog = {}
		for _, pl in Players:GetPlayers() do
			local raiz = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
			if raiz then table.insert(posJog, raiz.Position) end
		end
		local function perto(p: Vector3): boolean
			for _, q in posJog do
				if (q - p).Magnitude < 380 then return true end
			end
			return false
		end
		for _, f in formigas do
			if f.pausa > 0 then
				f.pausa -= PASSO -- entrou no buraco / saiu do ninho: espera escondida
				if f.pausa <= 0 then
					f.s = f.ida and 0 or total
					for _, q in f.m:GetDescendants() do
						if q:IsA("BasePart") then q.Transparency = 0 end
					end
				end
			else
				f.s += (f.ida and VEL or -VEL) * PASSO
				if (f.ida and f.s >= total) or (not f.ida and f.s <= 0) then
					f.pausa = 3 + math.random() * 3
					for _, q in f.m:GetDescendants() do
						if q:IsA("BasePart") then q.Transparency = 1 end
					end
				elseif perto((naTrilha(f.s))) then
					poe(f, f.s)
				end
			end
		end
		task.wait(PASSO)
	end
end)
