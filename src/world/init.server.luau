-- Quintal Gigante (QG-004). Roda no servidor, constroi o mundo sob Workspace.Quintal.
-- Iluminacao: fim de tarde quente, sombra longa, nevoa leve (escala gigante), raios de sol.
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Builder = require(script:WaitForChild("GramaAlta"))

local function efeito(classe: string): Instance
	local e = Lighting:FindFirstChildOfClass(classe)
	if not e then
		e = Instance.new(classe)
		e.Parent = Lighting
	end
	return e
end

Lighting.ClockTime = 16.3
Lighting.GeographicLatitude = 28
Lighting.Brightness = 2.6
Lighting.GlobalShadows = true
Lighting.Ambient = Color3.fromRGB(96, 86, 74)
Lighting.OutdoorAmbient = Color3.fromRGB(150, 136, 116)
Lighting.ColorShift_Top = Color3.fromRGB(255, 228, 184)
Lighting.ColorShift_Bottom = Color3.fromRGB(70, 60, 44)
Lighting.EnvironmentDiffuseScale = 0.5
Lighting.EnvironmentSpecularScale = 0.4
Lighting.ExposureCompensation = 0.1

local sky = efeito("Sky") :: Sky
sky.SunAngularSize = 16

-- QG-007: neblina mais densa e dourada = distancia "gigante" (biomas somem no ar quente ao longe)
local atm = efeito("Atmosphere") :: Atmosphere
-- QG-008: neblina azulada ao longe, sol quente de fim de tarde (contraste quente/frio)
atm.Density = 0.36
atm.Offset = 0.25
atm.Color = Color3.fromRGB(172, 194, 222)
atm.Decay = Color3.fromRGB(214, 160, 112)
atm.Glare = 0.6
atm.Haze = 2.0
Lighting.Ambient = Color3.fromRGB(78, 84, 100)
Lighting.ColorShift_Top = Color3.fromRGB(255, 214, 158)

local bloom = efeito("BloomEffect") :: BloomEffect
bloom.Intensity = 0.45
bloom.Size = 28
bloom.Threshold = 1.5

local rays = efeito("SunRaysEffect") :: SunRaysEffect
rays.Intensity = 0.14 -- QG-007: raios atravessando a copa do capim
rays.Spread = 0.7

local cc = efeito("ColorCorrectionEffect") :: ColorCorrectionEffect
cc.Brightness = 0.02
cc.Contrast = 0.08
cc.Saturation = 0.12
cc.TintColor = Color3.fromRGB(255, 247, 234)

Workspace.Gravity = 196.2
Builder.build(script)
