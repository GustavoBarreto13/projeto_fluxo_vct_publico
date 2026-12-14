---
title: "Como cada coluna em Cx9L é calculada"
type: calculo
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_in", "vct_analytics.tbl_fct_sell_out_estoque", "vct_analytics.tbl_dim_produto", "vct_analytics.tbl_mart_mensal"]
aliases: ["conversão para Cx9L", "calcular Cx9L", "cx9l", "cx9l_vendido", "cx9l_estoque", "sell_in_cx9l", "sell_out_cx9l", "estoque_cx9l", "caixas para Cx9L", "garrafas para Cx9L"]
origem: codigo
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[cx9l]]", "[[valor-liquido]]", "[[tbl-dim-produto]]"]
destilado_de: tbl_fct_sell_in
contrato: ["sell_in_cx9l", "sell_out_cx9l", "estoque_cx9l"]
---

# Como cada coluna em Cx9L é calculada

> **Resposta curta:** Cx9L = quantidade x volume em litros / 9. No sell-in a quantidade é em **caixas** (multiplica por garrafas por caixa); no sell-out e no estoque é em **garrafas**. Os coeficientes por produto estão em `tbl_dim_produto`: `cx9l_por_caixa` = garrafas_por_caixa x volume_ml / 9.000 e `cx9l_por_garrafa` = volume_ml / 9.000.

Colunas e fórmulas:
- `cx9l` (em `tbl_fct_sell_in`) = `qtd_caixas` x `cx9l_por_caixa`. Devolução fica negativa.
- `cx9l_vendido` (em `tbl_fct_sell_out_estoque`) = `qtd_vendida_garrafas` x `cx9l_por_garrafa`.
- `cx9l_estoque` (em `tbl_fct_sell_out_estoque`) = `estoque_final_garrafas` x `cx9l_por_garrafa`.
- `sell_in_caixas`, `sell_in_cx9l` (em `tbl_mart_mensal`) = soma de `qtd_caixas` e de `cx9l` do mês, por distribuidor e produto.
- `sell_out_garrafas`, `sell_out_cx9l` (em `tbl_mart_mensal`) = soma de `qtd_vendida_garrafas` e de `cx9l_vendido` do mês.
- `estoque_cx9l` (em `tbl_mart_mensal`) = `cx9l_estoque` do mês (foto do fim do mês; não se soma entre meses).

## Exemplo
- Sell-in: 27 caixas de MAT3176 (12 x 750 ml) = 27 x 1,0 = 27,0 Cx9L.
- Estoque: 7.862 garrafas de MAT3055 (750 ml) = 7.862 x 0,083333 = 655,17 Cx9L.
- Garrafa de 375 ml (MAT3099): 0,041667 Cx9L por garrafa; caixa de 12 = 0,5 Cx9L.

## Analogia (não-técnica)
É a conversão de uma cesta de frutas para quilos: laranjas contadas por caixa e maçãs contadas por unidade só se somam depois de virarem a mesma medida.

## Onde aparece
Contratos `sell_in_cx9l`, `sell_out_cx9l` e `estoque_cx9l` em `agent_assets/metric_contracts/`.
