# Plano detalhado e coordenação — Quintal Gigante (do zero)
**Data:** 21/12/2026 · **Status:** planejamento aprovado pelo Carlos; código ainda não iniciado
**Pasta no PC:** `E:\Jogos\Quintal Gigante V1` (existe e está vazia; a v3 antiga fica arquivada, intocada)
**Repositório:** https://github.com/DeevCarlosEduardoo/Quintal-Gigante- (vazio em 21/12/2026; nada enviado sem OK do Carlos)
**Decisão v2/v3 (21/12):** a campanha é o coração do jogo — 3 atos/12 capítulos no desenho, Ato 1 no lançamento, descoberta+craft como motor, updates por tabelas de dados. HUD bonito é entrega do Antigravity desde a Fase 2; mascote básico entra no Ato 1, primeira Carona (montaria) no capítulo 3, PvP Arena do Chinelo, Corrida de Caronas (evento semanal + contrarrelógio) e Batalha de Mascotes por turnos 1x1/3x3 só depois do Ato 1 divertido, tudo com força/velocidade normalizada, sem pay-to-win e com cosmético como venda futura.

## Quem faz o quê — e por quê

### Sephirot — coordenador / dono do produto
Melhor em: visão do todo, prioridade, memória do projeto, transformar pedido do Carlos em tarefa clara, conferir entrega contra o GDD, decidir conflito entre os dois executores, reportar ao Carlos em português direto.
Faz: GDD, plano, quadro de tarefas, contratos entre sistemas, revisão de integração, testes de aceite, painel do projeto, relatórios.
Não faz: escrever o código principal nem o visual final.

### Claude Code — sistemas / engenharia
Melhor em: código longo e estruturado, lógica de servidor, refatoração, testes, achar bug em sistema complexo, seguir especificação escrita à risca.
Faz: arquitetura Luau, DataStore/save versionado, combate (dano no servidor), crafting, inventário, economia, missões (lógica), esquadrão, anti-exploit, monetização (receipts), analytics, testes automatizados.
Não faz: decisão visual final, mapa bonito, UI final.

### Antigravity — mundo / visual / experiência
Melhor em: resultado visual e motion (foi o que o Carlos preferiu no teste do Gojo em 20/12), montar cena, UI com cara de produto, animação, efeito, ritmo de tela.
Faz: mapa e zonas, props gigantes BR, iluminação dia/noite, modelos de insetos (formas simples e legíveis), UI/HUD mobile, animações, VFX, sons de feedback, thumbnail/ícone (conceito), onboarding visual.
Não faz: lógica de economia/save, validação de dano, regra de monetização.

### Carlos — dono e playtester
Decide: aprovar cada fase, criar a experiência e os Gamepasses na conta Roblox dele, publicar (só ele), preço final.
Testa: abrir no Studio/celular, jogar 10 min, mandar print/vídeo do que ficou feio, chato ou quebrado. Sem o "tá divertido" dele, a fase não fecha.

## Regras para os dois não se atropelarem
1. **Um repositório Git, branches separadas:** `claude/QG-xxx-descricao` e `antigravity/QG-xxx-descricao`. Ninguém commita direto na `main`.
2. **Pastas com dono:**
   - Claude: `src/server/`, `src/shared/systems/`, `src/shared/data/`
   - Antigravity: `src/client/`, `src/world/`, `src/shared/ui/`
   - Compartilhado travado: `docs/CONTRACTS.md` e `src/shared/contracts/` — só muda com OK do Sephirot, porque é a "tomada" onde os dois lados se ligam (RemoteEvents, nomes de itens, formato do save).
3. **Tarefa pequena com ID** (QG-001, QG-002...): objetivo, dono, critério de aceite, o que NÃO fazer. Uma tarefa = um commit ou poucos.
4. **Revisão cruzada:** Claude revisa a lógica do que o Antigravity entregar; Antigravity revisa a experiência do que o Claude entregar. Sephirot arbitra e integra na `main`.
5. **Nada publicado, nada cobrado:** nenhum dos dois publica no Roblox nem cria Gamepass. IDs de monetização ficam `0` (placeholder) até o Carlos criar.
6. **Sem asset de Toolbox de desconhecido** (risco de script malicioso e de direito autoral). Modelo é feito por nós ou é primitiva bem montada.
7. **Relatório por tarefa:** o que fez, como testou, o que falta, print quando for visual. Sem relatório, tarefa não conta como pronta.
8. **Parada obrigatória:** bug que apaga save, cobra errado ou trava o jogo para tudo e volta para o Sephirot/Carlos antes de continuar.

## Fases (cada fase só fecha com playtest do Carlos)

### Fase 0 — Fundação
- Sephirot: GDD, plano, contratos v1, quadro de tarefas. ✅ (este pacote)
- Claude: repo Git + Rojo, estrutura de pastas, servidor/cliente mínimos, save versionado v1, sistema de RemoteEvents tipado pelos contratos.
- Antigravity: greybox do quintal (chão, grama gigante, chinelo, lata), spawn, iluminação dia, HUD mínimo mobile.
- Aceite: abre no Studio, anda pelo greybox no PC e no celular, sem erro no Output.

### Fase 1 — Diversão em 10 minutos (coração do jogo)
- Claude: coleta, inventário, crafting Tier 1, combate contra formiga, fome/sede leves, dia/noite, missão tutorial (lógica).
- Antigravity: zona Grama Alta bonita, formiga animada, feedback de coleta/combate (número, som, shake leve), HUD completo, seta de missão.
- Aceite: jogador novo coleta, crafta lança, mata formiga, faz fogueira e sobrevive à 1ª noite sem ajuda.

### Fase 2 — Multiplayer, base e save de verdade
- Claude: esquadrão de 4, base compartilhada com permissões, construção modular validada no servidor, baú, cama/respawn, reviver, save completo com migração.
- Antigravity: peças de base com preview fantasma, UI de esquadrão, tela de morte/reviver, mapa da Calçada Quente.
- Aceite: dois jogadores constroem juntos, saem, voltam e a base/progresso continuam lá.

### Fase 3 — Campanha capítulos 1–2 + primeiro boss
- Claude: sistema de missões por dados, boss Lagartixa (IA/fases), desbloqueio de zona, loot de boss.
- Antigravity: Horta da Vó, NPC Vó Formiga, bilhetes gigantes, arena e visual do boss.
- Aceite: campanha jogável do início ao boss, com recompensa que muda o equipamento.

### Fase 4 — Retenção e máquina de updates
- Claude: missões diárias, login premiado, eventos por tabela (Chuva, Invasão Saúva), códigos, ranking de esquadrões, analytics, painel admin simples.
- Antigravity: telas de diárias/passe/evento, efeitos de chuva e invasão, banner de update dentro do jogo.
- Aceite: dá para lançar um evento novo só mudando tabela de dados, sem tocar em sistema.

### Fase 5 — Monetização
- Claude: loja, Gamepasses/Dev Products com receipt idempotente (nunca cobrar duas vezes), passe de temporada, restauração de compra.
- Antigravity: loja bonita e clara no mobile, ícones dos produtos, tela do passe.
- Carlos: cria experiência e produtos na conta dele e passa os IDs.
- Aceite: compra de teste entrega o item uma vez só; sem ID real, nada cobra.

### Fase 6 — Polish, viral e beta fechado
- Antigravity: thumbnail, ícone, onboarding dos primeiros 30s, sons, emotes/foto.
- Claude: performance mobile, anti-exploit final, correção dos bugs do beta, métricas.
- Carlos + amigos: beta fechado, feedback, ajuste de dificuldade/preço.
- Aceite: sessão média e retorno medidos; lista de bugs críticos zerada.

### Fase 7 — Lançamento suave + updates semanais
- Publicação pelo Carlos, códigos nos canais, Short do momento mais clipável.
- Ritmo: update pequeno toda semana (item/inseto/evento), update grande por temporada (zona/capítulo).
- Sephirot: relatório semanal de métricas e próxima prioridade.

## Quadro inicial de tarefas
| ID | Tarefa | Dono | Status |
|---|---|---|---|
| QG-000 | GDD + plano + prompts + painel | Sephirot | ✅ Feito 21/12 |
| QG-001 | Criar pasta nova + Git + Rojo + estrutura | Claude | Aguardando OK do Carlos |
| QG-002 | Contratos v1 (remotes, itens, save) | Sephirot + Claude | Aguardando |
| QG-003 | Greybox do quintal + spawn + HUD mínimo | Antigravity | Aguardando |
| QG-004 | Coleta + inventário + crafting Tier 1 | Claude | Fase 1 |
| QG-005 | Zona Grama Alta + formiga animada + feedback | Antigravity | Fase 1 |
| QG-006 | Combate + dia/noite + tutorial | Claude + Antigravity | Fase 1 |
| QG-007 | Playtest de 10 min e veredito | Carlos | Gate da Fase 1 |

## Riscos e como evitar
- **Escopo gigante:** fase pequena com gate de diversão; lista de "fora do escopo" no GDD.
- **Dois agentes no mesmo arquivo:** dono por pasta + branch + contratos travados.
- **Save apagado em update:** save versionado com migração e teste antes de cada fase.
- **Jogo bonito mas chato / sistema certo mas feio:** revisão cruzada obrigatória.
- **Monetização agressiva:** regra do GDD — nunca vender poder máximo; preço claro.
- **Cópia do Grounded:** nome, história, arte e mapa próprios; referência é só de gênero.
- **Promessa de dinheiro:** ninguém garante viralizar ou faturar. O plano maximiza chance (gancho, retenção, update, divulgação); o resultado se mede no beta.

## Contingência de tokens/limite (decisão do Carlos, 21/12/2026)
Se um executor acabar os tokens/limite, o projeto não para: **Antigravity fora → Claude assume o visual (guia de estilo + prints aprovados) e o Sephirot assume a programação/sistemas**; Claude fora → Sephirot assume programação e o Antigravity segue no visual; os dois fora → Sephirot segue no caminho crítico. Protocolo completo e economia de tokens em `PROTOCOLO-DIRECAO-E-TOKENS.md` e na skill `quintal_gigante_director`.
- Assume só a tarefa em curso, respeitando o território, os contratos e o critério de aceite dela.
- Registra no relatório o que já estava feito, o que o Sephirot fez e o que falta, para o executor original revisar quando voltar.
- O outro executor continua na tarefa dele normalmente.
- Se os dois acabarem, o Sephirot segue sozinho no caminho crítico (o que destrava a próxima fase) e pausa o resto, avisando o Carlos do estado.
- Nada muda nas regras: sem publicar, sem cobrar, sem mexer na v3 antiga.

## README e painel vivos (pedido do Carlos, 21/12/2026)
A cada tarefa entregue, o Sephirot atualiza `README.md` e o painel HTML: porcentagem de progresso por fase e total, versão do GDD e do jogo, o que foi feito, qual é a próxima coisa e o que se aprendeu (o que pode ser feito, o que travou e por quê). Resumo sempre legível em 10 segundos pelo Carlos.
