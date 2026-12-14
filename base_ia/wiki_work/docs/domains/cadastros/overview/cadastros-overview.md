---
title: "Cadastros: visão geral do domínio"
type: overview
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_dim_distribuidor", "vct_analytics.tbl_dim_produto"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[tbl_dim_distribuidor]]", "[[tbl_dim_produto]]", "[[vendas-overview]]", "[[estoque-overview]]"]
destilado_em: ["distribuidor-e-de-para", "regional", "nao-mapeado"]
---

# Cadastros: visão geral do domínio

**Última atualização:** 2026-12-13

> **Resposta curta:** O domínio **cadastros** guarda as "agendas" do negócio: quem são os distribuidores (e como se ligam os códigos do SAP e do MTrix) e quais são os produtos (e como convertê-los em Cx9L). Sem ele, sell-in e sell-out não se juntam nem se comparam.

## Escopo
Tabelas `tbl_dim_distribuidor`, `tbl_dim_produto` e `tbl_dim_calendario`. Fora: os fatos de venda e estoque.

## Documentos do domínio
| doc | tipo | o que é |
|---|---|---|
| `tbl_dim_distribuidor` | dictionary | Distribuidor, regional, de-para e a linha NÃO MAPEADO; inclui a seção do calendário |
| `tbl_dim_produto` | dictionary | Produto, marca, cepa e coeficientes de Cx9L |

## Conceitos-chave
Distribuidor e de-para (`[[distribuidor-e-de-para]]`), regional (`[[regional]]`), NÃO MAPEADO (`[[nao-mapeado]]`), Cx9L (`[[cx9l]]`), cadastro incompleto (`[[garrafas-por-caixa-ausente]]`).

## Pontas soltas
Quem é o cliente 100999 e o código MTX-599 (TODO.md M-01, M-02); qual a grafia oficial das marcas (TODO.md Q-02).
