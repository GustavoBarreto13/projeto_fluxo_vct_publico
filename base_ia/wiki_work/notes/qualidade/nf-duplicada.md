---
title: "Notas fiscais repetidas no SAP"
type: qualidade
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_in"]
aliases: ["duplicata", "linha duplicada", "nota repetida", "NF duplicada", "duplicate invoice", "dedup"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[devolucao-negativa]]", "[[tbl-fct-sell-in]]"]
destilado_de: fluxo-sell-in
---

# Notas fiscais repetidas no SAP

> **Resposta curta:** O arquivo do SAP traz **18 linhas repetidas** (mesma nota, mesmo item e todos os campos idênticos). O tratamento é manter **uma** e descartar as outras, registrando as removidas em uma tabela de apoio. Sem isso, o sell-in dessas linhas seria contado duas vezes.

Ao final, `tbl_fct_sell_in` tem 8.788 linhas (8.806 do arquivo menos 18).

## Exemplo
Nota 904091, item 1, de 15/10/2025: cliente 100177, MAT3176, 6 caixas, R$ 1.312,60. A linha aparece duas vezes, idêntica. Fica uma.

## Analogia (não-técnica)
É a fotocópia da mesma nota grampeada duas vezes no processo. Contar as duas pagaria a conta em dobro.

TODO: confirmar com a VCT que linhas idênticas são erro de extração, e não duas vendas iguais. Ver TODO.md Q-03.
