# 🐜 Quintal Gigante

### Sobrevivência co-op no Roblox — você encolheu num quintal brasileiro

Grama vira floresta. Chinelo vira montanha. Lata de guaraná vira fortaleza.
E à noite, os insetos vêm caçar você e seus amigos.

![Status](https://img.shields.io/badge/status-planejamento%20pronto-22c55e)
![GDD](https://img.shields.io/badge/GDD-v3.1-00e065)
![Jogo](https://img.shields.io/badge/jogo-v0.0.0%20(n%C3%A3o%20iniciado)-ffd34d)
![Plataforma](https://img.shields.io/badge/Roblox-mobile%20primeiro-5ec8ff)

> **Repositório privado de trabalho.** Nada aqui está publicado no Roblox.
> Quem publica é o Carlos, quando aprovar.

---

## 📍 Onde estamos agora (resumo de 10 segundos)

| Pergunta | Resposta |
|---|---|
| O que já existe? | GDD completo, plano, prompts dos dois executores e painel HTML |
| O que não existe ainda? | Código. A pasta e o repositório estão vazios, de propósito |
| Por quê? | O Carlos mandou planejar primeiro e corrigir a pasta, sem disparar ninguém |
| Qual é a próxima coisa? | O Carlos aprovar → Fase 1: Claude monta a fundação, Antigravity o greybox, em paralelo |
| E se um executor acabar os tokens? | Antigravity fora → Claude vai pro visual e o Sephirot programa; Claude fora → Sephirot programa. O projeto não para |

**Pasta no PC:** `E:\Jogos\Quintal Gigante V1` · **Repositório:** https://github.com/DeevCarlosEduardoo/Quintal-Gigante-

---

## 📊 Progresso

**Projeto total até o lançamento do Ato 1: 10%**

```
Planejamento e GDD        ████████████████████ 100%
Fundação (Git/Rojo/base)  ░░░░░░░░░░░░░░░░░░░░   0%
Diversão em 10 minutos    ░░░░░░░░░░░░░░░░░░░░   0%
Multiplayer, base e save  ░░░░░░░░░░░░░░░░░░░░   0%
Campanha Ato 1 (cap. 1–4) ░░░░░░░░░░░░░░░░░░░░   0%
Retenção e updates        ░░░░░░░░░░░░░░░░░░░░   0%
Monetização               ░░░░░░░░░░░░░░░░░░░░   0%
Polish, beta e lançamento ░░░░░░░░░░░░░░░░░░░░   0%
```

> Leitura honesta: o **material de design está 100% pronto** para começar;
> o **jogo jogável está em 0%**. Os 10% são o peso do planejamento no todo.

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
| v0.0.0 | **Atual** | Nada criado ainda — pasta e repositório vazios |
| v0.1.0 | Próxima | Fundação: Git + Rojo + contratos + greybox jogável |
| v0.2.0 | Depois | Diversão em 10 minutos: coleta, craft, formiga, 1ª noite |
| v1.0.0 | Meta | Ato 1 completo, beta aprovado, lançamento pelo Carlos |

---

## ⏭️ Próximas coisas, em ordem

1. **Carlos aprova** o plano (ou pede ajuste).
2. Documentos sobem para o repositório e para a pasta do PC.
3. **Fase 1 em paralelo:** Claude faz Git/Rojo/contratos (QG-001/002);
   Antigravity faz o greybox do quintal e HUD mínimo (QG-003).
4. Carlos abre no Studio, anda pelo greybox e dá o veredito.
5. Só então começa a Fase 2, a diversão em 10 minutos.

---

## 🔄 Como este README se mantém vivo

A cada tarefa entregue, o Sephirot atualiza aqui e no painel:
porcentagem de progresso, versão, o que foi feito, o que é a próxima coisa
e o que se aprendeu no caminho (o que pode ser feito, o que travou e por quê).
Se este arquivo e a realidade discordarem, a realidade vence — e o arquivo é corrigido.
