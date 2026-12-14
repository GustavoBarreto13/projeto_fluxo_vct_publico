---
title: "Crescimento do estoque: onde o estoque mais cresceu em 2026"
type: calculo
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.vw_consulta_c_crescimento_estoque_2026", "vct_analytics.tbl_mart_mensal"]
aliases: ["crescimento de estoque", "variação de estoque", "estoque cresceu", "comprou mais do que vendeu", "resíduo", "sell-in menos sell-out"]
origem: misto
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[estoque-do-distribuidor]]", "[[nao-mapeado]]", "[[periodo-comparavel]]"]
destilado_de: tbl_mart_mensal
---

# Crescimento do estoque: onde o estoque mais cresceu em 2026

> **Resposta curta:** O crescimento do estoque é o **estoque de setembro/2026 menos o estoque de dezembro/2025** (`variacao_estoque_cx9l`), por distribuidor e marca, em Cx9L. O ranking ordena do maior para o menor. Ficam fora do ranking o distribuidor NÃO MAPEADO e quem não reportou estoque nos dois meses.

Para explicar a variação, a consulta traz também o **fluxo** do período (sell-in menos sell-out de janeiro a setembro/2026, `fluxo_cx9l`) e o **resíduo** (variação menos fluxo, `residuo_cx9l`). Resíduo diferente de zero indica diferença entre o que a VCT diz que entregou e o que o distribuidor diz que vendeu e guardou.

## Exemplo
Épsilon Vinhos do Sul x Reservado: estoque de 2.280,42 Cx9L em dez/2025 e 2.102,50 em set/2026. Variação = **-177,92 Cx9L** (o estoque caiu).

## Analogia (não-técnica)
É o nível da caixa d'água: o que entrou menos o que saiu explica quase toda a mudança de nível; o que sobra sem explicação é vazamento (o resíduo).

TODO: o critério "variação absoluta em Cx9L" (e não percentual) é escolha do projeto. Ver TODO.md C-01.
