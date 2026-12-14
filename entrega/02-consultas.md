# Consultas: as três perguntas do case e o que os números mostram

Este documento explica as três consultas pedidas no case: a pergunta de negócio de cada uma, a regra de cálculo escolhida e o resultado. Ele separa o que foi **executado** do que é **proposta** e do que depende de confirmação da VCT.

Todas as consultas leem a mesma tabela mensal: uma linha por mês, distribuidor e produto, com sell-in, sell-out e estoque já convertidos para **Cx9L** (caixa de 9 litros, a unidade oficial). Por isso as três falam a mesma língua e os totais batem entre si.

## Resumo

| Consulta | Pergunta de negócio | Resultado principal |
|---|---|---|
| (a) Sell-in e sell-out, 2026 × 2025 | Estamos vendendo mais ou menos que no ano passado, e onde? | O consumo cresceu **11,2%**; as compras dos distribuidores, **3,7%** |
| (b) Cobertura de estoque em setembro/2026 | Se o ritmo de venda continuar, em quantos dias o estoque acaba? | **45 dias** no Brasil; **8 combinações** abaixo de 30 dias |
| (c) Onde o estoque mais cresceu | Quem está acumulando estoque, e o número faz sentido? | Os distribuidores **venderam 8.541 Cx9L a mais** do que compraram; só **24 de 89** combinações cresceram |
| (b2) Extra: cobertura olhando para o fim do ano | E se o ritmo do fim do ano for o de 2025, corrigido pelo crescimento? | Os 45 dias caem para cerca de **39**; as combinações abaixo de 30 dias passam de **8 para 13** |

**Situação:**
- As consultas (a), (b) e (c) foram **executadas no BigQuery**. Os números também foram reproduzidos de forma independente, a partir dos arquivos originais.
- A consulta extra (b2) está **escrita**. Os números dela foram calculados sobre os arquivos originais e **ainda não foram conferidos no BigQuery**.

## Duas regras que valem para todas

1. **Venda soma entre meses; estoque não.** O estoque é uma foto do fim do mês. Somar julho, agosto e setembro contaria o mesmo produto três vezes. Para estoque, usa-se sempre um mês só.
2. **Só se comparam períodos completos nos dois lados.** O SAP vai até 15/10/2026 e o MTrix até setembro/2026. Por isso a comparação entre anos usa **janeiro a setembro**. Outubro de 2026 tem só meio mês de faturamento e nenhum sell-out.

## Consulta (a): sell-in e sell-out, 2026 contra 2025

**Pergunta:** estamos vendendo mais ou menos que no ano passado, e onde?

**Como foi calculada:**
- Uma linha por mês, distribuidor e marca, com 2026 e 2025 lado a lado e a variação em %.
- Só janeiro a setembro, nos dois anos.
- O sell-in é **líquido**: as devoluções entram com valor negativo.
- Quando um lado não existe (por exemplo, um distribuidor sem venda em 2025), a variação fica em branco, e não em zero. Um zero inventado faria uma linha nova parecer uma queda.

**Resultado (janeiro a setembro, em Cx9L):**

| Medida | 2025 | 2026 | Variação |
|---|---|---|---|
| Sell-out (consumo) | 215.014 | 238.988 | **+11,2%** |
| Sell-in (compras dos distribuidores) | 222.130 | 230.447 | **+3,7%** |

Por regional (variação em %):

| Regional | Sell-in | Sell-out |
|---|---|---|
| RJ/ES | +12,8 | +21,6 |
| Centro-Oeste | +13,1 | +19,7 |
| SP | +1,5 | +12,9 |
| MG | +0,6 | +6,2 |
| Sul | −2,0 | +5,7 |
| Nordeste | +0,1 | +0,6 |

**Leitura:**
- O consumo cresce mais rápido que as compras. Os distribuidores estão vendendo do próprio estoque.
- RJ/ES e Centro-Oeste crescem forte nos dois lados.
- Em SP, o consumo sobe 12,9% e as compras só 1,5%.
- O Sul é a única regional com compras em queda enquanto o consumo sobe.
- O Nordeste está parado.

**Exemplo:** em março, a Delta Comercial de Bebidas (Sul) comprou 1.178 Cx9L de Casillero del Diablo em 2026, contra 1.005 em 2025: +17,2%.

## Consulta (b): cobertura de estoque (DOH) em setembro/2026

**Pergunta:** se cada distribuidor continuar vendendo no ritmo atual, em quantos dias o estoque acaba?

DOH (*Days On Hand*, dias de cobertura) funciona como uma caixa d'água: com 100 litros e um consumo de 5 litros por dia, a água dura 20 dias.

**Como foi calculada:**
- **Estoque:** a foto de setembro/2026, por distribuidor e marca.
- **Ritmo de venda:** o sell-out de julho a setembro, dividido pelos dias desses meses.
- **DOH = estoque ÷ venda por dia.**
- Primeiro se soma e depois se divide. Não se faz média de coberturas.
- **Mês sem reporte não vale zero.** A Teta Bebidas Nordeste não reportou agosto/2026. Se agosto contasse como venda zero, o ritmo cairia e a cobertura pareceria maior do que é. Por isso o cálculo usa só os dias dos meses reportados: 61 dias em vez de 92.

**Por que três meses:**
- Um mês só é instável: uma compra grande ou um mês fraco distorcem o ritmo.
- Doze meses é velho demais: o mercado cresceu 11,2%, e uma média longa subestimaria o ritmo atual.
- O horizonte é parecido com o do planejamento do fim do ano, que costuma começar cerca de três meses antes da Black Friday.

**Resultado (96 combinações de distribuidor e marca):**
- Cobertura do Brasil: **45 dias**.
- **8** combinações abaixo de 30 dias (risco de faltar produto), **75** entre 30 e 60, e **13** acima de 60 (estoque parado).
- As faixas de 30 e 60 dias são um exemplo. O alvo real é definido pelo comercial.

Por regional:

| Regional | Dias de cobertura |
|---|---|
| MG | 39,7 |
| RJ/ES | 44,4 |
| Nordeste | 44,7 |
| SP | 45,9 |
| Centro-Oeste | 47,0 |
| Sul | 48,3 |

Menores coberturas:

| Distribuidor · marca | Dias |
|---|---|
| Zeta Atacadista · Trivento Reserve | 15,0 |
| Mi Distribuição Mineira · Casillero del Diablo | 16,4 |
| Eta Distribuidora · Trivento Reserve | 16,9 |

**Exemplo:** a Zeta Atacadista tinha 22,6 Cx9L de Trivento Reserve em setembro e vendeu 138,5 Cx9L em 92 dias (1,5 por dia). A cobertura é de 15 dias.

**Ressalva:** um produto sem cadastro do distribuidor MTX-500 fica fora do cálculo em Cx9L, porque não se sabe o tamanho da garrafa (ver o documento de qualidade dos dados). A cobertura desse distribuidor fica um pouco subestimada.

## Consulta (c): onde o estoque mais cresceu

**Pergunta:** quem está acumulando estoque, e o número faz sentido?

**Como foi calculada:** o crescimento do estoque em 2026 é medido de duas formas.
1. **Estoque informado:** estoque de setembro/2026 menos estoque de dezembro/2025, como o distribuidor reportou no MTrix.
2. **Compras menos vendas:** sell-in menos sell-out de janeiro a setembro de 2026.

Em teoria, as duas dão o mesmo número. A **diferença** entre elas mostra onde investigar: reporte do MTrix, devolução, transferência entre filiais ou produto sem cadastro. A consulta mostra os três números e ordena pelo maior crescimento do estoque informado. Ela não esconde a diferença.

**Quem fica fora do ranking (e aparece marcado):**
- O "NÃO MAPEADO", que junta um cliente do SAP sem cadastro e um distribuidor do MTrix sem de-para. São empresas diferentes, então a conta não faz sentido.
- Combinações sem estoque em dezembro/2025 ou em setembro/2026. Sem uma das fotos não há como medir o crescimento, e não se inventa zero.

**Resultado (Cx9L):**

| Distribuidor · marca | Estoque informado | Compras − vendas | Diferença |
|---|---|---|---|
| Gama · Reservado | +978 | −262 | +1.240 |
| Kapa · Reservado | +531 | −255 | +785 |
| Épsilon · Casillero | +501 | −606 | +1.107 |
| Teta · Casillero | +219 | +424 | −205 |
| Lambda · Casillero | +210 | +47 | +163 |

**Leitura:**
- No total, os distribuidores **venderam 8.541 Cx9L a mais do que compraram**. O estoque do canal está caindo, o que é coerente com a consulta (a).
- Só **24 das 89** combinações com as duas fotos cresceram.
- Nos três primeiros, o distribuidor comprou **menos** do que vendeu, mas o estoque informado **subiu**. Não é um caso de compra em excesso. É um ponto para investigar.
- **19** combinações têm diferença acima de 100 Cx9L: uma lista para revisar com o comercial.

## Consulta extra (b2): cobertura olhando para o fim do ano

**Por que existe:** a consulta (b) olha para trás. Ela usa a venda de julho a setembro. Só que o estoque de setembro vai ser consumido em outubro, novembro e dezembro, o período mais forte do ano. Em 2025, esses três meses venderam cerca de **18% a mais por mês** que julho a setembro.

**Como foi calculada:**
- **O mesmo estoque** de setembro/2026, vindo da consulta (b). Assim as duas nunca divergem.
- **Ritmo esperado:** a venda de outubro a dezembro de 2025 do mesmo distribuidor e marca, dividida pelos dias reportados.
- Esse ritmo é corrigido pelo **crescimento da regional** em 2026 (janeiro a setembro de 2026 contra o mesmo período de 2025). O ajuste é por regional, e não por combinação, porque em combinações pequenas o percentual oscila demais.

**Resultado (91 combinações com base de comparação):**

| Medida | Olhando para trás (b) | Olhando para o fim do ano (b2) |
|---|---|---|
| Cobertura do Brasil | 44,9 dias | 38,8 dias |
| Abaixo de 30 dias | 8 | 13 |
| Acima de 60 dias | 10 | 8 |

- A Zeta Atacadista · Trivento Reserve cai de **15,0 para 7,3 dias**: no fim do ano essa combinação vende cerca do dobro do ritmo de julho a setembro.
- Todas as regionais caem. A maior queda é em RJ/ES (44,4 para 35,6 dias), a regional que mais cresce.
- As 5 combinações do distribuidor sem de-para ficam sem cobertura projetada: ele só reporta desde maio/2026 e não tem o fim de 2025 como base.

**O que é e o que não é:** é uma projeção simples, fácil de auditar. Não é uma previsão estatística. Ela supõe que o fim de 2026 repete o formato do fim de 2025, corrigido pelo crescimento do ano.

## Premissas que dependem da VCT

- **Período comparável:** janeiro a setembro nos dois anos. Confirmar se a comparação oficial segue essa regra.
- **Janela do ritmo de venda:** três meses. Pode virar um parâmetro, para o negócio escolher entre um, três ou seis meses.
- **Faixas de cobertura:** 30 e 60 dias são exemplos. Qual é o alvo de estoque por canal ou por marca?
- **Projeção do fim do ano (b2):** o formato de 2025 é uma boa referência para 2026? Existe uma previsão de vendas oficial que deveria substituir essa conta?

## Onde está o código

Cada consulta é uma view do BigQuery, definida no Dataform, com comentários linha a linha e exemplos reais no cabeçalho:

- `dataform/definitions/analises/vw_consulta_a_sell_in_sell_out_2026_x_2025.sqlx`
- `dataform/definitions/analises/vw_consulta_b_doh_set_2026.sqlx`
- `dataform/definitions/analises/vw_consulta_c_crescimento_estoque_2026.sqlx`
- `dataform/definitions/analises/vw_consulta_b2_doh_futuro_set_2026.sqlx`

Cada view tem testes automáticos que rodam junto com o Dataform: uma linha por combinação e nenhum campo-chave vazio. O cabeçalho de cada arquivo explica como fazer os ajustes mais prováveis, como filtrar uma regional, mudar a janela ou trocar o período.
