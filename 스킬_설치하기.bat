@echo off
chcp 949 >nul
"%WINDIR%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-skill.ps1"
if "%QB_HOME%"=="" pause
