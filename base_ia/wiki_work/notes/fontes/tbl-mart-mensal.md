---
title: "Tabela tbl_mart_mensal: sell-in, sell-out e estoque lado a lado"
type: fonte
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_mart_mensal"]
aliases: ["tbl_mart_mensal", "mart mensal", "tabela resumo mensal", "visão mensal"]
origem: codigo
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[conversao-cx9l]]", "[[estoque-nao-soma-entre-meses]]", "[[periodo-comparavel]]", "[[nao-mapeado]]"]
destilado_de: tbl_mart_mensal
---

# Tabela tbl_mart_mensal: sell-in, sell-out e estoque lado a lado

> **Resposta curta:** `tbl_mart_mensal` é a **fonte principal do assistente**: uma linha por **mês, distribuidor e produto** com sell-in (`sell_in_caixas`, `sell_in_cx9l`, `sell_in_valor_brl`), sell-out (`sell_out_garrafas`, `sell_out_cx9l`) e estoque (`estoque_cx9l`), já em Cx9L, mais regional, marca, cepa e indicadores `is_periodo_comparavel` e `is_mes_parcial`. É particionada por mês.

Cuidados: `estoque_cx9l` não se soma entre meses; devolução já está dentro de `sell_in_*`; linhas NÃO MAPEADO (`is_nao_mapeado`) não pertencem a regional alguma.

## Exemplo
"Quanto a regional Sul comprou em setembro/2026?" -> soma de `sell_in_cx9l` com `regional` = 'Sul' e `mes_referencia` = 2026-09-01: 6.131,0 Cx9L.

## Analogia (não-técnica)
É o painel único da cabine do avião: compra, venda e estoque no mesmo lugar, na mesma unidade, para o piloto não precisar abrir três manuais.
