---
title: "Valor líquido em reais e preço por Cx9L"
type: calculo
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_in", "vct_analytics.tbl_mart_mensal"]
aliases: ["valor líquido", "faturamento em reais", "receita", "valor_liquido_brl", "sell_in_valor_brl", "preço por Cx9L", "net sales", "R$"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[sell-in]]", "[[devolucao-negativa]]", "[[conversao-cx9l]]"]
destilado_de: tbl_fct_sell_in
contrato: ["sell_in_valor_brl"]
---

# Valor líquido em reais e preço por Cx9L

> **Resposta curta:** O valor do sell-in é `valor_liquido_brl` (por nota e item, em `tbl_fct_sell_in`) e `sell_in_valor_brl` (por mês, distribuidor e produto, em `tbl_mart_mensal`). Soma-se em qualquer período; a devolução é negativa. Preço por Cx9L = soma do valor / soma do Cx9L (nunca a média da coluna).

## Exemplo
Regional Sul em setembro/2026: R$ 2.034.262,90 para 6.131,0 Cx9L = R$ 331,80 por Cx9L. Outubro/2026 (parcial, até 15/10): R$ 918.134,76 para 2.699,0 Cx9L.

## Analogia (não-técnica)
Para saber o preço médio do quilo da feira, divide-se o total gasto pelo total de quilos. Tirar a média dos preços de cada banca daria um número errado.

TODO: confirmar com a VCT o que o "líquido" do SAP inclui ou exclui (impostos, descontos). Ver TODO.md N-02.
