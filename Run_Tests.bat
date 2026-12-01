@echo off
setlocal EnableDelayedExpansion
title FoodLink Tests
cd /d "%~dp0"

rem ============================================================
rem  Runs FoodLink's automated tests.
rem    Run_Tests.bat            backend (pytest) and frontend (Vitest)
rem    Run_Tests.bat backend    backend only
rem    Run_Tests.bat frontend   frontend only
rem  First run creates .venv and installs dependencies.
rem ============================================================

set "SUITE=%~1"
if "%SUITE%"=="" set "SUITE=all"
set "BACKEND=SKIPPED"
set "FRONTEND=SKIPPED"

if /i "%SUITE%"=="frontend" goto frontend

echo ========================================
echo   Backend tests (pytest)
echo ========================================
if not exist ".venv\Scripts\python.exe" (
    echo Creating virtual environment in .venv ...
    where py >nul 2>nul
    if !errorlevel! equ 0 (
        py -3 -m venv .venv
    ) else (
        python -m venv .venv
    )
    if not exist ".venv\Scripts\python.exe" (
        echo Could not create .venv. Install Python 3.10 or newer and try again.
        set "BACKEND=ERROR"
        goto frontend_check
    )
)
".venv\Scripts\python.exe" -c "import pytest, fastapi, httpx" >nul 2>nul
if !errorlevel! neq 0 (
    echo Installing backend dependencies ...
    ".venv\Scripts\python.exe" -m pip install -r code\requirements-dev.txt
)
".venv\Scripts\python.exe" -m pytest code\tests
if !errorlevel! equ 0 (set "BACKEND=PASSED") else (set "BACKEND=FAILED")

:frontend_check
if /i "%SUITE%"=="backend" goto summary

:frontend
echo.
echo ========================================
echo   Frontend tests (Vitest)
echo ========================================
where npm >nul 2>nul
if !errorlevel! neq 0 (
    echo npm was not found. Install Node.js 20 or newer and try again.
    set "FRONTEND=ERROR"
    goto summary
)
pushd frontend
if not exist "node_modules" (
    echo Installing frontend dependencies ...
    call npm ci
)
call npm test
if !errorlevel! equ 0 (set "FRONTEND=PASSED") else (set "FRONTEND=FAILED")
popd

:summary
echo.
echo ========================================
echo   Summary
echo ========================================
echo   Backend  (pytest):  %BACKEND%
echo   Frontend (Vitest):  %FRONTEND%
echo ========================================
echo.
pause
if "%BACKEND%"=="FAILED" exit /b 1
if "%BACKEND%"=="ERROR" exit /b 1
if "%FRONTEND%"=="FAILED" exit /b 1
if "%FRONTEND%"=="ERROR" exit /b 1
exit /b 0
