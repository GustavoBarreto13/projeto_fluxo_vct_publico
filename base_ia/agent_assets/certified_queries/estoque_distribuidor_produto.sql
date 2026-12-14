-- Arquivo: base_ia/agent_assets/certified_queries/estoque_distribuidor_produto.sql
--
-- PERGUNTA QUE RESPONDE: "quanto estoque o distribuidor X tem do produto Y?"
--
-- PARÂMETROS (o assistente os descobre antes, consultando valores_categoricos.json):
--   @distribuidor_sk  INT64   chave do distribuidor (ex.: 5 = Épsilon Vinhos do Sul). Nunca o nome digitado.
--   @cod_material     STRING  código do produto (ex.: 'MAT3055' = Reservado Malbec 750 ml)
--
-- CONTRATO USADO: metric_contracts/estoque_cx9l.yaml (estoque NÃO se soma entre meses: vale o último mês).
--
-- POR QUE (erro que isto evita): somar o estoque de vários meses conta a mesma garrafa mais de uma vez.
--   Esta consulta devolve UMA linha: o estoque do ÚLTIMO mês em que o distribuidor reportou aquele produto.
--
-- EXEMPLO (MEDIDO nos CSVs, ainda NÃO executado no BigQuery): distribuidor MTX-512 (Épsilon), MAT3055
--   -> mes_referencia 2026-09-01, 7.862 garrafas, 655,1667 Cx9L.
--
-- STATUS: PROPOSTA. Não executada. Antes de usar: rodar com limite de bytes (--maximum_bytes_billed) e comparar
--   com o exemplo acima.

WITH ultimo_mes AS (
  -- Último mês com estoque informado para este par distribuidor x produto.
  SELECT MAX(mes_referencia) AS mes_referencia
  FROM vct_analytics.tbl_fct_sell_out_estoque
  WHERE mes_referencia >= DATE '2025-01-01'           -- filtro de partição: lê só o necessário
    AND distribuidor_sk = @distribuidor_sk
    AND cod_material = @cod_material
    AND estoque_final_garrafas IS NOT NULL
)
SELECT
  f.mes_referencia,                                    -- mês a que o estoque se refere (informar na resposta)
  d.nome_distribuidor,
  d.regional,
  d.is_nao_mapeado,                                    -- se verdadeiro, avisar: não é um distribuidor conhecido
  p.cod_material,
  p.descricao,
  p.marca,
  f.estoque_final_garrafas,                            -- estoque em garrafas, como o distribuidor reportou
  f.cx9l_estoque,                                      -- o mesmo estoque em Cx9L (garrafas x ml / 9000)
  'Último mês reportado no MTrix; estoque não é somado entre meses.' AS aviso
FROM vct_analytics.tbl_fct_sell_out_estoque AS f
JOIN ultimo_mes AS u ON f.mes_referencia = u.mes_referencia
JOIN vct_analytics.tbl_dim_distribuidor AS d ON f.distribuidor_sk = d.distribuidor_sk
JOIN vct_analytics.tbl_dim_produto AS p ON f.cod_material = p.cod_material
WHERE f.mes_referencia >= DATE '2025-01-01'            -- repete o filtro de partição na tabela principal
  AND f.distribuidor_sk = @distribuidor_sk
  AND f.cod_material = @cod_material;
