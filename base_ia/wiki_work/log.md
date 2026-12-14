# Log (cronológico, só se acrescenta; nunca se edita o passado)

## [2026-12-13] setup | comercial | Criação da amostra da base de conhecimento
Estrutura criada a partir dos dados do case VCT (dataform/definitions e CSVs de data/raw).
- 3 domínios (vendas, estoque, cadastros), 11 docs, 34 notas, 5 contratos de métrica, 2 consultas certificadas, 1 lista de tabelas permitidas, 1 mapa de semântica de colunas e 1 lista de valores categóricos.
- Números dos exemplos MEDIDOS direto nos CSVs com as mesmas regras da camada de tratamento. Nenhuma consulta foi executada no BigQuery.
- Cobertura de colunas de medida: verificada por `tools/lint_kb.py` (resultado no relatório do lint).
- Pendências abertas em `TODO.md`.
