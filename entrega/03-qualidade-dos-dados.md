# Qualidade dos dados: problemas encontrados e tratamento

Os dez problemas abaixo foram **medidos diretamente nos arquivos recebidos** e reconferidos antes desta versão. As bases foram carregadas no BigQuery sem alteração, e cada correção acontece depois, de forma registrada.

**Regra de ouro:** nenhuma linha é descartada em silêncio. Quando uma linha sai de um cálculo, existe uma tabela ou contagem que mostra quantas foram e por quê.

## Resumo

| # | Problema | Tamanho | Tratamento |
|---|---|---|---|
| 1 | Notas fiscais repetidas | 18 linhas | Mantém uma, guarda as 18 em tabela própria |
| 2 | Devoluções | 12 linhas; −382 caixas; −R$ 113.371,97 | Mantém como valor negativo, com marcação |
| 3 | Cliente sem cadastro | Cliente 100999: 9 notas; 395 caixas; R$ 129.047,48 | Mantém como "NÃO MAPEADO" |
| 4 | Produto sem cadastro no sell-out | 1 código de barras; 7 linhas; 3.912 garrafas | Quarentena, fora do cálculo em Cx9L |
| 5 | Distribuidor sem de-para | MTX-599: 30 linhas; 10.734 garrafas | Mantém como "NÃO MAPEADO" |
| 6 | De-para ambíguo | MTX-512 ligado a 2 clientes | Fica só o cliente 100128 (suposição) |
| 7 | Produto sem garrafas por caixa | MAT3187: 428 linhas; 16.530 caixas | Lê o 12 da descrição "CX12", registrando a origem |
| 8 | Marca com grafias diferentes | 1 produto em maiúsculas | Padroniza a grafia |
| 9 | Mês faltante | MTX-521 sem agosto/2026 | Não inventa valor; usa só os meses reportados |
| 10 | Períodos diferentes | SAP até 15/10/2026; MTrix até 09/2026 | Compara só janeiro a setembro |

Além desses, as abas do arquivo Excel e os arquivos CSV foram comparados e têm o **mesmo conteúdo**.

## Detalhe de cada problema

### 1. Notas fiscais repetidas
- **O que é:** 18 itens de nota fiscal aparecem duas vezes, idênticos em todos os campos.
- **Por que importa:** a venda seria contada em dobro.
- **Tratamento:** mantém uma linha por nota e item. As 18 removidas ficam em uma tabela separada.
- **Alerta:** teste de unicidade por nota e item (existe). Alerta proposto: avisar se o número de removidas subir.
- **Onde é corrigido:**
  - `dataform/definitions/silver/stg_sell_in_numerada.sqlx`: numera as cópias de cada nota e item.
  - `dataform/definitions/silver/stg_sell_in.sqlx`: fica só a primeira cópia.
  - `dataform/definitions/silver/stg_sell_in_duplicatas_removidas.sqlx`: guarda as 18 removidas.

### 2. Devoluções
- **O que é:** 12 linhas com quantidade e valor negativos.
- **Por que importa:** não são erro, mas apagá-las inflaria a venda líquida.
- **Tratamento:** ficam na base, marcadas como devolução, e continuam negativas em Cx9L.
- **Alerta:** teste de sinal: devolução deve ser negativa e venda positiva.
- **Onde é corrigido:**
  - `dataform/definitions/silver/stg_sell_in.sqlx`: marca a linha como devolução.
  - `dataform/definitions/gold/tbl_fct_sell_in.sqlx`: converte para Cx9L mantendo o sinal e testa o sinal.

### 3. Cliente sem cadastro
- **O que é:** o cliente 100999 aparece em 9 notas (13/07 a 25/09/2026), mas não existe no cadastro.
- **Por que importa:** um cruzamento rígido com o cadastro apagaria R$ 129 mil de venda real.
- **Tratamento:** a venda é mantida e aparece como "NÃO MAPEADO". O volume continua nos totais.
- **Pergunta à VCT:** a que distribuidor pertence esse cliente?
- **Onde é corrigido:**
  - `dataform/definitions/gold/tbl_fct_sell_in.sqlx`: cruza sem perder o cliente 100999.
  - `dataform/definitions/gold/tbl_dim_distribuidor.sqlx`: cria a linha "NÃO MAPEADO" (chave 0).

### 4. Produto sem cadastro no sell-out
- **O que é:** o código de barras 7891234500017 aparece em 7 linhas do distribuidor MTX-500 (março a setembro/2026), mas não existe no cadastro de produtos.
- **Por que importa:** sem o volume em ml, não se calcula Cx9L. Supor 750 ml seria um chute.
- **Tratamento:** as 7 linhas vão para uma tabela de quarentena, com a quantidade informada. 4.314 linhas de entrada viram 4.307 na tabela final e 7 na quarentena.
- **Pergunta à VCT:** que produto é esse?
- **Onde é corrigido:**
  - `dataform/definitions/gold/tbl_qrt_sell_out_ean_sem_cadastro.sqlx`: separa as 7 linhas na quarentena.
  - `dataform/definitions/gold/tbl_fct_sell_out_estoque.sqlx`: deixa essas linhas fora do cálculo em Cx9L.

### 5. Distribuidor sem de-para
- **O que é:** o código MTX-599 reporta no MTrix, mas não tem ligação com um cliente SAP. São 30 linhas, de maio a setembro/2026.
- **Por que importa:** não dá para comparar sell-out com sell-in desse distribuidor.
- **Tratamento:** mantém como "NÃO MAPEADO". O volume entra nos totais, mas não é comparado por distribuidor.
- **Pergunta à VCT:** a quem pertence o MTX-599?
- **Onde é corrigido:**
  - `dataform/definitions/gold/tbl_fct_sell_out_estoque.sqlx`: cruza sem perder o MTX-599.
  - `dataform/definitions/gold/tbl_dim_distribuidor.sqlx`: cria a linha "NÃO MAPEADO" (chave 0).

### 6. De-para ambíguo
- **O que é:** o MTX-512 está ligado a dois clientes: 100128 e 100135. O 100135 também está ligado ao MTX-515.
- **Por que importa:** o cruzamento dobraria as linhas do MTX-512.
- **Tratamento:** fica só a ligação com o 100128. É uma **suposição**.
- **Alerta:** teste que exige relação um para um entre os dois códigos.
- **Pergunta à VCT:** qual é a ligação correta?
- **Onde é corrigido:**
  - `dataform/definitions/gold/tbl_dim_distribuidor.sqlx`: aplica a regra de ligação única.
  - `dataform/definitions/silver/stg_de_para.sqlx`: conta quantas ligações cada código tem.
  - `dataform/definitions/ops/assert_dim_distribuidor_um_para_um.sqlx`: teste: nenhum código repetido.

### 7. Produto sem garrafas por caixa
- **O que é:** o MAT3187 (Frontera Moscato) vem sem esse número. Ele aparece em 428 linhas do sell-in, ou 2,6% das caixas vendidas.
- **Por que importa:** sem ele, não se converte para Cx9L.
- **Tratamento:** a descrição diz "CX12", então o valor 12 é lido dela. Uma coluna registra que o valor veio da descrição.
- **Alerta:** teste que impede garrafas por caixa vazio.
- **Onde é corrigido:**
  - `dataform/definitions/silver/stg_produtos.sqlx`: lê o 12 da descrição e registra a origem.

### 8. Marca com grafias diferentes
- **O que é:** "CASILLERO DEL DIABLO" em um produto e "Casillero del Diablo" em outros quatro.
- **Por que importa:** um relatório por marca mostraria duas marcas.
- **Tratamento:** padroniza para a grafia que não está toda em maiúsculas. "Diablo" é outra marca e continua separada.
- **Onde é corrigido:**
  - `dataform/definitions/silver/stg_produtos.sqlx`: padroniza a grafia da marca.

### 9. Mês faltante
- **O que é:** o MTX-521 reportou 20 dos 21 meses. Falta agosto/2026.
- **Por que importa:** tratar o mês como zero distorceria a cobertura de estoque e a variação.
- **Tratamento:** não inventa valor. A ausência fica visível, e a cobertura usa só os meses reportados.
- **Alerta proposto:** teste de completude (todo distribuidor ativo em todo mês).
- **Onde é corrigido:**
  - `dataform/definitions/gold/tbl_mart_mensal.sqlx`: junta sell-in e sell-out sem perder nenhum lado.
  - `dataform/definitions/analises/vw_consulta_b_doh_set_2026.sqlx`: calcula o DOH só com os meses reportados.

### 10. Períodos diferentes
- **O que é:** o SAP foi extraído em 15/10/2026, com outubro parcial. O MTrix termina em setembro/2026.
- **Por que importa:** comparar o ano inteiro de 2026 com o de 2025 seria injusto.
- **Tratamento:** o calendário marca os meses comparáveis. As comparações usam só janeiro a setembro.
- **Pergunta à VCT:** a comparação janeiro a setembro é a que o negócio quer?
- **Onde é corrigido:**
  - `dataform/definitions/gold/tbl_dim_calendario.sqlx`: marca os meses comparáveis.
  - `dataform/definitions/analises/vw_consulta_a_sell_in_sell_out_2026_x_2025.sqlx`: filtra só jan a set.

## Regras e alertas

**Já existem como testes automáticos no Dataform:**
- Unicidade por nota e item.
- Garrafas por caixa e volume sem vazios.
- Relação um para um entre distribuidor do MTrix e cliente do SAP.
- Sinal correto de venda e devolução.
- Unicidade por mês, distribuidor e produto no sell-out.

**Propostas, ainda não construídas:**
- Completude de meses por distribuidor.
- Alerta se o volume "NÃO MAPEADO" crescer.
- Alerta se a quarentena receber linhas novas.
- Aviso por e-mail quando um teste falhar.

## Premissas que dependem da VCT

Os tratamentos dos problemas 6, 7, 8 e 10 são suposições minhas. Devem ser validadas com quem conhece os dados.
