# Fontes de dados e camadas no BigQuery

Este documento descreve de onde vêm os dados, como a carga foi feita neste case e como as camadas se organizam. Ele separa o que foi **executado** do que é **proposta**.

A chegada automática dos arquivos e o aviso de erro estão no documento de automação.

## 1. As cinco fontes

| Base | De onde vem | O que cada linha representa | Linhas no case |
|---|---|---|---|
| `sell_in_sap` | SAP: faturamento da VCT ao distribuidor | Um item de nota fiscal | 8.806 |
| `sell_out_mtrix` | MTrix: reporte mensal do distribuidor | Um mês, um distribuidor e um produto (EAN) | 4.314 |
| `clientes_sap` | SAP: cadastro de clientes | Um cliente | 12 |
| `produtos` | SAP: cadastro de materiais | Um produto | 20 |
| `de_para_distribuidor` | Planilha mantida pelo time | Uma ligação entre o código do MTrix e o do SAP | 13 |

O período vai de janeiro de 2025 a outubro de 2026. A extração do SAP foi feita em 15/10/2026.

Duas unidades diferentes chegam juntas: o sell-in vem em **caixas** e o sell-out em **garrafas**. Por isso tudo é convertido para a unidade oficial, a Cx9L (caixa de 9 litros).

## 2. Como foi feito neste case (executado)

1. Os cinco CSVs foram carregados à mão, pelo console do BigQuery, no dataset `vct_raw`. Uma tabela por arquivo, com os nomes `sh_sell_in_sap`, `sh_sell_out_mtrix`, `sh_clientes_sap`, `sh_produtos` e `sh_de_para_distribuidor`.
2. **Todas as colunas entraram como texto.** A detecção automática de tipos foi desligada. Assim a camada bruta é uma cópia fiel do arquivo, e qualquer correção acontece depois, de forma registrada.
3. A carga foi conferida pela contagem de linhas de cada tabela, que deve bater com a coluna "Linhas no case" acima.

## 3. As camadas no BigQuery e o papel do Dataform

O BigQuery guarda as tabelas e faz as contas. O **Dataform** é a ferramenta que define a ordem dos passos: ele sabe qual tabela depende de qual, cria cada uma na ordem certa e roda os testes.

| Dataset | O que contém |
|---|---|
| `vct_raw` | Cópia fiel dos arquivos, tudo como texto |
| `vct_trusted` | Dados tratados: tipos corretos, duplicatas removidas, nomes padronizados |
| `vct_analytics` | Tabelas finais (fatos e dimensões) e as consultas |
| `vct_ops` | Resultado dos testes automáticos |

No projeto Dataform, uma pasta corresponde a cada etapa:
- `sources`: avisa o Dataform que as cinco tabelas do raw já existem.
- `silver`: a camada tratada.
- `gold`: a camada final.
- `analises`: as três consultas pedidas.
- `ops`: os testes.

O fluxo completo foi **executado** no BigQuery. Como plano B, existem scripts equivalentes (`dataform/manual/`) que criam as mesmas tabelas direto no editor do BigQuery.
