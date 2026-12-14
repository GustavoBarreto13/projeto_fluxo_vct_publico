# AGENTS.md — Manual da base de conhecimento do assistente comercial (amostra do case VCT)

> **Status: AMOSTRA / PROPOSTA.** Esta pasta mostra COMO a base de conhecimento do assistente seria organizada.
> O assistente em si **não existe**. Os números das notas foram **MEDIDOS** nos CSVs do case;
> as consultas certificadas **não foram executadas** no BigQuery (aguardam o Gustavo rodar com limite de bytes).

Este arquivo é o manual de quem mantém esta base (pessoa ou IA). Ele diz a estrutura que deve ser seguida
e as regras que não se quebram. Quando uma regra se mostrar errada, **proponha** a edição; não mude em silêncio.

---

## 1. Propósito: duas camadas para dois leitores

| Camada | Pasta | Leitor | Tamanho | Vai para o assistente? |
|---|---|---|---|---|
| **Docs** | `wiki_work/docs/` | pessoa | livre, longo | **não** |
| **Notas** | `wiki_work/notes/` | assistente (busca) + consulta rápida | ≤ ~800 tokens | **sim** |

- O **doc** conta a história inteira (por que, como, exemplos). A pessoa lê de ponta a ponta.
- A **nota** responde uma pergunta curta sozinha. O assistente recupera pedaços isolados.
- O doc lista `destilado_em`; cada nota aponta `destilado_de`. Só `notes/` é exportado para o assistente.

**Não é busca ingênua.** Não se joga o SQL cru no índice. Cada tabela e cada regra é explicada uma vez, bem,
em linguagem de negócio. A resposta vem de entendimento escrito, não de SQL fatiado.

### O que garante que a conta sai certa (três camadas)
1. **Notas** explicam o conceito (o que é Cx9L, DOH, devolução).
2. **Contratos** (`agent_assets/metric_contracts/`) dizem como cada medida pode ser somada. A nota **persuade**; o contrato **impede**.
3. **Consultas certificadas** (`agent_assets/certified_queries/`) fecham a conta das perguntas que se repetem.
4. **Tabelas permitidas** (`agent_assets/tabelas_permitidas.yaml`) limitam onde o assistente pode ler.

Regra: **todo contrato continua existindo também como nota**. O YAML nunca é a única cópia da regra.

### Fonte de verdade
- **SQL:** `dataform/definitions/` (gold e analises). É lido, nunca alterado por quem escreve notas.
- **Regras de negócio ditadas pelo Gustavo:** marcadas `origem: negocio`.

---

## 2. Regras duras

1. **Nunca inventar.** Suposição vira `TODO:` na página, `status: tem_todo` e um item em `TODO.md`. 10 TODOs valem mais que 1 afirmação errada.
2. **Todo claim rastreia à fonte:** um objeto de `objetos_fonte`, outra página da base ou `origem: negocio`.
3. **Contradição se registra, não se apaga.** Fonte nova que conflita com página existente: registre as duas.
4. **Conceito é um arquivo só.** Se varia, `## Variações` na mesma nota. Área e projeto são metadado, nunca pasta.
5. **Toda nota declara de onde veio:** `destilado_de`, `objetos_fonte` não vazio ou `origem: negocio`. Sem nenhum dos três, é erro.
6. **Listas longas ficam em arquivo de apoio, não em nota.** Aqui: `agent_assets/valores_categoricos.json` (distribuidores, regionais, marcas, produtos). A nota guarda o conceito; o assistente consulta o valor exato lá.
7. **Toda coluna de medida aparece pelo nome, com fórmula, em pelo menos uma nota de `calculos/` ou `regras/`.** Lista de colunas em `fontes/` não conta.
8. **O assistente só lê tabelas de `tabelas_permitidas.yaml`.** Tabela nova só entra com doc, nota, linha em `column_semantics.yaml` e linha na lista.
9. **Nada de nome de projeto, ID de conta ou dado real da empresa** nesta pasta. Os dados são fictícios.

---

## 3. Frontmatter

```yaml
---
title:                # título legível (PT-BR)
type:                 # docs: object | flow | dictionary | overview
                      # notes: conceito | calculo | regra | qualidade | fonte
area:                 # comercial (única área nesta amostra)
projetos: []          # ["vct-brasil"]
datasets: []          # vct_analytics
objetos_fonte: []     # vct_analytics.<objeto> consultado
aliases: []           # só em notas: sinônimos PT + EN + siglas
origem:               # codigo | negocio | misto
status:               # validado | rascunho | tem_todo
ultima_atualizacao:   # YYYY-MM-DD
related: []           # [[wikilinks]]
destilado_em: []      # só em docs
destilado_de:         # só em notas: slug do doc de origem
contrato:             # só em notas: contrato(s) em metric_contracts/ que reforçam a regra (se houver)
---
```

- `aliases` é o campo mais importante para a busca: escreva como a pessoa perguntaria ("estoque", "stock", "cobertura").
- `validado` = decidido e já aplicado no código. `tem_todo` = há suposição a confirmar (com a VCT ou com o Gustavo), sempre com um `TODO:` no texto e um item no `TODO.md`. `tem_todo` **entra** no assistente (a lacuna fica explícita); só `rascunho` ficaria de fora (não há nenhum nesta amostra).
- `ultima_atualizacao` aparece no frontmatter **e** (só nos docs) na linha `**Última atualização:**` abaixo do título. Os dois mudam juntos.

---

## 4. Como escrever uma nota (camada do assistente)

1. **Uma ideia por arquivo.** Alvo: até ~800 tokens. Passou disso, divida.
2. **Resposta primeiro.** O 1º parágrafo é `> **Resposta curta:** ...` e já responde sozinho.
3. **Autossuficiente.** Repita a fórmula na nota. Link `[[...]]` é navegação, nunca pré-requisito.
4. **Sinônimos no texto e no frontmatter**, em português e inglês.
5. **Uma fórmula canônica** e, se variar, `## Variações`.
6. **Sem referência solta:** nada de "como visto acima" ou "essa tabela". Repita o sujeito por extenso.
7. **Exemplo numérico real** (MEDIDO nos dados do case).
8. **`## Analogia (não-técnica)`:** 2 a 4 linhas, do dia a dia, sem SQL nem nome de coluna.

Ordem do corpo: `Resposta curta` → detalhe → `## Exemplo` → `## Analogia (não-técnica)` → `## Variações` → `## Onde aparece` → `TODO:`.

## 5. Como escrever um doc (camada da pessoa)

Para cada decisão não óbvia: (1) o problema, com a alternativa errada e números; (2) o que a solução faz, com um caminho dos dados; (3) o detalhe técnico fino. O leitor deve saber responder "o que aconteceria sem isso?".

---

## 6. Pastas e nomes

```
base_ia/
├── AGENTS.md  (este arquivo)
├── wiki_work/
│   ├── index.md  log.md  TODO.md
│   ├── docs/domains/<dominio>/{overview,flows,objects,dictionaries}/
│   └── notes/{conceitos,calculos,regras,qualidade,fontes}/
├── agent_assets/   tabelas_permitidas.yaml, column_semantics.yaml, metric_contracts/, certified_queries/, valores_categoricos.json
└── tools/lint_kb.py
```

- **Domínios (3):** `vendas` (sell-in), `estoque` (sell-out e estoque), `cadastros` (distribuidor e produto).
- **Slugs de notas em português, kebab-case, sem acento** (`estoque-nao-soma-entre-meses`). Docs de objeto, de tabela e de view usam o nome real do objeto (`tbl_fct_sell_in`); por isso notas e docs nunca colidem.
- `[[wikilinks]]` simples, pelo slug, sem extensão. Todo slug é único.
- Todo doc novo entra no overview do domínio e no `index.md`. Sem página órfã.
- `log.md`: uma entrada por operação, formato `## [AAAA-MM-DD] <op> | <area> | <título>`; nunca se edita o passado.
- `TODO.md`: todo `TODO:` do texto também vira item lá. Quando a pessoa responder, a página é atualizada e o item vai para `respondidas.md` (não se apaga).

## 7. Conferência

```bash
python3 -I base_ia/tools/lint_kb.py
```
Confere: tamanho das notas, frontmatter, rastreio, "Resposta curta" e "Analogia", links, YAML/JSON, e se tabelas e colunas dos contratos existem no código do Dataform.
