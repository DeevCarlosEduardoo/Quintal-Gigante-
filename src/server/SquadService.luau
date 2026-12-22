-- QG-014 estado do esquadrao (ate 4 jogadores). Modulo puro do servidor: Esquadrao.server cuida de convites,
-- remotes e "caido"; Capitulo2.server le daqui para dividir credito (marcos, diarias, mini-boss).
-- Nada e salvo: esquadrao vale so enquanto os jogadores estao no servidor.
local Players = game:GetService("Players")

local S = {}
S.MAX = 4
S.CONVITE_VALE = 30 -- s

local deDe: { [Player]: { Player } } = {} -- jogador -> lista viva do esquadrao (mesma tabela para todos)
local convites: { [Player]: { de: Player, ate: number } } = {} -- convidado -> convite pendente
local ouvintes: { (Player) -> () } = {}

function S.aoMudar(fn: (Player) -> ())
	table.insert(ouvintes, fn)
end

local function avisa(p: Player)
	for _, fn in ouvintes do task.spawn(fn, p) end
end

-- copia da lista (inclui o proprio jogador); so um {p} se estiver sozinho
function S.membros(p: Player): { Player }
	local l = deDe[p]
	if not l then return { p } end
	return table.clone(l)
end

function S.tamanho(p: Player): number
	local l = deDe[p]
	return l and #l or 1
end

function S.mesmo(a: Player, b: Player): boolean
	return a == b or (deDe[a] ~= nil and deDe[a] == deDe[b])
end

function S.lider(p: Player): Player?
	local l = deDe[p]
	return l and l[1] or nil
end

function S.convidar(de: Player, para: Player): (boolean, string)
	if de == para or para.Parent ~= Players or de.Parent ~= Players then return false, "Jogador invalido." end
	if deDe[para] then return false, para.DisplayName .. " ja esta em um esquadrao." end
	if S.tamanho(de) >= S.MAX then return false, "Esquadrao cheio (maximo " .. S.MAX .. ")." end
	if deDe[de] and deDe[de][1] ~= de then return false, "So o lider convida." end
	local c = convites[para]
	if c and c.ate > os.clock() and c.de == de then return false, "Convite ja enviado." end
	convites[para] = { de = de, ate = os.clock() + S.CONVITE_VALE }
	return true, "Convite enviado para " .. para.DisplayName .. "."
end

function S.conviteDe(para: Player): Player?
	local c = convites[para]
	if c and c.ate > os.clock() and c.de.Parent == Players then return c.de end
	convites[para] = nil
	return nil
end

function S.aceitar(para: Player): (boolean, string)
	local de = S.conviteDe(para)
	convites[para] = nil
	if not de then return false, "Convite expirado." end
	if deDe[para] then return false, "Voce ja esta em um esquadrao." end
	if S.tamanho(de) >= S.MAX then return false, "Esquadrao cheio." end
	local l = deDe[de]
	if not l then
		l = { de }
		deDe[de] = l
	end
	table.insert(l, para)
	deDe[para] = l
	for _, m in l do avisa(m) end
	return true, "Voce entrou no esquadrao de " .. de.DisplayName .. "."
end

function S.recusar(para: Player)
	convites[para] = nil
end

-- sai (ou e removido). Esquadrao de 1 se desfaz. Lider sai -> o proximo vira lider.
function S.sair(p: Player)
	convites[p] = nil
	for alvo, c in convites do
		if c.de == p then convites[alvo] = nil end
	end
	local l = deDe[p]
	if not l then return end
	local i = table.find(l, p)
	if i then table.remove(l, i) end
	deDe[p] = nil
	if #l <= 1 then
		for _, m in l do deDe[m] = nil end
	end
	avisa(p)
	for _, m in l do avisa(m) end
end

Players.PlayerRemoving:Connect(S.sair)

return S
