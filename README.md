# Fluxo de dados de sell-in, sell-out e estoque

Transforma o sell-in do SAP (em caixas) e o sell-out e estoque do MTrix (em garrafas) numa base única no BigQuery, medida em **Cx9L** (caixa de 9 litros), testada e pronta para o Power BI e para um assistente de IA.

Os dados são fictícios: 12 distribuidores, 20 produtos, de janeiro de 2025 a outubro de 2026.

## Por onde começar

| Quero... | Abra |
|---|---|
| Ver a apresentação | [`slides/apresentacao-vct.pdf`](slides/apresentacao-vct.pdf) (ou o `.pptx`, com as anotações de fala) |
| Entender as fontes e as camadas | [`entrega/01-fontes-e-camadas.md`](entrega/01-fontes-e-camadas.md) |
| Ver as consultas e os resultados | [`entrega/02-consultas.md`](entrega/02-consultas.md) |
| Ver os problemas de qualidade e o tratamento | [`entrega/03-qualidade-dos-dados.md`](entrega/03-qualidade-dos-dados.md) |
| Ver a automação proposta | [`entrega/04-automacao.md`](entrega/04-automacao.md) |
| Ver o plano de 90 dias | [`entrega/06-plano-90-dias.md`](entrega/06-plano-90-dias.md) |
| Ler o SQL das consultas | [`dataform/definitions/analises/`](dataform/definitions/analises/) |
| Saber como a IA foi usada | [`AI_LOG.md`](AI_LOG.md) |

## O que existe e o que é proposta

| Peça | Situação |
|---|---|
| Camadas bruta, tratada e final no BigQuery, construídas pelo Dataform | **Executado** |
| Testes de qualidade (chave única, campos obrigatórios, sinal da devolução) | **Executado** a cada rodada do Dataform |
| As 3 consultas de análise | **Executado**, com conferência automática contra números calculados nos CSVs |
| Consulta extra (b2): cobertura de estoque olhando para o fim do ano | **Escrita, ainda não executada**; números esperados calculados nos CSVs |
| Carga automática dos arquivos e aviso de erro | **Escrito, não implantado** |
| Base de conhecimento para o assistente comercial | **Escrita**; as consultas certificadas não foram executadas |
| Espelho (compara o código do Dataform com o que existe no BigQuery) | **Ilustrativo**, testado só com um exemplo escrito à mão |
| O assistente de IA | **Proposta** |

## Estrutura

```text
.
├── README.md               este arquivo
├── AI_LOG.md               como a IA foi usada: o que pedi, o que aproveitei, o que corrigi
├── (data/raw/)            os 5 CSVs do case: NÃO incluídos nesta versão pública
├── dataform/
│   ├── definitions/
│   │   ├── sources/        declara as 5 tabelas brutas (vct_raw.sh_*)
│   │   ├── silver/         camada tratada (vct_trusted): tipos, duplicatas, padronização
│   │   ├── gold/           camada final (vct_analytics): dimensões, fatos, mart mensal, quarentena
│   │   ├── analises/       as consultas (a), (b) e (c), e a extra (b2), como views
│   │   └── ops/            teste extra (distribuidor um para um)
│   ├── manual/             os mesmos passos em SQL puro, para rodar no editor do BigQuery (gerados, não editar)
│   └── automacao/          carga diária do arquivo para a camada bruta (escrito, não implantado)
├── entrega/                documentos para a VCT, em linguagem de negócio
├── base_ia/                amostra da base de conhecimento do assistente
│   ├── wiki_work/          notas curtas (para o assistente) e documentos longos (para pessoas)
│   ├── agent_assets/       tabelas permitidas, contratos de métrica, consultas certificadas
│   ├── tools/lint_kb.py    verificador da base (tamanho das notas, links, toda métrica com nota)
│   └── espelho/            compara Dataform × BigQuery (ilustrativo)
└── slides/                 apresentação (.pptx e .pdf) e o script que a gera
```

## As camadas

| Dataset no BigQuery | Papel |
|---|---|
| `vct_raw` | Cópia fiel dos 5 arquivos, tudo como texto. Nunca é corrigida |
| `vct_trusted` | Dados tratados: tipos certos, duplicatas fora, nomes padronizados |
| `vct_analytics` | Dimensões (`tbl_dim_*`), fatos (`tbl_fct_*`), mart mensal, quarentena e as consultas (`vw_consulta_*`) |
| `vct_ops` | Resultado dos testes automáticos |

Regra do projeto: **nenhuma linha some em silêncio.** O que sai de um cálculo fica numa tabela própria, contada. Exemplo: 4.314 linhas de sell-out recebidas = 4.307 na tabela final + 7 na quarentena.

## Como reproduzir

### 1. Carregar os dados

No BigQuery, crie os datasets `vct_raw`, `vct_trusted`, `vct_analytics` e `vct_ops`. Carregue cada CSV do case (não incluídos nesta versão pública; ficam em `data/raw/` na cópia de trabalho) como uma tabela em `vct_raw`, **com todas as colunas como texto**:

| Arquivo | Tabela |
|---|---|
| `sell_in_sap.csv` | `vct_raw.sh_sell_in_sap` |
| `sell_out_mtrix.csv` | `vct_raw.sh_sell_out_mtrix` |
| `clientes_sap.csv` | `vct_raw.sh_clientes_sap` |
| `produtos.csv` | `vct_raw.sh_produtos` |
| `de_para_distribuidor.csv` | `vct_raw.sh_de_para_distribuidor` |

Antes de tudo, configure um orçamento com alerta no projeto. Nunca rode uma consulta sem limite de bytes.

### 2. Construir as camadas

**Opção A, Dataform:** aponte um repositório do Dataform para a pasta `dataform/` e execute todas as ações. O Dataform cria as tabelas na ordem certa e roda os testes.

**Opção B, editor do BigQuery:** cole e execute, nesta ordem:
1. `dataform/manual/criar_staging_manual.sql`
2. `dataform/manual/criar_marts_manual.sql`
3. `dataform/manual/criar_analises_manual.sql`
4. (opcional) `dataform/manual/criar_consulta_b2_doh_futuro_manual.sql`, que lê a view da consulta (b)

Cada script termina com uma conferência: no staging, as contagens de linhas ao lado do esperado; nos marts e nas consultas, uma coluna `ok` que deve ser verdadeira em todas as linhas.

### 3. Consultar os resultados

```sql
-- (a) 2026 x 2025 por mês, regional, distribuidor e marca
SELECT * FROM vct_analytics.vw_consulta_a_sell_in_sell_out_2026_x_2025;

-- (b) cobertura de estoque (DOH) em set/2026, por distribuidor e marca
SELECT * FROM vct_analytics.vw_consulta_b_doh_set_2026 ORDER BY doh_dias;

-- (b2) o mesmo DOH, mas com o ritmo de venda esperado para out a dez/2026
SELECT * FROM vct_analytics.vw_consulta_b2_doh_futuro_set_2026 ORDER BY doh_futuro_dias;

-- (c) os 5 maiores crescimentos de estoque em 2026
SELECT * FROM vct_analytics.vw_consulta_c_crescimento_estoque_2026
WHERE ranking <= 5 ORDER BY ranking;
```

O cabeçalho de cada consulta explica a regra, traz um exemplo real e diz onde mexer para os ajustes mais comuns.

## Ferramentas locais (opcional)

Só precisam de Python 3. Nenhuma acessa o BigQuery, salvo quando indicado.

```bash
# confere a base de conhecimento do assistente
python3 -I base_ia/tools/lint_kb.py
```

```bash
# espelho Dataform x BigQuery, offline, com o exemplo escrito à mão
python3 -I base_ia/espelho/main.py --simulado
```

```bash
# espelho contra um BigQuery real (só leitura, com limite de bytes); requer google-cloud-bigquery
python3 base_ia/espelho/main.py --projeto SEU_PROJETO --maximo-bytes 100000000
```

Os slides são gerados por `slides/gerar_slides.js` (Node.js com a biblioteca `pptxgenjs`). Todo número dos slides está escrito nesse script.

## Regras que ainda dependem da VCT

Estas regras foram assumidas, estão escritas no código e mudam os números se forem diferentes:
- Comparar 2026 com 2025 **só de janeiro a setembro**: o SAP vai até 15/10 e o MTrix até setembro.
- **DOH** = estoque de setembro ÷ venda diária de julho a setembro, contando só os meses que o distribuidor reportou.
- **DOH futuro (b2)** = estoque de setembro ÷ venda diária de outubro a dezembro de 2025, corrigida pelo crescimento de 2026 da regional. Supõe que o fim de 2026 repete o formato do fim de 2025.
- O distribuidor MTX-512, ligado a dois clientes, fica com o cliente 100128.
- O cliente 100999, o distribuidor MTX-599 e o código de barras 7891234500017 não têm cadastro: ficam visíveis e marcados, à espera da VCT.
