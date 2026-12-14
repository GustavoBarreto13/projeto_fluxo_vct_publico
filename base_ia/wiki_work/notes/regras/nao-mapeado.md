---
title: "NÃO MAPEADO: linhas sem distribuidor conhecido"
type: regra
area: comercial
projetos: [vct-brasil]
datasets: [vct_analytics]
objetos_fonte: ["vct_analytics.tbl_dim_distribuidor", "vct_analytics.tbl_fct_sell_in", "vct_analytics.tbl_fct_sell_out_estoque"]
aliases: ["não mapeado", "nao mapeado", "sem distribuidor", "órfão", "orphan", "distribuidor_sk 0", "is_nao_mapeado", "sem de-para"]
origem: negocio
status: validado
ultima_atualizacao: 2026-12-13
related: ["[[cliente-sem-cadastro]]", "[[mtx-599]]", "[[distribuidor-e-de-para]]", "[[regional]]"]
destilado_de: cadastros-overview
---

# NÃO MAPEADO: linhas sem distribuidor conhecido

> **Resposta curta:** NÃO MAPEADO (`distribuidor_sk` = 0, `is_nao_mapeado` = verdadeiro) é o "distribuidor" que recebe as linhas cujo cliente SAP ou código MTrix não está no cadastro ou no de-para. **Ele não pertence a nenhuma regional e não entra em rankings.** O volume dele aparece à parte e deve ser citado, nunca somado a uma regional.

Há dois casos medidos: o cliente SAP **100999** (sell-in, sem cadastro) e o código MTrix **MTX-599** (sell-out, sem de-para).

## Exemplo
Cliente 100999: 9 notas, 395 caixas e R$ 129.047,48, entre 13/07/2026 e 25/09/2026. Se a pergunta for "quanto o Sul comprou", esse volume não entra: ele não é do Sul.

## Analogia (não-técnica)
É a caixa "correspondência sem destinatário" do correio: a carta existe e está contada, mas ainda não dá para entregar em nenhum bairro.

## Onde aparece
Linha especial em `tbl_dim_distribuidor`; filtro `NOT is_nao_mapeado` nas consultas certificadas.
