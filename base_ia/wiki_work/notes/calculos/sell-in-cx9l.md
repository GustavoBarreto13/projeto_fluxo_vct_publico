---
title: "Métrica sell_in_cx9l e cx9l: sell-in em Cx9L"
type: calculo
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_in", "vct_analytics.tbl_mart_mensal", "vct_analytics.tbl_dim_produto"]
aliases: ["sell-in em Cx9L", "cx9l", "sell_in_cx9l", "volume faturado", "compra em Cx9L", "sell in volume"]
origem: codigo
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[sell-in-caixas]]", "[[conversao-cx9l]]", "[[cx9l]]", "[[devolucao-negativa]]", "[[regional]]"]
destilado_de: tbl_fct_sell_in
contrato: ["sell_in_cx9l"]
---

# Métrica sell_in_cx9l e cx9l: sell-in em Cx9L

> **Resposta curta:** `cx9l` (em `tbl_fct_sell_in`) = `qtd_caixas` x `cx9l_por_caixa` do produto, ou seja, caixas x garrafas por caixa x volume em ml / 9.000. `sell_in_cx9l` (em `tbl_mart_mensal`) é a **soma** de `cx9l` do mês, por distribuidor e produto. Soma-se em qualquer período e entre distribuidores e produtos; devolução é negativa.

## Exemplo
- 27 caixas de MAT3176 (12 x 750 ml): 27 x 1,0 = **27,0 Cx9L**.
- Devolução da nota 908773 (-8 caixas de MAT3165, caixa de 6): -8 x 0,5 = **-4,0 Cx9L**.
- Regional Sul em setembro/2026: `sell_in_cx9l` somado = **6.131,0 Cx9L**.

## Analogia (não-técnica)
É o peso da carga em quilos em vez do número de volumes: um volume pequeno e um grande passam a ser medidos na mesma régua.

## Onde aparece
Contrato `sell_in_cx9l`; consulta certificada `compras_regional_mes`.
