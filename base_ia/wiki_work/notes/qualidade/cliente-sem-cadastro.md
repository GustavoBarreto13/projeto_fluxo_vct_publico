---
title: "Cliente 100999 no SAP sem cadastro"
type: qualidade
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_in", "vct_analytics.tbl_dim_distribuidor"]
aliases: ["cliente desconhecido", "100999", "cliente sem cadastro", "NF sem cliente"]
origem: negocio
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[nao-mapeado]]", "[[tbl-fct-sell-in]]"]
destilado_de: fluxo-sell-in
---

# Cliente 100999 no SAP sem cadastro

> **Resposta curta:** O cliente SAP **100999** aparece em 9 notas de sell-in (395 caixas, R$ 129.047,48, de 13/07 a 25/09/2026), mas **não existe no cadastro de clientes**. Essas linhas ficam com `distribuidor_sk` = 0 (NÃO MAPEADO): contam no total geral da VCT, mas não pertencem a nenhuma regional.

## Exemplo
Pergunta: "quanto a regional Sul comprou em setembro/2026?" Resposta: 6.131,0 Cx9L, **sem** o cliente 100999. Se a pessoa pedir o total geral, ele entra.

## Analogia (não-técnica)
É um cliente que comprou no balcão sem cadastro: a venda existe e o dinheiro entrou, mas não dá para dizer de qual bairro ele é.

TODO: descobrir com a VCT quem é o cliente 100999 e a regional dele. Ver TODO.md M-01.
