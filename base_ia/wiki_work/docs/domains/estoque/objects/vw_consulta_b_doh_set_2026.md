---
title: "Objeto: vw_consulta_b_doh_set_2026 (cobertura de estoque em setembro/2026)"
type: object
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.vw_consulta_b_doh_set_2026", "vct_analytics.tbl_mart_mensal", "vct_analytics.tbl_dim_calendario"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[estoque-overview]]", "[[tbl_mart_mensal]]"]
destilado_em: ["doh"]
---

# Objeto: vw_consulta_b_doh_set_2026 (cobertura de estoque em setembro/2026)

**Última atualização:** 2026-12-13

> **Resposta curta:** A view devolve, por distribuidor e marca, o DOH (dias de cobertura) de setembro/2026: o estoque de setembro dividido pela venda média diária de julho a setembro, usando só os dias dos meses que o distribuidor reportou.

## O que faz
Quatro blocos (CTEs) preparam as peças e um select final monta o resultado:
1. `estoque`: soma `estoque_cx9l` de **setembro/2026 apenas**, por distribuidor e marca.
2. `venda`: soma `sell_out_cx9l` de jul a set/2026.
3. `meses_reportados`: lista os meses em que o distribuidor reportou sell-out.
4. `dias`: soma os dias desses meses (`dias_no_mes` do calendário).
5. Select final: `doh_dias` = estoque / (venda / dias) e a coluna `leitura`.

## Por que é assim (o que aconteceria sem isso)
- **Só setembro no estoque.** Somar jul+ago+set contaria 3 vezes o mesmo estoque (ver `estoque-nao-soma-entre-meses`).
- **3 meses de venda e não 1.** Um mês isolado oscila (promoção, falta de produto). A média de 92 dias é mais estável.
- **Dias dos meses reportados.** Se o MTX-521 não reportou agosto, dividir por 92 dias com 2 meses de venda faria o DOH parecer pela metade do real. Com 61 dias, o divisor acompanha a venda.

## Caminho dos dados (Épsilon x Reservado)
Estoque set/2026 = 2.102,5 Cx9L -> venda jul-set = 3.923,0 Cx9L em 92 dias = 42,64 Cx9L/dia -> DOH = 2.102,5 / 42,64 = **49,3 dias** -> `leitura` = "ok".

## Detalhes não óbvios
- `SAFE_DIVIDE` evita erro de divisão por zero: sem venda, o DOH fica vazio e a leitura é "sem giro".
- A linha do distribuidor NÃO MAPEADO existe, marcada, e deve ficar fora de qualquer ranking.
- A janela jul-set é fixa nesta view; para outro mês, a consulta precisa ser parametrizada (ponta solta).

## Pontas soltas
Janela de 3 meses = escolha do projeto, não da VCT (TODO.md D-01).
