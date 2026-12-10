@echo off
chcp 65001 >nul
echo ============================================================
echo   同步最新手机横屏试玩版到 Android APK 工程
echo ============================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\打包手机横屏P2P试玩版.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0同步最新手机版到APK工程.ps1"
echo.
pause
