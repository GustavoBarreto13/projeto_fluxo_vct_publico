-- Arquivo: base_ia/agent_assets/certified_queries/compras_regional_mes.sql
--
-- PERGUNTA QUE RESPONDE: "quanto a regional Sul comprou este mês?"
--   ("comprou" = sell-in: o que a VCT faturou para os distribuidores da regional)
--
-- PARÂMETROS:
--   @regional  STRING  nome exato da regional, de valores_categoricos.json (ex.: 'Sul', 'RJ/ES', 'Centro-Oeste')
--   @mes       DATE    primeiro dia do mês (ex.: DATE '2026-09-01'). "Este mês" = mês da última nota do SAP.
--
-- CONTRATOS USADOS: metric_contracts/sell_in_cx9l.yaml e sell_in_valor_brl.yaml
--   (devolução entra negativa; unidade Cx9L; outubro/2026 é mês PARCIAL).
--
-- POR QUE (erro que isto evita): (1) "este mês" é ambíguo: o SAP vai até 15/10/2026, então outubro está pela
--   metade e não pode ser comparado a setembro sem aviso; (2) cliente sem cadastro cai em NÃO MAPEADO e NÃO
--   pertence à regional, então não entra nesta soma.
--
-- EXEMPLO (MEDIDO nos CSVs, ainda NÃO executado no BigQuery): Sul em 2026-09
--   -> Delta Comercial de Bebidas 3.231,5 + Épsilon Vinhos do Sul 2.899,5 = 6.131,0 Cx9L; R$ 2.034.262,90.
--   Sul em 2026-10 (parcial até 15/10): 2.699,0 Cx9L; R$ 918.134,76.
--
-- STATUS: PROPOSTA. Não executada. Antes de usar: rodar com limite de bytes e comparar com o exemplo.

WITH por_distribuidor AS (
  SELECT
    m.mes_referencia,
    m.nome_distribuidor,
    m.is_mes_parcial,                                  -- verdadeiro em outubro/2026
    SUM(m.sell_in_cx9l)      AS compra_cx9l,           -- soma permitida entre produtos (contrato sell_in_cx9l)
    SUM(m.sell_in_valor_brl) AS compra_valor_brl
  FROM vct_analytics.tbl_mart_mensal AS m
  WHERE m.mes_referencia = @mes                        -- filtro de partição (um mês só)
    AND m.regional = @regional
    AND NOT m.is_nao_mapeado                           -- NÃO MAPEADO nunca entra numa regional
  GROUP BY m.mes_referencia, m.nome_distribuidor, m.is_mes_parcial
)
SELECT mes_referencia, nome_distribuidor, is_mes_parcial, compra_cx9l, compra_valor_brl, FALSE AS eh_total
FROM por_distribuidor
UNION ALL
-- Linha de total já calculada aqui, para o assistente não somar por conta própria.
SELECT mes_referencia, 'TOTAL DA REGIONAL', LOGICAL_OR(is_mes_parcial), SUM(compra_cx9l), SUM(compra_valor_brl), TRUE
FROM por_distribuidor
GROUP BY mes_referencia
ORDER BY eh_total, compra_cx9l DESC;   -- distribuidores primeiro, total por último
