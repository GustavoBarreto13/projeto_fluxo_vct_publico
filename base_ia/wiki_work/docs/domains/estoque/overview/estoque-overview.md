---
title: "Estoque e sell-out: visão geral do domínio"
type: overview
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_out_estoque", "vct_analytics.tbl_mart_mensal"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[fluxo-sell-out-estoque]]", "[[tbl_fct_sell_out_estoque]]", "[[tbl_mart_mensal]]", "[[vw_consulta_b_doh_set_2026]]", "[[vendas-overview]]", "[[cadastros-overview]]"]
destilado_em: ["estoque-do-distribuidor", "sell-out", "estoque-nao-soma-entre-meses"]
---

# Estoque e sell-out: visão geral do domínio

**Última atualização:** 2026-12-13

> **Resposta curta:** O domínio **estoque** cobre o que o distribuidor vende ao mercado (sell-out) e o estoque que ele guarda, reportados no MTrix em garrafas, por mês. As tabelas finais são `tbl_fct_sell_out_estoque` e o resumo `tbl_mart_mensal`; o DOH é calculado em `vw_consulta_b_doh_set_2026`.

## Escopo
Entra aqui tudo que nasce em `sell_out_mtrix`: venda mensal, estoque final, DOH e crescimento de estoque. Fica **fora**: faturamento da VCT (domínio `vendas`) e cadastros (domínio `cadastros`).

## Documentos do domínio
| doc | tipo | o que é |
|---|---|---|
| `fluxo-sell-out-estoque` | flow | O caminho do arquivo do MTrix até a tabela final |
| `tbl_fct_sell_out_estoque` | dictionary | Colunas da tabela de venda e estoque do distribuidor |
| `tbl_mart_mensal` | dictionary | Colunas do resumo mensal e regras de soma |
| `vw_consulta_b_doh_set_2026` | object | Como o DOH é calculado, CTE por CTE |

## Conceitos-chave
Sell-out (`[[sell-out]]`), estoque (`[[estoque-do-distribuidor]]`), regra de soma (`[[estoque-nao-soma-entre-meses]]`), DOH (`[[doh]]`), crescimento (`[[crescimento-estoque]]`), data de corte (`[[data-de-corte]]`), período comparável (`[[periodo-comparavel]]`).

## Pontas soltas
- Se o MTrix reporta o estoque do último dia do mês (TODO.md E-01).
- Janela de 3 meses do DOH (TODO.md D-01) e critério do crescimento (TODO.md C-01).
- Mês faltante do MTX-521 (TODO.md E-02).
