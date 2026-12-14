# TODO — perguntas abertas (a pessoa escreve a resposta em `**Resposta:**`)

Cada item também aparece como `TODO:` na página que ele afeta. Ao responder, a página é atualizada, o `TODO:` sai do texto
e o item vai para `respondidas.md` (não se apaga).

## Negócio (perguntas à VCT)

### N-01 — Devolução entra no sell-in?
Na venda líquida que o negócio chama de "sell-in", as devoluções (12 linhas, -382 caixas, -R$ 113.371,97) são descontadas?
**Afeta:** [[devolucao-negativa]], [[sell-in]], [[valor-liquido]]
**Contexto:** hoje a base desconta; se o negócio quer "vendas brutas", muda todo total.
**Resposta:**

### N-02 — O que o "valor líquido" do SAP inclui?
A coluna `valor_liquido_brl` já desconta impostos e descontos? Quais?
**Afeta:** [[valor-liquido]]
**Contexto:** o assistente não deve prometer o que o "líquido" contém sem saber.
**Resposta:**

### P-01 — O corte do período comparável é jan-set?
Para comparar 2026 com 2025, a VCT quer só jan-set (meses completos nos dois lados) ou jan-out com outubro/2026 parcial?
**Afeta:** [[periodo-comparavel]]
**Contexto:** muda o total de 2026 x 2025 e a variação percentual.
**Resposta:**

### D-01 — Qual a regra do DOH?
A VCT já tem uma regra de cobertura de estoque? A janela de 3 meses (jul-set) e a divisão pelos dias reportados são aceitas?
**Afeta:** [[doh]], [[vw_consulta_b_doh_set_2026]], [[mes-faltante]]
**Contexto:** a janela é escolha do projeto; outro critério muda todos os DOH.
**Resposta:**

### C-01 — Como ordenar o "estoque que mais cresceu"?
Variação absoluta em Cx9L (atual) ou percentual? Entre quais meses (dez/2025 e set/2026)?
**Afeta:** [[crescimento-estoque]]
**Contexto:** a escolha muda quais distribuidores aparecem no topo.
**Resposta:**

## Dados

### E-01 — O estoque do MTrix é do último dia do mês?
**Afeta:** [[estoque-do-distribuidor]], [[estoque-nao-soma-entre-meses]], [[doh]]
**Contexto:** se for média do mês ou outro dia, o DOH e a comparação com o sell-in mudam.
**Resposta:**

### E-02 — O MTX-521 não reportou agosto/2026 ou não vendeu?
**Afeta:** [[mes-faltante]], [[doh]]
**Contexto:** hoje o mês é tratado como ausente (nulo), não como zero.
**Resposta:**

### Q-01 — O MAT3187 tem 12 garrafas por caixa?
**Afeta:** [[garrafas-por-caixa-ausente]], [[conversao-cx9l]]
**Contexto:** o cadastro está vazio; usamos o "CX12" da descrição (428 linhas, 16.530 caixas, 2,58%).
**Resposta:**

### Q-02 — Qual a grafia oficial da marca Casillero del Diablo?
**Afeta:** [[marca-em-maiusculas]]
**Contexto:** o MAT3033 está em maiúsculas; padronizamos para a grafia mista.
**Resposta:**

### Q-03 — Linhas idênticas no SAP são erro de extração?
**Afeta:** [[nf-duplicada]]
**Contexto:** 18 linhas com nota, item e todos os campos iguais; mantemos uma.
**Resposta:**

### M-01 — Quem é o cliente SAP 100999 e qual a regional?
**Afeta:** [[cliente-sem-cadastro]], [[nao-mapeado]]
**Contexto:** 9 notas, 395 caixas, R$ 129.047,48 sem dono.
**Resposta:**

### M-02 — Quem é o código MTrix MTX-599?
**Afeta:** [[mtx-599]], [[nao-mapeado]]
**Contexto:** 30 linhas, 10.734 garrafas sem de-para.
**Resposta:**

### M-03 — Qual produto é o EAN 7891234500017?
**Afeta:** [[ean-sem-cadastro]]
**Contexto:** 7 linhas do MTX-500, 3.912 garrafas na quarentena.
**Resposta:**

## Decisões estruturais

### S-01 — Qual o limite de bytes por consulta do assistente?
**Afeta:** `agent_assets/tabelas_permitidas.yaml`
**Contexto:** o valor de 1 GB é só um exemplo; deve vir do time de dados Global.
**Resposta:**
