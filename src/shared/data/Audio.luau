-- QG-008: sons ambientes. Vazio = silencio (sem asset externo/Toolbox). Preencher com ids proprios.
-- QG-024: "eventos" = sons curtos de feedback, so assets embutidos do Roblox (rbxasset); mudam pelo pitch.
local PING, SNAP = "rbxasset://sounds/electronicpingshort.wav", "rbxasset://sounds/snap.wav"

local Audio = {
	ambiente = {
		VentoCapim = { id = "", volume = 0.35 }, -- vento no capim, loop
		Grilos = { id = "", volume = 0.25 }, -- grilos de fim de tarde, loop
		InsetosLonge = { id = "", volume = 0.15 }, -- zumbido distante, loop
	},
	eventos = {
		Coleta = { id = SNAP, volume = 0.55, pitch = 1.25 },
		MissaoCumprida = { id = PING, volume = 0.5, pitch = 1 }, -- passo da missao concluido
		Fabricou = { id = SNAP, volume = 0.6, pitch = 0.55 }, -- item novo fabricado
		SubiuNivel = { id = PING, volume = 0.7, pitch = 1.3 },
		AlertaFome = { id = PING, volume = 0.35, pitch = 0.6 }, -- fome/sede baixas
		Dano = { id = "rbxasset://sounds/action_jump_land.mp3", volume = 0.7, pitch = 0.75 },
		Parry = { id = PING, volume = 0.7, pitch = 2 },
		-- QG-017 (Cap3Cliente)
		EscudoPerfeito = { id = PING, volume = 0.8, pitch = 1.5 }, -- bloqueio perfeito
		EscudoBloqueio = { id = SNAP, volume = 0.6, pitch = 0.7 }, -- golpe segurado
		EscudoQuebrou = { id = SNAP, volume = 0.8, pitch = 0.4 },
		Flecha = { id = SNAP, volume = 0.45, pitch = 1.8 },
	},
}

-- toca um evento no cliente (parent = qualquer instancia local, ex.: a ScreenGui)
function Audio.tocar(nome: string, parent: Instance)
	local e = Audio.eventos[nome]
	if not e or e.id == "" then return end
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed = e.id, e.volume or 0.5, e.pitch or 1
	s.Parent = parent
	s:Play()
	task.delay(2, function() s:Destroy() end)
end

return Audio
