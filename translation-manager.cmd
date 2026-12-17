@echo off
cd /d "%~dp0"
python -B -X utf8 tools\managers.py translation
if errorlevel 1 pause
