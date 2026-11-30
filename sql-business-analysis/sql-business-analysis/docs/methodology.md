# Methodology

## Scope
The analysis uses a fictional retail business with customers, products, orders and order lines. The dataset covers order dates in 2025.

## Data generation
The CSV files were generated deterministically with Python's standard library and a fixed random seed. Names are generic labels (e.g., Cliente 001 and Produto 01); no personal data is included.

## Metric definitions
- **Gross revenue:** sum of quantity multiplied by the transaction unit price for orders with status Delivered or Processing.
- **Average order value:** average value per distinct order, not per order line.
- **OTD:** delivered orders whose actual delivery date is on or before the promised delivery date, divided by all delivered orders with both dates available.
- **Estimated gross margin:** sales value less quantity multiplied by the product's listed unit cost. It is an educational estimate, not an accounting margin.

## Analytical cautions
- Processing orders are included in commercial revenue to represent accepted orders; exclude them if the business definition requires only completed sales.
- Cancelled and returned orders are excluded from the revenue queries.
- Product cost is held in the current product dimension and is not historically versioned.
- This dataset is synthetic and should not be used for real operational decisions.
