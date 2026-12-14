---
title: "Tabela tbl_dim_produto: cadastro de produtos"
type: fonte
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_dim_produto"]
aliases: ["tbl_dim_produto", "dimensão produto", "cadastro de produtos", "tabela de marcas e cepas"]
origem: codigo
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[cx9l]]", "[[conversao-cx9l]]", "[[garrafas-por-caixa-ausente]]", "[[marca-em-maiusculas]]"]
destilado_de: tbl_dim_produto
---

# Tabela tbl_dim_produto: cadastro de produtos

> **Resposta curta:** `tbl_dim_produto` tem **uma linha por produto** (chave `cod_material`): EAN, descrição, marca, cepa, garrafas por caixa, volume em ml e os coeficientes `cx9l_por_garrafa` e `cx9l_por_caixa`. São **20 produtos** e **8 marcas**.

## Exemplo
MAT3055: Reservado Malbec 750 ml, caixa de 12, `cx9l_por_garrafa` = 0,083333 e `cx9l_por_caixa` = 1,0.

## Analogia (não-técnica)
É o catálogo de produtos, com a "tabela de conversão de medidas" de cada um.
