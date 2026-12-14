---
title: "Tabela tbl_fct_sell_in: notas fiscais do SAP"
type: fonte
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_in"]
aliases: ["tbl_fct_sell_in", "fato de sell-in", "notas fiscais", "tabela de vendas da VCT"]
origem: codigo
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[sell-in]]", "[[devolucao-negativa]]", "[[conversao-cx9l]]", "[[nf-duplicada]]"]
destilado_de: tbl_fct_sell_in
---

# Tabela tbl_fct_sell_in: notas fiscais do SAP

> **Resposta curta:** `tbl_fct_sell_in` tem **uma linha por item de nota fiscal** (chave `num_nf` + `item_nf`), com o que a VCT faturou aos distribuidores. É particionada por mês (`mes_referencia`); o assistente deve sempre filtrar o mês. Contagem esperada: 8.788 linhas.

Colunas: nota e item, `data_faturamento`, `mes_referencia`, `distribuidor_sk`, `cod_cliente_sap`, `cod_material`, `tipo_doc` (VENDA ou DEVOLUCAO), `is_devolucao`, `qtd_caixas`, `valor_liquido_brl` e `cx9l` (fórmulas em `conversao-cx9l`).

## Exemplo
Uma pergunta que precisa da nota (data exata, qual NF, qual devolução) usa esta tabela. Uma pergunta de total por regional usa `tbl-mart-mensal`.

## Analogia (não-técnica)
É o livro de notas fiscais emitidas: cada linha é uma linha de nota.
