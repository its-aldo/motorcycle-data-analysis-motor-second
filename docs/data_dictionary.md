# Data Dictionary

| Column      | Type    | Description                               |
| ----------- | ------- | ----------------------------------------- |
| model       | text    | Motorcycle model                          |
| tahun       | integer | Production year                           |
| harga       | numeric | Motorcycle price                          |
| transmisi   | text    | Transmission type                         |
| odometer    | integer | Mileage                                   |
| jenis       | text    | Motorcycle category                       |
| pajak       | numeric | Tax value                                 |
| konsumsiBBM | numeric | Fuel efficiency                           |
| mesin       | numeric | Engine capacity in cc                     |
| umur_motor  | integer | Motorcycle age calculated as 2026 - tahun |

## Data Quality Notes

- Raw rows: 199
- Duplicate rows: 0
- Missing `mesin`: 2
- Missing `pajak`: 6
- Leading/trailing whitespace existed in `model`, `transmisi`, `jenis`.
- Model labels were standardized using `TRIM()`.
