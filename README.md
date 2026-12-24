# Retail 360: a large example Vulcan data product

A synthetic omnichannel retailer on Postgres, to try DataOS with something bigger than a toy:
100 models, 100 semantic models, 1,117 dimensions, 861 measures, 90 joins, 209 segments, 50 metrics, 300 quality checks.
Every table, column, dimension and measure has a description, and every semantic model has AI context.

| Layer | Schema | Models |
|---|---|---|
| Raw | `retail_bronze` | 20 |
| Staging | `retail_silver` | 25 |
| Core: 10 dimensions, 20 facts | `retail_gold` | 30 |
| Marts | `retail_mart` | 25 |

The data (about 1.5 million source rows) is made by `before_all` in `retail-360/config.yaml`. It is deterministic and needs no seed files.
`generator/` writes the whole project: change it and run `python build.py`, don't edit the generated files.

## Run it locally
```bash
docker run -d --name retail360-pg -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=retail_dev -p 127.0.0.1:55433:5432 postgres:16
./run-local.sh plan --auto-apply
```
The plan takes about two minutes on a laptop. The password above is for this throwaway local database only.

## Deploy on DataOS
It needs a Postgres depot named `analyticspg` (or change `gateways` in `config.yaml`), then `vulcan create_deploy_yaml` and apply the manifest.
