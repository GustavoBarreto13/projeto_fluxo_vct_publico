---
title: "EAN do MTrix sem produto cadastrado"
type: qualidade
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_out_estoque"]
aliases: ["EAN desconhecido", "produto sem cadastro", "código de barras sem produto", "quarentena", "tbl_qrt_sell_out_ean_sem_cadastro"]
origem: negocio
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[nao-mapeado]]", "[[tbl-fct-sell-out-estoque]]"]
destilado_de: fluxo-sell-out-estoque
---

# EAN do MTrix sem produto cadastrado

> **Resposta curta:** O EAN **7891234500017** aparece no MTrix, mas não existe no cadastro de produtos. Sem produto não há como converter garrafas em Cx9L. Essas **7 linhas** (distribuidor MTX-500, 3.912 garrafas, de março a setembro/2026) vão para uma **tabela de quarentena** e **não entram em nenhum total**.

A quarentena não é descarte silencioso: a tabela guarda cada linha e o motivo, para o time de BI cobrar o cadastro.

## Exemplo
MTX-500 (Distribuidora Alfa Vinhos) tem 7 linhas com esse EAN. Elas não aparecem em `tbl_fct_sell_out_estoque`; por isso o sell-out total do MTX-500 está subestimado em 3.912 garrafas (326,0 Cx9L, se fossem garrafas de 750 ml).

## Analogia (não-técnica)
É um pacote sem etiqueta chegando na portaria: fica numa prateleira separada até alguém dizer o que é, em vez de ser misturado no estoque.

TODO: descobrir com a VCT qual produto é esse EAN. Ver TODO.md M-03.
