@echo off
setlocal
cd /d "%~dp0.."
echo ==========================================
echo Car Maintenance - Backend Logic Test Suite
echo ==========================================
echo.
echo [1/3] Getting packages...
call flutter pub get
if errorlevel 1 goto failed

echo.
echo [2/3] Running all automated tests...
call flutter test
if errorlevel 1 goto failed

echo.
echo [3/3] Checking code with analyzer...
call flutter analyze
if errorlevel 1 goto failed

echo.
echo ==========================================
echo ALL TESTS AND ANALYSIS PASSED
echo ==========================================
pause
exit /b 0

:failed
echo.
echo ==========================================
echo A COMMAND FAILED. Copy the first error and send it back.
echo ==========================================
pause
exit /b 1
