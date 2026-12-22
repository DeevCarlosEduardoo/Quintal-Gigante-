-- QG-015 onboarding e feedback (PC): dicas curtas dos primeiros minutos, aviso de item novo / nivel / fome e sede
-- baixas, som de dano, folha de teclas (Y). QG-024: missao cumprida e avisada so pelo CombatHud. Nao envia nada.
-- Fica em shared/systems e Tutorial.server copia para o PlayerGui. Nada salvo: dicas valem so ate o passo 8.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local Audio = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Data"):WaitForChild("Audio"))

local rgb = Color3.fromRGB
local TEXTO, DOURADO, VERDE, VERMELHO = rgb(245, 238, 210), rgb(255, 214, 120), rgb(124, 255, 154), rgb(255, 122, 122)

if player:WaitForChild("PlayerGui"):FindFirstChild("TutorialHud") then return end
local gui = Instance.new("ScreenGui")
gui.Name = "TutorialHud"
gui.ResetOnSpawn = false
gui.DisplayOrder = 24
gui.Parent = player.PlayerGui

local function caixa(tam: UDim2, pos: UDim2, ancora: Vector2, tamTexto: number): TextLabel
	local l = Instance.new("TextLabel")
	l.AnchorPoint, l.Size, l.Position = ancora, tam, pos
	l.BackgroundColor3 = rgb(16, 24, 30)
	l.BackgroundTransparency = 0.15
	l.TextColor3 = TEXTO
	l.Font = Enum.Font.GothamBold
	l.TextSize = tamTexto
	l.TextWrapped = true
	l.Visible = false
	l.Parent = gui
	local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 10) c.Parent = l
	return l
end

local function som(nome: string)
	Audio.tocar(nome, gui)
end

-- ===== aviso curto (centro, abaixo do topo) =====
local aviso = caixa(UDim2.fromOffset(520, 38), UDim2.new(0.5, 0, 0, 198), Vector2.new(0.5, 0), 16)
local avisoId = 0
local function avisa(texto: string, cor: Color3?, dur: number?)
	avisoId += 1
	local meu = avisoId
	aviso.Text, aviso.TextColor3, aviso.Visible = texto, cor or TEXTO, true
	task.delay(dur or 3, function() if avisoId == meu then aviso.Visible = false end end)
end

-- ===== dica de onboarding (fixa ate cumprir o passo) =====
local dica = caixa(UDim2.fromOffset(560, 64), UDim2.new(0.5, 0, 1, -120), Vector2.new(0.5, 1), 15)
local DICAS = {
	[1] = "WASD move, ESPACO pula. Siga a seta dourada ate a Pedrinha e segure E.\nO cartao de MISSAO mostra o que falta e onde ir.",
	[2] = "Gravetos tambem estao no chao perto da tampinha. Segure E perto deles.\nB abre a Mochila e mostra o que voce juntou.",
	[3] = "Aperte C para abrir o CRAFT e fabricar. Custos aparecem em verde (tem) ou vermelho (falta).",
	[4] = "Com o machado na mao, aproxime-se da grama alta e aperte E para cortar.\nLembre: F ataca, Q esquiva, E apara um golpe.",
	[5] = "Abra o CRAFT (C) de novo: a Lanca de Fibra e sua primeira arma.\nSua vida, fome e sede ficam no HUD; coma e beba antes de zerar.",
	[6] = "Cortar folhas e grama rende Fibra e Folha. Fome baixa? Procure Seiva; sede? Procure Orvalho.",
	[7] = "A Armadura de Folha reduz o dano das mordidas. Equipe depois de fabricar.",
	[8] = "Formigas mordem depois de um brilho: esquive (Q) ou apare (E) na hora certa. Ataque com F.\nPressione Y a qualquer hora para ver todas as teclas.",
}
local dicaStep = 0
local function atualizaDica()
	local step = player:GetAttribute("QuestStep") or 1
	local txt = DICAS[step]
	if txt then
		dicaStep = step
		dica.Text, dica.Visible = txt, true
		-- QG-024: some sozinha; o cartao de missao continua dizendo o que fazer
		task.delay(18, function() if dicaStep == step then dica.Visible = false end end)
	else
		dicaStep = 0
		dica.Visible = false
	end
end

-- ===== folha de teclas (Y) =====
local folha = caixa(UDim2.fromOffset(440, 424), UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5), 15)
folha.BackgroundTransparency = 0.05
folha.TextXAlignment = Enum.TextXAlignment.Left
folha.TextYAlignment = Enum.TextYAlignment.Top
local pad = Instance.new("UIPadding")
pad.PaddingLeft, pad.PaddingTop = UDim.new(0, 16), UDim.new(0, 12)
pad.Parent = folha
folha.Text = "TECLAS  (Y fecha)\n\nWASD / ESPACO  mover / pular\nE  pegar, usar, apara (combate)\nF  atacar     Q  esquivar\nC  craft      B  mochila\n1 / 2  equipar ferramenta da hotbar (as demais na mochila do Roblox)\nK  construir  (R gira, X cancela)\nM  caderno de campo   T  escanear\nPerto da fogueira: E calda, G cha, V assar carne\nH  comer carne assada   U  cozinha (pratos e bebidas)\nTirolesa: E no topo da mangueira ou do varal\nJ  tarefas do dia   Y  esta folha\nNa agua: a barra azul e o ar. Suba para respirar\nP  esquadrao (ate 4 amigos)\nN  fabricar flechas   Mouse1  atirar (arco na mao)\nBotao direito ou R  escudo (bloqueio perfeito: 0.5 s apos levantar)\nSegure E em um amigo caido para reviver"

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.Y then folha.Visible = not folha.Visible end
end)

-- ===== eventos de feedback =====
local avisoSede, avisoFome = false, false
local inicio = os.clock()
local prontoEm = nil
-- QG-019: ignora a carga do save (Has_/QuestStep restaurados chegam depois de Cap2/3/4Pronto, as vezes >6 s)
local function emCarga(): boolean
	local agora = os.clock()
	if player:GetAttribute("Cap2Pronto") and player:GetAttribute("Cap3Pronto") and player:GetAttribute("Cap4Pronto") then
		prontoEm = prontoEm or agora
		return agora - prontoEm < 3 or agora - inicio < 6
	end
	return agora - inicio < 30
end
task.spawn(function()
	ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Feedback").OnClientEvent:Connect(function(tipo, n)
		if tipo ~= "nivel" then return end
		avisa("Subiu para o nivel " .. n .. "!", DOURADO, 3)
		som("SubiuNivel")
	end)
end)
-- som de dano: qualquer queda de vida (mordida, chefe, espinho, sede, falta de ar)
local function ligaDano(char: Model)
	local hum = char:WaitForChild("Humanoid", 10) :: Humanoid?
	if not hum then return end
	local vida = hum.Health
	hum.HealthChanged:Connect(function(v)
		if v < vida - 0.5 then som("Dano") end
		vida = v
	end)
end
player.CharacterAdded:Connect(ligaDano)
if player.Character then task.spawn(ligaDano, player.Character) end

-- QG-025: save nao carregou (o servidor nao grava nada nesta sessao)
local function avisaSave()
	if player:GetAttribute("SaveFalhou") then
		avisa("Nao consegui carregar seu progresso. Ele esta guardado, mas nada desta sessao sera salvo. Saia e entre de novo.", VERMELHO, 15)
	end
end
task.defer(avisaSave)

player.AttributeChanged:Connect(function(nome)
	if nome == "SaveFalhou" then avisaSave() return end
	local carregando = emCarga()
	if nome == "QuestStep" then
		atualizaDica()
	elseif carregando then
		return
	elseif string.sub(nome, 1, 4) == "Has_" and player:GetAttribute(nome) then
		avisa("Novo item: " .. string.sub(nome, 5):gsub("_", " "), DOURADO, 2.5)
		som("Fabricou")
	elseif nome == "Thirst" then
		local t = player:GetAttribute("Thirst") or 100
		if t <= 30 and not avisoSede then
			avisoSede = true
			avisa("Voce esta com sede! Procure Orvalho (gotinhas) ou use o cantil.", VERMELHO, 4)
			som("AlertaFome")
		elseif t > 45 then avisoSede = false end
	elseif nome == "Hunger" then
		local h = player:GetAttribute("Hunger") or 100
		if h <= 30 and not avisoFome then
			avisoFome = true
			avisa("Fome! Colete Seiva ou cace e asse carne (V na fogueira, H para comer).", VERMELHO, 4)
			som("AlertaFome")
		elseif h > 45 then avisoFome = false end
	end
end)

task.defer(atualizaDica)
