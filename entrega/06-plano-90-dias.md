# Plano de 90 dias

**Status: proposta.** O plano parte do que foi construído com os dados do case (fictícios) em dois dias. Os prazos dependem de acessos e de decisões que são de vocês. Eles estão marcados como **(depende de vocês)**.

## A ideia em uma frase

**Mês 1: entender as fontes e ter acesso. Mês 2: as primeiras bases de sell-in e sell-out atualizadas sozinhas. Mês 3: confiar nelas, usá-las no Power BI e preparar o assistente.**

A ordem importa. Automatizar uma fonte que ainda não foi entendida só faz o erro chegar mais rápido.

## O que já existe e vira ponto de partida

Com os dados do case, já foram escritos e executados no BigQuery do próprio autor (não no ambiente de vocês):

- as camadas bruta, tratada e de análise, com o modelo de sell-in, sell-out e estoque em Cx9L;
- as três consultas do case;
- testes de qualidade para os problemas encontrados nos arquivos (por exemplo, notas fiscais repetidas e produtos sem cadastro);
- o desenho da carga automática. Ele foi escrito, mas **não foi implantado nem testado** no Google Cloud.

Isso reduz o trabalho do mês 1. **Não substitui** o diagnóstico: as fontes reais vão ter problemas que os arquivos do case não têm.

## Mês 1 (dias 1 a 30): diagnóstico das fontes e acesso ao GCP

**Objetivo:** saber exatamente o que cada fonte entrega, ter acesso para construir e combinar as definições com o negócio.

| Semana | O que fazer | O que fica pronto |
|---|---|---|
| 1 | Conhecer o time de BI no Brasil, o time de dados Global e o comercial. Entender quem usa cada relatório e que perguntas importam. Pedir os acessos. | Mapa de pessoas e de dores |
| 2 | Listar as fontes (SAP, MTrix, cadastros, planilhas): dono, frequência, formato e como chegam hoje. | Inventário de fontes |
| 3 | Rodar sobre os dados reais as mesmas conferências feitas no case: duplicidade, cadastro faltante, mês sem dado, unidade de medida. Priorizar o que importa. | Lista de problemas, com número e dono |
| 4 | Definir com o negócio o que está em aberto: Cx9L, estoque do distribuidor, DOH, devolução, período comparável. Escrever em um dicionário. | Dicionário v1 assinado pelo comercial |

**Acesso ao GCP (depende de vocês):** projeto com os conjuntos de dados (bruto, tratado, análise), repositório do Dataform, uma pasta de entrada no armazenamento em nuvem, conta de serviço com as permissões mínimas e a região dos dados.

**Sinal de que o mês deu certo:**
- todas as fontes de sell-in e sell-out estão listadas, com dono;
- as regras de Cx9L e de estoque estão escritas e o comercial concorda;
- o acesso permite construir sem pedir ajuda a cada passo.

## Mês 2 (dias 31 a 60): primeiras bases de sell-in e sell-out atualizadas automaticamente

**Objetivo:** sell-in e sell-out chegam, são tratados e testados **sem ninguém montar planilha**.

| Semana | O que fazer | O que fica pronto |
|---|---|---|
| 5 | Ambiente de teste e de produção, repositório e regras para publicar mudanças. | Ambiente pronto |
| 6 | Carga automática dos arquivos de sell-in e sell-out na camada bruta, sem alterar o conteúdo. | Fontes chegando sozinhas |
| 7 | Camadas tratada e de análise (fatos, dimensões e a base mensal) com os testes de qualidade e o aviso quando algo falha. | Base de sell-in e sell-out testada |
| 8 | Reconstrução diária agendada. Conferir os números com os que o time de BI já usa. | Duas bases atualizadas todo dia |

**Sinal de que o mês deu certo:**
- o dado do dia chega sem intervenção;
- um arquivo com problema **para a carga e avisa**, e o dado anterior continua intacto;
- o total de sell-in e de sell-out bate com o que o time de BI já tem, ou a diferença está explicada.

## Mês 3 (dias 61 a 90): confiança, uso e caminho para o assistente

**Objetivo:** as pessoas usam o número novo, e a base fica pronta para o assistente.

| Semana | O que fazer | O que fica pronto |
|---|---|---|
| 9 | Ligar o Power BI à base de análise. Trocar um ou dois relatórios muito usados e aposentar a planilha manual correspondente. | Primeiro painel oficial |
| 10 | Acompanhamento da saúde dos dados (atraso, falhas, linhas separadas) e conferência de que o que existe no BigQuery é o que o código manda. | Painel de saúde |
| 11 | Montar as notas e as consultas aprovadas do assistente, só com o que foi decidido no mês 1. Sem decisão, a nota diz "a confirmar". | Base do assistente v1 |
| 12 | Teste com poucos usuários e perguntas de referência. Registrar acertos e erros. Priorizar os próximos 90 dias (preço, meta, pedidos em carteira). | Resultado do teste e próximo plano |

**O teste do assistente depende de vocês:** acesso ao serviço de IA do Google Cloud e a uma conta de leitura. Sem isso, o mês 3 entrega a base pronta e o desenho do teste, e o teste fica para o mês seguinte.

**Sinal de que o mês deu certo:**
- um relatório antes manual agora sai da base nova;
- o assistente responde as perguntas de referência com a fonte e a data, ou diz que não sabe;
- existe uma lista priorizada do que vem depois.

## O que pode atrasar

| Risco | O que eu faria |
|---|---|
| Acesso ao GCP demora | Pedir o essencial na semana 1. Enquanto isso, continuar no meu projeto de teste com dados fictícios. |
| Cada área tem sua definição de DOH ou de período | Reunião curta e dicionário aprovado pelo comercial no mês 1. |
| O arquivo real não é um retrato completo (só traz o movimento do dia) | Confirmar na semana 2. Se for, a carga muda de substituir para acrescentar. |
| Cadastro de distribuidores desatualizado | Dono definido e teste que avisa quando chega um código novo. |
| Querer fazer tudo | Entregar uma base por vez. A prioridade é o que elimina a planilha mais usada. |

## O que preciso de vocês

- Quem libera o acesso ao GCP e em quanto tempo.
- Os donos de cada fonte.
- Se cada arquivo traz o histórico completo ou só o movimento do dia.
- Quem do comercial valida as definições.
- Se há prazo para o assistente. Se houver, o mês 3 troca prioridade com o Power BI.
