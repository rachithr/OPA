@echo off
REM Batch script to run OPA evaluation with the generated data

echo ========================================
echo OPA Identity Filter Test
echo ========================================
echo.

REM Check if OPA is installed
where opa >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: OPA is not installed or not in PATH
    echo.
    echo Please install OPA from: https://www.openpolicyagent.org/docs/latest/#running-opa
    echo.
    echo For Windows, download opa_windows_amd64.exe and rename it to opa.exe
    echo Then add it to your PATH or place it in this directory.
    echo.
    pause
    exit /b 1
)

echo OPA found: 
opa version
echo.

REM Check if data files exist
if not exist "data\company.json" (
    echo ERROR: data\company.json not found
    echo Please run: python generate_data.py
    echo.
    pause
    exit /b 1
)

if not exist "data\identitytype.json" (
    echo ERROR: data\identitytype.json not found
    echo Please run: python generate_data.py
    echo.
    pause
    exit /b 1
)

echo Data files found.
echo.
echo Running OPA evaluation...
echo This may take a while with large datasets...
echo.

REM Run OPA eval command
opa eval --data policies/filter_identities.rego --data data/company.json --data data/identitytype.json --input input.json "data.identities.result" --format pretty

echo.
echo ========================================
echo Evaluation complete!
echo ========================================
echo.
pause
