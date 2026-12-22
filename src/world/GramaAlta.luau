-- Construtor do quintal (QG-004). Sem assets externos. Ordem importa: terreno primeiro
-- (os demais usam raycast no Terrain para assentar no relevo).
local Kit = require(script.Parent:WaitForChild("Kit"))
local Terreno = require(script.Parent:WaitForChild("Terreno"))
local Casa = require(script.Parent:WaitForChild("Casa"))
local Marcos = require(script.Parent:WaitForChild("Marcos"))
local Plantas = require(script.Parent:WaitForChild("Plantas"))
local Detalhes = require(script.Parent:WaitForChild("Detalhes"))
local Biomas = require(script.Parent:WaitForChild("Biomas"))
local Imersao = require(script.Parent:WaitForChild("Imersao"))

local M = {}

function M.build(root: Instance)
	local t0 = os.clock()
	Terreno.build()
	Kit.categoria("casa")
	Casa.build(root, Plantas)
	Marcos.build(root)
	Detalhes.build(root)
	Plantas.build(root)
	Biomas.build(root)
	Imersao.build(root)
	local partes = {}
	for nome, n in Kit.porCategoria do
		table.insert(partes, nome .. "=" .. n)
	end
	table.sort(partes)
	print(string.format("[Quintal] %d partes (%s) em %.2fs", Kit.total, table.concat(partes, " "), os.clock() - t0))
end

return M
