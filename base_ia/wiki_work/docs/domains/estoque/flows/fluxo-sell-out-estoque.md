---
title: "Fluxo do sell-out e estoque: do arquivo do MTrix até a tabela final"
type: flow
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_out_estoque"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[estoque-overview]]", "[[tbl_fct_sell_out_estoque]]", "[[cadastros-overview]]"]
destilado_em: ["ean-sem-cadastro", "mtx-599"]
---

# Fluxo do sell-out e estoque: do arquivo do MTrix até a tabela final

**Última atualização:** 2026-12-13

> **Resposta curta:** O arquivo `sell_out_mtrix.csv` (4.314 linhas) entra como texto na camada `raw`, é tipado e padronizado no `staging`, e vira `tbl_fct_sell_out_estoque` ao juntar com o produto (pelo EAN) e com o distribuidor (pelo código MTrix). Linhas com EAN sem cadastro vão para a quarentena.

## Resumo da cadeia
1. **raw** (`vct_raw.sh_sell_out_mtrix`): cópia fiel, tudo em texto.
2. **staging** (`stg_sell_out`): converte garrafas e estoque para número e `ano_mes` para o 1º dia do mês.
3. **final** (`tbl_fct_sell_out_estoque`): junta com `tbl_dim_produto` pelo EAN (para converter em Cx9L) e com `tbl_dim_distribuidor` pelo código MTrix (para `distribuidor_sk`).
4. **quarentena** (`tbl_qrt_sell_out_ean_sem_cadastro`): as linhas cujo EAN não está no cadastro.
5. **resumo mensal** (`tbl_mart_mensal`).

## Por que cada passo existe (o que aconteceria sem ele)
- **Sem a quarentena:** as 7 linhas do EAN 7891234500017 (3.912 garrafas) sumiriam sem rastro, ou seriam somadas com Cx9L inventado.
- **Sem o de-para válido:** o código MTX-512, ligado a dois clientes, duplicaria o sell-out.
- **Sem `distribuidor_sk` = 0:** as 30 linhas do MTX-599 (10.734 garrafas) ficariam de fora do total geral.

## Caminho dos dados com um caso real
Linha do arquivo: `2026-09`, MTX-512, EAN do Reservado Malbec, 5.640 garrafas vendidas, 7.862 em estoque -> `staging`: números e data de mês -> final: `distribuidor_sk` = 5 (Épsilon), `cod_material` = MAT3055, `cx9l_vendido` = 470,0, `cx9l_estoque` = 655,17.

## Testes automáticos que existem (Dataform)
Chave única `ano_mes` + `cod_distribuidor_mtrix` + `cod_material`; colunas obrigatórias sem vazio.

## Pontas soltas
Ver o overview do domínio.
