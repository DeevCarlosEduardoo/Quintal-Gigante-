-- QG-010 comer/beber: gota de orvalho em folha (sede), seiva comestivel (fome), manga da copa (fome forte).
-- Servidor valida tudo (distancia, estado cheio). Prompts claros: acao + objeto com o ganho.
local Util = require(script.Parent.Util)

local V3, rgb = Vector3.new, Color3.fromRGB
local Mat = Enum.Material

local Consumo = {}

local ORVALHO = 35 -- sede
local ORVALHO_CANTIL = 50 -- com Cantil de Orvalho
local SEIVA = 22 -- fome
local MANGA = 55

local function sobe(player: Player, attr: string, n: number): (number, number)
	local antes = player:GetAttribute(attr) or 100
	local depois = math.min(100, antes + n)
	player:SetAttribute(attr, depois)
	return depois, depois - antes
end

-- folha larga arqueada + gota de orvalho brilhando no meio
function Consumo.orvalho(pai: Instance, pos: Vector3)
	return Util.ponto({
		pai = pai,
		pos = pos,
		nome = "GotaOrvalho",
		acao = "Beber orvalho",
		objeto = string.format("Gota de orvalho (+%d sede)", ORVALHO),
		dist = 15,
		hold = 0.7,
		respawn = 70,
		altPrompt = 3,
		visual = function(model, p)
			local R = math.rad
			Util.parte(model, V3(8, 0.4, 5), CFrame.new(p + V3(0, 1.4, 0)) * CFrame.Angles(R(-8), R(30), R(10)), rgb(66, 150, 70), Mat.Grass, "FolhaOrvalho", { collide = false })
			Util.parte(model, V3(0.5, 0.5, 7), CFrame.new(p + V3(0, 1.7, 0)) * CFrame.Angles(R(-8), R(30), R(10)), rgb(40, 100, 44), Mat.Grass, "NervuraOrvalho", { collide = false })
			local gota = Util.bola(model, p + V3(0, 2.7, 0), 2.6, rgb(150, 215, 255), Mat.Glass, "Gota", false)
			gota.Transparency = 0.2
			gota.Reflectance = 0.35
			local luz = Instance.new("PointLight")
			luz.Color = rgb(150, 215, 255)
			luz.Range = 9
			luz.Brightness = 0.9
			luz.Shadows = false
			luz.Parent = gota
			Util.faisca(gota, rgb(190, 235, 255), 2.5, 0.8)
		end,
		usar = function(player)
			if (player:GetAttribute("Thirst") or 100) >= 98 then
				Util.avisar(player, "Sede cheia, guarde o orvalho", 0, 100, "")
				return false
			end
			local ganho = player:GetAttribute("Has_cantil_orvalho") and ORVALHO_CANTIL or ORVALHO
			local total, dado = sobe(player, "Thirst", ganho)
			Util.avisar(player, "Sede saciada", dado, total, "")
			return true
		end,
	})
end

-- gota de seiva ambar escorrendo de um caule: comestivel
function Consumo.seiva(pai: Instance, pos: Vector3)
	return Util.ponto({
		pai = pai,
		pos = pos,
		nome = "SeivaComestivel",
		acao = "Comer seiva",
		objeto = string.format("Seiva doce (+%d fome)", SEIVA),
		dist = 15,
		hold = 0.8,
		respawn = 80,
		altPrompt = 3,
		visual = function(model, p)
			Util.cilindro(model, p, p + V3(0, 5.4, 0), 1, rgb(104, 76, 44), Mat.Wood, "CauleSeiva", false)
			local gota = Util.bola(model, p + V3(0, 3.1, 0), 2.9, rgb(244, 178, 52), Mat.Glass, "SeivaGota", false)
			gota.Transparency = 0.1
			Util.bola(model, p + V3(0.6, 2.4, 0), 1.2, rgb(255, 210, 100), Mat.Glass, "SeivaPinga", false)
			local luz = Instance.new("PointLight")
			luz.Color = rgb(255, 190, 80)
			luz.Range = 8
			luz.Brightness = 0.8
			luz.Shadows = false
			luz.Parent = gota
			Util.faisca(gota, rgb(255, 220, 140), 2.5, 0.8)
		end,
		usar = function(player)
			if (player:GetAttribute("Hunger") or 100) >= 98 then
				Util.avisar(player, "Barriga cheia, guarde a seiva", 0, 100, "")
				return false
			end
			local total, dado = sobe(player, "Hunger", SEIVA)
			Util.avisar(player, "Fome aliviada", dado, total, "")
			return true
		end,
	})
end

-- manga madura gigante (copa da mangueira): mata a fome e cura
function Consumo.manga(pai: Instance, pos: Vector3)
	return Util.ponto({
		pai = pai,
		pos = pos,
		nome = "MangaMadura",
		acao = "Comer manga",
		objeto = string.format("Manga madura (+%d fome, +vida)", MANGA),
		dist = 16,
		hold = 1.2,
		respawn = 240,
		altPrompt = 4,
		visual = function(model, p)
			local m = Util.bola(model, p + V3(0, 4, 0), 7, rgb(246, 168, 56), Mat.SmoothPlastic, "Manga", false)
			Util.bola(model, p + V3(2, 4.8, 0), 4.5, rgb(230, 80, 60), Mat.SmoothPlastic, "MangaRubor", false)
			Util.cilindro(model, p + V3(0, 7.2, 0), p + V3(0, 9, 0), 0.6, rgb(80, 120, 50), Mat.Wood, "CaboManga", false)
			Util.faisca(m, rgb(255, 230, 160), 3, 1)
		end,
		usar = function(player)
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local fome = player:GetAttribute("Hunger") or 100
			if fome >= 98 and (not hum or hum.Health >= hum.MaxHealth - 1) then
				Util.avisar(player, "Barriga cheia, volte depois", 0, 100, "")
				return false
			end
			local total, dado = sobe(player, "Hunger", MANGA)
			if hum then hum.Health = math.min(hum.MaxHealth, hum.Health + 25) end
			Util.avisar(player, "Manga: fome e vida", dado, total, "")
			return true
		end,
	})
end

return Consumo
