@echo off
:: ============================================================================
:: Run-SDLC.bat
:: Launcher for the SDLC developer tooling scripts.
::
:: Usage:
::   Run-SDLC.bat           - Opens the SDLC Input Form UI
::   Run-SDLC.bat validate  - Runs Validate-StageOutput.ps1 (reads JSON from stdin)
::
:: Both scripts live in .github\scripts\ and are launched from the repo root.
:: ============================================================================

setlocal EnableDelayedExpansion

:: Resolve repo root to the folder containing this batch file
set "REPO_ROOT=%~dp0"
if "%REPO_ROOT:~-1%"=="\" set "REPO_ROOT=%REPO_ROOT:~0,-1%"

set "SCRIPTS_DIR=%REPO_ROOT%\.github\scripts"
set "FORM_SCRIPT=%SCRIPTS_DIR%\SDLC-InputForm.ps1"
set "VALIDATE_SCRIPT=%SCRIPTS_DIR%\Validate-StageOutput.ps1"

:: Verify scripts exist
if not exist "%FORM_SCRIPT%" (
    echo ERROR: Cannot find SDLC-InputForm.ps1 at:
    echo   %FORM_SCRIPT%
    exit /b 1
)
if not exist "%VALIDATE_SCRIPT%" (
    echo ERROR: Cannot find Validate-StageOutput.ps1 at:
    echo   %VALIDATE_SCRIPT%
    exit /b 1
)

:: ── Route by argument ────────────────────────────────────────────────────────
if /i "%~1"=="validate" goto :RunValidate

:: ── Default: launch the SDLC Input Form UI ──────────────────────────────────
:RunForm
echo Launching SDLC Input Form...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%FORM_SCRIPT%"
if errorlevel 1 (
    echo.
    echo SDLC Input Form exited with an error (exit code %ERRORLEVEL%).
    pause
    exit /b %ERRORLEVEL%
)
goto :EOF

:: ── Validate: pipe JSON from stdin to Validate-StageOutput.ps1 ──────────────
:RunValidate
echo Running Validate-StageOutput.ps1 (pipe PostToolUse JSON via stdin)...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%VALIDATE_SCRIPT%"
exit /b %ERRORLEVEL%
