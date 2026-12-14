// Arquivo: definitions/sources/declaracoes_raw.js
//
// O QUE FAZ: avisa o Dataform que 5 tabelas JÁ EXISTEM no BigQuery (as sh_*, que você carregou à mão
// no dataset vct_raw). "declare" quer dizer: "esta tabela existe fora do Dataform; não crie, não apague,
// só me deixe usá-la".
//
// POR QUE (erro que isto evita): não é um erro dos dados, é uma exigência do Dataform. Sem este aviso,
// qualquer arquivo que use ${ref("vct_raw", "sh_sell_in_sap")} falha ao compilar com "tabela não encontrada",
// porque o Dataform só enxerga tabelas que ele mesmo cria ou que alguém declarou.
// É um arquivo .js (e não 5 .sqlx) porque é a mesma frase repetida 5 vezes; num laço, escreve-se uma vez.
//
// EXEMPLO: o arquivo stg_sell_in_numerada usa ${ref("vct_raw", "sh_sell_in_sap")}. Isso só funciona porque
// "sh_sell_in_sap" está na lista abaixo.

// Lista com o nome exato de cada tabela dentro do dataset vct_raw.
const tabelasRaw = [
  "sh_sell_in_sap",            // notas fiscais da VCT para os distribuidores (sell-in), vem do SAP
  "sh_sell_out_mtrix",         // vendas e estoque dos distribuidores (sell-out), vem do MTrix
  "sh_produtos",               // cadastro de produtos (marca, garrafas por caixa, volume)
  "sh_clientes_sap",           // cadastro de clientes do SAP (regional, canal)
  "sh_de_para_distribuidor",   // tabela que liga o código do MTrix ao código do SAP
];

// Para cada nome da lista, cria uma declaração apontando para vct_raw.<nome>.
// Não informamos o projeto: o Dataform usa o "defaultProject" do workflow_settings.yaml.
tabelasRaw.forEach((nomeDaTabela) => {
  declare({
    schema: "vct_raw",     // dataset onde a tabela mora
    name: nomeDaTabela,    // nome da tabela
  });
});
