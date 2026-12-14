# Automação: da chegada do arquivo ao Power BI

**Status: proposta.** O código de carga foi escrito, mas **não foi implantado nem testado** no Google Cloud.

## 1. Como os arquivos chegariam no dia a dia

**Status: proposta.** Os pontos marcados com **(a confirmar)** dependem de vocês.

1. Cada fonte chega como um arquivo CSV em uma pasta de armazenamento na nuvem (Cloud Storage), com nome padronizado: `entrada/AAAA-MM-DD/<fonte>.csv`.
2. O arquivo é validado (pasta, data, nome e tipo `.csv`) e copiado, sem alterar nada, para a camada bruta do BigQuery.
3. Se o arquivo vier com problema de formato, a carga falha inteira e o dado anterior fica intacto. O erro é informado, como descrito na seção 2.
4. Depois da carga, o Dataform reconstrói as camadas seguintes e roda os testes de qualidade.

Premissas **(a confirmar)**:
- Cada arquivo traz o **histórico completo**, como nos arquivos do case, e não só o movimento do dia.
- O nome e as colunas seguem o padrão dos arquivos atuais.
- Sell-in e sell-out chegam com frequência regular. Os cadastros chegam quando mudam.

O desenho está detalhado no documento de automação. O código de carga foi escrito, mas **não foi implantado nem testado** no Google Cloud.

## 2. Como o erro é informado

**Status: proposta.** O código de carga já grava a mensagem de erro. O alerta por e-mail é uma configuração no Google Cloud que ainda não foi feita.

Quando uma carga falha, acontecem duas coisas:

1. **A execução do fluxo é marcada como falha.** Isso não depende de ninguém olhar o log.
2. **Uma mensagem de erro é gravada no log**, começando com `[ALERTA-VCT]`. Ela diz qual arquivo falhou, em qual tabela era para entrar e o motivo informado pelo BigQuery. Exemplo: coluna a mais ou linha quebrada.

A partir disso, o aviso chega à equipe por um **alerta no Cloud Monitoring**, que envia e-mail (ou mensagem no Chat) para quem for definido. O dado que já estava no BigQuery continua intacto.

O que **não** é coberto por esse alerta: um arquivo que **nunca chega**. Sem arquivo, nada roda e nada falha. Para isso seria preciso um segundo alerta, do tipo "o arquivo de hoje não chegou até as 9h". Ele ainda não foi desenhado.

## 3. Processamento: o Dataform reconstrói as camadas

Depois que os arquivos estão no raw, o Dataform recria as camadas tratada e final e as três consultas, na ordem das dependências, e roda os testes de qualidade.

Há duas formas de disparar, e elas podem coexistir:

1. **Por horário (versão mínima):** o Dataform roda todo dia em um horário fixo, com folga depois da chegada habitual do arquivo. Pode ser feita já, sem o time de dados Global. Limite: se o arquivo atrasar, reprocessa o dado antigo sem avisar.
2. **Pelo fluxo de carga (proposta):** ao final da carga, quando os arquivos obrigatórios do dia chegaram, o fluxo chama o Dataform. Reage à chegada, mas é mais complexo e depende de implantação.

**Se um teste falhar:** a execução é marcada como falha e o alerta dispara. As tabelas já recriadas ficam com o dado novo. Impedir que o dado com problema chegue ao Power BI é uma decisão a tomar com a VCT (ver seção 4).

### Conferência do que existe (espelho)

Os testes dizem se os **dados** estão certos. Falta dizer se as **tabelas** estão como o código manda. Para isso propomos um espelho: depois de cada execução, um script lê os arquivos do Dataform (o que deveria existir) e o catálogo do BigQuery (o que existe de fato) e grava os dois lado a lado, em arquivos de texto.

Ele aponta, por exemplo, uma tabela que o código define e não foi criada, uma tabela criada à mão que nenhum arquivo define, uma tabela sem a divisão por mês combinada, ou uma consulta que virou tabela. O script só lê, nunca altera o BigQuery, e sempre usa limite de bytes. Se houver diferença, ele termina com erro e o alerta da seção 2 pode avisar.

Existe uma versão ilustrativa, testada só com um exemplo escrito à mão; **ainda não foi executada num BigQuery real**. Quem roda e agenda é o time de dados Global.

## 4. Do dado pronto ao Power BI

**Status: proposta.** Nada disso foi construído nem testado.

**O que o Power BI lê:** somente o dataset final (`vct_analytics`):
- as dimensões e os fatos;
- o resumo mensal;
- as três consultas.

Ele **não** lê as camadas bruta e tratada.

**Como conecta:** pelo conector nativo do BigQuery, com uma conta de serviço de **somente leitura** (acesso aos dados do dataset final e permissão para executar consultas). Nenhum acesso de escrita.

**Importar ou consultar em tempo real:**
- **Importação agendada (recomendada):** o Power BI guarda uma cópia e atualiza em horário fixo. É rápida para o usuário e custa pouco. O volume é pequeno.
- **Consulta em tempo real:** o dado está sempre atual, mas cada abertura do relatório consulta o BigQuery e gera custo.

**Quando atualizar:** o horário de atualização do Power BI fica **depois** do fim do processamento. Exemplo: o Dataform roda às 7h e o Power BI atualiza às 8h. Uma evolução é o fluxo avisar o Power BI no fim da execução.

**Como evitar dado com problema no relatório (a decidir):** se um teste crítico falhar, o Power BI manteria o último dado bom. Isso exige separar o que é testado do que é publicado.

**Custo e desempenho:** as tabelas finais são particionadas por mês, então cada leitura lê só os meses necessários.

**Dados sensíveis:** cliente e valor podem exigir mascaramento (LGPD). Esse ponto é para combinar com o time de dados Global.

## 5. Quem faz o quê: time de dados Global e time de BI no Brasil

A regra de bolso: **plataforma e infraestrutura ficam com o time de dados Global; significado dos dados e regras de negócio ficam com o time de BI no Brasil.**

| Tema | Pedido ao time de dados Global | Fica com o time de BI no Brasil |
|---|---|---|
| Projeto e datasets | Criar o projeto e os datasets, em desenvolvimento e produção | Definir os nomes e o que vai em cada camada |
| Dataform | Habilitar, criar o repositório, ligar ao Git, contas de serviço e permissões | Escrever as transformações, os testes e a documentação |
| Pasta de arquivos (bucket) | Criar, definir ciclo de vida e criptografia | Padrão de nome do arquivo e frequência |
| Acessos | Contas de serviço, permissões mínimas, acesso do Power BI e da IA | Dizer quem precisa ver o quê |
| Gatilho e agenda | Implantar o gatilho de arquivo novo, o fluxo e os segredos | Definir a sequência, as dependências e o que fazer em falha |
| Alertas |  | Canal de alerta e alertas de falha. Definir quais alertas importam e quem recebe |
| Publicação | Pipeline de promoção entre desenvolvimento e produção | Revisão do código |
| Custos | Orçamento, alertas de gasto, limite de bytes por consulta | Boas práticas de consulta (particionar, escolher colunas) |
| Regras de negócio | — | Cx9L, DOH, devolução, "não mapeado", período comparável |
| De-para e cadastros | — | Manter o de-para, tratar órfãos, falar com SAP e MTrix |
| Modelo e métricas | — | Desenhar o modelo e as métricas |

**O que eu pediria ao time de dados Global na primeira semana:**
1. Projetos e datasets de desenvolvimento e produção.
2. A pasta de arquivos (bucket).
3. O repositório do Dataform ligado ao Git.
4. Uma conta de serviço e acesso de leitura para o Power BI.

## 6. O que perguntaríamos para a produção

1. Cada arquivo é um retrato completo do histórico ou só o movimento do dia?
2. Em que dias e horários o SAP e o MTrix entregam os arquivos?
3. O nome e as colunas dos arquivos são fixos? Quem avisa se mudarem?
4. Quem coloca os arquivos na pasta de entrada, o time de BI no Brasil ou o time de dados Global?
5. Quem mantém a planilha de-para dos distribuidores?
6. Quem deve receber o alerta de falha na carga, e por qual canal (e-mail ou Chat)?
7. Até que horas o arquivo do dia deve ter chegado, para disparar o alerta de arquivo ausente?
8. O Power BI deve importar os dados de forma agendada ou consultar o BigQuery em tempo real?
9. Quem é o dono do modelo no Power BI e do horário de atualização?
10. Os dados de cliente e de valor precisam de mascaramento (LGPD) para quem consome?
