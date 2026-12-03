@echo off
chcp 65001 >nul
cd /d "%~dp0.."
echo [Maetamwit LMS] Starting Cyrus Local AI Grader Worker (Watch Mode)...
python scripts\cyrus_grader_worker.py --watch --interval 15
pause
