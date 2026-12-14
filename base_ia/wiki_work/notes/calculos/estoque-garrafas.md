---
title: "Métrica estoque_final_garrafas: estoque em garrafas"
type: calculo
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_out_estoque"]
aliases: ["estoque em garrafas", "estoque_final_garrafas", "estoque final", "stock in bottles", "saldo de garrafas"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[estoque-cx9l]]", "[[estoque-nao-soma-entre-meses]]", "[[estoque-do-distribuidor]]"]
destilado_de: tbl_fct_sell_out_estoque
contrato: ["estoque_cx9l"]
---

# Métrica estoque_final_garrafas: estoque em garrafas

> **Resposta curta:** `estoque_final_garrafas` (em `tbl_fct_sell_out_estoque`) é o número de garrafas em estoque no distribuidor **no fim do mês**, como reportado no MTrix. É um **saldo**: soma só entre distribuidores e produtos do **mesmo mês**; entre meses vale o último.

## Exemplo
Épsilon, Reservado Malbec: **7.862** garrafas em setembro/2026 (6.530 em julho e 7.310 em agosto). Resposta para "estoque atual": 7.862.

## Analogia (não-técnica)
É o saldo da conta no último dia do mês, não a soma dos saldos de cada dia.

TODO: confirmar com a VCT que o MTrix reporta o saldo do último dia do mês. Ver TODO.md E-01.
