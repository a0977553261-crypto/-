@echo off
echo 啟動本地伺服器中...
powershell -ExecutionPolicy Bypass -File "%~dp0server.ps1"
pause
