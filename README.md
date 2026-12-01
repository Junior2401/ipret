# ipret

dbt project for the loan-management pipeline. It transforms Bronze sources through
staging, Silver dimensions/facts, and Gold reporting models. Rejected rows are
exposed in dedicated models; borrower history is tracked with a snapshot.

Run commands from this project directory in PowerShell:

```powershell
..\dbt-env\Scripts\dbt.exe parse
..\dbt-env\Scripts\dbt.exe compile --no-introspect
..\dbt-env\Scripts\dbt.exe test --select "test_type:unit"
..\dbt-env\Scripts\dbt.exe build
..\dbt-env\Scripts\dbt.exe docs generate --static
..\dbt-env\Scripts\dbt.exe docs serve
```

`parse` and `compile` validate the project without building warehouse relations.
Use `build` (not `run`) for the full pipeline: it requires a working Snowflake profile
and access to the configured Bronze data, and runs both the geographic seed and
borrower snapshot before dependent models. `run` executes models only, so using it
without first loading the seed and snapshot causes missing-relation errors for
`IPRET.BRONZE.FILE_ZONE_GEOGRAPHIQUE` and `IPRET.SILVER.SNAP_EMPRUNTEUR`.
The snapshot preserves SCD Type 2 history;
the Silver borrower key is derived from the snapshot version ID so it stays stable
when new history rows are added.

Borrowers are not rejected solely because their postal code is absent from the
geographic reference. Silver and Gold retain the postal code and expose
`is_postal_code_mapped` so downstream consumers can distinguish mapped and
unmapped locations without losing the borrower or their loans.

Loans dated before the first borrower snapshot version use the earliest known
borrower version; `is_emprunteur_version_fallback` flags those fact rows because
the borrower's historical attributes are not available.

The unit tests under `models/silver/unit_tests.yml` cover the effective-dated
borrower lookup for loans and the enrichment/filtering logic for repayments.
`docs generate` writes the catalog and manifest to `target/`; `docs serve` hosts
the generated documentation locally. Catalog generation requires access to the
configured warehouse.

For dbt Cloud, connect this project from its Git repository, configure a Snowflake
environment with the `ipret` profile settings, and create:

- A validation job that runs `dbt parse` and
  `dbt test --select "test_type:unit"`.
- A production job, triggered manually, that runs
  `dbt build --exclude-resource-type unit_test` followed by `dbt docs generate`
  so the snapshot, models, and data tests execute in dependency order and publish
  an up-to-date catalog.

Create a dbt Cloud project from the GitHub repository and configure its Snowflake
deployment environment before creating the job. Set warehouse credentials in dbt
Cloud; do not commit them to this repository.

To create the manual production job through the dbt Cloud API, set
`DBT_CLOUD_API_TOKEN` in the process environment using a secure secret store, then
run:

```powershell
.\scripts\New-DbtCloudJob.ps1 -AccountId <account-id> -ProjectId <project-id> -EnvironmentId <environment-id>
```

The script skips an existing job with the same name and does not trigger a run.
