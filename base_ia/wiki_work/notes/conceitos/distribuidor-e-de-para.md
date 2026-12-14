---
title: "Distribuidor, código SAP, código MTrix e de-para"
type: conceito
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_dim_distribuidor"]
aliases: ["distribuidor", "de-para", "depara", "cliente SAP", "código MTrix", "distribuidor_sk", "mapeamento de distribuidor"]
origem: codigo
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[nao-mapeado]]", "[[mtx-512-duas-ligacoes]]", "[[regional]]", "[[tbl-dim-distribuidor]]"]
destilado_de: cadastros-overview
---

# Distribuidor, código SAP, código MTrix e de-para

> **Resposta curta:** Cada distribuidor tem **dois códigos**: o do SAP (`cod_cliente_sap`, no sell-in) e o do MTrix (`cod_distribuidor_mtrix`, no sell-out). A tabela **de-para** liga os dois. O projeto cria uma chave própria, `distribuidor_sk`, para juntar sell-in e sell-out do mesmo distribuidor.

São 12 distribuidores no cadastro SAP e 13 linhas no de-para (uma a mais, porque o código MTX-512 aparece ligado a dois clientes). Quando um código não tem ligação confiável, a linha vai para o distribuidor especial **NÃO MAPEADO** (`distribuidor_sk` = 0).

## Exemplo
Épsilon Vinhos do Sul: cliente SAP 100128, código MTrix MTX-512, regional Sul, `distribuidor_sk` = 5.

## Analogia (não-técnica)
É a agenda de contatos em que a mesma pessoa tem dois números de telefone, um do trabalho e um pessoal. O de-para diz quais números são da mesma pessoa.

## Onde aparece
`tbl_dim_distribuidor`; a chave `distribuidor_sk` está em `tbl_fct_sell_in`, `tbl_fct_sell_out_estoque` e `tbl_mart_mensal`.
