-- SaveService: save versionado v1 com migracao e fallback (Studio sem API).
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local SaveService = {}
SaveService.VERSION = 6 -- v6 (QG-018): cap4 = { marcos = { toca = true }, chefe = vezes derrotado, peca = true se pegou a Engrenagem Mestra, mergulho = segundos submerso } (mascara/traje persistem como Has_* em cap3.has)
-- v5 (QG-017): v5 (QG-017): cap3 = { has = { id = true }, marcos = { id = true }, chefe = vezes derrotado, xpPasso = maior passo de missao que ja pagou XP }
-- v3 (QG-012): discoveries = { k, estudados, cartas, ganhas, equipadas, prog, slotExtra }
-- v4 (QG-013): cap2 = { marcos = { id = true }, chefe = vezes derrotada, passo = passo da missao (>= 21),
--   diaria = { dia, itens = { { tipo, id, meta, p, ok } }, bonus }, morte = { x, y, z, itens = { item = n } } }
SaveService.cache = {} -- player -> tabela de save viva (Base.server escreve data.base nela)
local store = nil
pcall(function() store = DataStoreService:GetDataStore("QuintalGigante_Save_v1") end)

function SaveService.default()
	return { version = 1, level = 1, xp = 0, chapter = 1, quest = "cap1_01",
		inventory = {}, discoveries = {}, pets = {}, mounts = {}, cosmetics = {}, settings = {},
		base = { pecas = {}, prox = 1 }, -- v2 (QG-011): pecas = { id, t, x, y, z, r, c? }
		cap2 = { marcos = {}, chefe = 0 }, -- v4 (QG-013)
		cap3 = { has = {}, marcos = {}, chefe = 0, xpPasso = 0 }, -- v5 (QG-017)
		cap4 = { marcos = {}, chefe = 0, peca = false, mergulho = 0 } } -- v6 (QG-018)
end

function SaveService.migrate(data)
	if type(data) ~= "table" then return SaveService.default() end
	local out = SaveService.default()
	for k, v in pairs(data) do out[k] = v end
	if type(out.base) ~= "table" then out.base = { pecas = {}, prox = 1 } end -- migracao v1 -> v2
	if type(out.base.pecas) ~= "table" then out.base.pecas = {} end
	if type(out.discoveries) ~= "table" then out.discoveries = {} end -- migracao v2 -> v3 (campos criados por Descobertas.server)
	if type(out.cap2) ~= "table" then out.cap2 = { marcos = {}, chefe = 0 } end -- migracao v3 -> v4 (campos validados por Capitulo2.server)
	if type(out.cap3) ~= "table" then out.cap3 = { has = {}, marcos = {}, chefe = 0, xpPasso = 0 } end -- migracao v4 -> v5 (campos validados por Capitulo3.server)
	if type(out.cap4) ~= "table" then out.cap4 = { marcos = {}, chefe = 0, peca = false, mergulho = 0 } end -- migracao v5 -> v6 (campos validados por Capitulo4.server)
	out.version = SaveService.VERSION
	return out
end

function SaveService.load(player)
	local out
	if store and not RunService:IsStudio() then
		local ok, data = pcall(function() return store:GetAsync("player_" .. player.UserId) end)
		if ok and data then out = SaveService.migrate(data) end
	end
	out = out or SaveService.default()
	SaveService.cache[player] = out
	return out
end

-- QG-022: debounce por jogador. Varios modulos chamam save() em sequencia (e na saida): sem force, as chamadas
-- viram no maximo 1 UpdateAsync a cada INTERVALO s. force=true (saida/BindToClose) grava na hora.
-- Todos os modulos escrevem na mesma tabela viva (cache), entao gravar uma vez cobre todos.
local INTERVALO = 10
local estado = setmetatable({}, { __mode = "k" }) -- player -> { ultimo, sujo, agendado, data }

local function gravar(player, s)
	s.sujo = false
	s.ultimo = os.clock()
	local data = s.data
	local ok = pcall(function()
		store:UpdateAsync("player_" .. player.UserId, function(old)
			if old and (old.level or 1) > (data.level or 1) then return old end
			return data
		end)
	end)
	if not ok then s.sujo = true end
	return ok
end

function SaveService.save(player, data, force)
	if not store or RunService:IsStudio() then return false end
	if type(data) ~= "table" then return false end
	local s = estado[player]
	if not s then s = { ultimo = 0, sujo = false, agendado = false }; estado[player] = s end
	s.data = data
	s.sujo = true
	if force then return gravar(player, s) end
	if s.agendado then return true end
	s.agendado = true
	task.delay(math.max(0.5, s.ultimo + INTERVALO - os.clock()), function()
		s.agendado = false
		if s.sujo then
			if not gravar(player, s) and player.Parent then -- falhou: tenta de novo mais tarde, sem rajada
				SaveService.save(player, s.data)
			end
		end
	end)
	return true
end

return SaveService
