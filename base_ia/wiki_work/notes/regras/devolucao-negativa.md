---
title: "Devolução entra negativa nas vendas líquidas"
type: regra
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_in"]
aliases: ["devolução", "devolucao", "return", "estorno", "nota de devolução", "tipo_doc DEVOLUCAO", "vendas líquidas", "is_devolucao"]
origem: misto
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[sell-in]]", "[[valor-liquido]]", "[[tbl-fct-sell-in]]"]
destilado_de: tbl_fct_sell_in
contrato: ["sell_in_cx9l", "sell_in_valor_brl"]
---

# Devolução entra negativa nas vendas líquidas

> **Resposta curta:** No SAP, devolução é uma linha com `tipo_doc` = DEVOLUCAO e **caixas e valor negativos**. A regra proposta é mantê-la na soma: o sell-in é de **vendas líquidas** (vendas menos devoluções). Cada devolução fica marcada com `is_devolucao` e `cx9l` negativo.

São 12 devoluções no período: -382 caixas e -R$ 113.371,97 no total.

## Exemplo
Nota 908773, item 1, de 02/08/2025: cliente 100121 (Delta Comercial de Bebidas), MAT3165 (Trivento Reserve White Malbec, caixa de 6), -8 caixas e -R$ 1.647,49. Em Cx9L: -8 x 6 x 750 / 9.000 = **-4,0 Cx9L**.

## Analogia (não-técnica)
É o estorno no extrato do cartão: a compra continua listada, e o estorno aparece como valor negativo. O gasto real é a soma dos dois.

TODO: confirmar com a VCT se "sell-in" do negócio é líquido de devoluções (suposição atual). Ver TODO.md N-01.
