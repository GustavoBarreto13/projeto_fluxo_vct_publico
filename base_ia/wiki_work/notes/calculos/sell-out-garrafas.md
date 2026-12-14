---
title: "Métrica sell_out_garrafas e qtd_vendida_garrafas: garrafas vendidas"
type: calculo
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_out_estoque", "vct_analytics.tbl_mart_mensal"]
aliases: ["garrafas vendidas", "qtd_vendida_garrafas", "sell_out_garrafas", "venda em garrafas", "bottles sold", "sell-out em garrafas"]
origem: codigo
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[sell-out-cx9l]]", "[[sell-out]]", "[[mes-faltante]]", "[[conversao-cx9l]]"]
destilado_de: tbl_fct_sell_out_estoque
---

# Métrica sell_out_garrafas e qtd_vendida_garrafas: garrafas vendidas

> **Resposta curta:** `qtd_vendida_garrafas` (em `tbl_fct_sell_out_estoque`) é o número de **garrafas que o distribuidor vendeu no mês**, reportado no MTrix. `sell_out_garrafas` (em `tbl_mart_mensal`) é a soma do mês por distribuidor e produto. Soma-se em qualquer período. Mês sem reporte fica **vazio (nulo)**, não zero.

## Exemplo
Épsilon Vinhos do Sul, Reservado Malbec, setembro/2026: `qtd_vendida_garrafas` = **5.640**.

## Analogia (não-técnica)
É o contador de garrafas que passam no caixa do distribuidor durante o mês. Um mês sem leitura não é um mês de zero vendas, é um mês sem anotação.

## Onde aparece
Contrato `sell_out_cx9l` (em Cx9L, para comparar com o sell-in).
