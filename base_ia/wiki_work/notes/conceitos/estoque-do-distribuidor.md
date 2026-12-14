---
title: "Estoque do distribuidor"
type: conceito
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_out_estoque", "vct_analytics.tbl_mart_mensal"]
aliases: ["estoque", "stock", "inventário do distribuidor", "quanto tem em estoque", "estoque final", "estoque_final_garrafas"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[estoque-nao-soma-entre-meses]]", "[[doh]]", "[[cx9l]]", "[[tbl-fct-sell-out-estoque]]"]
destilado_de: estoque-overview
contrato: ["estoque_cx9l"]
---

# Estoque do distribuidor

> **Resposta curta:** O estoque do distribuidor é a quantidade de garrafas que ele diz ter no **fim do mês**, reportada no MTrix (coluna `estoque_final_garrafas`). Em Cx9L é `cx9l_estoque` (garrafas x ml / 9.000). Vale uma foto por mês: **não se soma entre meses**.

## Exemplo
Épsilon Vinhos do Sul, produto Reservado Malbec: 6.530 garrafas em julho/2026, 7.310 em agosto e 7.862 em setembro. O estoque atual é 7.862 garrafas = 655,17 Cx9L. A soma dos três meses (21.702) está errada.

## Analogia (não-técnica)
É a foto da prateleira na última noite do mês. A foto de setembro substitui a de agosto; ninguém soma fotos.

## Onde aparece
`estoque_final_garrafas` e `cx9l_estoque` em `tbl_fct_sell_out_estoque`; `estoque_cx9l` em `tbl_mart_mensal`. Último mês disponível: setembro/2026.

TODO: confirmar com a VCT se o MTrix reporta o estoque do **último dia** do mês (suposição atual). Ver TODO.md E-01.
