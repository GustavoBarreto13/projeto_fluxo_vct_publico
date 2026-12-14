---
title: "Tabela tbl_dim_distribuidor: cadastro de distribuidores"
type: fonte
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_dim_distribuidor"]
aliases: ["tbl_dim_distribuidor", "dimensão distribuidor", "cadastro de distribuidor", "tabela de regionais"]
origem: codigo
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[distribuidor-e-de-para]]", "[[regional]]", "[[nao-mapeado]]", "[[mtx-512-duas-ligacoes]]"]
destilado_de: tbl_dim_distribuidor
---

# Tabela tbl_dim_distribuidor: cadastro de distribuidores

> **Resposta curta:** `tbl_dim_distribuidor` tem **uma linha por distribuidor** (chave `distribuidor_sk`): nome, regional, códigos SAP e MTrix e a marca `is_nao_mapeado`. São **13 linhas**: 12 distribuidores reais mais a linha especial NÃO MAPEADO (`distribuidor_sk` = 0).

## Exemplo
`distribuidor_sk` 5 = Épsilon Vinhos do Sul, SAP 100128, MTrix MTX-512, regional Sul.

## Analogia (não-técnica)
É a lista telefônica de distribuidores: nome, zona e os dois números pelos quais cada um é conhecido.
