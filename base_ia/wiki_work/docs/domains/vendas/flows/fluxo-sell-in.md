---
title: "Fluxo do sell-in: do arquivo do SAP até a tabela final"
type: flow
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_fct_sell_in"]
origem: codigo
status: tem_todo
ultima_atualizacao: 2026-12-13
related: ["[[vendas-overview]]", "[[tbl_fct_sell_in]]", "[[cadastros-overview]]"]
destilado_em: ["cliente-sem-cadastro", "nf-duplicada"]
---

# Fluxo do sell-in: do arquivo do SAP até a tabela final

**Última atualização:** 2026-12-13

> **Resposta curta:** O arquivo `sell_in_sap.csv` (8.806 linhas) entra como texto na camada `raw`, passa por limpeza e remoção de linhas repetidas na camada `staging` (8.788 linhas) e vira `tbl_fct_sell_in` na camada final, com o Cx9L calculado e o distribuidor ligado por `distribuidor_sk`.

## Resumo da cadeia
1. **raw** (`vct_raw.sh_sell_in_sap`): cópia fiel do arquivo, tudo em texto. Nada é corrigido aqui.
2. **staging** (`vct_trusted`): `stg_sell_in_numerada` numera as repetições; `stg_sell_in` mantém só a 1ª e converte os tipos; `stg_sell_in_duplicatas_removidas` guarda as 18 removidas.
3. **final** (`vct_analytics.tbl_fct_sell_in`): junta com o cadastro de produto (para `cx9l`) e com o de distribuidor (para `distribuidor_sk`).
4. **resumo mensal** (`tbl_mart_mensal`): soma por mês, distribuidor e produto.

## Por que cada passo existe (o que aconteceria sem ele)
- **Sem remover as repetidas:** a nota 904091 item 1 (6 caixas, R$ 1.312,60) seria contada duas vezes. São 18 casos.
- **Sem o sinal da devolução:** as 12 devoluções (-382 caixas) somariam como venda.
- **Sem juntar com o cadastro de distribuidor:** o cliente SAP 100999 (sem cadastro) sumiria dos totais, em vez de ir para NÃO MAPEADO.

## Caminho dos dados com um caso real
Linha do arquivo: nota 908773, item 1, DEVOLUCAO, 02/08/2025, cliente 100121, MAT3165, -8 caixas, -R$ 1.647,49 -> `raw`: tudo texto -> `staging`: `qtd_caixas` = -8, `is_devolucao` = verdadeiro -> final: `cx9l` = -8 x 6 x 750 / 9.000 = -4,0, `distribuidor_sk` = 4 (Delta Comercial de Bebidas).

## Testes automáticos que existem (Dataform)
Chave única `num_nf` + `item_nf`; colunas obrigatórias sem vazio; venda com caixas e `cx9l` positivos e devolução com negativos.

## Pontas soltas
Ver o overview do domínio. Os arquivos de código estão em `dataform/definitions/silver/` e `gold/`.
