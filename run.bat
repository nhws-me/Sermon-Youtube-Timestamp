@echo off
cd /d "%~dp0"
if exist "%LocalAppData%\Programs\Python\Python312\pythonw.exe" (
    start "" "%LocalAppData%\Programs\Python\Python312\pythonw.exe" youtube_cutter_app.py
    exit /b 0
)
start "" pyw -3 youtube_cutter_app.py 2>nul || start "" py -3 youtube_cutter_app.py
