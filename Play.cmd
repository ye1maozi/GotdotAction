@echo off
setlocal
set "ROOT=%~dp0"
if not defined GODOT if exist "D:\godot\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe" set "GODOT=D:\godot\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
if not defined GODOT where.exe godot.exe >nul 2>nul
if not defined GODOT if not errorlevel 1 set "GODOT=godot.exe"
if not defined GODOT (
  echo Godot 4.8 was not found. Set GODOT or import project.godot in the Godot editor.
  exit /b 1
)
set "IMPORT="
if not exist "%ROOT%.godot\global_script_class_cache.cfg" set "IMPORT=1"
if not exist "%ROOT%.godot\imported\icon.svg-*.ctex" set "IMPORT=1"
if defined IMPORT (
  "%GODOT%" --headless --path "%ROOT%." --import --quit
  if errorlevel 1 exit /b 1
)
if /i "%~1"=="--check" (
  "%GODOT%" --path "%ROOT%." --headless --quit-after 600 res://tests/launch.tscn
  exit /b
)
"%GODOT%" --path "%ROOT%." %*
exit /b %errorlevel%
