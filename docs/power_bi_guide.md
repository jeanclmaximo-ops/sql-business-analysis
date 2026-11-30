# Power BI — Guia de construção do dashboard

## Objetivo
Criar um relatório executivo de vendas e logística com dados sintéticos de 2025. O modelo deve permitir analisar receita, ticket médio, margem estimada, mix comercial e pontualidade de entregas.

## 1. Fonte de dados
1. Abra o Power BI Desktop.
2. Selecione **Obter dados → PostgreSQL**.
3. Informe o servidor e o banco criados no guia principal do projeto.
4. Selecione as views `vw_fact_sales` e `vw_fact_orders` (criadas por `sql/07_power_bi_model.sql`).
5. Importe os dados. Para esse conjunto sintético, o modo Import é suficiente.

Se ainda não executou o banco localmente, use o PostgreSQL e importe os CSVs conforme o README. Execute os scripts SQL na ordem, incluindo 06 e 07.

## 2. Modelo e calendário
As duas views têm granularidades diferentes:
- `vw_fact_sales`: uma linha por item de pedido. Use para receita, custo, margem, produtos e categorias.
- `vw_fact_orders`: uma linha por pedido. Use para contagem de pedidos, ticket médio, clientes e OTD.

Crie uma relação de um-para-muitos entre `Calendario[Date]` e `vw_fact_sales[order_date]), e outra entre `Calendario[Date]` e `vw_fact_orders[order_date]`. A direção de filtro deve ser única, do calendário para as tabelas fato. Marque Calendario como tabela de datas.

Crie a tabela calculada:
```dax
Calendario =
ADDCOLUMNS(
    CALENDAR(DATE(2025, 1, 1), DATE(2025, 12, 31)),
    "Ano", YEAR([Date]),
    "MesNumero", MONTH([Date]),
    "Mes", FORMAT([Date], "mmm"),
    "AnoMes", FORMAT([Date], "yyyy-MM")
)
```
Ordene `Calendario[Mes]` por `Calendario[MesNumero]`.

## 3. Medidas
Copie as medidas do arquivo `powerbi/measures.dax` para **Modelagem → Nova medida**, uma por vez. As medidas já separam receita comercial (Delivered + Processing) de pontualidade (somente Delivered com datas disponíveis).

## 4. Layout recomendado — página “Visão Executiva”
Formato 16:9. Fundo claro, azul-marinho para títulos, azul médio para séries e verde somente para indicadores positivos.

Linha superior:
- Título: **Sales & Logistics Performance**
- Subtítulo: **Visão executiva | 2025 | Dados sintéticos**

Linha de KPIs:
- Receita Bruta
- Pedidos Válidos
- Ticket Médio
- Margem Bruta %
- OTD %

Área central:
- Gráfico de linhas: Receita Bruta por mês (eixo Calendario[AnoMes]).
- Barras horizontais: Receita por categoria.
- Barras horizontais: Receita por região.

Área inferior:
- Colunas: Receita por segmento de cliente.
- Tabela: Categoria, unidades vendidas, receita e margem estimada.
- Segmentadores: mês, região, categoria e segmento.

## 5. Página “Operação & Entregas”
- Cartões: Pedidos Entregues, Pedidos no Prazo e OTD %.
- Gráfico de colunas: pedidos por status.
- Matriz: região × OTD % e quantidade de pedidos elegíveis.
- Tabela detalhada: pedido, região, data prometida, data real e status.

## 6. Formatação
- Receita, custo e margem: moeda BRL (R$), duas casas decimais.
- Margem Bruta % e OTD %: percentual, duas casas decimais.
- Quantidades e pedidos: número inteiro com separador de milhar.
- Datas: dd/mm/aaaa.
- Desative somas automáticas em campos de identificador.

## 7. Validação de referência
Com os filtros limpos e os status Delivered + Processing:
- Receita bruta esperada: **R$ 3.173.310,83**.
- Pedidos válidos esperados: **903**.
- Ticket médio esperado: **R$ 3.514,19**.
- Custo estimado: **R$ 2.016.692,71**.
- Margem bruta estimada: **R$ 1.156.618,12 (36,45%)**.
- OTD esperado: **49,76%** (410 de 824 entregas elegíveis).

Se os números divergirem, verifique os relacionamentos e confirme que ticket médio e contagem de pedidos usam `vw_fact_orders`, não a tabela de itens.

## Limitações e transparência
Os CSVs são sintéticos. A margem usa o custo atual do cadastro de produtos, sem histórico de custo, impostos, frete ou despesas operacionais. O relatório não representa uma empresa real.

Este repositório fornece SQL, medidas e especificação do relatório. O arquivo binário `.pbix` precisa ser montado e salvo no Power BI Desktop; não é gerado automaticamente pelo GitHub.
