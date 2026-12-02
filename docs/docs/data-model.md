# Modelo de dados do Power BI

Este documento descreve o modelo do dashboard (`powerbi/`) e os relacionamentos usados.
As medidas estão em [`powerbi/measures.dax`](../powerbi/measures.dax).

> Todos os dados são sintéticos, gerados para fins educacionais.

## Visão geral

Modelo em estrela com duas tabelas fato e duas dimensões compartilhadas.

| Tabela | Tipo | Origem | Grão |
| --- | --- | --- | --- |
| `vw_fact_sales` | Fato | View do PostgreSQL | Item de pedido |
| `vw_fact_orders` | Fato | View do PostgreSQL | Pedido |
| `Calendario` | Dimensão | Tabela calculada em DAX | Dia |
| `DimRegiao` | Dimensão | Tabela calculada em DAX (região das duas fatos) | Região |

## Relacionamentos

Todos são de muitos para um (*:1), com direção de filtro única (da dimensão para a fato) e ativos.

| De (fato) | Para (dimensão) |
| --- | --- |
| `vw_fact_sales[order_date]` | `Calendario[Date]` |
| `vw_fact_orders[order_date]` | `Calendario[Date]` |
| `vw_fact_sales[region]` | `DimRegiao[Regiao]` |
| `vw_fact_orders[region]` | `DimRegiao[Regiao]` |

## Regras de uso

- **Filtro de região:** usar sempre `DimRegiao[Regiao]`. A coluna `region` de uma das fatos filtra só aquela tabela e deixa o Ticket Médio incoerente, porque ele divide faturamento (vendas) por pedidos.
- **Filtro de ano e mês:** usar colunas de `Calendario`.
- **Campos que não são dimensão:** `category`, `customer_segment` e `city` estão dentro das tabelas fato. Um filtro por esses campos afeta só a fato em que estão. Se forem usados como filtro, é preciso criar uma dimensão compartilhada antes.

## Validação dos indicadores

Valores do dashboard com Ano = 2025 e nenhuma região selecionada, comparados com os valores calculados em SQL e registrados no README:

| Indicador | README | Dashboard |
| --- | --- | --- |
| Faturamento Bruto | R$ 3.173.310,83 | 3,17 Mi |
| Pedidos Válidos | 903 | 903 |
| Ticket Médio | R$ 3.514,19 | 3,51 Mil |
| Margem Bruta % | 36,45% | 36,45% |
| OTD % | 49,76% | 49,76% |

Com Região = Sul e Ano = 2025, o dashboard mostra faturamento de R$ 771,51 mil, 223 pedidos válidos e ticket médio de R$ 3,46 mil. O ticket confere com a divisão dos dois primeiros valores.

## Correções feitas durante a validação

1. Os relacionamentos com `DimRegiao` apontavam para colunas erradas (`on_time_order_flag` em `vw_fact_orders` e uma coluna de custo em `vw_fact_sales`). Foram refeitos usando `region`.
2. O filtro de Região do dashboard passou a usar `DimRegiao[Regiao]`.
3. O gráfico "Status dos Pedidos" somava `order_id`; passou a usar contagem distinta de pedidos (total 1.000).

## Limitações conhecidas

- A margem usa o custo atual cadastrado no produto (ver `docs/methodology.md`).
- A tabela `Calendario` cobre 2023 a 2027, mas os dados do dashboard são de 2025; os outros anos aparecem no filtro sem dados.
- `Faturamento Bruto (Exibição)` usa `FORMAT` e devolve texto; serve apenas para rótulos.
