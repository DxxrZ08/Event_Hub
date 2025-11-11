<#
PowerShell smoke-test script for the Event Registration webapp.
Usage:
  .\smoke-test.ps1 -BaseUrl "http://localhost:8080/project404"

This script performs HTTP GETs on a list of useful endpoints and checks
for HTTP status and presence of an expected text snippet on the page.
It does not perform authenticated actions.
#>

param(
    [string]$BaseUrl = "http://localhost:8080/project404",
    [int]$TimeoutSeconds = 10,
    [string]$Username = $null,
    [string]$Password = $null
)

# Define endpoints and a small expected text to search for on successful pages.
$checks = @(
    @{ path = "/"; expect = "Event Registration System" },
    @{ path = "/event"; expect = "Events" },
    @{ path = "/login"; expect = "Login" },
    @{ path = "/participant"; expect = "Participants" },
    @{ path = "/participant/register?eventId=1"; expect = "Register for Event" },
    @{ path = "/event/add"; expect = "Add New Event" },
    @{ path = "/admin/dashboard"; expect = "Admin Dashboard" },
    @{ path = "/logs.jsp"; expect = "Activity Logs" }
)

# Create HttpClient
$cookieContainer = New-Object System.Net.CookieContainer
$handler = New-Object System.Net.Http.HttpClientHandler
$handler.AllowAutoRedirect = $true
$handler.UseCookies = $true
$handler.CookieContainer = $cookieContainer
$client = New-Object System.Net.Http.HttpClient($handler)
$client.Timeout = [System.TimeSpan]::FromSeconds($TimeoutSeconds)

$results = @()
$allOk = $true

Write-Host "Starting smoke test against base URL: $BaseUrl" -ForegroundColor Cyan

foreach ($c in $checks) {
    $path = $c.path
    $expect = $c.expect
    # Build URL safely
    $base = $BaseUrl.TrimEnd('/')
    $url = $base + $path

    Write-Host "\nChecking: $url" -NoNewline
    try {
        $resp = $client.GetAsync($url).Result
        $status = [int]$resp.StatusCode
        $content = $resp.Content.ReadAsStringAsync().Result

        $found = $false
        if ($null -ne $content -and $content -ne '') {
            try {
                if ($content.IndexOf($expect, [System.StringComparison]::OrdinalIgnoreCase) -ge 0) {
                    $found = $true
                }
            } catch {
                # ignore search errors
                $found = $false
            }
        }

        if ($status -ge 200 -and $status -lt 400) {
            if ($found) {
                Write-Host " -> OK (HTTP $status, expected text found)" -ForegroundColor Green
                $results += [pscustomobject]@{ Url=$url; Status=$status; ExpectFound=$true }
            } else {
                Write-Host " -> WARNING (HTTP $status, expected text NOT found)" -ForegroundColor Yellow
                $results += [pscustomobject]@{ Url=$url; Status=$status; ExpectFound=$false }
                $allOk = $false
            }
        } else {
            Write-Host " -> FAIL (HTTP $status)" -ForegroundColor Red
            $results += [pscustomobject]@{ Url=$url; Status=$status; ExpectFound=$false }
            $allOk = $false
        }
    } catch {
        Write-Host " -> ERROR ($($_.Exception.Message))" -ForegroundColor Red
        $results += [pscustomobject]@{ Url=$url; Status="ERROR"; ExpectFound=$false; Error=$_.Exception.Message }
        $allOk = $false
    }
}

# If credentials provided, attempt programmatic login and then check admin-only pages
if ($Username -and $Password) {
    Write-Host "\nAttempting programmatic login as '$Username'..." -ForegroundColor Cyan
    try {
        $loginUrl = $BaseUrl.TrimEnd('/') + '/login'
        $body = "username=$([System.Uri]::EscapeDataString($Username))&password=$([System.Uri]::EscapeDataString($Password))"
        $stringContent = New-Object System.Net.Http.StringContent($body, [System.Text.Encoding]::UTF8, 'application/x-www-form-urlencoded')

        $loginResp = $client.PostAsync($loginUrl, $stringContent).Result
        $loginStatus = [int]$loginResp.StatusCode

        if ($loginStatus -ge 200 -and $loginStatus -lt 400) {
            Write-Host "Login POST returned HTTP $loginStatus" -ForegroundColor Green
        } else {
            Write-Host "Login POST returned HTTP $loginStatus" -ForegroundColor Yellow
        }

        # Try to access admin dashboard to verify admin access
        $adminUrl = $BaseUrl.TrimEnd('/') + '/admin/dashboard'
        Write-Host "Checking admin dashboard: $adminUrl" -NoNewline
        $adminResp = $client.GetAsync($adminUrl).Result
        $adminStatus = [int]$adminResp.StatusCode
        $adminContent = $adminResp.Content.ReadAsStringAsync().Result
        if ($adminStatus -ge 200 -and $adminStatus -lt 400 -and $adminContent -and $adminContent.IndexOf('Admin Dashboard', [System.StringComparison]::OrdinalIgnoreCase) -ge 0) {
            Write-Host " -> ADMIN ACCESS OK (HTTP $adminStatus)" -ForegroundColor Green
            # Add some admin-only checks (logs page)
            $adminChecks = @(
                @{ path = "/admin/dashboard"; expect = "Admin Dashboard" },
                @{ path = "/logs.jsp"; expect = "Activity Logs" }
            )

            foreach ($ac in $adminChecks) {
                $path = $ac.path
                $expect = $ac.expect
                $url = $BaseUrl.TrimEnd('/') + $path
                Write-Host "\nChecking (admin): $url" -NoNewline
                try {
                    $resp = $client.GetAsync($url).Result
                    $status = [int]$resp.StatusCode
                    $content = $resp.Content.ReadAsStringAsync().Result
                    if ($status -ge 200 -and $status -lt 400 -and $content.IndexOf($expect, [System.StringComparison]::OrdinalIgnoreCase) -ge 0) {
                        Write-Host " -> OK (HTTP $status, expected text found)" -ForegroundColor Green
                    } else {
                        Write-Host " -> WARNING/FAIL (HTTP $status, expected text not found)" -ForegroundColor Yellow
                    }
                } catch {
                    Write-Host " -> ERROR ($($_.Exception.Message))" -ForegroundColor Red
                }
            }
        } else {
            Write-Host " -> NO ADMIN ACCESS (HTTP $adminStatus)" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "Login attempt failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "\nSummary:" -ForegroundColor Cyan
$results | Format-Table -AutoSize

if ($allOk) {
    Write-Host "\nSmoke test PASSED: all pages reachable and expected text found (where applicable)." -ForegroundColor Green
    exit 0
} else {
    Write-Host "\nSmoke test FAILED: some pages returned errors or missing expected content." -ForegroundColor Red
    exit 1
}
