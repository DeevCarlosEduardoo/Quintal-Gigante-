# GDD — Quintal Gigante (Roblox)
**Versão:** 3.1 — 21/12/2026 (campanha como coração + HUD, montarias, mascotes, PvP, corrida e batalha de mascotes) · **Dono do produto:** Carlos · **Coordenação:** Sephirot
**Execução:** Claude Code (sistemas) + Antigravity (mundo/visual/UI) no PC do Carlos
**Repositório:** https://github.com/DeevCarlosEduardoo/Quintal-Gigante- (conferido vazio em 21/12/2026; nada enviado ainda)
**Regra de ouro:** começar do absoluto zero. A v3 antiga fica arquivada e intocada; nada de código ou asset dela é reaproveitado.

---

## 1. Visão em uma frase
Você encolheu para o tamanho de uma formiga num quintal brasileiro: grama vira floresta, chinelo vira montanha, lata de refrigerante vira fortaleza — e à noite os insetos vêm caçar você e seus amigos.

Inspirado no gênero de sobrevivência em escala minúscula (referência: Grounded), mas com nome, história, personagens, mapa e arte 100% próprios. Nada copiado de outro jogo.

## 2. Por que isso pode viralizar
- **Gancho visual instantâneo:** thumbnail com aranha gigante + jogador minúsculo + chinelo do tamanho de um prédio. Entende-se em 1 segundo, sem texto.
- **Momentos clipáveis:** chinelo caindo do céu, raid de formigas na base, sapo engolindo o amigo, fuga da aranha à noite. Cada um vira Short/TikTok.
- **Pouca concorrência no Roblox:** sobrevivência existe, mas "encolhido no quintal BR" bem feito quase não existe.
- **Identidade brasileira:** guaraná, chinelo, churrasqueira, horta da vó, formiga saúva, joaninha. Brasileiro se reconhece; gringo acha exótico.

## 3. Público e plataformas
- Idade-alvo: 9–16 anos (núcleo do Roblox), jogável por adulto casual.
- **Mobile primeiro** (maioria dos jogadores), depois PC e console. Todo botão precisa funcionar com dedo gordo; nada de tecla obrigatória sem botão na tela.
- Servidores de **16 jogadores**; esquadrão de até **4 amigos** com base compartilhada.

## 4. Pilares de design (não negociar)
1. **Diversão em 30 segundos:** o jogador nasce, vê algo gigante, coleta, bate numa formiga. Sem tutorial de texto longo.
2. **Sobrevivência leve:** fome/sede existem, mas nunca punem a ponto de expulsar criança do jogo. Morrer = perder um pouco de recurso, nunca tudo.
3. **Sempre um próximo objetivo visível:** missão na tela, zona trancada à vista, boss anunciado. Jogador nunca pergunta "e agora?".
4. **Jogar junto é melhor que sozinho:** reviver, boss em grupo, base compartilhada, raid defensiva.
5. **Atualizável por dados:** item, inimigo, missão, zona e evento novos entram por tabela de configuração, sem reescrever sistema.

## 5. Loop de jogo
**Loop de 5 minutos:** coletar → craftar/melhorar → missão curta → voltar à base antes da noite → defender/atacar → recompensa.
**Loop da sessão (30–60 min):** subir um tier de equipamento, liberar uma zona ou derrotar um boss.
**Loop da semana:** missões diárias, evento semanal (Chuva Forte, Invasão Saúva), passe de temporada, ranking de esquadrões.
**Loop eterno:** prestige "Encolher de Novo" — recomeça mais fundo, dificuldade maior, loot e cosméticos exclusivos.

## 6. Mapa — zonas (cada uma: recurso, inimigo, perigo, boss)
| Zona | Visual | Recurso-chave | Inimigo | Boss |
|---|---|---|---|---|
| 1. Grama Alta (spawn) | floresta de grama, orvalho | fibra, seiva, pedra | formiga operária, pulgão | — |
| 2. Calçada Quente | concreto rachado, calor | vidro, metal de lata | formiga soldado, tesourinha | Lagartixa |
| 3. Horta da Vó | tomate gigante, mangueira | fruta, folha medicinal | lagarta, joaninha neutra | Louva-a-deus |
| 4. A Poça | lago, lótus, bolhas | alga, pérola de orvalho | girino, barata-d'água | Sapo Cururu |
| 5. Formigueiro | túneis escuros, câmaras | quitina, ovo real | saúva elite | Formiga Rainha |
| 6. Churrasqueira | brasa, fumaça, espeto | carvão, gordura | mosca, vespa | Vespa Rainha |

Zona nova libera por ferramenta/nível — o jogador **vê** a zona trancada do outro lado, o que cria desejo.
Objetos gigantes BR espalhados: chinelo, lata de guaraná, bola de gude, palito de picolé, tampa de garrafa (moeda rara), caixa de fósforo (abrigo).

## 7. Sistemas
- **Coleta:** nós de recurso com respawn, ferramenta certa coleta mais rápido; números flutuantes e som satisfatório.
- **Crafting por tiers:** Tier 1 madeira/fibra → 2 pedra/osso → 3 quitina/vidro → 4 metal/brasa → 5 real (boss). Receita libera por descoberta, não por menu gigante.
- **Combate:** ataque leve, ataque carregado, esquiva com stamina, bloqueio com escudo de folha. Inimigo telegrafa o golpe (pisca/som) — criança precisa conseguir desviar.
- **Base:** terreno do esquadrão, peças modulares (piso, parede, porta, telhado, fogueira, baú, cama = respawn). Preview fantasma antes de colocar. Base não pode ser destruída por outro jogador.
- **Dia/noite:** dia ~8 min, noite ~4 min. Noite = insetos agressivos, loot melhor, aranha patrulha. Dormir na cama pula a noite se o esquadrão todo dormir.
- **Fome/sede/vida/stamina:** barras simples; comer fruta, beber orvalho. Fome zerada só para de regenerar vida — não mata.
- **Morte:** cai, amigo revive em 30s; sozinho, respawna na cama e perde 20% dos recursos soltos (recuperáveis no local da morte por 5 min).
- **XP/nível:** nível libera receita, zona e cosmético. Nunca trava o básico atrás de grind longo.
- **Pets/montaria (fase posterior):** joaninha montável, formiga-pet coletora lenta. Cosmético + conveniência, nunca poder bruto.

## 8. Campanha — O CORAÇÃO DO JOGO (v2, maior e fiel ao gênero)
Decisão do Carlos em 21/12: a campanha é o coração. Não é um modo extra: é ela que puxa o jogador pelo mapa, ensina craft, abre zona, apresenta inseto e dá motivo para voltar com os amigos. Sobrevivência livre, base e eventos giram em volta dela.

### Estrutura de longo prazo
- **3 atos, 12 capítulos** no desenho completo. Lançamento com o **Ato 1 (capítulos 1–4)** polido; atos 2 e 3 entram como updates grandes, sem apagar progresso.
- Cada capítulo tem: 6–10 missões principais, 3–5 missões secundárias, 1 área nova ou parte nova de área, 2–4 criaturas novas, 1 ferramenta de travessia, 1 masmorra/toca, 1 boss ou mini-boss e um gancho de história no fim (cliffhanger estilo Piggy/DOORS: resolve o problema e abre uma pergunta maior).
- Duração-alvo: capítulo de 45–90 min em co-op (quebrável em sessões de 15 min com checkpoint), campanha completa de 15–25 h, 100% com descobertas e coleções acima de 40 h.
- História original: na feira de ciências, a máquina de tamanho do tio inventor do bairro descalibra e encolhe o esquadrão no quintal da Dona Cida. Peças da máquina, bilhetes gigantes e gravações de voz contam a história. Nenhum nome, personagem, laboratório, moeda ou item do Grounded é usado.

### Descoberta e craft (o motor de progressão)
- **Caderno de Descobertas:** todo recurso novo pode ser estudado na Mesa de Campo; estudar libera receitas e enche a barra de Conhecimento, que libera receitas melhores. É a versão própria do princípio "analisar para desbloquear" que faz o Grounded funcionar, sem copiar nomes nem visual.
- **Cartas de criatura:** observar/derrotar inseto registra fraqueza, loot e comportamento no caderno; completar coleção dá cosmético e título.
- **Adaptações:** vantagens passivas liberadas jogando (bloquear muito, nadar, comer fruta, lutar à noite), equipáveis em poucos espaços — o jogador monta o próprio estilo e o esquadrão combina papéis.
- **Marco de exploração:** ponto de interesse descoberto vira marcador no mapa e recompensa; mapa nasce coberto e abre andando.
- **Craft em camadas:** ferramenta abre recurso, recurso abre armadura, armadura abre zona, zona abre boss, boss abre ferramenta de travessia. O jogador sempre sabe qual é o próximo degrau e onde ele está.

### Capítulos desenhados
**Ato 1 — Encolhidos no Quintal (lançamento)**
1. **Encolheu!** Grama Alta: primeiros crafts, Mesa de Campo, primeira noite, acampamento.
2. **O Chinelo e a Calçada** Calçada Quente: calor, vidro/metal, mini-boss Lagartixa, gancho de folha.
3. **A Horta da Dona Cida** Horta: lagartas, joaninha neutra, boss Louva-a-deus, receitas de cura.
4. **Segredos da Poça** A Poça: mergulho, toca submersa, boss Sapo Cururu, primeira peça grande da máquina.
**Ato 2 — O Quintal Profundo (update grande)**
5. **Formigueiro** túneis, saúvas, boss Formiga Rainha. 6. **Caixa de Ferramentas** parafusos, ímã, mini-boss Tesourinha Elite. 7. **Varal e Telhado** altura, vento, tirolesa de folha, boss Pardal. 8. **A Churrasqueira** brasa/fumaça, máscara, boss Vespa Rainha.
**Ato 3 — Voltar ao Tamanho (update grande)**
9. **Garagem Escura** 10. **O Ralo** 11. **A Máquina** 12. **Tamanho Normal?** final com escolha, prestige "Encolher de Novo" e modo livre permanente.

### Portas abertas para updates (arquitetura de conteúdo)
- Capítulo, zona, criatura, item, receita, missão, adaptação e evento são **registros em tabelas de dados com ID estável**; conteúdo novo não exige reescrever sistema nem quebrar save.
- Save guarda versão, capítulo, missões, descobertas e coleções de forma aditiva: update adiciona campo, nunca remove.
- Cada ato novo reaproveita os sistemas e traz mapa, criaturas, crafts e boss — é assim que o jogo dura anos em vez de meses.
- Entre atos: evento sazonal, inseto dourado, raid semanal e código novo mantêm o jogador voltando.

## 9. Multiplayer
- Esquadrão de 4 com convite, base e baú compartilhados, missões sincronizadas, reviver.
- Sem PvP no mapa aberto (griefing expulsa jogador novo). PvP só na arena opcional **Rei do Chinelo** (capturar a tampa de garrafa).
- Raid defensiva: a cada X noites, onda de formigas ataca a base do esquadrão; defender dá baú de recompensa. É o momento "chama os amigos".
- Anti-grief: só esquadrão constrói/remove na base; itens dropados têm dono por 60s.

## 10. Economia e monetização (ganhar sem matar o jogo)
**Moedas do jogo:** Seiva (comum), Tampinhas (rara, de boss/evento). Robux nunca compra a melhor arma/armadura.
**Gamepasses (compra única):**
- VIP — tag, cor de nome, cosmético mensal, fila prioritária: ~399 Robux
- 2x XP: ~299 · Mochila Maior: ~199 · Terreno de Base Maior: ~349
- Pet Formiga Coletora: ~249 · Montaria Joaninha (skin/velocidade igual à gratuita): ~399
**Developer Products (consumível):**
- Reviver na hora: 25 · Kit de recursos básicos: 49 · Pular esta noite: 39 · Baú de cosméticos (com chances exibidas, conforme regra do Roblox): 99
**Passe de temporada (30 dias):** trilha grátis + premium (~499 Robux), só cosmético e conveniência.
**Servidor privado:** pago barato, para família/escola.
Regras: preço em Robux aparece antes do clique; nada de loot box sem mostrar probabilidade; criança nunca precisa pagar para terminar a campanha. Monetização entra **depois** do jogo estar divertido e testado — IDs reais só o Carlos cria na conta dele; no código ficam placeholders `0` até lá.

## 11. Retenção (jogar por muito tempo)
- **Primeiros 30s:** nasce embaixo de uma folha gigante, aranha passa ao fundo, missão "pegue 3 fibras" com seta.
- **Primeiros 10 min:** primeira arma, primeira formiga derrotada, primeira fogueira, anoitece com aviso sonoro.
- **Diário:** 3 missões diárias, recompensa de login crescente (dia 7 = cosmético).
- **Semanal:** evento rotativo, boss com loot da semana, ranking de esquadrões.
- **Temporada (30 dias):** passe, zona ou inseto novo, cosméticos limitados.
- **Códigos:** código novo a cada update (divulgado nos canais do Carlos) — traz jogador de volta e divulga o jogo.
- Metas de saúde (hipótese a medir, não promessa): sessão média ≥ 15 min, retorno no dia seguinte (D1) ≥ 25%, D7 ≥ 10%.

## 12. Viralização
- Thumbnail: aranha gigante ocupando metade da imagem, jogador pequeno de costas com lança, texto de no máximo 3 palavras ("ENCOLHI NO QUINTAL!").
- Ícone: rosto da formiga rainha ou jogador em cima do chinelo.
- Título buscável: "Quintal Gigante 🐜 Sobrevivência" + tags na descrição (survival, co-op, base building).
- Dentro do jogo: botão "convidar amigo" com recompensa para os dois; momentos foto (emote em cima do chinelo).
- Fora do jogo: Shorts/TikTok dos momentos clipáveis nos canais do Carlos; update semanal vira vídeo semanal.

## 13. Técnica (resumo — detalhe no plano)
- Roblox Studio + Luau, projeto em arquivos via **Rojo**, versionado em **Git** na pasta nova `E:\Jogos\Quintal Gigante V1`.
- **Servidor manda:** dano, loot, economia, save e compra validados no servidor. Cliente só pede e mostra.
- Save versionado com migração (campo `version` desde o dia 1) para update nunca apagar progresso.
- Conteúdo por **tabelas de dados** (itens, inimigos, receitas, missões, eventos): update novo = dado novo + asset, não sistema novo.
- Performance mobile: StreamingEnabled, poucos efeitos, inimigos com IA simples e limite por zona, nada de script de Toolbox de desconhecido.
- Analytics desde o beta: onde o jogador morre, onde desiste, quanto dura a sessão, o que compra. Decisão com número, não achismo.

## 14. Fora do escopo inicial (não fazer agora)
Mundo aberto infinito, PvP aberto, montaria voadora, base subaquática, troca entre jogadores, voz própria, 10 zonas de uma vez. Tudo isso só depois do beta provar diversão.

## 14b. Referências do segmento (aprender, não copiar)
- **Grounded:** analisar recurso para liberar receita, zonas com perigo crescente, boss que libera travessia, adaptações passivas e co-op com papéis. Pegamos os princípios; nomes, história, mapa e arte são nossos.
- **Islands (Roblox):** craft/base profundos seguram jogador por anos, mas o começo lento afasta. Lição: profundidade sim, onboarding de 30 segundos também.
- **Piggy / DOORS / The Mimic (Roblox):** capítulo com gancho no fim e cadência de update criam compromisso e backlog para quem chega depois. Lição: campanha em capítulos publicáveis.
- **Build to Survive / 99 Nights:** objetivo simples, noite perigosa e jogar com amigo. Lição: a regra tem que caber numa frase.

## 14c. Chance estimada de atrair público (estimativa, não promessa)
Com o Ato 1 polido no mobile, campanha como coração, update semanal pequeno e divulgação nos canais do Carlos:
- **Atrair público inicial** (primeiros milhares de visitas e pico de dezenas de jogadores simultâneos): **55–65%**
- **Virar jogo sustentável** (centenas a poucos milhares simultâneos de forma regular): **20–30%**
- **Viral grande** (10 mil+ simultâneos): **5–10%**
Sem divulgação ou com lançamento cru, a chance de tração inicial cai para abaixo de 30%. O que mais move o ponteiro: thumbnail, primeiros 30 segundos, performance no celular, capítulo novo com data marcada e vídeo a cada update.

## 15. Definição de sucesso do MVP
Um jogador novo, sem ajuda, em 10 minutos: coleta, crafta, mata uma formiga, monta fogueira, sobrevive à primeira noite e quer voltar amanhã. Se isso não acontecer no playtest do Carlos, não avança de fase.

## 16. HUD bonito e identidade visual (responsabilidade do Antigravity)
HUD não é enfeite: é metade da sensação de qualidade e o que aparece em todo vídeo do jogo.
- **Identidade própria:** verde-folha + madeira + papel de caderno de descobertas; ícones desenhados por nós, cantos arredondados, sombra suave. Nada de HUD cinza padrão do Roblox.
- **Mobile primeiro:** vida/fome/sede em barras grandes no canto inferior esquerdo; botões de ataque, esquiva, interagir e montar grandes no direito; missão atual no topo com seta de direção; hotbar inferior com item selecionado destacado.
- **Informação certa na hora certa:** bússola no topo, barra de boss cinematográfica, dano flutuante, aviso de noite com som e vinheta, indicador de amigo caído, ícone de mascote/montaria com vida e comando rápido (seguir, ficar, coletar, montar).
- **Menus com cara de produto:** mochila, craft, Caderno de Descobertas, mapa, mascotes, montarias, loja e passe na mesma linguagem visual; animação curta de abrir/fechar, som de papel/folha.
- **Temas de HUD desbloqueáveis** (folha, lata, festa junina, neon) como cosmético de passe/evento — o jogador personaliza sem vantagem.
- Acessibilidade: tamanho de texto ajustável, contraste alto opcional, reduzir tremor de tela.

## 17. Montarias — princípio do Grounded 2, execução nossa
Inspiração de princípio: no Grounded 2 as montarias domadas carregam material, lutam junto e mudam a exploração. Aqui elas se chamam **Caronas do Quintal**, com espécies, nomes, visual e missões próprios.
- **Como conseguir:** missão de capítulo para pegar o ovo, chocar no Ninho Incubador da base, craftar a sela e criar vínculo alimentando. Primeira Carona no fim do capítulo 3 (joaninha lenta e tanque) para o jogador sentir o sistema cedo; formiga carregadora no Ato 2.
- **Papéis:** carregadora (leva material de construção), lutadora (ataca junto), tanque (atrai inimigo), nadadora (Poça/rios), curandeira (cura lenta fora de combate), escaladora (sobe parede de tijolo).
- **Progressão:** nível da Carona sobe usando e alimentando; a primeira nunca fica inútil quando chega a nova.
- **Cosméticos futuros:** skin (dourada, festa junina, robô de lata), sela, bandeirinha, rastro de folhas/brilho, nome exibido, som de chamada. Velocidade e força não se vendem.
- **Estábulo na base:** vagas gratuitas suficientes para jogar; vaga extra e decoração do estábulo são cosmético/conveniência.

## 18. Mascotes — domar, cuidar, colecionar
- **Domar de verdade:** cada bichinho tem comida favorita. O jogador crafta ou compra com moeda do jogo isca, ração, coleira de fibra, ninho e brinquedo; aproxima devagar, alimenta, ganha confiança e o animal vira mascote. Comprar item acelera, nunca é o único caminho e nunca garante raridade.
- **Função leve:** segue o dono, coleta item pequeno perto, avisa perigo com som, dá bônus pequeno (ex.: +coleta de fibra, luz à noite). Mascote não substitui arma nem montaria.
- **Coleção:** álbum no Caderno, variantes comum/brilhante/dourada, ovo chocável de espécies já descobertas, troca entre jogadores só numa fase posterior e com tela de confirmação dupla anti-golpe.
- **Cosméticos e loja:** roupinha, chapéu, coleira especial, casinha, efeito de entrada. Ovo pago, se existir, mostra probabilidade e respeita a regra de item aleatório pago do Roblox; a campanha nunca exige pagar.
- **Vínculo:** alimentar, brincar e completar missão com o mascote sobe o vínculo e libera emote e título. É o sistema que faz a criança voltar todo dia para ver o bichinho.

## 19. PvP — separado da campanha, sem pay-to-win
- **Arena do Chinelo (4x4):** capturar e segurar a tampa de garrafa no topo do chinelo gigante; partidas curtas de 5 min, fila separada, campanha intocada.
- **Duelo de Caronas:** corrida com obstáculos e empurrão montado, ou batalha de arena com estatística padronizada.
- **Regras justas:** equipamento e mascote/montaria entram com força normalizada; cosmético aparece, poder comprado não. Ranking por temporada paga cosmético e título, nunca arma.
- PvP entra depois do Ato 1 estar divertido; ele é retenção e espetáculo para vídeo, não o coração.

## 20. Outras ideias do gênero adaptadas (sem copiar)
- **Canivete do Quintal:** ferramenta única que ganha funções por capítulo (cortar, cavar, quebrar, apertar) para não virar bagunça de inventário — princípio da ferramenta multifunção, nome e visual nossos. O craft continua sendo o coração: cada função é craftada e melhorada.
- **Trilhas (classes leves):** Explorador, Lutador, Coletor e Guardião, trocáveis na base, com cosmético próprio e bônus de estilo — sem travar o jogador numa classe para sempre.
- **Base personalizável:** pintar parede, móvel de inseto, estátua de boss, troféu de capítulo e foto do esquadrão — cosmético e orgulho, motor de update e de venda futura.
- **Colecionáveis escondidos:** tampinhas douradas, figurinhas do quintal e páginas do caderno espalhadas pelo mapa para quem quer 100%.

## 21. Monetização nova (mascote, montaria, PvP, HUD)
| Produto | Tipo | Preço sugerido | Regra |
|---|---|---|---|
| Skin de Carona / sela / rastro | Cosmético | 149–399 Robux | Sem velocidade nem força |
| Roupinha e casinha de mascote | Cosmético | 99–299 Robux | Sem bônus de combate |
| Vaga extra de estábulo/mascote | Gamepass | ~199 Robux | Grátis já é suficiente para jogar |
| Tema de HUD | Cosmético/passe | 99–199 Robux | Só visual |
| Kit de doma (isca+ração+coleira) | Dev Product | ~49 Robux | Também craftável/comprável com moeda do jogo |
| Passe de temporada com mascote/skin | Passe | ~499 Robux | Trilha grátis continua valendo a pena |

## 22. Corrida de Caronas (evento e modo permanente)
- **Pistas no quintal:** circuito da Calçada, volta na Poça, subida do Chinelo, trilha da Horta e, nos atos seguintes, Varal/Telhado e Garagem. Atalho escondido, rampa de folha, lama que segura, poça que acelera quem é nadador.
- **Formatos:** contrarrelógio solo com fantasma do melhor tempo, corrida de até 8 jogadores, revezamento do esquadrão e evento semanal com pista modificada (chuva, noite, folhas caindo).
- **Itens de corrida leves:** folha turbo, bolha de sabão que escorrega, casca de fruta no chão — diversão sem virar guerra; item nunca decide sozinho quem ganha.
- **Justiça:** velocidade base normalizada por categoria da Carona; skin, sela e rastro são cosméticos. Habilidade é traçado, atalho e uso do papel da montaria.
- **Recompensa:** tampinhas, cosmético de sela/rastro, título de corredor e troféu para a base. Ranking por temporada e por pista.

## 23. Batalha de Mascotes (PvP por turnos, estilo colecionador)
Princípio de gênero de batalha de bichinhos por turnos, com espécies, tipos, golpes, nomes e visual próprios — nenhum nome, criatura ou arte de Pokémon.
- **Formato:** 1x1 rápido para aprender e 3x3 como modo principal; turno com tempo curto, trocar de mascote, usar item de cura limitado e fugir sem punição em partida casual.
- **Tipos do quintal:** Folha, Água, Brasa, Terra, Vento e Luz, com vantagens simples de entender no Caderno (ex.: Água apaga Brasa, Folha bebe Água).
- **Golpes e vínculo:** cada mascote aprende golpes subindo vínculo e completando missão; golpe especial carrega defendendo e acertando fraqueza. Nível é normalizado no PvP: coleção e estratégia ganham, grind e Robux não.
- **Campanha paralela:** treinadores NPC do bairro (crianças encolhidas e insetos treinadores) espalhados pelos capítulos, ginásio de quintal por ato e torneio do evento semanal.
- **Recompensa e cosmético:** insígnia, roupinha, efeito de golpe, fundo de arena e título. Mascote nunca morre de verdade nem é perdido em aposta.
- **Fase:** entra depois do sistema de mascote estar divertido no Ato 1; é retenção, coleção e espetáculo para vídeo.
