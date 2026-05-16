@echo off
REM ============================================
REM Supabase Database Automatic Setup Script
REM ============================================

echo.
echo ============================================================
echo    SUPABASE DATABASE SETUP - SMART SQUAT
echo ============================================================
echo.

REM Check if SQL file exists
if not exist "supabase_migration.sql" (
    echo [ERROR] supabase_migration.sql not found!
    echo Please run this script from the project root directory.
    pause
    exit /b 1
)

echo [1/3] Opening Supabase SQL Editor...
echo.
start https://supabase.com/dashboard/project/wgiryuyvfurqispjbhhz/sql

timeout /t 2 /nobreak >nul

echo [2/3] Opening SQL migration file...
echo.
start notepad supabase_migration.sql

timeout /t 2 /nobreak >nul

echo [3/3] Instructions:
echo ============================================================
echo.
echo STEP 1: Copy the SQL content from Notepad
echo         (Ctrl+A to select all, Ctrl+C to copy)
echo.
echo STEP 2: Paste it in the Supabase SQL Editor
echo         (The browser window that just opened)
echo.
echo STEP 3: Click the "Run" button (bottom right)
echo.
echo STEP 4: Wait for confirmation message
echo.
echo STEP 5: Verify tables were created:
echo         - Go to Table Editor
echo         - You should see: profiles, coach_profiles
echo.
echo ============================================================
echo.
echo After completing these steps:
echo   1. Restart VS Code
echo   2. Your MCP server will be active
echo   3. Your database will be ready!
echo.
echo ============================================================
echo.

REM Open Table Editor for verification
echo Opening Table Editor for verification...
timeout /t 3 /nobreak >nul
start https://supabase.com/dashboard/project/wgiryuyvfurqispjbhhz/editor

echo.
echo [DONE] Setup windows opened!
echo.
echo Press any key to close this window...
pause >nul
