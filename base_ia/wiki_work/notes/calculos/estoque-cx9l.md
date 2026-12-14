---
title: "Métrica estoque_cx9l e cx9l_estoque: estoque em Cx9L"
type: calculo
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_out_estoque", "vct_analytics.tbl_mart_mensal", "vct_analytics.tbl_dim_produto"]
aliases: ["estoque em Cx9L", "cx9l_estoque", "estoque_cx9l", "stock in Cx9L", "estoque do distribuidor em Cx9L"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[estoque-garrafas]]", "[[estoque-nao-soma-entre-meses]]", "[[doh]]", "[[crescimento-estoque]]"]
destilado_de: tbl_fct_sell_out_estoque
contrato: ["estoque_cx9l"]
---

# Métrica estoque_cx9l e cx9l_estoque: estoque em Cx9L

> **Resposta curta:** `cx9l_estoque` (em `tbl_fct_sell_out_estoque`) = `estoque_final_garrafas` x `cx9l_por_garrafa`. `estoque_cx9l` (em `tbl_mart_mensal`) é o `cx9l_estoque` do mês, por distribuidor e produto. É um **saldo**: soma entre distribuidores e produtos do mesmo mês; **entre meses vale o último**. Alimenta o DOH e o crescimento de estoque.

## Exemplo
7.862 garrafas de 750 ml: 7.862 x 0,083333 = **655,17 Cx9L** (Épsilon, Reservado Malbec, setembro/2026).

## Analogia (não-técnica)
É o nível da caixa d'água na última noite do mês, medido em litros-padrão. Nível de ontem e de hoje não se somam.

TODO: depende da confirmação do último dia do mês (TODO.md E-01).
