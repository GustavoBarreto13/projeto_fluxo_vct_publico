# Uso de IA no case

O case diz: *"O uso de IA é permitido e bem-vindo. Conte como usou: o que pediu, o que aproveitou e o que corrigiu."*

Este documento responde as três perguntas. Ele mostra também **o processo** que usei para não aceitar nada da IA sem conferir. O histórico completo das conversas está no link ao final.

---

## 1. Resumo em uma frase

**A IA mediu, propôs e escreveu. Eu defini as regras do trabalho, tomei as decisões, executei tudo no BigQuery e conferi cada número contra uma segunda conta independente.**

---

## 2. Ponto de partida

- Recebi o case com 6 entregas e 5 arquivos de dados. Os dados são fictícios: 12 distribuidores, 20 produtos, de janeiro de 2025 a outubro de 2026.
- Eu já tinha usado **Dataform** e **modelagem dimensional**. O que era novo para mim era o negócio: **sell-in e sell-out do canal físico**, com distribuidor, estoque no meio do caminho e reporte mensal.
- Isso definiu o papel da IA. Além de produzir, ela tinha que me ajudar a dominar as regras desse negócio (Cx9L, estoque como foto, cobertura em dias) a ponto de eu **defender cada decisão** numa conversa técnica.

---

## 3. Ferramenta e limites de acesso

- **Ferramenta:** um assistente de IA no terminal (Claude Code), trabalhando na pasta do projeto.
- **A IA tinha acesso a:** os CSVs do case, o código, a documentação e o enunciado.
- **A IA NÃO tinha acesso ao BigQuery.** Todo comando no BigQuery fui eu que executei, e eu trazia o resultado de volta.
- **Nada saía da máquina sem eu aprovar:** nenhum e-mail enviado, nenhum push para o repositório, nenhum documento publicado.

O limite foi de propósito. A IA podia errar à vontade num rascunho, mas nada chegava ao banco de dados ou à VCT sem passar por mim.

---

## 4. O processo, passo a passo

### Passo 0: planejar todas as tarefas

No começo, quebrei o case em **21 tarefas no meu app de tarefas pessoal**, cada uma com prazo, de 11/12 até a apresentação. Alternei tarefas de **construir** e de **estudar**:
- estudar o negócio (sell-in, sell-out, estoque), o modelo de dados, Cx9L e DOH e os problemas de qualidade;
- construir a estrutura, as dimensões, os fatos, os testes e as 3 consultas;
- preparar o BigQuery pessoal, com orçamento e alerta de custo;
- estudar as consultas e ensaiar o ajuste ao vivo;
- montar os slides, preencher este registro e ensaiar a apresentação em voz alta.

O plano mudou no caminho, e a lista acompanhou. Exemplos: a construção começou numa ferramenta local e foi para o BigQuery; tarefas de revisão e de decisão foram acrescentadas quando apareceram.

### Passo 1: regras antes de começar

Antes de qualquer código, escrevi um **arquivo de instruções** que a IA lê no início de toda conversa. As regras principais:

1. **Nunca inventar número.** Todo número citado vem de uma medição nos arquivos ou de uma consulta executada.
2. **Marcar o status de tudo:**
   - *MEDIDO* quando veio dos dados;
   - *EXECUTADO* quando rodou no BigQuery;
   - *PROPOSTO* quando é só desenho;
   - *A CONFIRMAR* quando é suposição que depende da VCT.
3. **Suposição é escrita.** O próprio case pede: "se fizer uma suposição, escreva qual foi".
4. **Nunca descartar linha em silêncio.** Se uma linha sai de um cálculo, existe uma tabela ou contagem que prova quantas e por quê.
5. **Comentar todo código em português, linha a linha**, explicando o quê e o porquê. Quem for manter não precisa adivinhar.
6. **Didática:** cada documento define cada termo, usa analogia e exemplo numérico pequeno e termina com "como explicar numa frase".
7. **Privacidade:** nenhum identificador de projeto, e-mail ou dado sensível nos arquivos entregues.

Mantive esse arquivo atualizado durante todo o case, com uma tabela de estado ("o que existe, o que foi executado, o que falta"). Assim, cada nova conversa começava sabendo onde o trabalho estava.

### Passo 2: medir antes de decidir

1. Primeiro, eu listei os problemas que via nos arquivos.
2. Depois, pedi à IA para **confirmar e medir** cada um, direto nos CSVs.
3. A IA mediu e **acrescentou achados** que eu não tinha visto.
   - Exemplo: o distribuidor MTX-512 aparece ligado a dois clientes. A IA notou que um deles (100135) já pertence a outro distribuidor (MTX-515). Isso indica qual das duas ligações é o erro.
4. Resultado: **10 problemas, cada um com tamanho medido** em linhas, caixas, garrafas ou reais. Exemplos:
   - 18 notas fiscais repetidas;
   - R$ 129.047,48 de venda para um cliente que não existe no cadastro;
   - 3.912 garrafas de um produto sem cadastro.

Também conferimos que as abas do Excel e os CSVs têm o mesmo conteúdo.

### Passo 3: a IA propõe, eu decido, e a decisão fica escrita

Para cada escolha, a IA trazia as opções com prós e contras. Eu decidia. Cada decisão foi registrada com:
- a escolha e as alternativas descartadas;
- o motivo;
- o status: **confirmada por mim** ou **a confirmar com a VCT**.

Foram cerca de 27 decisões registradas.

Separei os dois tipos de decisão:
- **Decisões técnicas** (ferramenta, nomes, estrutura): eu decidi e estão fechadas.
- **Regras de negócio que mudam números** (período comparável, regra do DOH, como medir o crescimento de estoque): ficaram como **a confirmar**. Viraram perguntas para a VCT, em vez de serem apresentadas como verdade.

### Passo 4: código com rastro

Todo arquivo do Dataform tem um cabeçalho fixo, que eu pedi:
- **O QUE FAZ;**
- **POR QUE:** o problema real que motivou aquele código;
- **EXEMPLO:** um caso real dos dados, com o número.

Exemplo de cabeçalho: *"o cliente 100999 tem 9 notas e R$ 129.047,48; um cruzamento rígido apagaria essa venda; por isso o cruzamento mantém a linha e marca como NÃO MAPEADO."*

Junto, cada arquivo leva **testes automáticos**: chave única, campos obrigatórios e sinal da devolução. O Dataform roda os testes a cada execução.

### Passo 5: eu executo, uma réplica independente confere

Este é o passo mais importante contra alucinação:

1. A IA escrevia o código.
2. **Eu executava no BigQuery**, camada por camada: bruta → tratada → final → consultas.
3. Em paralelo, a IA recalculava **os mesmos números direto nos CSVs**, com uma réplica em Python. É uma segunda conta, feita por outro caminho.
4. Cada script de consulta termina com uma **conferência automática**. Ela compara o número do BigQuery com o esperado pela réplica e marca **ok** ou **falha**, com tolerância de 0,01.
5. Só considerei pronto o que passou nos dois. Exemplos de números conferidos assim:
   - sell-in de jan a set: 222.130 Cx9L em 2025 e 230.447 em 2026;
   - estoque total de setembro: 43.435,417 Cx9L;
   - 1º do ranking de crescimento de estoque: Gama Distribuição, marca Reservado, +978,167 Cx9L.

Se as duas contas discordassem, havia um erro em uma delas, e a investigação começava ali.

### Passo 6: estudar para defender

Depois de construir, usei a IA como **professora**:
- Ela explicou cada tabela coluna por coluna, cada tipo de JOIN e cada consulta passo a passo, com analogias:
  - o estoque como uma **caixa d'água**: o sell-in enche, o sell-out esvazia;
  - as camadas como **despensa, bancada e prato**.
- No fim de cada explicação, eu respondia **perguntas de fixação**.
- Preparamos os ajustes que a banca pode pedir ao vivo, com a linha exata a mudar em cada consulta.

Separei os documentos em dois conjuntos:
- **Entrega:** escrita para a VCT, em linguagem de negócio. Só entra no repositório **depois que eu revisei e aprovei**.
- **Estudo:** só para mim, nunca vai para o repositório.

Foi estudando que achei erros que tinham passado (ver seção 7).

---

## 5. O que pedi e o que aproveitei, por entrega

| Entrega | O que pedi | O que aproveitei |
|---|---|---|
| Fontes e diagnóstico | Ler o case, conferir Excel × CSV e medir os problemas | Os 10 problemas com tamanho e exemplo real |
| 1. Modelo | Propor camadas, fatos, dimensões, grão e nomes | O modelo em estrela, o grão de cada tabela e o padrão de nomes, que ajustei |
| 2. Consultas | Escrever as 3 consultas e calcular os resultados esperados | As 3 consultas, a conferência automática e a leitura de negócio dos resultados |
| 3. Qualidade | Tratar cada problema sem perder linha e criar testes | Tratamento, tabelas de quarentena e de duplicatas removidas, e testes automáticos |
| 4. Automação | Desenhar a atualização diária e escrever o código da carga | O desenho e o código da carga (escrito, não implantado) |
| 5. Base para IA | Montar uma amostra da base de conhecimento que um assistente comercial usaria | Notas, contratos de métrica, consultas certificadas, tabelas permitidas e um verificador automático |
| 6. Plano de 90 dias | Quebrar em 3 meses a partir do que foi feito no case, com a dica que recebi | O plano mês a mês, com sinais de sucesso e riscos |
| Apresentação | Montar os slides com a história e as anotações de fala | Os 15 slides, revisados por mim |

**Apoio ao longo do caminho:**
- um guia de configuração do BigQuery e do Dataform, que eu segui;
- scripts equivalentes para rodar direto no editor do BigQuery (plano B, caso o Dataform travasse);
- um verificador da base de conhecimento: tamanho máximo das notas, links e se toda métrica tem uma nota explicando a conta.

---

## 6. O que eu decidi

| Decisão | O que a IA tinha proposto ou o que eu mudei |
|---|---|
| Construir tudo no BigQuery com Dataform | Havia a opção de começar numa ferramenta local. Decidi por uma única fonte da lógica, na plataforma que a VCT usa |
| Nomes dos datasets: `vct_raw`, `vct_trusted`, `vct_analytics` | Criei e nomeei no BigQuery |
| Estrutura de pastas do Dataform (`sources`, `silver`, `gold`, `ops`) | A IA tinha proposto outra estrutura. Mudei, e a IA adaptou o que já existia |
| Prefixo pelo tipo de objeto: `tbl_` tabela, `vw_` view | Eu defini |
| Data de ingestão e de processamento em toda tabela | Eu pedi ("coloca data de ingestão em tudo") |
| Partição mensal nas tabelas finais | Eu pedi ("tem que particionar") |
| Cabeçalho "o que faz / por que / exemplo" em todo arquivo | Eu pedi |
| Casos sem cadastro: "NÃO MAPEADO" para cliente e distribuidor, quarentena para produto | A IA propôs; eu confirmei |
| MTX-512: manter só o cliente 100128 | A IA propôs com a evidência; eu confirmei como suposição a validar |
| Não implantar a automação no Google Cloud | Eu decidi: entra como desenho, com o código da carga escrito |
| Versão curta da carga | Eu pedi, porque a versão completa (cerca de 460 linhas) era grande demais para explicar |
| Saída do script de conferência de estrutura no formato do Dataform | Eu corrigi o formato que a IA tinha escolhido |
| Janela de 3 meses no DOH e uma consulta extra (b2) que olha para o fim do ano | Ao estudar, perguntei se os 3 meses evitavam a sazonalidade. A IA mediu a venda mês a mês e mostrou que não: o fim do ano vende mais. Mantive os 3 meses (o planejamento de Black Friday começa cerca de 3 meses antes) e pedi a consulta que projeta o ritmo de out a dez |

---

## 7. O que corrigi: onde a IA errou

### Erros pegos ao executar no BigQuery

| Erro da IA | Como foi pego | Correção |
|---|---|---|
| Afirmou que um comando recriaria uma tabela já existente com a partição nova | O BigQuery recusou o comando | Apagar a tabela antes de recriar com a partição |
| O guia assumia que as tabelas tratadas já existiam | O Dataform respondeu "tabela não encontrada" | Script para criar as tabelas tratadas direto no editor do BigQuery |
| Usou um nome de projeto de exemplo no guia de configuração | Ao seguir o guia | Trocado pelo nome real |

### Erros pegos na revisão

| Erro da IA | Como foi pego | Correção |
|---|---|---|
| Documentou que um teste que falha impede a criação das tabelas seguintes | Conferência do comportamento real do Dataform | Por padrão, não impede. Documentação corrigida, e o slide de automação não promete isso |
| Citou como duplicada uma nota fiscal que não era | Conferência do exemplo contra os dados | Trocado por um caso real |
| Escreveu a automação com uma regra de "e/ou" errada e um YAML inválido | Revisão pedida à própria IA | Regra e arquivo corrigidos |

### Erros pegos ao estudar e preparar a apresentação

| Erro da IA | Como foi pego | Correção |
|---|---|---|
| Instrução incompleta para mudar o mês-base da consulta de crescimento de estoque: dizia para trocar uma data, mas eram três trocas | Eu achei ao estudar a consulta | Comentário corrigido e script regenerado. Com a troca de uma data só, o resultado sairia errado ao vivo |
| Comparou duas somas feitas sobre conjuntos diferentes de linhas (89 contra 103) e tirou uma conclusão disso | Revisão ao explicar a consulta | Explicação refeita: aquelas somas não se subtraem |
| No slide, a fórmula da Cx9L não batia com o exemplo ao lado | Revisão visual dos slides | Fórmula corrigida |
| Um slide dizia que o teste "avisa" quando falha, mas o alerta ainda é proposta | Revisão do slide contra o que existe | Texto trocado: a execução fica marcada como falha |

### Correções de rumo (não eram erro, mas não serviam)

- **Dicionário de dados:** não ligava cada métrica a uma explicação. Pedi que **toda métrica tivesse uma nota própria**, com a conta e um exemplo. A IA reescreveu e passou a checar isso automaticamente (13 de 13 métricas cobertas).
- **Linguagem dos documentos para a VCT:** citavam documentos internos e códigos de decisão. Pedi que fossem lidos por quem não estava na conversa. Tiramos as citações também dos comentários do código.
- **Papéis:** pedi para nomear as equipes pelo papel, "time de dados Global" e "time de BI no Brasil", em vez de pelo país.
- **Slide de uso de IA:** estava vago, uma lista de entregas. Pedi que mostrasse o **processo**, com os resultados resumidos.
- **Apresentação:** tirei o anexo para ficar em 15 slides, como o case pede.

---

## 8. Como garanti que não era alucinação

1. **Número só com origem:** cada número tem uma consulta salva ou uma medição reproduzível.
2. **Duas contas independentes:** BigQuery de um lado, réplica em Python nos CSVs do outro, comparadas automaticamente.
3. **Testes automáticos no Dataform**, rodando a cada execução.
4. **Contagem que fecha:** por exemplo, 4.314 linhas de sell-out recebidas = 4.307 na tabela final + 7 na quarentena. Nenhuma linha some sem deixar rastro.
5. **Status explícito em tudo:** medido, executado, proposto ou a confirmar. Nada é apresentado como existente sem existir. A automação, o assistente e o script de conferência de estrutura aparecem como proposta.
6. **Verificação antes de entregar:** antes de cada documento ir para o repositório, uma busca automática por termos que não podiam aparecer (identificadores internos, códigos de decisão, dados pessoais). O repositório usa uma **lista de permitidos**: nada entra por descuido, só o que foi liberado de propósito.

---

## 9. Linha do tempo

| Quando | O que aconteceu |
|---|---|
| 08/12 | Recebi o case |
| 11/12 | Planejei as 21 tarefas no meu app de tarefas. A IA leu o case e mediu os dados. Os 10 problemas foram medidos. Primeiro plano das entregas |
| 12/12 | Decidi a ferramenta (BigQuery com Dataform). Criei o projeto e carreguei os dados. A camada tratada foi escrita e executada |
| 13/12 | Camada final, testes e as 3 consultas executados e conferidos. Desenho da automação. Documentos de entrega revisados por mim. Base para o assistente. Plano de 90 dias |
| 14/12 | Estudo aprofundado das consultas, correção do que o estudo revelou, a apresentação e a consulta extra (b2), escrita mas ainda não executada |

---

## 10. O que eu faria diferente

- **Começar este registro no primeiro dia.** Reconstruir depois dá mais trabalho e perde detalhe.
- **Pedir a réplica independente desde a primeira tabela.** Ela pegou mais erro do que qualquer revisão de leitura.
- **Separar desde o início o documento para o cliente do material de estudo.** Fiz essa separação no meio do caminho, e foi preciso reescrever.

---

## 11. Limites que deixo claros

- Os dados do case são fictícios. Os números servem para provar o método, não como leitura do mercado real.
- **Não foi executado:**
  - a automação no Google Cloud;
  - as consultas certificadas da base do assistente;
  - o script que compara o código com o que existe no BigQuery.
- O assistente de IA comercial **não existe**: o que existe é a base preparada para ele.
- As regras de negócio marcadas como "a confirmar" dependem da VCT e podem mudar os números das consultas.

---

## 12. Histórico das conversas

Link da sessão: _(colar aqui o link compartilhado)_
