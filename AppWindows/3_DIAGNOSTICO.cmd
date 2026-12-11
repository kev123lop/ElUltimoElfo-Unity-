@echo off
setlocal EnableExtensions
cd /d "%~dp0"
chcp 65001 >nul
title El Ultimo Elfo V10.1 - Diagnostico
echo ================= DIAGNOSTICO =================
if exist "Program.cs" (echo [OK] Program.cs) else (echo [FALTA] Program.cs)
if exist "V9Features.cs" (echo [OK] V9Features.cs) else (echo [FALTA] V9Features.cs)
if exist "V10World.cs" (echo [OK] V10World.cs) else (echo [FALTA] V10World.cs)
if exist "assets\menu\v9.png" (echo [OK] Menu ilustrado) else (echo [FALTA] Menu)
if exist "assets\atlas\kevin.png" (echo [OK] Sprite Kevin) else (echo [FALTA] Sprite Kevin)
if exist "assets\backdrops\region_00.jpg" (echo [OK] Escenario 0) else (echo [FALTA] Escenario 0)
if exist "ElUltimoElfo.exe" (echo [OK] EXE ya compilado) else (echo [INFO] El EXE se creara al jugar)
if exist "%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe" (echo [OK] Compilador .NET x64) else (echo [INFO] Revisar csc.exe x86 o PATH)
if exist "Logs\compilacion_v10_1.txt" (
 echo ------ Registro de compilacion ------
 type "Logs\compilacion_v10_1.txt"
)
echo [INFO] Guardados de Windows: %%LOCALAPPDATA%%\ElUltimoElfo\Saves
 echo [INFO] Si aparece aviso de Microsoft Defender, no deshabilites la proteccion.
pause
