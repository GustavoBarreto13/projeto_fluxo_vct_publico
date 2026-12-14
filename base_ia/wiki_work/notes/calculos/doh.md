---
title: "DOH: cobertura de estoque em dias"
type: calculo
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.vw_consulta_b_doh_set_2026", "vct_analytics.tbl_mart_mensal", "vct_analytics.tbl_dim_calendario"]
aliases: ["DOH", "days on hand", "cobertura de estoque", "dias de cobertura", "dias de estoque", "estoque em dias", "doh_dias"]
origem: misto
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[estoque-do-distribuidor]]", "[[mes-faltante]]", "[[estoque-nao-soma-entre-meses]]", "[[vw_consulta_b_doh_set_2026]]"]
destilado_de: vw_consulta_b_doh_set_2026
contrato: ["doh"]
---

# DOH: cobertura de estoque em dias

> **Resposta curta:** DOH (days on hand) é por quantos dias o estoque dura no ritmo recente de venda. Fórmula proposta: **estoque em Cx9L do último mês (`estoque_cx9l`) / (soma do `sell_out_cx9l` dos últimos 3 meses / soma dos dias desses meses)**. Na consulta pronta, a janela é julho a setembro de 2026 e o resultado vem em `doh_dias`.

Se o distribuidor não reportou algum dos 3 meses, o divisor usa só os dias dos meses reportados (a coluna `leitura` avisa). Se não vendeu nada, a leitura é "sem giro" e o DOH fica vazio.

## Exemplo
Épsilon Vinhos do Sul x marca Reservado: estoque de set/2026 = 2.102,5 Cx9L; venda de jul a set = 3.923,0 Cx9L em 92 dias (42,64 Cx9L por dia); DOH = 2.102,5 / 42,64 = **49,3 dias**.

## Analogia (não-técnica)
É o tanque de combustível: "se eu continuar rodando como nos últimos 3 meses, o tanque dura 49 dias". Olhar só o último mês seria como estimar o consumo de uma viagem pelo trânsito de um único dia.

## Variações
O DOH de uma regional ou de todos os distribuidores se recalcula com estoque somado / (venda somada / dias). Nunca se faz a média dos DOH das linhas.

TODO: a janela de 3 meses é escolha do projeto, não regra da VCT. Ver TODO.md D-01.
