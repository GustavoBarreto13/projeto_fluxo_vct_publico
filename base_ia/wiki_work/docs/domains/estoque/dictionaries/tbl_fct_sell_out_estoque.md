---
title: "Dicionário: tbl_fct_sell_out_estoque"
type: dictionary
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_out_estoque"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[estoque-overview]]", "[[fluxo-sell-out-estoque]]", "[[tbl_mart_mensal]]"]
destilado_em: ["estoque-cx9l", "estoque-garrafas", "sell-out-cx9l", "sell-out-garrafas", "tbl-fct-sell-out-estoque"]
---

# Dicionário: tbl_fct_sell_out_estoque

**Última atualização:** 2026-12-13

> **Resposta curta:** `tbl_fct_sell_out_estoque` tem uma linha por mês, distribuidor e produto (4.307 linhas esperadas). A **venda** (`qtd_vendida_garrafas`, `cx9l_vendido`) é fluxo e soma sempre; o **estoque** (`estoque_final_garrafas`, `cx9l_estoque`) é saldo e **só soma entre distribuidores e produtos do mesmo mês**. Cada medida tem nota própria.

## Dicionário de campos
| coluna | o que é | de onde vem | como somar | explicação |
|---|---|---|---|---|
| `ano_mes` | mês no formato AAAA-MM | MTrix | não somar | [[data-de-corte]] |
| `mes_referencia` | primeiro dia do mês (partição) | `ano_mes` convertido em data | não somar | [[data-de-corte]] |
| `distribuidor_sk` | chave do distribuidor; 0 = NÃO MAPEADO | código MTrix ligado ao de-para | não somar | [[distribuidor-e-de-para]], [[mtx-599]] |
| `cod_distribuidor_mtrix` | código do distribuidor no MTrix | MTrix | não somar | [[mtx-512-duas-ligacoes]] |
| `ean` | código de barras do produto | MTrix | não somar | [[ean-sem-cadastro]] |
| `cod_material` | código do produto no SAP | cadastro, pelo EAN | não somar | [[tbl-dim-produto]] |
| `qtd_vendida_garrafas` | **medida:** garrafas vendidas no mês | MTrix | soma | [[sell-out-garrafas]] |
| `estoque_final_garrafas` | **medida:** garrafas em estoque no fim do mês | MTrix | **último mês** | [[estoque-garrafas]] |
| `cx9l_vendido` | **medida:** venda em Cx9L | `qtd_vendida_garrafas` x `cx9l_por_garrafa` | soma | [[sell-out-cx9l]] |
| `cx9l_estoque` | **medida:** estoque em Cx9L | `estoque_final_garrafas` x `cx9l_por_garrafa` | **último mês** | [[estoque-cx9l]] |
| `data_ingestao`, `data_processamento` | datas de controle | carga e geração | não somar | — |

## Regra de ouro de soma
Venda = fluxo (soma sempre). Estoque = saldo (último mês). Misturar as duas regras é o erro mais caro desta base: veja [[estoque-nao-soma-entre-meses]].

## Armadilhas
- MTX-521 não tem agosto/2026: o mês fica ausente (nulo), não zero ([[mes-faltante]]).
- Não há outubro/2026: o MTrix termina em setembro.
- 7 linhas de EAN sem cadastro ficam na quarentena e não aparecem aqui.
