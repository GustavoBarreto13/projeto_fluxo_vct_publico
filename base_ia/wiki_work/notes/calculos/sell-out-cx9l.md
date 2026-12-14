---
title: "Métrica sell_out_cx9l e cx9l_vendido: sell-out em Cx9L"
type: calculo
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_out_estoque", "vct_analytics.tbl_mart_mensal", "vct_analytics.tbl_dim_produto"]
aliases: ["sell-out em Cx9L", "cx9l_vendido", "sell_out_cx9l", "venda do distribuidor em Cx9L", "giro em Cx9L"]
origem: codigo
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[sell-out-garrafas]]", "[[conversao-cx9l]]", "[[doh]]", "[[cx9l]]"]
destilado_de: tbl_fct_sell_out_estoque
contrato: ["sell_out_cx9l"]
---

# Métrica sell_out_cx9l e cx9l_vendido: sell-out em Cx9L

> **Resposta curta:** `cx9l_vendido` (em `tbl_fct_sell_out_estoque`) = `qtd_vendida_garrafas` x `cx9l_por_garrafa` (volume em ml / 9.000). `sell_out_cx9l` (em `tbl_mart_mensal`) é a **soma** de `cx9l_vendido` do mês. Soma-se em qualquer período. É a venda do distribuidor na mesma unidade do sell-in, e a base da venda média diária do DOH.

## Exemplo
5.640 garrafas de 750 ml: 5.640 x 0,083333 = **470,0 Cx9L** (Épsilon, Reservado Malbec, setembro/2026).

## Analogia (não-técnica)
É a saída do galpão contada em litros-padrão, pronta para ser colocada ao lado da entrada (sell-in) sem conversão manual.

## Onde aparece
Contrato `sell_out_cx9l`; `doh` e `crescimento-estoque` usam esta medida.
