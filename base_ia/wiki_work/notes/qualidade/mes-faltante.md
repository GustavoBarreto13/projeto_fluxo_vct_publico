---
title: "Distribuidor sem sell-out em um mês"
type: qualidade
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_mart_mensal", "vct_analytics.vw_consulta_b_doh_set_2026"]
aliases: ["mês faltante", "mês sem dado", "MTX-521", "Teta Bebidas Nordeste", "agosto 2026", "dado ausente"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[doh]]", "[[tbl-mart-mensal]]"]
destilado_de: tbl_mart_mensal
---

# Distribuidor sem sell-out em um mês

> **Resposta curta:** O distribuidor **MTX-521** (Teta Bebidas Nordeste) não reportou **agosto/2026**: tem 20 dos 21 meses esperados. Mês sem linha é **dado ausente (nulo)**, não zero. No DOH, o divisor usa só os dias dos meses reportados, e a coluna `leitura` mostra "meses faltantes".

## Exemplo
Se agosto fosse tratado como zero, o DOH do Teta ficaria falsamente alto. Com 2 meses reportados (julho e setembro), os dias considerados são 61 (31 + 30), não 92.

## Analogia (não-técnica)
É um dia sem leitura no hidrômetro: não significa que ninguém usou água, significa que ninguém anotou. A média diária se calcula só com os dias anotados.

TODO: confirmar com a VCT se agosto foi falha de reporte ou se não houve venda. Ver TODO.md E-02.
