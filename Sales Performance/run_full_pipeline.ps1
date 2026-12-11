# ============================================================================
# One-Click PostgreSQL End-to-End Pipeline Runner (Steps 02, 03, 06)
# Run from "d:\Sales Performance":
#   powershell -ExecutionPolicy Bypass -File .\run_full_pipeline.ps1
# ============================================================================

param(
    [string]$PgUser = "postgres",
    [string]$PgHost = "localhost",
    [int]$PgPort    = 5432,
    [string]$DbName = "sales_performance_db"
)

$ErrorActionPreference = "Stop"
$Psql = "C:\Program Files\PostgreSQL\19\bin\psql.exe"

if (-not (Test-Path $Psql)) {
    throw "psql.exe not found at $Psql"
}

if (-not $env:PGPASSWORD) {
    $sec = Read-Host "Enter PostgreSQL password for user '$PgUser'" -AsSecureString
    $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
    $env:PGPASSWORD = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
    [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
}

function Run-Sql($Database, $FilePath) {
    Write-Host ">> Running $FilePath on [$Database]..." -ForegroundColor Cyan
    & $Psql -h $PgHost -p $PgPort -U $PgUser -d $Database -v ON_ERROR_STOP=1 -f $FilePath
    if ($LASTEXITCODE -ne 0) {
        throw "Failed executing $FilePath (exit code $LASTEXITCODE)"
    }
}

Write-Host "`n=== STEP 2: Database Creation & Raw Data Load ===" -ForegroundColor Yellow
Run-Sql "postgres" "02_Database_Creation/01_create_database.sql"
Run-Sql $DbName    "02_Database_Creation/02_create_tables.sql"
Run-Sql $DbName    "02_Database_Creation/03_import_raw_data.sql"
Run-Sql $DbName    "02_Database_Creation/04_clean_and_load_tables.sql"

Write-Host "`n=== STEP 3: SQL Analysis (Aggregates, Joins, CTEs, Windows) ===" -ForegroundColor Yellow
Run-Sql $DbName "03_SQL_Analysis/01_select_where_groupby_aggregates.sql"
Run-Sql $DbName "03_SQL_Analysis/02_joins_inner_and_left.sql"
Run-Sql $DbName "03_SQL_Analysis/03_subqueries_and_ctes.sql"
Run-Sql $DbName "03_SQL_Analysis/04_window_functions.sql"

Write-Host "`n=== STEP 6: Star Schema Data Model & Indexes ===" -ForegroundColor Yellow
Run-Sql $DbName "06_Data_Modelling/star_schema.sql"

Write-Host "`nAll PostgreSQL steps completed! Open 08_Dashboard_Development\dashboard.html or connect Power BI to 'analytics' schema." -ForegroundColor Green
