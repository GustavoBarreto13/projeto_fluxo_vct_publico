// gerar_slides.js — gera a apresentação do case VCT Brasil em PowerPoint (.pptx).
//
// O QUE FAZ: monta os 15 slides da apresentação com pptxgenjs,
// uma biblioteca que escreve arquivos .pptx a partir de JavaScript.
// POR QUE um script, e não slides feitos à mão: todo número dos slides fica escrito aqui, num lugar só,
// e dá para gerar o arquivo de novo depois de qualquer correção.
// DE ONDE VÊM OS NÚMEROS: calculados nos CSVs originais com a mesma lógica das consultas do Dataform
// (réplica em Python) e conferidos no BigQuery pela conferência do script manual das consultas.
//
// USO:
//   NODE_PATH=<pasta com node_modules> node gerar_slides.js <arquivo_saida.pptx> <apply_theme.js>
//
// Cores e fontes ficam no TEMA (objeto THEME). Os slides usam só cores do tema (C.accent1 etc.), então
// trocar o laranja por outra cor é mudar uma linha.

const pptxgen = require("pptxgenjs");                // biblioteca que cria o .pptx
const SAIDA = process.argv[2] || "apresentacao-vct.pptx"; // arquivo que será gravado
const { applyTheme } = require(process.argv[3]);      // função que grava as cores do tema dentro do .pptx

// ---------------------------------------------------------------------------------------------
// 1. TEMA: cores e fontes da apresentação
// ---------------------------------------------------------------------------------------------
const THEME = {
  name: "VCT Case",
  headFontFace: "Calibri",    // títulos (fonte segura: existe em todo Office)
  bodyFontFace: "Calibri",    // texto
  colors: {
    dk1: "1F2328",            // texto principal (quase preto)
    lt1: "FFFFFF",            // fundo branco
    dk2: "4B5563",            // texto secundário (cinza escuro)
    lt2: "F3F4F6",            // fundo de cartões (cinza bem claro)
    accent1: "E8710A",        // LARANJA: a cor de destaque pedida
    accent2: "9CA3AF",        // cinza médio (série de comparação nos gráficos)
    accent3: "FBE3CC",        // laranja bem claro (fundo de destaque)
    accent4: "1F2328",        // escuro (capa e divisor)
    accent5: "B45309",        // laranja escuro (texto sobre fundo claro)
    accent6: "D1D5DB",        // cinza claro (linhas)
    hlink: "E8710A",
    folHlink: "B45309",
  },
};
const HEX = THEME.colors;     // atalho para as opções que só aceitam hexadecimal (gráficos, sombras)

// ---------------------------------------------------------------------------------------------
// 2. APRESENTAÇÃO E LAYOUTS (as "molduras" dos slides)
// ---------------------------------------------------------------------------------------------
const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE";  // 13,33" x 7,5" (widescreen 16:9)
pres.title = "Case Especialista em Dados - VCT Brasil";
pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
const C = pres.SchemeColor;   // cores do tema (seguem o tema se ele mudar)
const W = 13.333;             // largura do slide, em polegadas

// Rodapé comum aos slides de conteúdo
const RODAPE = "VCT Brasil · Case Especialista em Dados";

// Layout da CAPA: fundo escuro, título grande e subtítulo laranja
pres.defineSlideMaster({
  title: "CAPA",
  background: { color: HEX.dk1 },
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: 0.8, y: 2.2, w: 11.7, h: 1.9,
      fontSize: 44, bold: true, color: C.background1, valign: "bottom", align: "left", margin: 0 }, text: "" } },
    { placeholder: { options: { name: "body", type: "body", x: 0.8, y: 4.35, w: 11.7, h: 1.0,
      fontSize: 20, color: C.accent1, valign: "top", margin: 0 }, text: "" } },
  ],
});

// Layout de CONTEÚDO: fundo branco, título no topo, rodapé e número da página
pres.defineSlideMaster({
  title: "CONTEUDO",
  background: { color: HEX.lt1 },
  margin: [0.5, 0.6, 0.6, 0.6],
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: 0.6, y: 0.35, w: 12.1, h: 1.0,
      fontSize: 30, bold: true, color: C.text1, valign: "middle", align: "left", margin: 0 }, text: "" } },
    { text: { text: RODAPE, options: { x: 0.6, y: 7.0, w: 8, h: 0.3, fontSize: 10, color: HEX.dk2, margin: 0 } } },
  ],
  slideNumber: { x: 12.2, y: 7.0, w: 0.5, h: 0.3, fontSize: 10, color: HEX.dk2, align: "right" },
});

// ---------------------------------------------------------------------------------------------
// 3. PEÇAS REUTILIZÁVEIS (cartões, círculos numerados, setas, números grandes)
// ---------------------------------------------------------------------------------------------

// Cartão: retângulo arredondado com fundo cinza claro (ou outra cor), sem borda
function cartao(s, x, y, w, h, nome, cor) {
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
    x, y, w, h, rectRadius: 0.08, fill: { color: cor || C.background2 }, line: { type: "none" }, objectName: nome,
  });
}

// Círculo laranja com um número ou letra dentro: o "motivo visual" repetido em toda a apresentação
function circulo(s, x, y, rotulo, nome, d) {
  const tam = d || 0.55;
  s.addShape(pres.shapes.OVAL, { x, y, w: tam, h: tam, fill: { color: C.accent1 }, line: { type: "none" }, objectName: nome });
  s.addText(String(rotulo), { x, y, w: tam, h: tam, fontSize: 18, bold: true, color: C.background1,
    align: "center", valign: "middle", margin: 0, isTextBox: true, objectName: nome + " rótulo" });
}

// Seta horizontal (linha com ponta) entre caixas
function seta(s, x, y, w, nome) {
  s.addShape(pres.shapes.LINE, { x, y, w, h: 0, line: { color: HEX.dk2, width: 1.75, endArrowType: "triangle" }, objectName: nome });
}

// Texto simples (atalho para não repetir as opções comuns)
function texto(s, t, o) {
  s.addText(t, Object.assign({ isTextBox: true, margin: 0, color: C.text1, fontSize: 16, valign: "top" }, o));
}

// Número grande com legenda embaixo (para destacar um resultado)
function destaque(s, x, y, w, numero, legenda, nome, cor) {
  texto(s, numero, { x, y, w, h: 0.95, fontSize: 54, bold: true, color: cor || C.accent1, valign: "bottom", objectName: nome });
  texto(s, legenda, { x, y: y + 1.0, w, h: 0.8, fontSize: 15, color: C.text2, objectName: nome + " legenda" });
}

// Lista com marcadores (cada item com bullet; breakLine em todos menos o último)
function lista(itens, tam) {
  return itens.map((t, i) => {
    const runs = typeof t === "string" ? { text: t } : t;
    return { text: runs.text, options: Object.assign({ bullet: { indent: 18 }, breakLine: i < itens.length - 1,
      paraSpaceAfter: 6, fontSize: tam || 16 }, runs.options || {}) };
  });
}

// Novo slide de conteúdo com título e anotações do apresentador
function slideConteudo(secao, titulo, notas) {
  const s = pres.addSlide({ masterName: "CONTEUDO", sectionTitle: secao });
  s.addText(titulo, { placeholder: "title" });
  if (notas) s.addNotes(notas);
  return s;
}

// Estilo comum dos gráficos: mesmo tamanho e cor de rótulos em todos (fonte do tema)
const EIXOS = {
  catAxisLabelColor: HEX.dk2, valAxisLabelColor: HEX.dk2, catAxisLabelFontSize: 14, valAxisLabelFontSize: 12,
  catAxisLabelFontFace: "+mn-lt", valAxisLabelFontFace: "+mn-lt", dataLabelFontFace: "+mn-lt",
  dataLabelFontSize: 13, dataLabelColor: HEX.dk1, legendFontFace: "+mn-lt", legendFontSize: 14, legendColor: HEX.dk1,
  titleFontFace: "+mn-lt", valGridLine: { color: HEX.accent6, size: 0.5 }, catGridLine: { style: "none" },
};

// ---------------------------------------------------------------------------------------------
// 4. OS SLIDES
// ---------------------------------------------------------------------------------------------

// ===== Seção 1: o problema e o negócio =====
pres.addSection({ title: "Abertura" });

// --- Slide 1: capa ---
{
  const s = pres.addSlide({ masterName: "CAPA", sectionTitle: "Abertura" });
  s.addText("Um número só, que se atualiza sozinho e que a IA consegue usar", { placeholder: "title" });
  s.addText("Case Especialista em Dados (Analytics Engineer) · VCT Brasil · 14/12/2026", { placeholder: "body" });
  s.addNotes("ABERTURA (1 min). Hoje o sell-in vem do SAP em caixas e o sell-out vem do MTrix em garrafas. " +
    "Cada pessoa junta os dois à mão e chega a um número diferente. Vou mostrar como ter um número só, " +
    "que se atualiza sozinho e que um assistente de IA consegue usar sem inventar. " +
    "Roteiro: o negócio, o modelo, a qualidade, os resultados, a automação, a IA e o plano de 90 dias.");
}

// --- Slide 2: o negócio ---
{
  const s = slideConteudo("Abertura", "Sell-in é o que a VCT vende; sell-out é o que o mercado compra",
    "O NEGÓCIO (2 min). A VCT vende para 12 distribuidores (sell-in, nota fiscal do SAP, em caixas). " +
    "O distribuidor guarda em estoque e revende para o mercado (sell-out, reporte mensal do MTrix, em garrafas). " +
    "Analogia: o estoque é uma caixa d'água; o sell-in enche, o sell-out esvazia. " +
    "Para comparar caixas com garrafas, tudo vira Cx9L, a caixa de 9 litros.");
  // três caixas do fluxo: VCT -> distribuidor -> mercado
  const yB = 1.9, hB = 1.5, wB = 3.0;
  const xs = [0.6, 5.17, 9.73];
  const nomes = ["VCT", "Distribuidor", "Mercado"];
  const subs = ["Vinícola", "12 distribuidores · guardam estoque", "Lojas e consumidor"];
  xs.forEach((x, i) => {
    cartao(s, x, yB, wB, hB, "Caixa " + nomes[i], i === 1 ? C.accent3 : C.background2);
    texto(s, nomes[i], { x: x + 0.25, y: yB + 0.25, w: wB - 0.5, h: 0.5, fontSize: 24, bold: true, objectName: "Nome " + nomes[i] });
    texto(s, subs[i], { x: x + 0.25, y: yB + 0.8, w: wB - 0.5, h: 0.55, fontSize: 15, color: C.text2, objectName: "Sub " + nomes[i] });
  });
  // setas e rótulos das setas
  seta(s, 3.7, yB + hB / 2, 1.37, "Seta sell-in");
  seta(s, 8.27, yB + hB / 2, 1.37, "Seta sell-out");
  texto(s, "SELL-IN", { x: 3.6, y: yB + 0.1, w: 1.6, h: 0.4, fontSize: 15, bold: true, color: C.accent1, align: "center", objectName: "Rótulo sell-in" });
  texto(s, "SELL-OUT", { x: 8.17, y: yB + 0.1, w: 1.6, h: 0.4, fontSize: 15, bold: true, color: C.accent1, align: "center", objectName: "Rótulo sell-out" });
  // detalhes de cada fonte, embaixo
  texto(s, lista(["SAP: nota fiscal", "Em caixas", "Diário, até 15/10/2026"], 15), { x: 0.6, y: 3.75, w: 5.2, h: 1.3, objectName: "Detalhe sell-in" });
  texto(s, lista(["MTrix: reporte do distribuidor", "Em garrafas, com o estoque do fim do mês", "Mensal, até set/2026"], 15),
    { x: 7.3, y: 3.75, w: 5.4, h: 1.3, objectName: "Detalhe sell-out" });
  // faixa da Cx9L
  cartao(s, 0.6, 5.35, 12.1, 1.35, "Cartão Cx9L");
  circulo(s, 0.9, 5.75, "9L", "Círculo Cx9L");
  texto(s, [
    { text: "Cx9L, a unidade única: ", options: { bold: true } },
    { text: "a caixa de 9 litros. 12 garrafas de 750 ml = 1 Cx9L; uma garrafa de 750 ml = 0,083 Cx9L. Só assim caixas e garrafas se somam e se comparam." },
  ], { x: 1.7, y: 5.55, w: 10.8, h: 0.95, fontSize: 16, valign: "middle", objectName: "Texto Cx9L" });
}

// --- Slide 3: o que recebi e o que entreguei ---
{
  const s = slideConteudo("Abertura", "Recebi 5 arquivos de 2 sistemas e entreguei uma base única",
    "O QUE RECEBI (1,5 min). Cinco arquivos, de janeiro de 2025 a outubro de 2026. A extração do SAP foi em 15/10/2026. " +
    "Os números de linhas batem entre o Excel e os CSVs. À direita, o que entrego: cada item tem um slide.");
  texto(s, "Recebi", { x: 0.6, y: 1.55, w: 5.6, h: 0.45, fontSize: 20, bold: true, color: C.accent1, objectName: "Título recebi" });
  const fontes = [["Sell-in (SAP)", "8.806 linhas"], ["Sell-out e estoque (MTrix)", "4.314 linhas"],
    ["Cadastro de clientes", "12"], ["Cadastro de produtos", "20"], ["De-para MTrix → SAP", "13"]];
  fontes.forEach(([n, q], i) => {
    const y = 2.1 + i * 0.82;
    cartao(s, 0.6, y, 5.6, 0.68, "Fonte " + n);
    texto(s, n, { x: 0.85, y, w: 3.6, h: 0.68, fontSize: 16, valign: "middle", objectName: "Nome fonte " + i });
    texto(s, q, { x: 4.3, y, w: 1.7, h: 0.68, fontSize: 16, bold: true, align: "right", valign: "middle", objectName: "Linhas fonte " + i });
  });
  texto(s, "Jan/2025 a out/2026 · dados fictícios", { x: 0.6, y: 6.25, w: 5.6, h: 0.4, fontSize: 13, color: C.text2, objectName: "Período" });
  // o que entreguei
  texto(s, "Entreguei", { x: 6.9, y: 1.55, w: 5.8, h: 0.45, fontSize: 20, bold: true, color: C.accent1, objectName: "Título entreguei" });
  const ent = ["Modelo em camadas no BigQuery, construído pelo Dataform", "10 problemas de qualidade medidos e tratados",
    "As 3 consultas do case, com leitura de negócio", "O desenho da atualização automática",
    "A base para um assistente de IA responder certo", "Um plano de 90 dias"];
  ent.forEach((t, i) => {
    const y = 2.1 + i * 0.72;
    circulo(s, 6.9, y + 0.05, i + 1, "Entrega " + (i + 1), 0.5);
    texto(s, t, { x: 7.6, y, w: 5.1, h: 0.6, fontSize: 16, valign: "middle", objectName: "Texto entrega " + (i + 1) });
  });
}

// ===== Seção 2: modelo =====
pres.addSection({ title: "Modelo" });

// --- Slide 4: camadas ---
{
  const s = slideConteudo("Modelo", "Quatro camadas: o arquivo original nunca é alterado",
    "CAMADAS (2 min). Analogia: despensa (raw, o que chegou), bancada (trusted, limpo e cortado), prato (analytics, pronto para servir). " +
    "Raw é cópia fiel: tudo entrou como texto, de propósito. Toda correção acontece depois, registrada. " +
    "O Dataform define a ordem: sabe qual tabela depende de qual, cria na ordem certa e roda os testes. " +
    "Isto foi EXECUTADO no BigQuery (projeto pessoal, com os dados do case).");
  const cam = [
    ["vct_raw", "Bruto", "Cópia fiel dos 5 arquivos, tudo como texto"],
    ["vct_trusted", "Tratado", "Tipos certos, duplicatas fora, nomes padronizados"],
    ["vct_analytics", "Pronto", "Fatos, dimensões, mart mensal e as 3 consultas"],
  ];
  cam.forEach(([ds, papel, desc], i) => {
    const x = 0.6 + i * 4.2;
    cartao(s, x, 1.75, 3.7, 2.9, "Camada " + ds, i === 2 ? C.accent3 : C.background2);
    circulo(s, x + 0.3, 2.05, i + 1, "Número camada " + (i + 1));
    texto(s, papel, { x: x + 1.0, y: 2.05, w: 2.5, h: 0.55, fontSize: 22, bold: true, valign: "middle", objectName: "Papel " + ds });
    texto(s, ds, { x: x + 0.3, y: 2.85, w: 3.1, h: 0.45, fontSize: 16, bold: true, color: C.accent5, fontFace: "Courier New", objectName: "Dataset " + ds });
    texto(s, desc, { x: x + 0.3, y: 3.35, w: 3.1, h: 1.1, fontSize: 16, color: C.text2, objectName: "Descrição " + ds });
    if (i < 2) seta(s, x + 3.75, 3.2, 0.4, "Seta camada " + i);
  });
  // camada de testes, embaixo
  cartao(s, 0.6, 4.95, 12.1, 0.85, "Camada vct_ops");
  texto(s, [{ text: "vct_ops  ", options: { bold: true, fontFace: "Courier New", color: C.accent5 } },
    { text: "guarda o resultado dos testes automáticos de qualidade." }],
    { x: 0.9, y: 4.95, w: 11.5, h: 0.85, fontSize: 16, valign: "middle", objectName: "Texto vct_ops" });
  texto(s, [{ text: "Dataform: ", options: { bold: true } },
    { text: "define a ordem dos passos, cria cada tabela e roda os testes. Fluxo completo executado no BigQuery." }],
    { x: 0.6, y: 6.05, w: 12.1, h: 0.6, fontSize: 16, objectName: "Texto Dataform" });
}

// --- Slide 5: fatos, dimensões e grão ---
{
  const s = slideConteudo("Modelo", "Duas fatos, três dimensões e um mart mensal que junta tudo",
    "ESTRELA E GRÃO (3 min). Fato = o acontecimento, com número que soma. Dimensão = o cadastro que descreve. " +
    "Grão = o que uma linha representa. Sell-in: um item de nota fiscal. Sell-out e estoque: mês x distribuidor x produto. " +
    "Como os grãos são diferentes, o mart resume o sell-in por mês ANTES de juntar com o sell-out. " +
    "Estoque é semi-aditivo: soma entre distribuidores, nunca entre meses. " +
    "Riscos que evitei: duplicar linhas no JOIN (o distribuidor é único na dimensão e há teste) e perder linhas (LEFT JOIN, chave 0 = NÃO MAPEADO).");
  // coluna das dimensões
  texto(s, "Dimensões (cadastros)", { x: 0.6, y: 1.5, w: 3.4, h: 0.4, fontSize: 16, bold: true, color: C.text2, objectName: "Rótulo dimensões" });
  ["Distribuidor", "Produto", "Calendário"].forEach((d, i) => {
    cartao(s, 0.6, 2.0 + i * 1.15, 3.4, 0.9, "Dimensão " + d);
    texto(s, d, { x: 0.85, y: 2.0 + i * 1.15, w: 3.0, h: 0.9, fontSize: 18, bold: true, valign: "middle", objectName: "Nome dimensão " + d });
  });
  // coluna das fatos
  texto(s, "Fatos (acontecimentos)", { x: 4.65, y: 1.5, w: 3.9, h: 0.4, fontSize: 16, bold: true, color: C.text2, objectName: "Rótulo fatos" });
  const fatos = [["Sell-in", "1 linha = 1 item de nota fiscal"], ["Sell-out e estoque", "1 linha = mês × distribuidor × produto"]];
  fatos.forEach(([n, g], i) => {
    const y = 2.0 + i * 1.75;
    cartao(s, 4.65, y, 3.9, 1.45, "Fato " + n);
    texto(s, n, { x: 4.9, y: y + 0.15, w: 3.5, h: 0.5, fontSize: 18, bold: true, objectName: "Nome fato " + n });
    texto(s, g, { x: 4.9, y: y + 0.7, w: 3.5, h: 0.6, fontSize: 15, color: C.text2, objectName: "Grão fato " + n });
  });
  seta(s, 4.05, 3.35, 0.55, "Seta dimensões para fatos");
  // o mart
  seta(s, 8.6, 3.35, 0.55, "Seta fatos para mart");
  cartao(s, 9.2, 2.0, 3.5, 3.2, "Mart mensal", C.accent3);
  texto(s, "Mart mensal", { x: 9.45, y: 2.15, w: 3.0, h: 0.5, fontSize: 20, bold: true, objectName: "Nome mart" });
  texto(s, "1 linha = mês × distribuidor × produto, com sell-in, sell-out e estoque lado a lado, em Cx9L. As 3 consultas leem daqui.",
    { x: 9.45, y: 2.75, w: 3.0, h: 2.3, fontSize: 15, color: C.text2, objectName: "Descrição mart" });
  // regras de leitura embaixo
  cartao(s, 0.6, 5.65, 12.1, 1.1, "Regras do modelo");
  texto(s, [{ text: "Estoque é foto: ", options: { bold: true } }, { text: "soma entre distribuidores, nunca entre meses.   " },
    { text: "Vazio não é zero: ", options: { bold: true } }, { text: "mês sem reporte fica vazio, não vira venda zero." }],
    { x: 0.9, y: 5.65, w: 11.5, h: 1.1, fontSize: 16, valign: "middle", objectName: "Texto regras" });
}

// ===== Seção 3: qualidade =====
pres.addSection({ title: "Qualidade" });

// --- Slide 6: os 10 problemas ---
{
  const s = slideConteudo("Qualidade", "Encontrei 10 problemas nos dados e medi o tamanho de cada um",
    "PROBLEMAS (3 min). Falar de dinheiro e volume, não de técnica. Destaques: R$ 129 mil de venda para um cliente que não existe no cadastro; " +
    "18 notas repetidas que dobrariam a venda; um produto sem cadastro que não dá para converter em Cx9L; " +
    "um distribuidor que não reportou agosto. Cada um vira uma pergunta para a VCT ou uma suposição escrita.");
  const cab = ["Problema", "Tamanho", "Tratamento"].map((t) => ({ text: t, options: { bold: true, color: C.background1, fill: { color: C.accent1 } } }));
  const linhas = [
    ["Notas fiscais repetidas", "18 linhas", "Mantém uma; guarda as 18 à parte"],
    ["Devoluções", "12 linhas; −R$ 113.372", "Ficam negativas, marcadas"],
    ["Cliente sem cadastro (100999)", "9 notas; R$ 129.047", "Fica como \"NÃO MAPEADO\""],
    ["Produto sem cadastro no sell-out", "7 linhas; 3.912 garrafas", "Quarentena, fora do Cx9L"],
    ["Distribuidor sem de-para (MTX-599)", "30 linhas; 10.734 garrafas", "Fica como \"NÃO MAPEADO\""],
    ["De-para ambíguo (MTX-512)", "2 clientes", "Fica o 100128 (suposição)"],
    ["Produto sem garrafas por caixa", "428 linhas", "Lê \"CX12\" da descrição"],
    ["Marca com grafias diferentes", "1 produto", "Padroniza a grafia"],
    ["Mês faltante (MTX-521)", "Agosto/2026", "Não inventa; usa só o reportado"],
    ["Períodos diferentes", "SAP 15/10 · MTrix set", "Compara só jan a set"],
  ];
  const rows = [cab].concat(linhas.map((l, i) => l.map((t, j) => ({ text: t,
    options: { fill: { color: i % 2 ? C.background1 : C.background2 }, bold: j === 0 } }))));
  s.addTable(rows, { x: 0.6, y: 1.5, w: 12.1, colW: [4.4, 3.4, 4.3], fontSize: 14, color: C.text1,
    rowH: 0.45, valign: "middle", border: { type: "none" }, margin: [0, 0.12, 0, 0.12], objectName: "Tabela de problemas" });
}

// --- Slide 7: tratamento ---
{
  const s = slideConteudo("Qualidade", "Nenhuma linha some em silêncio: cada correção deixa rastro",
    "TRATAMENTO (2 min). Três princípios. Separar, não apagar: as 18 duplicatas e as 7 linhas sem produto ficam em tabelas próprias. " +
    "Marcar, não esconder: o cliente 100999 e o MTX-599 continuam nos totais, como NÃO MAPEADO. " +
    "Testar sempre: o Dataform roda testes a cada execução (unicidade, sinal da devolução, campos obrigatórios). " +
    "A prova: 4.314 linhas de sell-out entraram; 4.307 estão na fato e 7 na quarentena.");
  const cards = [
    ["Separar, não apagar", "As 18 notas repetidas e as 7 linhas de produto sem cadastro ficam em tabelas próprias, contadas."],
    ["Marcar, não esconder", "O cliente 100999 e o MTX-599 continuam nos totais, como \"NÃO MAPEADO\"."],
    ["Testar sempre", "A cada execução: nota não repete, devolução é negativa, campos obrigatórios preenchidos. Falhou, a execução fica marcada como falha."],
  ];
  cards.forEach(([t, d], i) => {
    const x = 0.6 + i * 4.1;
    cartao(s, x, 1.6, 3.8, 3.0, "Princípio " + (i + 1));
    circulo(s, x + 0.3, 1.9, i + 1, "Número princípio " + (i + 1));
    texto(s, t, { x: x + 0.3, y: 2.6, w: 3.2, h: 0.5, fontSize: 19, bold: true, objectName: "Título princípio " + (i + 1) });
    texto(s, d, { x: x + 0.3, y: 3.15, w: 3.2, h: 1.35, fontSize: 15, color: C.text2, objectName: "Texto princípio " + (i + 1) });
  });
  // a prova em números
  cartao(s, 0.6, 4.95, 12.1, 1.75, "Prova de contagem", C.accent3);
  texto(s, "4.314 = 4.307 + 7", { x: 0.9, y: 5.05, w: 6.0, h: 1.0, fontSize: 44, bold: true, color: C.accent5, valign: "middle", objectName: "Equação de contagem" });
  texto(s, "Linhas de sell-out recebidas = linhas na tabela final + linhas na quarentena. Toda linha tem endereço.",
    { x: 7.0, y: 5.05, w: 5.4, h: 1.5, fontSize: 16, valign: "middle", objectName: "Explicação contagem" });
}

// --- Slide 8: regras Cx9L e DOH ---
{
  const s = slideConteudo("Qualidade", "Duas regras que todo número usa: Cx9L e DOH",
    "REGRAS (2 min). Cx9L converte tudo para a mesma unidade. DOH (Days On Hand, dias de cobertura) responde: " +
    "se continuar vendendo nesse ritmo, em quantos dias o estoque acaba? Usa o estoque de setembro e o ritmo de julho a setembro. " +
    "Cuidado: a Teta (MTX-521) não reportou agosto. Se agosto valesse zero, o ritmo cairia e o DOH ficaria falsamente alto; " +
    "por isso o divisor conta só os dias dos meses reportados (61 em vez de 92). " +
    "A CONFIRMAR com a VCT: período comparável jan a set e janela de 3 meses do DOH.");
  const regras = [
    ["Cx9L", "garrafas × ml ÷ 9.000", "1.728 garrafas de 750 ml = 144 Cx9L",
      "Caixas viram garrafas antes (caixas × garrafas por caixa). Mesma conta para sell-in, sell-out e estoque."],
    ["DOH", "estoque de set ÷ (venda de jul a set ÷ dias reportados)", "Zeta, Trivento Reserve: 22,58 ÷ 1,505 por dia = 15 dias",
      "Mês não reportado não entra no divisor: a Teta usa 61 dias, não 92."],
  ];
  regras.forEach(([n, f, ex, obs], i) => {
    const x = 0.6 + i * 6.15;
    cartao(s, x, 1.6, 5.95, 5.05, "Regra " + n);
    texto(s, n, { x: x + 0.35, y: 1.85, w: 5.3, h: 0.8, fontSize: 40, bold: true, color: C.accent1, objectName: "Nome regra " + n });
    texto(s, "Conta", { x: x + 0.35, y: 2.8, w: 5.3, h: 0.35, fontSize: 13, bold: true, color: C.text2, objectName: "Rótulo conta " + n });
    texto(s, f, { x: x + 0.35, y: 3.15, w: 5.3, h: 0.9, fontSize: 18, bold: true, objectName: "Fórmula " + n });
    texto(s, "Exemplo real", { x: x + 0.35, y: 4.2, w: 5.3, h: 0.35, fontSize: 13, bold: true, color: C.text2, objectName: "Rótulo exemplo " + n });
    texto(s, ex, { x: x + 0.35, y: 4.55, w: 5.3, h: 0.8, fontSize: 17, objectName: "Exemplo " + n });
    texto(s, obs, { x: x + 0.35, y: 5.5, w: 5.3, h: 0.9, fontSize: 15, color: C.text2, objectName: "Observação " + n });
  });
}

// ===== Seção 4: resultados =====
pres.addSection({ title: "Resultados" });

// --- Slide 9: consulta (a) ---
{
  const s = slideConteudo("Resultados", "O mercado cresceu 11,2%; as compras dos distribuidores, só 3,7%",
    "CONSULTA (a), 2 min. Jan a set de 2026 contra jan a set de 2025, em Cx9L. Só jan a set porque o SAP vai até 15/10 e o MTrix até setembro. " +
    "Sell-in é líquido de devoluções. Leitura: o consumo cresce mais rápido que as compras, então os distribuidores estão vendendo do próprio estoque. " +
    "RJ/ES e Centro-Oeste crescem forte nos dois lados. Em SP o sell-out sobe 12,9% e o sell-in só 1,5%. " +
    "Sul é a única regional com sell-in em queda (-2,0%) enquanto o sell-out sobe 5,7%. Nordeste está parado. " +
    "Números conferidos no BigQuery e numa réplica em Python nos arquivos originais.");
  destaque(s, 0.6, 1.6, 4.0, "+11,2%", "Sell-out: o mercado comprou 215.014 → 238.988 Cx9L", "Destaque sell-out");
  destaque(s, 0.6, 3.75, 4.0, "+3,7%", "Sell-in: os distribuidores compraram 222.130 → 230.447 Cx9L", "Destaque sell-in", C.text2);
  // gráfico: variação por regional, sell-in x sell-out
  const regs = ["RJ/ES", "Centro-Oeste", "SP", "MG", "Sul", "Nordeste"];
  s.addChart(pres.charts.BAR, [
    { name: "Sell-in", labels: regs, values: [12.8, 13.1, 1.5, 0.6, -2.0, 0.1] },
    { name: "Sell-out", labels: regs, values: [21.6, 19.7, 12.9, 6.2, 5.7, 0.6] },
  ], Object.assign({
    x: 5.0, y: 1.5, w: 7.7, h: 5.0, barDir: "col", barGapWidthPct: 60,
    chartColors: [HEX.accent2, HEX.accent1], showLegend: true, legendPos: "t",
    showValue: true, dataLabelPosition: "outEnd", dataLabelFormatCode: "0.0", valAxisLabelFormatCode: "0",
    showTitle: true, title: "Variação 2026 × 2025 por regional (%)", titleFontSize: 15, titleColor: HEX.dk1,
    objectName: "Gráfico variação por regional",
  }, EIXOS));
  texto(s, "Jan a set, em Cx9L. Outubro fica fora: SAP só até 15/10 e MTrix até setembro.",
    { x: 0.6, y: 6.25, w: 4.2, h: 0.6, fontSize: 12, color: C.text2, objectName: "Nota período" });
}

// --- Slide 10: consulta (b) ---
{
  const s = slideConteudo("Resultados", "O estoque cobre 45 dias; no ritmo do fim do ano, cerca de 39",
    "CONSULTA (b), 2,5 min. DOH em setembro/2026, por distribuidor e marca: 96 combinações. O Brasil todo tem 45 dias de cobertura. " +
    "8 combinações estão abaixo de 30 dias: risco de faltar produto, oportunidade de venda para o comercial. " +
    "13 estão acima de 60 dias: estoque parado. As faixas de 30 e 60 dias são um exemplo meu; o alvo real é definido pelo comercial. " +
    "Ressalva: o produto em quarentena (MTX-500) não entra, então o MTX-500 fica um pouco subestimado. " +
    "O 'NÃO MAPEADO' também aparece na consulta, mas fica fora destes destaques. " +
    "FIM DO ANO, consulta (b2): o estoque de setembro vai atender out a dez, que vende mais. Mesmo estoque, dividido pelo ritmo de out a dez/2025 " +
    "corrigido pelo crescimento da regional em 2026. Nas 91 combinações com histórico: 44,9 viram 38,8 dias; abaixo de 30 dias, 8 viram 13. " +
    "Zeta/Trivento cai de 15,0 para 7,3 dias. O distribuidor sem de-para fica sem projeção: só reporta desde maio/2026. " +
    "É projeção simples, não previsão; supõe que o fim de 2026 repete o formato de 2025. Frase: a (b) diz quanto dura se nada mudar; a (b2), quanto dura no fim do ano.");
  const regs = ["MG", "RJ/ES", "Nordeste", "SP", "Centro-Oeste", "Sul"];  // de baixo para cima: o maior fica no topo
  s.addChart(pres.charts.BAR, [{ name: "DOH (dias)", labels: regs, values: [39.7, 44.4, 44.7, 45.9, 47.0, 48.3] }], Object.assign({
    x: 0.6, y: 1.5, w: 6.4, h: 5.1, barDir: "bar", barGapWidthPct: 50, chartColors: [HEX.accent1],
    showLegend: false, showValue: true, dataLabelPosition: "outEnd", dataLabelFormatCode: "0.0", valAxisMinVal: 0, valAxisLabelFormatCode: "0",
    showTitle: true, title: "Dias de cobertura por regional, set/2026", titleFontSize: 15, titleColor: HEX.dk1,
    objectName: "Gráfico DOH por regional",
  }, EIXOS));
  // três números grandes: faixas
  const faixas = [["8", "abaixo de 30 dias: risco de faltar", C.accent1], ["75", "entre 30 e 60 dias", C.text2], ["13", "acima de 60 dias: estoque parado", C.text1]];
  faixas.forEach(([n, l, cor], i) => {
    const x = 7.4 + i * 1.8;
    texto(s, n, { x, y: 1.55, w: 1.7, h: 0.9, fontSize: 48, bold: true, color: cor, valign: "bottom", objectName: "Faixa " + n });
    texto(s, l, { x, y: 2.5, w: 1.65, h: 0.9, fontSize: 13, color: C.text2, objectName: "Legenda faixa " + n });
  });
  // quem está mais apertado
  cartao(s, 7.4, 3.6, 5.3, 2.4, "Cartão mais apertados", C.accent3);
  texto(s, "Menor cobertura: hoje → fim do ano", { x: 7.65, y: 3.75, w: 4.8, h: 0.4, fontSize: 16, bold: true, color: C.accent5, objectName: "Título apertados" });
  texto(s, lista(["Zeta · Trivento Reserve: 15,0 → 7,3 dias", "Eta · Trivento Reserve: 16,9 → 9,7",
    "Mi Mineira · Casillero: 16,4 → 10,9", "Abaixo de 30 dias: 8 → 13 combinações"], 15), { x: 7.65, y: 4.2, w: 4.9, h: 1.7, objectName: "Lista apertados" });
  texto(s, "Fim do ano (consulta b2): venda de out a dez/25 × crescimento da regional em 2026. Faixas de 30 e 60 dias são exemplo.",
    { x: 7.4, y: 6.15, w: 5.3, h: 0.6, fontSize: 12, color: C.text2, objectName: "Nota faixas" });
}

// --- Slide 11: consulta (c) ---
{
  const s = slideConteudo("Resultados", "Onde o estoque mais cresceu, as compras não explicam o aumento",
    "CONSULTA (c), 2,5 min. Meço o crescimento de duas formas: a variação do estoque informado (set/26 menos dez/25) " +
    "e o fluxo (compras menos vendas de jan a set). Em teoria são iguais; a diferença é o resíduo. " +
    "Nos 3 primeiros, o distribuidor comprou MENOS do que vendeu, mas o estoque informado subiu. " +
    "Isso não é um problema de compra a mais: é um ponto para investigar (reporte do MTrix, devolução, transferência, produto sem cadastro). " +
    "No total, os distribuidores venderam 8.541 Cx9L a mais do que compraram: o estoque do canal está caindo, coerente com o slide 9. " +
    "Só 24 das 89 combinações cresceram. 19 têm diferença acima de 100 Cx9L.");
  const cab = ["Distribuidor · marca", "Estoque informado", "Compras − vendas", "Diferença"].map((t) =>
    ({ text: t, options: { bold: true, color: C.background1, fill: { color: C.accent1 }, align: "center" } }));
  cab[0].options.align = "left";
  const top = [
    ["Gama · Reservado", "+978", "−262", "+1.240"],
    ["Kapa · Reservado", "+531", "−255", "+785"],
    ["Épsilon · Casillero", "+501", "−606", "+1.107"],
    ["Teta · Casillero", "+219", "+424", "−205"],
    ["Lambda · Casillero", "+210", "+47", "+163"],
  ];
  const rows = [cab].concat(top.map((l, i) => l.map((t, j) => ({ text: t, options: {
    fill: { color: i % 2 ? C.background1 : C.background2 }, align: j === 0 ? "left" : "center", bold: j === 0 || j === 3,
    color: j === 3 ? C.accent5 : C.text1 } }))));
  texto(s, "Top 5 em crescimento de estoque, dez/25 → set/26 (Cx9L)", { x: 0.6, y: 1.5, w: 7.6, h: 0.4, fontSize: 15, bold: true, color: C.text2, objectName: "Título tabela top 5" });
  s.addTable(rows, { x: 0.6, y: 1.95, w: 7.6, colW: [2.7, 1.7, 1.7, 1.5], fontSize: 15, color: C.text1, rowH: 0.55,
    valign: "middle", border: { type: "none" }, margin: [0, 0.12, 0, 0.12], objectName: "Tabela top 5" });
  texto(s, "Diferença = estoque informado − (compras − vendas). Em teoria seria zero.",
    { x: 0.6, y: 5.4, w: 7.6, h: 0.5, fontSize: 13, color: C.text2, objectName: "Nota diferença" });
  // leitura à direita
  destaque(s, 8.7, 1.55, 4.0, "−8.541", "Cx9L: em 2026 os distribuidores venderam mais do que compraram", "Destaque fluxo total");
  cartao(s, 8.7, 3.65, 4.0, 2.65, "Cartão leitura c", C.accent3);
  texto(s, lista(["Só 24 de 89 combinações cresceram", "Nos 3 primeiros, a compra foi menor que a venda",
    "19 combinações têm diferença acima de 100 Cx9L: lista para investigar com o comercial"], 15),
    { x: 8.95, y: 3.85, w: 3.55, h: 2.35, objectName: "Lista leitura c" });
}

// ===== Seção 5: automação, IA e plano =====
pres.addSection({ title: "Próximos passos" });

// --- Slide 12: automação ---
{
  const s = slideConteudo("Próximos passos", "Arquivo chegou, tudo se atualiza; algo falhou, alguém é avisado",
    "AUTOMAÇÃO (2 min). Receber: o arquivo cai numa pasta na nuvem com nome padronizado; um robô confere e copia para o raw sem alterar. " +
    "Se vier quebrado, a carga falha inteira e o dado anterior fica intacto. Processar: o Dataform reconstrói as camadas e roda os testes. " +
    "Avisar: falha vira alerta por e-mail ou Chat. Conferir: o espelho compara o código com o que existe no BigQuery. " +
    "HONESTIDADE: isto está desenhado e o código da carga está escrito, mas NÃO foi implantado nem testado no Google Cloud. " +
    "Quem implanta é o time de dados Global; o time de BI no Brasil cuida das regras, testes e Power BI. " +
    "Pergunta para a VCT: o arquivo diário traz o histórico completo ou só o movimento do dia?");
  const passos = [
    ["Receber", "O arquivo chega na nuvem. Um robô confere o nome e copia para a camada bruta, sem alterar. Arquivo quebrado não estraga o dado anterior."],
    ["Processar", "O Dataform reconstrói as camadas na ordem certa e roda os testes de qualidade."],
    ["Avisar", "Falhou a carga ou um teste: vira alerta para o time. Ninguém descobre pelo relatório errado."],
    ["Conferir", "O espelho compara o que o código manda com o que existe no BigQuery."],
  ];
  passos.forEach(([t, d], i) => {
    const x = 0.6 + i * 3.1;
    cartao(s, x, 1.6, 2.85, 3.3, "Passo " + t, i === 3 ? C.background2 : C.background2);
    circulo(s, x + 0.25, 1.85, i + 1, "Número passo " + (i + 1));
    texto(s, t, { x: x + 0.25, y: 2.55, w: 2.4, h: 0.5, fontSize: 20, bold: true, objectName: "Título passo " + t });
    texto(s, d, { x: x + 0.25, y: 3.1, w: 2.4, h: 1.7, fontSize: 14, color: C.text2, objectName: "Texto passo " + t });
    if (i < 3) seta(s, x + 2.88, 3.25, 0.2, "Seta passo " + i);
  });
  // status: o que existe e o que não existe
  cartao(s, 0.6, 5.2, 12.1, 1.5, "Status automação", C.accent3);
  texto(s, [{ text: "Executado: ", options: { bold: true } }, { text: "fluxo completo no BigQuery, disparado à mão.", options: { breakLine: true } },
    { text: "Escrito, não implantado: ", options: { bold: true } }, { text: "a carga automática e o espelho.", options: { breakLine: true } },
    { text: "Quem implanta: ", options: { bold: true } }, { text: "o time de dados Global. O time de BI no Brasil cuida das regras, dos testes e do Power BI." }],
    { x: 0.9, y: 5.3, w: 11.5, h: 1.3, fontSize: 15, valign: "middle", objectName: "Texto status automação" });
}

// --- Slide 13: base para IA ---
{
  const s = slideConteudo("Próximos passos", "O assistente não faz a conta: usa regras e consultas já validadas",
    "BASE PARA IA (2 min). Um assistente que lê tabela e escreve SQL sozinho erra em silêncio: soma estoque entre meses, mistura caixa com garrafa, " +
    "joga o cliente sem cadastro numa regional. Pedir 'tenha cuidado' não resolve; a solução é tirar a decisão das mãos do modelo. " +
    "Quatro peças: notas curtas, contratos de métrica, consultas certificadas e acesso só de leitura às tabelas finais. " +
    "Exemplo: estoque do Épsilon de Reservado Malbec = 7.862 garrafas (655,17 Cx9L) em setembro, não a soma dos meses (21.702). " +
    "Status: a base foi escrita para o case (34 notas, 5 contratos, 2 consultas certificadas); as consultas certificadas não foram executadas; o assistente é proposta.");
  const pecas = [
    ["Notas curtas", "Cada conceito e regra, com exemplo real"],
    ["Contratos de métrica", "Como cada número pode ser somado"],
    ["Consultas certificadas", "A conta já escrita; o assistente só escolhe os filtros"],
    ["Só leitura", "Só as tabelas finais, com limite de custo"],
  ];
  pecas.forEach(([t, d], i) => {
    const x = 0.6 + (i % 2) * 3.55, y = 1.6 + Math.floor(i / 2) * 2.2;
    cartao(s, x, y, 3.35, 1.95, "Peça " + t);
    circulo(s, x + 0.25, y + 0.25, i + 1, "Número peça " + (i + 1), 0.5);
    texto(s, t, { x: x + 0.25, y: y + 0.85, w: 2.9, h: 0.45, fontSize: 17, bold: true, objectName: "Título peça " + (i + 1) });
    texto(s, d, { x: x + 0.25, y: y + 1.3, w: 2.9, h: 0.6, fontSize: 14, color: C.text2, objectName: "Texto peça " + (i + 1) });
  });
  // exemplo de pergunta e resposta
  cartao(s, 7.9, 1.6, 4.8, 4.15, "Cartão exemplo IA", C.accent3);
  texto(s, "Pergunta", { x: 8.15, y: 1.8, w: 4.3, h: 0.35, fontSize: 13, bold: true, color: C.accent5, objectName: "Rótulo pergunta" });
  texto(s, "\"Quanto estoque o Épsilon tem do Reservado Malbec?\"", { x: 8.15, y: 2.15, w: 4.3, h: 0.9, fontSize: 17, italic: true, objectName: "Pergunta exemplo" });
  texto(s, "Resposta", { x: 8.15, y: 3.15, w: 4.3, h: 0.35, fontSize: 13, bold: true, color: C.accent5, objectName: "Rótulo resposta" });
  texto(s, "7.862 garrafas (655 Cx9L) em set/2026, o último mês reportado. Não há estoque de outubro.",
    { x: 8.15, y: 3.5, w: 4.3, h: 1.0, fontSize: 16, objectName: "Resposta exemplo" });
  texto(s, "Errado seria somar jul + ago + set = 21.702.", { x: 8.15, y: 4.6, w: 4.3, h: 0.9, fontSize: 14, color: C.text2, objectName: "Erro evitado" });
  texto(s, "Status: base escrita para o case (34 notas, 5 contratos, 2 consultas certificadas). O assistente é proposta.",
    { x: 0.6, y: 6.15, w: 12.1, h: 0.55, fontSize: 14, color: C.text2, objectName: "Status IA" });
}

// --- Slide 14: plano de 90 dias ---
{
  const s = slideConteudo("Próximos passos", "90 dias: entender, automatizar e colocar em uso",
    "PLANO DE 90 DIAS (2 min). A ordem importa: automatizar uma fonte que não foi entendida só faz o erro chegar mais rápido. " +
    "Mês 1: diagnóstico das fontes reais, acesso ao GCP e definições com o comercial. " +
    "Mês 2: sell-in e sell-out atualizados sozinhos, com testes e aviso, conferidos com os números do BI. " +
    "Mês 3: Power BI na base nova, aposentar uma planilha manual, base do assistente e um teste com poucos usuários. " +
    "Risco principal: acesso ao GCP demorar; enquanto isso, sigo no meu projeto de teste.");
  const meses = [
    ["Mês 1", "Diagnóstico e acesso", ["Fontes reais listadas, com dono", "As conferências do case rodadas nos dados reais", "Cx9L, estoque e DOH definidos com o comercial", "Acesso ao GCP"]],
    ["Mês 2", "Sell-in e sell-out automáticos", ["Carga automática dos arquivos", "Camadas e testes com aviso de falha", "Atualização diária", "Totais conferidos com o BI"]],
    ["Mês 3", "Uso e assistente", ["Power BI na base nova", "Uma planilha manual aposentada", "Base do assistente com o que foi decidido", "Teste com poucos usuários"]],
  ];
  meses.forEach(([m, t, itens], i) => {
    const x = 0.6 + i * 4.1;
    cartao(s, x, 1.6, 3.8, 3.95, "Cartão " + m, i === 1 ? C.accent3 : C.background2);
    texto(s, m, { x: x + 0.3, y: 1.8, w: 3.2, h: 0.5, fontSize: 16, bold: true, color: C.accent5, objectName: "Rótulo " + m });
    texto(s, t, { x: x + 0.3, y: 2.3, w: 3.2, h: 0.95, fontSize: 21, bold: true, objectName: "Título " + m });
    texto(s, lista(itens, 15), { x: x + 0.3, y: 3.35, w: 3.25, h: 2.1, objectName: "Itens " + m });
  });
  cartao(s, 0.6, 5.8, 12.1, 0.9, "Cartão risco 90 dias", C.accent3);
  texto(s, [{ text: "Risco principal: ", options: { bold: true } }, { text: "o acesso ao GCP demorar. Peço na semana 1 e, enquanto isso, sigo no meu projeto de teste." }],
    { x: 0.9, y: 5.8, w: 11.5, h: 0.9, fontSize: 16, valign: "middle", objectName: "Texto risco 90 dias" });
}

// --- Slide 15: como usei IA (foco no PROCESSO; resultados resumidos na faixa de baixo) ---
{
  const s = slideConteudo("Próximos passos", "Como usei IA: um processo em que nada entra sem eu conferir",
    "USO DE IA (2 min). Ferramenta: um assistente de IA no terminal (Claude Code), com acesso aos arquivos do projeto e SEM acesso ao BigQuery. " +
    "1) Planejar e dar regras: no começo, quebrei o case em 21 tarefas no meu app de tarefas pessoal, com prazo, alternando construir e estudar (negócio, modelo, consultas, ajuste ao vivo, slides, uso de IA, ensaio). " +
    "E escrevi um arquivo de instruções que a IA lê em toda conversa: nunca inventar número, marcar o que é suposição como 'a confirmar', " +
    "comentar o código em português, não expor dado sensível. " +
    "2) Medir antes de decidir: a IA leu o case e mediu os 5 arquivos; os 10 problemas saíram com tamanho medido. " +
    "3) A IA propõe, eu decido: ferramenta (BigQuery com Dataform), pastas, prefixos, partição, data de ingestão e não implantar a automação foram decisões minhas; " +
    "as regras de negócio ficaram escritas como confirmadas ou a confirmar. " +
    "4) Código com rastro: todo arquivo do Dataform tem o que faz, por que e um exemplo real. " +
    "5) Eu executo, a réplica confere: eu rodei tudo no BigQuery; uma réplica em Python calculou nos CSVs o número esperado e o script de conferência marca ok ou falha. " +
    "6) Estudar para defender: a IA me explicou cada consulta; o documento do cliente só entra no Git depois que eu aprovo. " +
    "Erros que o processo pegou: a partição que o BigQuery recusou; a regra de teste documentada errada; um exemplo falso de nota duplicada; " +
    "YAML inválido na automação; um ajuste incompleto no comentário da consulta (c), que achei ao estudar. " +
    "O texto sobre o uso de IA e o histórico das conversas seguem com a entrega.");
  const passos = [
    ["Planejar e dar regras", "Quebrei o case em 21 tarefas com prazo no meu app de tarefas. A IA segue um arquivo de regras: nunca inventar número."],
    ["Medir antes de decidir", "A IA leu o case e mediu os 5 arquivos. Os 10 problemas saíram com tamanho, não com palpite."],
    ["A IA propõe, eu decido", "Cada escolha virou decisão escrita: confirmada por mim ou \"a confirmar\" com a VCT."],
    ["Código com rastro", "Cada arquivo diz o que faz, por que e um exemplo real dos dados. Comentário linha a linha."],
    ["Eu executo, a réplica confere", "A IA não acessa o BigQuery: eu rodei. Uma réplica em Python deu o número esperado; a conferência marca ok."],
    ["Estudar para defender", "A IA me explicou cada consulta. O que vai para o cliente só entra no Git depois que eu aprovo."],
  ];
  passos.forEach(([t, d], i) => {
    const col = i % 3, lin = Math.floor(i / 3);
    const x = 0.6 + col * 4.15, y = 1.5 + lin * 2.15;
    cartao(s, x, y, 3.8, 1.95, "Passo IA " + (i + 1));
    circulo(s, x + 0.2, y + 0.2, i + 1, "Número passo IA " + (i + 1), 0.5);
    texto(s, t, { x: x + 0.85, y: y + 0.2, w: 2.8, h: 0.5, fontSize: 17, bold: true, valign: "middle", objectName: "Título passo IA " + (i + 1) });
    texto(s, d, { x: x + 0.2, y: y + 0.85, w: 3.4, h: 1.05, fontSize: 14, color: C.text2, objectName: "Texto passo IA " + (i + 1) });
    if (col < 2) seta(s, x + 3.83, y + 0.97, 0.29, "Seta passo IA " + (i + 1));
  });
  // faixa de baixo: resultado do processo, resumido
  cartao(s, 0.6, 5.85, 12.1, 0.9, "Cartão erros pegos", C.accent3);
  texto(s, [{ text: "Erros que o processo pegou: ", options: { bold: true, color: C.accent5 } },
    { text: "partição recusada pelo BigQuery, regra de teste documentada errada, exemplo falso de duplicata, ajuste incompleto da consulta (c)." }],
    { x: 0.9, y: 5.85, w: 11.5, h: 0.9, fontSize: 15, valign: "middle", objectName: "Texto erros pegos" });
}

// ---------------------------------------------------------------------------------------------
// 5. GRAVAR O ARQUIVO E APLICAR AS CORES DO TEMA
// ---------------------------------------------------------------------------------------------
(async () => {
  await pres.writeFile({ fileName: SAIDA });   // grava o .pptx
  await applyTheme(SAIDA, THEME);              // grava as cores e o nome do tema dentro do .pptx
  console.log("gravado:", SAIDA);
})();
