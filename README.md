# SQL Business Analysis

**Business case:** análise de vendas de uma empresa fictícia usando SQL (PostgreSQL).

![SQL validation](https://github.com/jeanclmaximo-ops/sql-business-analysis/actions/workflows/sql-validation.yml/badge.svg)

Este projeto demonstra como estruturar dados relacionais, consultar informações comerciais e transformar resultados em indicadores para apoiar decisões.

> Todos os dados são sintéticos e foram criados exclusivamente para este portfólio. Não representam clientes ou operações reais.

## Perguntas de negócio
1. Qual é a receita bruta por mês?
2. Quais categorias e produtos geram mais receita?
3. Quais regiões e segmentos concentram as vendas?
4. Qual é o ticket médio por pedido?
5. Qual é o percentual de pedidos entregues no prazo (OTD)?
6. Quais clientes mais contribuem para a receita?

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
│   └── 05_window_functions.sql
└── docs/
    └── methodology.md
```

## Modelo de dados
- `customers`: cadastro e segmentação de clientes.
- `products`: catálogo, categoria, preço e custo unitário.
- `orders`: pedidos, status e datas prometida/real de entrega.
- `order_items`: produtos, quantidades e preço praticado em cada pedido.

Relacionamentos: `orders.customer_id → customers.customer_id`; `order_items.order_id → orders.order_id`; `order_items.product_id → products.product_id`.

## Como executar (PostgreSQL)
1. Crie um banco chamado `sql_business_analysis`.
2. Execute `sql/01_schema.sql`.
3. Importe os quatro CSVs da pasta `data/` para as tabelas correspondentes, usando cabeçalho e UTF-8.
4. Execute os scripts SQL na ordem numérica.

No pgAdmin, use **Import/Export Data** em cada tabela. No DBeaver, use **Import Data** e selecione CSV.

## Indicadores
- Receita bruta: soma de `quantity * unit_price` para pedidos não cancelados e não devolvidos.
- Ticket médio: receita bruta dividida pela quantidade de pedidos válidos.
- OTD (On-Time Delivery): pedidos entregues até a data prometida / total de pedidos entregues.
- Margem bruta estimada: receita menos custo dos produtos vendidos. O custo vem do cadastro atual do produto, portanto é uma aproximação didática.

## Tecnologias
PostgreSQL, SQL, modelagem relacional, agregações, JOIN, CTE e window functions.

## Limitações
É um estudo de caso educacional com dados sintéticos. Não deve ser interpretado como resultado de uma empresa real. O projeto ainda não inclui dashboard Power BI; essa será uma evolução posterior.

## Autor
Jean Carlos Leite Máximo — Portfólio de Análise de Dados e Business Intelligence.
