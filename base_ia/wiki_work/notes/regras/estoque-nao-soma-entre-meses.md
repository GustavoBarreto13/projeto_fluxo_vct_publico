---
title: "Estoque não se soma entre meses"
type: regra
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_mart_mensal", "vct_analytics.tbl_fct_sell_out_estoque"]
aliases: ["somar estoque", "estoque do trimestre", "estoque acumulado", "estoque médio", "estoque do período", "ULTIMO_MES"]
origem: misto
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[estoque-do-distribuidor]]", "[[doh]]"]
destilado_de: estoque-overview
contrato: ["estoque_cx9l"]
---

# Estoque não se soma entre meses

> **Resposta curta:** O estoque (`estoque_cx9l`, `cx9l_estoque`, `estoque_final_garrafas`) é uma foto do fim do mês. Pode-se somar **entre distribuidores e produtos do mesmo mês**, mas **entre meses vale só o último mês do período**. Somar meses conta a mesma garrafa várias vezes.

Para "estoque do terceiro trimestre", use setembro. Para "como o estoque mudou", compare dois meses (veja `crescimento-estoque`). Para "quantos dias dura", use o DOH.

## Exemplo
Épsilon x Reservado Malbec: 6.530 (jul), 7.310 (ago) e 7.862 (set) garrafas. Resposta certa para "estoque do trimestre": 7.862 garrafas (set/2026). Somar daria 21.702, quase o triplo.

## Analogia (não-técnica)
É o saldo da conta corrente: o saldo de hoje não é a soma dos saldos de cada dia do mês. Já o total gasto no mês (venda) é a soma dos gastos diários.

## Onde aparece
Contrato `estoque_cx9l` e `column_semantics.yaml` (agregação `ULTIMO_MES`). O contrato impede a soma em código; esta nota explica o porquê.

TODO: a regra supõe que o MTrix reporta o estoque do último dia do mês. Ver TODO.md E-01.
