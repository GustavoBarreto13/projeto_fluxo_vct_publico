-- ============================================================================
-- SCRIPT MANUAL DA CONSULTA (b2), DOH FUTURO: cria 1 VIEW no dataset vct_analytics direto no BigQuery (sem Dataform).
-- GERADO A PARTIR de dataform/definitions/analises/vw_consulta_b2_doh_futuro_set_2026.sqlx (mesma lógica; não editar à mão).
--
-- PRÉ-REQUISITO: o script das consultas (a), (b) e (c) já rodou (a b2 lê a view da consulta b).
-- COMO USAR: no BigQuery, selecione o projeto correto no topo, abra uma consulta nova, cole TUDO e execute.
-- OBS: os testes automáticos (assertions) só existem no Dataform; aqui há a conferência no fim.
-- ============================================================================

-- Arquivo: definitions/analises/vw_consulta_b2_doh_futuro_set_2026.sqlx
-- 
-- CONSULTA (b2), VARIAÇÃO DA (b): DOH "olhando para a frente" no fim de setembro/2026, por distribuidor e marca.
-- Pergunta de negócio: "O estoque de setembro vai ser vendido em out, nov e dez, que vendem mais. Quantos dias ele dura
-- se o fim de 2026 repetir o fim de 2025, já com o crescimento deste ano?"
-- 
-- O QUE FAZ: parte da consulta (b) (mesmo estoque, mesmo DOH "para trás") e troca o ritmo de venda do divisor:
-- ritmo PASSADO (b)  = venda de jul a set/2026 por dia
-- ritmo FUTURO (b2)  = venda de out a dez/2025 por dia  x  crescimento da regional (jan-set/2026 contra jan-set/2025)
-- DOH futuro         = estoque de set/2026 / ritmo futuro
-- GRÃO: um DISTRIBUIDOR x uma MARCA  =>  chave distribuidor_sk + marca (o mesmo da consulta b).
-- 
-- POR QUE (o que foi encontrado nos dados):
-- (1) Sazonalidade: em 2025, out a dez venderam em média 30.827 Cx9L por mês, contra 26.012 em jul a set (+18,5%).
-- O DOH da (b) usa jul a set, então supõe um ritmo menor do que o que vem pela frente: ele é OTIMISTA.
-- (2) Crescimento: o sell-out de jan a set/2026 cresceu 11,2% sobre 2025. Usar out a dez/2025 sem corrigir subestimaria a venda.
-- O fator é por REGIONAL (6 regionais), e não por distribuidor x marca, porque combinações pequenas dariam fatores instáveis.
-- (3) Mês faltante: como na (b), o divisor soma só os dias dos meses em que o distribuidor reportou em out a dez/2025.
-- 
-- SUPOSIÇÕES (A CONFIRMAR com a VCT):
-- o fim de 2026 repete o formato do fim de 2025 (mesma sazonalidade), corrigido pelo crescimento da regional;
-- a demanda média de out a dez vale para todo o estoque (se o DOH passar de ~92 dias, o estoque entra em janeiro, que vende menos:
-- nesses casos o DOH futuro fica um pouco pessimista).
-- não é previsão estatística: é uma projeção simples, fácil de explicar e de auditar.
-- 
-- EXEMPLO (real): Zeta Atacadista, marca Trivento Reserve: DOH passado 15,0 dias (consulta b); DOH futuro 7,3 dias.
-- O estoque é o mesmo; o que muda é o ritmo: no fim do ano essa combinação vende cerca do dobro do que vendeu em jul a set.
-- Valores esperados (MEDIDO nos CSVs por réplica em Python): 96 linhas; 91 com DOH futuro; as 5 sem base são do NÃO MAPEADO
-- (MTX-599, que só reporta desde mai/2026). Nas 91: DOH Brasil passa de 44,9 para 38,8 dias; abaixo de 30 dias passam de 8 para 13.
-- Fator por regional: RJ/ES 1,216; Centro-Oeste 1,197; SP 1,129; MG 1,062; Sul 1,057; Nordeste 1,006.
-- 
-- COMO AJUSTAR AO VIVO:
-- "fator único Brasil"         => no passo 2, tire a coluna regional do SELECT e do GROUP BY; no passo 5, troque
-- "LEFT JOIN fator AS f USING (regional)" por "CROSS JOIN fator AS f"
-- "sem corrigir o crescimento" => no passo 5, troque f.fator_crescimento por 1
-- "base = mesmo trimestre"     => troque as datas de out a dez/2025 (passos 3 e 4) pelos meses desejados
CREATE OR REPLACE VIEW vct_analytics.vw_consulta_b2_doh_futuro_set_2026
AS
WITH base_b AS (
  -- Passo 1: reaproveita a consulta (b): estoque de set/2026 e o DOH "para trás". Assim as duas nunca divergem no estoque.
  SELECT distribuidor_sk, nome_distribuidor, regional, is_nao_mapeado, marca, estoque_cx9l, doh_dias
  FROM vct_analytics.vw_consulta_b_doh_set_2026
),

fator AS (
  -- Passo 2: crescimento do sell-out de cada regional, jan a set/2026 contra jan a set/2025 (meses comparáveis).
  -- Ex.: fator 1,129 = a regional vendeu 12,9% a mais em 2026.
  SELECT
    regional,
    SAFE_DIVIDE(SUM(IF(ano = 2026, sell_out_cx9l, NULL)),
                SUM(IF(ano = 2025, sell_out_cx9l, NULL))) AS fator_crescimento
  FROM vct_analytics.tbl_mart_mensal
  WHERE mes_referencia BETWEEN DATE '2025-01-01' AND DATE '2026-09-01'
    AND is_periodo_comparavel       -- só jan a set, nos dois anos
  GROUP BY regional
),

venda_base AS (
  -- Passo 3: quanto o distribuidor vendeu da marca em out, nov e dez/2025 (o "mesmo período" que o estoque vai atender)
  SELECT
    distribuidor_sk,
    marca,
    SUM(sell_out_cx9l) AS venda_out_dez_2025_cx9l
  FROM vct_analytics.tbl_mart_mensal
  WHERE mes_referencia BETWEEN DATE '2025-10-01' AND DATE '2025-12-01'
  GROUP BY distribuidor_sk, marca
),

dias_base AS (
  -- Passo 4: dias dos meses em que o distribuidor REPORTOU em out a dez/2025 (out = 31, nov = 30, dez = 31; total 92)
  SELECT
    r.distribuidor_sk,
    SUM(c.dias_no_mes) AS dias_base
  FROM (
    SELECT DISTINCT distribuidor_sk, mes_referencia
    FROM vct_analytics.tbl_mart_mensal
    WHERE mes_referencia BETWEEN DATE '2025-10-01' AND DATE '2025-12-01'
      AND sell_out_cx9l IS NOT NULL
  ) AS r
  JOIN vct_analytics.tbl_dim_calendario AS c ON r.mes_referencia = c.data
  GROUP BY r.distribuidor_sk
),

projecao AS (
  -- Passo 5: ritmo diário projetado = (venda de out-dez/2025 / dias) x fator de crescimento da regional
  SELECT
    b.*,
    v.venda_out_dez_2025_cx9l,
    x.dias_base,
    f.fator_crescimento,
    SAFE_DIVIDE(v.venda_out_dez_2025_cx9l, x.dias_base) * f.fator_crescimento AS venda_dia_projetada_cx9l
  FROM base_b AS b
  LEFT JOIN venda_base AS v USING (distribuidor_sk, marca)   -- LEFT: sem histórico, a linha fica (com aviso)
  LEFT JOIN dias_base AS x USING (distribuidor_sk)
  LEFT JOIN fator AS f USING (regional)
)

-- Passo 6: DOH futuro e a comparação com o DOH passado
SELECT
  distribuidor_sk,
  nome_distribuidor,
  regional,
  is_nao_mapeado,
  marca,
  estoque_cx9l,
  doh_dias AS doh_passado_dias,                                        -- o da consulta (b): ritmo de jul a set/2026
  venda_out_dez_2025_cx9l,
  dias_base,
  fator_crescimento,
  venda_dia_projetada_cx9l,
  SAFE_DIVIDE(estoque_cx9l, venda_dia_projetada_cx9l) AS doh_futuro_dias, -- ritmo projetado de out a dez/2026
  SAFE_DIVIDE(estoque_cx9l, venda_dia_projetada_cx9l) - doh_dias AS diferenca_dias, -- negativo = dura menos do que a (b) dizia
  CASE
    WHEN is_nao_mapeado THEN 'NÃO MAPEADO: só reporta desde mai/2026; sem base para projetar'
    WHEN COALESCE(venda_out_dez_2025_cx9l, 0) = 0 THEN 'sem venda em out-dez/2025: sem base para projetar'
    WHEN dias_base < 92 THEN 'meses faltantes na base: dias só dos meses reportados'
    ELSE 'ok'
  END AS leitura,
  CURRENT_TIMESTAMP() AS data_processamento
FROM projecao
;

-- ============================================================================
-- CONFERÊNCIA: cada linha compara o número obtido com o esperado (calculado nos CSVs originais por uma réplica em Python).
-- A coluna ok deve ser VERDADEIRO em TODAS as linhas (tolerância 0,05). Linhas com ok = falso aparecem primeiro.
-- ============================================================================
WITH testes AS (
  SELECT 'b2: linhas' AS teste, CAST(COUNT(*) AS FLOAT64) AS obtido, 96.0 AS esperado FROM vct_analytics.vw_consulta_b2_doh_futuro_set_2026
  UNION ALL SELECT 'b2: linhas com DOH futuro', COUNTIF(doh_futuro_dias IS NOT NULL), 91 FROM vct_analytics.vw_consulta_b2_doh_futuro_set_2026
  UNION ALL SELECT 'b2: linhas NAO MAPEADO sem base', COUNTIF(is_nao_mapeado AND doh_futuro_dias IS NULL), 5 FROM vct_analytics.vw_consulta_b2_doh_futuro_set_2026
  UNION ALL SELECT 'b2: venda out-dez/2025 (Cx9L, 91 linhas)', SUM(IF(doh_futuro_dias IS NOT NULL, venda_out_dez_2025_cx9l, NULL)), 92126 FROM vct_analytics.vw_consulta_b2_doh_futuro_set_2026
  UNION ALL SELECT 'b2: fator RJ/ES (x1000)', ROUND(MAX(IF(regional = 'RJ/ES', fator_crescimento, NULL)) * 1000), 1216 FROM vct_analytics.vw_consulta_b2_doh_futuro_set_2026
  UNION ALL SELECT 'b2: fator Nordeste (x1000)', ROUND(MAX(IF(regional = 'Nordeste', fator_crescimento, NULL)) * 1000), 1006 FROM vct_analytics.vw_consulta_b2_doh_futuro_set_2026
  UNION ALL SELECT 'b2: DOH Brasil futuro (91 linhas)', ROUND(SUM(IF(doh_futuro_dias IS NOT NULL, estoque_cx9l, 0)) / SUM(venda_dia_projetada_cx9l), 1), 38.8 FROM vct_analytics.vw_consulta_b2_doh_futuro_set_2026
  UNION ALL SELECT 'b2: DOH futuro abaixo de 30 dias', COUNTIF(doh_futuro_dias < 30), 13 FROM vct_analytics.vw_consulta_b2_doh_futuro_set_2026
  UNION ALL SELECT 'b2: exemplo Zeta / Trivento: DOH futuro', ROUND(MAX(doh_futuro_dias), 1), 7.3 FROM vct_analytics.vw_consulta_b2_doh_futuro_set_2026 WHERE nome_distribuidor = 'Zeta Atacadista' AND marca = 'Trivento Reserve'
  UNION ALL SELECT 'b2: exemplo Zeta / Trivento: DOH passado', ROUND(MAX(doh_passado_dias), 1), 15.0 FROM vct_analytics.vw_consulta_b2_doh_futuro_set_2026 WHERE nome_distribuidor = 'Zeta Atacadista' AND marca = 'Trivento Reserve'
)
SELECT teste, obtido, esperado, ABS(obtido - esperado) < 0.05 AS ok
FROM testes
ORDER BY ok, teste;
