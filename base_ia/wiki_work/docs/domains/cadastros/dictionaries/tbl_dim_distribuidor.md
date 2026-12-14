---
title: "Dicionário: tbl_dim_distribuidor (e tbl_dim_calendario)"
type: dictionary
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_dim_distribuidor", "vct_analytics.tbl_dim_calendario"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[cadastros-overview]]", "[[tbl_dim_produto]]", "[[tbl_mart_mensal]]"]
destilado_em: ["tbl-dim-distribuidor", "mtx-512-duas-ligacoes"]
---

# Dicionário: tbl_dim_distribuidor (e tbl_dim_calendario)

**Última atualização:** 2026-12-13

> **Resposta curta:** `tbl_dim_distribuidor` tem uma linha por distribuidor (13: 12 reais + NÃO MAPEADO) e liga os códigos do SAP e do MTrix por `distribuidor_sk`. Um código só vira distribuidor real se o de-para for confiável. Esta tabela **não tem medidas**: é só descrição.

## Dicionário de campos
| coluna | o que é | de onde vem | explicação |
|---|---|---|---|
| `distribuidor_sk` | chave criada pelo projeto, em ordem do código SAP; 0 = NÃO MAPEADO | geração | [[distribuidor-e-de-para]] |
| `cod_cliente_sap` | código do cliente no SAP | cadastro de clientes | [[cliente-sem-cadastro]] |
| `cod_distribuidor_mtrix` | código do distribuidor no MTrix | de-para (só ligações confiáveis) | [[mtx-512-duas-ligacoes]] |
| `nome_distribuidor` | razão social | cadastro de clientes | [[distribuidor-e-de-para]] |
| `regional` | SP, MG, RJ/ES, Sul, Nordeste, Centro-Oeste ou NÃO MAPEADO | cadastro de clientes | [[regional]] |
| `canal` | tipo de cliente (todos "Distribuidor") | cadastro de clientes | [[regional]] |
| `is_nao_mapeado` | verdadeiro só na linha 0 | geração | [[nao-mapeado]] |

## Regra do de-para confiável
Uma ligação é aceita se o código MTrix aponta para **um só** cliente **ou** o cliente tem **um só** código. O MTX-512 aponta para dois clientes (100128 e 100135) e o 100135 também tem o MTX-515: a ligação MTX-512 -> 100135 é descartada e o Zeta fica com o MTX-515.

## Seção: tbl_dim_calendario
Uma linha por dia, de 2025-01-01 a 2026-12-31. Sem medidas.
| coluna | o que é | explicação |
|---|---|---|
| `data`, `ano`, `mes`, `ano_mes`, `mes_referencia` | o dia e seus agrupamentos | [[data-de-corte]] |
| `dias_no_mes` | quantos dias tem o mês | [[doh]] |
| `is_periodo_comparavel` | verdadeiro de janeiro a setembro | [[periodo-comparavel]] |
| `is_mes_parcial` | verdadeiro em outubro/2026 | [[data-de-corte]] |

## Armadilhas
O distribuidor NÃO MAPEADO existe de propósito: é melhor ver o volume sem dono do que perdê-lo.
