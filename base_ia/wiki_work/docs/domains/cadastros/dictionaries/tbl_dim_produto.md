---
title: "Dicionário: tbl_dim_produto"
type: dictionary
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_dim_produto"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[cadastros-overview]]", "[[tbl_dim_distribuidor]]"]
destilado_em: ["tbl-dim-produto", "garrafas-por-caixa-ausente", "marca-em-maiusculas"]
---

# Dicionário: tbl_dim_produto

**Última atualização:** 2026-12-13

> **Resposta curta:** `tbl_dim_produto` tem uma linha por produto (20) com marca, cepa, volume e os dois coeficientes que convertem caixas e garrafas em Cx9L. Não tem medidas de negócio; os **coeficientes** são o que dá sentido às medidas em Cx9L das outras tabelas ([[conversao-cx9l]]).

## Dicionário de campos
| coluna | o que é | de onde vem | explicação |
|---|---|---|---|
| `cod_material` | código do produto no SAP | cadastro de produtos | [[tbl-dim-produto]] |
| `ean` | código de barras; liga o sell-out ao produto | cadastro | [[ean-sem-cadastro]] |
| `descricao` | nome completo, com volume e "CXnn" | cadastro | [[garrafas-por-caixa-ausente]] |
| `marca` | marca, com grafia padronizada | cadastro, padronizada | [[marca-em-maiusculas]] |
| `cepa` | uva | cadastro | [[tbl-dim-produto]] |
| `garrafas_por_caixa` | garrafas em cada caixa; se vazio, lido do "CXnn" da descrição | cadastro ou descrição | [[garrafas-por-caixa-ausente]] |
| `garrafas_por_caixa_origem` | de onde veio o número: `cadastro`, `descricao_CX` ou `ausente` | derivado | [[garrafas-por-caixa-ausente]] |
| `volume_ml` | volume de uma garrafa | cadastro | [[cx9l]] |
| `cx9l_por_garrafa` | coeficiente: `volume_ml` / 9.000 | cálculo | [[conversao-cx9l]] |
| `cx9l_por_caixa` | coeficiente: `garrafas_por_caixa` x `volume_ml` / 9.000 | cálculo | [[conversao-cx9l]] |

## Armadilhas
- MAT3187 tem garrafas por caixa vazias no cadastro (lido da descrição, "CX12").
- MAT3033 tinha a marca em maiúsculas (padronizada).
- Os coeficientes nunca podem ser zero ou negativos (teste do Dataform).
