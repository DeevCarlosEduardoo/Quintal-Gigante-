-- QG-010 noite perigosa: ao anoitecer escurece de verdade (luz, neblina, cor), olhos brilhantes na grama,
-- e a luz da fogueira/cantil do jogador vira refugio. Publica workspace:GetAttribute("Noite") 0..1
-- (Combat le para deixar as criaturas hostis mais agressivas/rapidas) e Player:GetAttribute("Refugio") 0..1.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(ReplicatedStorage.Shared.Systems.Util)

local V3, rgb = Vector3.new, Color3.fromRGB
local rng = Random.new(20261222)

-- ===== fator de noite pelo relogio =====
local function suave(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function fator(t: number): number
	if t >= 20 or t < 4.5 then
		return 1
	elseif t >= 17.5 then
		return suave((t - 17.5) / 2.5) -- anoitecer
	elseif t >= 4.5 and t < 6.5 then
		return 1 - suave((t - 4.5) / 2) -- amanhecer
	end
	return 0
end

-- ===== iluminacao =====
local base -- valores do dia (capturados depois que o mundo montou)
local function fotografa()
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	local rays = Lighting:FindFirstChildOfClass("SunRaysEffect")
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	base = {
		Brightness = Lighting.Brightness, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
		ColorShift_Top = Lighting.ColorShift_Top, Exposure = Lighting.ExposureCompensation, Diffuse = Lighting.EnvironmentDiffuseScale,
		atm = atm, atmDensity = atm and atm.Density or 0, atmColor = atm and atm.Color, atmDecay = atm and atm.Decay, atmHaze = atm and atm.Haze, atmGlare = atm and atm.Glare,
		cc = cc, ccBright = cc and cc.Brightness or 0, ccContrast = cc and cc.Contrast or 0, ccSat = cc and cc.Saturation or 0, ccTint = cc and cc.TintColor,
		rays = rays, raysInt = rays and rays.Intensity or 0,
		bloom = bloom, bloomInt = bloom and bloom.Intensity or 0,
	}
end

local function aplica(f: number)
	if not base then return end
	Lighting.Brightness = base.Brightness + (0.9 - base.Brightness) * f
	Lighting.Ambient = base.Ambient:Lerp(rgb(24, 30, 56), f)
	Lighting.OutdoorAmbient = base.OutdoorAmbient:Lerp(rgb(30, 40, 78), f)
	Lighting.ColorShift_Top = base.ColorShift_Top:Lerp(rgb(110, 130, 215), f)
	Lighting.ExposureCompensation = base.Exposure + (-0.45 - base.Exposure) * f
	Lighting.EnvironmentDiffuseScale = base.Diffuse + (0.15 - base.Diffuse) * f
	if base.atm then
		base.atm.Density = base.atmDensity + (0.52 - base.atmDensity) * f
		base.atm.Color = base.atmColor:Lerp(rgb(26, 36, 72), f)
		base.atm.Decay = base.atmDecay:Lerp(rgb(16, 22, 46), f)
		base.atm.Haze = base.atmHaze + (2.8 - base.atmHaze) * f
		base.atm.Glare = base.atmGlare * (1 - f)
	end
	if base.cc then
		base.cc.Brightness = base.ccBright + (-0.05 - base.ccBright) * f
		base.cc.Contrast = base.ccContrast + (0.16 - base.ccContrast) * f
		base.cc.Saturation = base.ccSat + (-0.3 - base.ccSat) * f
		base.cc.TintColor = base.ccTint:Lerp(rgb(170, 195, 255), f)
	end
	if base.rays then base.rays.Intensity = base.raysInt * (1 - f) end
	if base.bloom then base.bloom.Intensity = base.bloomInt + (0.2 * f) end
end

-- ===== olhos brilhantes na grama =====
local olhosPasta = Instance.new("Folder")
olhosPasta.Name = "OlhosNoite"
olhosPasta.Parent = workspace

local COR_OLHO = { rgb(255, 205, 60), rgb(255, 205, 60), rgb(255, 70, 50), rgb(120, 255, 120) }
local olhos = {}

local function sorteiaPonto(): Vector3
	-- anel em volta do spawn (grama alta) e arredores; longe do spawn seguro (r 48)
	local x, z, y = 0, 0, 0
	for _ = 1, 6 do
		local a = rng:NextNumber(0, math.pi * 2)
		local d = rng:NextNumber(60, 260)
		x, z = math.cos(a) * d, math.sin(a) * d * 1.3 + 40
		y = Util.chao(x, z)
		if y > -3 then break end -- evita rachadura/poca
	end
	return V3(x, y, z)
end

local function novoOlho()
	local m = Instance.new("Model")
	m.Name = "Olhos"
	local cor = COR_OLHO[rng:NextInteger(1, #COR_OLHO)]
	local e1 = Util.bola(m, V3(), 1.5, cor, Enum.Material.Neon, "OlhoE", false)
	local e2 = Util.bola(m, V3(), 1.5, cor, Enum.Material.Neon, "OlhoD", false)
	e1.Transparency, e2.Transparency = 1, 1
	e1.CastShadow, e2.CastShadow = false, false
	m.Parent = olhosPasta
	local o = { m = m, e1 = e1, e2 = e2, pos = V3(), alt = 0, visivel = false }
	return o
end

local function posiciona(o, pos: Vector3, olhaPara: Vector3?)
	o.pos = pos
	if not olhaPara then o.alt = rng:NextNumber(3, 10) end
	local c = CFrame.new(pos + V3(0, o.alt, 0))
	if olhaPara then
		local flat = V3(olhaPara.X, c.Y, olhaPara.Z)
		if (flat - c.Position).Magnitude > 1 then c = CFrame.lookAt(c.Position, flat) end
	end
	o.e1.CFrame = c * CFrame.new(-1.1, 0, 0)
	o.e2.CFrame = c * CFrame.new(1.1, 0, 0)
end

for _ = 1, 28 do -- QG-022: 40 -> 28 pares de olhos (24 partes a menos)
	local o = novoOlho()
	posiciona(o, sorteiaPonto(), nil)
	table.insert(olhos, o)
end

local function mostra(o, v: boolean)
	if o.visivel == v then return end
	o.visivel = v
	local t = v and 0 or 1
	o.e1.Transparency, o.e2.Transparency = t, t
end

-- ===== luz do jogador (refugio) =====
local function luzDoJogador(player: Player)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local fogueira = player:GetAttribute("Has_fogueira") and true or false
	local cantil = player:GetAttribute("Has_cantil_orvalho") and true or false
	-- QG-011: fogueira colocada na base (FogueiraBase, setado por Base.server) tambem e refugio total
	local baseFogo = player:GetAttribute("FogueiraBase") or 0
	player:SetAttribute("Refugio", math.max(fogueira and 1 or (cantil and 0.55 or 0), baseFogo))
	local luz = root:FindFirstChild("LuzRefugio") :: PointLight?
	if not (fogueira or cantil) then
		if luz then luz:Destroy() end
		return
	end
	if not luz then
		luz = Instance.new("PointLight")
		luz.Name = "LuzRefugio"
		luz.Shadows = false
		luz.Parent = root
	end
	luz.Color = fogueira and rgb(255, 150, 70) or rgb(130, 190, 255)
	luz.Range = fogueira and 34 or 20
end

local function vigiaJogador(player: Player)
	local function refaz() luzDoJogador(player) end
	player.CharacterAdded:Connect(function() task.wait(0.6) refaz() end)
	for _, a in { "Has_fogueira", "Has_cantil_orvalho", "FogueiraBase" } do
		player:GetAttributeChangedSignal(a):Connect(refaz)
	end
	if player.Character then refaz() end
end
Players.PlayerAdded:Connect(vigiaJogador)
for _, p in Players:GetPlayers() do task.spawn(vigiaJogador, p) end

-- ===== laco principal =====
task.spawn(function()
	local quintal = workspace:WaitForChild("Quintal", 30)
	if quintal then quintal:WaitForChild("LataInterior", 60) end
	task.wait(3)
	fotografa()
	for _, o in olhos do posiciona(o, sorteiaPonto(), nil) end -- agora o terreno existe
	local ultimoOlho = 0
	local ultimoFator = -1
	while true do
		local f = fator(Lighting.ClockTime)
		workspace:SetAttribute("Noite", f)
		if math.abs(f - ultimoFator) > 0.002 then
			ultimoFator = f
			aplica(f)
		end
		-- luz do refugio: pulsa de leve (chama) e some de dia
		for _, player in Players:GetPlayers() do
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local luz = root and root:FindFirstChild("LuzRefugio") :: PointLight?
			if luz then
				local ref = player:GetAttribute("Refugio") or 0
				luz.Enabled = f > 0.08
				luz.Brightness = (0.6 + 2.2 * f) * (ref >= 1 and 1 or 0.6) * (0.92 + 0.16 * math.sin(os.clock() * 7))
			end
		end
		-- olhos: so com noite fechada; somem quando alguem chega perto e reaparecem em outro canto
		if os.clock() - ultimoOlho > 1.5 then
			ultimoOlho = os.clock()
			for _, o in olhos do
				if f < 0.55 then
					mostra(o, false)
				else
					local perto, dPerto = nil, math.huge
					for _, pl in Players:GetPlayers() do
						local r = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
						if r then
							local d = (r.Position - o.pos).Magnitude
							if d < dPerto then perto, dPerto = r, d end
						end
					end
					if o.visivel and dPerto < 22 then
						mostra(o, false) -- foge para o escuro
						posiciona(o, sorteiaPonto(), nil)
					elseif not o.visivel and rng:NextNumber() < 0.5 and dPerto > 30 then
						mostra(o, true)
					elseif o.visivel and rng:NextNumber() < 0.12 then
						mostra(o, false) -- piscada longa
					end
					if o.visivel and perto and dPerto < 90 then
						posiciona(o, o.pos, perto.Position) -- encara o jogador
					end
				end
			end
		end
		task.wait(0.5)
	end
end)
