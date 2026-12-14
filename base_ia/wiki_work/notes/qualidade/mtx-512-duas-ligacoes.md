---
title: "Código MTX-512 ligado a dois clientes no de-para"
type: qualidade
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_dim_distribuidor"]
aliases: ["MTX-512", "código duplicado no de-para", "de-para ambíguo", "Épsilon", "Zeta"]
origem: negocio
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[distribuidor-e-de-para]]", "[[tbl-dim-distribuidor]]"]
destilado_de: tbl_dim_distribuidor
---

# Código MTX-512 ligado a dois clientes no de-para

> **Resposta curta:** O código MTrix **MTX-512** aparece no de-para ligado a **dois clientes**: 100128 (Épsilon Vinhos do Sul) e 100135 (Zeta Atacadista). O Zeta também tem outro código, o MTX-515. Decisão do projeto: **MTX-512 é só do Épsilon**; o Zeta fica só com o MTX-515. Sem essa decisão, o sell-out do MTX-512 seria contado duas vezes.

## Exemplo
Pergunta: "quanto estoque o Épsilon tem do Reservado Malbec?" A resposta usa o MTX-512 (7.862 garrafas em set/2026). Para o Zeta, usa-se o MTX-515.

## Analogia (não-técnica)
É um ramal de telefone anotado na agenda de duas pessoas. Mantém-se o ramal com a pessoa que atende ali e a outra fica com o seu próprio ramal.

## Onde aparece
Regra no cálculo de `tbl_dim_distribuidor` e teste "um para um" do Dataform.
