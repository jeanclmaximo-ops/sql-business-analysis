# Resultados da análise

> Relatório calculado a partir dos CSVs sintéticos do projeto, aplicando as mesmas regras de negócio documentadas nas consultas SQL. A execução automatizada no PostgreSQL deve ser usada como validação final.

## Visão geral

| Indicador | Resultado |
|---|---:|
| Clientes cadastrados | 150 |
| Produtos cadastrados | 40 |
| Pedidos | 1.000 |
| Itens de pedido | 3.058 |
| Pedidos considerados na receita (Delivered + Processing) | 903 |
| Receita bruta considerada | R$ 3.173.310,83 |
| Ticket médio por pedido | R$ 3.514,19 |
| Custo estimado dos produtos | R$ 2.016.692,71 |
| Margem bruta estimada | R$ 1.156.618,12 (36,45%) |

## Principais observações

1. **Eletrônicos lideram a receita:** R$ 1.049.159,48, aproximadamente 33,06% da receita considerada.
2. **A região Sul apresenta a maior receita:** R$ 771.507,20.
3. **Small Business é o segmento com maior participação:** R$ 1.162.447,61.
4. **Outubro é o mês de maior receita:** R$ 321.682,12.
5. **O OTD calculado é de 49,76%:** 410 de 824 pedidos entregues com as duas datas preenchidas chegaram até a data prometida.

## Receita mensal

| Mês | Receita |
|---|---:|
| Jan/2025 | R$ 182.117,45 |
| Fev/2025 | R$ 230.853,10 |
| Mar/2025 | R$ 280.867,76 |
| Abr/2025 | R$ 263.957,53 |
| Mai/2025 | R$ 245.837,58 |
| Jun/2025 | R$ 252.727,52 |
| Jul/2025 | R$ 300.219,05 |
| Ago/2025 | R$ 262.075,46 |
| Set/2025 | R$ 251.203,48 |
| Out/2025 | R$ 321.682,12 |
| Nov/2025 | R$ 280.543,72 |
| Dez/2025 | R$ 301.226,06 |

## Qualidade dos dados

A inspeção dos quatro CSVs encontrou:

- Nenhuma chave primária duplicada.
- Nenhum pedido sem item.
- Nenhuma entrega anterior à data do pedido.
- Nenhuma referência órfã entre pedidos, clientes, produtos e itens.

As mesmas regras críticas foram implementadas como verificações que interrompem a automação quando encontram registros inválidos.

## Interpretação e limitações

- A receita inclui pedidos com status `Delivered` e `Processing`, conforme a regra adotada no projeto. Isso representa receita comercial considerada, não necessariamente faturamento contábil realizado.
- O OTD é um indicador de pontualidade dos pedidos entregues com datas disponíveis. O resultado de 49,76% aponta uma oportunidade de investigação no cenário fictício, mas não permite inferir causas.
- A margem é estimada com o custo atual cadastrado no produto. Não considera histórico de custo, impostos, frete, descontos ou despesas operacionais.
- Os dados são sintéticos. Os resultados demonstram o processo analítico, não o desempenho de uma empresa real.
