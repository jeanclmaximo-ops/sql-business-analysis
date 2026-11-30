# SQL Business Analysis

**Business case:** análise comercial e operacional de uma empresa fictícia usando PostgreSQL, SQL e Power BI.

![SQL validation](https://github.com/jeanclmaximo-ops/sql-business-analysis/actions/workflows/sql-validation.yml/badge.svg)

Projeto de portfólio que demonstra modelagem relacional, análise exploratória com SQL, indicadores de negócio, qualidade de dados e preparação de um modelo analítico para Business Intelligence.

> Todos os dados são sintéticos, gerados para fins educacionais. Não representam clientes ou operações reais.

## Perguntas de negócio
1. Como a receita evolui mês a mês?
2. Quais categorias, regiões e segmentos geram mais receita?
3. Qual é o ticket médio por pedido?
4. Qual é a margem bruta estimada?
5. Qual é o percentual de pedidos entregues no prazo (OTD)?
6. Onde existem oportunidades de melhoria na operação?

## Estrutura
```text
sql-business-analysis/
├── data/
│   ├── customers.csv
│   ├── products.csv
│   ├── orders.csv
│   └── order_items.csv
├── sql/
│   ├── 01_schema.sql
│   ├── 02_data_quality.sql
│   ├── 03_basic_analysis.sql
│   ├── 04_joins_and_ctes.sql
│   ├── 05_window_functions.sql
│   ├── 06_dashboard_views.sql
│   └── 07_power_bi_model.sql
├── docs/
│   ├── methodology.md
│   ├── analysis_results.md
│   └── power_bi_guide.md
└── powerbi/
    ├── measures.dax
    └── theme.json
```

## Modelo de dados
- `customers`: cadastro, cidade, região e segmento de clientes.
- `products`: catálogo, categoria, preço e custo unitário.
- `orders`: pedidos, status e datas prometida/real de entrega.
- `order_items`: produtos, quantidades e preço praticado por item.

## Indicadores de referência
| Indicador | Resultado |
|---|---:|
| Clientes | 150 |
| Produtos | 40 |
| Pedidos | 1.000 |
| Itens de pedido | 3.058 |
| Pedidos considerados na receita | 903 |
| Receita bruta considerada | R$ 3.173.310,83 |
| Ticket médio | R$ 3.514,19 |
| Margem bruta estimada | 36,45% |
| OTD | 49,76% |

A receita considera pedidos `Delivered` e `Processing`. O OTD considera somente pedidos entregues com as datas prometida e real disponíveis.

## Como executar
1. Crie um banco PostgreSQL chamado `sql_business_analysis`.
2. Execute `sql/01_schema.sql`.
3. Importe os quatro CSVs de `data/` para suas tabelas correspondentes (UTF-8, com cabeçalho).
4. Execute os scripts `sql/02` a `sql/07` em ordem.
5. Consulte as views `vw_monthly_sales`, `vw_sales_by_category`, `vw_sales_by_region`, `vw_sales_by_customer_segment`, `vw_delivery_performance`, `vw_fact_sales` e `vw_fact_orders`.

## Power BI
O repositório contém o modelo SQL para Power BI, medidas DAX, tema JSON e instruções para montar o relatório no Power BI Desktop.

- [Guia de construção do dashboard](docs/power_bi_guide.md)
- [Medidas DAX](powerbi/measures.dax)
- [Tema visual](powerbi/theme.json)

O arquivo `.pbix` deve ser criado e salvo no Power BI Desktop após conectar ao PostgreSQL e configurar o modelo descrito no guia.

## Qualidade e automação
O GitHub Actions provisiona PostgreSQL 16, cria as tabelas, importa os CSVs e executa os scripts SQL com `ON_ERROR_STOP`. As verificações de qualidade interrompem o pipeline quando encontram inconsistências críticas.

A badge no início do README mostra o status mais recente reportado pelo GitHub Actions.

## Metodologia e limitações
- [Metodologia e definições](docs/methodology.md)
- [Resultados calculados](docs/analysis_results.md)

A margem é estimada usando o custo atual cadastrado para cada produto. Não considera histórico de custo, impostos, frete ou despesas operacionais. O conjunto é sintético e não deve ser usado para decisões reais.

## Autor
**Jean Carlos Leite Máximo** — Portfólio de Análise de Dados e Business Intelligence.
