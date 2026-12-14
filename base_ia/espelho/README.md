# Espelho do Dataform e do BigQuery (ilustrativo)

Mostra como funcionaria um espelho: um script que varre o **Dataform** (o que deveria existir) e o **BigQuery** (o que existe de fato), grava cada objeto em um arquivo e aponta as diferenças.

> **Status: ilustrativo.** Nunca foi executado contra um BigQuery real. O modo `--simulado` roda offline com um exemplo escrito à mão, que tem **4 diferenças plantadas de propósito** (ver `exemplo_bigquery/ddl_exemplo.json`).

## Para que serve

- **Achar o que saiu do trilho:** objeto que o Dataform define e não existe, objeto criado à mão que nenhum arquivo define, tabela sem a partição pedida, view que virou tabela.
- **Dar à IA uma fonte de verdade indexável:** o assistente e as notas da base de conhecimento podem ser conferidos contra os `.sql` do espelho, em vez de contra a memória de alguém.

## Uso rápido

```bash
# Offline, com o exemplo ilustrativo (sem conta, sem rede):
python3 -I base_ia/espelho/main.py --simulado
```

```bash
# De verdade, num BigQuery (precisa de login e de limite de bytes):
pip install google-cloud-bigquery
gcloud auth application-default login
python3 base_ia/espelho/main.py --projeto SEU_PROJETO --maximo-bytes 100000000
```

## O que sai (pasta `base_ia/espelho/saida/`)

```
saida/
├── dataform/<dataset>/<tipo>/<objeto>.sqlx  cópia do .sqlx do projeto (config + SELECT)
├── bigquery/<dataset>/<tipo>/<objeto>.sql   o DDL que o BigQuery devolve
├── RELATORIO.md                             as diferenças, em tabela
└── _manifest.json                           as mesmas contagens, para máquina
```

O lado Dataform sai como **`.sqlx`**, o arquivo original do projeto, para a pessoa abrir e comparar com o DDL ao lado. As tabelas brutas, que o Dataform só declara em um `.js`, saem como um `.sqlx` equivalente (`type: "declaration"`).

A subpasta `<tipo>` (`tables`, `views`...) só organiza o disco. **Ela não existe no BigQuery:** o nome de um objeto tem sempre três partes (`projeto.dataset.objeto`).

## As 6 diferenças que ele procura

| código | significa |
|---|---|
| `SEM_BIGQUERY` | o Dataform define, mas o objeto não existe (o fluxo ainda não rodou?) |
| `SEM_DATAFORM` | existe no BigQuery, mas nenhum arquivo o define (criado à mão ou sobra) |
| `TIPO_DIFERENTE` | Dataform diz tabela e o BigQuery tem view, ou o contrário |
| `PARTICAO` | partição pedida e ausente, ou o contrário |
| `RAW_SEM_TABELA` | tabela bruta declarada, mas inexistente |
| `RAW_NAO_DECLARADA` | tabela bruta existente que o Dataform não declara |

O programa sai com código `1` quando há diferença, para um agendador poder tratar como falha.

## Regras de segurança

- **Só lê.** Nenhum comando escreve no BigQuery.
- **Sempre com limite de bytes** (`--maximo-bytes`, padrão 100 MB). Só consulta `INFORMATION_SCHEMA`, que custa quase nada.
- **O espelho se limpa sozinho,** mas só dentro de `saida/dataform` e `saida/bigquery`, e só se existir o `_manifest.json` do próprio script. Nunca apaga arquivos de outras pastas.
- Nenhum ID de projeto fica gravado no código: ele vem de `--projeto`.

## O que ele não faz (ainda)

- Não lê procedures nem funções (só tabelas e views).
- Não compara as colunas, só tipo e partição. O DDL de colunas do exemplo é simplificado.
- Não enumera os testes automáticos (assertions) que o Dataform gera dentro de `vct_ops`.
- Não foi agendado. Rodaria uma vez por dia, logo depois do fluxo do Dataform.

## Referência

Cada função tem docstring no padrão Google Style. Para gerar a documentação em HTML: `pdoc base_ia/espelho/main.py`.
