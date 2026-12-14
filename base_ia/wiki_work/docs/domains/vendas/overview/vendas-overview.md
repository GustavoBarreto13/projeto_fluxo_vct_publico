---
title: "Vendas (sell-in): visão geral do domínio"
type: overview
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_in", "vct_analytics.tbl_mart_mensal"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[fluxo-sell-in]]", "[[tbl_fct_sell_in]]", "[[estoque-overview]]", "[[cadastros-overview]]"]
destilado_em: ["cx9l", "sell-in"]
---

# Vendas (sell-in): visão geral do domínio

**Última atualização:** 2026-12-13

> **Resposta curta:** O domínio **vendas** cobre o que a VCT fatura para os distribuidores (sell-in), que vem do SAP em caixas. A tabela final é `tbl_fct_sell_in` (uma linha por item de nota fiscal); o resumo mensal para análise está em `tbl_mart_mensal`.

## Escopo
Entra aqui tudo que nasce no arquivo `sell_in_sap`: notas fiscais, itens, devoluções, valor líquido e volume. Fica **fora**: o que o distribuidor vende ao mercado e o estoque dele (domínio `estoque`) e o cadastro de distribuidores e produtos (domínio `cadastros`).

## Documentos do domínio
| doc | tipo | o que é |
|---|---|---|
| `fluxo-sell-in` | flow | O caminho do arquivo do SAP até `tbl_fct_sell_in`, passo a passo |
| `tbl_fct_sell_in` | dictionary | Cada coluna da tabela, com fórmula e cuidados de soma |

## Conceitos-chave
Sell-in (`[[sell-in]]`), devolução (`[[devolucao-negativa]]`), conversão para Cx9L (`[[conversao-cx9l]]`), valor líquido (`[[valor-liquido]]`), notas repetidas (`[[nf-duplicada]]`).

## Pontas soltas
- O que o "líquido" do SAP inclui (TODO.md N-02).
- Se devolução entra na venda líquida do negócio (TODO.md N-01).
- Se linhas idênticas são erro de extração (TODO.md Q-03).
