---
title: "Marca escrita de duas formas no cadastro"
type: qualidade
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_dim_produto"]
aliases: ["marca", "MAT3033", "CASILLERO DEL DIABLO", "Casillero del Diablo", "grafia da marca", "marca duplicada"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[garrafas-por-caixa-ausente]]", "[[tbl-dim-produto]]"]
destilado_de: tbl_dim_produto
---

# Marca escrita de duas formas no cadastro

> **Resposta curta:** O produto **MAT3033** está com a marca em maiúsculas ("CASILLERO DEL DIABLO"); os outros produtos da mesma marca estão como "Casillero del Diablo". Se nada fosse feito, um relatório por marca teria **duas linhas** para a mesma marca. O tratamento padroniza para a grafia mista. São 8 marcas no total.

## Exemplo
Pergunta: "quanto a marca Casillero del Diablo vendeu?" Deve incluir MAT3000, MAT3011, MAT3022, MAT3033 e MAT3044. O assistente usa a grafia da lista de `valores_categoricos.json`.

## Analogia (não-técnica)
É o mesmo cliente cadastrado como "JOÃO SILVA" e "João Silva": o sistema acha que são duas pessoas até alguém padronizar.

TODO: confirmar com a VCT qual grafia é a oficial. Ver TODO.md Q-02.
