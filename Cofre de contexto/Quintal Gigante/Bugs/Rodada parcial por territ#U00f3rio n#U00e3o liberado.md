---
tipo: bug
status: corrigido
atualizado: 2026-12-22
tags: [quintal-gigante, bug]
---

# Rodada parcial por território não liberado

- **Status:** corrigido
- **Quando:** QG-023 só fez criaturas, sem props/luz/partículas.
- **Assunto:** [[Agentes e tokens]]

## Causa
Ordem não liberou as pastas necessárias e o Claude parou parcial.

## Correção / como não repetir
Toda ordem libera explicitamente as pastas que a tarefa precisa.
