"""Confere a base de conhecimento do assistente (amostra do case VCT) antes de qualquer uso.

O que é verificado (cada item vira erro ou aviso no relatório):
  1. Notas: frontmatter completo, "Resposta curta", "Analogia", até 800 tokens, rastreio da fonte
     (destilado_de, objetos_fonte ou origem negocio), links que existem, TODO coerente com o status.
  2. Docs: tipo igual à subpasta, destilado_em aponta para notas que existem, data do frontmatter
     igual à data da linha "Última atualização", e todo doc listado no overview do domínio.
  3. Índice: toda página aparece no index.md (sem órfãos).
  4. agent_assets: YAML e JSON válidos; tabelas permitidas existem no código do Dataform; colunas dos
     contratos existem em column_semantics e nas tabelas; consultas certificadas só leem tabelas permitidas.
  5. Cobertura: toda coluna de medida aparece pelo nome em uma nota de calculos/ ou regras/ ("N de N").
  5b. Métricas: toda medida tem `nota_slug` (nota de calculos/) e o dicionário da tabela aponta para essa nota.
  6. Confidencialidade: nenhuma palavra proibida (nome de empresa, projeto ou ferramenta interna).

Uso:
    python3 -I base_ia/tools/lint_kb.py    # imprime o relatório; sai com código 1 se houver erro
"""

import json
import re
import sys
from pathlib import Path

import yaml  # PyYAML: lê os arquivos .yaml e o frontmatter das páginas

# --- Caminhos (relativos a este arquivo: tools/ -> base_ia/ -> raiz do projeto) ---------------------
BASE = Path(__file__).resolve().parent.parent          # pasta base_ia/
RAIZ = BASE.parent                                      # raiz do projeto (/opt/vct)
WIKI = BASE / "wiki_work"                               # notas e docs
ASSETS = BASE / "agent_assets"                          # contratos, tabelas permitidas etc.
DATAFORM = RAIZ / "dataform" / "definitions"            # fonte de verdade do SQL

LIMITE_TOKENS = 800                                     # tamanho máximo de uma nota
STATUS_VALIDOS = {"validado", "tem_todo"}               # "rascunho" não é aceito na amostra
CAMPOS_NOTA = ["title", "type", "area", "projetos", "datasets", "objetos_fonte", "aliases", "origem",
               "status", "ultima_atualizacao", "related", "destilado_de"]
CAMPOS_DOC = ["title", "type", "area", "projetos", "datasets", "objetos_fonte", "origem", "status",
              "ultima_atualizacao", "related", "destilado_em"]
TIPO_POR_SUBPASTA = {"flows": "flow", "objects": "object", "dictionaries": "dictionary", "overview": "overview"}
# Palavras que nunca podem aparecer nesta pasta (nomes de outras empresas, projetos ou ferramentas).
# A lista fica num arquivo LOCAL, fora do Git: escrevê-la aqui no código publicaria justamente
# os nomes que ela protege. Uma palavra por linha; linhas vazias e que começam com # são ignoradas.
ARQ_PROIBIDAS = Path(__file__).resolve().parent / "palavras_proibidas.txt"
if ARQ_PROIBIDAS.exists():
    # lê o arquivo, tira espaços, ignora linhas vazias e comentários, e compara sempre em minúsculas
    PROIBIDAS = [l.strip().lower() for l in ARQ_PROIBIDAS.read_text(encoding="utf-8").splitlines()
                 if l.strip() and not l.strip().startswith("#")]
else:
    # sem o arquivo, a checagem de confidencialidade não roda (o aviso aparece no relatório)
    PROIBIDAS = []

erros: list[str] = []      # problemas que reprovam a base
avisos: list[str] = []     # pontos de atenção que não reprovam
if not PROIBIDAS:
    avisos.append(f"confidencialidade não conferida: falta o arquivo local {ARQ_PROIBIDAS.name}")


def estimar_tokens(texto: str) -> int:
    """Estimar tokens de um texto em português, de forma conservadora.

    Args:
        texto: conteúdo completo da página.

    Returns:
        Estimativa de tokens (caracteres / 3, que superestima de propósito).

    Example:
        >>> estimar_tokens("abc" * 10)
        10
    """
    return len(texto) // 3


def separar(texto: str) -> tuple[dict, str]:
    """Separar o frontmatter (YAML entre ---) do corpo da página.

    Args:
        texto: conteúdo completo do arquivo .md.

    Returns:
        Tupla (frontmatter como dicionário, corpo em texto). Frontmatter vazio se não existir.
    """
    partes = texto.split("---", 2)
    if len(partes) < 3:
        return {}, texto
    return yaml.safe_load(partes[1]) or {}, partes[2]


def links(texto: str) -> set[str]:
    """Listar os [[wikilinks]] de um texto, sem duplicatas.

    Args:
        texto: conteúdo da página.

    Returns:
        Conjunto de slugs citados.
    """
    return set(re.findall(r"\[\[([^\]]+)\]\]", texto))


# =====================================================================================================
# 1) Carregar todas as páginas
# =====================================================================================================
notas: dict[str, dict] = {}   # slug -> {fm, corpo, texto, pasta}
docs: dict[str, dict] = {}    # slug -> {fm, corpo, texto, dominio, subpasta}

for arq in sorted((WIKI / "notes").rglob("*.md")):
    texto = arq.read_text(encoding="utf-8")
    fm, corpo = separar(texto)
    notas[arq.stem] = {"fm": fm, "corpo": corpo, "texto": texto, "pasta": arq.parent.name}

for arq in sorted((WIKI / "docs").rglob("*.md")):
    texto = arq.read_text(encoding="utf-8")
    fm, corpo = separar(texto)
    docs[arq.stem] = {"fm": fm, "corpo": corpo, "texto": texto, "dominio": arq.parent.parent.name, "subpasta": arq.parent.name}

slugs = set(notas) | set(docs)   # todos os destinos válidos de [[link]]
if len(slugs) != len(notas) + len(docs):
    erros.append("slug repetido entre notas e docs (todo slug precisa ser único)")

# =====================================================================================================
# 2) Notas
# =====================================================================================================
for slug, n in notas.items():
    fm, corpo, texto = n["fm"], n["corpo"], n["texto"]
    for campo in CAMPOS_NOTA:
        if campo not in fm:
            erros.append(f"nota {slug}: falta o campo '{campo}' no frontmatter")
    if fm.get("status") not in STATUS_VALIDOS:
        erros.append(f"nota {slug}: status inválido ({fm.get('status')})")
    if fm.get("type") != {"conceitos": "conceito", "calculos": "calculo", "regras": "regra",
                          "qualidade": "qualidade", "fontes": "fonte"}.get(n["pasta"]):
        erros.append(f"nota {slug}: type '{fm.get('type')}' não bate com a pasta '{n['pasta']}'")
    if not fm.get("aliases"):
        erros.append(f"nota {slug}: aliases vazio (sinônimos são o campo mais importante da busca)")
    tokens = estimar_tokens(texto)
    if tokens > LIMITE_TOKENS:
        erros.append(f"nota {slug}: {tokens} tokens (limite {LIMITE_TOKENS})")
    if "> **Resposta curta:**" not in corpo:
        erros.append(f"nota {slug}: falta '> **Resposta curta:**'")
    if "## Analogia (não-técnica)" not in corpo:
        erros.append(f"nota {slug}: falta '## Analogia (não-técnica)'")
    # Regra dura 5: toda nota declara de onde veio.
    if not (fm.get("destilado_de") or fm.get("objetos_fonte") or fm.get("origem") == "negocio"):
        erros.append(f"nota {slug}: sem rastreio de fonte")
    if fm.get("destilado_de") and fm["destilado_de"] not in docs:
        erros.append(f"nota {slug}: destilado_de '{fm['destilado_de']}' não é um doc existente")
    elif fm.get("destilado_de") and slug not in docs[fm["destilado_de"]]["fm"].get("destilado_em", []):
        erros.append(f"nota {slug}: o doc '{fm['destilado_de']}' não lista a nota em destilado_em")
    for alvo in links(texto):
        if alvo not in slugs:
            erros.append(f"nota {slug}: link [[{alvo}]] não existe")
    # TODO no texto e status têm que andar juntos.
    tem_todo_texto = bool(re.search(r"^TODO:", corpo, re.M))
    if tem_todo_texto != (fm.get("status") == "tem_todo"):
        erros.append(f"nota {slug}: status '{fm.get('status')}' não combina com a presença de 'TODO:' no texto")
    # Referência ao TODO.md: o ID citado precisa existir.
    for ident in re.findall(r"TODO\.md ([A-Z]-\d+)", corpo):
        if f"### {ident} " not in (WIKI / "TODO.md").read_text(encoding="utf-8"):
            erros.append(f"nota {slug}: item {ident} não existe no TODO.md")
    for obj in fm.get("objetos_fonte", []):
        nome = obj.split(".")[-1]
        if not list(DATAFORM.rglob(f"{nome}.sqlx")):
            erros.append(f"nota {slug}: objeto_fonte '{obj}' não tem .sqlx em dataform/definitions")

# =====================================================================================================
# 3) Docs
# =====================================================================================================
for slug, d in docs.items():
    fm, corpo = d["fm"], d["corpo"]
    for campo in CAMPOS_DOC:
        if campo not in fm:
            erros.append(f"doc {slug}: falta o campo '{campo}'")
    if fm.get("type") != TIPO_POR_SUBPASTA.get(d["subpasta"]):
        erros.append(f"doc {slug}: type '{fm.get('type')}' não bate com a subpasta '{d['subpasta']}'")
    # Regra: a data existe em dois lugares e os dois mudam juntos.
    linha_data = re.search(r"\*\*Última atualização:\*\* (\d{4}-\d{2}-\d{2})", corpo)
    if not linha_data or linha_data.group(1) != str(fm.get("ultima_atualizacao")):
        erros.append(f"doc {slug}: data do frontmatter diferente da linha 'Última atualização' (ou linha ausente)")
    if not fm.get("destilado_em"):
        erros.append(f"doc {slug}: destilado_em vazio (o assistente não vê esse conhecimento)")
    for alvo in fm.get("destilado_em", []):
        if alvo not in notas:
            erros.append(f"doc {slug}: destilado_em cita '{alvo}', que não é uma nota")
    for alvo in links(d["texto"]):
        if alvo not in slugs:
            erros.append(f"doc {slug}: link [[{alvo}]] não existe")

# Todo doc do domínio precisa estar listado no overview do domínio (doc órfão por navegação).
for dominio in {d["dominio"] for d in docs.values()}:
    overview = [s for s, d in docs.items() if d["dominio"] == dominio and d["subpasta"] == "overview"]
    if len(overview) != 1:
        erros.append(f"domínio {dominio}: precisa de exatamente 1 overview (achei {len(overview)})")
        continue
    texto_ov = docs[overview[0]]["texto"]
    for s, d in docs.items():
        if d["dominio"] == dominio and d["subpasta"] != "overview" and f"`{s}`" not in texto_ov:
            erros.append(f"overview {overview[0]}: não lista o doc '{s}'")
    # Subpasta vazia precisa de .gitkeep.
    for sub in TIPO_POR_SUBPASTA:
        pasta = WIKI / "docs" / "domains" / dominio / sub
        if not list(pasta.glob("*.md")) and not (pasta / ".gitkeep").exists():
            erros.append(f"{pasta.relative_to(BASE)}: subpasta vazia sem .gitkeep")

# =====================================================================================================
# 4) Índice e órfãos
# =====================================================================================================
indice = (WIKI / "index.md").read_text(encoding="utf-8")
no_indice = links(indice)
for slug in slugs:
    if slug not in no_indice:
        erros.append(f"página '{slug}' não aparece no index.md")
entrada: set[str] = set()   # páginas que recebem pelo menos um link de outra página
for slug, p in {**notas, **docs}.items():
    entrada |= {a for a in links(p["texto"]) if a != slug}
for slug in slugs - entrada:
    avisos.append(f"página '{slug}' não recebe link de nenhuma outra (só do índice)")

# =====================================================================================================
# 5) agent_assets
# =====================================================================================================
permitidas = yaml.safe_load((ASSETS / "tabelas_permitidas.yaml").read_text(encoding="utf-8"))
semantica = yaml.safe_load((ASSETS / "column_semantics.yaml").read_text(encoding="utf-8"))
json.loads((ASSETS / "valores_categoricos.json").read_text(encoding="utf-8"))   # só confere que é JSON válido
nomes_permitidos = {t["objeto"] for t in permitidas["tabelas"]}

for t in permitidas["tabelas"]:
    if not list(DATAFORM.rglob(f"{t['objeto']}.sqlx")):
        erros.append(f"tabelas_permitidas: '{t['objeto']}' não tem .sqlx em dataform/definitions")
    if t["doc"] not in docs:
        erros.append(f"tabelas_permitidas: doc '{t['doc']}' não existe")
for b in permitidas.get("bloqueadas", []):
    nome = b["objeto"].split(".")[-1]
    if "*" not in nome and nome in nomes_permitidos:
        erros.append(f"tabelas_permitidas: '{nome}' está ao mesmo tempo permitida e bloqueada")

# Colunas de column_semantics: a tabela precisa ser permitida e a coluna precisa existir no código.
medidas: dict[str, set[str]] = {}   # coluna de medida -> tabelas onde aparece
for tabela, conteudo in semantica["tabelas"].items():
    if tabela not in nomes_permitidos:
        erros.append(f"column_semantics: tabela '{tabela}' não está em tabelas_permitidas")
    arq = list(DATAFORM.rglob(f"{tabela}.sqlx"))
    codigo = arq[0].read_text(encoding="utf-8") if arq else ""
    for coluna, regra in conteudo["colunas"].items():
        if not re.search(rf"\b{coluna}\b", codigo):
            erros.append(f"column_semantics: coluna '{coluna}' não aparece em {tabela}.sqlx")
        if regra["papel"] == "medida":
            medidas.setdefault(coluna, set()).add(tabela)

# Contratos.
contratos: dict[str, dict] = {}
for arq in sorted((ASSETS / "metric_contracts").glob("*.yaml")):
    c = yaml.safe_load(arq.read_text(encoding="utf-8"))
    contratos[c["id"]] = c
    if arq.stem != c["id"]:
        erros.append(f"contrato {arq.name}: id '{c['id']}' diferente do nome do arquivo")
    fonte = c["fonte"]
    objeto = fonte.get("tabela") or fonte.get("view")
    if objeto not in nomes_permitidos:
        erros.append(f"contrato {c['id']}: fonte '{objeto}' não está em tabelas_permitidas")
    col = fonte.get("coluna")
    if fonte.get("tabela") and col not in semantica["tabelas"].get(fonte["tabela"], {}).get("colunas", {}):
        erros.append(f"contrato {c['id']}: coluna '{col}' não existe em column_semantics")
    if c["nota"] not in notas:
        erros.append(f"contrato {c['id']}: nota '{c['nota']}' não existe")
    elif c["id"] not in notas[c["nota"]]["fm"].get("contrato", []):
        erros.append(f"contrato {c['id']}: a nota '{c['nota']}' não cita o contrato (as duas camadas devem se citar)")
    if c.get("certificada") and not (ASSETS / "certified_queries" / f"{c['certificada']}.sql").exists():
        erros.append(f"contrato {c['id']}: consulta certificada '{c['certificada']}' não existe")
for tabela, conteudo in semantica["tabelas"].items():
    for coluna, regra in conteudo["colunas"].items():
        if regra.get("contrato") and regra["contrato"] not in contratos:
            erros.append(f"column_semantics: {tabela}.{coluna} cita o contrato '{regra['contrato']}', que não existe")
for slug, n in notas.items():
    for ident in n["fm"].get("contrato", []):
        if ident not in contratos:
            erros.append(f"nota {slug}: cita o contrato '{ident}', que não existe")

# Consultas certificadas: só leem tabelas permitidas e nunca escrevem.
for arq in sorted((ASSETS / "certified_queries").glob("*.sql")):
    sql = arq.read_text(encoding="utf-8")
    sem_comentario = "\n".join(l.split("--")[0] for l in sql.splitlines())
    for obj in re.findall(r"vct_analytics\.(\w+)", sem_comentario):
        if obj not in nomes_permitidos:
            erros.append(f"consulta {arq.name}: lê '{obj}', que não está em tabelas_permitidas")
    if re.search(r"\b(INSERT|UPDATE|DELETE|MERGE|CREATE|DROP|ALTER|TRUNCATE)\b", sem_comentario, re.I):
        erros.append(f"consulta {arq.name}: contém comando que escreve (só leitura é permitida)")
    for rotulo in ("PERGUNTA QUE RESPONDE", "PARÂMETROS", "CONTRATO", "STATUS"):
        if rotulo not in sql:
            erros.append(f"consulta {arq.name}: cabeçalho sem '{rotulo}'")

# =====================================================================================================
# 6) Cobertura de colunas de medida (regra: pelo nome, numa nota de calculos/ ou regras/)
# =====================================================================================================
texto_cobertura = "\n".join(n["texto"] for n in notas.values() if n["pasta"] in ("calculos", "regras"))
descobertas = sorted(c for c in medidas if not re.search(rf"\b{c}\b", texto_cobertura))
cobertas = len(medidas) - len(descobertas)
for c in descobertas:
    erros.append(f"cobertura: a coluna de medida '{c}' não aparece em nenhuma nota de calculos/ ou regras/")

# =====================================================================================================
# 6b) Toda métrica tem uma nota própria, e o dicionário aponta para ela
# =====================================================================================================
for tabela, conteudo in semantica["tabelas"].items():
    medidas_da_tabela = {c: r for c, r in conteudo["colunas"].items() if r["papel"] == "medida"}
    dic = docs.get(tabela)   # o dicionário da tabela tem o mesmo slug que a tabela
    linhas_dic = {}
    if dic and dic["subpasta"] == "dictionaries":
        for linha in dic["corpo"].splitlines():
            if linha.startswith("| `"):
                primeira_celula = linha.split("|")[1]
                for nome in re.findall(r"`(\w+)`", primeira_celula):
                    linhas_dic[nome] = linha
    for coluna, regra in medidas_da_tabela.items():
        slug_nota = regra.get("nota_slug")
        if not slug_nota:
            erros.append(f"semântica: {tabela}.{coluna} é medida e não tem nota_slug")
            continue
        nota = notas.get(slug_nota)
        if not nota or nota["pasta"] != "calculos":
            erros.append(f"semântica: {tabela}.{coluna} aponta para '{slug_nota}', que não é uma nota de calculos/")
            continue
        if not re.search(rf"\b{coluna}\b", nota["texto"]):
            erros.append(f"nota {slug_nota}: não cita a coluna '{coluna}' pelo nome")
        if dic is None:
            erros.append(f"dicionário: a tabela {tabela} tem medidas e não tem doc dictionary de mesmo nome")
        elif coluna not in linhas_dic:
            erros.append(f"dicionário {tabela}: a medida '{coluna}' não aparece em nenhuma linha da tabela de campos")
        elif f"[[{slug_nota}]]" not in linhas_dic[coluna]:
            erros.append(f"dicionário {tabela}: a linha de '{coluna}' não aponta para a nota [[{slug_nota}]]")

# Todo dicionário: cada linha da tabela de campos precisa de uma coluna de explicação preenchida (nota ou "-").
for slug, d in docs.items():
    if d["subpasta"] != "dictionaries":
        continue
    for linha in d["corpo"].splitlines():
        if linha.startswith("| `"):
            ultima = linha.strip().strip("|").split("|")[-1].strip()
            if not ultima:
                erros.append(f"dicionário {slug}: linha sem explicação: {linha[:60]}")

# =====================================================================================================
# 7) Confidencialidade
# =====================================================================================================
for arq in BASE.rglob("*"):
    if arq.is_file() and arq.suffix in {".md", ".yaml", ".json", ".sql", ".py"} and arq != Path(__file__).resolve():
        minusculo = arq.read_text(encoding="utf-8").lower()
        for palavra in PROIBIDAS:
            if palavra in minusculo:
                erros.append(f"confidencialidade: '{palavra}' aparece em {arq.relative_to(BASE)}")

# =====================================================================================================
# Relatório
# =====================================================================================================
maior = max(notas.items(), key=lambda kv: estimar_tokens(kv[1]["texto"]))
print(f"{len(notas)} notas | {len(docs)} docs | {len(contratos)} contratos | {len(permitidas['tabelas'])} tabelas permitidas")
print(f"maior nota: {maior[0]} (~{estimar_tokens(maior[1]['texto'])} tokens) | limite {LIMITE_TOKENS}")
print(f"cobertura de colunas de medida: {cobertas} de {len(medidas)} cobertas")
for a in avisos:
    print("AVISO:", a)
for e in erros:
    print("ERRO:", e)
print(f"erros: {len(erros)} | avisos: {len(avisos)}")
sys.exit(1 if erros else 0)
