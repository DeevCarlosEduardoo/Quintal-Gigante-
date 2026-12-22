---
tipo: bug
status: corrigido
atualizado: 2026-12-22
tags: [quintal-gigante, bug]
---

# Placa quadrada sem sentido no mapa

- **Status:** corrigido
- **Quando:** 21/12: placa laranja gigante na Calçada Quente, coisas quadradas sem sentido.
- **Assunto:** [[Mapa e biomas]]

## Causa
Props sem leitura de objeto real.

## Correção / como não repetir
Tudo na tela lê como objeto de quintal em escala gigante; auditar props a cada passada de mapa.
