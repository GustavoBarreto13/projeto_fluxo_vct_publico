---
title: "Data de corte: SAP até 15/10/2026 e MTrix até setembro/2026"
type: regra
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_dim_calendario", "vct_analytics.tbl_mart_mensal"]
aliases: ["último dado", "até quando tem dado", "data de corte", "dados atualizados até", "mês parcial", "este mês", "is_mes_parcial", "hoje"]
origem: negocio
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[periodo-comparavel]]", "[[sell-in]]", "[[sell-out]]"]
destilado_de: tbl_mart_mensal
---

# Data de corte: SAP até 15/10/2026 e MTrix até setembro/2026

> **Resposta curta:** O SAP (sell-in) vai até **15/10/2026** (data da extração) e o MTrix (sell-out e estoque) vai até **setembro/2026**. Portanto **outubro/2026 é mês parcial** no sell-in (`is_mes_parcial` = verdadeiro) e **não existe** no sell-out nem no estoque. "Este mês" deve ser lido como o mês da última nota do SAP, **com aviso** da data de corte.

## Exemplo
Regional Sul: 6.131,0 Cx9L em setembro/2026 (mês completo) e 2.699,0 Cx9L em outubro/2026 (só até 15/10). Os dois números não são comparáveis diretamente.

## Analogia (não-técnica)
É a foto tirada no meio da festa: mostra os convidados que já chegaram, não os que ainda vão chegar. Não dá para dizer que a festa foi pior que a da semana passada.

## Onde aparece
Coluna `is_mes_parcial` em `tbl_dim_calendario` e `tbl_mart_mensal`; regras de resposta dos contratos `sell_in_cx9l` e `estoque_cx9l`.
