---
title: "Cx9L: a caixa de 9 litros, a unidade oficial de volume"
type: conceito
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_dim_produto", "vct_analytics.tbl_mart_mensal"]
aliases: ["Cx9L", "cx9l", "caixa de 9 litros", "caixa equivalente", "9L case", "volume padrão"]
origem: negocio
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[conversao-cx9l]]", "[[sell-in]]", "[[sell-out]]", "[[tbl-dim-produto]]"]
destilado_de: vendas-overview
---

# Cx9L: a caixa de 9 litros, a unidade oficial de volume

> **Resposta curta:** Cx9L é a unidade oficial de volume da VCT: uma caixa de 9 litros. Uma caixa com 12 garrafas de 750 ml tem 9 litros, ou seja, **1 Cx9L**. Para converter: caixas x garrafas por caixa x volume em ml / 9.000.

Com Cx9L, sell-in (caixas), sell-out e estoque (garrafas) falam a mesma língua e podem ser somados e comparados. Garrafa de 750 ml = 0,0833 Cx9L; garrafa de 375 ml = 0,0417 Cx9L.

## Exemplo
Reservado Cabernet Sauvignon 375 ml, caixa de 12: 12 x 375 / 9.000 = 0,5 Cx9L por caixa. Uma caixa de Diablo Dark Red 750 ml com 6 garrafas também vale 0,5 Cx9L.

## Analogia (não-técnica)
É como converter reais, dólares e euros para a mesma moeda antes de somar. Caixas de tamanhos diferentes só se somam depois do "câmbio" para Cx9L.

## Onde aparece
Coeficientes `cx9l_por_garrafa` e `cx9l_por_caixa` em `tbl_dim_produto`. Fórmulas completas: nota de cálculo `conversao-cx9l`.
