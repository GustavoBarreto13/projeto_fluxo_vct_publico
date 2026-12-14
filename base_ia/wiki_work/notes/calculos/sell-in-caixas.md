---
title: "Métrica sell_in_caixas e qtd_caixas: caixas faturadas"
type: calculo
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_in", "vct_analytics.tbl_mart_mensal"]
aliases: ["caixas faturadas", "qtd_caixas", "sell_in_caixas", "quantidade de caixas", "cases invoiced", "volume em caixas"]
origem: codigo
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[sell-in-cx9l]]", "[[sell-in]]", "[[devolucao-negativa]]", "[[conversao-cx9l]]"]
destilado_de: tbl_fct_sell_in
---

# Métrica sell_in_caixas e qtd_caixas: caixas faturadas

> **Resposta curta:** `qtd_caixas` (em `tbl_fct_sell_in`) é o número de **caixas físicas** faturadas em um item de nota fiscal, como vem do SAP. `sell_in_caixas` (em `tbl_mart_mensal`) é a **soma** de `qtd_caixas` do mês, por distribuidor e produto. Soma-se em qualquer período; **devolução é negativa**. Não some caixas de produtos diferentes para falar de volume: use Cx9L.

## Exemplo
Nota 908251, item 1: `qtd_caixas` = 27. Devolução da nota 908773: `qtd_caixas` = -8. No total do período, as 12 devoluções somam -382 caixas.

## Analogia (não-técnica)
É contar caixas de papelão no galpão sem olhar o tamanho de cada uma: serve para saber quantas entregas houve, não quanto vinho há dentro.

## Onde aparece
Contrato `sell_in_cx9l` (o volume oficial é em Cx9L, não em caixas).
