# Protocolo de direção e economia de tokens — Quintal Gigante
**Diretor:** Sephirot · **Decisão do Carlos:** 21/12/2026 — comandos diretos, gastar pouco token

## Como os dois agentes trabalham melhor juntos
1. **Ordem curta do diretor** (máx. ~120 palavras): ID, objetivo, arquivos permitidos, critério de aceite, o que não fazer. Exemplo:
   `QG-003 Antigravity: greybox da Grama Alta em src/world/. Aceite: spawn, grama gigante, chinelo, lata, luz do dia, anda no Studio sem erro. Não mexer em server/data. Relatório 8 linhas + 2 prints.`
2. **Memória compartilhada em arquivo, não em conversa:** `docs/STATE.md` (onde estamos), `docs/TASKS.md` (quadro), `docs/CONTRACTS.md` (tomadas entre sistemas), `docs/DECISIONS.md` (decisões fechadas). Agente lê STATE + tarefa + seção indicada do GDD. Nunca relê tudo.
3. **Uma tarefa, uma branch, um relatório curto:** feito, teste, falta, risco. Print só quando visual.
4. **Esforço certo para o tamanho:** modelo/esforço econômico na tarefa comum; esforço alto só em arquitetura, bug difícil ou visual-chave (thumbnail, HUD, boss).
5. **Regra das 2 tentativas:** travou duas vezes, para e reporta o bloqueio exato. Improviso gasta token e cria retrabalho.
6. **Revisão por diff:** diretor olha `git diff --stat` primeiro e só abre arquivo suspeito. Revisão cruzada só no ponto de contato entre os dois.
7. **Pergunta agrupada:** dúvidas juntadas numa mensagem só ao diretor.
8. **Skill criada:** `quintal_gigante_director` guarda este protocolo para toda sessão futura começar já sabendo as regras, sem gastar token reexplicando.

## Se acabar o token/limite
| Quem acabou | Quem assume o quê |
|---|---|
| **Antigravity** (o Carlos acha que acaba primeiro) | **Claude vai para o visual**, seguindo guia de estilo e prints aprovados; **Sephirot fica com a programação/sistemas** |
| Claude | Sephirot assume programação/sistemas; Antigravity segue no visual |
| Os dois | Sephirot segue sozinho no caminho crítico e avisa o Carlos |

Toda troca registra handoff em `docs/STATE.md`: o que estava feito, quem assumiu, o que falta. Quem voltar, revisa o trecho do substituto antes de continuar.

## O que o diretor protege
Escopo congelado por fase, gate de playtest do Carlos, nada publicado/cobrado sem ele, v3 antiga intocada e orçamento de token: se uma tarefa está gastando demais para o valor que entrega, o diretor corta, simplifica ou assume pessoalmente.
