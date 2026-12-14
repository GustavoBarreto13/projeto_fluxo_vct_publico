-- ============================================================================
-- SCRIPT MANUAL: cria as tabelas do staging direto no BigQuery (sem Dataform).
-- GERADO A PARTIR de dataform/definitions/silver/*.sqlx (mesma lógica; não editar à mão).
--
-- COMO USAR: no BigQuery, selecione o projeto correto no topo, abra uma consulta nova,
-- cole TUDO e clique em Executar. Cria 6 tabelas e 1 view no dataset vct_trusted.
-- Pode rodar de novo quando quiser: CREATE OR REPLACE recria sem duplicar.
-- OBS: os testes automáticos (assertions) só existem no Dataform; aqui há conferências no fim.
-- ============================================================================

-- ---------- stg_sell_in_numerada ----------
-- Arquivo: definitions/silver/stg_sell_in_numerada.sqlx
-- 
-- O QUE FAZ: pega as notas fiscais do SAP exatamente como chegaram e escreve ao lado de cada linha um número
-- de ordem dentro da mesma nota+item: 1, 2, 3... Quem recebe 1 é a linha "original"; quem recebe 2 ou mais
-- é uma CÓPIA.
-- 
-- POR QUE (erro encontrado): o sell-in tem 18 linhas de nota fiscal repetidas, e as
-- 18 são idênticas em todos os campos. Se elas fossem somadas, a venda da VCT ficaria inflada. Antes de tirar
-- as cópias, preciso saber quais são "originais" e quais são "cópias" sem apagar nada. Este arquivo só marca;
-- quem separa são os dois arquivos seguintes. Calculando a marca uma vez aqui, os dois ficam sempre de acordo.
-- 
-- EXEMPLO (real): a nota 904091, item 1 (15/10/2025, cliente 100177, produto MAT3176, 6 caixas, R$ 1.312,60)
-- aparece 2 vezes idêntica. Uma das linhas recebe ordem_na_chave = 1 e a outra recebe 2.
CREATE OR REPLACE VIEW vct_trusted.stg_sell_in_numerada AS
SELECT
  r.*,  -- todas as colunas originais, sem mexer em nada (ainda são texto)
  -- ROW_NUMBER numera as linhas dentro de cada grupo; PARTITION BY define o grupo (mesma nota + mesmo item)
  ROW_NUMBER() OVER (
    PARTITION BY r.num_nf, r.item_nf
    -- ORDER BY só serve para o resultado ser sempre o mesmo. Como as cópias são idênticas
    -- (conferido nos dados: 18 de 18), qual delas fica como "1" não muda nenhum número.
    ORDER BY r.data_faturamento, r.cod_cliente_sap, r.cod_material, r.qtd_caixas, r.valor_liquido_brl
  ) AS ordem_na_chave
FROM vct_raw.sh_sell_in_sap AS r
;

-- ---------- stg_sell_in ----------
-- Arquivo: definitions/silver/stg_sell_in.sqlx
-- 
-- O QUE FAZ: tabela "arrumada" das notas fiscais (sell-in): sem duplicatas, com tipos certos e com uma coluna
-- que diz se a linha é devolução.
-- GRÃO (o que 1 linha representa): um ITEM de nota fiscal  =>  chave num_nf + item_nf.
-- 
-- POR QUE (erros encontrados):
-- (1) 18 linhas duplicadas inflariam a venda  -> mantém só a linha com ordem_na_chave = 1;
-- 8.806 linhas de entrada viram 8.788.
-- (2) tudo chegava como TEXTO: data "2026-09-01" e quantidade "27" não servem para filtrar por período nem
-- para somar  -> converte para DATA e NÚMERO. Se uma conversão falhar, o valor vira vazio em vez de dar erro;
-- por isso os testes abaixo exigem que nada importante fique vazio.
-- (3) 12 devoluções, com quantidade e valor NEGATIVOS (-382 caixas; -R$ 113.371,97). Não são erro, mas se fossem
-- apagadas a venda líquida ficaria inflada  -> ficam na tabela, com is_devolucao = verdadeiro.
-- 
-- EXEMPLO (real): a nota 908773 (devolução de 02/08/2025, cliente 100121, produto MAT3165) chega como os textos
-- "-8" e "-1647.49"; sai como o número -8, o valor -1647.49, a data 2025-08-02 e is_devolucao = verdadeiro.
CREATE OR REPLACE TABLE vct_trusted.stg_sell_in AS
SELECT
  TRIM(num_nf) AS num_nf,                                        -- número da nota; fica como texto (é um código, não se faz conta com ele)
  SAFE_CAST(TRIM(item_nf) AS INT64) AS item_nf,                  -- número do item dentro da nota (inteiro)
  UPPER(TRIM(tipo_doc)) AS tipo_doc,                             -- VENDA ou DEVOLUCAO, sem espaços e em maiúsculas
  SAFE_CAST(TRIM(data_faturamento) AS DATE) AS data_faturamento, -- vira data de calendário (AAAA-MM-DD)
  TRIM(cod_cliente_sap) AS cod_cliente_sap,                      -- código do cliente no SAP (texto)
  TRIM(cod_material) AS cod_material,                            -- código do produto (ex.: MAT3121)
  SAFE_CAST(TRIM(qtd_caixas) AS INT64) AS qtd_caixas,            -- caixas físicas; negativo em devolução
  SAFE_CAST(TRIM(valor_liquido_brl) AS NUMERIC) AS valor_liquido_brl, -- NUMERIC = decimal exato (bom para dinheiro)
  UPPER(TRIM(tipo_doc)) = 'DEVOLUCAO' AS is_devolucao,           -- verdadeiro/falso: a linha é devolução?
  -- quando o dado entrou no BigQuery: data de criação da tabela sh_sell_in_sap em vct_raw (carga feita à mão, uma vez)
  (SELECT creation_time FROM vct_raw.INFORMATION_SCHEMA.TABLES WHERE table_name = 'sh_sell_in_sap') AS data_ingestao,
  CURRENT_TIMESTAMP() AS data_processamento                      -- quando ESTA tabela foi gerada
  -- SAFE_CAST: se não conseguir converter, devolve vazio em vez de derrubar a execução inteira.
FROM vct_trusted.stg_sell_in_numerada
WHERE ordem_na_chave = 1  -- fica só a linha "original"; as cópias vão para stg_sell_in_duplicatas_removidas
;

-- ---------- stg_sell_in_duplicatas_removidas ----------
-- Arquivo: definitions/silver/stg_sell_in_duplicatas_removidas.sqlx
-- 
-- O QUE FAZ: guarda as linhas de nota fiscal que foram TIRADAS de stg_sell_in por serem cópias.
-- 
-- POR QUE (erro encontrado): tirar as 18 duplicatas é correto, mas tirar em silêncio é perigoso: depois ninguém
-- consegue provar o que sumiu nem quanto. A regra do projeto é "nunca descartar linha em silêncio". Esta tabela é
-- a prova: tem que ter exatamente 18 linhas (medido nos CSVs). Se esse número subir numa
-- carga futura, é sinal de problema na extração do SAP.
-- 
-- EXEMPLO (real): a segunda cópia da nota 904091, item 1 está aqui, com ordem_na_chave = 2. A primeira cópia
-- (ordem 1) fica em stg_sell_in. Entrada 8.806 = 8.788 (stg_sell_in) + 18 (esta tabela).
CREATE OR REPLACE TABLE vct_trusted.stg_sell_in_duplicatas_removidas AS
SELECT *,  -- todas as colunas originais (texto) + ordem_na_chave (2, 3...) para saber qual cópia é
  -- quando o dado entrou no BigQuery: data de criação da tabela sh_sell_in_sap em vct_raw
  (SELECT creation_time FROM vct_raw.INFORMATION_SCHEMA.TABLES WHERE table_name = 'sh_sell_in_sap') AS data_ingestao,
  CURRENT_TIMESTAMP() AS data_processamento  -- quando ESTA tabela foi gerada
FROM vct_trusted.stg_sell_in_numerada
WHERE ordem_na_chave > 1  -- só as cópias; a linha "original" (ordem 1) fica em stg_sell_in
;

-- ---------- stg_sell_out ----------
-- Arquivo: definitions/silver/stg_sell_out.sqlx
-- 
-- O QUE FAZ: tabela "arrumada" das vendas e do estoque dos distribuidores (vem do MTrix), com tipos certos.
-- GRÃO: um MÊS x um distribuidor do MTrix x um produto (EAN)  =>  chave ano_mes + cod_distribuidor_mtrix + ean.
-- UNIDADE: GARRAFAS (a conversão para Cx9L só acontece nos marts, porque depende do cadastro de produtos).
-- IMPORTANTE: o estoque é uma "foto" do fim do mês: soma-se entre distribuidores, NUNCA entre meses.
-- 
-- POR QUE (erros encontrados):
-- (1) tudo chegava como TEXTO: o mês vinha como "2026-09" (não é uma data) e as garrafas como texto
-- > cria mes_referencia (data do 1º dia do mês) e converte as garrafas para número inteiro.
-- (2) três problemas do MTrix aparecem aqui mas NÃO são corrigidos aqui, de propósito:
-- o código de barras 7891234500017 sem cadastro de produto (7 linhas, 3.912 garrafas); o distribuidor
-- MTX-599 sem de-para (30 linhas, 10.734 garrafas); e o MTX-521 que não reportou 2026-08.
-- Corrigir exige decisões de negócio, que ficam nos marts. Nenhuma linha é descartada aqui:
-- entram 4.314 e saem 4.314.
-- 
-- EXEMPLO (real): a linha "2026-03 | MTX-500 | EAN 7891234500017 | 648 vendidas | 432 em estoque" sai com
-- mes_referencia = 2026-03-01 e números inteiros. Continua aqui mesmo sem cadastro de produto; nos marts
-- ela será desviada para uma tabela de quarentena.
CREATE OR REPLACE TABLE vct_trusted.stg_sell_out AS
SELECT
  TRIM(ano_mes) AS ano_mes,  -- mês no formato texto AAAA-MM (ex.: 2026-09); útil para filtros simples
  -- transforma "2026-09" na data 2026-09-01 (primeiro dia do mês) para facilitar contas de calendário
  SAFE.PARSE_DATE('%Y-%m-%d', CONCAT(TRIM(ano_mes), '-01')) AS mes_referencia,
  TRIM(cod_distribuidor_mtrix) AS cod_distribuidor_mtrix,  -- código do distribuidor no MTrix (ex.: MTX-500)
  TRIM(ean) AS ean,                                        -- código de barras; texto para não perder dígitos
  SAFE_CAST(TRIM(qtd_vendida_garrafas) AS INT64) AS qtd_vendida_garrafas,    -- garrafas vendidas no mês
  SAFE_CAST(TRIM(estoque_final_garrafas) AS INT64) AS estoque_final_garrafas, -- garrafas em estoque no fim do mês
  -- quando o dado entrou no BigQuery: data de criação da tabela sh_sell_out_mtrix em vct_raw
  (SELECT creation_time FROM vct_raw.INFORMATION_SCHEMA.TABLES WHERE table_name = 'sh_sell_out_mtrix') AS data_ingestao,
  CURRENT_TIMESTAMP() AS data_processamento  -- quando ESTA tabela foi gerada
FROM vct_raw.sh_sell_out_mtrix
;

-- ---------- stg_produtos ----------
-- Arquivo: definitions/silver/stg_produtos.sqlx
-- 
-- O QUE FAZ: cadastro de produtos com tipos certos e dois erros do cadastro já corrigidos.
-- GRÃO: um produto (material)  =>  chave cod_material.
-- 
-- POR QUE (erros encontrados):
-- (1) o MAT3187 (Frontera Moscato) vem SEM "garrafas por caixa". Sem esse número não dá para
-- converter para Cx9L, e o produto teria 428 linhas / 16.530 caixas de venda com volume "sumido".
-- A descrição do produto diz "CX12"  -> lê o 12 da descrição e registra a origem na coluna
-- garrafas_por_caixa_origem, para a correção não ficar escondida.
-- (2) a marca "CASILLERO DEL DIABLO" está em MAIÚSCULAS em 1 produto e "Casillero del Diablo" em outros 4
-- Num relatório por marca, isso viraria DUAS marcas  -> padroniza para a grafia que não está
-- toda em maiúsculas. "Diablo" é OUTRA marca e continua separada.
-- (3) "garrafas por caixa" chega como texto "12.0"  -> converte para o número inteiro 12.
-- 
-- EXEMPLO (real): MAT3187 "FRONTERA MOSCATO 750ML CX12" chega com garrafas_por_caixa vazio; sai com 12 e
-- garrafas_por_caixa_origem = 'descricao_CX'. E MAT3033 chega com marca "CASILLERO DEL DIABLO"; sai com
-- "Casillero del Diablo".
CREATE OR REPLACE TABLE vct_trusted.stg_produtos AS
WITH tipado AS (
  -- Passo 1: limpar espaços e converter números. Ainda não decide nada de negócio.
  SELECT
    TRIM(cod_material) AS cod_material,
    TRIM(ean) AS ean,
    TRIM(descricao) AS descricao,
    TRIM(marca) AS marca_original,
    TRIM(cepa) AS cepa,
    -- NULLIF(..., '') transforma texto vazio em "sem valor"; o dado vem como "12.0", então passamos por NUMERIC antes de INT64
    SAFE_CAST(SAFE_CAST(NULLIF(TRIM(garrafas_por_caixa), '') AS NUMERIC) AS INT64) AS garrafas_por_caixa_cadastro,
    -- procura "CX" seguido de números na descrição (ex.: "...750ML CX12" -> 12)
    SAFE_CAST(REGEXP_EXTRACT(descricao, r'CX(\d+)') AS INT64) AS garrafas_por_caixa_descricao,
    SAFE_CAST(TRIM(volume_ml) AS INT64) AS volume_ml
  FROM vct_raw.sh_produtos
)

-- Passo 2: aplicar as duas correções.
SELECT
  cod_material,
  ean,
  descricao,
  -- Padroniza a marca: entre as grafias da mesma marca (ignorando maiúsculas), escolhe a que NÃO está toda em
  -- maiúsculas. (marca_original = UPPER(marca_original)) é falso para "Casillero del Diablo" e verdadeiro para
  -- "CASILLERO DEL DIABLO"; falso vem primeiro na ordenação, então ganha.
  FIRST_VALUE(marca_original) OVER (
    PARTITION BY LOWER(marca_original)
    ORDER BY (marca_original = UPPER(marca_original)), marca_original
  ) AS marca,
  cepa,
  -- Usa o valor do cadastro; se estiver vazio, usa o número lido da descrição.
  COALESCE(garrafas_por_caixa_cadastro, garrafas_por_caixa_descricao) AS garrafas_por_caixa,
  -- Deixa registrado DE ONDE veio o número (rastreabilidade: nada é corrigido em silêncio).
  CASE
    WHEN garrafas_por_caixa_cadastro IS NOT NULL THEN 'cadastro'
    WHEN garrafas_por_caixa_descricao IS NOT NULL THEN 'descricao_CX'
    ELSE 'ausente'
  END AS garrafas_por_caixa_origem,
  volume_ml,
  -- quando o dado entrou no BigQuery: data de criação da tabela sh_produtos em vct_raw
  (SELECT creation_time FROM vct_raw.INFORMATION_SCHEMA.TABLES WHERE table_name = 'sh_produtos') AS data_ingestao,
  CURRENT_TIMESTAMP() AS data_processamento  -- quando ESTA tabela foi gerada
FROM tipado
;

-- ---------- stg_clientes ----------
-- Arquivo: definitions/silver/stg_clientes.sqlx
-- 
-- O QUE FAZ: cadastro de clientes do SAP (cada cliente é um distribuidor), só limpando espaços.
-- GRÃO: um cliente  =>  chave cod_cliente_sap.
-- 
-- POR QUE (erro encontrado): este cadastro em si está correto (12 clientes, sem repetição), então aqui não há
-- correção de dado. O erro está FORA dele: o cliente 100999 aparece em 9 notas (395 caixas, R$ 129.047,48) e NÃO
-- existe neste cadastro. Se um INNER JOIN ligasse as notas a esta tabela, essas vendas
-- SUMIRIAM. Por isso este arquivo só garante que o cadastro é confiável (código único e sem vazios); o tratamento
-- ("NÃO MAPEADO", escolha confirmada em 12/12) fica nos marts.
-- 
-- EXEMPLO (real): a nota 908780 (13/07/2026, MAT3165, 32 caixas, R$ 13.031,22) é do cliente 100999. Procurar
-- 100999 aqui não acha nada: sem regional e sem nome.
CREATE OR REPLACE TABLE vct_trusted.stg_clientes AS
SELECT
  TRIM(cod_cliente_sap) AS cod_cliente_sap,  -- código do cliente no SAP
  TRIM(razao_social) AS razao_social,        -- nome da empresa
  TRIM(regional) AS regional,                -- região de vendas (SP, Sul, MG...)
  TRIM(canal) AS canal,                      -- tipo de cliente (todos "Distribuidor")
  -- quando o dado entrou no BigQuery: data de criação da tabela sh_clientes_sap em vct_raw
  (SELECT creation_time FROM vct_raw.INFORMATION_SCHEMA.TABLES WHERE table_name = 'sh_clientes_sap') AS data_ingestao,
  CURRENT_TIMESTAMP() AS data_processamento  -- quando ESTA tabela foi gerada
FROM vct_raw.sh_clientes_sap
;

-- ---------- stg_de_para ----------
-- Arquivo: definitions/silver/stg_de_para.sqlx
-- 
-- O QUE FAZ: copia a tabela "de-para" (liga o código do distribuidor no MTrix ao código do cliente no SAP) e
-- acrescenta DUAS colunas que contam quantas ligações cada código tem. NÃO corrige nada aqui.
-- GRÃO: uma ligação (código MTrix, código SAP).
-- 
-- POR QUE (erro encontrado): o MTX-512 está ligado a DOIS clientes SAP (100128 e 100135).
-- Num JOIN, cada linha do MTX-512 viraria duas e o sell-out dele seria contado em DOBRO (o erro chamado fan-out).
-- A pista de qual ligação está errada: o cliente 100135 JÁ é o dono do MTX-515, então MTX-512 -> 100135 parece
-- o erro. Quem escolhe a ligação certa são os marts (regra confirmada em 12/12: manter só o 100128; continua
-- sendo uma SUPOSIÇÃO a validar com o dono do de-para). Aqui o problema só fica VISÍVEL, nas duas colunas contadoras.
-- Não há teste de unicidade aqui de propósito: ele FALHARIA por causa do MTX-512.
-- 
-- EXEMPLO (real): as linhas "MTX-512 -> 100128" e "MTX-512 -> 100135" saem com qtd_clientes_por_codigo_mtrix = 2.
-- A linha "MTX-512 -> 100135" também sai com qtd_codigos_mtrix_por_cliente = 2 (o 100135 aparece com MTX-512 e MTX-515).
CREATE OR REPLACE TABLE vct_trusted.stg_de_para AS
WITH limpo AS (
  SELECT
    TRIM(cod_distribuidor_mtrix) AS cod_distribuidor_mtrix,
    TRIM(cod_cliente_sap) AS cod_cliente_sap
  FROM vct_raw.sh_de_para_distribuidor
)

SELECT
  cod_distribuidor_mtrix,
  cod_cliente_sap,
  -- quantos clientes SAP este código MTrix tem; deveria ser sempre 1 (o MTX-512 mostra 2)
  COUNT(*) OVER (PARTITION BY cod_distribuidor_mtrix) AS qtd_clientes_por_codigo_mtrix,
  -- quantos códigos MTrix este cliente SAP tem; deveria ser sempre 1 (o 100135 mostra 2: MTX-512 e MTX-515)
  COUNT(*) OVER (PARTITION BY cod_cliente_sap) AS qtd_codigos_mtrix_por_cliente,
  -- quando o dado entrou no BigQuery: data de criação da tabela sh_de_para_distribuidor em vct_raw
  (SELECT creation_time FROM vct_raw.INFORMATION_SCHEMA.TABLES WHERE table_name = 'sh_de_para_distribuidor') AS data_ingestao,
  CURRENT_TIMESTAMP() AS data_processamento  -- quando ESTA tabela foi gerada
FROM limpo
;

-- ============================================================================
-- CONFERÊNCIA (rode junto): quantas linhas cada tabela ficou e quanto era o esperado.
-- Esperado (conferido nos CSVs originais): 8788 / 18 / 4314 / 20 / 12 / 13.
-- ============================================================================
SELECT 'stg_sell_in' AS tabela, COUNT(*) AS linhas, 8788 AS esperado FROM vct_trusted.stg_sell_in
UNION ALL SELECT 'stg_sell_in_duplicatas_removidas', COUNT(*), 18   FROM vct_trusted.stg_sell_in_duplicatas_removidas
UNION ALL SELECT 'stg_sell_out',                     COUNT(*), 4314 FROM vct_trusted.stg_sell_out
UNION ALL SELECT 'stg_produtos',                     COUNT(*), 20   FROM vct_trusted.stg_produtos
UNION ALL SELECT 'stg_clientes',                     COUNT(*), 12   FROM vct_trusted.stg_clientes
UNION ALL SELECT 'stg_de_para',                      COUNT(*), 13   FROM vct_trusted.stg_de_para;

-- ============================================================================
-- CONFERÊNCIA DAS DATAS: linhas_sem_data deve ser 0 em todas.
-- data_ingestao = quando o dado entrou no BigQuery; data_processamento = quando a tabela foi gerada.
-- ============================================================================
SELECT 'stg_sell_in' AS tabela, MAX(data_ingestao) AS data_ingestao, MAX(data_processamento) AS data_processamento,
       COUNTIF(data_ingestao IS NULL OR data_processamento IS NULL) AS linhas_sem_data FROM vct_trusted.stg_sell_in
UNION ALL SELECT 'stg_sell_in_duplicatas_removidas', MAX(data_ingestao), MAX(data_processamento),
       COUNTIF(data_ingestao IS NULL OR data_processamento IS NULL) FROM vct_trusted.stg_sell_in_duplicatas_removidas
UNION ALL SELECT 'stg_sell_out', MAX(data_ingestao), MAX(data_processamento),
       COUNTIF(data_ingestao IS NULL OR data_processamento IS NULL) FROM vct_trusted.stg_sell_out
UNION ALL SELECT 'stg_produtos', MAX(data_ingestao), MAX(data_processamento),
       COUNTIF(data_ingestao IS NULL OR data_processamento IS NULL) FROM vct_trusted.stg_produtos
UNION ALL SELECT 'stg_clientes', MAX(data_ingestao), MAX(data_processamento),
       COUNTIF(data_ingestao IS NULL OR data_processamento IS NULL) FROM vct_trusted.stg_clientes
UNION ALL SELECT 'stg_de_para', MAX(data_ingestao), MAX(data_processamento),
       COUNTIF(data_ingestao IS NULL OR data_processamento IS NULL) FROM vct_trusted.stg_de_para;
