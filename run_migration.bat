@echo off
REM PayMongo Database Migration Runner
REM This script runs the PayMongo migration SQL file

echo.
echo ========================================
echo PayMongo Database Migration
echo ========================================
echo.

REM Get MySQL credentials
set MYSQL_USER=root
set MYSQL_PASSWORD=
set MYSQL_HOST=localhost
set DATABASE=pagsuyuin
set MIGRATION_FILE=%~dp0database_migrations\003_add_paymongo_tracking.sql

echo Connecting to MySQL...
echo Host: %MYSQL_HOST%
echo Database: %DATABASE%
echo.

REM Run the migration
mysql -h %MYSQL_HOST% -u %MYSQL_USER% %DATABASE% < "%MIGRATION_FILE%"

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo SUCCESS! Migration completed.
    echo ========================================
    echo.
    echo The following columns have been added to transactions table:
    echo - payment_gateway
    echo - payment_session_id
    echo.
) else (
    echo.
    echo ========================================
    echo ERROR! Migration failed.
    echo ========================================
    echo.
    echo Please check:
    echo 1. MySQL is running
    echo 2. Database credentials are correct
    echo 3. You have proper database permissions
    echo.
)

pause
