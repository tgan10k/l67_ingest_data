# Banking ELT To BigQuery
[![Python 3.11+](https://img.shields.io/badge/Python-3.11%2B-3776AB?style=flat-square&logo=python&logoColor=white)](https://www.python.org/downloads/)

A Python-based ELT pipeline designed to extract banking data from PostgreSQL, load it into the BigQuery raw dataset, and consolidate it into Bronze tables using BigQuery SQL. The Bronze layer provides a source-aligned foundation for downstream data processing and analytics.
PostgreSQL source -> BigQuery raw -> BigQuery Bronze

## Run the pipeline
### Prerequisites
1. [Git version >= 2.34.1](https://github.com/git-guides/install-git)
2. [Python version >= 3.11](https://www.python.org/downloads/)

### Setup
```bash
clone https://github.com/tgan10k/l67_ingest_data.git
cd l67_ingest_data
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

### Run
From the project root, with the virtual environment activated:
```bash
python main.py
```

## Architecture
| Component | Role |
| --- | --- |
| PostgreSQL Banking DB | Operational source database containing banking records and transaction events |
| BigQuery Raw Dataset | Landing area for extracted source batches before consolidation |
| BigQuery Bronze Dataset | Maintains source-aligned tables for downstream transformations |
| BigQuery Watermark Table | Tracks the last successfully fetched position for each source table to support incremental extraction |

<p align="center">
    <img src="assets/img/architecture.png" alt="Architecture">
</p>