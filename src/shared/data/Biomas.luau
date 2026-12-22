-- Contrato de biomas (QG-007): fonte unica de layout para mundo, HUD (banner/minimapa/beacon),
-- recursos, criaturas e missoes. Quintal ~2x a area do QG-006: x em -650..650, z em -228
-- (varanda) .. 720 (fundo sul). Casa/varanda ao norte (-Z). Spawn (tampinha) em (0,0).
-- Biomas externos afastados do centro; entre eles, floresta de capim cortada por trilhas de terra.
local V2 = Vector2.new

local Biomas = {
	LIMITE_X = 650, -- QG-006: 446
	LIMITE_Z_SUL = 720, -- QG-006: 460
	LIMITE_Z_NORTE = -228,
	lista = {
		{ id = "GramaAlta", nome = "Grama Alta", sub = "Formigas operarias e joaninhas", x = 0, z = 0, r = 200, cor = Color3.fromRGB(90, 170, 60) },
		{ id = "Varanda", nome = "Varanda da Dona Cida", sub = "Territorio da lagartixa", x = 0, z = -230, r = 110, cor = Color3.fromRGB(210, 120, 80) },
		{ id = "Horta", nome = "Horta Florida", sub = "Lagartas e o louva-a-deus", x = -380, z = -150, r = 135, cor = Color3.fromRGB(235, 130, 180) },
		{ id = "Pantanal", nome = "Pantanal da Poca", sub = "Sapo cururu e baratas-d'agua", x = -470, z = 165, r = 140, cor = Color3.fromRGB(70, 160, 190) },
		{ id = "Raiz", nome = "Raiz da Mangueira", sub = "Sombra fresca e segredos", x = -430, z = 520, r = 135, cor = Color3.fromRGB(60, 120, 55) },
		{ id = "Areal", nome = "Areal do Parque", sub = "Formigas soldado. Cuidado.", x = 500, z = 60, r = 140, cor = Color3.fromRGB(235, 205, 130) },
		{ id = "Churrasqueira", nome = "Brasa da Churrasqueira", sub = "Vespas e calor de brasa", x = 450, z = 540, r = 135, cor = Color3.fromRGB(230, 90, 50) },
		{ id = "Calcada", nome = "Calcada Quente", sub = "Vidro, metal e sol forte", x = 40, z = 610, r = 125, cor = Color3.fromRGB(180, 180, 185) },
	},
	-- marcos domesticos gigantes (x, z, tamanho no minimapa em studs, cor). Mundo e minimapa leem daqui.
	marcos = {
		SPAWN = { x = 0, z = 0 },
		CHINELO = { x = 0, z = -120, nome = "Chinelo", tam = 70, cor = Color3.fromRGB(230, 90, 60) },
		LATA = { x = 95, z = 40, nome = "Lata", tam = 44, cor = Color3.fromRGB(210, 60, 55) },
		ARVORE = { x = -435, z = 530, nome = "Mangueira", tam = 90, cor = Color3.fromRGB(96, 72, 52) },
		VASO = { x = 260, z = 215, nome = "Vaso", tam = 80, cor = Color3.fromRGB(176, 92, 58) },
		BALDE = { x = 515, z = 0, nome = "Balde", tam = 40, cor = Color3.fromRGB(230, 80, 70) },
		GRELHA = { x = 526, z = 586, nome = "Churrasqueira", tam = 110, cor = Color3.fromRGB(168, 82, 60) },
	},
	-- mangueira de jardim: sai da torneira da varanda e serpenteia ate a poca (explica a agua)
	mangueiraJardim = {
		V2(-570, -262), V2(-578, -215), V2(-575, -160), V2(-596, -90), V2(-560, -20),
		V2(-585, 40), V2(-555, 80), V2(-520, 96),
	},
	-- trilhas de terra batida (polilinhas XZ): ligam o spawn a cada bioma e os biomas entre si
	caminhos = {
		{ V2(-30, -20), V2(-110, -60), V2(-190, -95), V2(-270, -125), V2(-330, -140) }, -- spawn -> Horta
		{ V2(-330, -140), V2(-285, -160), V2(-258, -180) }, -- Horta -> rampa da varanda
		{ V2(-30, 26), V2(-120, 60), V2(-210, 90), V2(-300, 120), V2(-370, 150) }, -- spawn -> Pantanal
		{ V2(-330, -140), V2(-360, 0), V2(-370, 150) }, -- Horta <-> Pantanal
		{ V2(-370, 150), V2(-355, 260), V2(-385, 360), V2(-398, 430) }, -- Pantanal -> Raiz
		{ V2(42, -12), V2(130, -22), V2(220, 0), V2(320, 40), V2(420, 70) }, -- spawn -> Areal
		{ V2(28, 40), V2(90, 130), V2(160, 230), V2(240, 330), V2(320, 420), V2(390, 480) }, -- spawn -> Churrasqueira
		{ V2(-8, 46), V2(-20, 140), V2(-5, 240), V2(15, 340), V2(20, 420), V2(25, 470) }, -- spawn -> Calcada (meio-fio em z~498)
		{ V2(420, 70), V2(405, 200), V2(392, 330), V2(390, 480) }, -- Areal <-> Churrasqueira
		{ V2(25, 470), V2(150, 474), V2(270, 478), V2(390, 480) }, -- Calcada <-> Churrasqueira (ao norte do meio-fio)
	},
}

Biomas.porId = {}
for _, b in Biomas.lista do
	Biomas.porId[b.id] = b
end

-- bioma do ponto (x,z) por distancia normalizada (d/r); nil fora de todos (campo aberto)
function Biomas.em(x: number, z: number)
	local best, bestN = nil, 1
	for _, b in Biomas.lista do
		local n = math.sqrt((x - b.x) ^ 2 + (z - b.z) ^ 2) / b.r
		if n < bestN then
			best, bestN = b, n
		end
	end
	return best
end

return Biomas
