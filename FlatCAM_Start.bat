@echo off
title FlatCAM - Tomi Bp Edition

cd /d "%~dp0"

echo ========================================
echo       FlatCAM - Tomi Bp Edition
echo ========================================
echo.

if not exist "venv\Scripts\activate.bat" (
    echo HIBA: A venv kornyezet nem talalhato!
    pause
    exit /b 1
)

call "venv\Scripts\activate.bat"

echo Aktiv Python kornyezet:
python --version
where python
echo.
echo FlatCAM inditasa...
echo.

python FlatCAM.py

echo.
echo ========================================
echo FlatCAM leallt.
echo ========================================
pause