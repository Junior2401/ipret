[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateRange(1, [int]::MaxValue)]
    [int] $AccountId,

    [Parameter(Mandatory = $true)]
    [ValidateRange(1, [int]::MaxValue)]
    [int] $ProjectId,

    [Parameter(Mandatory = $true)]
    [ValidateRange(1, [int]::MaxValue)]
    [int] $EnvironmentId,

    [string] $Name = 'ipret-production-manual',

    [uri] $ApiBaseUrl = 'https://cloud.getdbt.com'
)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($env:DBT_CLOUD_API_TOKEN)) {
    throw 'Set DBT_CLOUD_API_TOKEN in the process environment before running this script.'
}

$baseUrl = $ApiBaseUrl.AbsoluteUri.TrimEnd('/')
$headers = @{
    Authorization = "Token $env:DBT_CLOUD_API_TOKEN"
    Accept        = 'application/json'
}
$encodedName = [uri]::EscapeDataString($Name)
$jobsUrl = "$baseUrl/api/v2/accounts/$AccountId/jobs/?project_id=$ProjectId&name__icontains=$encodedName&limit=100"

try {
    $existingJobs = Invoke-RestMethod `
        -Method Get `
        -Uri $jobsUrl `
        -Headers $headers `
        -UseBasicParsing
}
catch {
    throw "Unable to list dbt Cloud jobs. Verify the API token, account ID, and project ID. $($_.Exception.Message)"
}

$existingJob = @($existingJobs.data) | Where-Object { $_.name -eq $Name } | Select-Object -First 1
if ($null -ne $existingJob) {
    if ($existingJob.environment_id -ne $EnvironmentId) {
        throw "Job '$Name' already exists in environment $($existingJob.environment_id), not $EnvironmentId. No changes were made."
    }

    Write-Output "Job '$Name' already exists (ID $($existingJob.id)); no changes were made."
    return
}

$job = @{
    account_id             = $AccountId
    project_id             = $ProjectId
    environment_id          = $EnvironmentId
    name                    = $Name
    description             = 'Manual production build for the ipret loan-management project.'
    execute_steps           = @('dbt build --exclude-resource-type unit_test')
    execution               = @{ timeout_seconds = 0 }
    generate_docs           = $true
    errors_on_lint_failure  = $false
    lifecycle_webhooks      = $false
    run_compare_changes     = $false
    run_generate_sources    = $false
    run_lint                = $false
    settings                = @{
        threads     = 1
        target_name = 'prod'
    }
    state                   = 1
    triggers                = @{
        github_webhook = $false
        schedule       = $false
    }
}

try {
    $createdJob = Invoke-RestMethod `
        -Method Post `
        -Uri "$baseUrl/api/v2/accounts/$AccountId/jobs/" `
        -Headers $headers `
        -ContentType 'application/json' `
        -Body ($job | ConvertTo-Json -Depth 10) `
        -UseBasicParsing
}
catch {
    throw "Unable to create the dbt Cloud job. Verify the environment ID and that the API token can create jobs. $($_.Exception.Message)"
}

if ($null -eq $createdJob.data.id) {
    throw 'dbt Cloud did not return a job ID; inspect the API response in dbt Cloud.'
}

Write-Output "Created manual dbt Cloud job '$Name' (ID $($createdJob.data.id))."
