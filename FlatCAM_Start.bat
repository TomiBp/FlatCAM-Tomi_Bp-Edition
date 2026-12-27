@echo off
setlocal EnableExtensions

rem FlatCAM launcher for the Tomi Bp Edition source folder.
rem Run the interpreter from this project's virtual environment directly;
rem do not rely on activate.bat, whose generated contents contain absolute paths.

title FlatCAM - Tomi Bp Edition
cd /d "%~dp0" || goto :fail

echo ==================================================
echo        FlatCAM - Tomi Bp Edition
echo ==================================================
echo.

if not exist "%~dp0FlatCAM.py" (
    echo ERROR: FlatCAM.py was not found in this folder.
    goto :fail
)

rem Prefer the virtual environment name documented in README.md.
set "VENV_DIR=%~dp0.venv"
if exist "%VENV_DIR%\Scripts\python.exe" goto :venv_found

rem Keep compatibility with an older local environment named "venv".
set "VENV_DIR=%~dp0venv"
if exist "%VENV_DIR%\Scripts\python.exe" goto :venv_found

echo ERROR: No usable virtual environment was found.
echo Run install_to_win.bat first to install Python and the requirements.
goto :fail

:venv_found
set "VENV_PYTHON=%VENV_DIR%\Scripts\python.exe"

echo Checking the virtual environment...
"%VENV_PYTHON%" -c "import sys; print('Python ' + sys.version.split()[0]); print('64-bit: ' + str(sys.maxsize > 2**32)); sys.exit(0 if sys.version_info[:3] == (3, 8, 10) and sys.maxsize > 2**32 else 1)"
if errorlevel 1 (
    echo ERROR: FlatCAM Tomi Bp Edition requires Python 3.8.10, 64-bit.
    echo Run install_to_win.bat or recreate this virtual environment.
    goto :fail
)

rem Make child processes use this venv without executing a local activate script.
set "VIRTUAL_ENV=%VENV_DIR%"
set "PATH=%VENV_DIR%\Scripts;%PATH%"
set "PYTHONHOME="

 echo.
echo Starting FlatCAM...
echo.
"%VENV_PYTHON%" "%~dp0FlatCAM.py" %*
set "FLATCAM_EXIT_CODE=%ERRORLEVEL%"

echo.
echo ==================================================
echo FlatCAM stopped. Exit code: %FLATCAM_EXIT_CODE%
echo ==================================================
pause
exit /b %FLATCAM_EXIT_CODE%

:fail
echo.
pause
exit /b 1
