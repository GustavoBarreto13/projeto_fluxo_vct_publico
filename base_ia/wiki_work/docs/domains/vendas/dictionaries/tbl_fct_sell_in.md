---
title: "Dicionário: tbl_fct_sell_in"
type: dictionary
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_in"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[vendas-overview]]", "[[fluxo-sell-in]]", "[[tbl_mart_mensal]]"]
destilado_em: ["conversao-cx9l", "sell-in-caixas", "sell-in-cx9l", "valor-liquido", "tbl-fct-sell-in", "devolucao-negativa"]
---

# Dicionário: tbl_fct_sell_in

**Última atualização:** 2026-12-13

> **Resposta curta:** `tbl_fct_sell_in` tem uma linha por item de nota fiscal (8.788 linhas esperadas), particionada por `mes_referencia`. As três medidas são `qtd_caixas`, `valor_liquido_brl` e `cx9l`; todas são fluxo e se somam em qualquer período. **Cada medida tem uma nota própria** (última coluna) que explica a conta com exemplo.

## Como ler a tabela
- **Medida:** número que se soma ou se calcula. Sempre tem uma nota ligada na última coluna.
- **Conceito:** coluna que identifica ou descreve. A nota, quando existe, explica a regra por trás.

## Dicionário de campos
| coluna | o que é | de onde vem | como somar | explicação |
|---|---|---|---|---|
| `num_nf` | número da nota fiscal | SAP | contar distintos | [[sell-in]] |
| `item_nf` | número do item dentro da nota; com `num_nf` identifica a linha | SAP | não somar | [[nf-duplicada]] |
| `data_faturamento` | dia em que a nota foi faturada | SAP | não somar | [[data-de-corte]] |
| `mes_referencia` | primeiro dia do mês da nota (partição) | `data_faturamento` truncada ao mês | não somar | [[data-de-corte]] |
| `distribuidor_sk` | chave do distribuidor; 0 = NÃO MAPEADO | cliente SAP ligado a `tbl_dim_distribuidor` | não somar | [[distribuidor-e-de-para]], [[nao-mapeado]] |
| `cod_cliente_sap` | código do cliente no SAP | SAP | não somar | [[cliente-sem-cadastro]] |
| `cod_material` | código do produto no SAP | SAP | não somar | [[tbl-dim-produto]] |
| `tipo_doc` | VENDA ou DEVOLUCAO | SAP | não somar | [[devolucao-negativa]] |
| `is_devolucao` | verdadeiro quando `tipo_doc` = DEVOLUCAO | derivado de `tipo_doc` | não somar | [[devolucao-negativa]] |
| `qtd_caixas` | **medida:** caixas faturadas; negativa na devolução | SAP | soma | [[sell-in-caixas]] |
| `valor_liquido_brl` | **medida:** valor líquido em reais; negativo na devolução | SAP | soma | [[valor-liquido]] |
| `cx9l` | **medida:** volume em Cx9L | `qtd_caixas` x `cx9l_por_caixa` | soma | [[sell-in-cx9l]] |
| `data_ingestao` | quando o dado chegou ao BigQuery | metadado da carga | não somar | — |
| `data_processamento` | quando a linha foi gerada | hora da geração | não somar | — |

## Regra de ouro de soma
Tudo que é medida aqui é **fluxo** (aconteceu no período). Soma-se entre meses, distribuidores e produtos. Preço por Cx9L = `SUM(valor_liquido_brl)` / `SUM(cx9l)`, nunca a média da coluna.

## Armadilhas
- Somar `qtd_caixas` de produtos diferentes mistura tamanhos de caixa: use `cx9l`.
- Outubro/2026 é parcial (SAP até 15/10).
- Linhas com `distribuidor_sk` = 0 não pertencem a nenhuma regional.
