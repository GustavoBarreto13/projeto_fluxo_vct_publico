"""Espelho ilustrativo: varre o Dataform e o BigQuery, grava cada objeto em um arquivo e compara os dois lados.

IDEIA (em uma frase): o Dataform diz o que DEVERIA existir; o BigQuery diz o que EXISTE de fato.
O espelho coloca os dois lado a lado (o .sqlx de um lado, o DDL .sql do outro) e aponta as diferenças.

STATUS: ILUSTRATIVO. Foi escrito para mostrar como funcionaria. Não foi executado contra um BigQuery real.
O modo `--simulado` roda tudo offline, com um exemplo feito à mão (pasta exemplo_bigquery/).

Uso:
    # Offline, com o exemplo ilustrativo (não precisa de conta nem de rede):
    python3 -I base_ia/espelho/main.py --simulado

    # De verdade (precisa de `pip install google-cloud-bigquery` e de login: gcloud auth application-default login):
    python3 base_ia/espelho/main.py --projeto SEU_PROJETO --maximo-bytes 100000000

Saída (pasta base_ia/espelho/saida/):
    dataform/<dataset>/<tipo>/<objeto>.sqlx  cópia do arquivo .sqlx do projeto (config + SELECT)
    bigquery/<dataset>/<tipo>/<objeto>.sql   o DDL que o BigQuery devolve (INFORMATION_SCHEMA)
    RELATORIO.md                             as diferenças entre os dois lados
    _manifest.json                           contagens, para ler por máquina

Código de saída: 0 = os dois lados batem; 1 = há diferenças.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from pathlib import Path

# --- Constantes -------------------------------------------------------------------------------------
BR_TZ = timezone(timedelta(hours=-3))                       # horário de Brasília (sem horário de verão)
RAIZ = Path(__file__).resolve().parent                      # pasta base_ia/espelho/
PROJETO = RAIZ.parent.parent                                # raiz do projeto (onde está a pasta dataform/)
PASTA_DATAFORM = PROJETO / "dataform" / "definitions"       # onde estão os .sqlx e o .js do projeto
PASTA_SAIDA = RAIZ / "saida"                                # onde os arquivos espelhados são gravados
ARQUIVO_EXEMPLO = RAIZ / "exemplo_bigquery" / "ddl_exemplo.json"   # DDL de mentira, para o modo simulado
DATASETS_PADRAO = ["vct_raw", "vct_trusted", "vct_analytics", "vct_ops"]   # os 4 datasets do case
DATASET_ASSERTIONS = "vct_ops"       # onde o Dataform grava as views dos testes (workflow_settings.yaml)
DATASETS_GERIDOS = {"vct_trusted", "vct_analytics"}   # datasets que SÓ o Dataform deveria preencher

# Tipo do BigQuery (coluna table_type do INFORMATION_SCHEMA) -> nome usado aqui.
TIPO_BQ = {"BASE TABLE": "table", "VIEW": "view", "MATERIALIZED VIEW": "materialized_view",
           "EXTERNAL": "external", "SNAPSHOT": "snapshot", "CLONE": "table"}
# Tipo -> subpasta da saída. A subpasta só organiza o disco; NÃO existe no BigQuery.
PASTA_DO_TIPO = {"table": "tables", "view": "views", "assertion": "assertions", "declaration": "declaracoes",
                 "materialized_view": "materialized_views", "external": "external_tables", "snapshot": "snapshots"}


@dataclass
class Objeto:
    """Um objeto (tabela, view, declaração ou teste) visto por um dos lados.

    Attributes:
        origem: "dataform" ou "bigquery".
        dataset: dataset onde o objeto mora.
        nome: nome do objeto, sem o dataset.
        tipo: table, view, assertion, declaration, materialized_view, external ou snapshot.
        texto: o arquivo .sqlx inteiro (Dataform) ou o DDL (BigQuery).
        particionado: se o objeto é particionado (None quando não dá para saber).
        fonte: de onde veio (arquivo .sqlx ou tabela do INFORMATION_SCHEMA).
    """

    origem: str
    dataset: str
    nome: str
    tipo: str
    texto: str
    particionado: bool | None
    fonte: str


@dataclass
class Divergencia:
    """Uma diferença encontrada entre o Dataform e o BigQuery.

    Attributes:
        codigo: categoria curta da diferença (ex.: SEM_BIGQUERY).
        objeto: dataset.nome do objeto afetado.
        detalhe: explicação em português simples.
    """

    codigo: str
    objeto: str
    detalhe: str


def extensao(o: Objeto) -> str:
    """Escolher a extensão do arquivo espelhado.

    Args:
        o: objeto que será gravado.

    Returns:
        ".sqlx" para o lado Dataform (cópia do arquivo do projeto) e ".sql" para o DDL do BigQuery.
    """
    return ".sqlx" if o.origem == "dataform" else ".sql"


def agora() -> str:
    """Devolver a data e hora de Brasília como texto.

    Returns:
        Texto no formato AAAA-MM-DD HH:MM:SS.
    """
    return datetime.now(BR_TZ).strftime("%Y-%m-%d %H:%M:%S")


# =====================================================================================================
# LADO 1: DATAFORM (lê os arquivos do projeto no disco; não precisa de internet)
# =====================================================================================================
def ler_dataform(pasta: Path) -> list[Objeto]:
    """Varrer a pasta definitions/ e listar os objetos que o Dataform criaria.

    Lê os .sqlx (tabelas, views e testes) e o .js que declara as tabelas brutas (vct_raw).
    Não roda nada: só lê o texto e extrai o bloco `config { ... }` de cada arquivo.

    Args:
        pasta: caminho da pasta dataform/definitions.

    Returns:
        Lista de objetos na visão do Dataform.
    """
    objetos: list[Objeto] = []

    for arquivo in sorted(pasta.rglob("*.sqlx")):
        texto = arquivo.read_text(encoding="utf-8")
        # O bloco config começa com "config {" e termina no primeiro "}" encostado na margem esquerda.
        achou = re.search(r"^config \{.*?^\}", texto, re.S | re.M)
        config = achou.group(0) if achou else ""
        tipo = (re.search(r'type:\s*"(\w+)"', config) or [None, "table"])[1]
        # Teste (assertion) não declara dataset: o Dataform usa o dataset de testes do workflow_settings.
        dataset = DATASET_ASSERTIONS if tipo == "assertion" else (re.search(r'schema:\s*"(\w+)"', config) or [None, "?"])[1]
        objetos.append(Objeto("dataform", dataset, arquivo.stem, tipo, texto,
                              "partitionBy" in config, str(arquivo.relative_to(PROJETO))))

    # As tabelas brutas não são criadas pelo Dataform: ele só DECLARA que elas existem (arquivo .js).
    for arquivo in sorted(pasta.rglob("*.js")):
        texto = arquivo.read_text(encoding="utf-8")
        schema = re.search(r'schema:\s*"(\w+)"', texto)
        if schema:
            # dict.fromkeys tira repetições (o nome também aparece citado em comentários do .js)
            for nome in dict.fromkeys(re.findall(r'"(sh_\w+)"', texto)):
                declaracao = f'config {{\n  type: "declaration",\n  schema: "{schema.group(1)}",\n  name: "{nome}"\n}}'
                objetos.append(Objeto("dataform", schema.group(1), nome, "declaration",
                                      f"-- Equivalente em .sqlx da declaração feita em {arquivo.name}.\n"
                                      f"-- O Dataform não cria esta tabela: só avisa que ela existe.\n{declaracao}", None,
                                      str(arquivo.relative_to(PROJETO))))
    return objetos


# =====================================================================================================
# LADO 2: BIGQUERY (consulta o INFORMATION_SCHEMA; ou lê um exemplo no modo simulado)
# =====================================================================================================
def _objeto_bigquery(dataset: str, nome: str, table_type: str, ddl: str, fonte: str) -> Objeto:
    """Montar um Objeto do lado BigQuery a partir de uma linha do INFORMATION_SCHEMA.

    Args:
        dataset: dataset do objeto.
        nome: nome da tabela ou view.
        table_type: tipo como o BigQuery informa (BASE TABLE, VIEW...).
        ddl: texto CREATE ... devolvido pelo BigQuery.
        fonte: descrição de onde a linha veio.

    Returns:
        O objeto, com `particionado` calculado procurando PARTITION BY no DDL.
    """
    return Objeto("bigquery", dataset, nome, TIPO_BQ.get(table_type, "table"), ddl,
                  "PARTITION BY" in ddl.upper(), fonte)


def ler_bigquery(projeto: str, datasets: list[str], maximo_bytes: int) -> list[Objeto]:
    """Perguntar ao BigQuery quais objetos existem de verdade e qual é o DDL de cada um.

    Usa só INFORMATION_SCHEMA.TABLES (metadado, custo desprezível) e SEMPRE com limite de bytes,
    para uma consulta errada nunca gerar cobrança grande. Só lê; nunca escreve.

    Args:
        projeto: ID do projeto do BigQuery.
        datasets: datasets a varrer.
        maximo_bytes: teto de bytes cobrados por consulta (maximum_bytes_billed).

    Returns:
        Lista de objetos na visão do BigQuery.
    """
    from google.cloud import bigquery  # importado aqui para o modo simulado funcionar sem a biblioteca

    cliente = bigquery.Client(project=projeto)
    config = bigquery.QueryJobConfig(maximum_bytes_billed=maximo_bytes)
    objetos: list[Objeto] = []
    for dataset in datasets:
        local = cliente.get_dataset(f"{projeto}.{dataset}").location   # cada dataset tem a sua região
        consulta = f"SELECT table_name, table_type, ddl FROM `{projeto}.{dataset}.INFORMATION_SCHEMA.TABLES`"
        for linha in cliente.query(consulta, job_config=config, location=local).result():
            objetos.append(_objeto_bigquery(dataset, linha.table_name, linha.table_type, linha.ddl or "",
                                            f"{dataset}.INFORMATION_SCHEMA.TABLES"))
    return objetos


def ler_bigquery_simulado(arquivo: Path) -> list[Objeto]:
    """Ler o exemplo ilustrativo (DDL escrito à mão) em vez de consultar o BigQuery.

    Args:
        arquivo: JSON com a lista de objetos de mentira.

    Returns:
        Lista de objetos, no mesmo formato de `ler_bigquery`.
    """
    dados = json.loads(arquivo.read_text(encoding="utf-8"))
    return [_objeto_bigquery(o["dataset"], o["nome"], o["table_type"], o["ddl"], f"exemplo: {arquivo.name}")
            for o in dados["objetos"]]


# =====================================================================================================
# COMPARAÇÃO
# =====================================================================================================
def comparar(dataform: list[Objeto], bigquery: list[Objeto]) -> list[Divergencia]:
    """Comparar o que o Dataform define com o que existe no BigQuery.

    Verificações:
      SEM_BIGQUERY   o Dataform define o objeto, mas ele não existe (o fluxo ainda não rodou?).
      SEM_DATAFORM   o objeto existe num dataset gerido pelo Dataform, mas nenhum arquivo o define
                     (foi criado à mão ou sobrou de uma versão antiga).
      TIPO_DIFERENTE o Dataform diz tabela e o BigQuery tem view (ou o contrário).
      PARTICAO       o Dataform pede partição e o objeto existe sem ela (ou o contrário).
      RAW_SEM_TABELA o Dataform declara uma tabela bruta que não existe.
      RAW_NAO_DECLARADA existe tabela bruta que o Dataform não declara.

    Args:
        dataform: objetos vistos pelo Dataform.
        bigquery: objetos vistos pelo BigQuery.

    Returns:
        Lista de diferenças (vazia quando os dois lados batem).
    """
    achados: list[Divergencia] = []
    no_bq = {(o.dataset, o.nome): o for o in bigquery}
    no_df = {(o.dataset, o.nome): o for o in dataform}

    for (dataset, nome), d in no_df.items():
        rotulo = f"{dataset}.{nome}"
        if d.tipo == "assertion":
            continue   # as views dos testes têm nomes gerados pelo Dataform; não são comparadas aqui
        b = no_bq.get((dataset, nome))
        if b is None:
            codigo = "RAW_SEM_TABELA" if d.tipo == "declaration" else "SEM_BIGQUERY"
            achados.append(Divergencia(codigo, rotulo, "O Dataform espera este objeto, mas ele não existe no BigQuery."))
            continue
        if d.tipo in ("table", "view") and b.tipo != d.tipo:
            achados.append(Divergencia("TIPO_DIFERENTE", rotulo, f"Dataform: {d.tipo}. BigQuery: {b.tipo}."))
        if d.particionado is not None and b.particionado is not None and d.particionado != b.particionado:
            achados.append(Divergencia("PARTICAO", rotulo, f"Dataform {'pede' if d.particionado else 'não pede'} partição; "
                                       f"o BigQuery {'tem' if b.particionado else 'não tem'}."))

    for (dataset, nome), b in no_bq.items():
        if (dataset, nome) in no_df:
            continue
        rotulo = f"{dataset}.{nome}"
        if dataset in DATASETS_GERIDOS:
            achados.append(Divergencia("SEM_DATAFORM", rotulo, "Existe no BigQuery, mas nenhum arquivo do Dataform o define."))
        elif dataset == "vct_raw":
            achados.append(Divergencia("RAW_NAO_DECLARADA", rotulo, "Tabela bruta que o Dataform não declara."))
    return sorted(achados, key=lambda a: (a.codigo, a.objeto))


# =====================================================================================================
# GRAVAÇÃO
# =====================================================================================================
def cabecalho(o: Objeto) -> str:
    """Montar o cabeçalho de comentário que abre cada arquivo espelhado.

    Args:
        o: objeto que será gravado.

    Returns:
        Linhas de comentário SQL (cada uma começa com "--").
    """
    return (f"-- Objeto: {o.dataset}.{o.nome}\n-- Tipo: {o.tipo}\n-- Origem: {o.origem} ({o.fonte})\n"
            f"-- Espelho gerado em: {agora()}\n-- NÃO EDITAR: este arquivo é sobrescrito a cada rodada.\n\n")


def gravar(objetos: list[Objeto], pasta_saida: Path) -> int:
    """Gravar cada objeto em saida/<origem>/<dataset>/<tipo>/<objeto>.sqlx (Dataform) ou .sql (BigQuery) e limpar o que sobrou.

    A limpeza apaga só arquivos .sql ANTIGOS desta mesma pasta de saída que não foram regravados
    agora (objeto removido dos dois lados). Só acontece se a pasta tiver o _manifest.json deste
    script, para nunca apagar arquivos de outra coisa.

    Args:
        objetos: objetos de um ou dos dois lados.
        pasta_saida: pasta espelho/saida.

    Returns:
        Quantos arquivos foram gravados.
    """
    # Só olha as pastas das origens que estão sendo gravadas agora (dataform e/ou bigquery): assim, gravar o
    # lado do BigQuery nunca apaga os arquivos que o lado do Dataform acabou de gravar.
    origens = {o.origem for o in objetos}
    antes: set[Path] = set()
    if (pasta_saida / "_manifest.json").exists():
        for origem in origens:
            antes |= {f for f in (pasta_saida / origem).rglob("*") if f.suffix in (".sql", ".sqlx")}
    gravados: set[Path] = set()
    for o in objetos:
        destino = pasta_saida / o.origem / o.dataset / PASTA_DO_TIPO.get(o.tipo, "outros") / f"{o.nome}{extensao(o)}"
        destino.parent.mkdir(parents=True, exist_ok=True)
        destino.write_text(cabecalho(o) + o.texto.rstrip() + "\n", encoding="utf-8")
        gravados.add(destino)
    for velho in antes - gravados:   # espelho auto-limpante: sumiu na origem, some do espelho
        velho.unlink()
    return len(gravados)


def escrever_relatorio(pasta_saida: Path, dataform: list[Objeto], bigquery: list[Objeto],
                       achados: list[Divergencia], simulado: bool) -> None:
    """Gravar RELATORIO.md (para pessoas) e _manifest.json (para máquinas).

    Args:
        pasta_saida: pasta espelho/saida.
        dataform: objetos do lado Dataform.
        bigquery: objetos do lado BigQuery.
        achados: diferenças encontradas.
        simulado: True quando o lado BigQuery veio do exemplo.
    """
    linhas = ["# Relatório do espelho", "", f"Gerado em: {agora()} (horário de Brasília)", ""]
    if simulado:
        linhas += ["> **ILUSTRATIVO.** O lado BigQuery veio de um exemplo escrito à mão, com diferenças plantadas de propósito.",
                   "> Nada aqui foi lido de um BigQuery real.", ""]
    linhas += [f"- Objetos no Dataform: **{len(dataform)}**", f"- Objetos no BigQuery: **{len(bigquery)}**",
               f"- Diferenças: **{len(achados)}**", ""]
    if achados:
        linhas += ["| código | objeto | o que significa |", "|---|---|---|"]
        linhas += [f"| {a.codigo} | `{a.objeto}` | {a.detalhe} |" for a in achados]
    else:
        linhas += ["Os dois lados batem."]
    (pasta_saida / "RELATORIO.md").write_text("\n".join(linhas) + "\n", encoding="utf-8")
    manifesto = {"gerado_em": agora(), "simulado": simulado, "objetos_dataform": len(dataform),
                 "objetos_bigquery": len(bigquery), "diferencas": [a.__dict__ for a in achados]}
    (pasta_saida / "_manifest.json").write_text(json.dumps(manifesto, ensure_ascii=False, indent=2), encoding="utf-8")


# =====================================================================================================
# PROGRAMA PRINCIPAL
# =====================================================================================================
def main(argumentos: list[str] | None = None) -> int:
    """Executar o espelho: ler os dois lados, gravar os arquivos e comparar.

    Args:
        argumentos: lista de argumentos da linha de comando (None usa sys.argv).

    Returns:
        0 se os dois lados batem; 1 se há diferenças.
    """
    p = argparse.ArgumentParser(description="Espelho ilustrativo do Dataform e do BigQuery.")
    p.add_argument("--simulado", action="store_true", help="usa o exemplo ilustrativo no lugar do BigQuery real")
    p.add_argument("--projeto", help="ID do projeto do BigQuery (obrigatório fora do modo simulado)")
    p.add_argument("--datasets", nargs="*", default=DATASETS_PADRAO, help="datasets a varrer")
    p.add_argument("--maximo-bytes", type=int, default=100_000_000, help="teto de bytes por consulta (padrão 100 MB)")
    p.add_argument("--saida", type=Path, default=PASTA_SAIDA, help="pasta de saída")
    a = p.parse_args(argumentos)
    if not a.simulado and not a.projeto:
        p.error("informe --projeto (ou use --simulado para rodar offline)")

    dataform = ler_dataform(PASTA_DATAFORM)
    bigquery = ler_bigquery_simulado(ARQUIVO_EXEMPLO) if a.simulado else ler_bigquery(a.projeto, a.datasets, a.maximo_bytes)
    a.saida.mkdir(parents=True, exist_ok=True)
    gravar(dataform, a.saida)     # o gravar de cada lado limpa só as suas próprias sobras
    gravar(bigquery, a.saida)
    achados = comparar(dataform, bigquery)
    escrever_relatorio(a.saida, dataform, bigquery, achados, a.simulado)

    print(f"Dataform: {len(dataform)} objetos | BigQuery: {len(bigquery)} objetos | diferenças: {len(achados)}")
    for d in achados:
        print(f"  [{d.codigo}] {d.objeto}: {d.detalhe}")
    return 1 if achados else 0


if __name__ == "__main__":
    sys.exit(main())
