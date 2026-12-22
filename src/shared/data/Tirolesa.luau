-- QG-026: tirolesas em pontos fixos. Saida = topo alto publicado por Verticalidade.server (atributo da pasta);
-- chegada = chao perto da tampinha. BaseRegras mantem a chegada livre de construcao.
local Tirolesa = {}

Tirolesa.VELOCIDADE = 62 -- studs/s
Tirolesa.ALTURA_CABO = 9 -- poste acima do piso
Tirolesa.PENDURA = 4 -- distancia do cabo ate o HumanoidRootPart
Tirolesa.RAIO_LIVRE = 14

Tirolesa.linhas = {
	{ id = "copa", nome = "Tirolesa da Mangueira", topo = "TopoCopa", chegada = { x = -48, z = 52 }, cor = Color3.fromRGB(255, 196, 50) },
	{ id = "varal", nome = "Tirolesa do Varal", topo = "TopoVaral", chegada = { x = 28, z = -46 }, cor = Color3.fromRGB(70, 190, 255) },
}

return Tirolesa
