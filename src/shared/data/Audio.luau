-- QG-008: sons ambientes. Vazio = silencio (sem asset externo/Toolbox). Preencher com ids proprios.
-- QG-015: "eventos" = sons curtos de feedback tocados por TutorialCliente (id vazio = so o aviso visual).
return {
	ambiente = {
		VentoCapim = { id = "", volume = 0.35 }, -- vento no capim, loop
		Grilos = { id = "", volume = 0.25 }, -- grilos de fim de tarde, loop
		InsetosLonge = { id = "", volume = 0.15 }, -- zumbido distante, loop
	},
	eventos = {
		MissaoCumprida = { id = "", volume = 0.5 }, -- passo da missao concluido
		Fabricou = { id = "", volume = 0.45 }, -- item novo fabricado
		SubiuNivel = { id = "", volume = 0.5 },
		AlertaFome = { id = "", volume = 0.35 }, -- fome/sede baixas
		-- QG-017 (Cap3Cliente): usam sons embutidos do Roblox (rbxasset, sem Toolbox); troque por ids proprios depois
		EscudoPerfeito = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.8, pitch = 1.5 }, -- bloqueio perfeito
		EscudoBloqueio = { id = "rbxasset://sounds/snap.wav", volume = 0.6, pitch = 0.7 }, -- golpe segurado
		EscudoQuebrou = { id = "rbxasset://sounds/uuhhh.mp3", volume = 0.5, pitch = 1 },
		Flecha = { id = "rbxasset://sounds/snap.wav", volume = 0.45, pitch = 1.8 },
	},
}
