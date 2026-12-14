-- ============================================================================
-- SCRIPT MANUAL DOS MARTS: cria dimensões, fatos e o mart mensal direto no BigQuery (sem Dataform).
-- GERADO A PARTIR de dataform/definitions/gold/*.sqlx (mesma lógica; não editar à mão).
--
-- PRÉ-REQUISITO: o script do STAGING já rodou (tabelas stg_* em vct_trusted).
-- COMO USAR: no BigQuery, selecione o projeto correto no topo, abra uma consulta nova,
-- cole TUDO e clique em Executar. Cria 7 tabelas no dataset vct_analytics; rodar de novo apaga (DROP) e recria cada uma, sem duplicar.
-- OBS: os testes automáticos (assertions) só existem no Dataform; aqui há a conferência no fim.
-- ============================================================================

-- ---------- tbl_dim_calendario ----------
-- Arquivo: definitions/gold/tbl_dim_calendario.sqlx
-- 
-- O QUE FAZ: cria uma tabela com UM DIA por linha (de 01/01/2025 a 31/12/2026) e, para cada dia, o ano, o mês,
-- o trimestre, quantos dias o mês tem e duas marcas: "período comparável" e "mês parcial".
-- GRÃO: um dia  =>  chave data.
-- 
-- POR QUE (erro encontrado): o SAP foi extraído em 15/10/2026 e o MTrix só vai até
-- setembro/2026. Comparar "2026 inteiro" com "2025 inteiro" seria injusto (outubro/2026 tem só meio mês de venda
-- e nenhum sell-out). A solução é escrever a regra do "período justo" UMA vez, aqui, em vez de cada consulta
-- decidir sozinha (regra: comparar jan-set). Quem precisar do filtro usa a coluna, sem repetir a regra.
-- 
-- EXEMPLO: o dia 2026-03-15 tem is_periodo_comparavel = verdadeiro (março está entre jan e set). Já 2026-10-01
-- tem is_periodo_comparavel = falso e is_mes_parcial = verdadeiro (outubro/2026 só vai até 15/10).
-- DROP antes: o BigQuery NÃO deixa o CREATE OR REPLACE mudar a partição de uma tabela que já existe
DROP TABLE IF EXISTS vct_analytics.tbl_dim_calendario
;
CREATE OR REPLACE TABLE vct_analytics.tbl_dim_calendario
AS
SELECT
  d AS data,                                                -- o dia (ex.: 2026-03-15)
  EXTRACT(YEAR FROM d) AS ano,                              -- 2026
  EXTRACT(MONTH FROM d) AS mes,                             -- 3
  EXTRACT(QUARTER FROM d) AS trimestre,                     -- 1 a 4
  FORMAT_DATE('%Y-%m', d) AS ano_mes,                       -- "2026-03" (o mesmo formato do sell-out)
  DATE_TRUNC(d, MONTH) AS mes_referencia,                   -- 1º dia do mês (2026-03-01); é a chave de junção com os fatos
  EXTRACT(DAY FROM LAST_DAY(d, MONTH)) AS dias_no_mes,      -- quantos dias o mês tem (usado no DOH)
  -- período comparável: só jan a set, nos dois anos, porque o MTrix acaba em setembro
  EXTRACT(MONTH FROM d) <= 9 AS is_periodo_comparavel,
  -- mês parcial: o mês em que o SAP foi cortado (extração de 15/10/2026), ou seja, outubro/2026
  DATE_TRUNC(d, MONTH) = DATE_TRUNC(DATE '2026-10-15', MONTH) AS is_mes_parcial,
  CURRENT_TIMESTAMP() AS data_processamento                 -- quando ESTA tabela foi gerada (não vem de arquivo, então não há data_ingestao)
FROM UNNEST(GENERATE_DATE_ARRAY('2025-01-01', '2026-12-31')) AS d  -- gera uma linha para cada dia do intervalo
;

-- ---------- tbl_dim_produto ----------
-- Arquivo: definitions/gold/tbl_dim_produto.sqlx
-- 
-- O QUE FAZ: cadastro final de produtos, com a conta do Cx9L já pronta em duas colunas:
-- cx9l_por_garrafa e cx9l_por_caixa.
-- GRÃO: um produto (material)  =>  chave cod_material.
-- 
-- POR QUE (erro encontrado): o sell-in vem em CAIXAS e o sell-out em GARRAFAS, e há caixas de 6 e de 12 garrafas e
-- até garrafa de 375 ml. Somar "caixas" de produtos diferentes mistura grandezas. A régua comum é o Cx9L
-- (9 litros = 9.000 ml). Se cada consulta fizesse a conta, cada uma poderia errar de um jeito; calculando UMA vez
-- aqui, a regra mora num lugar só (se mudar, muda em todo lugar). Este arquivo também depende das correções do
-- staging: sem as 12 garrafas do MAT3187, o cx9l_por_caixa dele ficaria vazio e 16.530 caixas ficariam sem volume.
-- 
-- EXEMPLO: MAT3121 (Diablo Rosé, caixa de 6 garrafas de 750 ml): cx9l_por_caixa = 6 x 750 / 9.000 = 0,5.
-- Então as 61 caixas da nota 900991 valem 61 x 0,5 = 30,5 Cx9L. Já o MAT3099 (garrafa de 375 ml, caixa de 12) também
-- dá 12 x 375 / 9.000 = 0,5 por caixa.
-- DROP antes: o BigQuery NÃO deixa o CREATE OR REPLACE mudar a partição de uma tabela que já existe
DROP TABLE IF EXISTS vct_analytics.tbl_dim_produto
;
CREATE OR REPLACE TABLE vct_analytics.tbl_dim_produto
AS
SELECT
  cod_material,
  ean,
  descricao,
  marca,
  cepa,
  garrafas_por_caixa,
  garrafas_por_caixa_origem,  -- 'cadastro' ou 'descricao_CX' (mostra se houve correção)
  volume_ml,
  volume_ml / 9000.0 AS cx9l_por_garrafa,                    -- usado no sell-out (vem em garrafas)
  garrafas_por_caixa * volume_ml / 9000.0 AS cx9l_por_caixa, -- usado no sell-in (vem em caixas). 9000.0 com ".0" evita divisão de inteiros
  data_ingestao,                                             -- vem do staging
  CURRENT_TIMESTAMP() AS data_processamento                  -- quando ESTA tabela foi gerada
FROM vct_trusted.stg_produtos
;

-- ---------- tbl_dim_distribuidor ----------
-- Arquivo: definitions/gold/tbl_dim_distribuidor.sqlx
-- 
-- O QUE FAZ: cria UMA linha por distribuidor de verdade (12) e liga, na mesma linha, o código do SAP e o do MTrix.
-- Cria também uma linha especial "NÃO MAPEADO" (chave 0) para receber o que não tem dono.
-- GRÃO: um distribuidor  =>  chave distribuidor_sk (chave nossa, um número).
-- 
-- POR QUE (erros encontrados):
-- (1) O MTX-512 está ligado a DOIS clientes no de-para (100128 e 100135). Num JOIN, o sell-out dele seria contado
-- em DOBRO. Regra (confirmada em 12/12; continua sendo uma SUPOSIÇÃO a validar com o
-- dono do de-para): mantém a ligação do cliente que NÃO é dono de outro código. O 100135 já é do MTX-515, então
-- sobra MTX-512 -> 100128.
-- (2) O cliente 100999 (notas do SAP) e o distribuidor MTX-599 (MTrix) não existem nos cadastros (problemas 3 e 5).
-- Descartá-los apagaria venda real (R$ 129 mil e 10.734 garrafas). Decisões confirmadas: eles caem
-- na linha "NÃO MAPEADO" (chave 0), o volume continua nos totais e o problema fica visível.
-- Por que uma chave nossa (distribuidor_sk) e não o código do SAP: o de-para é instável e tem erro; os fatos
-- guardam a chave nossa, então, se um código mudar, só esta tabela muda.
-- 
-- EXEMPLO: MTX-512 vira a linha distribuidor_sk = 5 (cliente 100128, "Épsilon Vinhos do Sul", regional Sul).
-- A linha "MTX-512 -> 100135" do de-para é descartada aqui (só aqui, e por regra escrita), e MTX-515 -> 100135 fica.
-- Nota: a chave é a posição do cliente na ordem do código SAP (1 a 12). Num ambiente de produção, ela seria gravada
-- numa tabela para nunca mudar; aqui, como são 12 clientes fixos, a ordem basta.
-- DROP antes: o BigQuery NÃO deixa o CREATE OR REPLACE mudar a partição de uma tabela que já existe
DROP TABLE IF EXISTS vct_analytics.tbl_dim_distribuidor
;
CREATE OR REPLACE TABLE vct_analytics.tbl_dim_distribuidor
AS
WITH de_para_valido AS (
  -- Aplica a regra de ligação única: fica a ligação em que o código MTrix tem só 1 cliente, OU o cliente tem só 1 código MTrix.
  -- MTX-512 -> 100128: o 100128 só tem 1 código  => fica.
  -- MTX-512 -> 100135: o 100135 tem 2 códigos E o MTX-512 tem 2 clientes  => sai.
  SELECT cod_distribuidor_mtrix, cod_cliente_sap, data_ingestao
  FROM vct_trusted.stg_de_para
  WHERE qtd_clientes_por_codigo_mtrix = 1 OR qtd_codigos_mtrix_por_cliente = 1
),

reais AS (
  SELECT
    ROW_NUMBER() OVER (ORDER BY c.cod_cliente_sap) AS distribuidor_sk,  -- 1, 2, 3... na ordem do código SAP
    c.cod_cliente_sap,
    d.cod_distribuidor_mtrix,
    c.razao_social AS nome_distribuidor,
    c.regional,
    c.canal,
    FALSE AS is_nao_mapeado,
    -- a data mais recente entre as duas fontes que formam esta linha; COALESCE evita perder a data se faltar o de-para
    GREATEST(c.data_ingestao, COALESCE(d.data_ingestao, c.data_ingestao)) AS data_ingestao
  FROM vct_trusted.stg_clientes AS c
  LEFT JOIN de_para_valido AS d ON c.cod_cliente_sap = d.cod_cliente_sap  -- LEFT: cliente sem código MTrix não some
)

SELECT *, CURRENT_TIMESTAMP() AS data_processamento FROM reais

UNION ALL

-- A linha "NÃO MAPEADO" (chave 0): recebe o cliente 100999 e o MTX-599. As colunas seguem a mesma ordem acima.
SELECT
  0 AS distribuidor_sk,
  CAST(NULL AS STRING) AS cod_cliente_sap,
  CAST(NULL AS STRING) AS cod_distribuidor_mtrix,
  'NÃO MAPEADO' AS nome_distribuidor,
  'NÃO MAPEADO' AS regional,
  CAST(NULL AS STRING) AS canal,
  TRUE AS is_nao_mapeado,
  CAST(NULL AS TIMESTAMP) AS data_ingestao,  -- linha criada por nós; não veio de arquivo
  CURRENT_TIMESTAMP() AS data_processamento
;

-- ---------- tbl_fct_sell_in ----------
-- Arquivo: definitions/gold/tbl_fct_sell_in.sqlx
-- 
-- O QUE FAZ: tabela de FATOS do sell-in: cada item de nota fiscal, ligado ao distribuidor e ao produto e já
-- convertido para Cx9L (coluna cx9l). Devolução continua negativa.
-- GRÃO: um ITEM de nota fiscal  =>  chave num_nf + item_nf.
-- 
-- POR QUE (erros encontrados):
-- (1) Cliente 100999 sem cadastro: 9 notas, 395 caixas, R$ 129.047,48. Um INNER JOIN com os
-- distribuidores faria essas vendas SUMIREM. Por isso o JOIN é LEFT e o que não achar par recebe a chave 0
-- ("NÃO MAPEADO"). O volume fica nos totais.
-- (2) Caixas de tamanhos diferentes: o Cx9L é calculado com o coeficiente do tbl_dim_produto (regra num lugar só).
-- (3) Devolução: fica negativa, também em Cx9L. Nunca se usa valor absoluto (abs), senão a
-- devolução SOMARIA como venda.
-- 
-- EXEMPLO (real): a nota 908780 (13/07/2026, cliente 100999, MAT3165, 32 caixas de 6 garrafas de 750 ml) vira
-- 32 x 0,5 = 16 Cx9L com distribuidor_sk = 0. Já a devolução da nota 908773 (-8 caixas do mesmo produto) vira -4 Cx9L.
-- PARTIÇÃO: por mês (coluna mes_referencia). Filtrar o mês na consulta (WHERE mes_referencia BETWEEN ...) faz o
-- BigQuery ler só essas partições. Com poucos dados hoje (menos de 1 MB) o ganho é pequeno; é o desenho que escala.
-- Partições esperadas com os dados atuais: 22 (uma por mês com dados).
-- DROP antes: o BigQuery NÃO deixa o CREATE OR REPLACE mudar a partição de uma tabela que já existe
DROP TABLE IF EXISTS vct_analytics.tbl_fct_sell_in
;
CREATE OR REPLACE TABLE vct_analytics.tbl_fct_sell_in
PARTITION BY DATE_TRUNC(mes_referencia, MONTH)
AS
SELECT
  s.num_nf,
  s.item_nf,
  s.data_faturamento,
  DATE_TRUNC(s.data_faturamento, MONTH) AS mes_referencia,  -- 1º dia do mês; junta com o calendário e com o sell-out
  COALESCE(d.distribuidor_sk, 0) AS distribuidor_sk,        -- 0 = NÃO MAPEADO (caso do cliente 100999)
  s.cod_cliente_sap,
  s.cod_material,
  s.tipo_doc,
  s.is_devolucao,
  s.qtd_caixas,
  s.valor_liquido_brl,
  s.qtd_caixas * p.cx9l_por_caixa AS cx9l,                  -- caixas x (garrafas por caixa x ml / 9000); mantém o sinal
  s.data_ingestao,                                          -- vem do staging
  CURRENT_TIMESTAMP() AS data_processamento                 -- quando ESTA tabela foi gerada
FROM vct_trusted.stg_sell_in AS s
LEFT JOIN vct_analytics.tbl_dim_distribuidor AS d ON s.cod_cliente_sap = d.cod_cliente_sap  -- LEFT: não perde o 100999
LEFT JOIN vct_analytics.tbl_dim_produto AS p ON s.cod_material = p.cod_material               -- LEFT: se faltar produto, cx9l fica vazio e o teste acusa
;

-- ---------- tbl_fct_sell_out_estoque ----------
-- Arquivo: definitions/gold/tbl_fct_sell_out_estoque.sqlx
-- 
-- O QUE FAZ: tabela de FATOS do sell-out e do estoque: para cada mês, distribuidor e produto, as garrafas vendidas
-- e em estoque, já convertidas para Cx9L (cx9l_vendido e cx9l_estoque).
-- GRÃO: um MÊS x um distribuidor (MTrix) x um produto  =>  chave ano_mes + cod_distribuidor_mtrix + cod_material.
-- ATENÇÃO: estoque é uma "foto" do fim do mês: soma entre distribuidores, NUNCA entre meses.
-- 
-- POR QUE (erros encontrados):
-- (1) Distribuidor MTX-599 sem de-para: 30 linhas, 10.734 garrafas. Cai na chave 0 ("NÃO MAPEADO");
-- o volume continua nos totais, mas NÃO se compara com sell-in por distribuidor.
-- (2) Código de barras 7891234500017 sem cadastro: sem o volume em ml não existe Cx9L. O JOIN com o
-- produto é INNER de propósito: essas 7 linhas NÃO entram aqui e vão para a tabela de quarentena
-- tbl_qrt_sell_out_ean_sem_cadastro. 4.314 linhas de entrada = 4.307 aqui + 7 na quarentena.
-- (3) MTX-512 ligado a dois clientes: o JOIN usa tbl_dim_distribuidor, que já tem só uma ligação por
-- código; assim nenhuma linha é duplicada (se o fan-out acontecesse, o teste de unicidade acusaria).
-- 
-- EXEMPLO (real): 2025-01, MTX-500, EAN 7825631219101 (Casillero Cabernet 750 ml): 1.728 garrafas x 750 / 9.000 =
-- 144 Cx9L. Já a linha 2026-05 do MTX-599 (708 garrafas) vira 59 Cx9L, mas com distribuidor_sk = 0.
-- PARTIÇÃO: por mês (coluna mes_referencia). Filtrar o mês na consulta (WHERE mes_referencia BETWEEN ...) faz o
-- BigQuery ler só essas partições. Com poucos dados hoje (menos de 1 MB) o ganho é pequeno; é o desenho que escala.
-- Partições esperadas com os dados atuais: 21 (uma por mês com dados).
-- DROP antes: o BigQuery NÃO deixa o CREATE OR REPLACE mudar a partição de uma tabela que já existe
DROP TABLE IF EXISTS vct_analytics.tbl_fct_sell_out_estoque
;
CREATE OR REPLACE TABLE vct_analytics.tbl_fct_sell_out_estoque
PARTITION BY DATE_TRUNC(mes_referencia, MONTH)
AS
SELECT
  s.ano_mes,
  s.mes_referencia,
  COALESCE(d.distribuidor_sk, 0) AS distribuidor_sk,  -- 0 = NÃO MAPEADO (caso do MTX-599)
  s.cod_distribuidor_mtrix,
  s.ean,
  p.cod_material,
  s.qtd_vendida_garrafas,
  s.estoque_final_garrafas,
  s.qtd_vendida_garrafas * p.cx9l_por_garrafa AS cx9l_vendido,   -- garrafas x (ml / 9000)
  s.estoque_final_garrafas * p.cx9l_por_garrafa AS cx9l_estoque, -- idem, para o estoque do fim do mês
  s.data_ingestao,                                               -- vem do staging
  CURRENT_TIMESTAMP() AS data_processamento                      -- quando ESTA tabela foi gerada
FROM vct_trusted.stg_sell_out AS s
JOIN vct_analytics.tbl_dim_produto AS p ON s.ean = p.ean  -- INNER de propósito: EAN sem cadastro vai para a quarentena
LEFT JOIN vct_analytics.tbl_dim_distribuidor AS d ON s.cod_distribuidor_mtrix = d.cod_distribuidor_mtrix  -- LEFT: não perde o MTX-599
;

-- ---------- tbl_qrt_sell_out_ean_sem_cadastro ----------
-- Arquivo: definitions/gold/tbl_qrt_sell_out_ean_sem_cadastro.sqlx
-- 
-- O QUE FAZ: guarda as linhas do sell-out cujo código de barras (EAN) não existe no cadastro de produtos. É uma
-- tabela de QUARENTENA: o dado fica guardado e visível, mas FORA das contas em Cx9L.
-- GRÃO: o mesmo do stg_sell_out (mês x distribuidor MTrix x EAN).
-- 
-- POR QUE (erro encontrado): o MTrix reporta o EAN 7891234500017 (só no MTX-500, de março a
-- setembro/2026: 7 linhas, 3.912 garrafas), mas ele não está em produtos. Sem o produto não se sabe o volume em ml e,
-- portanto, não dá para converter para Cx9L. Supor 750 ml seria um chute (daria ~326 Cx9L). Decisão confirmada:
-- quarentena. Assim nenhuma linha some em silêncio: 4.314 do staging = 4.307 em tbl_fct_sell_out_estoque + 7 aqui, e o
-- tamanho do problema (3.912 garrafas) pode ser dito em voz alta na reunião.
-- 
-- EXEMPLO (real): a linha "2026-03 | MTX-500 | 7891234500017 | 648 garrafas vendidas | 432 em estoque" está aqui
-- e não aparece em tbl_fct_sell_out_estoque.
-- PARTIÇÃO: por mês (coluna mes_referencia). Filtrar o mês na consulta (WHERE mes_referencia BETWEEN ...) faz o
-- BigQuery ler só essas partições. Com poucos dados hoje (menos de 1 MB) o ganho é pequeno; é o desenho que escala.
-- Partições esperadas com os dados atuais: 7 (uma por mês com dados).
-- DROP antes: o BigQuery NÃO deixa o CREATE OR REPLACE mudar a partição de uma tabela que já existe
DROP TABLE IF EXISTS vct_analytics.tbl_qrt_sell_out_ean_sem_cadastro
;
CREATE OR REPLACE TABLE vct_analytics.tbl_qrt_sell_out_ean_sem_cadastro
PARTITION BY DATE_TRUNC(mes_referencia, MONTH)
AS
SELECT
  s.* EXCEPT (data_processamento),  -- todas as colunas do staging, menos esta (a nossa vem logo abaixo, com a hora desta tabela)
  'EAN sem cadastro em produtos' AS motivo,
  CURRENT_TIMESTAMP() AS data_processamento
FROM vct_trusted.stg_sell_out AS s
LEFT JOIN vct_analytics.tbl_dim_produto AS p ON s.ean = p.ean
WHERE p.ean IS NULL  -- LEFT JOIN + "não achou par" = os EANs sem cadastro
;

-- ---------- tbl_mart_mensal ----------
-- Arquivo: definitions/gold/tbl_mart_mensal.sqlx
-- 
-- O QUE FAZ: junta, no MESMO grão, o sell-in, o sell-out e o estoque, tudo em Cx9L, já com região, marca e as marcas
-- de período. É a tabela de onde saem as 3 consultas do case.
-- GRÃO: um MÊS x um distribuidor x um produto  =>  chave mes_referencia + distribuidor_sk + cod_material.
-- 
-- POR QUE (erros encontrados):
-- (1) Os dois fatos têm grãos diferentes: o sell-in é por nota fiscal (vários por mês) e o sell-out é por mês. Juntar
-- os dois direto DUPLICARIA números (fan-out). Por isso o sell-in é SOMADO ao mês ANTES de juntar.
-- (2) Há meses em que só um dos lados existe: outubro/2026 só tem sell-in (o MTrix acaba em setembro) e o MTX-521
-- não reportou agosto/2026. Por isso o JOIN é FULL OUTER (não perde nenhum lado) e a ausência fica
-- como VAZIO, não como zero: "não reportou" é diferente de "vendeu zero", e zerar distorceria o DOH.
-- (3) Estoque não se soma entre meses (semi-aditivo): aqui ele aparece por mês; quem consultar deve usar um mês só.
-- (4) Linhas "NÃO MAPEADO" (chave 0) misturam o cliente 100999 (sell-in) com o MTX-599 (sell-out): não faz sentido
-- compará-los; use is_nao_mapeado para separar.
-- 
-- EXEMPLO (real): a nota 900991 (61 caixas de MAT3121, março/2025, cliente 100128) soma 30,5 Cx9L na linha
-- (2025-03-01, distribuidor_sk 5, MAT3121). Se o MTrix também reportou esse mês, o sell_out_cx9l da MESMA linha vem
-- preenchido; se não, fica vazio.
-- PARTIÇÃO: por mês (coluna mes_referencia). Filtrar o mês na consulta (WHERE mes_referencia BETWEEN ...) faz o
-- BigQuery ler só essas partições. Com poucos dados hoje (menos de 1 MB) o ganho é pequeno; é o desenho que escala.
-- Partições esperadas com os dados atuais: 22 (uma por mês com dados).
-- DROP antes: o BigQuery NÃO deixa o CREATE OR REPLACE mudar a partição de uma tabela que já existe
DROP TABLE IF EXISTS vct_analytics.tbl_mart_mensal
;
CREATE OR REPLACE TABLE vct_analytics.tbl_mart_mensal
PARTITION BY DATE_TRUNC(mes_referencia, MONTH)
AS
WITH sell_in_mes AS (
  -- Passo 1: soma as notas fiscais por mês (muda o grão de "nota" para "mês" ANTES de juntar)
  SELECT
    mes_referencia, distribuidor_sk, cod_material,
    SUM(qtd_caixas) AS sell_in_caixas,
    SUM(cx9l) AS sell_in_cx9l,
    SUM(valor_liquido_brl) AS sell_in_valor_brl,
    MAX(data_ingestao) AS data_ingestao
  FROM vct_analytics.tbl_fct_sell_in
  GROUP BY mes_referencia, distribuidor_sk, cod_material
),

sell_out_mes AS (
  -- Passo 2: o sell-out já é mensal; só soma caso dois códigos MTrix caiam na mesma chave (ex.: dois "não mapeados")
  SELECT
    mes_referencia, distribuidor_sk, cod_material,
    SUM(qtd_vendida_garrafas) AS sell_out_garrafas,
    SUM(cx9l_vendido) AS sell_out_cx9l,
    SUM(cx9l_estoque) AS estoque_cx9l,
    MAX(data_ingestao) AS data_ingestao
  FROM vct_analytics.tbl_fct_sell_out_estoque
  GROUP BY mes_referencia, distribuidor_sk, cod_material
),

juntos AS (
  -- Passo 3: junta os dois lados. FULL OUTER = fica tudo que existe em qualquer um dos lados.
  SELECT
    COALESCE(i.mes_referencia, o.mes_referencia) AS mes_referencia,
    COALESCE(i.distribuidor_sk, o.distribuidor_sk) AS distribuidor_sk,
    COALESCE(i.cod_material, o.cod_material) AS cod_material,
    i.sell_in_caixas, i.sell_in_cx9l, i.sell_in_valor_brl,
    o.sell_out_garrafas, o.sell_out_cx9l, o.estoque_cx9l,
    -- a data de ingestão mais recente entre os dois lados (COALESCE cobre o caso de só um lado existir)
    GREATEST(COALESCE(i.data_ingestao, o.data_ingestao), COALESCE(o.data_ingestao, i.data_ingestao)) AS data_ingestao
  FROM sell_in_mes AS i
  FULL OUTER JOIN sell_out_mes AS o
    ON i.mes_referencia = o.mes_referencia
   AND i.distribuidor_sk = o.distribuidor_sk
   AND i.cod_material = o.cod_material
)

-- Passo 4: acrescenta calendário, distribuidor e produto (descrições para filtrar e agrupar nas consultas)
SELECT
  j.mes_referencia,
  c.ano_mes, c.ano, c.mes,
  c.is_periodo_comparavel, c.is_mes_parcial,
  j.distribuidor_sk, d.cod_cliente_sap, d.nome_distribuidor, d.regional, d.is_nao_mapeado,
  j.cod_material, p.marca, p.cepa,
  j.sell_in_caixas, j.sell_in_cx9l, j.sell_in_valor_brl,
  j.sell_out_garrafas, j.sell_out_cx9l, j.estoque_cx9l,
  j.data_ingestao,
  CURRENT_TIMESTAMP() AS data_processamento
FROM juntos AS j
LEFT JOIN vct_analytics.tbl_dim_calendario AS c ON j.mes_referencia = c.data  -- o calendário tem o dia 1 de cada mês
LEFT JOIN vct_analytics.tbl_dim_distribuidor AS d ON j.distribuidor_sk = d.distribuidor_sk
LEFT JOIN vct_analytics.tbl_dim_produto AS p ON j.cod_material = p.cod_material
;

-- ============================================================================
-- CONFERÊNCIA: cada linha compara o número obtido com o esperado (calculado nos CSVs originais).
-- A coluna ok deve ser VERDADEIRO em TODAS as linhas. Linhas com ok = falso aparecem primeiro.
-- ============================================================================
WITH testes AS (
  SELECT 'tbl_dim_calendario: linhas' AS teste, CAST(COUNT(*) AS FLOAT64) AS obtido, 730.0 AS esperado FROM vct_analytics.tbl_dim_calendario
  UNION ALL SELECT 'tbl_dim_produto: linhas', COUNT(*), 20 FROM vct_analytics.tbl_dim_produto
  UNION ALL SELECT 'tbl_dim_distribuidor: linhas (12 + NAO MAPEADO)', COUNT(*), 13 FROM vct_analytics.tbl_dim_distribuidor
  UNION ALL SELECT 'tbl_dim_distribuidor: MTX-512 ligado ao 100128', COUNTIF(cod_distribuidor_mtrix = 'MTX-512' AND cod_cliente_sap = '100128'), 1 FROM vct_analytics.tbl_dim_distribuidor
  UNION ALL SELECT 'tbl_dim_distribuidor: MTX-512 NAO ligado ao 100135', COUNTIF(cod_distribuidor_mtrix = 'MTX-512' AND cod_cliente_sap = '100135'), 0 FROM vct_analytics.tbl_dim_distribuidor
  UNION ALL SELECT 'tbl_dim_distribuidor: codigos repetidos', COUNT(*), 0 FROM (SELECT cod_distribuidor_mtrix FROM vct_analytics.tbl_dim_distribuidor WHERE cod_distribuidor_mtrix IS NOT NULL GROUP BY 1 HAVING COUNT(*) > 1)
  UNION ALL SELECT 'tbl_fct_sell_in: linhas', COUNT(*), 8788 FROM vct_analytics.tbl_fct_sell_in
  UNION ALL SELECT 'tbl_fct_sell_in: Cx9L total', ROUND(SUM(cx9l), 3), 572894.5 FROM vct_analytics.tbl_fct_sell_in
  UNION ALL SELECT 'tbl_fct_sell_in: Cx9L das devolucoes', ROUND(SUM(IF(is_devolucao, cx9l, 0)), 3), -356 FROM vct_analytics.tbl_fct_sell_in
  UNION ALL SELECT 'tbl_fct_sell_in: linhas NAO MAPEADO (cliente 100999)', COUNTIF(distribuidor_sk = 0), 9 FROM vct_analytics.tbl_fct_sell_in
  UNION ALL SELECT 'tbl_fct_sell_in: caixas NAO MAPEADO', SUM(IF(distribuidor_sk = 0, qtd_caixas, 0)), 395 FROM vct_analytics.tbl_fct_sell_in
  UNION ALL SELECT 'tbl_fct_sell_in: Cx9L vazio', COUNTIF(cx9l IS NULL), 0 FROM vct_analytics.tbl_fct_sell_in
  UNION ALL SELECT 'tbl_fct_sell_in: data_ingestao vazia', COUNTIF(data_ingestao IS NULL), 0 FROM vct_analytics.tbl_fct_sell_in
  UNION ALL SELECT 'golden: nota 900991 = 30,5 Cx9L', ROUND(SUM(cx9l), 3), 30.5 FROM vct_analytics.tbl_fct_sell_in WHERE num_nf = '900991'
  UNION ALL SELECT 'golden: nota 908780 (100999) = 16 Cx9L', ROUND(SUM(cx9l), 3), 16 FROM vct_analytics.tbl_fct_sell_in WHERE num_nf = '908780' AND distribuidor_sk = 0
  UNION ALL SELECT 'golden: devolucao 908773 = -4 Cx9L', ROUND(SUM(cx9l), 3), -4 FROM vct_analytics.tbl_fct_sell_in WHERE num_nf = '908773'
  UNION ALL SELECT 'tbl_fct_sell_out_estoque: linhas (4.314 - 7)', COUNT(*), 4307 FROM vct_analytics.tbl_fct_sell_out_estoque
  UNION ALL SELECT 'tbl_fct_sell_out_estoque: Cx9L vendido total', ROUND(SUM(cx9l_vendido), 3), 546482 FROM vct_analytics.tbl_fct_sell_out_estoque
  UNION ALL SELECT 'tbl_fct_sell_out_estoque: garrafas vendidas', SUM(qtd_vendida_garrafas), 6655014 FROM vct_analytics.tbl_fct_sell_out_estoque
  UNION ALL SELECT 'tbl_fct_sell_out_estoque: linhas NAO MAPEADO (MTX-599)', COUNTIF(distribuidor_sk = 0), 30 FROM vct_analytics.tbl_fct_sell_out_estoque
  UNION ALL SELECT 'tbl_fct_sell_out_estoque: garrafas NAO MAPEADO', SUM(IF(distribuidor_sk = 0, qtd_vendida_garrafas, 0)), 10734 FROM vct_analytics.tbl_fct_sell_out_estoque
  UNION ALL SELECT 'tbl_fct_sell_out_estoque: estoque set/2026 em Cx9L', ROUND(SUM(IF(ano_mes = '2026-09', cx9l_estoque, 0)), 3), 43435.417 FROM vct_analytics.tbl_fct_sell_out_estoque
  UNION ALL SELECT 'tbl_fct_sell_out_estoque: Cx9L vazio', COUNTIF(cx9l_vendido IS NULL OR cx9l_estoque IS NULL), 0 FROM vct_analytics.tbl_fct_sell_out_estoque
  UNION ALL SELECT 'golden: 2025-01 MTX-500 EAN 7825631219101 = 144 Cx9L', ROUND(SUM(cx9l_vendido), 3), 144 FROM vct_analytics.tbl_fct_sell_out_estoque WHERE ano_mes = '2025-01' AND cod_distribuidor_mtrix = 'MTX-500' AND ean = '7825631219101'
  UNION ALL SELECT 'golden: MTX-599 2026-05 EAN 7816107107737 = 59 Cx9L', ROUND(SUM(cx9l_vendido), 3), 59 FROM vct_analytics.tbl_fct_sell_out_estoque WHERE ano_mes = '2026-05' AND cod_distribuidor_mtrix = 'MTX-599' AND ean = '7816107107737'
  UNION ALL SELECT 'tbl_qrt_sell_out_ean_sem_cadastro: linhas', COUNT(*), 7 FROM vct_analytics.tbl_qrt_sell_out_ean_sem_cadastro
  UNION ALL SELECT 'tbl_qrt_sell_out_ean_sem_cadastro: garrafas', SUM(CAST(qtd_vendida_garrafas AS INT64)), 3912 FROM vct_analytics.tbl_qrt_sell_out_ean_sem_cadastro
  UNION ALL SELECT 'tbl_mart_mensal: linhas', COUNT(*), 4526 FROM vct_analytics.tbl_mart_mensal
  UNION ALL SELECT 'tbl_mart_mensal: sell-in Cx9L = tbl_fct_sell_in', ROUND(SUM(sell_in_cx9l), 3), 572894.5 FROM vct_analytics.tbl_mart_mensal
  UNION ALL SELECT 'tbl_mart_mensal: sell-out Cx9L = fct_sell_out', ROUND(SUM(sell_out_cx9l), 3), 546482 FROM vct_analytics.tbl_mart_mensal
  UNION ALL SELECT 'tbl_mart_mensal: regional ou marca vazia', COUNTIF(regional IS NULL OR marca IS NULL), 0 FROM vct_analytics.tbl_mart_mensal
)
SELECT teste, obtido, esperado, ABS(obtido - esperado) < 0.001 AS ok
FROM testes
ORDER BY ok, teste;

-- ============================================================================
-- CONFERÊNCIA DAS PARTIÇÕES: quantas "gavetas" mensais cada tabela tem (uma por mês com dados).
-- Esperado: sell-in 22 | sell-out 21 | mart 22 | quarentena 7. As tabelas de cadastro não são particionadas (0).
-- Se vier 1 partição chamada __NULL__, há mes_referencia vazio (erro). ok deve ser VERDADEIRO em todas.
-- ============================================================================
WITH esperadas AS (
  SELECT 'tbl_fct_sell_in' AS tabela, 22 AS esperado
  UNION ALL SELECT 'tbl_fct_sell_out_estoque', 21
  UNION ALL SELECT 'tbl_mart_mensal', 22
  UNION ALL SELECT 'tbl_qrt_sell_out_ean_sem_cadastro', 7
),
reais AS (
  SELECT table_name AS tabela, COUNT(*) AS particoes, COUNTIF(partition_id = '__NULL__') AS particoes_nulas
  FROM vct_analytics.INFORMATION_SCHEMA.PARTITIONS
  GROUP BY table_name
)
SELECT e.tabela, IFNULL(r.particoes, 0) AS particoes, e.esperado, IFNULL(r.particoes_nulas, 0) AS particoes_nulas,
       IFNULL(r.particoes, 0) = e.esperado AND IFNULL(r.particoes_nulas, 0) = 0 AS ok
FROM esperadas AS e
LEFT JOIN reais AS r USING (tabela)
ORDER BY ok, tabela;
