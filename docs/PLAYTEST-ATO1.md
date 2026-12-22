# PLAYTEST â€” Ato 1 (capitulos 1-4) Â· QG-019

Como jogar: abrir `logs\qg0xx-verify.rbxlx` no Studio (Play, ou Test com 2 jogadores para esquadrao). Abra o Output e anote qualquer linha `[Quintal] ... warn` (erro de sistema aparece ali: Combat IA, Mergulho, Capitulo2/3/4).
Missao no servidor tem **45 passos** (nao 46). O HUD mostra MISSAO n/45 (QG-020, le QuestTotal).
Como reportar: passo da missao (n), local/bioma, o que fez, o que esperava, o que viu, linha do Output.

## Teclas (conferir folha Y)
Y folha Â· B mochila Â· C craft Â· K construir (R gira, X cancela) Â· M caderno Â· T escanear Â· V assar / G cha / E calda (perto da fogueira) Â· H comer Â· J tarefas Â· P esquadrao Â· N flechas Â· F atacar Â· Q esquivar Â· E aparar/pegar/reviver Â· botao direito ou R escudo Â· 1/2 hotbar.
- [ ] A folha Y cabe na tela e mostra tudo, sem texto cortado. Sintoma: linha sumida/cortada.
- [ ] B abre so a mochila (nao a construcao). K abre so a construcao.
- [ ] Construindo com Escudo/Arco na mao: R so gira a peca; clique so coloca (nao atira, nao levanta escudo).
- [ ] **E**: perto de um pegavel, E pega. Em combate E apara. Sintoma: parry nao dispara com um prompt na tela (prompt "come" o E). Reportar onde.

## Cap. 1 â€” passos 1-20 (pedra, graveto, machado, lanca, armadura, formiga, lata, mesa, fogueira, chinelo)
- [ ] Dicas nos passos 1-8 (somem em 18 s); um unico "MISSAO COMPLETA +25 XP" a cada passo.
- [ ] Craft (C) mostra as 6 receitas basicas e custos verde/vermelho.
- [ ] Fome/sede: aviso em <=30; sede dura ~11 min.

## Cap. 2 â€” passos 21-25 (4 marcos + Telhadeira)
- [ ] Seta dourada leva marco a marco, depois ao ninho (varanda). E registra o marco (+6 Conhecimento).
- [ ] Telhadeira: telegrafo legivel (brilho + marca no chao), rabo solto (atordoada), recompensa 1x.
- [ ] Morrer: mochila no local, respawn na cama/tampinha, recuperar com E.

## Cap. 3 â€” passos 26-35 (martelo, Pedra Dura, arco, escudo, armadura, Espantalho, Lagartas, Louva)
- [ ] Seta aponta: passo 31 Espantalho, 32 Canteiro, 33 arena do Louva (corrigido no QG-019; antes ficava 1 passo atrasada).
- [ ] Arco: mouse1 atira, N fabrica 6 flechas. Escudo: bloqueio perfeito (anel dourado, 0.5 s).
- [ ] Espinheiros ferem sem Armadura de Quitina. Louva: fases 100/65/30, troca de casca, Foice do Louva (T4).
- [ ] Hotbar mostra Arco/Escudo/Foice (teclas 7/8/9 equipam) e Mascara/Traje (QG-021)?

## Cap. 4 â€” passos 36-45 (alga, mascara, mergulho, girino/barata, perola, traje, Toca, Rei Sapo, Engrenagem)
- [ ] Passo 35 manda ao Pantanal; do 36 em diante a seta aponta o material/bicho que falta, depois Toca e Arena.
- [ ] Barra de AR so aparece submerso; "POUCO AR" a 30%; sem ar = 6 dano/s. Mascara 35 s, Traje 55 s.
- [ ] Lodo toxico fere sem Armadura do Louva. Girino rouba ar. Barata-d'agua fica na superficie.
- [ ] Toca Submersa: Bau do Fundo 1x, bolhas enchem o ar, Engrenagem so apos o Rei Sapo.
- [ ] Rei Sapo: Linguada, Salto (errar expoe a barriga), Chuva de Bolhas, Coaxo; fraco a corte.
- [ ] Mochila (B) lista Pedra Dura, Perola, Alga, Flecha etc. e mostra a dica [K] (QG-021). Anotar texto cortado.

## Sistemas
- **Save (v2-v6)**: jogar ate o passo ~30, sair e entrar. Conferir: passo da missao, Has_* (arco, escudo, armaduras, mascara, traje), marcos, base, chefes ja derrotados, mochila de morte. QG-025: Inv_* e durabilidade tambem voltam iguais (so em servidor real; no Studio o save e desligado).
- [ ] Sem toast falso ("Missao cumprida", "Novo item") ao reentrar. Sem XP em dobro.
- [ ] Autosave 90 s da base. Saves antigos entram sem erro no Output (migracao).
- **Base**: K, fantasma verde/vermelho, cama respawn, bau, fogueira; raid a noite (>=0.6).
- **Esquadrao (2 clientes)**: P convida/aceita; cair, segurar E 3.5 s revive com 25%; ver se o caido realmente fica caido (se morrer normal = risco conhecido).
- **Criaturas**: corpos por especie, animacao a <130 studs, estrelas ao atordoar.
- **Desempenho**: ver FPS (F9 / MicroProfiler) no spawn, no capim, na arena do Louva, na poca com 14 girinos. Sintoma: FPS < 30, "stutter" ao chegar perto de bichos, replicacao alta (Network em F9).

## Riscos conhecidos
1. Parse/execucao nunca rodados (sem stylua/luau): qualquer erro de script aparece no Output ao iniciar.
2. `SetStateEnabled(Dead,false)` do caido nao verificado no Studio.
3. ~~Prompt E vs parry E~~ RESOLVIDO QG-021: CombatHud dispara Parry mesmo com `processed` (so ignora digitando); servidor so cobra estamina com criatura viva a <40 studs. Revalidar no Studio: pegar/reviver seguem funcionando.
4. ~~Hotbar/CraftHud desatualizados~~ RESOLVIDO QG-020/021: MISSAO n/45; Hotbar ganhou Arco(7)/Escudo(8)/Foice(9) e slot Mascara/Traje (so visual); teclas 1/2 intactas. Mochila (B) lista Pedra Dura, Caule, Carapaca, Lamina, Perola, Flecha, Carne + dica [K]. Nao validado no Studio.
5. ~~Rajada de UpdateAsync~~ MITIGADO QG-022: SaveService com debounce (1 por 10 s); saida/BindToClose gravam na hora. Revalidar sair/entrar em servidor real.
6. Circulos das pocas (Capitulo4.POCAS) copiados de world/Kit; se o mapa mudar, atualizar.
7. Sons de evento usam so assets embutidos (QG-024); sons ambientes seguem com id vazio = silencio.
8. ~~GetAsync falho sobrescreve o save~~ RESOLVIDO QG-025: 3 tentativas; se falhar, a sessao nao grava nada, o Output avisa e o jogador ve o alerta. Nao testado em servidor real.

## QG-025 conferir (inventario e reparo)
- [ ] Sair e entrar 2x seguidas com materiais, flechas e carne: quantidades iguais, sem toast de "Novo item"/"Missao cumprida".
- [ ] Bau: guardar material, sair, entrar: nao duplica (bau + mochila somam o mesmo total).
- [ ] Morrer, sair sem recuperar, entrar: mochila no chao com os itens, inventario zerado; recuperar 1x. Repetir com a Engrenagem Mestra na mochila: continua 1.
- [ ] Save antigo (v6) entra sem erro, com Has_* mantidos e inventario vazio (o antigo nunca foi gravado).
- [ ] Desgaste: usar machado/lanca/arco/escudo e apanhar de armadura. Aviso em 25% restante e em 0%; gasto = metade do efeito, nao some.
- [ ] Reparo: CRAFT (C) clicar no item feito (linha mostra % e custo); Caderno (M) botao Reparar. Sem material: nao gasta. Texto do custo nao corta na linha.
- [ ] Ritmo: durabilidade (ex.: machado 120, lanca 80, armadura de folha 60) sem ficar chata.

## QG-024 conferir (primeiros 10 minutos, fazer com save novo)
- [ ] Cada passo 1-20 mostra "Falta:" e onde ir; a seta/coluna leva ao item ou bicho certo (inclusive com o alvo atras da camera) e nao fica presa em no ja coletado.
- [ ] Passo 12 conclui em cima do chinelo; passos 15, 17 e 19 concluem ao entrar no bioma.
- [ ] Cartao de missao nao cobre o botao Construir em 1280x720; minimapa nao cobre Tarefas (J); marcador e trilhas do minimapa batem com o mundo.
- [ ] Sons: coleta, craft, missao, dano, parry, nivel (a cada 100 XP), fome/sede. Anotar som mudo (Output) ou irritante.
- [ ] Coletas seguidas: um toast so, somando. Beber com sede cheia: sem "+0". Cortar fibra sem machado: avisa.
- [ ] Fome/sede paradas nos 2 primeiros minutos; formiga operaria morde 10 (4 com armadura de folha).
- [ ] Sair no passo ~10 e voltar (servidor real): mesmo passo e XP, sem aviso de missao/item.

## QG-022 conferir
- [ ] Spawn: nos primeiros 5 min nenhum bicho ataca perto da tampinha (<100 studs); formiga vermelha so longe (~150,-120); operarias neutras.
- [ ] HUD 1920x1080 e 1280x720: Construir [K], Caderno [M], Esquadrao [P] sem sobrepor painel de tier, missao, hotbar, minimapa; Tarefas (J) abre no centro.
- [ ] FPS no spawn e a noite (28 pares de olhos); brilho dos recursos ainda visivel.

## QG-023 conferir (imersao visual)
- [ ] De perto (<20 studs) cada especie le-se sem o nome: joaninha, lagarta, sapo (olhos no topo), vespa (asas, ferrao), soldado (mandibulas), grilo (asa dobrada, cercos), tatuzinho, pulgao, girino, barata-d'agua. Comparar com os sprites aprovados e anotar diferencas.
- [ ] Sombra escura sob cada criatura: nao flutua em encosta nem parece placa.
- [ ] Props do mapa (world/) corrigidos no QG-023b: de perto conferir castelo de areia (torres em pe), balde e pazinha do Areal, regador da Horta (deitado), musgo do vaso gigante, limo do cano, manchas de umidade na parede, capacho da porta. Anotar qualquer placa/bloco restante (posicao + print).
- [ ] FPS com 10+ criaturas por perto e a noite; nevoa/particulas (polen ~-37%, brilho da rachadura ~-75%) sem queda abaixo de 30 FPS; poeira ainda visivel no spawn e a rachadura ainda brilha.

## QG-026 conferir (base, tirolesa, cozinha)
- [ ] Output ao iniciar sem erro de script; aparece "[Quintal] tirolesas prontas (QG-026)".
- [ ] K: 13 pecas na lista (rolar). Fantasma verde/vermelho com motivo claro; custo colorido.
- [ ] Parede, janela, porta e mureta encaixam na borda; porta abre/fecha (E), passa o personagem, fechada bloqueia.
- [ ] Rampa: subir andando do piso ao andar; R gira o lado. Andar/teto nao entram sobre a celula da rampa.
- [ ] Andar: so com parede embaixo ou vizinho apoiado; paredes, teto e cama no 2o piso (apontar para o piso de cima). Testar apontar de fora e de dentro.
- [ ] Demolir parede que sustenta andar: recusa. Demolir na ordem inversa devolve 70%.
- [ ] Base antiga (so fundacao/parede/teto) continua igual; sair e entrar restaura as pecas novas (servidor real).
- [ ] Marcador: casinha no minimapa e seta/distancia sob a bussola apontam certo girando a camera; muda ao trocar de cama; some ao demolir tudo.
- [ ] Tirolesa (mangueira e varal): placa visivel, E no topo, desce sem travar, solta no chao; morrer ou cair no meio solta o personagem; 2 jogadores ao mesmo tempo. Anotar tremor no movimento.
- [ ] Cozinha: U abre em qualquer lugar; Cozinhar so perto da fogueira (Z no prompt); gasta 1 vez; limite 10.
- [ ] Efeitos com contador na tela: fome/sede param, vida sobe, estamina volta mais rapido, mordida doi menos; novo prato substitui o anterior; morrer limpa.
