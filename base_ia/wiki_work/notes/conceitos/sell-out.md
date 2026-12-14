---
title: "Sell-out: o que o distribuidor vende ao mercado"
type: conceito
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_out_estoque", "vct_analytics.tbl_mart_mensal"]
aliases: ["sell-out", "sell out", "venda do distribuidor", "giro", "saída", "MTrix", "sales out"]
origem: codigo
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[sell-in]]", "[[estoque-do-distribuidor]]", "[[cx9l]]", "[[tbl-fct-sell-out-estoque]]"]
destilado_de: estoque-overview
contrato: ["sell_out_cx9l"]
---

# Sell-out: o que o distribuidor vende ao mercado

> **Resposta curta:** Sell-out é o que o distribuidor vende para o varejo. Vem do MTrix (a plataforma onde os distribuidores reportam), em **garrafas**, uma linha por mês, distribuidor e EAN (código de barras do produto), junto com o estoque final do mês.

Como o sell-in vem em caixas e o sell-out em garrafas, os dois só se comparam depois de convertidos para Cx9L. O MTrix chega mensalmente; o último mês disponível é **setembro/2026**.

## Exemplo
O distribuidor Épsilon Vinhos do Sul (código MTX-512) vendeu 5.640 garrafas do Reservado Malbec 750 ml em setembro/2026. Em Cx9L: 5.640 x 750 / 9.000 = 470,0.

## Analogia (não-técnica)
É a saída do galpão do atacadista para os mercados e restaurantes. Mostra se o vinho que entrou realmente está girando.

## Onde aparece
Colunas `qtd_vendida_garrafas` e `cx9l_vendido` em `tbl_fct_sell_out_estoque`; `sell_out_garrafas` e `sell_out_cx9l` em `tbl_mart_mensal`.
