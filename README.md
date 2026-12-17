# Building electricity time series in PostgreSQL

**Ijaz Ullah · DBMS semester project · PostgreSQL 18**

How does an index that speeds up one query slow down another? This project stores two years of hourly building data, investigates repeated power values and tests five indexing and partitioning configurations on a separate synthetic workload.

[Отчёт на русском (PDF)](Report/Отчёт_по_СУБД_Уллах_Иджаз.pdf) · [English report (Word)](Report/DBMS_Project_Report_Final_Submission.docx) · [Combined notebook](00_full_project_combined_Notebook.ipynb) · [SQL files](sql/)

## Results

The database holds **52,560 measurements** across power, temperature and relative humidity. The benchmark uses about 2.5 million synthetic five-minute readings to compare query plans.

| Query | No index | B-tree on (series_id, ts) | Both composite and time-only indexes |
| --- | ---: | ---: | ---: |
| One series, one day | 213.314 ms | 0.162 ms | 0.870 ms |
| One series, one month | 185.760 ms | 4.183 ms | 25.322 ms |
| All series, one hour | 173.095 ms | 0.249 ms | 0.132 ms |

The extra time index helped the all-series query and slowed both single-series queries in this run. The [saved medians and scan types](figures/data/step5_benchmark.csv) and [storage measurements](figures/data/step5_sizes.csv) document the test machine's results. Timings vary with hardware, caching and planner choices.

The repeated-value rule flagged 463 power readings. Of these, 457 coincide with gaps in the original meter data. Only six were repeated values in the source. The prepared CSV includes another 92 filled hours outside these runs. Evaluating measured demand requires the source timestamps as well as the database flags.

## Reproduce the analysis

From the repository root, use Conda to install the Python dependencies. The first check needs no database.

```sh
conda env create -f environment.yml
conda activate tsdb
python verify_data.py
python -m ipykernel install --user --name tsdb --display-name "Python (tsdb)"
jupyter lab
```

The check validates the UTC timeline, compares forecast targets with the hourly data and reproduces the March 2022 sensitivity analysis. Expected day-ahead mean absolute errors are 17.582 kW for the weekly lag and 17.119 kW for the four-week average.

**Use a dedicated local PostgreSQL 18 instance.** Setup creates timeseries_db and can reset passwords for existing ts_user and ts_reader roles. The benchmark recreates its test tables. Install matching pg_dump and pg_restore utilities and put them on PATH. Allow space for the benchmark (roughly 0.5 GB), indexes and backup.

1. Open the combined notebook with the Python (tsdb) kernel. Run cells in order. The separate notebooks cover the same steps.
2. Enter credentials at the prompts. The default server is localhost on port 5432. Python accepts TSDB_HOST and TSDB_PORT overrides. Keep passwords out of saved cells and outputs.
3. For the optional R charts, use the repository root as the R working directory. The Step 7 R script defaults to localhost on port 5432 and uses DBI and RPostgres. Run the Step 7 CSV export before using its offline fallback.

| Step | What to inspect |
| --- | --- |
| [1](01_setup_and_connection.ipynb) and [2](02_database_design.ipynb) | Connection helper, roles, keys and constraints |
| [3](03_load_data.ipynb) and [4](04_sql_queries.ipynb) | CSV staging, validation, window functions and repeated values |
| [5](05_performance.ipynb) and [5b](05b_index_checks.ipynb) | Query plans, B-tree and BRIN indexes, partitioning and follow-up checks |
| [6](06_dbms_features.ipynb) | Views, transactions, access control, backup and test restore |
| [7](07_python_r_access.ipynb) | Python and R access, forecast import and error analysis |

The notebooks write the SQL files and helper scripts as they run. The [diagnostic notebook](04d_diagnose.ipynb) is optional. The forecast CSV contains predictions from a companion analysis. This project imports and scores them.

## Database design

![Entity relationships and keys in the energy database](er_diagram_v1.png)

## Data credit

Gustaf Bengtsson, Rafael Gomez Garcia, Sofia Stensson, Matthew Amos, Akram Hameed, Synne Krekling Lien, Igor Sartori and Clayton Miller. [ADRENALIN — Multi-National Time-Series Dataset of Sub-Metered Building Energy Use](https://doi.org/10.5281/zenodo.15012288). RISE Research Institutes of Sweden, 2025. [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

The project uses a prepared hourly subset for location L01, building B01, covering 2021–2022 UTC. Preparation combined variables, filled gaps and added calendar fields. The original meter archive is available from the source above. The synthetic performance data are generated in PostgreSQL.
