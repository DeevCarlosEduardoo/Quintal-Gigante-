---
tipo: bug
status: corrigido
atualizado: 2026-12-22
tags: [quintal-gigante, bug]
---

# Inventário não salvava

- **Status:** corrigido
- **Quando:** Check-up 22/12: Inv_* fora do save.
- **Assunto:** [[Save e inventário]]

## Causa
Save guardava ferramentas/armaduras, não o inventário.

## Correção / como não repetir
QG-025: save v7 persiste inventário e desgaste, com migração e proteção contra sobrescrever save bom.
