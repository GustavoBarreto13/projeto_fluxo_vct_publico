# Índice da base de conhecimento (amostra do case VCT)

Catálogo único. Leia primeiro; atualize a cada operação. Status: `validado` = decidido e aplicado no código; `tem_todo` = há suposição a confirmar (ver `TODO.md`).

## Docs (camada da pessoa, não vão ao assistente)

- [[tbl_dim_distribuidor]] (cadastros/dictionaries): Dicionário: tbl_dim_distribuidor (e tbl_dim_calendario)
- [[tbl_dim_produto]] (cadastros/dictionaries): Dicionário: tbl_dim_produto
- [[cadastros-overview]] (cadastros/overview): Cadastros: visão geral do domínio
- [[tbl_fct_sell_out_estoque]] (estoque/dictionaries): Dicionário: tbl_fct_sell_out_estoque
- [[tbl_mart_mensal]] (estoque/dictionaries): Dicionário: tbl_mart_mensal
- [[fluxo-sell-out-estoque]] (estoque/flows): Fluxo do sell-out e estoque: do arquivo do MTrix até a tabela final
- [[vw_consulta_b_doh_set_2026]] (estoque/objects): Objeto: vw_consulta_b_doh_set_2026 (cobertura de estoque em setembro/2026)
- [[estoque-overview]] (estoque/overview): Estoque e sell-out: visão geral do domínio
- [[tbl_fct_sell_in]] (vendas/dictionaries): Dicionário: tbl_fct_sell_in
- [[fluxo-sell-in]] (vendas/flows): Fluxo do sell-in: do arquivo do SAP até a tabela final
- [[vendas-overview]] (vendas/overview): Vendas (sell-in): visão geral do domínio

## Notas (camada do assistente)

### Conceitos

- [[cx9l]]: Cx9L: a caixa de 9 litros, a unidade oficial de volume (`validado`)
- [[distribuidor-e-de-para]]: Distribuidor, código SAP, código MTrix e de-para (`validado`)
- [[estoque-do-distribuidor]]: Estoque do distribuidor (`tem_todo`)
- [[regional]]: Regional: o grupo geográfico do distribuidor (`validado`)
- [[sell-in]]: Sell-in: o que a VCT fatura para o distribuidor (`validado`)
- [[sell-out]]: Sell-out: o que o distribuidor vende ao mercado (`validado`)

### Cálculos

- [[conversao-cx9l]]: Como cada coluna em Cx9L é calculada (`validado`)
- [[crescimento-estoque]]: Crescimento do estoque: onde o estoque mais cresceu em 2026 (`tem_todo`)
- [[doh]]: DOH: cobertura de estoque em dias (`tem_todo`)
- [[estoque-cx9l]]: Métrica estoque_cx9l e cx9l_estoque: estoque em Cx9L (`tem_todo`)
- [[estoque-garrafas]]: Métrica estoque_final_garrafas: estoque em garrafas (`tem_todo`)
- [[sell-in-caixas]]: Métrica sell_in_caixas e qtd_caixas: caixas faturadas (`validado`)
- [[sell-in-cx9l]]: Métrica sell_in_cx9l e cx9l: sell-in em Cx9L (`validado`)
- [[sell-out-cx9l]]: Métrica sell_out_cx9l e cx9l_vendido: sell-out em Cx9L (`validado`)
- [[sell-out-garrafas]]: Métrica sell_out_garrafas e qtd_vendida_garrafas: garrafas vendidas (`validado`)
- [[valor-liquido]]: Valor líquido em reais e preço por Cx9L (`tem_todo`)

### Regras

- [[data-de-corte]]: Data de corte: SAP até 15/10/2026 e MTrix até setembro/2026 (`validado`)
- [[devolucao-negativa]]: Devolução entra negativa nas vendas líquidas (`tem_todo`)
- [[estoque-nao-soma-entre-meses]]: Estoque não se soma entre meses (`tem_todo`)
- [[nao-mapeado]]: NÃO MAPEADO: linhas sem distribuidor conhecido (`validado`)
- [[periodo-comparavel]]: Período comparável: 2026 contra 2025 só de janeiro a setembro (`tem_todo`)

### Qualidade

- [[cliente-sem-cadastro]]: Cliente 100999 no SAP sem cadastro (`tem_todo`)
- [[ean-sem-cadastro]]: EAN do MTrix sem produto cadastrado (`tem_todo`)
- [[garrafas-por-caixa-ausente]]: Garrafas por caixa vazias no produto MAT3187 (`tem_todo`)
- [[marca-em-maiusculas]]: Marca escrita de duas formas no cadastro (`tem_todo`)
- [[mes-faltante]]: Distribuidor sem sell-out em um mês (`tem_todo`)
- [[mtx-512-duas-ligacoes]]: Código MTX-512 ligado a dois clientes no de-para (`validado`)
- [[mtx-599]]: Código MTX-599 do MTrix sem de-para (`tem_todo`)
- [[nf-duplicada]]: Notas fiscais repetidas no SAP (`tem_todo`)

### Fontes

- [[tbl-dim-distribuidor]]: Tabela tbl_dim_distribuidor: cadastro de distribuidores (`validado`)
- [[tbl-dim-produto]]: Tabela tbl_dim_produto: cadastro de produtos (`validado`)
- [[tbl-fct-sell-in]]: Tabela tbl_fct_sell_in: notas fiscais do SAP (`validado`)
- [[tbl-fct-sell-out-estoque]]: Tabela tbl_fct_sell_out_estoque: vendas e estoque do distribuidor (`validado`)
- [[tbl-mart-mensal]]: Tabela tbl_mart_mensal: sell-in, sell-out e estoque lado a lado (`validado`)
