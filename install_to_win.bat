@echo off
setlocal EnableExtensions

rem One-time Windows installer for FlatCAM - Tomi Bp Edition.
rem Downloads the pinned Python version, creates .venv, and installs
rem the exact package versions from requirements.txt.
rem This script targets Windows x64 and does not modify the system PATH.

title FlatCAM - Tomi Bp Edition installer
cd /d "%~dp0" || goto :fail

set "PYTHON_VERSION=3.8.10"
set "PIP_VERSION=24.3.1"
set "PYTHON_URL=https://www.python.org/ftp/python/3.8.10/python-3.8.10-amd64.exe"
set "PYTHON_SHA256=7628244CB53408B50639D2C1287C659F4E29D3DFDB9084B11AED5870C0C6A48A"
set "PYTHON_HOME=%LOCALAPPDATA%\Programs\Python\FlatCAM-8.994-Python-3.8.10"
set "PYTHON_EXE=%PYTHON_HOME%\python.exe"
set "INSTALLER=%TEMP%\python-3.8.10-amd64.exe"
set "VENV_DIR=%~dp0.venv"
set "VENV_PYTHON=%VENV_DIR%\Scripts\python.exe"
set "INSTALL_EXIT_CODE=0"

echo ==================================================
echo        FlatCAM - Tomi Bp Edition
echo        Windows environment installer
echo ==================================================
echo.
echo This installer prepares a private Python %PYTHON_VERSION% x64
echo installation and a .venv environment for this FlatCAM folder.
echo It does not change the system PATH and normally needs no
echo administrator rights.
echo.
echo The detailed requirements.txt file will be used unchanged.
echo.
choice /C YN /N /M "Continue with Python 3.8.10 x64? [Y/N] "
if errorlevel 2 goto :cancel

rem This installer supports 64-bit Intel/AMD Windows only.
if /I "%PROCESSOR_ARCHITECTURE%"=="AMD64" goto :arch_ok
if /I "%PROCESSOR_ARCHITEW6432%"=="AMD64" goto :arch_ok
echo ERROR: This installer requires Windows x64 (AMD64).
echo ARM64 and 32-bit Windows are not supported by this installer.
goto :fail

:arch_ok
if not exist "%~dp0requirements.txt" (
    echo ERROR: requirements.txt was not found next to this installer.
    goto :fail
)
rem Guard: pip must not be installed through requirements.txt.
findstr /R /I /C:"^[ ]*pip[ ]*==" "%~dp0requirements.txt" >nul
if not errorlevel 1 (
    echo ERROR: pip must not be listed in requirements.txt.
    echo The installer upgrades pip separately before installing application dependencies.
    goto :fail
)
if not exist "%~dp0FlatCAM.py" (
    echo ERROR: FlatCAM.py was not found next to this installer.
    goto :fail
)

rem Install a dedicated Python copy only if it is not already present.
if exist "%PYTHON_EXE%" goto :check_python
if exist "%PYTHON_HOME%" (
    echo ERROR: The dedicated Python folder exists but python.exe is missing.
    echo Inspect or remove this incomplete folder, then run the installer again:
    echo "%PYTHON_HOME%"
    goto :fail
)

if exist "%INSTALLER%" del /q "%INSTALLER%" >nul 2>nul

echo Downloading the official Python %PYTHON_VERSION% x64 installer...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri $env:PYTHON_URL -OutFile $env:INSTALLER"
if errorlevel 1 (
    echo ERROR: Python download failed.
    goto :fail
)
if not exist "%INSTALLER%" (
    echo ERROR: The Python installer download did not create a file.
    goto :fail
)

echo Verifying the downloaded installer's SHA-256 checksum...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $actual=(Get-FileHash -Algorithm SHA256 -LiteralPath $env:INSTALLER).Hash.ToUpperInvariant(); if ($actual -ne $env:PYTHON_SHA256) { Write-Error ('SHA-256 mismatch. Expected ' + $env:PYTHON_SHA256 + ', received ' + $actual); exit 1 }; Write-Output 'SHA-256 verified.'"
if errorlevel 1 (
    echo ERROR: The installer checksum is invalid. Python will not be installed.
    del /q "%INSTALLER%" >nul 2>nul
    goto :fail
)

echo Installing Python %PYTHON_VERSION% into:
echo "%PYTHON_HOME%"
"%INSTALLER%" /quiet InstallAllUsers=0 TargetDir="%PYTHON_HOME%" PrependPath=0 Include_pip=1 Include_tcltk=1 Include_launcher=0 Include_test=0 Include_doc=0 Shortcuts=0
set "PYTHON_INSTALL_RC=%ERRORLEVEL%"
if "%PYTHON_INSTALL_RC%"=="0" goto :check_python
if "%PYTHON_INSTALL_RC%"=="3010" goto :check_python
echo ERROR: Python setup returned exit code %PYTHON_INSTALL_RC%.
goto :fail

:check_python
if not exist "%PYTHON_EXE%" (
    echo ERROR: Python executable was not found after setup.
    goto :fail
)
"%PYTHON_EXE%" -c "import sys; print('Detected Python:', sys.version.split()[0]); print('64-bit:', sys.maxsize > 2**32); sys.exit(0 if sys.version_info[:3] == (3, 8, 10) and sys.maxsize > 2**32 else 1)"
if errorlevel 1 (
    echo ERROR: The dedicated Python installation is not Python 3.8.10 x64.
    goto :fail
)

rem Never silently replace a virtual environment created with another Python.
if exist "%VENV_PYTHON%" goto :check_venv
if exist "%VENV_DIR%" (
    echo ERROR: .venv exists but does not contain Scripts\python.exe.
    echo Rename or remove that incomplete environment, then retry.
    goto :fail
)

echo Creating the project virtual environment...
"%PYTHON_EXE%" -m venv "%VENV_DIR%"
if errorlevel 1 (
    echo ERROR: Python could not create .venv.
    goto :fail
)

:check_venv
"%VENV_PYTHON%" -c "import sys; print('Virtual environment Python:', sys.version.split()[0]); print('64-bit:', sys.maxsize > 2**32); sys.exit(0 if sys.version_info[:3] == (3, 8, 10) and sys.maxsize > 2**32 else 1)"
if errorlevel 1 (
    echo ERROR: The existing .venv does not use Python 3.8.10 x64.
    echo The existing environment has not been overwritten.
    goto :fail
)

echo.
echo Updating pip separately to version %PIP_VERSION%...
rem pip is the installer itself; it is deliberately excluded from requirements.txt.
"%VENV_PYTHON%" -m pip install --disable-pip-version-check --upgrade "pip==%PIP_VERSION%"
if errorlevel 1 (
    echo ERROR: Installing the separate pip version failed.
    goto :fail
)
"%VENV_PYTHON%" -c "import pip,sys; print('pip version:', pip.__version__); sys.exit(0 if pip.__version__ == '%PIP_VERSION%' else 1)"
if errorlevel 1 (
    echo ERROR: The installed pip version does not match %PIP_VERSION%.
    goto :fail
)
echo.
echo Installing application dependencies from requirements.txt...

"%VENV_PYTHON%" -m pip install --disable-pip-version-check -r "%~dp0requirements.txt"
if errorlevel 1 (
    echo ERROR: One or more pinned requirements could not be installed.
    echo .venv has been left in place so the failure can be inspected.
    goto :fail
)

echo.
echo Checking the main runtime libraries...
"%VENV_PYTHON%" -c "from PyQt5 import QtCore, QtWidgets; import numpy, matplotlib, shapely; from shapely.geometry import Polygon; import rasterio; from rasterio.features import shapes; import vispy, ortools, rtree, OpenGL, serial, lxml, ezdxf, reportlab, svglib, simplejson; print('Runtime imports: OK')"
if errorlevel 1 (
    echo ERROR: A runtime import check failed. See the error above.
    goto :fail
)

echo.
echo ==================================================
echo Installation completed successfully.
echo Python: %PYTHON_VERSION% x64
echo Environment: %VENV_DIR%
echo Requirements: requirements.txt
echo ==================================================
echo.
choice /C YN /N /M "Start FlatCAM now? [Y/N] "
if errorlevel 2 goto :done

echo.
echo Starting FlatCAM...
"%VENV_PYTHON%" "%~dp0FlatCAM.py"
set "FLATCAM_EXIT_CODE=%ERRORLEVEL%"
if not "%FLATCAM_EXIT_CODE%"=="0" (
    echo FlatCAM exited with code %FLATCAM_EXIT_CODE%.
    set "INSTALL_EXIT_CODE=1"
)
goto :done

:cancel
echo Installation cancelled by the user.
goto :done

:fail
set "INSTALL_EXIT_CODE=1"
echo.
echo Installation did not complete. Review the error above.

:done
echo.
pause
exit /b %INSTALL_EXIT_CODE%
