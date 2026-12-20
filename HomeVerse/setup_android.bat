@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\bootstrap_android.ps1"
if errorlevel 1 (echo Setup failed. Review the error above. & pause & exit /b 1)
echo Setup complete. Connect an Android device and run flutter run.
pause
