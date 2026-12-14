---
title: "Dicionário: tbl_mart_mensal"
type: dictionary
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_mart_mensal"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[estoque-overview]]", "[[tbl_fct_sell_in]]", "[[tbl_fct_sell_out_estoque]]"]
destilado_em: ["crescimento-estoque", "tbl-mart-mensal", "mes-faltante", "data-de-corte", "periodo-comparavel"]
---

# Dicionário: tbl_mart_mensal

**Última atualização:** 2026-12-13

> **Resposta curta:** `tbl_mart_mensal` tem uma linha por **mês, distribuidor e produto**, juntando sell-in, sell-out e estoque em uma só linha, com regional, marca e indicadores de período. É a tabela que o assistente consulta primeiro. As 6 medidas têm nota própria; **só `estoque_cx9l` é saldo**.

## Dicionário de campos
| coluna | o que é | de onde vem | como somar | explicação |
|---|---|---|---|---|
| `mes_referencia`, `ano_mes`, `ano`, `mes` | o mês da linha, em quatro formatos | `tbl_dim_calendario` | não somar | [[data-de-corte]] |
| `is_periodo_comparavel` | verdadeiro de janeiro a setembro | calendário | não somar | [[periodo-comparavel]] |
| `is_mes_parcial` | verdadeiro em outubro/2026 | calendário | não somar | [[data-de-corte]] |
| `distribuidor_sk`, `cod_cliente_sap`, `nome_distribuidor` | quem é o distribuidor | `tbl_dim_distribuidor` | não somar | [[distribuidor-e-de-para]] |
| `regional` | grupo geográfico do distribuidor | `tbl_dim_distribuidor` | não somar | [[regional]] |
| `is_nao_mapeado` | verdadeiro para a linha sem distribuidor conhecido | `tbl_dim_distribuidor` | não somar | [[nao-mapeado]] |
| `cod_material`, `marca`, `cepa` | qual é o produto | `tbl_dim_produto` | não somar | [[marca-em-maiusculas]] |
| `sell_in_caixas` | **medida:** caixas faturadas no mês | soma de `qtd_caixas` | soma | [[sell-in-caixas]] |
| `sell_in_cx9l` | **medida:** sell-in em Cx9L | soma de `cx9l` | soma | [[sell-in-cx9l]] |
| `sell_in_valor_brl` | **medida:** valor líquido faturado | soma de `valor_liquido_brl` | soma | [[valor-liquido]] |
| `sell_out_garrafas` | **medida:** garrafas vendidas pelo distribuidor | soma de `qtd_vendida_garrafas` | soma | [[sell-out-garrafas]] |
| `sell_out_cx9l` | **medida:** sell-out em Cx9L | soma de `cx9l_vendido` | soma | [[sell-out-cx9l]] |
| `estoque_cx9l` | **medida:** estoque em Cx9L no fim do mês | soma de `cx9l_estoque` | **último mês** | [[estoque-cx9l]] |
| `data_ingestao`, `data_processamento` | datas de controle | carga e geração | não somar | — |

## Dimensão x medida
| dimensão | sell-in e sell-out | estoque |
|---|---|---|
| mês | soma | último mês |
| distribuidor ou regional | soma | soma (no mesmo mês) |
| produto ou marca | soma | soma (no mesmo mês) |

## Métricas calculadas que não são colunas
O **DOH** e o **crescimento de estoque** não estão nesta tabela; saem das views de consulta: [[doh]] e [[crescimento-estoque]].

## Armadilhas
- Mês, distribuidor e produto sem sell-in ou sem sell-out ficam com valor **nulo** (a tabela une os dois lados).
- Linhas com `is_nao_mapeado` não entram em regional nem em ranking.
