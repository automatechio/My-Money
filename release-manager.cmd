@echo off
cd /d "%~dp0"
python -B -X utf8 tools\managers.py release
if errorlevel 1 pause
