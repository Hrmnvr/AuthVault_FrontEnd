@echo off
TITLE AuthVault Client Setup
SETLOCAL ENABLEDELAYEDEXPANSION

:: 1. Check if Python is installed
python --version >nul 2>&1
if %errorlevel% neq 0 (
echo [ERROR] Python not found!
echo Please install Python from https://python.org to run the setup tool.
pause
exit /b
)

echo [1/3] Preparing Setup Tool...
:: Ensure the console encoding handles the emoji/borders in the python script
chcp 65001 >nul

echo [2/3] Initial Connectivity Check...
echo.
echo Checking if AuthVault Backend is reachable...
powershell -command "try { $response = Invoke-WebRequest -Uri 'https://www.google.com/search?q=http://127.0.0.1:8000' -Method Get -TimeoutSec 2 -UseBasicParsing; echo '✅ Initial port check successful (localhost:8000)' } catch { echo '⚠️  Note: Default port not active. You will need to specify your URL manually.' }"

echo.
echo [3/3] Configuration & Validation...
set /p "TARGET_URL=🌐 Enter Backend URL (e.g. https://www.google.com/search?q=http://127.0.0.1:8000): "
set /p "TARGET_KEY=🔑 Enter your API Key: "

echo.
echo 🔍 Validating credentials with server...

:: We test the key by attempting a login with fake credentials; a 403 means bad key, a 401/400 means good key but bad user (which proves the key worked)
powershell -command "$headers = @{ 'X-API-KEY' = '%TARGET_KEY%'; 'Content-Type' = 'application/json' }; $body = @{ email = 'test@test.com'; password = 'test' } | ConvertTo-Json; try { $res = Invoke-WebRequest -Uri '%TARGET_URL%/login' -Method Post -Headers $headers -Body $body -UseBasicParsing -ErrorAction Ignore; if ($res.StatusCode -eq 403) { throw 'Invalid Key' } echo '✅ Authentication Verified\! URL and Key are correct.' } catch { if ($_.Exception.Message -match '403') { echo '❌ ERROR: Invalid API Key. Access Denied.'; exit 1 } else { echo '❌ ERROR: Could not connect to server at %TARGET_URL%'; exit 1 } }"

if %errorlevel% neq 0 (
echo.
echo [FAILED] Validation failed. Please check your URL and Key and try again.
pause
exit /b
)

echo.
echo Launching Setup Generator...
:: Pass the validated info to the python script or just run it
python setup_client.py

if %errorlevel% neq 0 (
echo.
echo [ERROR] Setup script closed with an error.
pause
)

echo.
echo Press any key to close this window...
pause >nul