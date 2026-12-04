@echo off
setlocal
cd /d "%~dp0"
set "PIP_NO_INDEX=1"
set "PIP_DISABLE_PIP_VERSION_CHECK=1"
set "HF_HUB_OFFLINE=1"
set "HF_DATASETS_OFFLINE=1"
echo === Offline AI setup: Windows x64 / CPython 3.11 ===
if exist ".venv\Scripts\python.exe" goto CHECK_VENV
if not "%~1"=="" goto CUSTOM
where py >nul 2>&1
if errorlevel 1 goto FALLBACK
py -3.11 -c "import sys,struct,venv; assert sys.version_info[:2]==(3,11) and struct.calcsize('P')==8" >nul 2>&1
if errorlevel 1 goto FALLBACK
py -3.11 -m venv ".venv"
if errorlevel 1 goto PYTHON_ERROR
goto CHECK_VENV
:CUSTOM
"%~1" -c "import sys,struct,venv; assert sys.version_info[:2]==(3,11) and struct.calcsize('P')==8"
if errorlevel 1 goto PYTHON_ERROR
"%~1" -m venv ".venv"
if errorlevel 1 goto PYTHON_ERROR
goto CHECK_VENV
:FALLBACK
python -c "import sys,struct,venv; assert sys.version_info[:2]==(3,11) and struct.calcsize('P')==8" >nul 2>&1
if errorlevel 1 goto PYTHON_ERROR
python -m venv ".venv"
if errorlevel 1 goto PYTHON_ERROR
:CHECK_VENV
".venv\Scripts\python.exe" -c "import sys,struct; assert sys.version_info[:2]==(3,11) and struct.calcsize('P')==8"
if errorlevel 1 goto PYTHON_ERROR
".venv\Scripts\python.exe" -m pip --version
if errorlevel 1 goto PYTHON_ERROR
echo Installing the bundled wheels. This may take several minutes...
".venv\Scripts\python.exe" -m pip install --no-index --find-links="%~dp0wheelhouse" --only-binary=:all: --require-hashes -r "%~dp0requirements-lock.txt"
if errorlevel 1 goto FAILED
".venv\Scripts\python.exe" -m pip check
if errorlevel 1 goto FAILED
".venv\Scripts\python.exe" "%~dp0verify_setup.py"
if errorlevel 1 goto FAILED
echo.
echo Setup complete. Open open-ai-terminal.cmd to use your new environment.
pause
exit /b 0
:PYTHON_ERROR
echo A complete 64-bit Python 3.11 installation with venv and pip is required.
echo Install the included python-3.11.9-amd64.exe if your existing ZIP lacks venv.
echo If needed pass your Python executable explicitly: install-offline.cmd "C:\Python311\python.exe"
echo If .venv is incomplete, rename it before retrying.
pause
exit /b 1
:FAILED
echo Setup did not complete. Read the error above.
echo If you see a missing DLL error, run installers\vc_redist.x64.exe then retry.
pause
exit /b 1
