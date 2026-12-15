@echo off
cd /d "%~dp0"
python -X utf8 tools\release.py %*
if errorlevel 1 (
 echo Release failed. Check the errors above.
 if "%~1"=="" pause
 exit /b 1
)
if "%~1"=="" pause
