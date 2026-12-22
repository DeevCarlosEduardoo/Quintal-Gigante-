# 🐜 Quintal Gigante

### Sobrevivência co-op no Roblox — você encolheu num quintal brasileiro

Grama vira floresta. Chinelo vira montanha. Lata de guaraná vira fortaleza.
E à noite, os insetos vêm caçar você e seus amigos.

![Status](https://img.shields.io/badge/status-funda%C3%A7%C3%A3o%20em%20playtest-22c55e)
![GDD](https://img.shields.io/badge/GDD-v3.1-00e065)
![Jogo](https://img.shields.io/badge/jogo-v0.1.0%20em%20constru%C3%A7%C3%A3o-ffd34d)
![Plataforma](https://img.shields.io/badge/Roblox-mobile%20primeiro-5ec8ff)

> **Repositório privado de trabalho.** Nada aqui está publicado no Roblox.
> Quem publica é o Carlos, quando aprovar.

---

## 📍 Onde estamos agora (resumo de 10 segundos)

| Pergunta | Resposta |
|---|---|
| O que já existe? | GDD v3.3, fundação, quintal QG-004, 8 biomas com banner/minimapa, coleta/craft/mochila, missões-tutorial, formigas com combate por equipamento, abertura/progressão mapa ampliado no QG-006 e quintal inteiro no QG-007 (~2x a área do QG-006, minimapa no topo direito, pedra/graveto garantidos no spawn, seta de missão) |
| O que não existe ainda? | Campanha jogável, multiplayer/base completos e publicação — nada publicado no Roblox |
| Por quê? | Começou do zero em 21/12/2026: Antigravity sem cota (reset em ~142h), Claude no visual e Sephirot na programação; mapa plano do QG-003 foi reprovado pelo Carlos e refeito com Opus no QG-004 |
| Qual é a próxima coisa? | **Playtest do Carlos** — Ato 1 (cap. 1–4, 45 passos) completo em código e auditoria fechada: QG-019 (build 660.024 bytes, commit `dfead3c`), QG-020 parcial HUD «missão n/45» (660.221 bytes, `3c81c49`) e QG-021 integrado 22/12 00h04 (hotbar arco/escudo/foice/máscara, mochila com itens novos + dica K, parry E vs prompt; build `logs\qg021-verify.rbxlx` 662.454 bytes, commit `0673eaf`). Studio aberto no PC desde 21h39 com build antigo: fechar e abrir `logs\qg022-verify.rbxlx` (checklist `docs\PLAYTEST-ATO1.md`). QG-025 integrado 22/12 07h36 (694.416 bytes, `0cb836f`): inventário persiste no save v7, carga falhada não sobrescreve save bom, desgaste e reparo simples; QG-026 integrado 22/12 08h14 (727.797 bytes, `3985533`): base com 6 peças novas e 2º andar, marcador de base, tirolesa fixa e cozinha com efeitos. Playtest do Carlos 08h02: um pouco melhor, mas mapa deixa muito a desejar, sprites dos itens fracas, som horrível metálico e animais a ~20 fps; **cadeia QG-027 a QG-030 PAUSADA** — próximo passo é passada de qualidade focada numa coisa de cada vez, com playtest dele entre passadas; nada publicado |
| E se um executor acabar os tokens? | Antigravity fora → Claude vai pro visual e o Sephirot programa; Claude fora → Sephirot programa. O projeto não para |

**Pasta no PC:** `E:\Jogos\Quintal Gigante V1` · **Repositório:** https://github.com/DeevCarlosEduardoo/Quintal-Gigante-

---

## 📊 Progresso

**Projeto total até o lançamento do Ato 1: 19%**

```
Planejamento e GDD        ████████████████████ 100%
Fundação (Git/Rojo/base)  ██████████████████░░  90%
Diversão em 10 minutos    ░░░░░░░░░░░░░░░░░░░░   0%
Multiplayer, base e save  ░░░░░░░░░░░░░░░░░░░░   0%
Campanha Ato 1 (cap. 1–4) ░░░░░░░░░░░░░░░░░░░░   0%
Retenção e updates        ░░░░░░░░░░░░░░░░░░░░   0%
Monetização               ░░░░░░░░░░░░░░░░░░░░   0%
Polish, beta e lançamento ░░░░░░░░░░░░░░░░░░░░   0%
```

> Leitura honesta: QG-007 (21/12, Opus iniciou e Sonnet médio concluiu às
> 14:59, por decisão do Carlos) levou o quintal a ~2x a área do QG-006
> (X −650..650, Z −228..720), colou o minimapa no topo direito (168px),
> garantiu 6 pedras + 6 gravetos em volta da tampinha com brilho e prompt
> maior, pôs capim-floresta denso e seta/coluna de luz da missão. Build Rojo
> OK verificado pelo diretor: 156.615 bytes, commit `3c3951d` no PC. Risco:
> FPS mobile não medido e criaturas fora do anel de formigas não
> reconferidas no mapa novo. Aguarda playtest do Carlos.

---

## 🎮 O jogo em uma página

- **Coração: a campanha.** 3 atos, 12 capítulos desenhados; lançamento com o Ato 1.
  Cada capítulo tem missões, área nova, criaturas, ferramenta de travessia,
  toca/masmorra, boss e gancho de história no fim.
- **Descoberta e craft são o motor.** Estudar recurso novo na Mesa de Campo
  libera receita; Caderno de Descobertas, cartas de criatura e adaptações
  fazem o jogador querer o próximo degrau.
- **Multiplayer co-op:** servidor de 16, esquadrão de 4, base compartilhada,
  reviver amigo, raid de formigas. Sem PvP no mapa da campanha.
- **Caronas do Quintal (montarias):** ovo em missão, Ninho Incubador, sela
  craftada; papéis de carregadora, tanque, nadadora, curandeira.
- **Mascotes domáveis:** comida favorita, isca, ração, coleira, ninho e
  brinquedo — craftável ou comprável com moeda do jogo. Vínculo diário e coleção.
- **Modos extras:** Arena do Chinelo 4x4, Corrida de Caronas e Batalha de
  Mascotes por turnos — todos com força normalizada, sem pay-to-win.
- **HUD bonito** com identidade própria, mobile primeiro.
- **Monetização justa:** cosmético e conveniência. Nunca a melhor arma.

Inspiração de gênero: Grounded/Grounded 2, Islands, Piggy/DOORS.
Nome, história, personagens, mapa, itens e arte são **100% próprios**.

### Chance estimada de atrair público

| Cenário | Estimativa |
|---|---|
| Atrair público inicial (Ato 1 polido + divulgação nos canais) | **55–65%** |
| Virar jogo sustentável (centenas a poucos milhares simultâneos) | **20–30%** |
| Viral grande (10 mil+ simultâneos) | **5–10%** |
| Lançar cru ou sem divulgação | **abaixo de 30%** |

Estimativa a partir de jogos do segmento. Não é promessa.

---

## 👥 Quem faz o quê

| Quem | Papel | Melhor em |
|---|---|---|
| **Sephirot** | Coordenador | Visão do todo, tarefas, contratos, revisão, relatórios |
| **Claude Code** | Sistemas | Save, combate, crafting, economia, anti-exploit, testes |
| **Antigravity** | Mundo/visual/UI | Mapa, insetos, HUD, animação, thumbnail |
| **Carlos** | Dono/playtester | Aprova cada fase, testa, publica, define preço |

Regras anti-atropelo: branch separada por executor, pasta com dono,
contratos travados, tarefa pequena com ID e critério de aceite,
revisão cruzada e gate de diversão do Carlos em cada fase.

---

## 🗂️ Arquivos deste pacote

| Arquivo | O que é |
|---|---|
| `GDD-Quintal-Gigante.md` | O design completo do jogo (v3.1) |
| `PLANO-E-COORDENACAO.md` | Fases, papéis, regras e contingência de tokens |
| `PROMPT-CLAUDE.md` | Prompt pronto para colar no Claude Code |
| `PROMPT-ANTIGRAVITY.md` | Prompt pronto para colar no Antigravity |
| `painel-quintal-gigante.html` | Painel visual com progresso, tarefas e prompts |
| `README.md` | Este arquivo — o resumo para entender o que está rolando |
| `PROTOCOLO-DIRECAO-E-TOKENS.md` | Ordens curtas, economia de tokens e troca de papéis se acabar o limite |

---

## 🏷️ Versões

### GDD (design)
| Versão | Data | O que mudou |
|---|---|---|
| v1.0 | 21/12/2026 | Visão, loop, zonas, campanha inicial, monetização, retenção |
| v2.0 | 21/12/2026 | Campanha vira o coração: 3 atos/12 capítulos, descoberta e craft |
| v3.0 | 21/12/2026 | HUD bonito, Caronas (montarias), mascotes, PvP, Canivete, Trilhas |
| v3.1 | 21/12/2026 | Corrida de Caronas e Batalha de Mascotes por turnos |

### Jogo (código)
| Versão | Estado | O que é |
|---|---|---|
| v0.0.0 | Feita | Planejamento: GDD v3.1, plano, prompts, protocolo e painel |
| v0.1.0 | **Atual (90%)** | Fundação: Git + Rojo + contratos + Save v1 + HUD aprovado + quintal QG-004 aguardando playtest |
| v0.2.0 | Depois | Diversão em 10 minutos: coleta, craft, formiga, 1ª noite |
| v1.0.0 | Meta | Ato 1 completo, beta aprovado, lançamento pelo Carlos |

---

## ⏭️ Próximas coisas, em ordem

1. ✅ Plano aprovado e documentos na pasta do PC (`E:\Jogos\Quintal Gigante V1`);
   commits locais feitos (push ainda pendente por credencial na sessão SSH).
2. ✅ QG-001/002 fundação e QG-003 greybox/HUD — HUD aprovado, mapa reprovado.
3. ✅ QG-004 quintal refeito com Opus, build OK (63.204 bytes).
4. ✅ QG-005/006: biomas, banner/minimapa, missões-tutorial, mapa ampliado ~1,8x, build OK (136.478 bytes, commit `1b90106`).
5. ✅ QG-007: quintal inteiro ~2x, minimapa no topo, kit inicial garantido e beacon de missão, build OK (156.615 bytes, commit `3c3951d`).
6. ✅ QG-008/009/010: combate soulslike/equipáveis, auditoria visual/som/HUD, verticalidade/noite perigosa/comer-beber (commits `fafcd05`, `ef77cdc`, `0594c27`).
7. ✅ QG-011: base do jogador — construção com fantasma, cama/respawn, baú, fogueira, save v2, raid leve noturna; build Rojo OK (287.767 bytes, commit `e434799`, 21/12 17:21).
8. ✅ QG-012: descoberta e progressão — Mesa de Campo analisa material e libera receita + Conhecimento, Caderno de Campo (tecla M), grilo/tatuzinho inofensivos que fogem e dropam carne, enxame de operárias, martelo quebra Rochas Grandes, grama cortável, carne crua/assada (V na fogueira, H comer), carta de criatura ao escanear (T), fraqueza por tipo de arma, adaptações equipáveis, save v3. O Claude bateu no limite de 5h às 17h31 (reset 18h50) depois de escrever o código; o diretor conferiu, buildou (346.077 bytes) e commitou (`69d5ea7`, 21/12 17h53). Ainda não testado no Studio.
9. ✅ QG-013: capítulo 2 — 4 marcos-guia próprios (Pote Rachado, Poça do Espelho, Tronco do Relógio, Ralo Quente, +6 Conhecimento cada), mini-boss Telhadeira (lagartixa da varanda, 650 de vida, fases/telegrafia, solta o rabo, recompensa com Escama de Telha), tarefas diárias (tecla J, pagam Conhecimento + bônus), morte com mochila recuperável (seta azul, só o dono) e respawn na cama/tampinha, save v4, carta da lagartixa. Build Rojo OK (408.640 bytes) e commit `734973a` (21/12 19h26). Ainda não testado no Studio.
10. ✅ QG-014: multiplayer/co-op — esquadrão até 4 (tecla P convidar/aceitar/recusar/sair, HUD com vida/distância/CAIDO), reviver amigo caído segurando E 3,5s (volta com 25% da vida, 45s para socorro), solo mantém morte com mochila, crédito de marcos/diárias/mini-boss sem duplicar, servidor valida. Build Rojo OK (434.022 bytes) e commit `1f10444` (21/12 19h54). Ainda não testado no Studio (precisa 2+ clientes).
11. ✅ QG-015: polish PC — desempenho (raiz 1x/tick, formigas <380 studs, baú 4/s, setas 20/s), teclas (conflito B resolvido: Construir=K, folha de teclas Y), onboarding (dicas passos 1-8, toasts, alerta fome/sede), sons de evento com id vazio (silêncio sem Toolbox, aviso visual ok), balanceamento (sede ~11 min, dano fome/sede 1/tick), save inalterado. Build Rojo OK (442.906 bytes) e commit `1d0eba0` (21/12 20h22). Ainda não testado no Studio.
12. ✅ QG-016: modelos das criaturas por espécie fiéis às sprites (joaninha, lagarta, sapo, vespa, soldado, grilo, pulgão novo, tatuzinho, operária) + animação procedural (andar/pulo/asas/ondulação, avanço no golpe, piscar no dano, estrelas no atordoado), nome/barra só a 38 studs. Build Rojo OK (465.152 bytes, `logs\qg016-verify.rbxlx`; principal não sobrescrito, Studio aberto) e commit `d8dc1b4` (21/12 21h40). Ainda não testado no Studio.
13. ✅ QG-017: capítulo 3 Horta — passos 27–36, Canteiro Selvagem com espinheiros, Espantalho Torto, boss Louva-a-Deus (1.400 de vida, 3 fases, telégrafos, fraco a perfuração), tiers 1–4 formais abrindo Pedra Dura/Caule Grosso, armaduras de quitina/louva com efeito real, arco e flecha (mira, tecla N fabrica flechas), escudo com bloqueio perfeito de 0,5s, save v5 (ferramentas/armaduras persistem). Build Rojo OK (572.185 bytes, `logs\qg017-verify.rbxlx`; principal não sobrescrito, Studio aberto) e commit `b352c5f` (21/12 22h07). Ainda não testado no Studio.
14. ✅ QG-018: capítulo 4 Segredos da Poça — passos 37–45, mergulho com oxigénio (máscara/traje), Brejo Fundo/lodo, girino e barata-d'água, Toca Submersa com Baú do Fundo e Engrenagem Mestra, boss Rei Sapo Cururu (2.200 de vida, 3 fases), save v6. Ato 1 completo em código. Build Rojo OK (658.425 bytes) e commit `d0f293c` (21/12 22h37). Ainda não testado no Studio.
15. ✅ QG-019: polish/auditoria do Ato 1 — campanha tem **45 passos** (não 46), setas dos capítulos 3/4 corrigidas (estavam 1 passo atrasadas), conflito R/mouse1 na construção resolvido, folha de teclas Y completa, sem toasts falsos ao restaurar save, `QuestTotal=45`, pcall na IA das criaturas e no mergulho, checklist `docs/PLAYTEST-ATO1.md`. Build Rojo OK (660.024 bytes, `logs\qg019-verify.rbxlx`; principal não sobrescrito, Studio aberto) e commit `dfead3c` (21/12 23h06). Ainda não testado no Studio.
16. ✅ QG-020 (parcial): HUD «missão n/45» (CombatHud lê `QuestTotal`). A ordem foi cortada nas aspas ao passar para o Claude e só o item 1 foi feito. Build Rojo OK (660.221 bytes, `logs\qg020-verify.rbxlx`; principal não sobrescrito, Studio aberto) e commit `3c81c49` (21/12 23h35). Ainda não testado no Studio.
17. ✅ QG-021: correções seguras restantes da auditoria — hotbar Arco(7)/Escudo(8)/Foice(9) + slot Máscara/Traje visual (teclas 1/2 intactas), mochila (B) lista Pedra Dura, Caule, Carapaça, Lâmina, Pérola, Flecha, Carne + dica [K], parry E não é engolido por ProximityPrompt (servidor só cobra estamina com criatura viva a <40 studs). Build Rojo OK (662.454 bytes, `logs\qg021-verify.rbxlx`; principal não sobrescrito, Studio aberto desde 21h39) e commit `0673eaf` (22/12 00h04). Ainda não testado no Studio.
18. ✅ QG-022 (autorização do Carlos 22/12 00h17, mais ajustes enquanto não testa): spawn seguro (formiga vermelha afastada para ~190 studs, graça de 300s num raio de 80/100 studs da tampinha, provocada ignora, operária neutra), save com debounce de 10s por jogador (force na saída/BindToClose), HUD sem sobreposição em 720p/1080p por posição, performance (brilho/olhos da noite/coluna da Gota reduzidos). Build Rojo OK (664.824 bytes, `logs\qg022-verify.rbxlx`; principal ainda é o QG-021, Studio aberto desde 21h39) e commit `9c52f1e` (22/12 00h44). Ainda não testado no Studio.
19. ✅ QG-023: imersão visual do Ato 1 (criaturas com brilho/sombra de contato, props sem placa quadrada, partículas reduzidas ~1700 para ~800 vivas). Build Rojo OK (669.804 bytes, principal atualizado) e commit `e474ea1` (integrado 22/12 06h25; cadeia noturna falhou a verificação das 01h38 e foi retomada de manhã). Ainda não testado no Studio.
20. ✅ QG-024: onboarding, balanceamento, som e feedback (travas dos passos 12/15/17/19/35 corrigidas, cartão de missão com o que falta e onde ir, seta e coluna de luz, XP/passo persistem, nível 1+XP/100 só feedback, 2 min sem fome/sede, operária morde 10, sons embutidos, toasts sem duplicar). Build Rojo OK (683.626 bytes, principal atualizado; Studio aberto desde 21h39, fechar e reabrir) e commit `3343677` (22/12 07h07). Ainda não testado no Studio.
21. ✅ QG-025: inventário persistente e reparo (save v7 espelha Inv_* e desgaste, migração de saves antigos, carga que falha não grava nem sobrescreve o save bom e avisa, desgaste sem quebrar e reparo no Craft/Caderno até 40% da receita sem material raro). Build Rojo OK (694.416 bytes, principal atualizado; Studio aberto desde 21h39, fechar e reabrir) e commit `0cb836f` (22/12 07h36). Ainda não testado no Studio nem em servidor real.
22. ✅ QG-026: base mais funda (janela, porta que abre, mureta, rampa, piso de andar, telhado inclinado, 2º andar apoiado), marcador de base no minimapa/bússola, tirolesa fixa mangueira/varal e cozinha (3 pratos e 2 bebidas com efeito temporário). Build Rojo OK (727.797 bytes, principal atualizado) e commit `3985533` (22/12 08h14).
23. **Agora:** cadeia QG-027 a QG-030 PAUSADA por decisão do Carlos após playtest 22/12 08h02 (mapa fraco, sprites dos itens fracas, som metálico horrível, animais a ~20 fps). Próximo passo: passada de qualidade focada numa coisa de cada vez (animação/performance dos bichos, som, mapa, sprites dos itens), com playtest dele entre passadas. Nada publicado no Roblox.

---

## 🔄 Como este README se mantém vivo

A cada tarefa entregue, o Sephirot atualiza aqui e no painel:
porcentagem de progresso, versão, o que foi feito, o que é a próxima coisa
e o que se aprendeu no caminho (o que pode ser feito, o que travou e por quê).
Se este arquivo e a realidade discordarem, a realidade vence — e o arquivo é corrigido.
