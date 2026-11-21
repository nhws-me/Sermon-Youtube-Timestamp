@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"
title YouTubeCutter.exe Builder (v4.9 AI Edition)

echo ============================================================================
echo   YouTube Timestamp Cutter ^& Merger - Windows EXE Builder (v4.9 AI)
echo ============================================================================
echo.

REM 1. Detect Python Executable
set "PY_CMD="

if exist "%LocalAppData%\Programs\Python\Python312\python.exe" (
    set PY_CMD="%LocalAppData%\Programs\Python\Python312\python.exe"
    echo [INFO] Detected Python 3.12 at %LocalAppData%\Programs\Python\Python312\python.exe
)

if not defined PY_CMD (
    python --version >nul 2>&1
    if not errorlevel 1 (
        set "PY_CMD=python"
        echo [INFO] Detected system Python command
    )
)

if not defined PY_CMD (
    py -3 --version >nul 2>&1
    if not errorlevel 1 (
        set "PY_CMD=py -3"
        echo [INFO] Detected Python Launcher (py -3)
    )
)

if not defined PY_CMD (
    echo [ERROR] Python not found on your system!
    echo Please install Python from https://www.python.org/
    echo.
    pause
    exit /b 1
)

REM Auto-detect target .py script
set "TARGET_PY="
if exist "youtube_cutter_app.py" set "TARGET_PY=youtube_cutter_app.py"
if not defined TARGET_PY if exist "youtube_cutter_app_v4.9.py" set "TARGET_PY=youtube_cutter_app_v4.9.py"

if not defined TARGET_PY (
    echo [ERROR] Could not find youtube_cutter_app.py in this folder!
    echo.
    pause
    exit /b 1
)

echo [INFO] Target script: !TARGET_PY!
echo.

echo [1/3] Checking required libraries (yt-dlp, pyinstaller, pillow, numpy, mediapipe)...
call %PY_CMD% -m pip install yt-dlp pyinstaller pillow numpy mediapipe
echo [INFO] Required packages are ready.
echo.

echo [2/3] Checking app_icon.ico...
if not exist "app_icon.ico" (
    echo [INFO] Generating app_icon.ico from script...
    call %PY_CMD% -c "import importlib.util; spec=importlib.util.spec_from_file_location('m', r'!TARGET_PY!'); mod=importlib.util.module_from_spec(spec); spec.loader.exec_module(mod); mod.ensure_icon_files()"
)

set "ICON_ARG="
if exist "app_icon.ico" (
    set "ICON_ARG=--icon app_icon.ico"
    echo [INFO] Application icon ready: app_icon.ico
) else (
    echo [WARNING] app_icon.ico not found, building with default icon.
)
echo.

REM Exclude giant unused AI libraries (PyTorch/CUDA/Whisper/Qt) while KEEPING numpy and mediapipe!
set EXCLUDES=--exclude-module torch --exclude-module torchvision --exclude-module torchaudio --exclude-module ctranslate2 --exclude-module faster_whisper --exclude-module av --exclude-module scipy --exclude-module pandas --exclude-module PyQt5 --exclude-module PyQt6 --exclude-module PySide2 --exclude-module PySide6 --exclude-module IPython --exclude-module notebook

echo [3/3] Compiling standalone YouTubeCutter.exe with AI YAMNet ^& Opening detector...
echo [INFO] Bundling yt-dlp, numpy, and MediaPipe Tasks (this takes 1-3 minutes)...
echo.

if exist "ffmpeg.exe" (
    echo [INFO] Bundling local ffmpeg.exe into EXE...
    call %PY_CMD% -m PyInstaller --noconfirm --clean --onefile --windowed --name "YouTubeCutter" %ICON_ARG% --collect-all yt_dlp --collect-all mediapipe --hidden-import mediapipe.tasks.c --hidden-import numpy --add-binary "ffmpeg.exe;." %EXCLUDES% "!TARGET_PY!"
) else (
    call %PY_CMD% -m PyInstaller --noconfirm --clean --onefile --windowed --name "YouTubeCutter" %ICON_ARG% --collect-all yt_dlp --collect-all mediapipe --hidden-import mediapipe.tasks.c --hidden-import numpy %EXCLUDES% "!TARGET_PY!"
)

if %errorlevel% neq 0 (
    echo.
    echo ============================================================================
    echo [ERROR] PyInstaller failed with error code %errorlevel%.
    echo ============================================================================
    echo.
    pause
    exit /b %errorlevel%
)

if exist "dist\YouTubeCutter.exe" (
    copy /Y "dist\YouTubeCutter.exe" ".\YouTubeCutter.exe" >nul
    echo.
    echo ============================================================================
    echo   [SUCCESS] YouTubeCutter.exe (v4.9 AI Edition) built successfully!
    echo   File location: %~dp0YouTubeCutter.exe
    echo ============================================================================
    echo.
) else (
    echo [ERROR] dist\YouTubeCutter.exe not found!
)

echo Press any key to exit...
pause >nul
