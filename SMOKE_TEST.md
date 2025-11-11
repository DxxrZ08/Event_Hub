Smoke test instructions

This project contains a simple PowerShell smoke-test script that requests key pages
and reports HTTP statuses and whether an expected text snippet appears on each page.

Files:
- `smoke-test.ps1` — PowerShell script. It accepts a `-BaseUrl` parameter.


How to use

1. Build and deploy the webapp to your servlet container (Tomcat, etc.). Make sure the
  app context path matches the base URL you pass to the script. Example: if you run
  Tomcat on port 8080 and the app is deployed as `project404`, your base URL is
  `http://localhost:8080/project404`.

2. From the project root, run the script in PowerShell.

Unauthenticated quick run:

```powershell
# Example - adjust the BaseUrl value to your local deployment
.\smoke-test.ps1 -BaseUrl "http://localhost:8080/project404"
```

Programmatic login (to validate admin-only pages):

```powershell
# Provide credentials for a test/admin account available in the local DB
.\smoke-test.ps1 -BaseUrl "http://localhost:8080/project404" -Username "admin" -Password "adminpass"
```

Notes about login flow
- If you provide `-Username` and `-Password`, the script will POST to `/login` with form fields `username` and `password` and preserve cookies for subsequent requests.
- After the POST it will attempt to GET `/admin/dashboard` to verify admin access. If successful, it will also check `/logs.jsp`.
- The script performs unauthenticated checks first and then performs the login checks when credentials are provided.

3. Interpreting results
- The script prints a per-URL result and a summary table. For each page the script
  checks:
  - "OK" means HTTP 2xx/3xx and the expected text snippet was found.
  - "WARNING" means the request succeeded but the expected snippet wasn't found.
    This can be normal for pages that require authentication; the script still
    attempts to check the unauthenticated response (usually you'll see the login page instead).
  - "FAIL" or "ERROR" means HTTP error or request failure.

Notes and next steps
- The script uses unauthenticated HTTP GET requests only. Pages that require login
  or admin rights may return the login page or a redirect; in such cases consider
  adding a programmatic login step or use a recorded session cookie for the smoke test.
- If you want a browser-driven test (click buttons, fill forms), I can add a
  simple Selenium-based test (headless Chrome) or a Playwright script — tell me
  which you prefer and I can add it and instructions for installing the driver.

