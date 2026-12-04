@echo off
cd /d "%~dp0"
if not exist ".venv\Scripts\activate.bat" (
  echo Run install-offline.cmd first.
  pause
  exit /b 1
)
call ".venv\Scripts\activate.bat"
set "HF_HUB_OFFLINE=1"
set "HF_DATASETS_OFFLINE=1"
set "TRANSFORMERS_OFFLINE=1"
set "PIP_NO_INDEX=1"
echo Offline virtual environment active. Type python or run a Python script.
cmd /k
