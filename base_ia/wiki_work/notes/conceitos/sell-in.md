---
title: "Sell-in: o que a VCT fatura para o distribuidor"
type: conceito
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_in", "vct_analytics.tbl_mart_mensal"]
aliases: ["sell-in", "sell in", "compra do distribuidor", "faturamento", "venda da VCT", "sales in", "SAP"]
origem: codigo
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[cx9l]]", "[[sell-out]]", "[[devolucao-negativa]]", "[[tbl-fct-sell-in]]"]
destilado_de: vendas-overview
contrato: ["sell_in_cx9l", "sell_in_valor_brl"]
---

# Sell-in: o que a VCT fatura para o distribuidor

> **Resposta curta:** Sell-in é o que a VCT vende (fatura) para os distribuidores. Vem do SAP, em **caixas**, com uma linha por item de nota fiscal. Em volume, usa-se Cx9L; em dinheiro, o valor líquido em reais.

O sell-in mede a **compra do distribuidor**, não a venda ao consumidor final. Cada linha tem número da nota, item, data de faturamento, cliente, produto, caixas e valor líquido. Devolução também é uma linha, com caixas e valor **negativos**.

## Exemplo
A nota 908251, item 1, de 01/09/2026: cliente 100156 (Iota Comércio), produto MAT3176 (Frontera Cabernet Sauvignon, 12 garrafas de 750 ml), 27 caixas, R$ 6.167,23. Em Cx9L: 27 caixas x 12 garrafas x 750 ml / 9.000 = 27,0 Cx9L.

## Analogia (não-técnica)
É a entrega do caminhão da fábrica no galpão do atacadista. Conta o que entrou no galpão, não o que saiu para as lojas.

## Onde aparece
Colunas `qtd_caixas`, `valor_liquido_brl` e `cx9l` em `tbl_fct_sell_in`; colunas `sell_in_caixas`, `sell_in_valor_brl` e `sell_in_cx9l` em `tbl_mart_mensal`. Dados do SAP vão até 15/10/2026.
