-- ============================================================================
-- SCRIPT MANUAL DAS CONSULTAS (a), (b) e (c): cria 3 VIEWS no dataset vct_analytics direto no BigQuery (sem Dataform).
-- GERADO A PARTIR de dataform/definitions/analises/*.sqlx (mesma lógica; não editar à mão).
--
-- PRÉ-REQUISITO: o script dos MARTS já rodou (tbl_mart_mensal, tbl_dim_calendario e tbl_dim_distribuidor existem).
-- COMO USAR: no BigQuery, selecione o projeto correto no topo, abra uma consulta nova, cole TUDO e execute.
-- View não guarda dados: o cálculo roda quando você a consulta. Rodar de novo recria cada view, sem duplicar.
-- OBS: os testes automáticos (assertions) só existem no Dataform; aqui há a conferência no fim.
-- ============================================================================

-- ---------- vw_consulta_a_sell_in_sell_out_2026_x_2025 ----------
-- Arquivo: definitions/analises/vw_consulta_a_sell_in_sell_out_2026_x_2025.sqlx
-- 
-- CONSULTA (a) DO CASE: sell-in e sell-out, em Cx9L, por mês, regional, distribuidor e marca, 2026 lado a lado com 2025.
-- Pergunta de negócio: "Estamos vendendo mais ou menos que no ano passado, e onde?"
-- 
-- O QUE FAZ: para cada mês (jan a set), regional, distribuidor e marca, mostra o volume de 2026 e o de 2025 na mesma linha,
-- para sell-in e sell-out, e a variação percentual entre os dois anos.
-- GRÃO: um MÊS x um distribuidor x uma MARCA  =>  chave mes + distribuidor_sk + marca (a regional é consequência do distribuidor).
-- 
-- POR QUE (erros encontrados):
-- (1) Comparar o ano inteiro seria injusto: out/2026 tem só meio mês de sell-in (extração do SAP em 15/10) e o MTrix acaba em
-- setembro. Por isso só entram jan a set nos dois anos (regra ainda A CONFIRMAR). A regra mora em
-- tbl_dim_calendario (is_periodo_comparavel); esta consulta só a usa.
-- (2) Vazio não é zero: se o distribuidor não vendeu em 2025, o volume de 2025 fica VAZIO e a variação também.
-- Dividir por zero daria "infinito"; SAFE_DIVIDE devolve vazio. Por isso as somas usam SUM(IF(...)) sem trocar vazio por 0.
-- (3) Cliente 100999 e MTX-599 não têm cadastro (problemas 3 e 5): aparecem como "NÃO MAPEADO" (is_nao_mapeado = verdadeiro),
-- não somem dos totais. Atenção: sell-in e sell-out dessa linha são de entidades diferentes; não compare os dois lados nela.
-- (4) Devolução entra com sinal (sell-in líquido). Para o sell-in bruto, é preciso voltar a tbl_fct_sell_in.
-- 
-- EXEMPLO (real): março, regional Sul, Delta Comercial de Bebidas, marca Casillero del Diablo:
-- sell-in 2026 = 1.178 Cx9L e 2025 = 1.005 Cx9L  =>  variação = (1.178 - 1.005) / 1.005 = +17,2%.
-- Valores esperados dos totais (jan a set, MEDIDO nos CSVs): sell-in 2025 = 222.130 e 2026 = 230.447 Cx9L;
-- sell-out 2025 = 215.013,5 e 2026 = 238.988 Cx9L.
-- 
-- COMO AJUSTAR AO VIVO:
-- "só a regional Sul"      => acrescente  AND regional = 'Sul'  no WHERE
-- "incluir outubro"        => troque a data final do filtro por DATE '2026-10-01' e apague is_periodo_comparavel (out/26 é PARCIAL)
-- "sem devoluções"         => volte à tbl_fct_sell_in com  WHERE NOT is_devolucao  (o mart já soma devolução)
-- "em garrafas / litros"   => troque a coluna de Cx9L pelas colunas de garrafas ou aplique o coeficiente de tbl_dim_produto
CREATE OR REPLACE VIEW vct_analytics.vw_consulta_a_sell_in_sell_out_2026_x_2025
AS
WITH base AS (
  SELECT
    mes,                                -- número do mês (1 a 9)
    regional,
    distribuidor_sk,
    nome_distribuidor,
    is_nao_mapeado,
    marca,
    -- SUM(IF(ano = X, volume, NULL)) soma só o ano X; se não houver nenhuma linha, o resultado fica VAZIO (e não 0)
    SUM(IF(ano = 2026, sell_in_cx9l,  NULL)) AS sell_in_2026,
    SUM(IF(ano = 2025, sell_in_cx9l,  NULL)) AS sell_in_2025,
    SUM(IF(ano = 2026, sell_out_cx9l, NULL)) AS sell_out_2026,
    SUM(IF(ano = 2025, sell_out_cx9l, NULL)) AS sell_out_2025
  FROM vct_analytics.tbl_mart_mensal
  -- filtro na coluna de PARTIÇÃO (mes_referencia): o BigQuery lê só jan/2025 a set/2026
  WHERE mes_referencia BETWEEN DATE '2025-01-01' AND DATE '2026-09-01'
    AND is_periodo_comparavel  -- só jan a set: remove out a dez/2025
  GROUP BY mes, regional, distribuidor_sk, nome_distribuidor, is_nao_mapeado, marca
)

SELECT
  mes,
  regional,
  distribuidor_sk,
  nome_distribuidor,
  is_nao_mapeado,
  marca,
  sell_in_2026,
  sell_in_2025,
  -- variação = (2026 - 2025) / 2025; SAFE_DIVIDE devolve VAZIO se 2025 for 0 ou vazio (em vez de dar erro)
  SAFE_DIVIDE(sell_in_2026 - sell_in_2025, sell_in_2025) AS var_sell_in_pct,
  sell_out_2026,
  sell_out_2025,
  SAFE_DIVIDE(sell_out_2026 - sell_out_2025, sell_out_2025) AS var_sell_out_pct,
  CURRENT_TIMESTAMP() AS data_processamento  -- quando a consulta foi lida (é uma view, calcula na hora)
FROM base
;

-- ---------- vw_consulta_b_doh_set_2026 ----------
-- Arquivo: definitions/analises/vw_consulta_b_doh_set_2026.sqlx
-- 
-- CONSULTA (b) DO CASE: DOH (Days On Hand, cobertura de estoque) no fim de setembro/2026, por distribuidor e marca.
-- Pergunta de negócio: "Se cada distribuidor continuar vendendo nesse ritmo, em quantos dias o estoque acaba?"
-- 
-- O QUE FAZ: pega o estoque do fim de set/2026, calcula o ritmo de venda por dia (jul a set) e divide um pelo outro.
-- GRÃO: um DISTRIBUIDOR x uma MARCA  =>  chave distribuidor_sk + marca.
-- 
-- A REGRA (ainda A CONFIRMAR):
-- DOH = estoque de set/2026 / ( venda de jul+ago+set / dias dos meses em que o distribuidor REPORTOU )
-- tudo em Cx9L; SOMA primeiro (distribuidor x marca) e DIVIDE depois (nunca média de DOHs).
-- 
-- POR QUE (erros encontrados):
-- (1) Mês faltante: a Teta Bebidas Nordeste (MTX-521) não reportou agosto/2026. Se agosto valesse zero, o ritmo cairia e o
-- DOH ficaria falsamente alto. Por isso o divisor soma só os dias dos meses reportados (61 dias em vez de 92 para ela).
-- (2) Garrafas de 375 ml e de 750 ml: em garrafas não dá para somar nem comparar; por isso tudo está em Cx9L.
-- (3) Venda zero: dividir por zero daria "infinito". SAFE_DIVIDE devolve vazio e a coluna leitura mostra "sem giro".
-- (4) Linhas sem cadastro (MTX-599, "NÃO MAPEADO") continuam aparecendo, marcadas; já o EAN 7891234500017 (7 linhas, 3.912 garrafas
-- do MTX-500) está em quarentena (tbl_qrt_...) e NÃO entra aqui: o estoque e a venda do MTX-500 ficam um pouco subestimados.
-- 
-- EXEMPLO (real): Zeta Atacadista, marca Trivento Reserve: estoque set/26 = 22,583 Cx9L; venda jul-set = 138,5 Cx9L em 92 dias
-- (1,505 Cx9L/dia)  =>  DOH = 22,583 / 1,505 = 15,0 dias (o menor da base).
-- Valores esperados (MEDIDO nos CSVs): 96 linhas; estoque total de set/26 = 43.435,417 Cx9L; nenhuma linha sem giro;
-- só a Teta Bebidas Nordeste tem dias <> 92 (61).
-- 
-- COMO AJUSTAR AO VIVO:
-- "janela de 2 meses"   => mude a lista de meses (as duas datas do BETWEEN em venda e dias); os dias se recalculam sozinhos
-- "outro mês de estoque" => troque DATE '2026-09-01' (e a janela de venda, para terminar no mesmo mês)
-- "só uma regional"     => WHERE regional = 'Sul' no SELECT final
-- "os 5 piores"         => ORDER BY doh_dias DESC LIMIT 5 (ao consultar a view)
CREATE OR REPLACE VIEW vct_analytics.vw_consulta_b_doh_set_2026
AS
WITH estoque AS (
  -- Passo 1: foto do estoque no fim de setembro (soma dos produtos da marca, por distribuidor)
  SELECT
    distribuidor_sk,
    marca,
    SUM(estoque_cx9l) AS estoque_cx9l
  FROM vct_analytics.tbl_mart_mensal
  WHERE mes_referencia = DATE '2026-09-01'  -- filtro na coluna de partição
    AND estoque_cx9l IS NOT NULL            -- linhas só com sell-in (sem estoque) ficam de fora
  GROUP BY distribuidor_sk, marca
),

venda AS (
  -- Passo 2: quanto cada distribuidor vendeu da marca nos 3 últimos meses (jul, ago, set)
  SELECT
    distribuidor_sk,
    marca,
    SUM(sell_out_cx9l) AS venda_3m_cx9l
  FROM vct_analytics.tbl_mart_mensal
  WHERE mes_referencia BETWEEN DATE '2026-07-01' AND DATE '2026-09-01'
  GROUP BY distribuidor_sk, marca
),

meses_reportados AS (
  -- Passo 3: em quais meses cada distribuidor REPORTOU sell-out (qualquer produto). Mês sem reporte não conta no divisor.
  SELECT DISTINCT distribuidor_sk, mes_referencia
  FROM vct_analytics.tbl_mart_mensal
  WHERE mes_referencia BETWEEN DATE '2026-07-01' AND DATE '2026-09-01'
    AND sell_out_cx9l IS NOT NULL
),

dias AS (
  -- Passo 4: soma os dias reais desses meses (jul = 31, ago = 31, set = 30). O dim_calendario já traz dias_no_mes.
  SELECT
    r.distribuidor_sk,
    COUNT(*) AS meses_reportados,
    SUM(c.dias_no_mes) AS dias_considerados
  FROM meses_reportados AS r
  JOIN vct_analytics.tbl_dim_calendario AS c ON r.mes_referencia = c.data
  GROUP BY r.distribuidor_sk
)

-- Passo 5: junta tudo e divide. LEFT JOIN: um distribuidor com estoque mas sem venda continua na lista.
SELECT
  e.distribuidor_sk,
  d.nome_distribuidor,
  d.regional,
  d.is_nao_mapeado,
  e.marca,
  e.estoque_cx9l,
  v.venda_3m_cx9l,
  x.meses_reportados,
  x.dias_considerados,
  -- DOH = estoque / (venda / dias). O SAFE_DIVIDE de dentro dá vazio se não houver dias; o de fora, se a venda for 0.
  SAFE_DIVIDE(e.estoque_cx9l, SAFE_DIVIDE(v.venda_3m_cx9l, x.dias_considerados)) AS doh_dias,
  CASE
    WHEN x.dias_considerados IS NULL THEN 'sem sell-out reportado na janela'
    WHEN COALESCE(v.venda_3m_cx9l, 0) = 0 THEN 'sem giro'  -- estoque parado: DOH indefinido (não é infinito nem zero)
    WHEN x.dias_considerados < 92 THEN 'meses faltantes: dias só dos meses reportados'
    ELSE 'ok'
  END AS leitura,
  CURRENT_TIMESTAMP() AS data_processamento
FROM estoque AS e
LEFT JOIN venda AS v USING (distribuidor_sk, marca)
LEFT JOIN dias AS x USING (distribuidor_sk)
JOIN vct_analytics.tbl_dim_distribuidor AS d USING (distribuidor_sk)
;

-- ---------- vw_consulta_c_crescimento_estoque_2026 ----------
-- Arquivo: definitions/analises/vw_consulta_c_crescimento_estoque_2026.sqlx
-- 
-- CONSULTA (c) DO CASE: onde o estoque mais cresceu em 2026.
-- Pergunta de negócio: "Quem comprou mais do que vendeu e está acumulando estoque?"
-- 
-- O QUE FAZ: para cada distribuidor e marca, mostra DUAS visões do mesmo fenômeno e a diferença entre elas:
-- fluxo     = sell-in - sell-out, de jan a set/2026 (o que entrou menos o que saiu)
-- variação  = estoque de set/2026 - estoque de dez/2025 (o que o estoque realmente mostra)
-- resíduo   = variação - fluxo (o que o fluxo NÃO explica; em teoria seria zero)
-- e classifica do maior para o menor crescimento (coluna ranking).
-- GRÃO: um DISTRIBUIDOR x uma MARCA  =>  chave distribuidor_sk + marca.
-- 
-- POR QUE (regra ainda A CONFIRMAR): olhar só uma visão engana. O fluxo ignora devoluções, mês que o distribuidor não reportou
-- e produto sem cadastro; a variação depende de duas fotos de estoque. Se as duas visões batem, o número é confiável;
-- se não batem, o RESÍDUO aponta onde investigar. Também por isso o resultado NÃO esconde o resíduo.
-- (1) Sem estoque em dez/25 ou set/26 (distribuidor ou marca que não reportou): a variação fica VAZIA e a linha não entra no ranking
-- (não se inventa estoque zero). A coluna observacao diz o motivo.
-- (2) "NÃO MAPEADO" mistura o cliente 100999 (sell-in) com o MTX-599 (sell-out): são entidades diferentes, então a linha aparece
-- mas fica fora do ranking.
-- 
-- EXEMPLO (real): Gama Distribuição, marca Reservado: estoque dez/25 = 800,667 e set/26 = 1.778,833 Cx9L  =>  variação = +978,167.
-- Já o fluxo (sell-in - sell-out em jan-set) é -262,0  =>  resíduo = +1.240,167. Ou seja: o estoque subiu 978 Cx9L, mas as compras
-- menos as vendas dizem que ele deveria ter caído 262. Esse tipo de linha é o que se leva para o negócio investigar.
-- Valores esperados (MEDIDO nos CSVs): 103 linhas (89 com variação); soma do fluxo = -8.541; soma da variação = -8.535,458;
-- soma do resíduo = -587,458; 1º do ranking = Gama Distribuição / Reservado (+978,167).
-- 
-- COMO AJUSTAR AO VIVO:
-- "top 5"                 => SELECT * FROM <esta view> WHERE ranking <= 5 ORDER BY ranking
-- "só a regional Sul"     => acrescente AND regional = 'Sul' (e o ranking se recalcula só entre elas se estiver no mesmo WHERE da CTE)
-- "base em jun/26"        => troque em TRÊS pontos, para fluxo e variação cobrirem o MESMO período (jul a set):
-- (1) o limite inferior do WHERE: DATE '2025-12-01' => DATE '2026-06-01'
-- (2) a foto inicial: DATE '2025-12-01' => DATE '2026-06-01' (a coluna estoque_dez_2025_cx9l passa a guardar jun/26)
-- (3) o fluxo: AND mes <= 9  =>  AND mes BETWEEN 7 AND 9
-- Trocar só a data deixa o fluxo somando jan a set e a variação cobrindo jun a set: o resíduo perde o sentido.
-- "só quem cresceu"       => WHERE variacao_estoque_cx9l > 0
CREATE OR REPLACE VIEW vct_analytics.vw_consulta_c_crescimento_estoque_2026
AS
WITH por_grupo AS (
  SELECT
    distribuidor_sk,
    marca,
    -- FLUXO: só 2026, jan a set. COALESCE(x, 0) porque aqui, para somar, um lado vazio vale 0 (ex.: mês sem sell-in)
    SUM(IF(ano = 2026 AND mes <= 9, COALESCE(sell_in_cx9l, 0) - COALESCE(sell_out_cx9l, 0), 0)) AS fluxo_cx9l,
    -- ESTOQUE: uma foto de cada ponto. Sem NULL no ELSE: se o distribuidor não reportou, o resultado fica VAZIO (e não 0)
    SUM(IF(mes_referencia = DATE '2026-09-01', estoque_cx9l, NULL)) AS estoque_set_2026_cx9l,
    SUM(IF(mes_referencia = DATE '2025-12-01', estoque_cx9l, NULL)) AS estoque_dez_2025_cx9l
  FROM vct_analytics.tbl_mart_mensal
  WHERE mes_referencia BETWEEN DATE '2025-12-01' AND DATE '2026-09-01'  -- filtro na coluna de partição
  GROUP BY distribuidor_sk, marca
),

calculado AS (
  SELECT
    g.distribuidor_sk,
    d.nome_distribuidor,
    d.regional,
    d.is_nao_mapeado,
    g.marca,
    g.fluxo_cx9l,
    g.estoque_dez_2025_cx9l,
    g.estoque_set_2026_cx9l,
    -- variação = estoque final - estoque inicial; vazio se qualquer das duas fotos estiver vazia
    g.estoque_set_2026_cx9l - g.estoque_dez_2025_cx9l AS variacao_estoque_cx9l,
    -- só entra no ranking quem tem as duas fotos E é um distribuidor de verdade
    (g.estoque_set_2026_cx9l IS NOT NULL AND g.estoque_dez_2025_cx9l IS NOT NULL AND NOT d.is_nao_mapeado) AS entra_no_ranking
  FROM por_grupo AS g
  JOIN vct_analytics.tbl_dim_distribuidor AS d USING (distribuidor_sk)
)

SELECT
  distribuidor_sk,
  nome_distribuidor,
  regional,
  is_nao_mapeado,
  marca,
  fluxo_cx9l,
  estoque_dez_2025_cx9l,
  estoque_set_2026_cx9l,
  variacao_estoque_cx9l,
  -- resíduo = o que a variação mostra menos o que o fluxo explica (vazio se não há variação)
  variacao_estoque_cx9l - fluxo_cx9l AS residuo_cx9l,
  -- ranking 1 = maior crescimento de estoque. Fora do ranking: vazio.
  IF(entra_no_ranking, RANK() OVER (PARTITION BY entra_no_ranking ORDER BY variacao_estoque_cx9l DESC), NULL) AS ranking,
  CASE
    WHEN is_nao_mapeado THEN 'NÃO MAPEADO: sell-in e sell-out são de entidades diferentes; fora do ranking'
    WHEN estoque_dez_2025_cx9l IS NULL AND estoque_set_2026_cx9l IS NULL THEN 'sem estoque reportado em dez/25 e em set/26'
    WHEN estoque_dez_2025_cx9l IS NULL THEN 'sem estoque em dez/25: variação indefinida'
    WHEN estoque_set_2026_cx9l IS NULL THEN 'sem estoque em set/26: variação indefinida'
    ELSE 'ok'
  END AS observacao,
  CURRENT_TIMESTAMP() AS data_processamento
FROM calculado
;

-- ============================================================================
-- CONFERÊNCIA: cada linha compara o número obtido com o esperado (calculado nos CSVs originais por uma réplica em Python).
-- A coluna ok deve ser VERDADEIRO em TODAS as linhas (tolerância 0,01). Linhas com ok = falso aparecem primeiro.
-- ============================================================================
WITH testes AS (
  -- ---------- (a) ----------
  SELECT 'a: linhas' AS teste, CAST(COUNT(*) AS FLOAT64) AS obtido, 877.0 AS esperado FROM vct_analytics.vw_consulta_a_sell_in_sell_out_2026_x_2025
  UNION ALL SELECT 'a: sell-in 2025 (Cx9L)', SUM(sell_in_2025), 222130 FROM vct_analytics.vw_consulta_a_sell_in_sell_out_2026_x_2025
  UNION ALL SELECT 'a: sell-in 2026 (Cx9L)', SUM(sell_in_2026), 230447 FROM vct_analytics.vw_consulta_a_sell_in_sell_out_2026_x_2025
  UNION ALL SELECT 'a: sell-out 2025 (Cx9L)', SUM(sell_out_2025), 215013.5 FROM vct_analytics.vw_consulta_a_sell_in_sell_out_2026_x_2025
  UNION ALL SELECT 'a: sell-out 2026 (Cx9L)', SUM(sell_out_2026), 238988 FROM vct_analytics.vw_consulta_a_sell_in_sell_out_2026_x_2025
  UNION ALL SELECT 'a: sell-in 2026 NAO MAPEADO', SUM(IF(is_nao_mapeado, sell_in_2026, 0)), 351.5 FROM vct_analytics.vw_consulta_a_sell_in_sell_out_2026_x_2025
  UNION ALL SELECT 'a: sell-out 2026 NAO MAPEADO', SUM(IF(is_nao_mapeado, sell_out_2026, 0)), 886.5 FROM vct_analytics.vw_consulta_a_sell_in_sell_out_2026_x_2025
  UNION ALL SELECT 'a: linhas com 2026 mas sem 2025 (variacao vazia)', COUNTIF(sell_in_2026 IS NOT NULL AND sell_in_2025 IS NULL), 47 FROM vct_analytics.vw_consulta_a_sell_in_sell_out_2026_x_2025
  UNION ALL SELECT 'a: exemplo mar / Delta / Casillero: sell-in 2026', SUM(sell_in_2026), 1178 FROM vct_analytics.vw_consulta_a_sell_in_sell_out_2026_x_2025 WHERE mes = 3 AND distribuidor_sk = 4 AND marca = 'Casillero del Diablo'
  UNION ALL SELECT 'a: exemplo mar / Delta / Casillero: sell-in 2025', SUM(sell_in_2025), 1005 FROM vct_analytics.vw_consulta_a_sell_in_sell_out_2026_x_2025 WHERE mes = 3 AND distribuidor_sk = 4 AND marca = 'Casillero del Diablo'
  UNION ALL SELECT 'a: exemplo: variacao sell-in (x100, 1 casa)', ROUND(MAX(var_sell_in_pct) * 100, 1), 17.2 FROM vct_analytics.vw_consulta_a_sell_in_sell_out_2026_x_2025 WHERE mes = 3 AND distribuidor_sk = 4 AND marca = 'Casillero del Diablo'
  -- ---------- (b) ----------
  UNION ALL SELECT 'b: linhas', COUNT(*), 96 FROM vct_analytics.vw_consulta_b_doh_set_2026
  UNION ALL SELECT 'b: estoque total set/2026 (Cx9L)', SUM(estoque_cx9l), 43435.417 FROM vct_analytics.vw_consulta_b_doh_set_2026
  UNION ALL SELECT 'b: linhas sem giro', COUNTIF(leitura = 'sem giro'), 0 FROM vct_analytics.vw_consulta_b_doh_set_2026
  UNION ALL SELECT 'b: distribuidores com dias <> 92', COUNT(DISTINCT IF(dias_considerados <> 92, distribuidor_sk, NULL)), 1 FROM vct_analytics.vw_consulta_b_doh_set_2026
  UNION ALL SELECT 'b: dias considerados da Teta (MTX-521, sem agosto)', MAX(IF(distribuidor_sk = 8, dias_considerados, NULL)), 61 FROM vct_analytics.vw_consulta_b_doh_set_2026
  UNION ALL SELECT 'b: linhas da Teta com aviso de mes faltante', COUNTIF(leitura LIKE 'meses faltantes%'), 8 FROM vct_analytics.vw_consulta_b_doh_set_2026
  UNION ALL SELECT 'b: exemplo Zeta / Trivento: DOH (dias)', ROUND(MAX(doh_dias), 1), 15.0 FROM vct_analytics.vw_consulta_b_doh_set_2026 WHERE distribuidor_sk = 6 AND marca = 'Trivento Reserve'
  UNION ALL SELECT 'b: menor DOH da base (dias)', ROUND(MIN(doh_dias), 1), 15.0 FROM vct_analytics.vw_consulta_b_doh_set_2026
  -- ---------- (c) ----------
  UNION ALL SELECT 'c: linhas', COUNT(*), 103 FROM vct_analytics.vw_consulta_c_crescimento_estoque_2026
  UNION ALL SELECT 'c: linhas com variacao', COUNTIF(variacao_estoque_cx9l IS NOT NULL), 89 FROM vct_analytics.vw_consulta_c_crescimento_estoque_2026
  UNION ALL SELECT 'c: linhas no ranking', COUNTIF(ranking IS NOT NULL), 89 FROM vct_analytics.vw_consulta_c_crescimento_estoque_2026
  UNION ALL SELECT 'c: soma do fluxo (Cx9L)', SUM(fluxo_cx9l), -8541 FROM vct_analytics.vw_consulta_c_crescimento_estoque_2026
  UNION ALL SELECT 'c: soma da variacao (Cx9L)', SUM(variacao_estoque_cx9l), -8535.458 FROM vct_analytics.vw_consulta_c_crescimento_estoque_2026
  UNION ALL SELECT 'c: soma do residuo (Cx9L)', SUM(residuo_cx9l), -587.458 FROM vct_analytics.vw_consulta_c_crescimento_estoque_2026
  UNION ALL SELECT 'c: 1o do ranking e Gama / Reservado', COUNTIF(ranking = 1 AND nome_distribuidor = 'Gama Distribuição' AND marca = 'Reservado'), 1 FROM vct_analytics.vw_consulta_c_crescimento_estoque_2026
  UNION ALL SELECT 'c: variacao do 1o (Gama / Reservado)', SUM(IF(ranking = 1, variacao_estoque_cx9l, 0)), 978.167 FROM vct_analytics.vw_consulta_c_crescimento_estoque_2026
  UNION ALL SELECT 'c: fluxo do 1o (Gama / Reservado)', SUM(IF(ranking = 1, fluxo_cx9l, 0)), -262 FROM vct_analytics.vw_consulta_c_crescimento_estoque_2026
)
SELECT teste, obtido, esperado, ABS(obtido - esperado) < 0.01 AS ok
FROM testes
ORDER BY ok, teste;
