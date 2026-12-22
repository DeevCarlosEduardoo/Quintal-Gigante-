---
tipo: bug
status: aberto
atualizado: 2026-12-22
tags: [quintal-gigante, bug]
---

# Sprites dos itens fracas

- **Status:** aberto
- **Quando:** Playtest do Carlos, 22/12/2026. Antes: sprites pareciam ícones do Windows.
- **Assunto:** [[HUD e sprites]]

## Causa
Hotbar usa modelinho 3D em ViewportFrame; sprite de verdade exige upload na conta do Carlos e asset ID.

## Correção / como não repetir
Passada 4: subir sprites, pegar IDs, trocar ícones. Nunca prometer sprite no jogo sem ID.
