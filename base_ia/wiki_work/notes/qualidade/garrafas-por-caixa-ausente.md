---
title: "Garrafas por caixa vazias no produto MAT3187"
type: qualidade
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_dim_produto"]
aliases: ["garrafas por caixa", "MAT3187", "Frontera Moscato", "cadastro incompleto", "garrafas_por_caixa_origem"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[conversao-cx9l]]", "[[marca-em-maiusculas]]", "[[tbl-dim-produto]]"]
destilado_de: tbl_dim_produto
---

# Garrafas por caixa vazias no produto MAT3187

> **Resposta curta:** No cadastro, o produto **MAT3187** (Frontera Moscato 750 ml) tem a coluna de garrafas por caixa **vazia**. O tratamento é ler o número do texto da descrição ("CX12" = 12 garrafas) e registrar de onde veio na coluna `garrafas_por_caixa_origem` (valor `descricao_CX`). Sem isso, o Cx9L do produto ficaria vazio.

O impacto é de 428 linhas de sell-in e 16.530 caixas, 2,58% das caixas de venda.

## Exemplo
MAT3187: 12 garrafas x 750 ml / 9.000 = 1,0 Cx9L por caixa.

## Analogia (não-técnica)
É a etiqueta da caixa sem a quantidade escrita; mas o nome do produto diz "caixa de 12". Usa-se o nome como pista e anota-se que foi pista.

TODO: confirmar com a VCT que a caixa do MAT3187 tem mesmo 12 garrafas. Ver TODO.md Q-01.
