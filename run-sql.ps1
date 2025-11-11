<#
Helper PowerShell script to run a SQL file against a local MySQL server using the `mysql` CLI.
Usage:
  .\run-sql.ps1 -SqlFile ".\\src\\main\\resources\\sql\\create_test_user.sql" -DbUser root -DbPassword secret -Database event_registration

Note: This script uses the `mysql` command-line client. Install MySQL client or use an alternative method
to run the SQL (like your DB admin tool).
#>
param(
    [Parameter(Mandatory=$true)] [string]$SqlFile,
    [string]$DbHost = "localhost",
    [int]$DbPort = 3306,
    [Parameter(Mandatory=$true)] [string]$DbUser,
    [Parameter(Mandatory=$true)] [string]$DbPassword,
    [string]$Database = "event_registration"
)

if (!(Test-Path $SqlFile)) {
    Write-Error "SQL file not found: $SqlFile"
    exit 2
}

$mysqlCmd = "mysql"
$arguments = "-h $DbHost -P $DbPort -u $DbUser -p$DbPassword $Database < `"$SqlFile`""

Write-Host "Running SQL file $SqlFile against $DbHost:$DbPort/$Database" -ForegroundColor Cyan

# Note: using Start-Process would be safer to handle passwords; for simplicity we use cmd /c
$cmd = "cmd /c `"$mysqlCmd $arguments`""
Invoke-Expression $cmd
if ($LASTEXITCODE -ne 0) {
    Write-Error "mysql command exited with code $LASTEXITCODE"
    exit $LASTEXITCODE
}

Write-Host "SQL execution finished." -ForegroundColor Green
