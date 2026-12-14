---
title: "Regional: o grupo geográfico do distribuidor"
type: conceito
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_dim_distribuidor"]
aliases: ["regional", "região", "regional Sul", "SP", "MG", "RJ/ES", "Nordeste", "Centro-Oeste", "region"]
origem: codigo
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[distribuidor-e-de-para]]", "[[nao-mapeado]]", "[[tbl-dim-distribuidor]]"]
destilado_de: cadastros-overview
---

# Regional: o grupo geográfico do distribuidor

> **Resposta curta:** Regional é o grupo geográfico do distribuidor, vindo do cadastro de clientes do SAP. Há seis: SP, MG, RJ/ES, Sul, Nordeste e Centro-Oeste. O distribuidor especial NÃO MAPEADO tem a regional "NÃO MAPEADO" e não pertence a nenhuma delas.

## Exemplo
- Sul: Delta Comercial de Bebidas e Épsilon Vinhos do Sul.
- SP: Distribuidora Alfa Vinhos, Beta Bebidas Ltda e Gama Distribuição.
- MG: Lambda Bebidas e Mi Distribuição Mineira.
- RJ/ES: Zeta Atacadista e Eta Distribuidora.
- Nordeste: Teta Bebidas Nordeste e Iota Comércio.
- Centro-Oeste: Kapa Distribuidora Centro-Oeste.

## Analogia (não-técnica)
É a zona de entrega de uma transportadora: cada distribuidor pertence a uma só zona, e "quanto a zona Sul recebeu" é a soma dos seus distribuidores.

## Onde aparece
Coluna `regional` em `tbl_dim_distribuidor` e `tbl_mart_mensal`. A lista exata de valores está em `agent_assets/valores_categoricos.json`.
