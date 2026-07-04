@echo off
REM Startup script for Duit Rapi AI Backend

echo ========================================
echo    Duit Rapi AI Backend Startup
echo ========================================

REM Activate virtual environment
call .venv\Scripts\activate.bat

REM Check if FastAPI is installed
pip list | find "fastapi" > nul
if errorlevel 1 (
    echo.
    echo Installing FastAPI and Uvicorn...
    pip install fastapi uvicorn
)

REM Start API
echo.
echo ========================================
echo Starting API Backend on port 8000...
echo ========================================
echo.
echo IMPORTANT: Keep this terminal open!
echo Your PC IP will be shown above.
echo.
echo Update input_page.dart with your IP:
echo   static const String API_URL = "http://YOUR_IP:8000";
echo.
echo Press CTRL+C to stop the server.
echo ========================================
echo.

python api_backend.py
