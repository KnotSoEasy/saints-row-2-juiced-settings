@echo off
rem Runs Install.ps1 (bypasses the "scripts are disabled" policy for this one script only).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install.ps1" %*
