---
title: "Período comparável: 2026 contra 2025 só de janeiro a setembro"
type: regra
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_dim_calendario", "vct_analytics.tbl_mart_mensal", "vct_analytics.vw_consulta_a_sell_in_sell_out_2026_x_2025"]
aliases: ["2026 x 2025", "ano contra ano", "comparação anual", "year over year", "YoY", "período comparável", "is_periodo_comparavel"]
origem: misto
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[data-de-corte]]", "[[sell-in]]", "[[sell-out]]"]
destilado_de: tbl_mart_mensal
---

# Período comparável: 2026 contra 2025 só de janeiro a setembro

> **Resposta curta:** Para comparar 2026 com 2025, use só os meses de **janeiro a setembro** (coluna `is_periodo_comparavel` = verdadeiro). Os dados vão de janeiro/2025 a outubro/2026, mas outubro/2026 está incompleto: o SAP vai só até 15/10 e o MTrix só até setembro. Comparar outubro/2026 com outubro/2025 inteiro faria 2026 parecer pior do que é.

## Exemplo
A consulta `vw_consulta_a_sell_in_sell_out_2026_x_2025` traz, por mês, regional, distribuidor e marca, o sell-in e o sell-out de 2026 e de 2025 e a variação percentual, apenas de jan a set.

## Analogia (não-técnica)
É comparar uma maratona inteira com uma corrida que foi interrompida no km 30. Só os primeiros 30 km são comparáveis.

TODO: confirmar com a VCT o corte "jan-set" (e não "jan-out" parcial). Ver TODO.md P-01.
