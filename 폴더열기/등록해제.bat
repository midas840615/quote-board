@echo off
chcp 949 >nul
"%WINDIR%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0폴더열기_설치.ps1" -Remove
