---
title: "Tabela tbl_fct_sell_out_estoque: vendas e estoque do distribuidor"
type: fonte
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_out_estoque"]
aliases: ["tbl_fct_sell_out_estoque", "fato de sell-out", "estoque mensal", "tabela do MTrix"]
origem: codigo
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[sell-out]]", "[[estoque-do-distribuidor]]", "[[ean-sem-cadastro]]", "[[mtx-599]]"]
destilado_de: tbl_fct_sell_out_estoque
---

# Tabela tbl_fct_sell_out_estoque: vendas e estoque do distribuidor

> **Resposta curta:** `tbl_fct_sell_out_estoque` tem **uma linha por mês, distribuidor e produto** (chave `ano_mes` + `cod_distribuidor_mtrix` + `cod_material`), com a venda do distribuidor e o estoque final, em garrafas e em Cx9L. É particionada por mês. Contagem esperada: 4.307 linhas (4.314 do arquivo menos 7 em quarentena por EAN sem cadastro).

Colunas: `ano_mes`, `mes_referencia`, `distribuidor_sk`, `cod_distribuidor_mtrix`, `ean`, `cod_material`, `qtd_vendida_garrafas`, `estoque_final_garrafas`, `cx9l_vendido` e `cx9l_estoque`. Último mês: setembro/2026.

## Exemplo
A pergunta "quanto estoque o distribuidor X tem do produto Y?" usa esta tabela (consulta certificada `estoque_distribuidor_produto`), pegando o último mês.

## Analogia (não-técnica)
É a planilha mensal que cada distribuidor manda: o que vendeu no mês e o que sobrou na prateleira.
